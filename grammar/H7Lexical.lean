import claims.Verdict

/-! H7-NV-5 LEXICAL-1: a lexical name-and-value model for a synchronous Python subset, in three sections.

1. The neutral layer: the terms of the admitted subset, the state datatypes of the control/environment/continuation
   machine, the labels a step carries, the result types of the classifiers, and rule-free accessors over that data.
   No definition of that section states a Python rule of name resolution, scoping, attribute lookup, call dispatch
   or evaluation order.
2. The reference semantics: the static scope table, the classifiers K1-K19, the eight sub-relations of the labelled
   step relation, and the relation of one step and of a run.
3. The static reader: its own separately written scope table and classifiers, its successor functions, the
   exploration with its join, and the projection of the reader's answer onto a verdict.

Section 2 is the namespace `Ref` and section 3 the namespace `Reader`: neither mentions a definition of the other,
and neither opens a namespace; each states the Python rules once, over section 1 only. Agreement lemmas relate the
two. A reader state with no row gives up; only a use and a raise are final. -/

namespace Assure.H7Lexical

/-! # 1. The neutral layer

The terms of the admitted synchronous Python subset, the state datatypes of the control/environment/continuation
machine, the labels a step carries, the result types of the classifiers, and rule-free accessors over that data
(append, index, association-list get and put, list shape). No definition in this section states a Python rule of
name resolution, scoping, attribute lookup, call dispatch or evaluation order: those are stated once by the
reference step relation (which owns the static scope table and its classifiers) and once, independently, by the
static reader (which owns separately written copies); agreement lemmas relate the two. -/

/-! ## Terms: one constructor per whitelist tag -/

/-- A Python identifier as the parser returns it. -/
abbrev Ident := String

/-- `Constant.value` inside the whitelist. An `int` literal is never negative; a `float` literal is kept as its
bit pattern. -/
inductive Const where
  | str (s : String)
  | int (n : Nat)
  | float (bits : UInt64)
  | bool (b : Bool)
  | none
  deriving DecidableEq

/-- `operator` inside the whitelist: `Add` only. -/
inductive BinOperator where
  | add
  deriving DecidableEq

/-- `unaryop` inside the whitelist: `Not`, `USub`. -/
inductive UnaryOperator where
  | not | usub
  deriving DecidableEq

/-- `boolop`: `And`, `Or`. -/
inductive BoolOperator where
  | and | or
  deriving DecidableEq

/-- `cmpop` inside the whitelist (no `Is`, `IsNot`). -/
inductive CmpOperator where
  | eq | notEq | isIn | notIn | lt | ltE | gt | gtE
  deriving DecidableEq

/-- `arg`: the parameter name. -/
structure Arg where
  arg : Ident
  deriving DecidableEq

/-- `arguments`: positional-only parameters, then positional-or-keyword parameters. -/
structure Arguments where
  posonlyargs : List Arg
  args : List Arg
  deriving DecidableEq

/-- The parameter names in binding order. -/
def Arguments.names (a : Arguments) : List Ident :=
  (a.posonlyargs ++ a.args).map Arg.arg

/-- `expr` in `Load` position. -/
inductive Expr where
  | name (id : Ident)
  | constant (value : Const)
  | attribute (value : Expr) (attr : Ident)
  | subscript (value : Expr) (slice : Expr)
  | lambda (args : Arguments) (body : Expr)
  | call (func : Expr) (args : List Expr)
  | binOp (left : Expr) (op : BinOperator) (right : Expr)
  | compare (left : Expr) (ops : List CmpOperator) (comparators : List Expr)
  | list (elts : List Expr)
  | tuple (elts : List Expr)
  | set (elts : List Expr)
  | dict (keys : List Expr) (values : List Expr)
  | unaryOp (op : UnaryOperator) (operand : Expr)
  | boolOp (op : BoolOperator) (values : List Expr)
  | ifExp (test : Expr) (body : Expr) (orelse : Expr)

/-- `expr` in `Store` position: an element of `Assign.targets`. -/
inductive Target where
  | name (id : Ident)
  | attribute (value : Expr) (attr : Ident)
  | subscript (value : Expr) (slice : Expr)

/-- `stmt` inside the whitelist. -/
inductive Stmt where
  | functionDef (name : Ident) (args : Arguments) (body : List Stmt)
  | classDef (name : Ident) (body : List Stmt)
  | ret (value : Option Expr)
  | assign (targets : List Target) (value : Expr)
  | expr (value : Expr)
  | nonlocal (names : List Ident)
  | pass
  | ifStmt (test : Expr) (body : List Stmt) (orelse : List Stmt)

/-- A program: the module body, then one structural use of an expression at module level. -/
structure Program where
  body : List Stmt
  useExpr : Expr

/-- The key expression is a `str` literal (a store through any other key expression is a computed-key store). -/
def Expr.isStrConst : Expr → Bool
  | .constant (.str _) => true
  | _ => false

/-- For a call's argument list: its second argument is a `str` literal (the key position of `setattr`). -/
def keyLitOf : List Expr → Bool
  | _ :: e :: _ => e.isStrConst
  | _ => false

/-! ## State -/

/-- An object identity: the value of the allocation counter when the object was allocated. -/
abbrev Id := Nat

/-- The index of a cell in the cell store. -/
abbrev CellId := Nat

/-- The ambient builtins the model gives a meaning. -/
inductive Builtin where
  | len | id | setattr | vars
  deriving DecidableEq

/-- The three display kinds. -/
inductive SeqKind where
  | list | tuple | set
  deriving DecidableEq

/-- One function activation's cells: local name to cell, in `fnLocals` order. -/
abbrev Scope := List (Ident × CellId)

/-- The chain of function scopes a block can see, innermost first. Class bodies are never in it. -/
abbrev Env := List Scope

/-- An allocated object. Every value is a reference to one of these. -/
inductive Obj where
  | constant (c : Const)
  | prim
  | vresult
  | verifierFn
  | builtin (b : Builtin)
  | func (params : List Ident) (body : List Stmt) (env : Env)
  | bound (recv : Id) (fn : Id)
  | cls (name : Ident) (ns : Id)
  | inst (cls : Id) (ns : Id)
  | dict (entries : List (String × Id))
  | seq (kind : SeqKind) (items : List Id)

/-- Why a non-verifier allocation happened. -/
inductive Cause where
  | constant | compare | arith | unary
  | builtin (b : Builtin)
  | function | classNs | classObj | instNs | instance | boundMethod | display
  deriving DecidableEq

/-- Where an object came from: present before the first step, allocated by a call to the designated verifier,
or allocated for another cause. -/
inductive Origin where
  | ambient
  | verifier
  | other (cause : Cause)
  deriving DecidableEq

/-- One heap entry: the object and its allocation origin. The origin is written once, at allocation. -/
structure Entry where
  obj : Obj
  origin : Origin

/-- The kind of block the machine is executing. -/
inductive ScopeKind where
  | module
  | function
  | classBody (ns : Id) (binds : List Ident) (nonlocals : List Ident)

/-- The current block: its kind and the function scopes it can see. -/
structure Ctx where
  kind : ScopeKind
  env : Env

/-- One continuation frame: what remains to be done with the value being computed. -/
inductive Frame where
  | attrK (attr : Ident)
  | subK1 (slice : Expr)
  | subK2 (base : Id)
  | callFnK (args : List Expr)
  | callArgsK (fn : Id) (done : List Id) (rest : List Expr) (keyLit : Bool)
  | binK1 (right : Expr)
  | binK2 (left : Id)
  | cmpK1 (ops : List CmpOperator) (rest : List Expr)
  | cmpK2 (left : Id) (op : CmpOperator) (ops : List CmpOperator) (rest : List Expr)
  | seqK (kind : SeqKind) (done : List Id) (rest : List Expr)
  | dictKeyK (acc : List (String × Id)) (value : Expr) (keys : List Expr) (values : List Expr)
  | dictValK (acc : List (String × Id)) (key : String) (keys : List Expr) (values : List Expr)
  | unaryK (op : UnaryOperator)
  | boolK (op : BoolOperator) (rest : List Expr)
  | ifExpK (body : Expr) (orelse : Expr)
  | discardK (rest : List Stmt)
  | assignK (targets : List Target) (rest : List Stmt)
  | storeAttrK (attr : Ident) (v : Id) (targets : List Target) (rest : List Stmt)
  | storeSubK1 (slice : Expr) (v : Id) (targets : List Target) (rest : List Stmt)
  | storeSubK2 (base : Id) (keyLit : Bool) (v : Id) (targets : List Target) (rest : List Stmt)
  | ifK (body : List Stmt) (orelse : List Stmt) (rest : List Stmt)
  | retK
  | callRet (fn : Id) (saved : Ctx)
  | classEnd (name : Ident) (ns : Id) (saved : Ctx) (rest : List Stmt)
  | modEnd (useExpr : Expr)
  | useK

/-- The control component. `used`, `raised` and `outside` are terminal. -/
inductive Ctl where
  | eval (e : Expr)
  | ret (v : Id)
  | exec (ss : List Stmt)
  | assign (v : Id) (targets : List Target) (rest : List Stmt)
  | call (fn : Id) (args : List Id) (keyLit : Bool)
  | bindMethod (recv : Id) (fn : Id)
  | mkInst (cls : Id) (ns : Id)
  | returning (v : Id)
  | used (v : Id)
  | raised
  | outside

/-- A machine state. The heap and the cell store only grow: an identity is a heap index, a cell is a cell-store
index. -/
structure State where
  ctl : Ctl
  ctx : Ctx
  kont : List Frame
  heap : List Entry
  cells : List (Option Id)
  globals : List (Ident × Id)

/-- What one step did, as far as the theorems speak of it. -/
inductive Label where
  | tau
  | verifierAlloc (id : Id) (args : List Id)
  | alloc (id : Id) (cause : Cause)
  | cellRead (cell : CellId) (v : Id)
  | cellWrite (cell : CellId) (v : Id)
  | globalWrite (x : Ident) (v : Id)
  | slotStore (ns : Id) (key : String) (v : Id)
  | computedStore (ns : Id)
  | nsRead (ns : Id) (key : String) (v : Id) (missed : List Id)
  | nsMiss (consulted : List Id) (key : String)
  | enter (fn : Id)
  | use (v : Id)

/-- The outcome of reading a name: a value (with the cell it came from, when it came from one), an unbound
variable, or a name the model gives no meaning. Plain data; each side computes it by its own rules. -/
inductive NameResult where
  | value (v : Id) (cell : Option CellId)
  | unbound
  | unmodelled
  deriving DecidableEq

/-- The outcome of an attribute load on a value, as data; each side computes it by its own rules. `instSlot`:
found in the instance namespace `ns`. `viaClass`: missed in `ns`, found in the class namespace `cn`, returned as it
is. `method`: the same, and the value found is a function, to be bound to the instance. `instMiss`: both namespaces
consulted, both missed. `clsSlot`: the value is a class and the name is in its own namespace `cn`. `out`: the model
gives the read no meaning. -/
inductive AttrCase where
  | instSlot (ns : Id) (w : Id)
  | viaClass (ns : Id) (cn : Id) (w : Id)
  | method (ns : Id) (cn : Id) (w : Id)
  | instMiss (ns : Id) (cn : Id)
  | clsSlot (cn : Id) (w : Id)
  | out

/-- The outcome of a subscript load, as data: the key is present, the key is absent, or the model gives the read
no meaning. -/
inductive SubCase where
  | hit (key : String) (w : Id)
  | miss (key : String)
  | out

/-- The outcome of classifying the two operands of `Add`, as data: two sequences of one concatenable kind (with
the joined item list), two sequences that raise, two payload-carrying primitives, or no meaning in the model. -/
inductive AddCase where
  | seqs (kind : SeqKind) (items : List Id)
  | seqRaise
  | prims
  | out

/-! ## Rule-free accessors -/

/-- The identity the next allocation gets. -/
def State.nextId (s : State) : Id :=
  s.heap.length

/-- The object at an identity. -/
def State.obj? (s : State) (i : Id) : Option Obj :=
  (s.heap[i]?).map Entry.obj

/-- The allocation origin of an identity. -/
def State.origin? (s : State) (i : Id) : Option Origin :=
  (s.heap[i]?).map Entry.origin

/-- The entries of a dictionary object: a constructor projection, `none` for every other object and for a
missing one. -/
def dictOf : Option Obj → Option (List (String × Id))
  | some (.dict entries) => some entries
  | _ => none

/-- The string a `str` constant object holds: a constructor projection, `none` for every other object and for a
missing one. -/
def strKey : Option Obj → Option String
  | some (.constant (.str key)) => some key
  | _ => none

/-- The content of a cell: `none` when there is no such cell, `some none` when it is unbound. -/
def State.cell? (s : State) (c : CellId) : Option (Option Id) :=
  s.cells[c]?

/-- Allocate: append one entry. Its identity is `s.nextId`. -/
def State.alloc (s : State) (o : Obj) (origin : Origin) : State :=
  { s with heap := s.heap ++ [{ obj := o, origin := origin }] }

/-- Replace the object at an index, keeping its origin. -/
def setObjAt : List Entry → Nat → Obj → List Entry
  | [], _, _ => []
  | e :: es, 0, o => { e with obj := o } :: es
  | e :: es, i + 1, o => e :: setObjAt es i o

/-- Replace the object at an identity (a namespace update), keeping its origin. -/
def State.setObj (s : State) (i : Id) (o : Obj) : State :=
  { s with heap := setObjAt s.heap i o }

/-- Write a cell. -/
def State.setCell (s : State) (c : CellId) (v : Id) : State :=
  { s with cells := s.cells.set c (some v) }

/-- Association-list put: replace the first entry under the key, or append one. -/
def assocPut {α : Type} [BEq α] {β : Type} : List (α × β) → α → β → List (α × β)
  | [], k, v => [(k, v)]
  | (k', v') :: rest, k, v => if k' == k then (k, v) :: rest else (k', v') :: assocPut rest k v

/-- Bind a module name. -/
def State.putGlobal (s : State) (x : Ident) (v : Id) : State :=
  { s with globals := assocPut s.globals x v }

/-- Number names from a base: the scope of a new activation whose first cell is `base`. -/
def mkScope : List Ident → Nat → Scope
  | [], _ => []
  | x :: xs, base => (x, base) :: mkScope xs (base + 1)

/-- Change the control component. -/
def State.withCtl (s : State) (c : Ctl) : State :=
  { s with ctl := c }

/-- Push a continuation frame. -/
def State.push (s : State) (f : Frame) : State :=
  { s with kont := f :: s.kont }

/-- The one store change a step makes. Every rule of the reference relation names its change as one of these, so
a fact about the heap, the cells or a namespace is proved once per constructor here and not once per rule. -/
inductive Effect where
  | none
  | alloc (o : Obj) (origin : Origin)
  | setDict (ns : Id) (entries : List (String × Id))
  | setCell (c : CellId) (v : Id)
  | putGlobal (x : Ident) (v : Id)
  | newCells (init : List (Option Id))

/-- Apply a store change. -/
def State.applyEffect (s : State) : Effect → State
  | .none => s
  | .alloc o g => s.alloc o g
  | .setDict ns es => s.setObj ns (.dict es)
  | .setCell c v => s.setCell c v
  | .putGlobal x v => s.putGlobal x v
  | .newCells init => { s with cells := s.cells ++ init }

/-- The successor state a rule describes: its store change, then the new control, block and continuation. -/
def State.next (s : State) (eff : Effect) (ctl : Ctl) (ctx : Ctx) (kont : List Frame) : State :=
  { s.applyEffect eff with ctl := ctl, ctx := ctx, kont := kont }

/-- The only element of a one-element list. -/
def single? : List Id → Option Id
  | [x] => some x
  | _ => none

/-- The three elements of a three-element list. -/
def triple? : List Id → Option (Id × Id × Id)
  | [a, b, c] => some (a, b, c)
  | _ => none

/-- The identity a label says was allocated. -/
def Label.allocId : Label → Option Id
  | .verifierAlloc i _ => some i
  | .alloc i _ => some i
  | _ => none

/-! ## The initial state -/

/-- Identities of the ambient objects, in heap order. -/
def verifierId : Id := 0

/-- The heap before the first step: the designated verifier, then `len`, `id`, `setattr`, `vars`. -/
def ambientHeap : List Entry :=
  [ { obj := .verifierFn, origin := .ambient },
    { obj := .builtin .len, origin := .ambient },
    { obj := .builtin .id, origin := .ambient },
    { obj := .builtin .setattr, origin := .ambient },
    { obj := .builtin .vars, origin := .ambient } ]

/-- The identity of an ambient builtin in `ambientHeap`. -/
def Builtin.ambientId : Builtin → Id
  | .len => 1
  | .id => 2
  | .setattr => 3
  | .vars => 4

/-- The state a program starts in: the module body to execute, the use expression waiting behind it. -/
def Program.initial (p : Program) : State :=
  { ctl := .exec p.body
    ctx := { kind := .module, env := [] }
    kont := [.modEnd p.useExpr]
    heap := ambientHeap
    cells := []
    globals := [] }

/-! ## Facts about the accessors (the frame lemmas every later pass over the rules rests on) -/

/-- Allocation gives the new object the next identity. -/
theorem obj_alloc_new (s : State) (o : Obj) (g : Origin) : (s.alloc o g).obj? s.nextId = some o := by
  simp [State.alloc, State.obj?, State.nextId]

/-- Allocation records the origin at the new identity. -/
theorem origin_alloc_new (s : State) (o : Obj) (g : Origin) : (s.alloc o g).origin? s.nextId = some g := by
  simp [State.alloc, State.origin?, State.nextId]

/-- Allocation leaves every earlier identity as it was. -/
theorem heap_alloc_old (s : State) (o : Obj) (g : Origin) (i : Id) (h : i < s.nextId) :
    (s.alloc o g).heap[i]? = s.heap[i]? := by
  simp only [State.nextId] at h
  simp [State.alloc, List.getElem?_append_left h]

/-- Allocation advances the counter by one. -/
theorem nextId_alloc (s : State) (o : Obj) (g : Origin) : (s.alloc o g).nextId = s.nextId + 1 := by
  simp [State.alloc, State.nextId]

/-- A namespace update keeps the heap's length. -/
theorem setObjAt_length (h : List Entry) (i : Nat) (o : Obj) : (setObjAt h i o).length = h.length := by
  induction h generalizing i with
  | nil => rfl
  | cons e es ih =>
    cases i with
    | zero => rfl
    | succ n => simp [setObjAt, ih]

/-- A namespace update never changes an origin. -/
theorem setObjAt_origin (h : List Entry) (i j : Nat) (o : Obj) :
    ((setObjAt h i o)[j]?).map Entry.origin = (h[j]?).map Entry.origin := by
  induction h generalizing i j with
  | nil => rfl
  | cons e es ih =>
    cases i with
    | zero => cases j <;> simp [setObjAt]
    | succ n =>
      cases j with
      | zero => simp [setObjAt]
      | succ m => simpa [setObjAt] using ih n m

/-- No store change shortens the heap. -/
theorem nextId_applyEffect_le (s : State) (eff : Effect) : s.nextId ≤ (s.applyEffect eff).nextId := by
  cases eff <;> simp [State.applyEffect, State.nextId, State.alloc, State.setObj, State.setCell,
    State.putGlobal, setObjAt_length]

/-- A store change keeps the origin of every identity that already has one. -/
theorem origin_applyEffect (s : State) (eff : Effect) (i : Id) (g : Origin) (h : s.origin? i = some g) :
    (s.applyEffect eff).origin? i = some g := by
  cases eff with
  | none => exact h
  | alloc o g' =>
    have hi : i < s.heap.length := by
      simp only [State.origin?] at h
      cases hq : s.heap[i]? with
      | none => simp [hq] at h
      | some e => exact (List.getElem?_eq_some_iff.mp hq).1
    simpa [State.applyEffect, State.origin?, State.alloc, List.getElem?_append_left hi] using h
  | setDict ns es =>
    simpa [State.applyEffect, State.origin?, State.setObj, setObjAt_origin] using h
  | setCell c v => exact h
  | putGlobal x v => exact h
  | newCells init => exact h

/-- Only an allocation gives an identity an origin it did not have: a verifier origin after a store change was
there before, or the change is the allocation of that identity with that origin. -/
theorem origin_applyEffect_inv (s : State) (eff : Effect) (i : Id) (g : Origin)
    (h : (s.applyEffect eff).origin? i = some g) :
    s.origin? i = some g ∨ ∃ o, eff = .alloc o g ∧ i = s.nextId := by
  cases eff with
  | none => exact Or.inl h
  | alloc o g' =>
    by_cases hi : i < s.heap.length
    · left
      simpa [State.applyEffect, State.origin?, State.alloc, List.getElem?_append_left hi] using h
    · right
      have hge : s.heap.length ≤ i := Nat.le_of_not_lt hi
      simp only [State.applyEffect, State.origin?, State.alloc, List.getElem?_append_right hge] at h
      cases hd : i - s.heap.length with
      | zero =>
        have hi' : i = s.nextId :=
          Nat.le_antisymm (Nat.sub_eq_zero_iff_le.mp hd) hge
        simp [hd] at h
        subst h
        exact ⟨o, rfl, hi'⟩
      | succ n => simp [hd] at h
  | setDict ns es =>
    left
    simpa [State.applyEffect, State.origin?, State.setObj, setObjAt_origin] using h
  | setCell c v => exact Or.inl h
  | putGlobal x v => exact Or.inl h
  | newCells init => exact Or.inl h

/-- The ambient heap holds no verifier allocation. -/
theorem ambient_no_verifier (i : Nat) : (ambientHeap[i]?).map Entry.origin ≠ some Origin.verifier := by
  match i with
  | 0 | 1 | 2 | 3 | 4 => simp [ambientHeap]
  | n + 5 => simp [ambientHeap]

/-- The control of a successor state is the one the rule names. -/
theorem next_ctl (s : State) (eff : Effect) (ctl : Ctl) (ctx : Ctx) (k : List Frame) :
    (s.next eff ctl ctx k).ctl = ctl := rfl

/-- The block of a successor state is the one the rule names. -/
theorem next_ctx (s : State) (eff : Effect) (ctl : Ctl) (ctx : Ctx) (k : List Frame) :
    (s.next eff ctl ctx k).ctx = ctx := rfl

/-- The continuation of a successor state is the one the rule names. -/
theorem next_kont (s : State) (eff : Effect) (ctl : Ctl) (ctx : Ctx) (k : List Frame) :
    (s.next eff ctl ctx k).kont = k := rfl

/-- The heap of a successor state is the heap after the rule's store change. -/
theorem next_heap (s : State) (eff : Effect) (ctl : Ctl) (ctx : Ctx) (k : List Frame) :
    (s.next eff ctl ctx k).heap = (s.applyEffect eff).heap := rfl

/-- The cells of a successor state are the cells after the rule's store change. -/
theorem next_cells (s : State) (eff : Effect) (ctl : Ctl) (ctx : Ctx) (k : List Frame) :
    (s.next eff ctl ctx k).cells = (s.applyEffect eff).cells := rfl

/-- The module names of a successor state are those after the rule's store change. -/
theorem next_globals (s : State) (eff : Effect) (ctl : Ctl) (ctx : Ctx) (k : List Frame) :
    (s.next eff ctl ctx k).globals = (s.applyEffect eff).globals := rfl

/-- Only the store change decides the origins of a successor state. -/
theorem next_origin (s : State) (eff : Effect) (ctl : Ctl) (ctx : Ctx) (k : List Frame) (i : Id) :
    (s.next eff ctl ctx k).origin? i = (s.applyEffect eff).origin? i := rfl

/-- Only the store change decides the allocation counter of a successor state. -/
theorem next_nextId (s : State) (eff : Effect) (ctl : Ctl) (ctx : Ctx) (k : List Frame) :
    (s.next eff ctl ctx k).nextId = (s.applyEffect eff).nextId := rfl

/-- A store change other than an allocation keeps the allocation counter. -/
theorem nextId_applyEffect_alloc (s : State) (o : Obj) (g : Origin) :
    (s.applyEffect (.alloc o g)).nextId = s.nextId + 1 := by
  simp [State.applyEffect, nextId_alloc]

/-- After a put, the key reads the value put. -/
theorem assocPut_lookup_self {β : Type} (es : List (String × β)) (k : String) (v : β) :
    (assocPut es k v).lookup k = some v := by
  induction es with
  | nil => simp [assocPut]
  | cons e rest ih =>
    obtain ⟨k', v'⟩ := e
    by_cases hk : k' = k
    · simp [assocPut, hk]
    · have hb : (k' == k) = false := by simpa using hk
      have hb' : (k == k') = false := by simpa using fun h : k = k' => hk h.symm
      simp [assocPut, hb, hb', List.lookup_cons, ih]

/-- A put leaves every other key as it was. -/
theorem assocPut_lookup_other {β : Type} (es : List (String × β)) (k k2 : String) (v : β) (hne : k2 ≠ k) :
    (assocPut es k v).lookup k2 = es.lookup k2 := by
  have hb2 : (k2 == k) = false := by simpa using hne
  induction es with
  | nil => simp [assocPut, hne]
  | cons e rest ih =>
    obtain ⟨k', v'⟩ := e
    by_cases hk : k' = k
    · subst hk
      simp [assocPut, List.lookup_cons, hb2]
    · have hb : (k' == k) = false := by simpa using hk
      simp [assocPut, hb, List.lookup_cons, ih]

/-- A name absent from the list has no cell in the scope numbered from it. -/
theorem mkScope_lookup_none (xs : List Ident) (base : Nat) (x : Ident) (h : xs.contains x = false) :
    (mkScope xs base).lookup x = none := by
  induction xs generalizing base with
  | nil => simp [mkScope]
  | cons y ys ih =>
    simp only [List.contains_cons, Bool.or_eq_false_iff] at h
    simp [mkScope, List.lookup_cons, h.1, ih (base + 1) h.2]

/-! # 2. The reference semantics

The static scope table, the classifiers, the eight sub-relations, then the relation of one step and of a run.
Nothing in this section mentions a definition of section 3. -/

namespace Ref

/-! ## Semantics: the static scope table (S-R4, S-R10, S-R15, S-R18)

Owned by the reference semantics. Which names a block binds is decided from the statement text, once per block; the
step relation reads the table when it opens a function activation (`fnLocals`) or a class body (`classBinds`,
`classNonlocals`). A lambda is a function whose body is one `return` of its expression. -/

/-- The `Name` targets of an assignment. -/
def targetNames : List Target → List Ident
  | [] => []
  | .name x :: ts => x :: targetNames ts
  | .attribute _ _ :: ts => targetNames ts
  | .subscript _ _ :: ts => targetNames ts

mutual
/-- The names one statement binds in its own block: `Name` targets, `def` and `class` names, through `If`
branches, never into a nested `def` or `class` body (S-R4, S-R15). -/
def stmtBinds : Stmt → List Ident
  | .functionDef name _ _ => [name]
  | .classDef name _ => [name]
  | .ret _ => []
  | .assign targets _ => targetNames targets
  | .expr _ => []
  | .nonlocal _ => []
  | .pass => []
  | .ifStmt _ body orelse => bindsList body ++ bindsList orelse

/-- `stmtBinds` over a block. -/
def bindsList : List Stmt → List Ident
  | [] => []
  | s :: ss => stmtBinds s ++ bindsList ss
end

mutual
/-- The names one statement declares `nonlocal` in its own block, through `If` branches (S-R10). -/
def stmtNonlocals : Stmt → List Ident
  | .functionDef _ _ _ => []
  | .classDef _ _ => []
  | .ret _ => []
  | .assign _ _ => []
  | .expr _ => []
  | .nonlocal names => names
  | .pass => []
  | .ifStmt _ body orelse => nonlocalsList body ++ nonlocalsList orelse

/-- `stmtNonlocals` over a block. -/
def nonlocalsList : List Stmt → List Ident
  | [] => []
  | s :: ss => stmtNonlocals s ++ nonlocalsList ss
end

/-- The locals of a function block: its parameters, then the names its body binds and does not declare
`nonlocal` (S-R4, S-R10). A name may occur twice; the first occurrence is the one every lookup finds. -/
def fnLocals (params : List Ident) (body : List Stmt) : List Ident :=
  params ++ (bindsList body).filter (fun x => !(nonlocalsList body).contains x)

/-- The names a class body binds in the class namespace (S-R15). -/
def classBinds (body : List Stmt) : List Ident :=
  (bindsList body).filter (fun x => !(nonlocalsList body).contains x)

/-- The names a class body declares `nonlocal`: a store to one of them writes a function cell (S-R10). -/
def classNonlocals (body : List Stmt) : List Ident :=
  nonlocalsList body

/-! ## Semantics: the classifiers K1-K19

Each is total. Every side condition of the step relation is an equation on one of them, and the last case of each
is the case the model gives no meaning. Each body is nested `match` on one scrutinee at a time, in the order of
the rule table; K13 and K14 match on their two operands together, as the table writes them. -/

/-- K1. The ambient object a free name stands for: the designated verifier `V` first, then the four builtins the
model gives a meaning; `none` for every other name (S-R12, S-R45). The numbers are the identities in
`ambientHeap`. -/
def ambientOf (V x : Ident) : Option Id :=
  match x == V with
  | true => some 0
  | false =>
    match x with
    | "len" => some 1
    | "id" => some 2
    | "setattr" => some 3
    | "vars" => some 4
    | _ => none

/-- K2. A read that goes to the module: the module's own binding, then the ambient names, else a name the model
gives no meaning (S-R1, S-R6, S-R12). -/
def readGlobal (V : Ident) (s : State) (x : Ident) : NameResult :=
  match s.globals.lookup x with
  | some v => .value v none
  | none =>
    match ambientOf V x with
    | some i => .value i none
    | none => .unmodelled

/-- K3. The cell a name has in a chain of function scopes: the innermost scope that holds the name (S-R7). -/
def chainCell (env : Env) (x : Ident) : Option CellId :=
  match env with
  | [] => none
  | sc :: rest =>
    match sc.lookup x with
    | some c => some c
    | none => chainCell rest x

/-- K4. A read through a chain of function scopes: the content of the name's cell (a value, an unbound cell, or
a cell the store does not hold), and the module read when no scope of the chain holds the name (S-R4, S-R9). -/
def readChain (V : Ident) (s : State) (env : Env) (x : Ident) : NameResult :=
  match chainCell env x with
  | some c =>
    match s.cell? c with
    | some (some v) => .value v (some c)
    | some none => .unbound
    | none => .unmodelled
  | none => readGlobal V s x

/-- K5. A name read in the current block. Module: the module read. Function: the chain read. Class body: the
class namespace first; on a miss, a name the class body binds goes to the module (it skips the function cells),
and any other name goes through the chain of the enclosing functions (S-R16, S-R17, S-R18). -/
def readName (V : Ident) (s : State) (x : Ident) : NameResult :=
  match s.ctx.kind with
  | .module => readGlobal V s x
  | .function => readChain V s s.ctx.env x
  | .classBody ns b _ =>
    match dictOf (s.obj? ns) with
    | none => .unmodelled
    | some es =>
      match es.lookup x with
      | some v => .value v none
      | none =>
        match b.contains x with
        | true => readGlobal V s x
        | false => readChain V s s.ctx.env x

/-- K6. The cell a name store writes: the name's cell in the chain, when the cell store holds it (S-R5, S-R10,
S-R11). -/
def cellTarget (s : State) (env : Env) (x : Ident) : Option CellId :=
  match chainCell env x with
  | some c =>
    match decide (c < s.cells.length) with
    | true => some c
    | false => none
  | none => none

/-- K7. The object is a payload-carrying primitive: a constant, or the result of a comparison, an arithmetic
step, a unary step or a builtin. -/
def isPrimObj (o : Option Obj) : Bool :=
  match o with
  | some (.constant _) => true
  | some .prim => true
  | _ => false

/-- K8. The object is present and is not a verifier result: the model gives its truth value and its length a
meaning (no dispatch on a verifier result). -/
def plainObj (o : Option Obj) : Bool :=
  match o with
  | none => false
  | some .vresult => false
  | some _ => true

/-- K9. An attribute load on the value `v`. A class: its own namespace, and a miss is outside the model (the
metaclass is consulted next). An instance: its namespace, then its class's namespace, where a function found is a
method to bind, the verifier found is outside the model, and a miss in both raises. Every other shape is outside
the model (N-R2, N-R4, N-R5, N-R6, N-R9, N-R10). -/
def attrCase (s : State) (v : Id) (a : Ident) : AttrCase :=
  match s.obj? v with
  | some (.cls _ cn) =>
    match dictOf (s.obj? cn) with
    | some ces =>
      match ces.lookup a with
      | some w => .clsSlot cn w
      | none => .out
    | none => .out
  | some (.inst c ns) =>
    match dictOf (s.obj? ns) with
    | some es =>
      match es.lookup a with
      | some w => .instSlot ns w
      | none =>
        match s.obj? c with
        | some (.cls _ cn) =>
          match dictOf (s.obj? cn) with
          | some ces =>
            match ces.lookup a with
            | some w =>
              match s.obj? w with
              | some (.func _ _ _) => .method ns cn w
              | some .verifierFn => .out
              | some _ => .viaClass ns cn w
              | none => .out
            | none => .instMiss ns cn
          | none => .out
        | _ => .out
    | none => .out
  | _ => .out

/-- K10. The namespace an attribute store on the value `v` writes, with its entries: the instance's
own namespace, or the class's (N-R3, N-R7). -/
def nsTarget (s : State) (v : Id) : Option (Id × List (String × Id)) :=
  match s.obj? v with
  | some (.inst _ ns) =>
    match dictOf (s.obj? ns) with
    | some es => some (ns, es)
    | none => none
  | some (.cls _ ns) =>
    match dictOf (s.obj? ns) with
    | some es => some (ns, es)
    | none => none
  | _ => none

/-- K11. A subscript load: the base `b` is a dictionary and the key `v` is a `str` constant; the key is present
or absent. Every other base or key is outside the model (N-R19). -/
def subCase (s : State) (b v : Id) : SubCase :=
  match dictOf (s.obj? b) with
  | some es =>
    match strKey (s.obj? v) with
    | some key =>
      match es.lookup key with
      | some w => .hit key w
      | none => .miss key
    | none => .out
  | none => .out

/-- K12. The slot a subscript store writes: the `str` key and the entries of the dictionary `b` (N-R21). -/
def subTarget (s : State) (b v : Id) : Option (String × List (String × Id)) :=
  match dictOf (s.obj? b) with
  | some es =>
    match strKey (s.obj? v) with
    | some key => some (key, es)
    | none => none
  | none => none

/-- K13. The two operands of `Add`. Two sequences: of one kind that concatenates (list, tuple), the joined
items; of two kinds or two sets, a raise. Two payload-carrying primitives: an arithmetic step. Every other pair is
outside the model (S-R35, N-R39). -/
def addCase (o1 o2 : Option Obj) : AddCase :=
  match o1, o2 with
  | some (.seq q a), some (.seq q' b) =>
    match q == q', q with
    | true, .list => .seqs q (a ++ b)
    | true, .tuple => .seqs q (a ++ b)
    | _, _ => .seqRaise
  | _, _ =>
    match isPrimObj o1, isPrimObj o2 with
    | true, true => .prims
    | _, _ => .out

/-- K14. The model gives a comparison of the two operands a meaning: two payload-carrying primitives under any
operator, or a membership test of a primitive in a dictionary (S-R36). -/
def comparable (op : CmpOperator) (o1 o2 : Option Obj) : Bool :=
  match isPrimObj o1, isPrimObj o2 with
  | true, true => true
  | _, _ =>
    match op, isPrimObj o1, o2 with
    | .isIn, true, some (.dict _) => true
    | .notIn, true, some (.dict _) => true
    | _, _, _ => false

/-- K15. The value may be an element of a display of this kind: a set holds only payload-carrying primitives
(hashing anything else is outside the model); a list or a tuple holds any value (S-R42). -/
def elemOk (q : SeqKind) (o : Option Obj) : Bool :=
  match q with
  | .set => isPrimObj o
  | .list => true
  | .tuple => true

/-- K16. Every argument of a call is a payload-carrying primitive. -/
def allPrims (s : State) (args : List Id) : Bool :=
  args.all (fun i => isPrimObj (s.obj? i))

/-- K17. The slot `setattr(o, key, _)` writes: the namespace of `o` with its entries, and the `str` key when it
is not a double-underscore name (N-R16, N-R33). -/
def setattrTarget (s : State) (o key : Id) : Option (Id × List (String × Id) × String) :=
  match nsTarget s o with
  | some (ns, es) =>
    match strKey (s.obj? key) with
    | some a =>
      match a.startsWith "__" with
      | false => some (ns, es, a)
      | true => none
    | none => none
  | none => none

/-- K18. What `vars` returns: the namespace of its one argument when that is an instance (N-R11, N-R12,
N-R14). -/
def varsTarget (s : State) (args : List Id) : Option Id :=
  match single? args with
  | some o =>
    match s.obj? o with
    | some (.inst _ ns) => some ns
    | _ => none
  | none => none

/-- K19. Calling the object raises: a constant, a primitive, a dictionary, a sequence or an instance (S-R26). -/
def notCallable (o : Option Obj) : Bool :=
  match o with
  | some (.constant _) => true
  | some .prim => true
  | some (.dict _) => true
  | some (.seq _ _) => true
  | some (.inst _ _) => true
  | _ => false

/-! ## Semantics: four of the eight sub-relations of the reference step relation

`RuleEval` (an expression is about to be evaluated), `RuleExec` (a block of statements is about to be executed),
`RuleAssign` (a value is being stored to a list of targets) and `RuleMisc` (the three one-step controls).

Each relation holds of a state `s`, the label of the step, its one store change, and the control, block and
continuation of the successor state. One constructor per row of the rule table. In every constructor the state
`s` is a variable; the premises are the control equation `hc`, then the continuation equation `hk` when the rule
takes the top frame, then the classifier equations `h1`, `h2`, `h3` in the table's order. The label, the store
change, the control, the block and the continuation of every conclusion are each a constructor application,
a variable or a projection of `s`. Where the table is silent the block is `s.ctx`, the store change is `.none`,
the label is `.tau`, and the continuation is `s.kont` (or `k` when the top frame is taken). An allocation carries
the label `.alloc s.nextId cause` and the new identity is `s.nextId`.

The rows A-DONE .. A-SUB are spelled `assignDone` .. `assignSub`: the group word in full, where the other
groups keep their letter (`eNameCell`, `xDef`, `mBind`). -/

/-- The step rules whose control is `.eval e`: one rule per expression shape, and four rules for a name read,
split on what the name-read classifier `readName` answers. This is the only sub-relation that mentions the
designated verifier's name `V` (through `readName`). -/
inductive RuleEval (V : Ident) : State → Label → Effect → Ctl → Ctx → List Frame → Prop where
  /-- E-NAME-CELL (S-R7, S-R16, S-R17). A name whose value comes from a function cell: the value is returned and
  the label names the cell read. -/
  | eNameCell {s : State} {x : Ident} {v : Id} {c : CellId}
      (hc : s.ctl = .eval (.name x))
      (h1 : readName V s x = .value v (some c)) :
      RuleEval V s (.cellRead c v) .none (.ret v) s.ctx s.kont
  /-- E-NAME-GLOBAL (S-R1, S-R6, S-R12, S-R45). A name whose value comes from the module, the ambient names or a
  class namespace: the value is returned. -/
  | eNameGlobal {s : State} {x : Ident} {v : Id}
      (hc : s.ctl = .eval (.name x))
      (h1 : readName V s x = .value v none) :
      RuleEval V s .tau .none (.ret v) s.ctx s.kont
  /-- E-NAME-UNBOUND (S-R2, S-R9). A name whose cell holds no value yet: the read raises. -/
  | eNameUnbound {s : State} {x : Ident}
      (hc : s.ctl = .eval (.name x))
      (h1 : readName V s x = .unbound) :
      RuleEval V s .tau .none .raised s.ctx s.kont
  /-- E-NAME-OUT (S-R12, S-R45). A name the model gives no meaning: the run leaves the model. -/
  | eNameOut {s : State} {x : Ident}
      (hc : s.ctl = .eval (.name x))
      (h1 : readName V s x = .unmodelled) :
      RuleEval V s .tau .none .outside s.ctx s.kont
  /-- E-CONST (N-R37). A constant: a new constant object is allocated and returned. -/
  | eConst {s : State} {c : Const}
      (hc : s.ctl = .eval (.constant c)) :
      RuleEval V s (.alloc s.nextId .constant) (.alloc (.constant c) (.other .constant)) (.ret s.nextId)
        s.ctx s.kont
  /-- E-ATTR (S-R34). An attribute load: evaluate the object expression first. -/
  | eAttr {s : State} {e1 : Expr} {a : Ident}
      (hc : s.ctl = .eval (.attribute e1 a)) :
      RuleEval V s .tau .none (.eval e1) s.ctx (.attrK a :: s.kont)
  /-- E-SUB (S-R43). A subscript load: evaluate the base expression first. -/
  | eSub {s : State} {e1 : Expr} {e2 : Expr}
      (hc : s.ctl = .eval (.subscript e1 e2)) :
      RuleEval V s .tau .none (.eval e1) s.ctx (.subK1 e2 :: s.kont)
  /-- E-LAMBDA (S-R30, S-R7). A lambda: a new function object whose body is one `return` of the expression,
  capturing the function scopes the current block can see. -/
  | eLambda {s : State} {args : Arguments} {b : Expr}
      (hc : s.ctl = .eval (.lambda args b)) :
      RuleEval V s (.alloc s.nextId .function)
        (.alloc (.func args.names [.ret (some b)] s.ctx.env) (.other .function)) (.ret s.nextId) s.ctx s.kont
  /-- E-CALL (S-R34). A call: evaluate the callee expression first. -/
  | eCall {s : State} {f : Expr} {args : List Expr}
      (hc : s.ctl = .eval (.call f args)) :
      RuleEval V s .tau .none (.eval f) s.ctx (.callFnK args :: s.kont)
  /-- E-BINOP (S-R35). An addition: evaluate the left operand first. -/
  | eBinop {s : State} {l : Expr} {r : Expr}
      (hc : s.ctl = .eval (.binOp l .add r)) :
      RuleEval V s .tau .none (.eval l) s.ctx (.binK1 r :: s.kont)
  /-- E-CMP (S-R36). A comparison chain: evaluate the leftmost operand first. -/
  | eCmp {s : State} {l : Expr} {ops : List CmpOperator} {cs : List Expr}
      (hc : s.ctl = .eval (.compare l ops cs)) :
      RuleEval V s .tau .none (.eval l) s.ctx (.cmpK1 ops cs :: s.kont)
  /-- E-LIST0 (S-R42). An empty list display: a new empty list is allocated and returned. -/
  | eList0 {s : State}
      (hc : s.ctl = .eval (.list [])) :
      RuleEval V s (.alloc s.nextId .display) (.alloc (.seq .list []) (.other .display)) (.ret s.nextId)
        s.ctx s.kont
  /-- E-TUPLE0 (S-R42). An empty tuple display: a new empty tuple is allocated and returned. -/
  | eTuple0 {s : State}
      (hc : s.ctl = .eval (.tuple [])) :
      RuleEval V s (.alloc s.nextId .display) (.alloc (.seq .tuple []) (.other .display)) (.ret s.nextId)
        s.ctx s.kont
  /-- E-SET0 (S-R42). An empty set display: a new empty set is allocated and returned. -/
  | eSet0 {s : State}
      (hc : s.ctl = .eval (.set [])) :
      RuleEval V s (.alloc s.nextId .display) (.alloc (.seq .set []) (.other .display)) (.ret s.nextId)
        s.ctx s.kont
  /-- E-LIST (S-R42). A list display with elements: evaluate the first element. -/
  | eList {s : State} {e1 : Expr} {es : List Expr}
      (hc : s.ctl = .eval (.list (e1 :: es))) :
      RuleEval V s .tau .none (.eval e1) s.ctx (.seqK .list [] es :: s.kont)
  /-- E-TUPLE (S-R42). A tuple display with elements: evaluate the first element. -/
  | eTuple {s : State} {e1 : Expr} {es : List Expr}
      (hc : s.ctl = .eval (.tuple (e1 :: es))) :
      RuleEval V s .tau .none (.eval e1) s.ctx (.seqK .tuple [] es :: s.kont)
  /-- E-SET (S-R42). A set display with elements: evaluate the first element. -/
  | eSet {s : State} {e1 : Expr} {es : List Expr}
      (hc : s.ctl = .eval (.set (e1 :: es))) :
      RuleEval V s .tau .none (.eval e1) s.ctx (.seqK .set [] es :: s.kont)
  /-- E-DICT0 (S-R42). An empty dictionary display: a new empty dictionary is allocated and returned. -/
  | eDict0 {s : State}
      (hc : s.ctl = .eval (.dict [] [])) :
      RuleEval V s (.alloc s.nextId .display) (.alloc (.dict []) (.other .display)) (.ret s.nextId)
        s.ctx s.kont
  /-- E-DICT (S-R42). A dictionary display with entries: evaluate the first key. -/
  | eDict {s : State} {k1 : Expr} {ks : List Expr} {v1 : Expr} {vs : List Expr}
      (hc : s.ctl = .eval (.dict (k1 :: ks) (v1 :: vs))) :
      RuleEval V s .tau .none (.eval k1) s.ctx (.dictKeyK [] v1 ks vs :: s.kont)
  /-- E-UNARY (S-R39). A unary operation: evaluate the operand. -/
  | eUnary {s : State} {op : UnaryOperator} {e1 : Expr}
      (hc : s.ctl = .eval (.unaryOp op e1)) :
      RuleEval V s .tau .none (.eval e1) s.ctx (.unaryK op :: s.kont)
  /-- E-BOOL (S-R37). An `and` / `or` chain: evaluate the first operand. -/
  | eBool {s : State} {op : BoolOperator} {e1 : Expr} {es : List Expr}
      (hc : s.ctl = .eval (.boolOp op (e1 :: es))) :
      RuleEval V s .tau .none (.eval e1) s.ctx (.boolK op es :: s.kont)
  /-- E-IFEXP (S-R40). A conditional expression: evaluate the test. -/
  | eIfexp {s : State} {t : Expr} {b : Expr} {o : Expr}
      (hc : s.ctl = .eval (.ifExp t b o)) :
      RuleEval V s .tau .none (.eval t) s.ctx (.ifExpK b o :: s.kont)

/-- The step rules whose control is `.exec ss`: one rule per statement at the head of the block, and three rules
for an empty block, split on the frame that ends it (a function activation, a class body, the module). -/
inductive RuleExec : State → Label → Effect → Ctl → Ctx → List Frame → Prop where
  /-- X-DEF (S-R3, S-R24). A `def`: a new function object capturing the function scopes the current block can
  see, then the name is bound like an assignment target. -/
  | xDef {s : State} {n : Ident} {args : Arguments} {body : List Stmt} {rest : List Stmt}
      (hc : s.ctl = .exec (.functionDef n args body :: rest)) :
      RuleExec s (.alloc s.nextId .function) (.alloc (.func args.names body s.ctx.env) (.other .function))
        (.assign s.nextId [.name n] rest) s.ctx s.kont
  /-- X-CLASS (S-R14, S-R18). A `class`: a new namespace dictionary; the body runs in a class-body block that
  sees the function scopes of the enclosing block, with a frame that builds the class when the body ends. -/
  | xClass {s : State} {n : Ident} {body : List Stmt} {rest : List Stmt}
      (hc : s.ctl = .exec (.classDef n body :: rest)) :
      RuleExec s (.alloc s.nextId .classNs) (.alloc (.dict []) (.other .classNs)) (.exec body)
        { kind := .classBody s.nextId (classBinds body) (classNonlocals body), env := s.ctx.env }
        (.classEnd n s.nextId s.ctx rest :: s.kont)
  /-- X-RET (S-R27). `return e`: evaluate the expression, then return its value. -/
  | xRet {s : State} {e : Expr} {rest : List Stmt}
      (hc : s.ctl = .exec (.ret (some e) :: rest)) :
      RuleExec s .tau .none (.eval e) s.ctx (.retK :: s.kont)
  /-- X-RET-NONE (S-R27). A bare `return`: evaluate the constant `None`, then return it. -/
  | xRetNone {s : State} {rest : List Stmt}
      (hc : s.ctl = .exec (.ret none :: rest)) :
      RuleExec s .tau .none (.eval (.constant .none)) s.ctx (.retK :: s.kont)
  /-- X-ASSIGN (S-R32). An assignment: evaluate the right-hand side, then store it to the targets in order. -/
  | xAssign {s : State} {ts : List Target} {e : Expr} {rest : List Stmt}
      (hc : s.ctl = .exec (.assign ts e :: rest)) :
      RuleExec s .tau .none (.eval e) s.ctx (.assignK ts rest :: s.kont)
  /-- X-EXPR (S-R44). An expression statement: evaluate the expression, then drop its value. -/
  | xExpr {s : State} {e : Expr} {rest : List Stmt}
      (hc : s.ctl = .exec (.expr e :: rest)) :
      RuleExec s .tau .none (.eval e) s.ctx (.discardK rest :: s.kont)
  /-- X-NONLOCAL (S-R10). A `nonlocal` statement does nothing when it runs: its effect is in the scope table. -/
  | xNonlocal {s : State} {xs : List Ident} {rest : List Stmt}
      (hc : s.ctl = .exec (.nonlocal xs :: rest)) :
      RuleExec s .tau .none (.exec rest) s.ctx s.kont
  /-- X-PASS. `pass` does nothing. -/
  | xPass {s : State} {rest : List Stmt}
      (hc : s.ctl = .exec (.pass :: rest)) :
      RuleExec s .tau .none (.exec rest) s.ctx s.kont
  /-- X-IF (S-R41). An `if` statement: evaluate the test. -/
  | xIf {s : State} {t : Expr} {b : List Stmt} {o : List Stmt} {rest : List Stmt}
      (hc : s.ctl = .exec (.ifStmt t b o :: rest)) :
      RuleExec s .tau .none (.eval t) s.ctx (.ifK b o rest :: s.kont)
  /-- X-END-CALL (S-R27). A function body that ends with no `return`: the caller's block comes back and the
  call's value is the constant `None`, evaluated there. -/
  | xEndCall {s : State} {fn : Id} {saved : Ctx} {k : List Frame}
      (hc : s.ctl = .exec [])
      (hk : s.kont = .callRet fn saved :: k) :
      RuleExec s .tau .none (.eval (.constant .none)) saved k
  /-- X-END-CLASS (S-R19, N-R8). A class body that ends: the class object is allocated over the body's
  namespace, the enclosing block comes back, and the class name is bound there like an assignment target. -/
  | xEndClass {s : State} {n : Ident} {ns : Id} {saved : Ctx} {rest : List Stmt} {k : List Frame}
      (hc : s.ctl = .exec [])
      (hk : s.kont = .classEnd n ns saved rest :: k) :
      RuleExec s (.alloc s.nextId .classObj) (.alloc (.cls n ns) (.other .classObj))
        (.assign s.nextId [.name n] rest) saved k
  /-- X-END-MODULE (the use point). The module body that ends: evaluate the use expression, with the use frame
  waiting for its value. -/
  | xEndModule {s : State} {e : Expr} {k : List Frame}
      (hc : s.ctl = .exec [])
      (hk : s.kont = .modEnd e :: k) :
      RuleExec s .tau .none (.eval e) s.ctx (.useK :: k)

/-- The step rules whose control is `.assign v ts rest`: the value `v` is stored to the first target of `ts`.
A `Name` target is split on the kind of the current block; an attribute or subscript target evaluates its object
expression first. -/
inductive RuleAssign : State → Label → Effect → Ctl → Ctx → List Frame → Prop where
  /-- A-DONE. No target is left: go on with the rest of the block. -/
  | assignDone {s : State} {v : Id} {rest : List Stmt}
      (hc : s.ctl = .assign v [] rest) :
      RuleAssign s .tau .none (.exec rest) s.ctx s.kont
  /-- A-NAME-MODULE (S-R1). A name stored at module level binds the module name. -/
  | assignNameModule {s : State} {v : Id} {x : Ident} {ts : List Target} {rest : List Stmt}
      (hc : s.ctl = .assign v (.name x :: ts) rest)
      (h1 : s.ctx.kind = .module) :
      RuleAssign s (.globalWrite x v) (.putGlobal x v) (.assign v ts rest) s.ctx s.kont
  /-- A-NAME-FN (S-R5, S-R10). A name stored in a function block writes the name's cell in the chain of function
  scopes: the activation's own cell, or an enclosing one for a `nonlocal` name. -/
  | assignNameFn {s : State} {v : Id} {x : Ident} {ts : List Target} {rest : List Stmt} {c : CellId}
      (hc : s.ctl = .assign v (.name x :: ts) rest)
      (h1 : s.ctx.kind = .function)
      (h2 : cellTarget s s.ctx.env x = some c) :
      RuleAssign s (.cellWrite c v) (.setCell c v) (.assign v ts rest) s.ctx s.kont
  /-- A-NAME-FN-OUT (S-R11). A name stored in a function block with no cell to write: the run leaves the
  model. -/
  | assignNameFnOut {s : State} {v : Id} {x : Ident} {ts : List Target} {rest : List Stmt}
      (hc : s.ctl = .assign v (.name x :: ts) rest)
      (h1 : s.ctx.kind = .function)
      (h2 : cellTarget s s.ctx.env x = none) :
      RuleAssign s .tau .none .outside s.ctx s.kont
  /-- A-NAME-CLASS (S-R15). A name stored in a class body, not declared `nonlocal` there, is put in the class
  namespace. -/
  | assignNameClass {s : State} {v : Id} {x : Ident} {ts : List Target} {rest : List Stmt} {ns : Id}
      {b : List Ident} {nl : List Ident} {es : List (String × Id)}
      (hc : s.ctl = .assign v (.name x :: ts) rest)
      (h1 : s.ctx.kind = .classBody ns b nl)
      (h2 : nl.contains x = false)
      (h3 : dictOf (s.obj? ns) = some es) :
      RuleAssign s (.slotStore ns x v) (.setDict ns (assocPut es x v)) (.assign v ts rest) s.ctx s.kont
  /-- A-NAME-CLASS-NL (S-R10). A name stored in a class body that declares it `nonlocal` writes the name's cell
  in the chain of the enclosing function scopes. -/
  | assignNameClassNl {s : State} {v : Id} {x : Ident} {ts : List Target} {rest : List Stmt} {ns : Id}
      {b : List Ident} {nl : List Ident} {c : CellId}
      (hc : s.ctl = .assign v (.name x :: ts) rest)
      (h1 : s.ctx.kind = .classBody ns b nl)
      (h2 : nl.contains x = true)
      (h3 : cellTarget s s.ctx.env x = some c) :
      RuleAssign s (.cellWrite c v) (.setCell c v) (.assign v ts rest) s.ctx s.kont
  /-- A-NAME-CLASS-NL-OUT (S-R11). A name stored in a class body that declares it `nonlocal`, with no cell to
  write: the run leaves the model. -/
  | assignNameClassNlOut {s : State} {v : Id} {x : Ident} {ts : List Target} {rest : List Stmt} {ns : Id}
      {b : List Ident} {nl : List Ident}
      (hc : s.ctl = .assign v (.name x :: ts) rest)
      (h1 : s.ctx.kind = .classBody ns b nl)
      (h2 : nl.contains x = true)
      (h3 : cellTarget s s.ctx.env x = none) :
      RuleAssign s .tau .none .outside s.ctx s.kont
  /-- A-ATTR (S-R33). An attribute target: evaluate the object expression, then store. -/
  | assignAttr {s : State} {v : Id} {e : Expr} {a : Ident} {ts : List Target} {rest : List Stmt}
      (hc : s.ctl = .assign v (.attribute e a :: ts) rest) :
      RuleAssign s .tau .none (.eval e) s.ctx (.storeAttrK a v ts rest :: s.kont)
  /-- A-SUB (S-R33). A subscript target: evaluate the base expression, then the key, then store. -/
  | assignSub {s : State} {v : Id} {e1 : Expr} {e2 : Expr} {ts : List Target} {rest : List Stmt}
      (hc : s.ctl = .assign v (.subscript e1 e2 :: ts) rest) :
      RuleAssign s .tau .none (.eval e1) s.ctx (.storeSubK1 e2 v ts rest :: s.kont)

/-- The step rules of the three one-step controls: bind a method to its receiver, build an instance over the
dictionary allocated for it, and hand a returned value back to the caller's block. -/
inductive RuleMisc : State → Label → Effect → Ctl → Ctx → List Frame → Prop where
  /-- M-BIND (N-R4). A method read through an instance: a new bound-method object per read. -/
  | mBind {s : State} {r : Id} {f : Id}
      (hc : s.ctl = .bindMethod r f) :
      RuleMisc s (.alloc s.nextId .boundMethod) (.alloc (.bound r f) (.other .boundMethod)) (.ret s.nextId)
        s.ctx s.kont
  /-- M-INST (N-R1). A class called with no argument: a new instance over the namespace just allocated. -/
  | mInst {s : State} {c : Id} {ns : Id}
      (hc : s.ctl = .mkInst c ns) :
      RuleMisc s (.alloc s.nextId .instance) (.alloc (.inst c ns) (.other .instance)) (.ret s.nextId)
        s.ctx s.kont
  /-- M-RETURN (S-R27). A returned value with the activation's frame on top: the caller's block comes back and
  the value is the call's value. The reference moves; nothing is allocated. -/
  | mReturn {s : State} {v : Id} {fn : Id} {saved : Ctx} {k : List Frame}
      (hc : s.ctl = .returning v)
      (hk : s.kont = .callRet fn saved :: k) :
      RuleMisc s .tau .none (.ret v) saved k

/-! ## Semantics: the rules for a returned value (sections 3.2, 3.3, 3.4)

The control holds a value `v` (`s.ctl = .ret v`) and the top continuation frame says what to do with it
(`s.kont = f :: k`). Every rule here consumes that frame. The 58 rules are three sub-relations, split by the kind
of frame: `RuleRetA` (attribute and subscript loads, call assembly, `Add`, comparison), `RuleRetB` (displays, the
unary and boolean operators, the conditional expression) and `RuleRetS` (the statement frames).

Form of every constructor. The state `s` is a variable. The premises are `hc` (the control), `hk` (the frame
consumed), then the classifier equation `h1` when the rule has a side condition. The indices of the conclusion
are the source state, the label, the store change, then the control, block and continuation of the successor;
each of the last five is a constructor application, a variable or a projection of `s`. Unless a rule says
otherwise the label is `tau`, the store change is `none`, the block is `s.ctx` and the continuation is `k`.
"Allocates `o` as `c`" is the store change `alloc o (other c)` under the label `alloc s.nextId c`; the new
identity is `s.nextId`. Two rules with the same premises are a choice the machine does not decide: an operation
on primitives may raise, and a truth test may go either way. -/

/-- The step rules for a returned value whose top frame is an attribute load, a subscript load (N-R19), a call
under assembly (S-R34), an `Add` (S-R35, N-R39) or a comparison (S-R36): section 3.2, 26 rules. -/
inductive RuleRetA : State → Label → Effect → Ctl → Ctx → List Frame → Prop where
  /-- R-ATTR-INST. The attribute is in the instance's own namespace `ns`: the value found is returned. -/
  | rAttrInst {s : State} {v : Id} {k : List Frame} {a : Ident} {ns w : Id}
      (hc : s.ctl = .ret v) (hk : s.kont = .attrK a :: k) (h1 : attrCase s v a = .instSlot ns w) :
      RuleRetA s (.nsRead ns a w []) .none (.ret w) s.ctx k
  /-- R-ATTR-INST-CLS. Missed in the instance namespace `ns`, found in the class namespace `cn`: the value found
  is returned as it is. -/
  | rAttrInstCls {s : State} {v : Id} {k : List Frame} {a : Ident} {ns cn w : Id}
      (hc : s.ctl = .ret v) (hk : s.kont = .attrK a :: k) (h1 : attrCase s v a = .viaClass ns cn w) :
      RuleRetA s (.nsRead cn a w [ns]) .none (.ret w) s.ctx k
  /-- R-ATTR-INST-METH. The same lookup finds a function: the next step binds it to the instance `v`. -/
  | rAttrInstMeth {s : State} {v : Id} {k : List Frame} {a : Ident} {ns cn w : Id}
      (hc : s.ctl = .ret v) (hk : s.kont = .attrK a :: k) (h1 : attrCase s v a = .method ns cn w) :
      RuleRetA s (.nsRead cn a w [ns]) .none (.bindMethod v w) s.ctx k
  /-- R-ATTR-INST-MISS. The instance namespace and the class namespace both miss: the load raises. -/
  | rAttrInstMiss {s : State} {v : Id} {k : List Frame} {a : Ident} {ns cn : Id}
      (hc : s.ctl = .ret v) (hk : s.kont = .attrK a :: k) (h1 : attrCase s v a = .instMiss ns cn) :
      RuleRetA s (.nsMiss [ns, cn] a) .none .raised s.ctx k
  /-- R-ATTR-CLS. The value is a class and the attribute is in its own namespace `cn`: the value found is
  returned, a function as the function itself (N-R5). -/
  | rAttrCls {s : State} {v : Id} {k : List Frame} {a : Ident} {cn w : Id}
      (hc : s.ctl = .ret v) (hk : s.kont = .attrK a :: k) (h1 : attrCase s v a = .clsSlot cn w) :
      RuleRetA s (.nsRead cn a w []) .none (.ret w) s.ctx k
  /-- R-ATTR-OUT. Every other attribute load is outside the model: a miss on a class, the verifier found through
  an instance, an attribute of any other kind of object, a missing object. -/
  | rAttrOut {s : State} {v : Id} {k : List Frame} {a : Ident}
      (hc : s.ctl = .ret v) (hk : s.kont = .attrK a :: k) (h1 : attrCase s v a = .out) :
      RuleRetA s .tau .none .outside s.ctx k
  /-- R-SUB1. The base of a subscript load is evaluated: evaluate the key, keeping the base. -/
  | rSub1 {s : State} {v : Id} {k : List Frame} {e2 : Expr}
      (hc : s.ctl = .ret v) (hk : s.kont = .subK1 e2 :: k) :
      RuleRetA s .tau .none (.eval e2) s.ctx (.subK2 v :: k)
  /-- R-SUB. The base `b` is a dictionary and the key is a `str` constant it holds: the value found is
  returned. -/
  | rSub {s : State} {v : Id} {k : List Frame} {b : Id} {key : String} {w : Id}
      (hc : s.ctl = .ret v) (hk : s.kont = .subK2 b :: k) (h1 : subCase s b v = .hit key w) :
      RuleRetA s (.nsRead b key w []) .none (.ret w) s.ctx k
  /-- R-SUB-MISS. The dictionary `b` does not hold the `str` key: the load raises. -/
  | rSubMiss {s : State} {v : Id} {k : List Frame} {b : Id} {key : String}
      (hc : s.ctl = .ret v) (hk : s.kont = .subK2 b :: k) (h1 : subCase s b v = .miss key) :
      RuleRetA s (.nsMiss [b] key) .none .raised s.ctx k
  /-- R-SUB-OUT. A subscript load on any other base, or with any other key, is outside the model. -/
  | rSubOut {s : State} {v : Id} {k : List Frame} {b : Id}
      (hc : s.ctl = .ret v) (hk : s.kont = .subK2 b :: k) (h1 : subCase s b v = .out) :
      RuleRetA s .tau .none .outside s.ctx k
  /-- R-CALLFN0. The callee is evaluated and the call has no argument: call it. -/
  | rCallfn0 {s : State} {v : Id} {k : List Frame}
      (hc : s.ctl = .ret v) (hk : s.kont = .callFnK [] :: k) :
      RuleRetA s .tau .none (.call v [] false) s.ctx k
  /-- R-CALLFN. The callee is evaluated: evaluate the first argument. The frame keeps the callee and whether the
  second argument of the call is a `str` literal. -/
  | rCallfn {s : State} {v : Id} {k : List Frame} {e : Expr} {es : List Expr}
      (hc : s.ctl = .ret v) (hk : s.kont = .callFnK (e :: es) :: k) :
      RuleRetA s .tau .none (.eval e) s.ctx (.callArgsK v [] es (keyLitOf (e :: es)) :: k)
  /-- R-CALLARG. An argument is evaluated and another follows: evaluate it, left to right. -/
  | rCallarg {s : State} {v : Id} {k : List Frame} {fn : Id} {done : List Id} {e : Expr} {es : List Expr}
      {kl : Bool}
      (hc : s.ctl = .ret v) (hk : s.kont = .callArgsK fn done (e :: es) kl :: k) :
      RuleRetA s .tau .none (.eval e) s.ctx (.callArgsK fn (done ++ [v]) es kl :: k)
  /-- R-CALLARG-LAST. The last argument is evaluated: call the callee with the argument values in order. -/
  | rCallargLast {s : State} {v : Id} {k : List Frame} {fn : Id} {done : List Id} {kl : Bool}
      (hc : s.ctl = .ret v) (hk : s.kont = .callArgsK fn done [] kl :: k) :
      RuleRetA s .tau .none (.call fn (done ++ [v]) kl) s.ctx k
  /-- R-BIN1. The left operand of `Add` is evaluated: evaluate the right operand, keeping the left. -/
  | rBin1 {s : State} {v : Id} {k : List Frame} {r : Expr}
      (hc : s.ctl = .ret v) (hk : s.kont = .binK1 r :: k) :
      RuleRetA s .tau .none (.eval r) s.ctx (.binK2 v :: k)
  /-- R-ADD-SEQ. Two lists or two tuples: allocates a sequence of that kind holding the joined items, as a
  display. -/
  | rAddSeq {s : State} {v : Id} {k : List Frame} {l : Id} {q : SeqKind} {items : List Id}
      (hc : s.ctl = .ret v) (hk : s.kont = .binK2 l :: k)
      (h1 : addCase (s.obj? l) (s.obj? v) = .seqs q items) :
      RuleRetA s (.alloc s.nextId .display) (.alloc (.seq q items) (.other .display)) (.ret s.nextId) s.ctx k
  /-- R-ADD-SEQ-RAISE. Two sequences of different kinds, or two sets: the addition raises. -/
  | rAddSeqRaise {s : State} {v : Id} {k : List Frame} {l : Id}
      (hc : s.ctl = .ret v) (hk : s.kont = .binK2 l :: k)
      (h1 : addCase (s.obj? l) (s.obj? v) = .seqRaise) :
      RuleRetA s .tau .none .raised s.ctx k
  /-- R-ADD-PRIM. Two payload-carrying primitives: allocates a primitive, as an arithmetic result. -/
  | rAddPrim {s : State} {v : Id} {k : List Frame} {l : Id}
      (hc : s.ctl = .ret v) (hk : s.kont = .binK2 l :: k)
      (h1 : addCase (s.obj? l) (s.obj? v) = .prims) :
      RuleRetA s (.alloc s.nextId .arith) (.alloc .prim (.other .arith)) (.ret s.nextId) s.ctx k
  /-- R-ADD-PRIM-RAISE. Two payload-carrying primitives: the addition may raise. -/
  | rAddPrimRaise {s : State} {v : Id} {k : List Frame} {l : Id}
      (hc : s.ctl = .ret v) (hk : s.kont = .binK2 l :: k)
      (h1 : addCase (s.obj? l) (s.obj? v) = .prims) :
      RuleRetA s .tau .none .raised s.ctx k
  /-- R-ADD-OUT. An addition of any other pair of operands is outside the model. -/
  | rAddOut {s : State} {v : Id} {k : List Frame} {l : Id}
      (hc : s.ctl = .ret v) (hk : s.kont = .binK2 l :: k)
      (h1 : addCase (s.obj? l) (s.obj? v) = .out) :
      RuleRetA s .tau .none .outside s.ctx k
  /-- R-CMP1. The left operand of a comparison is evaluated: evaluate the first comparator, keeping the left
  operand, the first operator and the rest of the chain. -/
  | rCmp1 {s : State} {v : Id} {k : List Frame} {op : CmpOperator} {ops : List CmpOperator} {e : Expr}
      {es : List Expr}
      (hc : s.ctl = .ret v) (hk : s.kont = .cmpK1 (op :: ops) (e :: es) :: k) :
      RuleRetA s .tau .none (.eval e) s.ctx (.cmpK2 v op ops es :: k)
  /-- R-CMP-LAST. The last comparison of a chain, on operands the model compares: allocates a primitive, as a
  comparison result. -/
  | rCmpLast {s : State} {v : Id} {k : List Frame} {l : Id} {op : CmpOperator} {rest : List Expr}
      (hc : s.ctl = .ret v) (hk : s.kont = .cmpK2 l op [] rest :: k)
      (h1 : comparable op (s.obj? l) (s.obj? v) = true) :
      RuleRetA s (.alloc s.nextId .compare) (.alloc .prim (.other .compare)) (.ret s.nextId) s.ctx k
  /-- R-CMP-STOP. A comparison with more of the chain to come may end the chain: allocates a primitive, as a
  comparison result, and the remaining comparators are not evaluated. -/
  | rCmpStop {s : State} {v : Id} {k : List Frame} {l : Id} {op o2 : CmpOperator} {ops : List CmpOperator}
      {e : Expr} {es : List Expr}
      (hc : s.ctl = .ret v) (hk : s.kont = .cmpK2 l op (o2 :: ops) (e :: es) :: k)
      (h1 : comparable op (s.obj? l) (s.obj? v) = true) :
      RuleRetA s (.alloc s.nextId .compare) (.alloc .prim (.other .compare)) (.ret s.nextId) s.ctx k
  /-- R-CMP-GO. A comparison with more of the chain to come may let the chain go on: evaluate the next
  comparator, to be compared with this one under the next operator. -/
  | rCmpGo {s : State} {v : Id} {k : List Frame} {l : Id} {op o2 : CmpOperator} {ops : List CmpOperator}
      {e : Expr} {es : List Expr}
      (hc : s.ctl = .ret v) (hk : s.kont = .cmpK2 l op (o2 :: ops) (e :: es) :: k)
      (h1 : comparable op (s.obj? l) (s.obj? v) = true) :
      RuleRetA s .tau .none (.eval e) s.ctx (.cmpK2 v o2 ops es :: k)
  /-- R-CMP-RAISE. A comparison on operands the model compares may raise, whatever remains of the chain. -/
  | rCmpRaise {s : State} {v : Id} {k : List Frame} {l : Id} {op : CmpOperator} {ops : List CmpOperator}
      {rest : List Expr}
      (hc : s.ctl = .ret v) (hk : s.kont = .cmpK2 l op ops rest :: k)
      (h1 : comparable op (s.obj? l) (s.obj? v) = true) :
      RuleRetA s .tau .none .raised s.ctx k
  /-- R-CMP-OUT. A comparison on any other pair of operands is outside the model, whatever remains of the
  chain. -/
  | rCmpOut {s : State} {v : Id} {k : List Frame} {l : Id} {op : CmpOperator} {ops : List CmpOperator}
      {rest : List Expr}
      (hc : s.ctl = .ret v) (hk : s.kont = .cmpK2 l op ops rest :: k)
      (h1 : comparable op (s.obj? l) (s.obj? v) = false) :
      RuleRetA s .tau .none .outside s.ctx k

/-- The step rules for a returned value whose top frame is a display under construction (S-R42), a unary
operator (S-R39), a boolean operator (S-R37, S-R38) or a conditional expression (S-R40): section 3.3, 19 rules. -/
inductive RuleRetB : State → Label → Effect → Ctl → Ctx → List Frame → Prop where
  /-- R-SEQ. An element of a list, tuple or set display is evaluated, the display may hold it, and another
  element follows: evaluate it (S-R42). -/
  | rSeq {s : State} {v : Id} {k : List Frame} {q : SeqKind} {done : List Id} {e : Expr} {es : List Expr}
      (hc : s.ctl = .ret v) (hk : s.kont = .seqK q done (e :: es) :: k)
      (h1 : elemOk q (s.obj? v) = true) :
      RuleRetB s .tau .none (.eval e) s.ctx (.seqK q (done ++ [v]) es :: k)
  /-- R-SEQ-LAST. The last element of a display is evaluated and the display may hold it: allocates the
  sequence of the element values in order, as a display (S-R42). -/
  | rSeqLast {s : State} {v : Id} {k : List Frame} {q : SeqKind} {done : List Id}
      (hc : s.ctl = .ret v) (hk : s.kont = .seqK q done [] :: k)
      (h1 : elemOk q (s.obj? v) = true) :
      RuleRetB s (.alloc s.nextId .display) (.alloc (.seq q (done ++ [v])) (.other .display)) (.ret s.nextId)
        s.ctx k
  /-- R-SEQ-OUT. A display of this kind holding this element is outside the model (a set element that is not a
  payload-carrying primitive), whatever remains of the display. -/
  | rSeqOut {s : State} {v : Id} {k : List Frame} {q : SeqKind} {done : List Id} {rest : List Expr}
      (hc : s.ctl = .ret v) (hk : s.kont = .seqK q done rest :: k)
      (h1 : elemOk q (s.obj? v) = false) :
      RuleRetB s .tau .none .outside s.ctx k
  /-- R-DICT-KEY. A key of a dictionary display is evaluated and is a `str` constant: evaluate its value
  expression, keeping the key string (S-R42). -/
  | rDictKey {s : State} {v : Id} {k : List Frame} {acc : List (String × Id)} {ve : Expr} {ks vs : List Expr}
      {key : String}
      (hc : s.ctl = .ret v) (hk : s.kont = .dictKeyK acc ve ks vs :: k)
      (h1 : strKey (s.obj? v) = some key) :
      RuleRetB s .tau .none (.eval ve) s.ctx (.dictValK acc key ks vs :: k)
  /-- R-DICT-KEY-OUT. A dictionary display with a key that is not a `str` constant is outside the model
  (F13). -/
  | rDictKeyOut {s : State} {v : Id} {k : List Frame} {acc : List (String × Id)} {ve : Expr} {ks vs : List Expr}
      (hc : s.ctl = .ret v) (hk : s.kont = .dictKeyK acc ve ks vs :: k)
      (h1 : strKey (s.obj? v) = none) :
      RuleRetB s .tau .none .outside s.ctx k
  /-- R-DICT-VAL. A value of a dictionary display is evaluated and another pair follows: the pair is put in the
  entries built so far, and the next key is evaluated (S-R42). -/
  | rDictVal {s : State} {v : Id} {k : List Frame} {acc : List (String × Id)} {key : String} {k2 v2 : Expr}
      {ks vs : List Expr}
      (hc : s.ctl = .ret v) (hk : s.kont = .dictValK acc key (k2 :: ks) (v2 :: vs) :: k) :
      RuleRetB s .tau .none (.eval k2) s.ctx (.dictKeyK (assocPut acc key v) v2 ks vs :: k)
  /-- R-DICT-VAL-LAST. The last value of a dictionary display is evaluated: allocates the dictionary of the
  entries, as a display. Under an equal key the last pair wins. -/
  | rDictValLast {s : State} {v : Id} {k : List Frame} {acc : List (String × Id)} {key : String}
      (hc : s.ctl = .ret v) (hk : s.kont = .dictValK acc key [] [] :: k) :
      RuleRetB s (.alloc s.nextId .display) (.alloc (.dict (assocPut acc key v)) (.other .display))
        (.ret s.nextId) s.ctx k
  /-- R-NOT. `not` on a present object that is not a verifier result: allocates a primitive, as a unary result
  (S-R39). -/
  | rNot {s : State} {v : Id} {k : List Frame}
      (hc : s.ctl = .ret v) (hk : s.kont = .unaryK .not :: k)
      (h1 : plainObj (s.obj? v) = true) :
      RuleRetB s (.alloc s.nextId .unary) (.alloc .prim (.other .unary)) (.ret s.nextId) s.ctx k
  /-- R-NOT-OUT. `not` on a verifier result, or on a missing object, is outside the model. -/
  | rNotOut {s : State} {v : Id} {k : List Frame}
      (hc : s.ctl = .ret v) (hk : s.kont = .unaryK .not :: k)
      (h1 : plainObj (s.obj? v) = false) :
      RuleRetB s .tau .none .outside s.ctx k
  /-- R-USUB. Unary minus on a payload-carrying primitive: allocates a primitive, as a unary result (S-R39). -/
  | rUsub {s : State} {v : Id} {k : List Frame}
      (hc : s.ctl = .ret v) (hk : s.kont = .unaryK .usub :: k)
      (h1 : isPrimObj (s.obj? v) = true) :
      RuleRetB s (.alloc s.nextId .unary) (.alloc .prim (.other .unary)) (.ret s.nextId) s.ctx k
  /-- R-USUB-RAISE. Unary minus on a payload-carrying primitive may raise. -/
  | rUsubRaise {s : State} {v : Id} {k : List Frame}
      (hc : s.ctl = .ret v) (hk : s.kont = .unaryK .usub :: k)
      (h1 : isPrimObj (s.obj? v) = true) :
      RuleRetB s .tau .none .raised s.ctx k
  /-- R-USUB-OUT. Unary minus on any other object is outside the model. -/
  | rUsubOut {s : State} {v : Id} {k : List Frame}
      (hc : s.ctl = .ret v) (hk : s.kont = .unaryK .usub :: k)
      (h1 : isPrimObj (s.obj? v) = false) :
      RuleRetB s .tau .none .outside s.ctx k
  /-- R-BOOL-LAST. The last operand of `and` / `or` is evaluated: it is the result, with no truth test
  (S-R37). -/
  | rBoolLast {s : State} {v : Id} {k : List Frame} {op : BoolOperator}
      (hc : s.ctl = .ret v) (hk : s.kont = .boolK op [] :: k) :
      RuleRetB s .tau .none (.ret v) s.ctx k
  /-- R-BOOL-STOP. An operand of `and` / `or` with more to come, on a testable value: the truth test may stop
  the operator here, and the operand is the result (S-R37, S-R38). -/
  | rBoolStop {s : State} {v : Id} {k : List Frame} {op : BoolOperator} {e : Expr} {es : List Expr}
      (hc : s.ctl = .ret v) (hk : s.kont = .boolK op (e :: es) :: k)
      (h1 : plainObj (s.obj? v) = true) :
      RuleRetB s .tau .none (.ret v) s.ctx k
  /-- R-BOOL-GO. The same truth test may let the operator go on: evaluate the next operand. -/
  | rBoolGo {s : State} {v : Id} {k : List Frame} {op : BoolOperator} {e : Expr} {es : List Expr}
      (hc : s.ctl = .ret v) (hk : s.kont = .boolK op (e :: es) :: k)
      (h1 : plainObj (s.obj? v) = true) :
      RuleRetB s .tau .none (.eval e) s.ctx (.boolK op es :: k)
  /-- R-BOOL-OUT. A truth test on a verifier result, or on a missing object, is outside the model. -/
  | rBoolOut {s : State} {v : Id} {k : List Frame} {op : BoolOperator} {e : Expr} {es : List Expr}
      (hc : s.ctl = .ret v) (hk : s.kont = .boolK op (e :: es) :: k)
      (h1 : plainObj (s.obj? v) = false) :
      RuleRetB s .tau .none .outside s.ctx k
  /-- R-IFEXP-THEN. The test of a conditional expression is evaluated to a testable value: the test may choose
  the body (S-R40). -/
  | rIfexpThen {s : State} {v : Id} {k : List Frame} {b o : Expr}
      (hc : s.ctl = .ret v) (hk : s.kont = .ifExpK b o :: k)
      (h1 : plainObj (s.obj? v) = true) :
      RuleRetB s .tau .none (.eval b) s.ctx k
  /-- R-IFEXP-ELSE. The same test may choose the other branch. -/
  | rIfexpElse {s : State} {v : Id} {k : List Frame} {b o : Expr}
      (hc : s.ctl = .ret v) (hk : s.kont = .ifExpK b o :: k)
      (h1 : plainObj (s.obj? v) = true) :
      RuleRetB s .tau .none (.eval o) s.ctx k
  /-- R-IFEXP-OUT. A conditional expression whose test is a verifier result, or a missing object, is outside
  the model. -/
  | rIfexpOut {s : State} {v : Id} {k : List Frame} {b o : Expr}
      (hc : s.ctl = .ret v) (hk : s.kont = .ifExpK b o :: k)
      (h1 : plainObj (s.obj? v) = false) :
      RuleRetB s .tau .none .outside s.ctx k

/-- The step rules for a returned value whose top frame belongs to a statement: an expression statement, an
assignment and its attribute and subscript targets, the test of an `If`, a `return`, and the use point: section
3.4, 13 rules. -/
inductive RuleRetS : State → Label → Effect → Ctl → Ctx → List Frame → Prop where
  /-- R-DISCARD. The value of an expression statement is dropped: execute the rest of the block (S-R44). -/
  | rDiscard {s : State} {v : Id} {k : List Frame} {rest : List Stmt}
      (hc : s.ctl = .ret v) (hk : s.kont = .discardK rest :: k) :
      RuleRetS s .tau .none (.exec rest) s.ctx k
  /-- R-ASSIGN. The right-hand side of an assignment is evaluated: assign it to the targets, left to right
  (S-R32). -/
  | rAssign {s : State} {v : Id} {k : List Frame} {ts : List Target} {rest : List Stmt}
      (hc : s.ctl = .ret v) (hk : s.kont = .assignK ts rest :: k) :
      RuleRetS s .tau .none (.assign v ts rest) s.ctx k
  /-- R-STOREATTR. The object of an attribute target is evaluated to an instance or a class: the value `w` is
  put under the attribute in that object's namespace `ns`, and the assignment goes on (N-R3, N-R7). -/
  | rStoreattr {s : State} {v : Id} {k : List Frame} {a : Ident} {w : Id} {ts : List Target} {rest : List Stmt}
      {ns : Id} {es : List (String × Id)}
      (hc : s.ctl = .ret v) (hk : s.kont = .storeAttrK a w ts rest :: k)
      (h1 : nsTarget s v = some (ns, es)) :
      RuleRetS s (.slotStore ns a w) (.setDict ns (assocPut es a w)) (.assign w ts rest) s.ctx k
  /-- R-STOREATTR-OUT. An attribute store on any other object is outside the model. -/
  | rStoreattrOut {s : State} {v : Id} {k : List Frame} {a : Ident} {w : Id} {ts : List Target}
      {rest : List Stmt}
      (hc : s.ctl = .ret v) (hk : s.kont = .storeAttrK a w ts rest :: k)
      (h1 : nsTarget s v = none) :
      RuleRetS s .tau .none .outside s.ctx k
  /-- R-STORESUB1. The base of a subscript target is evaluated: evaluate the key, keeping the base and whether
  the key expression is a `str` literal (S-R33). -/
  | rStoresub1 {s : State} {v : Id} {k : List Frame} {e2 : Expr} {w : Id} {ts : List Target} {rest : List Stmt}
      (hc : s.ctl = .ret v) (hk : s.kont = .storeSubK1 e2 w ts rest :: k) :
      RuleRetS s .tau .none (.eval e2) s.ctx (.storeSubK2 v e2.isStrConst w ts rest :: k)
  /-- R-STORESUB-LIT. A subscript store through a `str` literal key into the dictionary `b`: the value `w` is
  put under the key, and the assignment goes on (N-R21). -/
  | rStoresubLit {s : State} {v : Id} {k : List Frame} {b w : Id} {ts : List Target} {rest : List Stmt}
      {key : String} {es : List (String × Id)}
      (hc : s.ctl = .ret v) (hk : s.kont = .storeSubK2 b true w ts rest :: k)
      (h1 : subTarget s b v = some (key, es)) :
      RuleRetS s (.slotStore b key w) (.setDict b (assocPut es key w)) (.assign w ts rest) s.ctx k
  /-- R-STORESUB-COMPUTED. The same store through a key expression that is not a `str` literal: the store
  happens, and the label names only the dictionary written (N-R21, commitment 3). -/
  | rStoresubComputed {s : State} {v : Id} {k : List Frame} {b w : Id} {ts : List Target} {rest : List Stmt}
      {key : String} {es : List (String × Id)}
      (hc : s.ctl = .ret v) (hk : s.kont = .storeSubK2 b false w ts rest :: k)
      (h1 : subTarget s b v = some (key, es)) :
      RuleRetS s (.computedStore b) (.setDict b (assocPut es key w)) (.assign w ts rest) s.ctx k
  /-- R-STORESUB-OUT. A subscript store into any other base, or under any other key value, is outside the
  model. -/
  | rStoresubOut {s : State} {v : Id} {k : List Frame} {b : Id} {kl : Bool} {w : Id} {ts : List Target}
      {rest : List Stmt}
      (hc : s.ctl = .ret v) (hk : s.kont = .storeSubK2 b kl w ts rest :: k)
      (h1 : subTarget s b v = none) :
      RuleRetS s .tau .none .outside s.ctx k
  /-- R-IF-THEN. The test of an `If` is evaluated to a testable value: the test may choose the body, which runs
  in the same block before the rest (S-R41). -/
  | rIfThen {s : State} {v : Id} {k : List Frame} {body orelse rest : List Stmt}
      (hc : s.ctl = .ret v) (hk : s.kont = .ifK body orelse rest :: k)
      (h1 : plainObj (s.obj? v) = true) :
      RuleRetS s .tau .none (.exec (body ++ rest)) s.ctx k
  /-- R-IF-ELSE. The same test may choose the other branch (S-R41). -/
  | rIfElse {s : State} {v : Id} {k : List Frame} {body orelse rest : List Stmt}
      (hc : s.ctl = .ret v) (hk : s.kont = .ifK body orelse rest :: k)
      (h1 : plainObj (s.obj? v) = true) :
      RuleRetS s .tau .none (.exec (orelse ++ rest)) s.ctx k
  /-- R-IF-OUT. An `If` whose test is a verifier result, or a missing object, is outside the model. -/
  | rIfOut {s : State} {v : Id} {k : List Frame} {body orelse rest : List Stmt}
      (hc : s.ctl = .ret v) (hk : s.kont = .ifK body orelse rest :: k)
      (h1 : plainObj (s.obj? v) = false) :
      RuleRetS s .tau .none .outside s.ctx k
  /-- R-RETK. The value of a `return` is evaluated: the activation returns it (S-R27). -/
  | rRetk {s : State} {v : Id} {k : List Frame}
      (hc : s.ctl = .ret v) (hk : s.kont = .retK :: k) :
      RuleRetS s .tau .none (.returning v) s.ctx k
  /-- R-USE. The use expression is evaluated: this is the use point, and the label names the value used. -/
  | rUse {s : State} {v : Id} {k : List Frame}
      (hc : s.ctl = .ret v) (hk : s.kont = .useK :: k) :
      RuleRetS s (.use v) .none (.used v) s.ctx k

/-! ## Semantics: the call rules (S-R29, S-R45)

Owned by the reference semantics. A call is dispatched on the callee value: the object at the identity `fn`, never
the name the callee expression was read through. Every rule reads the control `call fn args kl`, where `args` are
the evaluated argument identities in order and `kl` says that the second argument expression was a `str` literal
(the key position of `setattr`). No rule consumes a frame, so the continuation of every rule but the function call
is `s.kont`. -/

/-- The 22 call rules, one constructor per row of the rule table, in the table's order. The indices are the state
before the step, then the step's label, its one store change, the new control, the new block and the new
continuation. Premises: `hc` reads the control; `h1` reads the callee object (the table's `obj fn` column), except
in `cNotcallable`, where it is the classifier `notCallable`; the later premises are the row's side conditions in
the table's order. -/
inductive RuleCall : State → Label → Effect → Ctl → Ctx → List Frame → Prop where
  /-- C-VERIFY. The designated verifier on payload-carrying primitives returns: a new verifier result, and the
  label carries its identity and the argument identities (commitment 4). -/
  | cVerify {s : State} {fn : Id} {args : List Id} {kl : Bool}
      (hc : s.ctl = .call fn args kl) (h1 : s.obj? fn = some .verifierFn) (h2 : allPrims s args = true) :
      RuleCall s (.verifierAlloc s.nextId args) (.alloc .vresult .verifier) (.ret s.nextId) s.ctx s.kont
  /-- C-VERIFY-RAISE. The designated verifier on payload-carrying primitives may raise (a strict verifier). -/
  | cVerifyRaise {s : State} {fn : Id} {args : List Id} {kl : Bool}
      (hc : s.ctl = .call fn args kl) (h1 : s.obj? fn = some .verifierFn) (h2 : allPrims s args = true) :
      RuleCall s .tau .none .raised s.ctx s.kont
  /-- C-VERIFY-OUT. The designated verifier on any other argument is outside the model. -/
  | cVerifyOut {s : State} {fn : Id} {args : List Id} {kl : Bool}
      (hc : s.ctl = .call fn args kl) (h1 : s.obj? fn = some .verifierFn) (h2 : allPrims s args = false) :
      RuleCall s .tau .none .outside s.ctx s.kont
  /-- C-LEN. `len` of one present object that is not a verifier result returns a new primitive. -/
  | cLen {s : State} {fn : Id} {args : List Id} {kl : Bool} {x : Id}
      (hc : s.ctl = .call fn args kl) (h1 : s.obj? fn = some (.builtin .len))
      (h2 : single? args = some x) (h3 : plainObj (s.obj? x) = true) :
      RuleCall s (.alloc s.nextId (.builtin .len)) (.alloc .prim (.other (.builtin .len))) (.ret s.nextId)
        s.ctx s.kont
  /-- C-LEN-RAISE. `len` of the same argument may raise (N-R40). -/
  | cLenRaise {s : State} {fn : Id} {args : List Id} {kl : Bool} {x : Id}
      (hc : s.ctl = .call fn args kl) (h1 : s.obj? fn = some (.builtin .len))
      (h2 : single? args = some x) (h3 : plainObj (s.obj? x) = true) :
      RuleCall s .tau .none .raised s.ctx s.kont
  /-- C-LEN-OUT. `len` of a verifier result or of a missing object is outside the model. -/
  | cLenOut {s : State} {fn : Id} {args : List Id} {kl : Bool} {x : Id}
      (hc : s.ctl = .call fn args kl) (h1 : s.obj? fn = some (.builtin .len))
      (h2 : single? args = some x) (h3 : plainObj (s.obj? x) = false) :
      RuleCall s .tau .none .outside s.ctx s.kont
  /-- C-LEN-ARITY. `len` of any other number of arguments raises (S-R26). -/
  | cLenArity {s : State} {fn : Id} {args : List Id} {kl : Bool}
      (hc : s.ctl = .call fn args kl) (h1 : s.obj? fn = some (.builtin .len)) (h2 : single? args = none) :
      RuleCall s .tau .none .raised s.ctx s.kont
  /-- C-ID. `id` of one argument returns a new primitive (N-R36). -/
  | cId {s : State} {fn : Id} {args : List Id} {kl : Bool} {x : Id}
      (hc : s.ctl = .call fn args kl) (h1 : s.obj? fn = some (.builtin .id)) (h2 : single? args = some x) :
      RuleCall s (.alloc s.nextId (.builtin .id)) (.alloc .prim (.other (.builtin .id))) (.ret s.nextId)
        s.ctx s.kont
  /-- C-ID-ARITY. `id` of any other number of arguments raises (S-R26). -/
  | cIdArity {s : State} {fn : Id} {args : List Id} {kl : Bool}
      (hc : s.ctl = .call fn args kl) (h1 : s.obj? fn = some (.builtin .id)) (h2 : single? args = none) :
      RuleCall s .tau .none .raised s.ctx s.kont
  /-- C-SETATTR-LIT. `setattr(o, key, w)` with a literal key expression writes the slot `a` of the namespace of
  `o` and evaluates to `None` (N-R16). -/
  | cSetattrLit {s : State} {fn : Id} {args : List Id} {kl : Bool} {o key w ns : Id}
      {es : List (String × Id)} {a : String}
      (hc : s.ctl = .call fn args kl) (h1 : s.obj? fn = some (.builtin .setattr))
      (h2 : triple? args = some (o, key, w)) (h3 : kl = true)
      (h4 : setattrTarget s o key = some (ns, es, a)) :
      RuleCall s (.slotStore ns a w) (.setDict ns (assocPut es a w)) (.eval (.constant .none)) s.ctx s.kont
  /-- C-SETATTR-COMPUTED. The same store through a key expression that is not a literal: the label names only
  the namespace written (N-R16, N-R33, commitment 3). -/
  | cSetattrComputed {s : State} {fn : Id} {args : List Id} {kl : Bool} {o key w ns : Id}
      {es : List (String × Id)} {a : String}
      (hc : s.ctl = .call fn args kl) (h1 : s.obj? fn = some (.builtin .setattr))
      (h2 : triple? args = some (o, key, w)) (h3 : kl = false)
      (h4 : setattrTarget s o key = some (ns, es, a)) :
      RuleCall s (.computedStore ns) (.setDict ns (assocPut es a w)) (.eval (.constant .none)) s.ctx s.kont
  /-- C-SETATTR-OUT. `setattr` on a value with no namespace the model writes, through a key that is not a `str`
  constant, or through a double-underscore name, is outside the model. -/
  | cSetattrOut {s : State} {fn : Id} {args : List Id} {kl : Bool} {o key w : Id}
      (hc : s.ctl = .call fn args kl) (h1 : s.obj? fn = some (.builtin .setattr))
      (h2 : triple? args = some (o, key, w)) (h3 : setattrTarget s o key = none) :
      RuleCall s .tau .none .outside s.ctx s.kont
  /-- C-SETATTR-ARITY. `setattr` of any other number of arguments raises (S-R26). -/
  | cSetattrArity {s : State} {fn : Id} {args : List Id} {kl : Bool}
      (hc : s.ctl = .call fn args kl) (h1 : s.obj? fn = some (.builtin .setattr)) (h2 : triple? args = none) :
      RuleCall s .tau .none .raised s.ctx s.kont
  /-- C-VARS. `vars` of one instance returns the instance's namespace itself; nothing is allocated (N-R11). -/
  | cVars {s : State} {fn : Id} {args : List Id} {kl : Bool} {ns : Id}
      (hc : s.ctl = .call fn args kl) (h1 : s.obj? fn = some (.builtin .vars))
      (h2 : varsTarget s args = some ns) :
      RuleCall s .tau .none (.ret ns) s.ctx s.kont
  /-- C-VARS-OUT. `vars` of anything else is outside the model (N-R12, N-R14). -/
  | cVarsOut {s : State} {fn : Id} {args : List Id} {kl : Bool}
      (hc : s.ctl = .call fn args kl) (h1 : s.obj? fn = some (.builtin .vars)) (h2 : varsTarget s args = none) :
      RuleCall s .tau .none .outside s.ctx s.kont
  /-- C-FUNC. A function called with as many arguments as it has parameters opens an activation: one new cell
  per local, in `fnLocals` order, a parameter's cell holding its argument and every other cell unbound; the
  activation's scope goes in front of the chain the function captured; the caller's block waits in a `callRet`
  frame (S-R8, S-R25). -/
  | cFunc {s : State} {fn : Id} {args : List Id} {kl : Bool} {ps : List Ident} {body : List Stmt} {env : Env}
      (hc : s.ctl = .call fn args kl) (h1 : s.obj? fn = some (.func ps body env))
      (h2 : (ps.length == args.length) = true) :
      RuleCall s (.enter fn) (.newCells ((fnLocals ps body).map (fun x => (ps.zip args).lookup x))) (.exec body)
        { kind := .function, env := mkScope (fnLocals ps body) s.cells.length :: env }
        (.callRet fn s.ctx :: s.kont)
  /-- C-FUNC-ARITY. A function called with another number of arguments raises (S-R26). -/
  | cFuncArity {s : State} {fn : Id} {args : List Id} {kl : Bool} {ps : List Ident} {body : List Stmt}
      {env : Env}
      (hc : s.ctl = .call fn args kl) (h1 : s.obj? fn = some (.func ps body env))
      (h2 : (ps.length == args.length) = false) :
      RuleCall s .tau .none .raised s.ctx s.kont
  /-- C-CLASS. A class called with no argument allocates the instance's namespace; the instance itself is the
  next step (N-R1). -/
  | cClass {s : State} {fn : Id} {args : List Id} {kl : Bool} {n : Ident} {cn : Id}
      (hc : s.ctl = .call fn args kl) (h1 : s.obj? fn = some (.cls n cn)) (h2 : args = []) :
      RuleCall s (.alloc s.nextId .instNs) (.alloc (.dict []) (.other .instNs)) (.mkInst fn s.nextId)
        s.ctx s.kont
  /-- C-CLASS-ARGS. A class called with an argument raises (N-R1). -/
  | cClassArgs {s : State} {fn : Id} {args : List Id} {kl : Bool} {n : Ident} {cn : Id} {a : Id}
      {as : List Id}
      (hc : s.ctl = .call fn args kl) (h1 : s.obj? fn = some (.cls n cn)) (h2 : args = a :: as) :
      RuleCall s .tau .none .raised s.ctx s.kont
  /-- C-BOUND. A bound method calls its function with the receiver in front of the arguments (N-R4). -/
  | cBound {s : State} {fn : Id} {args : List Id} {kl : Bool} {r f : Id}
      (hc : s.ctl = .call fn args kl) (h1 : s.obj? fn = some (.bound r f)) :
      RuleCall s .tau .none (.call f (r :: args) false) s.ctx s.kont
  /-- C-NOTCALLABLE. Calling a constant, a primitive, a dictionary, a sequence or an instance raises (S-R26). -/
  | cNotcallable {s : State} {fn : Id} {args : List Id} {kl : Bool}
      (hc : s.ctl = .call fn args kl) (h1 : notCallable (s.obj? fn) = true) :
      RuleCall s .tau .none .raised s.ctx s.kont
  /-- C-VRESULT-OUT. Calling a verifier result is outside the model. -/
  | cVresultOut {s : State} {fn : Id} {args : List Id} {kl : Bool}
      (hc : s.ctl = .call fn args kl) (h1 : s.obj? fn = some .vresult) :
      RuleCall s .tau .none .outside s.ctx s.kont

/-! ## Semantics: the step relation

The eight sub-relations under one name, one step of the machine, and a run of steps with the labels it carries. -/

/-- One rule of the reference semantics. The indices are the state before the step, the step's label, its one
store change, and the control, block and continuation of the successor state. One constructor per sub-relation.
`V` is the designated verifier's name; only the rules for an expression about to be evaluated read it (through
the name read). -/
inductive Rule (V : Ident) : State → Label → Effect → Ctl → Ctx → List Frame → Prop where
  /-- A rule for an expression about to be evaluated. -/
  | eval {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
      (h : RuleEval V s l eff ctl ctx k) : Rule V s l eff ctl ctx k
  /-- A rule for a value returned to a frame of expression assembly: attribute and subscript loads, call
  assembly, `Add`, comparison. -/
  | retA {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
      (h : RuleRetA s l eff ctl ctx k) : Rule V s l eff ctl ctx k
  /-- A rule for a value returned to a display, a unary or boolean operator, or a conditional expression. -/
  | retB {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
      (h : RuleRetB s l eff ctl ctx k) : Rule V s l eff ctl ctx k
  /-- A rule for a value returned to a statement frame. -/
  | retS {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
      (h : RuleRetS s l eff ctl ctx k) : Rule V s l eff ctl ctx k
  /-- A rule for a block of statements about to be executed. -/
  | exec {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
      (h : RuleExec s l eff ctl ctx k) : Rule V s l eff ctl ctx k
  /-- A rule for a value being stored to a list of targets. -/
  | assign {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
      (h : RuleAssign s l eff ctl ctx k) : Rule V s l eff ctl ctx k
  /-- A rule for a call, dispatched on the callee value. -/
  | call {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
      (h : RuleCall s l eff ctl ctx k) : Rule V s l eff ctl ctx k
  /-- A rule for one of the three one-step controls. -/
  | misc {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
      (h : RuleMisc s l eff ctl ctx k) : Rule V s l eff ctl ctx k

/-- One step of the reference semantics from `s` to `s'` under the label `l`: a rule holds of `s`, and `s'` is
`s` after that rule's store change, with that rule's control, block and continuation. -/
def Step (V : Ident) (s : State) (l : Label) (s' : State) : Prop :=
  ∃ eff ctl ctx k, Rule V s l eff ctl ctx k ∧ s' = s.next eff ctl ctx k

/-- A run of the reference semantics: zero or more steps, with their labels in order. -/
inductive Steps (V : Ident) : State → List Label → State → Prop where
  /-- The empty run. -/
  | refl {s : State} : Steps V s [] s
  /-- One step, then a run from the state it reaches. -/
  | cons {s m t : State} {l : Label} {ls : List Label} : Step V s l m → Steps V m ls t → Steps V s (l :: ls) t

end Ref

/-! # 3. The static reader

Its own scope table and classifiers, its successor functions per control, the dispatcher, the exploration with
its join, and the projection of its answer onto a verdict. Nothing in this section mentions a definition of
section 2. -/

namespace Reader

/-! ## The static reader, part 1: its own scope table, its own classifiers, its two types

Everything here is written from the prose scope rule and the classifier table of the design (section 3.0) and
from section 4, over the neutral layer only. The reference relation owns a separately written text of each of
these; agreement lemmas relate the two later. -/

/-! ### The reader's scope table -/

/-- The identifiers among assignment targets: every `Name` target, in order. An attribute or subscript target
names no variable. -/
def aTargetNames (ts : List Target) : List Ident :=
  match ts with
  | [] => []
  | t :: rest =>
    match t with
    | .name x => x :: aTargetNames rest
    | .attribute _ _ => aTargetNames rest
    | .subscript _ _ => aTargetNames rest

mutual

/-- The names one statement makes local to the block it stands in: the name of a `def` or a `class`, the `Name`
targets of an assignment, and what both branches of an `If` make local. A nested `def` or `class` body gives
nothing, and neither does a `return`, an expression statement, `nonlocal` or `pass`. -/
def aBinds (st : Stmt) : List Ident :=
  match st with
  | .functionDef n _ _ => [n]
  | .classDef n _ => [n]
  | .ret _ => []
  | .assign ts _ => aTargetNames ts
  | .expr _ => []
  | .nonlocal _ => []
  | .pass => []
  | .ifStmt _ b o => aBindsList b ++ aBindsList o

/-- The names a statement list makes local to its block, statement by statement, in order. -/
def aBindsList (ss : List Stmt) : List Ident :=
  match ss with
  | [] => []
  | st :: rest => aBinds st ++ aBindsList rest

end

mutual

/-- The names one statement declares `nonlocal` in the block it stands in: the names of a `nonlocal` statement,
and those of both branches of an `If`. Every other statement declares none; a nested `def` or `class` body is
another block. -/
def aNonlocals (st : Stmt) : List Ident :=
  match st with
  | .functionDef _ _ _ => []
  | .classDef _ _ => []
  | .ret _ => []
  | .assign _ _ => []
  | .expr _ => []
  | .nonlocal xs => xs
  | .pass => []
  | .ifStmt _ b o => aNonlocalsList b ++ aNonlocalsList o

/-- The names a statement list declares `nonlocal`, statement by statement, in order. -/
def aNonlocalsList (ss : List Stmt) : List Ident :=
  match ss with
  | [] => []
  | st :: rest => aNonlocals st ++ aNonlocalsList rest

end

/-- The local names of a function activation, in cell order: the parameters, then every name the body makes
local that the body does not declare `nonlocal`. A lambda is a function whose body is one `return`. -/
def aFnLocals (params : List Ident) (body : List Stmt) : List Ident :=
  params ++ (aBindsList body).filter (fun x => !(aNonlocalsList body).contains x)

/-- The names a class body stores into its own namespace: every name the body makes local that it does not
declare `nonlocal`. -/
def aClassBinds (body : List Stmt) : List Ident :=
  (aBindsList body).filter (fun x => !(aNonlocalsList body).contains x)

/-- The names a class body declares `nonlocal`: an assignment to one of them writes an enclosing function's
cell. -/
def aClassNonlocals (body : List Stmt) : List Ident :=
  aNonlocalsList body

/-! ### The reader's classifiers (K1 to K19 of the design's table, each with the table's nesting) -/

/-- K1, reader's copy. The ambient object a name denotes: the designated verifier under the name `V`, then
`len`, `id`, `setattr`, `vars`; no other name has an ambient meaning in the model. -/
def aAmbientOf (V x : Ident) : Option Id :=
  if x = V then some 0
  else if x = "len" then some 1
  else if x = "id" then some 2
  else if x = "setattr" then some 3
  else if x = "vars" then some 4
  else none

/-- K2, reader's copy. A read at module level: the module binding when there is one, else the ambient object,
else a name the model gives no meaning. -/
def aReadGlobal (V : Ident) (s : State) (x : Ident) : NameResult :=
  match s.globals.lookup x with
  | some v => .value v none
  | none =>
    match aAmbientOf V x with
    | some i => .value i none
    | none => .unmodelled

/-- K3, reader's copy. The cell a name has in a chain of function scopes: the innermost scope that holds the
name decides. -/
def aChainCell (env : Env) (x : Ident) : Option CellId :=
  match env with
  | [] => none
  | sc :: rest =>
    match sc.lookup x with
    | some c => some c
    | none => aChainCell rest x

/-- K4, reader's copy. A read through a chain of function scopes: a name with a cell reads that cell (a bound
cell gives its value, an unbound cell is an unbound variable, a missing cell has no meaning in the model); a
name with no cell is read at module level. -/
def aReadChain (V : Ident) (s : State) (env : Env) (x : Ident) : NameResult :=
  match aChainCell env x with
  | some c =>
    match s.cell? c with
    | some (some v) => .value v (some c)
    | some none => .unbound
    | none => .unmodelled
  | none => aReadGlobal V s x

/-- K5, reader's copy. A name read in the current block. Module: the module-level read. Function: the chain
read. Class body: the class namespace first; on a miss, a name the class body itself makes local is read at
module level (the enclosing functions' cells are skipped), and any other name is read through the chain. -/
def aReadName (V : Ident) (s : State) (x : Ident) : NameResult :=
  match s.ctx.kind with
  | .module => aReadGlobal V s x
  | .function => aReadChain V s s.ctx.env x
  | .classBody ns b _ =>
    match dictOf (s.obj? ns) with
    | none => .unmodelled
    | some es =>
      match es.lookup x with
      | some v => .value v none
      | none =>
        match b.contains x with
        | true => aReadGlobal V s x
        | false => aReadChain V s s.ctx.env x

/-- K6, reader's copy. The cell a name assignment writes: the chain's cell for the name, when that cell exists
in the cell store. -/
def aCellTarget (s : State) (env : Env) (x : Ident) : Option CellId :=
  match aChainCell env x with
  | some c => if c < s.cells.length then some c else none
  | none => none

/-- K7, reader's copy. The object is a constant or a payload-carrying primitive. -/
def aIsPrimObj (o : Option Obj) : Bool :=
  match o with
  | some (.constant _) => true
  | some .prim => true
  | _ => false

/-- K8, reader's copy. The object is present and is not a verifier result: the model dispatches nothing on a
verifier result. -/
def aPlainObj (o : Option Obj) : Bool :=
  match o with
  | none => false
  | some .vresult => false
  | some _ => true

/-- K9, reader's copy. An attribute load on the value `v`. On a class: its own namespace decides, and a miss
there has no meaning in the model (the metaclass would be consulted next). On an instance: the
instance namespace first; on a miss the class namespace, where a function found is a method to be bound, the verifier
found has no meaning in the model, any other present object is returned as it is, and a miss in both raises.
Every other shape has no meaning in the model. -/
def aAttrCase (s : State) (v : Id) (a : Ident) : AttrCase :=
  match s.obj? v with
  | some (.cls _ cn) =>
    match dictOf (s.obj? cn) with
    | some ces =>
      match ces.lookup a with
      | some w => .clsSlot cn w
      | none => .out
    | none => .out
  | some (.inst c ns) =>
    match dictOf (s.obj? ns) with
    | some es =>
      match es.lookup a with
      | some w => .instSlot ns w
      | none =>
        match s.obj? c with
        | some (.cls _ cn) =>
          match dictOf (s.obj? cn) with
          | some ces =>
            match ces.lookup a with
            | some w =>
              match s.obj? w with
              | some (.func _ _ _) => .method ns cn w
              | some .verifierFn => .out
              | some _ => .viaClass ns cn w
              | none => .out
            | none => .instMiss ns cn
          | none => .out
        | _ => .out
    | none => .out
  | _ => .out

/-- K10, reader's copy. The namespace an attribute store on the value `v` writes, with its present entries:
the namespace of an instance or of a class, when it is a dictionary. -/
def aNsTarget (s : State) (v : Id) : Option (Id × List (String × Id)) :=
  match s.obj? v with
  | some (.inst _ ns) =>
    match dictOf (s.obj? ns) with
    | some es => some (ns, es)
    | none => none
  | some (.cls _ ns) =>
    match dictOf (s.obj? ns) with
    | some es => some (ns, es)
    | none => none
  | _ => none

/-- K11, reader's copy. A subscript load of the key value `v` on the base `b`: only a dictionary base under a
`str` key is exact; the key is present or absent. Every other shape has no meaning in the model. -/
def aSubCase (s : State) (b v : Id) : SubCase :=
  match dictOf (s.obj? b) with
  | some es =>
    match strKey (s.obj? v) with
    | some key =>
      match es.lookup key with
      | some w => .hit key w
      | none => .miss key
    | none => .out
  | none => .out

/-- K12, reader's copy. The key and the present entries a subscript store on the base `b` under the key value
`v` writes: a dictionary base under a `str` key. -/
def aSubTarget (s : State) (b v : Id) : Option (String × List (String × Id)) :=
  match dictOf (s.obj? b) with
  | some es =>
    match strKey (s.obj? v) with
    | some key => some (key, es)
    | none => none
  | none => none

/-- K13, reader's copy. The two operands of `Add`: two sequences of one kind that is list or tuple join; two
sequences of any other pairing raise; two primitives add; every other pairing has no meaning in the model. -/
def aAddCase (l r : Option Obj) : AddCase :=
  match l, r with
  | some (.seq q a), some (.seq q' b) =>
    if q = q' then
      match q with
      | .list => .seqs q (a ++ b)
      | .tuple => .seqs q (a ++ b)
      | .set => .seqRaise
    else .seqRaise
  | _, _ =>
    match aIsPrimObj l, aIsPrimObj r with
    | true, true => .prims
    | _, _ => .out

/-- K14, reader's copy. The model gives a comparison of the two operands a meaning: two primitives under any
operator, or a primitive on the left of `in` / `not in` with a dictionary on the right. -/
def aComparable (op : CmpOperator) (l r : Option Obj) : Bool :=
  match aIsPrimObj l, aIsPrimObj r with
  | true, true => true
  | _, _ =>
    match op, aIsPrimObj l, r with
    | .isIn, true, some (.dict _) => true
    | .notIn, true, some (.dict _) => true
    | _, _, _ => false

/-- K15, reader's copy. The model gives a display of this kind a meaning with this element: a set element must
be a primitive; a list or a tuple takes any element. -/
def aElemOk (q : SeqKind) (o : Option Obj) : Bool :=
  match q with
  | .set => aIsPrimObj o
  | .list => true
  | .tuple => true

/-- K16, reader's copy. Every argument is a constant or a primitive. -/
def aAllPrims (s : State) (args : List Id) : Bool :=
  args.all (fun a => aIsPrimObj (s.obj? a))

/-- K17, reader's copy. What `setattr(o, key, _)` writes: the namespace of `o` with its present entries, and
the attribute name, when the key is a `str` that does not begin with two underscores. -/
def aSetattrTarget (s : State) (o key : Id) : Option (Id × List (String × Id) × String) :=
  match aNsTarget s o with
  | some (ns, es) =>
    match strKey (s.obj? key) with
    | some a =>
      match a.startsWith "__" with
      | false => some (ns, es, a)
      | true => none
    | none => none
  | none => none

/-- K18, reader's copy. What `vars` returns: the namespace of its one argument, when that argument is an
instance. -/
def aVarsTarget (s : State) (args : List Id) : Option Id :=
  match single? args with
  | some o =>
    match s.obj? o with
    | some (.inst _ ns) => some ns
    | _ => none
  | none => none

/-- K19, reader's copy. Calling the object raises: a constant, a primitive, a dictionary, a sequence or an
instance. -/
def aNotCallable (o : Option Obj) : Bool :=
  match o with
  | some (.constant _) => true
  | some .prim => true
  | some (.dict _) => true
  | some (.seq _ _) => true
  | some (.inst _ _) => true
  | _ => false

/-! ### Active functions and the reader's two types -/

/-- The functions with an activation on the continuation: the `fn` of every `callRet` frame, innermost first.
The reader gives up at a call to one of them. -/
def activeFns (k : List Frame) : List Id :=
  match k with
  | [] => []
  | f :: rest =>
    match f with
    | .callRet fn _ => fn :: activeFns rest
    | _ => activeFns rest

/-- The reader's abstract state: it gave up, or it runs the machine state `s`. -/
inductive AState where
  | gaveUp
  | run (s : State)

/-- One successor the reader proposes for a state: the store change, then the new control, block and
continuation. -/
structure Move where
  eff : Effect
  ctl : Ctl
  ctx : Ctx
  kont : List Frame

/-! ## The static reader, part 2: the successors of four controls

What the reader proposes next for an expression to evaluate, a statement list to execute, an assignment in
progress and a value being returned. Each function lists moves: `some m` is a successor state described by its
store change, control, block and continuation; `none` says the reader gives up at this state; the empty list
says the state has no successor. Written from the case table of the design's section 4 and from its tables
3.1, 3.5, 3.6 and 3.8, over the neutral layer and the reader's own classifiers only. -/

/-- The reader's successors of `eval e`. A name is read by the reader's own name classifier: a value is
returned, an unbound variable raises, and a name the model gives no meaning makes the reader give up. A
constant, a lambda and an empty display allocate one object and return its identity; a lambda is a function
whose body is one `return` and which captures the function scopes the current block sees. Every other form
evaluates its first operand and pushes the frame that holds what remains. A term of a shape that has no
successor (a `BoolOp` with no operand, a `Dict` with keys and no values or with values and no keys) gets
none. -/
def asuccEval (V : Ident) (s : State) (e : Expr) : List (Option Move) :=
  match e with
  | .name x =>
    match aReadName V s x with
    | .value v _ => [some ⟨.none, .ret v, s.ctx, s.kont⟩]
    | .unbound => [some ⟨.none, .raised, s.ctx, s.kont⟩]
    | .unmodelled => [none]
  | .constant c =>
    [some ⟨.alloc (.constant c) (.other .constant), .ret s.nextId, s.ctx, s.kont⟩]
  | .attribute e1 a =>
    [some ⟨.none, .eval e1, s.ctx, .attrK a :: s.kont⟩]
  | .subscript e1 e2 =>
    [some ⟨.none, .eval e1, s.ctx, .subK1 e2 :: s.kont⟩]
  | .lambda args b =>
    [some ⟨.alloc (.func args.names [.ret (some b)] s.ctx.env) (.other .function), .ret s.nextId, s.ctx,
      s.kont⟩]
  | .call f args =>
    [some ⟨.none, .eval f, s.ctx, .callFnK args :: s.kont⟩]
  | .binOp l op r =>
    match op with
    | .add => [some ⟨.none, .eval l, s.ctx, .binK1 r :: s.kont⟩]
  | .compare l ops cs =>
    [some ⟨.none, .eval l, s.ctx, .cmpK1 ops cs :: s.kont⟩]
  | .list elts =>
    match elts with
    | [] => [some ⟨.alloc (.seq .list []) (.other .display), .ret s.nextId, s.ctx, s.kont⟩]
    | e1 :: es => [some ⟨.none, .eval e1, s.ctx, .seqK .list [] es :: s.kont⟩]
  | .tuple elts =>
    match elts with
    | [] => [some ⟨.alloc (.seq .tuple []) (.other .display), .ret s.nextId, s.ctx, s.kont⟩]
    | e1 :: es => [some ⟨.none, .eval e1, s.ctx, .seqK .tuple [] es :: s.kont⟩]
  | .set elts =>
    match elts with
    | [] => [some ⟨.alloc (.seq .set []) (.other .display), .ret s.nextId, s.ctx, s.kont⟩]
    | e1 :: es => [some ⟨.none, .eval e1, s.ctx, .seqK .set [] es :: s.kont⟩]
  | .dict keys vals =>
    match keys with
    | [] =>
      match vals with
      | [] => [some ⟨.alloc (.dict []) (.other .display), .ret s.nextId, s.ctx, s.kont⟩]
      | _ :: _ => []
    | k1 :: ks =>
      match vals with
      | [] => []
      | v1 :: vs => [some ⟨.none, .eval k1, s.ctx, .dictKeyK [] v1 ks vs :: s.kont⟩]
  | .unaryOp op e1 =>
    [some ⟨.none, .eval e1, s.ctx, .unaryK op :: s.kont⟩]
  | .boolOp op operands =>
    match operands with
    | [] => []
    | e1 :: es => [some ⟨.none, .eval e1, s.ctx, .boolK op es :: s.kont⟩]
  | .ifExp t b o =>
    [some ⟨.none, .eval t, s.ctx, .ifExpK b o :: s.kont⟩]

/-- The reader's successors of `exec ss`. A statement at the head: a `def` allocates the function, capturing
the function scopes the current block sees, and assigns it to its name; a `class` allocates an empty namespace,
pushes the frame that will build the class, and executes the body in a class block that carries the reader's
own tables of the names the body makes local and of the names it declares `nonlocal`; a `return`, an
assignment, an expression statement and an `If` evaluate their expression under the frame that holds what
remains (a bare `return` evaluates the constant `None`); `nonlocal` and `pass` go on to the rest. An empty
list ends the block the top frame names: a function activation evaluates the constant `None` in the saved
block, a class body allocates the class object and assigns it to its name in the saved block, the module
evaluates the use expression under the use frame. An empty list on any other top frame, or on no frame, has
no successor. -/
def asuccExec (s : State) (ss : List Stmt) : List (Option Move) :=
  match ss with
  | [] =>
    match s.kont with
    | [] => []
    | f :: k =>
      match f with
      | .callRet _ saved => [some ⟨.none, .eval (.constant .none), saved, k⟩]
      | .classEnd n ns saved rest =>
        [some ⟨.alloc (.cls n ns) (.other .classObj), .assign s.nextId [.name n] rest, saved, k⟩]
      | .modEnd e => [some ⟨.none, .eval e, s.ctx, .useK :: k⟩]
      | _ => []
  | st :: rest =>
    match st with
    | .functionDef n args body =>
      [some ⟨.alloc (.func args.names body s.ctx.env) (.other .function), .assign s.nextId [.name n] rest,
        s.ctx, s.kont⟩]
    | .classDef n body =>
      [some ⟨.alloc (.dict []) (.other .classNs), .exec body,
        ⟨.classBody s.nextId (aClassBinds body) (aClassNonlocals body), s.ctx.env⟩,
        .classEnd n s.nextId s.ctx rest :: s.kont⟩]
    | .ret value =>
      match value with
      | some e => [some ⟨.none, .eval e, s.ctx, .retK :: s.kont⟩]
      | none => [some ⟨.none, .eval (.constant .none), s.ctx, .retK :: s.kont⟩]
    | .assign ts e =>
      [some ⟨.none, .eval e, s.ctx, .assignK ts rest :: s.kont⟩]
    | .expr e =>
      [some ⟨.none, .eval e, s.ctx, .discardK rest :: s.kont⟩]
    | .nonlocal _ =>
      [some ⟨.none, .exec rest, s.ctx, s.kont⟩]
    | .pass =>
      [some ⟨.none, .exec rest, s.ctx, s.kont⟩]
    | .ifStmt t b o =>
      [some ⟨.none, .eval t, s.ctx, .ifK b o rest :: s.kont⟩]

/-- The reader's successors of `assign v ts rest`: the value `v` is stored into the targets left to right.
No target left: execute the rest. A `Name` target is stored by the kind of the current block: at module level
the module name is bound; in a function it writes the cell the reader's own cell classifier finds, and the
reader gives up when there is no such cell; in a class body a name not declared `nonlocal` is put into the
class namespace (no successor when that namespace is not a dictionary), and a name declared `nonlocal` writes
its cell as in a function. An attribute or a subscript target evaluates its base expression under the frame
that holds the value and the targets that remain. -/
def asuccAssign (s : State) (v : Id) (ts : List Target) (rest : List Stmt) : List (Option Move) :=
  match ts with
  | [] => [some ⟨.none, .exec rest, s.ctx, s.kont⟩]
  | t :: ts' =>
    match t with
    | .name x =>
      match s.ctx.kind with
      | .module => [some ⟨.putGlobal x v, .assign v ts' rest, s.ctx, s.kont⟩]
      | .function =>
        match aCellTarget s s.ctx.env x with
        | some c => [some ⟨.setCell c v, .assign v ts' rest, s.ctx, s.kont⟩]
        | none => [none]
      | .classBody ns _ nl =>
        match nl.contains x with
        | false =>
          match dictOf (s.obj? ns) with
          | some es => [some ⟨.setDict ns (assocPut es x v), .assign v ts' rest, s.ctx, s.kont⟩]
          | none => []
        | true =>
          match aCellTarget s s.ctx.env x with
          | some c => [some ⟨.setCell c v, .assign v ts' rest, s.ctx, s.kont⟩]
          | none => [none]
    | .attribute e a =>
      [some ⟨.none, .eval e, s.ctx, .storeAttrK a v ts' rest :: s.kont⟩]
    | .subscript e1 e2 =>
      [some ⟨.none, .eval e1, s.ctx, .storeSubK1 e2 v ts' rest :: s.kont⟩]

/-- The reader's successors of `returning v`: with a function activation's frame on top, the value is
returned to the caller in the saved block and the frame is consumed; nothing is allocated. Any other top
frame, or no frame, has no successor. -/
def asuccReturning (s : State) (v : Id) : List (Option Move) :=
  match s.kont with
  | [] => []
  | f :: k =>
    match f with
    | .callRet _ saved => [some ⟨.none, .ret v, saved, k⟩]
    | _ => []

/-! ## The static reader, part 3: the successors of a returned value

The control holds a value `v` and the top frame of the continuation says what to do with it. The frames fall in
three groups (expression assembly; displays, operators and tests inside an expression; statements), one function
per group, and a dispatcher that reads the top frame. Each function lists every successor the reader proposes:
`some m` is the machine move `m`, `none` is "give up". A frame of another group, and a frame no value is ever
returned to, gives no successor.

Conventions, as in the design's tables: the block stays `s.ctx`; the frame is consumed, so the continuation is
the rest `k`, with a new frame pushed on `k` where the table says so; an allocation gives the new object the
identity `s.nextId`; a raising outcome is the move to the control `raised` with nothing stored. Written from the
tables of the design (sections 3.2, 3.3, 3.4 and the case table of section 4), over the neutral layer and the
reader's own classifiers only. -/

/-- The reader's successors for a value `v` returned to a frame of the first group: attribute load, subscript
load, call assembly, `Add`, and comparison chains. `k` is the continuation under the frame.

* `attrK a`: the reader's attribute classifier decides. A slot of the instance, a class value reached through
  the instance, or a slot of the class itself returns the value found; a function found on the class goes to
  `bindMethod`; a miss in both namespaces raises; the outcome the model gives no meaning gives up.
* `subK1 e2`: evaluate the key, remembering the base. `subK2 b`: the reader's subscript classifier decides:
  a present key returns its value, an absent key raises, anything else gives up.
* `callFnK`, `callArgsK`: evaluate the arguments left to right, then go to `call`.
* `binK1 r`: evaluate the right operand. `binK2 l`: the reader's `Add` classifier decides: two joinable sequences
  allocate the joined display; two sequences that do not join raise; two primitives allocate a primitive or
  raise; anything else gives up.
* `cmpK1`: evaluate the first comparator (a chain with no operator or no comparator has no successor).
  `cmpK2 l op ops rest`: when the model gives the comparison no meaning the reader gives up; otherwise the
  comparison allocates a primitive and stops, or goes on to the next comparator, or raises. -/
def asuccRetA (s : State) (v : Id) (f : Frame) (k : List Frame) : List (Option Move) :=
  match f with
  | .attrK a =>
    match aAttrCase s v a with
    | .instSlot _ w => [some ⟨.none, .ret w, s.ctx, k⟩]
    | .viaClass _ _ w => [some ⟨.none, .ret w, s.ctx, k⟩]
    | .method _ _ w => [some ⟨.none, .bindMethod v w, s.ctx, k⟩]
    | .instMiss _ _ => [some ⟨.none, .raised, s.ctx, k⟩]
    | .clsSlot _ w => [some ⟨.none, .ret w, s.ctx, k⟩]
    | .out => [none]
  | .subK1 e2 => [some ⟨.none, .eval e2, s.ctx, .subK2 v :: k⟩]
  | .subK2 b =>
    match aSubCase s b v with
    | .hit _ w => [some ⟨.none, .ret w, s.ctx, k⟩]
    | .miss _ => [some ⟨.none, .raised, s.ctx, k⟩]
    | .out => [none]
  | .callFnK args =>
    match args with
    | [] => [some ⟨.none, .call v [] false, s.ctx, k⟩]
    | e :: es => [some ⟨.none, .eval e, s.ctx, .callArgsK v [] es (keyLitOf (e :: es)) :: k⟩]
  | .callArgsK fn done rest kl =>
    match rest with
    | [] => [some ⟨.none, .call fn (done ++ [v]) kl, s.ctx, k⟩]
    | e :: es => [some ⟨.none, .eval e, s.ctx, .callArgsK fn (done ++ [v]) es kl :: k⟩]
  | .binK1 r => [some ⟨.none, .eval r, s.ctx, .binK2 v :: k⟩]
  | .binK2 l =>
    match aAddCase (s.obj? l) (s.obj? v) with
    | .seqs q items => [some ⟨.alloc (.seq q items) (.other .display), .ret s.nextId, s.ctx, k⟩]
    | .seqRaise => [some ⟨.none, .raised, s.ctx, k⟩]
    | .prims =>
      [some ⟨.alloc .prim (.other .arith), .ret s.nextId, s.ctx, k⟩,
       some ⟨.none, .raised, s.ctx, k⟩]
    | .out => [none]
  | .cmpK1 ops rest =>
    match ops with
    | [] => []
    | op :: ops' =>
      match rest with
      | [] => []
      | e :: es => [some ⟨.none, .eval e, s.ctx, .cmpK2 v op ops' es :: k⟩]
  | .cmpK2 l op ops rest =>
    match aComparable op (s.obj? l) (s.obj? v) with
    | false => [none]
    | true =>
      match ops with
      | [] =>
        [some ⟨.alloc .prim (.other .compare), .ret s.nextId, s.ctx, k⟩,
         some ⟨.none, .raised, s.ctx, k⟩]
      | o2 :: ops' =>
        match rest with
        | [] => [some ⟨.none, .raised, s.ctx, k⟩]
        | e :: es =>
          [some ⟨.alloc .prim (.other .compare), .ret s.nextId, s.ctx, k⟩,
           some ⟨.none, .eval e, s.ctx, .cmpK2 v o2 ops' es :: k⟩,
           some ⟨.none, .raised, s.ctx, k⟩]
  | .seqK _ _ _ => []
  | .dictKeyK _ _ _ _ => []
  | .dictValK _ _ _ _ => []
  | .unaryK _ => []
  | .boolK _ _ => []
  | .ifExpK _ _ => []
  | .discardK _ => []
  | .assignK _ _ => []
  | .storeAttrK _ _ _ _ => []
  | .storeSubK1 _ _ _ _ => []
  | .storeSubK2 _ _ _ _ _ => []
  | .ifK _ _ _ => []
  | .retK => []
  | .callRet _ _ => []
  | .classEnd _ _ _ _ => []
  | .modEnd _ => []
  | .useK => []

/-- The reader's successors for a value `v` returned to a frame of the second group: displays, the two unary
operators, `and` / `or`, and the conditional expression. `k` is the continuation under the frame.

* `seqK q done rest`: an element the model gives the display no meaning with gives up; otherwise evaluate the
  next element, or allocate the display when none is left.
* `dictKeyK`: a `str` key goes on to its value; any other key gives up. `dictValK`: put the entry (the last
  equal key wins), then evaluate the next key, or allocate the dictionary when none is left; key and value
  lists of unequal length have no successor.
* `unaryK not`: a truth test: a testable value allocates a primitive; a verifier result or a missing object
  gives up. `unaryK usub`: a primitive allocates a primitive or raises; anything else gives up.
* `boolK op []`: the last operand is returned untested. `boolK op (e :: es)`: a testable value is either
  returned or dropped for the next operand (both branches of the truth test); otherwise the reader gives up.
* `ifExpK b o`: a testable value goes to either arm; otherwise the reader gives up. -/
def asuccRetB (s : State) (v : Id) (f : Frame) (k : List Frame) : List (Option Move) :=
  match f with
  | .attrK _ => []
  | .subK1 _ => []
  | .subK2 _ => []
  | .callFnK _ => []
  | .callArgsK _ _ _ _ => []
  | .binK1 _ => []
  | .binK2 _ => []
  | .cmpK1 _ _ => []
  | .cmpK2 _ _ _ _ => []
  | .seqK q done rest =>
    match aElemOk q (s.obj? v) with
    | false => [none]
    | true =>
      match rest with
      | [] => [some ⟨.alloc (.seq q (done ++ [v])) (.other .display), .ret s.nextId, s.ctx, k⟩]
      | e :: es => [some ⟨.none, .eval e, s.ctx, .seqK q (done ++ [v]) es :: k⟩]
  | .dictKeyK acc ve ks vs =>
    match strKey (s.obj? v) with
    | some key => [some ⟨.none, .eval ve, s.ctx, .dictValK acc key ks vs :: k⟩]
    | none => [none]
  | .dictValK acc key ks vs =>
    match ks with
    | [] =>
      match vs with
      | [] => [some ⟨.alloc (.dict (assocPut acc key v)) (.other .display), .ret s.nextId, s.ctx, k⟩]
      | _ :: _ => []
    | k2 :: ks' =>
      match vs with
      | [] => []
      | v2 :: vs' => [some ⟨.none, .eval k2, s.ctx, .dictKeyK (assocPut acc key v) v2 ks' vs' :: k⟩]
  | .unaryK op =>
    match op with
    | .not =>
      match aPlainObj (s.obj? v) with
      | true => [some ⟨.alloc .prim (.other .unary), .ret s.nextId, s.ctx, k⟩]
      | false => [none]
    | .usub =>
      match aIsPrimObj (s.obj? v) with
      | true =>
        [some ⟨.alloc .prim (.other .unary), .ret s.nextId, s.ctx, k⟩,
         some ⟨.none, .raised, s.ctx, k⟩]
      | false => [none]
  | .boolK op rest =>
    match rest with
    | [] => [some ⟨.none, .ret v, s.ctx, k⟩]
    | e :: es =>
      match aPlainObj (s.obj? v) with
      | true =>
        [some ⟨.none, .ret v, s.ctx, k⟩,
         some ⟨.none, .eval e, s.ctx, .boolK op es :: k⟩]
      | false => [none]
  | .ifExpK b o =>
    match aPlainObj (s.obj? v) with
    | true =>
      [some ⟨.none, .eval b, s.ctx, k⟩,
       some ⟨.none, .eval o, s.ctx, k⟩]
    | false => [none]
  | .discardK _ => []
  | .assignK _ _ => []
  | .storeAttrK _ _ _ _ => []
  | .storeSubK1 _ _ _ _ => []
  | .storeSubK2 _ _ _ _ _ => []
  | .ifK _ _ _ => []
  | .retK => []
  | .callRet _ _ => []
  | .classEnd _ _ _ _ => []
  | .modEnd _ => []
  | .useK => []

/-- The reader's successors for a value `v` returned to a frame of the third group: the statement frames. `k`
is the continuation under the frame.

* `discardK rest`: an expression statement's value is dropped. `assignK ts rest`: go to `assign`.
* `storeAttrK a w ts rest`: `v` is the object stored on; the reader's namespace classifier gives the namespace
  and its entries, and the store puts `w` under `a`; no namespace gives up.
* `storeSubK1 e2 w ts rest`: evaluate the key, remembering the base and whether the key expression is a `str`
  literal.
* `storeSubK2 b false ..`: a computed-key store: the reader gives up here, before it consults any classifier.
  `storeSubK2 b true ..`: the reader's subscript-store classifier gives the key and the entries, and the store
  puts `w` under the key; anything else gives up.
* `ifK body orelse rest`: a testable value goes to either branch (the branch's statements, then the rest of the
  block); a verifier result or a missing object gives up.
* `retK`: go to `returning`. `useK`: the use point: go to `used`. -/
def asuccRetS (s : State) (v : Id) (f : Frame) (k : List Frame) : List (Option Move) :=
  match f with
  | .attrK _ => []
  | .subK1 _ => []
  | .subK2 _ => []
  | .callFnK _ => []
  | .callArgsK _ _ _ _ => []
  | .binK1 _ => []
  | .binK2 _ => []
  | .cmpK1 _ _ => []
  | .cmpK2 _ _ _ _ => []
  | .seqK _ _ _ => []
  | .dictKeyK _ _ _ _ => []
  | .dictValK _ _ _ _ => []
  | .unaryK _ => []
  | .boolK _ _ => []
  | .ifExpK _ _ => []
  | .discardK rest => [some ⟨.none, .exec rest, s.ctx, k⟩]
  | .assignK ts rest => [some ⟨.none, .assign v ts rest, s.ctx, k⟩]
  | .storeAttrK a w ts rest =>
    match aNsTarget s v with
    | some (ns, es) => [some ⟨.setDict ns (assocPut es a w), .assign w ts rest, s.ctx, k⟩]
    | none => [none]
  | .storeSubK1 e2 w ts rest =>
    [some ⟨.none, .eval e2, s.ctx, .storeSubK2 v e2.isStrConst w ts rest :: k⟩]
  | .storeSubK2 b kl w ts rest =>
    match kl with
    | false => [none]
    | true =>
      match aSubTarget s b v with
      | some (key, es) => [some ⟨.setDict b (assocPut es key w), .assign w ts rest, s.ctx, k⟩]
      | none => [none]
  | .ifK body orelse rest =>
    match aPlainObj (s.obj? v) with
    | true =>
      [some ⟨.none, .exec (body ++ rest), s.ctx, k⟩,
       some ⟨.none, .exec (orelse ++ rest), s.ctx, k⟩]
    | false => [none]
  | .retK => [some ⟨.none, .returning v, s.ctx, k⟩]
  | .callRet _ _ => []
  | .classEnd _ _ _ _ => []
  | .modEnd _ => []
  | .useK => [some ⟨.none, .used v, s.ctx, k⟩]

/-- The reader's successors when the control holds the returned value `v`: the top frame of the continuation
picks the group function, which gets that frame and the continuation under it. An empty continuation has no
successor, and neither has a top frame no value is returned to (`callRet`, `classEnd`, `modEnd`). -/
def asuccRet (s : State) (v : Id) : List (Option Move) :=
  match s.kont with
  | [] => []
  | f :: k =>
    match f with
    | .attrK _ => asuccRetA s v f k
    | .subK1 _ => asuccRetA s v f k
    | .subK2 _ => asuccRetA s v f k
    | .callFnK _ => asuccRetA s v f k
    | .callArgsK _ _ _ _ => asuccRetA s v f k
    | .binK1 _ => asuccRetA s v f k
    | .binK2 _ => asuccRetA s v f k
    | .cmpK1 _ _ => asuccRetA s v f k
    | .cmpK2 _ _ _ _ => asuccRetA s v f k
    | .seqK _ _ _ => asuccRetB s v f k
    | .dictKeyK _ _ _ _ => asuccRetB s v f k
    | .dictValK _ _ _ _ => asuccRetB s v f k
    | .unaryK _ => asuccRetB s v f k
    | .boolK _ _ => asuccRetB s v f k
    | .ifExpK _ _ => asuccRetB s v f k
    | .discardK _ => asuccRetS s v f k
    | .assignK _ _ => asuccRetS s v f k
    | .storeAttrK _ _ _ _ => asuccRetS s v f k
    | .storeSubK1 _ _ _ _ => asuccRetS s v f k
    | .storeSubK2 _ _ _ _ _ => asuccRetS s v f k
    | .ifK _ _ _ => asuccRetS s v f k
    | .retK => asuccRetS s v f k
    | .callRet _ _ => []
    | .classEnd _ _ _ _ => []
    | .modEnd _ => []
    | .useK => asuccRetS s v f k

/-! ## The static reader, part 4: calls, and the exploration vocabulary

`asuccCall` proposes the reader's successors at a call, by the shape of the callee object. The summary of an
exploration, its join, the leaf reading of a state, and the projection of a three-valued reading onto a verdict
follow. All of it is written over the neutral layer and the reader's own classifiers; none of it mentions the
reference relation. -/

/-! ### The reader at a call -/

/-- The reader's successors at the control `call fn args kl`. A `none` in the list means the reader gives up; the
empty list means the reader proposes nothing. Every proposed successor keeps the block and the continuation,
except entering a function. By the callee object `s.obj? fn`:

* the designated verifier: with every argument a primitive, a fresh verifier result or a raise; otherwise give up;
* `len`: a wrong argument count raises; on one argument that is present and is no verifier result, a fresh
  primitive or a raise; on any other argument give up;
* `id`: a wrong argument count raises; on one argument, a fresh primitive;
* `setattr` whose key is not a `str` literal (`kl = false`): give up, before the argument count or the target is
  looked at; with a literal key: a wrong argument count raises, a target the model knows is stored into and the
  call evaluates to `None`, any other target gives up;
* `vars`: the namespace of its one instance argument, itself; otherwise give up;
* a function: give up when it already has an activation on the continuation (recursion); else with the right
  argument count enter the body in a new activation, one new cell per local name, the parameters' cells holding
  the arguments, the caller's block kept in a `callRet` frame; with a wrong count, raise;
* a class: without arguments allocate the instance namespace and go on to make the instance; with arguments, raise;
* a bound method: call its function with the receiver put first (never as a literal-key call);
* a verifier result: give up;
* any other object: raise when calling it raises (`aNotCallable`); a missing object proposes nothing. -/
def asuccCall (s : State) (fn : Id) (args : List Id) (kl : Bool) : List (Option Move) :=
  match s.obj? fn with
  | some .verifierFn =>
    match aAllPrims s args with
    | true =>
      [some ⟨.alloc .vresult .verifier, .ret s.nextId, s.ctx, s.kont⟩,
       some ⟨.none, .raised, s.ctx, s.kont⟩]
    | false => [none]
  | some (.builtin .len) =>
    match single? args with
    | none => [some ⟨.none, .raised, s.ctx, s.kont⟩]
    | some x =>
      match aPlainObj (s.obj? x) with
      | true =>
        [some ⟨.alloc .prim (.other (.builtin .len)), .ret s.nextId, s.ctx, s.kont⟩,
         some ⟨.none, .raised, s.ctx, s.kont⟩]
      | false => [none]
  | some (.builtin .id) =>
    match single? args with
    | none => [some ⟨.none, .raised, s.ctx, s.kont⟩]
    | some _ => [some ⟨.alloc .prim (.other (.builtin .id)), .ret s.nextId, s.ctx, s.kont⟩]
  | some (.builtin .setattr) =>
    match kl with
    | false => [none]
    | true =>
      match triple? args with
      | none => [some ⟨.none, .raised, s.ctx, s.kont⟩]
      | some (o, key, w) =>
        match aSetattrTarget s o key with
        | some (ns, es, a) =>
          [some ⟨.setDict ns (assocPut es a w), .eval (.constant .none), s.ctx, s.kont⟩]
        | none => [none]
  | some (.builtin .vars) =>
    match aVarsTarget s args with
    | some ns => [some ⟨.none, .ret ns, s.ctx, s.kont⟩]
    | none => [none]
  | some (.func ps body env) =>
    match (activeFns s.kont).contains fn with
    | true => [none]
    | false =>
      match ps.length == args.length with
      | true =>
        [some ⟨.newCells ((aFnLocals ps body).map (fun x => (ps.zip args).lookup x)),
               .exec body,
               { kind := .function, env := mkScope (aFnLocals ps body) s.cells.length :: env },
               .callRet fn s.ctx :: s.kont⟩]
      | false => [some ⟨.none, .raised, s.ctx, s.kont⟩]
  | some (.cls _ _) =>
    match args with
    | [] => [some ⟨.alloc (.dict []) (.other .instNs), .mkInst fn s.nextId, s.ctx, s.kont⟩]
    | _ :: _ => [some ⟨.none, .raised, s.ctx, s.kont⟩]
  | some (.bound r f) => [some ⟨.none, .call f (r :: args) false, s.ctx, s.kont⟩]
  | some .vresult => [none]
  | o =>
    match aNotCallable o with
    | true => [some ⟨.none, .raised, s.ctx, s.kont⟩]
    | false => []

/-! ### Exploration: the summary of what the reader saw, and its join -/

/-- What an exploration from a state found about the use: no explored path reaches the use; every use reached
is of a value allocated by a call to the designated verifier; every use reached is of a value from elsewhere;
or the reader cannot say (it gave up, ran out of fuel, or the paths disagree). -/
inductive Summary where
  | noUse
  | credit
  | noCredit
  | unknown
  deriving DecidableEq

/-- Join two summaries: `noUse` is the unit, two `credit` give `credit`, two `noCredit` give `noCredit`, and
every other pairing gives `unknown`. -/
def Summary.join (a b : Summary) : Summary :=
  match a with
  | .noUse => b
  | .credit =>
    match b with
    | .noUse => .credit
    | .credit => .credit
    | .noCredit => .unknown
    | .unknown => .unknown
  | .noCredit =>
    match b with
    | .noUse => .noCredit
    | .credit => .unknown
    | .noCredit => .noCredit
    | .unknown => .unknown
  | .unknown => .unknown

/-- Join a list of summaries; the empty list gives `noUse`. -/
def joinAll (xs : List Summary) : Summary :=
  xs.foldr Summary.join .noUse

/-- What one state says by itself: at the use of a value, `credit` exactly when the allocation origin of that
identity is a verifier call (the origin is read, never the object kind), else `noCredit`; every other control
says nothing. -/
def leaf (s : State) : Summary :=
  match s.ctl with
  | .used v => if s.origin? v = some .verifier then .credit else .noCredit
  | _ => .noUse

/-! ### Projection onto a verdict -/

/-- The reader's answer for a program: the use is of a verifier result on every path, of another value on every
path, or the reader cannot say. -/
inductive Reading3 where
  | credit
  | noCredit
  | unknown
  deriving DecidableEq

/-- The verdict reading of the reader's answer: only `credit` holds; `noCredit` and `unknown` are both not
established. -/
def toReading (r : Reading3) : Assure.Verdict.Reading :=
  match r with
  | .credit => .holds
  | .noCredit => .notEstablished
  | .unknown => .notEstablished

/-- The verdict for an obligation from the reader's answer: `credit` holds with no gap; `noCredit` is not
established for a missing premise; `unknown` is not established for a representation gap. -/
def toVerdict (obligation : String) (premises : List String) (r : Reading3) : Assure.Verdict.Verdict :=
  { obligation := obligation
    reading := toReading r
    gap :=
      match r with
      | .credit => none
      | .noCredit => some .missingPremise
      | .unknown => some .representation
    premises := premises }

/-- Every projected verdict is well formed: the decided reading carries no gap, an undecided one carries one. -/
theorem toVerdict_wellFormed (o : String) (ps : List String) (r : Reading3) :
    (toVerdict o ps r).wellFormed = true := by
  cases r <;> rfl

/-- An `unknown` answer never passes as established: its reading is `notEstablished` and its gap is the
representation gap. -/
theorem unknown_is_not_established (o : String) (ps : List String) :
    toReading .unknown = .notEstablished ∧ (toVerdict o ps .unknown).gap = some .representation :=
  ⟨rfl, rfl⟩

/-! ### The reader's dispatcher, its exploration and its answer -/

/-- A state the reader's table has no row for makes the reader give up: an empty list of proposals becomes the one
proposal to give up; a list with a proposal in it is unchanged. -/
def orGiveUp (xs : List (Option Move)) : List (Option Move) :=
  match xs with
  | [] => [none]
  | x :: rest => x :: rest

/-- The reader's successors of a machine state, by its control: `some m` is a successor described by its store
change, control, block and continuation; `none` says the reader gives up at this state. One function per control,
and a control whose function has no row for the state gives up (`orGiveUp`). A method to bind and an instance to
make allocate one object and return its identity. Only a use and a raise are final: they alone have the empty
list. A state outside the model makes the reader give up. -/
def asuccR (V : Ident) (s : State) : List (Option Move) :=
  match s.ctl with
  | .eval e => orGiveUp (asuccEval V s e)
  | .ret v => orGiveUp (asuccRet s v)
  | .exec ss => orGiveUp (asuccExec s ss)
  | .assign v ts rest => orGiveUp (asuccAssign s v ts rest)
  | .call fn args kl => orGiveUp (asuccCall s fn args kl)
  | .bindMethod r f => [some ⟨.alloc (.bound r f) (.other .boundMethod), .ret s.nextId, s.ctx, s.kont⟩]
  | .mkInst c ns => [some ⟨.alloc (.inst c ns) (.other .instance), .ret s.nextId, s.ctx, s.kont⟩]
  | .returning v => orGiveUp (asuccReturning s v)
  | .used _ => []
  | .raised => []
  | .outside => [none]

/-- Giving up in place of an empty list never yields the empty list. -/
theorem orGiveUp_ne_nil (xs : List (Option Move)) : orGiveUp xs ≠ [] := by
  cases xs <;> simp [orGiveUp]

/-- A list with a proposal in it is unchanged. -/
theorem orGiveUp_cons (x : Option Move) (rest : List (Option Move)) : orGiveUp (x :: rest) = x :: rest := rfl

/-- Every proposal of a control's function is a proposal of the dispatcher. -/
theorem mem_orGiveUp {m : Option Move} {xs : List (Option Move)} (h : m ∈ xs) : m ∈ orGiveUp xs := by
  cases xs with
  | nil => simp at h
  | cons x rest => exact h

/-- The reader has no successor only at a use or a raise: every other state either has a proposal or gives up. -/
theorem asuccR_nil (V : Ident) (s : State) (h : asuccR V s = []) : (∃ v, s.ctl = .used v) ∨ s.ctl = .raised := by
  cases hc : s.ctl with
  | eval e => simp only [asuccR, hc] at h; exact absurd h (orGiveUp_ne_nil _)
  | ret v => simp only [asuccR, hc] at h; exact absurd h (orGiveUp_ne_nil _)
  | exec ss => simp only [asuccR, hc] at h; exact absurd h (orGiveUp_ne_nil _)
  | assign v ts rest => simp only [asuccR, hc] at h; exact absurd h (orGiveUp_ne_nil _)
  | call fn args kl => simp only [asuccR, hc] at h; exact absurd h (orGiveUp_ne_nil _)
  | bindMethod r f => simp [asuccR, hc] at h
  | mkInst c ns => simp [asuccR, hc] at h
  | returning v => simp only [asuccR, hc] at h; exact absurd h (orGiveUp_ne_nil _)
  | used v => exact Or.inl ⟨v, rfl⟩
  | raised => exact Or.inr rfl
  | outside => simp [asuccR, hc] at h

/-- The reader's successors of an abstract state: giving up is absorbing; a running state takes each proposed
move to the machine state it describes, and a proposal to give up to `gaveUp`. -/
def asucc (V : Ident) : AState → List AState
  | .gaveUp => [.gaveUp]
  | .run s => (asuccR V s).map (fun m => match m with
      | none => .gaveUp | some m => .run (s.next m.eff m.ctl m.ctx m.kont))

/-- Explore every path from an abstract state, with fuel: no fuel left, or a state where the reader gave up, is
`unknown`; otherwise what the state says by itself joined with what every successor's exploration says. -/
def explore (V : Ident) : Nat → AState → Summary
  | 0, _ => .unknown
  | _ + 1, .gaveUp => .unknown
  | n + 1, .run s => (leaf s).join (joinAll ((asucc V (.run s)).map (explore V n)))

/-- The reader's answer for a program: explore from its initial state; `credit` and `noCredit` stand, and every
other summary (no path reaches the use, or the reader cannot say) is `unknown`. -/
def resolve (V : Ident) (fuel : Nat) (p : Program) : Reading3 :=
  match explore V fuel (.run p.initial) with
  | .credit => .credit | .noCredit => .noCredit | _ => .unknown

end Reader

/-! # 4. Agreement, lock-step and the theorems

Everything below mentions both sides: the reference semantics (`Ref`) and the static reader (`Reader`). The
bridges say the reader's separately written classifiers and scope table agree with the semantics' own; the lock
lemmas say every step of the semantics is one of the reader's proposals or a state where the reader gives up; the
fact lemmas read each rule's label, store change and control; the chain carries those along a run; the theorems
close the section. -/

open Ref Reader

/-! ## Bridges (B1): the reader's copies agree with the semantics' definitions

One lemma per classifier K1-K19 and per scope-table function: the reader's separately written copy equals the
definition the reference semantics owns. A lock case rewrites with these, so a premise stated on a semantics
classifier decides the reader's match on its own copy.

Twelve classifier bridges are `rfl`: the two texts have the same match alternatives (K7-K12, K14-K19). The other
seven are staged: K1, K6 and K13 because the two texts test a condition in two forms (an `if` on a proposition in
the reader, a `match` on a Boolean in the semantics); K3 because it is recursive on the chain, which `rfl` does
not unfold; K2, K4 and K5 because they call K1 or K3 (K6 calls K3 as well). The scope table is recursive over
targets and statements, so its eight bridges are structural theorems or rewrite with one. -/

/-! ### Scope table -/

/-- The two scope tables agree on the `Name` targets of an assignment. -/
theorem aTargetNames_eq (ts : List Target) : aTargetNames ts = targetNames ts := by
  induction ts with
  | nil => rfl
  | cons t rest ih => cases t <;> simp only [aTargetNames, targetNames, ih]

mutual
/-- The two scope tables agree on the names a statement binds in its own block. -/
theorem aBinds_eq : ∀ st : Stmt, aBinds st = stmtBinds st
  | .functionDef _ _ _ => by simp only [aBinds, stmtBinds]
  | .classDef _ _ => by simp only [aBinds, stmtBinds]
  | .ret _ => by simp only [aBinds, stmtBinds]
  | .assign ts _ => by simp only [aBinds, stmtBinds, aTargetNames_eq ts]
  | .expr _ => by simp only [aBinds, stmtBinds]
  | .nonlocal _ => by simp only [aBinds, stmtBinds]
  | .pass => by simp only [aBinds, stmtBinds]
  | .ifStmt _ body orelse => by simp only [aBinds, stmtBinds, aBindsList_eq body, aBindsList_eq orelse]

/-- The two scope tables agree on the names a block binds. -/
theorem aBindsList_eq : ∀ ss : List Stmt, aBindsList ss = bindsList ss
  | [] => by simp only [aBindsList, bindsList]
  | st :: ss => by simp only [aBindsList, bindsList, aBinds_eq st, aBindsList_eq ss]
end

mutual
/-- The two scope tables agree on the names a statement declares `nonlocal` in its own block. -/
theorem aNonlocals_eq : ∀ st : Stmt, aNonlocals st = stmtNonlocals st
  | .functionDef _ _ _ => by simp only [aNonlocals, stmtNonlocals]
  | .classDef _ _ => by simp only [aNonlocals, stmtNonlocals]
  | .ret _ => by simp only [aNonlocals, stmtNonlocals]
  | .assign _ _ => by simp only [aNonlocals, stmtNonlocals]
  | .expr _ => by simp only [aNonlocals, stmtNonlocals]
  | .nonlocal _ => by simp only [aNonlocals, stmtNonlocals]
  | .pass => by simp only [aNonlocals, stmtNonlocals]
  | .ifStmt _ body orelse => by
    simp only [aNonlocals, stmtNonlocals, aNonlocalsList_eq body, aNonlocalsList_eq orelse]

/-- The two scope tables agree on the names a block declares `nonlocal`. -/
theorem aNonlocalsList_eq : ∀ ss : List Stmt, aNonlocalsList ss = nonlocalsList ss
  | [] => by simp only [aNonlocalsList, nonlocalsList]
  | st :: ss => by simp only [aNonlocalsList, nonlocalsList, aNonlocals_eq st, aNonlocalsList_eq ss]
end

/-- The two scope tables agree on the locals of a function block. -/
theorem aFnLocals_eq (params : List Ident) (body : List Stmt) : aFnLocals params body = fnLocals params body := by
  unfold aFnLocals fnLocals
  rw [aBindsList_eq, aNonlocalsList_eq]

/-- The two scope tables agree on the names a class body puts in its namespace. -/
theorem aClassBinds_eq (body : List Stmt) : aClassBinds body = classBinds body := by
  unfold aClassBinds classBinds
  rw [aBindsList_eq, aNonlocalsList_eq]

/-- The two scope tables agree on the names a class body declares `nonlocal`. -/
theorem aClassNonlocals_eq (body : List Stmt) : aClassNonlocals body = classNonlocals body :=
  aNonlocalsList_eq body

/-! ### Classifiers K1-K19 -/

/-- K1 bridge. Staged: the reader tests `x = V` and each ambient name by `if`; the semantics matches on
`x == V` and then on the string literals. One case per equality, in the table's order. -/
theorem aAmbientOf_eq (V x : Ident) : aAmbientOf V x = ambientOf V x := by
  unfold aAmbientOf ambientOf
  by_cases h : x = V
  · subst h
    simp
  · have hb : (x == V) = false := by simpa using h
    simp only [h, hb, ↓reduceIte]
    by_cases h1 : x = "len"
    · subst h1; rfl
    · by_cases h2 : x = "id"
      · subst h2; rfl
      · by_cases h3 : x = "setattr"
        · subst h3; rfl
        · by_cases h4 : x = "vars"
          · subst h4; rfl
          · simp only [h1, h2, h3, h4, ↓reduceIte]

/-- K2 bridge. The two texts are the same; it rewrites with K1. -/
theorem aReadGlobal_eq (V : Ident) (s : State) (x : Ident) : aReadGlobal V s x = readGlobal V s x := by
  unfold aReadGlobal readGlobal
  rw [aAmbientOf_eq]

/-- K3 bridge. The two texts are the same; the definition is recursive on the chain, so the proof is an
induction on it. -/
theorem aChainCell_eq (env : Env) (x : Ident) : aChainCell env x = chainCell env x := by
  induction env with
  | nil => rfl
  | cons sc rest ih =>
    unfold aChainCell chainCell
    rw [ih]

/-- K4 bridge. The two texts are the same; it rewrites with K3 and K2. -/
theorem aReadChain_eq (V : Ident) (s : State) (env : Env) (x : Ident) :
    aReadChain V s env x = readChain V s env x := by
  unfold aReadChain readChain
  rw [aChainCell_eq, aReadGlobal_eq]

/-- K5 bridge. The two texts are the same; it rewrites with K2 and K4. -/
theorem aReadName_eq (V : Ident) (s : State) (x : Ident) : aReadName V s x = readName V s x := by
  unfold aReadName readName
  simp only [aReadGlobal_eq, aReadChain_eq]

/-- K6 bridge. Staged: it rewrites with K3, and the reader tests `c < s.cells.length` by `if` where the semantics
matches on the Boolean of the same comparison. One case on the chain's cell, then one on the comparison. -/
theorem aCellTarget_eq (s : State) (env : Env) (x : Ident) : aCellTarget s env x = cellTarget s env x := by
  unfold aCellTarget cellTarget
  rw [aChainCell_eq]
  cases chainCell env x with
  | some c =>
    by_cases h : c < s.cells.length
    · simp [h]
    · simp [h]
  | none => rfl

/-- K7 bridge. -/
theorem aIsPrimObj_eq (o : Option Obj) : aIsPrimObj o = isPrimObj o := rfl

/-- K8 bridge. -/
theorem aPlainObj_eq (o : Option Obj) : aPlainObj o = plainObj o := rfl

/-- K9 bridge. -/
theorem aAttrCase_eq (s : State) (v : Id) (a : Ident) : aAttrCase s v a = attrCase s v a := rfl

/-- K10 bridge. -/
theorem aNsTarget_eq (s : State) (v : Id) : aNsTarget s v = nsTarget s v := rfl

/-- K11 bridge. -/
theorem aSubCase_eq (s : State) (b v : Id) : aSubCase s b v = subCase s b v := rfl

/-- K12 bridge. -/
theorem aSubTarget_eq (s : State) (b v : Id) : aSubTarget s b v = subTarget s b v := rfl

/-- K13 bridge. Staged: for two sequences the reader tests `q = q'` by `if` and then matches on the kind; the
semantics matches on `q == q'` and the kind together. One case per operand, then one per kind. -/
theorem aAddCase_eq (o1 o2 : Option Obj) : aAddCase o1 o2 = addCase o1 o2 := by
  cases o1 with
  | none => rfl
  | some x =>
    cases x with
    | seq q a =>
      cases o2 with
      | none => rfl
      | some y =>
        cases y with
        | seq q' b => cases q <;> cases q' <;> rfl
        | _ => rfl
    | _ => rfl

/-- K14 bridge. -/
theorem aComparable_eq (op : CmpOperator) (o1 o2 : Option Obj) : aComparable op o1 o2 = comparable op o1 o2 :=
  rfl

/-- K15 bridge. -/
theorem aElemOk_eq (q : SeqKind) (o : Option Obj) : aElemOk q o = elemOk q o := rfl

/-- K16 bridge. -/
theorem aAllPrims_eq (s : State) (args : List Id) : aAllPrims s args = allPrims s args := rfl

/-- K17 bridge. -/
theorem aSetattrTarget_eq (s : State) (o key : Id) : aSetattrTarget s o key = setattrTarget s o key := rfl

/-- K18 bridge. -/
theorem aVarsTarget_eq (s : State) (args : List Id) : aVarsTarget s args = varsTarget s args := rfl

/-- K19 bridge. -/
theorem aNotCallable_eq (o : Option Obj) : aNotCallable o = notCallable o := rfl

/-! Shared lemmas of the proof chain (DESIGN-FINAL section 5): predicates closed under the reader's join (J1, J2),
composition and splitting of runs (T1), the store accessor facts the neutral layer does not prove, and the scope
fact N1. Nothing here mentions a rule of either side beyond `Steps`, `Summary.join`, `joinAll` and the scope
table. -/


/-! ## J1: predicates closed under the join -/

/-- A predicate on summaries is closed under the join when a join that satisfies it has both arguments
satisfying it. -/
def Closed (Q : Summary → Prop) : Prop := ∀ a b, Q (a.join b) → Q a ∧ Q b

/-- "Not `unknown`" is closed: a join that is not `unknown` has no `unknown` argument. -/
theorem shared_closed_ne_unknown : Closed (· ≠ .unknown) := by
  intro a b h
  cases a <;> cases b <;> simp [Summary.join] at h ⊢

/-- "`credit` or `noUse`" is closed. -/
theorem shared_closed_credit : Closed (fun x => x = .credit ∨ x = .noUse) := by
  intro a b h
  cases a <;> cases b <;> simp [Summary.join] at h ⊢

/-- "`noCredit` or `noUse`" is closed. -/
theorem shared_closed_noCredit : Closed (fun x => x = .noCredit ∨ x = .noUse) := by
  intro a b h
  cases a <;> cases b <;> simp [Summary.join] at h ⊢

/-! ## J2: a closed predicate of a joined list holds of every element -/

/-- The join of the empty list. -/
theorem shared_joinAll_nil : joinAll [] = Summary.noUse := rfl

/-- The join of a list is the head joined with the join of the tail. -/
theorem shared_joinAll_cons (x : Summary) (xs : List Summary) : joinAll (x :: xs) = x.join (joinAll xs) := rfl

/-- J2. A closed predicate that holds of the join of a list holds of every element. -/
theorem shared_joinAll_closed {Q : Summary → Prop} (hQ : Closed Q) {xs : List Summary} (h : Q (joinAll xs)) :
    ∀ x ∈ xs, Q x := by
  induction xs with
  | nil =>
    intro x hx
    cases hx
  | cons y ys ih =>
    intro x hx
    have hj : Q y ∧ Q (joinAll ys) := hQ y (joinAll ys) h
    cases hx with
    | head => exact hj.1
    | tail _ hm => exact ih hj.2 x hm

/-- J1 and J2 together, in the shape one unfolding of the exploration has: a closed predicate of
`a.join (joinAll xs)` holds of `a` and of every element of `xs`. -/
theorem shared_join_joinAll_closed {Q : Summary → Prop} (hQ : Closed Q) {a : Summary} {xs : List Summary}
    (h : Q (a.join (joinAll xs))) : Q a ∧ ∀ x ∈ xs, Q x :=
  ⟨(hQ a (joinAll xs) h).1, shared_joinAll_closed hQ (hQ a (joinAll xs) h).2⟩

/-! ## T1: runs compose and split -/

/-- T1. Two runs, the second from where the first ends, make one run with the labels appended. -/
theorem steps_append {V : Ident} {s m t : State} {ls1 ls2 : List Label}
    (h1 : Steps V s ls1 m) (h2 : Steps V m ls2 t) : Steps V s (ls1 ++ ls2) t := by
  induction h1 with
  | refl => exact h2
  | cons hs _ ih => exact Steps.cons hs (ih h2)

/-- T1. A run whose labels are an append splits at the seam. -/
theorem steps_split {V : Ident} {s t : State} {ls1 ls2 : List Label}
    (h : Steps V s (ls1 ++ ls2) t) : ∃ m, Steps V s ls1 m ∧ Steps V m ls2 t := by
  induction ls1 generalizing s with
  | nil => exact ⟨s, Steps.refl, h⟩
  | cons l ls ih =>
    rw [List.cons_append] at h
    cases h with
    | cons hs hr =>
      obtain ⟨m, h1, h2⟩ := ih hr
      exact ⟨m, Steps.cons hs h1, h2⟩

/-- A run with no label does not move. -/
theorem shared_steps_nil_inv {V : Ident} {s t : State} (h : Steps V s [] t) : s = t := by
  cases h with
  | refl => rfl

/-- A run with a first label is that step, then a run. -/
theorem shared_steps_cons_inv {V : Ident} {s t : State} {l : Label} {ls : List Label}
    (h : Steps V s (l :: ls) t) : ∃ m, Step V s l m ∧ Steps V m ls t := by
  cases h with
  | cons hs hr => exact ⟨_, hs, hr⟩

/-- One step is a run of one label. -/
theorem shared_steps_single {V : Ident} {s t : State} {l : Label} (h : Step V s l t) : Steps V s [l] t :=
  Steps.cons h Steps.refl

/-- A run, then one more step. -/
theorem shared_steps_snoc {V : Ident} {s m t : State} {ls : List Label} {l : Label}
    (h1 : Steps V s ls m) (h2 : Step V m l t) : Steps V s (ls ++ [l]) t :=
  steps_append h1 (shared_steps_single h2)

/-- A run whose labels are `ls1 ++ l :: ls2` is a run, the step labelled `l`, then a run. -/
theorem shared_steps_split_at {V : Ident} {s t : State} {ls1 ls2 : List Label} {l : Label}
    (h : Steps V s (ls1 ++ l :: ls2) t) :
    ∃ m1 m2, Steps V s ls1 m1 ∧ Step V m1 l m2 ∧ Steps V m2 ls2 t := by
  obtain ⟨m1, h1, hr⟩ := steps_split h
  obtain ⟨m2, hs, h2⟩ := shared_steps_cons_inv hr
  exact ⟨m1, m2, h1, hs, h2⟩

/-! ## Store accessor facts: which identities and cells exist -/

/-- An identity that has an object was allocated. -/
theorem shared_obj_lt_nextId (s : State) (i : Id) (o : Obj) (h : s.obj? i = some o) : i < s.nextId := by
  simp only [State.obj?] at h
  cases hq : s.heap[i]? with
  | none => simp [hq] at h
  | some e => exact (List.getElem?_eq_some_iff.mp hq).1

/-- An identity that has an origin was allocated. -/
theorem shared_origin_lt_nextId (s : State) (i : Id) (g : Origin) (h : s.origin? i = some g) : i < s.nextId := by
  simp only [State.origin?] at h
  cases hq : s.heap[i]? with
  | none => simp [hq] at h
  | some e => exact (List.getElem?_eq_some_iff.mp hq).1

/-- An identity not yet allocated has no object. -/
theorem shared_obj_none_of_ge (s : State) (i : Id) (h : s.nextId ≤ i) : s.obj? i = none := by
  simp only [State.nextId] at h
  simp [State.obj?, List.getElem?_eq_none h]

/-- An identity not yet allocated has no origin. -/
theorem shared_origin_none_of_ge (s : State) (i : Id) (h : s.nextId ≤ i) : s.origin? i = none := by
  simp only [State.nextId] at h
  simp [State.origin?, List.getElem?_eq_none h]

/-- An allocated identity has an object. -/
theorem shared_obj_some_of_lt (s : State) (i : Id) (h : i < s.nextId) : ∃ o, s.obj? i = some o := by
  simp only [State.nextId] at h
  exact ⟨(s.heap[i]).obj, by simp [State.obj?, List.getElem?_eq_getElem h]⟩

/-- A cell that has a content exists. -/
theorem shared_cell_lt_length (s : State) (c : CellId) (x : Option Id) (h : s.cell? c = some x) :
    c < s.cells.length := by
  simp only [State.cell?] at h
  exact (List.getElem?_eq_some_iff.mp h).1

/-! ## Store accessor facts: `setObj` (a namespace update) -/

/-- The entry at the updated index carries the new object, when there is one. -/
theorem shared_setObjAt_obj_same (h : List Entry) (i : Nat) (o : Obj) :
    ((setObjAt h i o)[i]?).map Entry.obj = (h[i]?).map (fun _ => o) := by
  induction h generalizing i with
  | nil => rfl
  | cons e es ih =>
    cases i with
    | zero => simp [setObjAt]
    | succ n => simpa [setObjAt] using ih n

/-- Every other index keeps its entry. -/
theorem shared_setObjAt_other (h : List Entry) (i j : Nat) (o : Obj) (hne : j ≠ i) :
    (setObjAt h i o)[j]? = h[j]? := by
  induction h generalizing i j with
  | nil => rfl
  | cons e es ih =>
    cases i with
    | zero =>
      cases j with
      | zero => exact absurd rfl hne
      | succ m => simp [setObjAt]
    | succ n =>
      cases j with
      | zero => simp [setObjAt]
      | succ m =>
        have hne' : m ≠ n := fun hmn => hne (congrArg Nat.succ hmn)
        simpa [setObjAt] using ih n m hne'

/-- After a namespace update, the updated identity holds the new object exactly when it held one. -/
theorem shared_obj_setObj_same_map (s : State) (i : Id) (o : Obj) :
    (s.setObj i o).obj? i = (s.obj? i).map (fun _ => o) := by
  have hm := shared_setObjAt_obj_same s.heap i o
  simp only [State.obj?, State.setObj, hm]
  cases s.heap[i]? <;> rfl

/-- After a namespace update, the updated identity holds the new object (when it held one). -/
theorem shared_obj_setObj_same (s : State) (i : Id) (o o0 : Obj) (h : s.obj? i = some o0) :
    (s.setObj i o).obj? i = some o := by
  have hm := shared_setObjAt_obj_same s.heap i o
  simp only [State.obj?] at h
  simp only [State.obj?, State.setObj, hm]
  cases hq : s.heap[i]? with
  | none => simp [hq] at h
  | some e => rfl

/-- A namespace update of an identity not allocated changes no object. -/
theorem shared_obj_setObj_same_none (s : State) (i : Id) (o : Obj) (h : s.obj? i = none) :
    (s.setObj i o).obj? i = none := by
  have hm := shared_setObjAt_obj_same s.heap i o
  simp only [State.obj?] at h
  simp only [State.obj?, State.setObj, hm]
  cases hq : s.heap[i]? with
  | none => rfl
  | some e => simp [hq] at h

/-- A namespace update leaves the object at every other identity as it was. -/
theorem shared_obj_setObj_other (s : State) (i j : Id) (o : Obj) (hne : j ≠ i) :
    (s.setObj i o).obj? j = s.obj? j := by
  simp only [State.obj?, State.setObj, shared_setObjAt_other s.heap i j o hne]

/-- A namespace update changes no origin. -/
theorem shared_origin_setObj (s : State) (i j : Id) (o : Obj) : (s.setObj i o).origin? j = s.origin? j := by
  simp only [State.origin?, State.setObj, setObjAt_origin]

/-- A namespace update keeps the allocation counter. -/
theorem shared_nextId_setObj (s : State) (i : Id) (o : Obj) : (s.setObj i o).nextId = s.nextId := by
  simp only [State.nextId, State.setObj, setObjAt_length]

/-- A namespace update changes no cell. -/
theorem shared_cell_setObj (s : State) (i : Id) (o : Obj) (c : CellId) : (s.setObj i o).cell? c = s.cell? c :=
  rfl

/-! ## Store accessor facts: `setCell` -/

/-- After a write, an existing cell holds the value written. -/
theorem shared_cell_setCell_same (s : State) (c : CellId) (v : Id) (h : c < s.cells.length) :
    (s.setCell c v).cell? c = some (some v) := by
  simp [State.cell?, State.setCell, h]

/-- A write leaves every other cell as it was. -/
theorem shared_cell_setCell_other (s : State) (c c' : CellId) (v : Id) (hne : c' ≠ c) :
    (s.setCell c v).cell? c' = s.cell? c' := by
  have hne' : c ≠ c' := fun h => hne h.symm
  simp [State.cell?, State.setCell, List.getElem?_set_ne hne']

/-- A write keeps the number of cells. -/
theorem shared_cells_length_setCell (s : State) (c : CellId) (v : Id) :
    (s.setCell c v).cells.length = s.cells.length := by
  simp [State.setCell]

/-- A cell write changes no object. -/
theorem shared_obj_setCell (s : State) (c : CellId) (v : Id) (i : Id) : (s.setCell c v).obj? i = s.obj? i :=
  rfl

/-! ## Store accessor facts: `alloc` -/

/-- Allocation leaves the object at every earlier identity as it was. -/
theorem shared_obj_alloc_old (s : State) (o : Obj) (g : Origin) (i : Id) (h : i < s.nextId) :
    (s.alloc o g).obj? i = s.obj? i := by
  simp only [State.obj?, heap_alloc_old s o g i h]

/-- Allocation leaves the origin of every earlier identity as it was. -/
theorem shared_origin_alloc_old (s : State) (o : Obj) (g : Origin) (i : Id) (h : i < s.nextId) :
    (s.alloc o g).origin? i = s.origin? i := by
  simp only [State.origin?, heap_alloc_old s o g i h]

/-- Allocation keeps every object there is. -/
theorem shared_obj_alloc_keep (s : State) (o : Obj) (g : Origin) (i : Id) (o0 : Obj) (h : s.obj? i = some o0) :
    (s.alloc o g).obj? i = some o0 := by
  rw [shared_obj_alloc_old s o g i (shared_obj_lt_nextId s i o0 h)]
  exact h

/-- An object after an allocation was there before, or is the one allocated, at the next identity. -/
theorem shared_obj_alloc_inv (s : State) (o : Obj) (g : Origin) (i : Id) (o1 : Obj)
    (h : (s.alloc o g).obj? i = some o1) : s.obj? i = some o1 ∨ (i = s.nextId ∧ o1 = o) := by
  by_cases hi : i < s.nextId
  · left
    rw [shared_obj_alloc_old s o g i hi] at h
    exact h
  · right
    have hlt : i < (s.alloc o g).nextId := shared_obj_lt_nextId (s.alloc o g) i o1 h
    rw [nextId_alloc] at hlt
    have hi' : i = s.nextId := Nat.le_antisymm (Nat.le_of_lt_succ hlt) (Nat.le_of_not_lt hi)
    subst hi'
    rw [obj_alloc_new] at h
    exact ⟨rfl, (Option.some.inj h).symm⟩

/-- Allocation changes no cell. -/
theorem shared_cell_alloc (s : State) (o : Obj) (g : Origin) (c : CellId) : (s.alloc o g).cell? c = s.cell? c :=
  rfl

/-! ## Store accessor facts: `newCells` (a function activation's cells) and `putGlobal` -/

/-- New cells leave every existing cell as it was. -/
theorem shared_cell_newCells_old (s : State) (init : List (Option Id)) (c : CellId) (h : c < s.cells.length) :
    (s.applyEffect (.newCells init)).cell? c = s.cell? c := by
  simp [State.applyEffect, State.cell?, List.getElem?_append_left h]

/-- The `j`-th new cell is the cell numbered from the old cell count, and holds the `j`-th initial content. -/
theorem shared_cell_newCells_new (s : State) (init : List (Option Id)) (j : Nat) :
    (s.applyEffect (.newCells init)).cell? (s.cells.length + j) = init[j]? := by
  have hle : s.cells.length ≤ s.cells.length + j := Nat.le_add_right _ _
  simp only [State.applyEffect, State.cell?, List.getElem?_append_right hle, Nat.add_sub_cancel_left]

/-- New cells keep every cell content there is. -/
theorem shared_cell_newCells_keep (s : State) (init : List (Option Id)) (c : CellId) (x : Option Id)
    (h : s.cell? c = some x) : (s.applyEffect (.newCells init)).cell? c = some x := by
  rw [shared_cell_newCells_old s init c (shared_cell_lt_length s c x h)]
  exact h

/-- New cells add their number to the cell count. -/
theorem shared_cells_length_newCells (s : State) (init : List (Option Id)) :
    (s.applyEffect (.newCells init)).cells.length = s.cells.length + init.length := by
  simp [State.applyEffect]

/-- New cells change no object. -/
theorem shared_obj_newCells (s : State) (init : List (Option Id)) (i : Id) :
    (s.applyEffect (.newCells init)).obj? i = s.obj? i :=
  rfl

/-- Binding a module name changes no object. -/
theorem shared_obj_putGlobal (s : State) (x : Ident) (v : Id) (i : Id) : (s.putGlobal x v).obj? i = s.obj? i :=
  rfl

/-- Binding a module name changes no cell. -/
theorem shared_cell_putGlobal (s : State) (x : Ident) (v : Id) (c : CellId) :
    (s.putGlobal x v).cell? c = s.cell? c :=
  rfl

/-! ## How each store change shows in the successor state's heap, cells and module names -/

/-- Only the store change decides the objects of a successor state. -/
theorem shared_next_obj (s : State) (eff : Effect) (ctl : Ctl) (ctx : Ctx) (k : List Frame) (i : Id) :
    (s.next eff ctl ctx k).obj? i = (s.applyEffect eff).obj? i := rfl

/-- Only the store change decides the cell contents of a successor state. -/
theorem shared_next_cell (s : State) (eff : Effect) (ctl : Ctl) (ctx : Ctx) (k : List Frame) (c : CellId) :
    (s.next eff ctl ctx k).cell? c = (s.applyEffect eff).cell? c := rfl

/-- No store change: the heap stays. -/
theorem shared_next_none_heap (s : State) (ctl : Ctl) (ctx : Ctx) (k : List Frame) :
    (s.next .none ctl ctx k).heap = s.heap := rfl

/-- No store change: the cells stay. -/
theorem shared_next_none_cells (s : State) (ctl : Ctl) (ctx : Ctx) (k : List Frame) :
    (s.next .none ctl ctx k).cells = s.cells := rfl

/-- No store change: the module names stay. -/
theorem shared_next_none_globals (s : State) (ctl : Ctl) (ctx : Ctx) (k : List Frame) :
    (s.next .none ctl ctx k).globals = s.globals := rfl

/-- An allocation appends one entry to the heap. -/
theorem shared_next_alloc_heap (s : State) (o : Obj) (g : Origin) (ctl : Ctl) (ctx : Ctx) (k : List Frame) :
    (s.next (.alloc o g) ctl ctx k).heap = s.heap ++ [{ obj := o, origin := g }] := rfl

/-- An allocation keeps the cells. -/
theorem shared_next_alloc_cells (s : State) (o : Obj) (g : Origin) (ctl : Ctl) (ctx : Ctx) (k : List Frame) :
    (s.next (.alloc o g) ctl ctx k).cells = s.cells := rfl

/-- An allocation keeps the module names. -/
theorem shared_next_alloc_globals (s : State) (o : Obj) (g : Origin) (ctl : Ctl) (ctx : Ctx) (k : List Frame) :
    (s.next (.alloc o g) ctl ctx k).globals = s.globals := rfl

/-- A namespace update replaces one object in the heap. -/
theorem shared_next_setDict_heap (s : State) (ns : Id) (es : List (String × Id)) (ctl : Ctl) (ctx : Ctx)
    (k : List Frame) : (s.next (.setDict ns es) ctl ctx k).heap = setObjAt s.heap ns (.dict es) := rfl

/-- A namespace update keeps the cells. -/
theorem shared_next_setDict_cells (s : State) (ns : Id) (es : List (String × Id)) (ctl : Ctl) (ctx : Ctx)
    (k : List Frame) : (s.next (.setDict ns es) ctl ctx k).cells = s.cells := rfl

/-- A namespace update keeps the module names. -/
theorem shared_next_setDict_globals (s : State) (ns : Id) (es : List (String × Id)) (ctl : Ctl) (ctx : Ctx)
    (k : List Frame) : (s.next (.setDict ns es) ctl ctx k).globals = s.globals := rfl

/-- A cell write keeps the heap. -/
theorem shared_next_setCell_heap (s : State) (c : CellId) (v : Id) (ctl : Ctl) (ctx : Ctx) (k : List Frame) :
    (s.next (.setCell c v) ctl ctx k).heap = s.heap := rfl

/-- A cell write sets one cell. -/
theorem shared_next_setCell_cells (s : State) (c : CellId) (v : Id) (ctl : Ctl) (ctx : Ctx) (k : List Frame) :
    (s.next (.setCell c v) ctl ctx k).cells = s.cells.set c (some v) := rfl

/-- A cell write keeps the module names. -/
theorem shared_next_setCell_globals (s : State) (c : CellId) (v : Id) (ctl : Ctl) (ctx : Ctx) (k : List Frame) :
    (s.next (.setCell c v) ctl ctx k).globals = s.globals := rfl

/-- Binding a module name keeps the heap. -/
theorem shared_next_putGlobal_heap (s : State) (x : Ident) (v : Id) (ctl : Ctl) (ctx : Ctx) (k : List Frame) :
    (s.next (.putGlobal x v) ctl ctx k).heap = s.heap := rfl

/-- Binding a module name keeps the cells. -/
theorem shared_next_putGlobal_cells (s : State) (x : Ident) (v : Id) (ctl : Ctl) (ctx : Ctx) (k : List Frame) :
    (s.next (.putGlobal x v) ctl ctx k).cells = s.cells := rfl

/-- Binding a module name puts it in the module names. -/
theorem shared_next_putGlobal_globals (s : State) (x : Ident) (v : Id) (ctl : Ctl) (ctx : Ctx)
    (k : List Frame) : (s.next (.putGlobal x v) ctl ctx k).globals = assocPut s.globals x v := rfl

/-- New cells keep the heap. -/
theorem shared_next_newCells_heap (s : State) (init : List (Option Id)) (ctl : Ctl) (ctx : Ctx)
    (k : List Frame) : (s.next (.newCells init) ctl ctx k).heap = s.heap := rfl

/-- New cells are appended to the cells. -/
theorem shared_next_newCells_cells (s : State) (init : List (Option Id)) (ctl : Ctl) (ctx : Ctx)
    (k : List Frame) : (s.next (.newCells init) ctl ctx k).cells = s.cells ++ init := rfl

/-- New cells keep the module names. -/
theorem shared_next_newCells_globals (s : State) (init : List (Option Id)) (ctl : Ctl) (ctx : Ctx)
    (k : List Frame) : (s.next (.newCells init) ctl ctx k).globals = s.globals := rfl

/-! ## One fact per accessor over all six store changes -/

/-- A store change that is not a write of that cell keeps the cell's content. -/
theorem shared_cell_applyEffect_keep (s : State) (eff : Effect) (c : CellId) (x : Option Id)
    (hne : ∀ v, eff ≠ .setCell c v) (h : s.cell? c = some x) : (s.applyEffect eff).cell? c = some x := by
  cases eff with
  | none => exact h
  | alloc o g => exact h
  | setDict ns es => exact h
  | setCell c' v =>
    have hc : c ≠ c' := fun hcc => hne v (by rw [hcc])
    simp only [State.applyEffect]
    rw [shared_cell_setCell_other s c' c v hc]
    exact h
  | putGlobal y v => exact h
  | newCells init => exact shared_cell_newCells_keep s init c x h

/-- No store change removes a cell. -/
theorem shared_cells_length_applyEffect_le (s : State) (eff : Effect) :
    s.cells.length ≤ (s.applyEffect eff).cells.length := by
  cases eff <;> simp [State.applyEffect, State.alloc, State.setObj, State.setCell, State.putGlobal]

/-- A store change that is not an update of that namespace keeps the object at an identity that has one. -/
theorem shared_obj_applyEffect_keep (s : State) (eff : Effect) (i : Id) (o : Obj)
    (hne : ∀ es, eff ≠ .setDict i es) (h : s.obj? i = some o) : (s.applyEffect eff).obj? i = some o := by
  cases eff with
  | none => exact h
  | alloc o' g => exact shared_obj_alloc_keep s o' g i o h
  | setDict ns es =>
    have hi : i ≠ ns := fun hin => hne es (by rw [hin])
    simp only [State.applyEffect]
    rw [shared_obj_setObj_other s ns i (.dict es) hi]
    exact h
  | setCell c v => exact h
  | putGlobal y v => exact h
  | newCells init => exact h

/-- A namespace update of an identity that holds an object leaves the new dictionary there. -/
theorem shared_obj_applyEffect_setDict_same (s : State) (ns : Id) (es : List (String × Id)) (o0 : Obj)
    (h : s.obj? ns = some o0) : (s.applyEffect (.setDict ns es)).obj? ns = some (.dict es) := by
  simp only [State.applyEffect]
  exact shared_obj_setObj_same s ns (.dict es) o0 h

/-- A namespace update leaves the object at every other identity as it was. -/
theorem shared_obj_applyEffect_setDict_other (s : State) (ns : Id) (es : List (String × Id)) (j : Id)
    (hne : j ≠ ns) : (s.applyEffect (.setDict ns es)).obj? j = s.obj? j := by
  simp only [State.applyEffect]
  exact shared_obj_setObj_other s ns j (.dict es) hne

/-- A cell write to an existing cell leaves the value written there. -/
theorem shared_cell_applyEffect_setCell_same (s : State) (c : CellId) (v : Id) (h : c < s.cells.length) :
    (s.applyEffect (.setCell c v)).cell? c = some (some v) := by
  simp only [State.applyEffect]
  exact shared_cell_setCell_same s c v h

/-- A store change that binds no module name keeps the module names. -/
theorem shared_globals_applyEffect_keep (s : State) (eff : Effect) (hne : ∀ x v, eff ≠ .putGlobal x v) :
    (s.applyEffect eff).globals = s.globals := by
  cases eff with
  | none => rfl
  | alloc o g => rfl
  | setDict ns es => rfl
  | setCell c v => rfl
  | putGlobal y v => exact absurd rfl (hne y v)
  | newCells init => rfl

/-- A store change that is not an allocation keeps the allocation counter. -/
theorem shared_nextId_applyEffect_keep (s : State) (eff : Effect) (hne : ∀ o g, eff ≠ .alloc o g) :
    (s.applyEffect eff).nextId = s.nextId := by
  cases eff with
  | none => rfl
  | alloc o g => exact absurd rfl (hne o g)
  | setDict ns es => exact shared_nextId_setObj s ns (.dict es)
  | setCell c v => rfl
  | putGlobal y v => rfl
  | newCells init => rfl

/-- An object after a store change was there before, or is the one just allocated at the next identity, or is
the dictionary a namespace update put at that identity. -/
theorem shared_obj_applyEffect_inv (s : State) (eff : Effect) (i : Id) (o : Obj)
    (h : (s.applyEffect eff).obj? i = some o) :
    s.obj? i = some o ∨ (∃ g, eff = .alloc o g ∧ i = s.nextId) ∨
      (∃ es, eff = .setDict i es ∧ o = .dict es) := by
  cases eff with
  | none => exact Or.inl h
  | alloc o' g =>
    cases shared_obj_alloc_inv s o' g i o h with
    | inl h0 => exact Or.inl h0
    | inr h1 =>
      obtain ⟨hi, ho⟩ := h1
      subst ho
      exact Or.inr (Or.inl ⟨g, rfl, hi⟩)
  | setDict ns es =>
    by_cases hi : i = ns
    · subst hi
      simp only [State.applyEffect, shared_obj_setObj_same_map] at h
      cases hq : s.obj? i with
      | none => simp [hq] at h
      | some o0 =>
        simp only [hq, Option.map_some, Option.some.injEq] at h
        exact Or.inr (Or.inr ⟨es, rfl, h.symm⟩)
    · left
      simp only [State.applyEffect] at h
      rw [shared_obj_setObj_other s ns i (.dict es) hi] at h
      exact h
  | setCell c v => exact Or.inl h
  | putGlobal y v => exact Or.inl h
  | newCells init => exact Or.inl h

/-- The entries `dictOf` reads are those of a dictionary object. -/
theorem shared_dictOf_some (oo : Option Obj) (es : List (String × Id)) (h : dictOf oo = some es) :
    oo = some (.dict es) := by
  cases oo with
  | none => simp [dictOf] at h
  | some o =>
    cases o <;> simp [dictOf] at h
    rw [h]

/-- A store change that is not an update of that namespace keeps the namespace's entries. -/
theorem shared_dictOf_applyEffect_keep (s : State) (eff : Effect) (ns : Id) (es : List (String × Id))
    (hne : ∀ es', eff ≠ .setDict ns es') (h : dictOf (s.obj? ns) = some es) :
    dictOf ((s.applyEffect eff).obj? ns) = some es := by
  rw [shared_obj_applyEffect_keep s eff ns (.dict es) hne (shared_dictOf_some (s.obj? ns) es h)]
  rfl

/-- An update of a namespace that is a dictionary leaves the new entries there. -/
theorem shared_dictOf_applyEffect_setDict_same (s : State) (ns : Id) (es es0 : List (String × Id))
    (h : dictOf (s.obj? ns) = some es0) : dictOf ((s.applyEffect (.setDict ns es)).obj? ns) = some es := by
  rw [shared_obj_applyEffect_setDict_same s ns es (.dict es0) (shared_dictOf_some (s.obj? ns) es0 h)]
  rfl

/-- An update of one namespace leaves the entries of every other identity as they were. -/
theorem shared_dictOf_applyEffect_setDict_other (s : State) (ns : Id) (es : List (String × Id)) (j : Id)
    (hne : j ≠ ns) : dictOf ((s.applyEffect (.setDict ns es)).obj? j) = dictOf (s.obj? j) := by
  rw [shared_obj_applyEffect_setDict_other s ns es j hne]

/-! ## N1: a name declared `nonlocal` and not a parameter has no cell in the activation's own scope -/

/-- N1. A name the body declares `nonlocal`, and that is not a parameter, is not a local of the function: the
scope of a new activation has no cell for it. -/
theorem nonlocal_not_local {x : Ident} {ps : List Ident} {body : List Stmt} {base : Nat}
    (hx : x ∈ nonlocalsList body) (hp : ps.contains x = false) :
    (mkScope (fnLocals ps body) base).lookup x = none := by
  apply mkScope_lookup_none
  have hp' : x ∉ ps := by simpa using hp
  simp [fnLocals, hp', hx]

/-! ## Lock lemmas (L1) for three sub-relations: `RuleEval`, `RuleExec`, `RuleMisc`

Each lemma says: whatever one rule of the reference semantics does at a state, the reader's dispatcher `asuccR`
either gives up at that state or lists the rule's own move (store change, control, block, continuation). One
named alternative per rule. Each alternative unfolds the dispatcher with the rule's control premise, the group
function with its frame premise, rewrites the reader's classifier copy to the semantics' classifier with its
bridge lemma and then with the rule's classifier premise; the list is then a literal and membership closes.

A rule that sends the run outside the model (E-NAME-OUT) is matched by the reader's give-up: the left disjunct. -/

/-- Lock lemma for `RuleEval` (section 3.1, 22 rules): a name read follows the reader's own name classifier,
which the K5 bridge equates with `readName`; every other expression form is mirrored. -/
theorem lock_eval (V : Ident) {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    (h : RuleEval V s l eff ctl ctx k) : none ∈ asuccR V s ∨ some ⟨eff, ctl, ctx, k⟩ ∈ asuccR V s := by
  cases h with
  | eNameCell hc h1 => simp [asuccR, hc, asuccEval, aReadName_eq, h1, orGiveUp]
  | eNameGlobal hc h1 => simp [asuccR, hc, asuccEval, aReadName_eq, h1, orGiveUp]
  | eNameUnbound hc h1 => simp [asuccR, hc, asuccEval, aReadName_eq, h1, orGiveUp]
  | eNameOut hc h1 => simp [asuccR, hc, asuccEval, aReadName_eq, h1, orGiveUp]
  | eConst hc => simp [asuccR, hc, asuccEval, orGiveUp]
  | eAttr hc => simp [asuccR, hc, asuccEval, orGiveUp]
  | eSub hc => simp [asuccR, hc, asuccEval, orGiveUp]
  | eLambda hc => simp [asuccR, hc, asuccEval, orGiveUp]
  | eCall hc => simp [asuccR, hc, asuccEval, orGiveUp]
  | eBinop hc => simp [asuccR, hc, asuccEval, orGiveUp]
  | eCmp hc => simp [asuccR, hc, asuccEval, orGiveUp]
  | eList0 hc => simp [asuccR, hc, asuccEval, orGiveUp]
  | eTuple0 hc => simp [asuccR, hc, asuccEval, orGiveUp]
  | eSet0 hc => simp [asuccR, hc, asuccEval, orGiveUp]
  | eList hc => simp [asuccR, hc, asuccEval, orGiveUp]
  | eTuple hc => simp [asuccR, hc, asuccEval, orGiveUp]
  | eSet hc => simp [asuccR, hc, asuccEval, orGiveUp]
  | eDict0 hc => simp [asuccR, hc, asuccEval, orGiveUp]
  | eDict hc => simp [asuccR, hc, asuccEval, orGiveUp]
  | eUnary hc => simp [asuccR, hc, asuccEval, orGiveUp]
  | eBool hc => simp [asuccR, hc, asuccEval, orGiveUp]
  | eIfexp hc => simp [asuccR, hc, asuccEval, orGiveUp]

/-- Lock lemma for `RuleExec` (section 3.5, 12 rules): every rule is mirrored. X-CLASS rewrites the reader's two
class scope tables with their bridges; the three end-of-block rules read the top frame through `hk`. -/
theorem lock_exec (V : Ident) {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    (h : RuleExec s l eff ctl ctx k) : none ∈ asuccR V s ∨ some ⟨eff, ctl, ctx, k⟩ ∈ asuccR V s := by
  cases h with
  | xDef hc => simp [asuccR, hc, asuccExec, orGiveUp]
  | xClass hc => simp [asuccR, hc, asuccExec, aClassBinds_eq, aClassNonlocals_eq, orGiveUp]
  | xRet hc => simp [asuccR, hc, asuccExec, orGiveUp]
  | xRetNone hc => simp [asuccR, hc, asuccExec, orGiveUp]
  | xAssign hc => simp [asuccR, hc, asuccExec, orGiveUp]
  | xExpr hc => simp [asuccR, hc, asuccExec, orGiveUp]
  | xNonlocal hc => simp [asuccR, hc, asuccExec, orGiveUp]
  | xPass hc => simp [asuccR, hc, asuccExec, orGiveUp]
  | xIf hc => simp [asuccR, hc, asuccExec, orGiveUp]
  | xEndCall hc hk => simp [asuccR, hc, asuccExec, hk, orGiveUp]
  | xEndClass hc hk => simp [asuccR, hc, asuccExec, hk, orGiveUp]
  | xEndModule hc hk => simp [asuccR, hc, asuccExec, hk, orGiveUp]

/-- Lock lemma for `RuleMisc` (section 3.8, 3 rules): the dispatcher itself lists the move of M-BIND and of
M-INST; M-RETURN reads the activation frame through `hk`. -/
theorem lock_misc (V : Ident) {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    (h : RuleMisc s l eff ctl ctx k) : none ∈ asuccR V s ∨ some ⟨eff, ctl, ctx, k⟩ ∈ asuccR V s := by
  cases h with
  | mBind hc => simp [asuccR, hc]
  | mInst hc => simp [asuccR, hc]
  | mReturn hc hk => simp [asuccR, hc, asuccReturning, hk, orGiveUp]

/-! ## Lock lemma for `RuleRetA` (L1, section 3.2: 26 rules)

Every step the reference semantics takes from a returned value whose top frame is an attribute load, a subscript
load, a call under assembly, an `Add` or a comparison is matched by the reader: either the reader proposes the
same store change, control, block and continuation, or the reader gives up at that state. One named alternative
per rule. Each unfolds the dispatcher with the control premise, the returned-value function and the group
function with the frame premise, rewrites the reader's classifier copy with its bridge and settles it with the
rule's classifier premise. A rule that sends the semantics to the outside state is matched by the reader's
give-up: the four rules R-ATTR-OUT, R-SUB-OUT, R-ADD-OUT and R-CMP-OUT. The other 22 are matched by the same
successor. R-CMP-RAISE holds for every shape of the rest of the chain, so its case splits on the remaining
operators and comparators before the reader's list is literal. -/

/-- Lock-step for `RuleRetA`: the reader gives up at `s`, or it proposes the rule's successor. -/
theorem lock_retA (V : Ident) {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    (h : RuleRetA s l eff ctl ctx k) : none ∈ asuccR V s ∨ some ⟨eff, ctl, ctx, k⟩ ∈ asuccR V s := by
  cases h with
  | rAttrInst hc hk h1 => simp [asuccR, hc, asuccRet, hk, asuccRetA, aAttrCase_eq, h1, orGiveUp]
  | rAttrInstCls hc hk h1 => simp [asuccR, hc, asuccRet, hk, asuccRetA, aAttrCase_eq, h1, orGiveUp]
  | rAttrInstMeth hc hk h1 => simp [asuccR, hc, asuccRet, hk, asuccRetA, aAttrCase_eq, h1, orGiveUp]
  | rAttrInstMiss hc hk h1 => simp [asuccR, hc, asuccRet, hk, asuccRetA, aAttrCase_eq, h1, orGiveUp]
  | rAttrCls hc hk h1 => simp [asuccR, hc, asuccRet, hk, asuccRetA, aAttrCase_eq, h1, orGiveUp]
  | rAttrOut hc hk h1 => simp [asuccR, hc, asuccRet, hk, asuccRetA, aAttrCase_eq, h1, orGiveUp]
  | rSub1 hc hk => simp [asuccR, hc, asuccRet, hk, asuccRetA, orGiveUp]
  | rSub hc hk h1 => simp [asuccR, hc, asuccRet, hk, asuccRetA, aSubCase_eq, h1, orGiveUp]
  | rSubMiss hc hk h1 => simp [asuccR, hc, asuccRet, hk, asuccRetA, aSubCase_eq, h1, orGiveUp]
  | rSubOut hc hk h1 => simp [asuccR, hc, asuccRet, hk, asuccRetA, aSubCase_eq, h1, orGiveUp]
  | rCallfn0 hc hk => simp [asuccR, hc, asuccRet, hk, asuccRetA, orGiveUp]
  | rCallfn hc hk => simp [asuccR, hc, asuccRet, hk, asuccRetA, orGiveUp]
  | rCallarg hc hk => simp [asuccR, hc, asuccRet, hk, asuccRetA, orGiveUp]
  | rCallargLast hc hk => simp [asuccR, hc, asuccRet, hk, asuccRetA, orGiveUp]
  | rBin1 hc hk => simp [asuccR, hc, asuccRet, hk, asuccRetA, orGiveUp]
  | rAddSeq hc hk h1 => simp [asuccR, hc, asuccRet, hk, asuccRetA, aAddCase_eq, h1, orGiveUp]
  | rAddSeqRaise hc hk h1 => simp [asuccR, hc, asuccRet, hk, asuccRetA, aAddCase_eq, h1, orGiveUp]
  | rAddPrim hc hk h1 => simp [asuccR, hc, asuccRet, hk, asuccRetA, aAddCase_eq, h1, orGiveUp]
  | rAddPrimRaise hc hk h1 => simp [asuccR, hc, asuccRet, hk, asuccRetA, aAddCase_eq, h1, orGiveUp]
  | rAddOut hc hk h1 => simp [asuccR, hc, asuccRet, hk, asuccRetA, aAddCase_eq, h1, orGiveUp]
  | rCmp1 hc hk => simp [asuccR, hc, asuccRet, hk, asuccRetA, orGiveUp]
  | rCmpLast hc hk h1 => simp [asuccR, hc, asuccRet, hk, asuccRetA, aComparable_eq, h1, orGiveUp]
  | rCmpStop hc hk h1 => simp [asuccR, hc, asuccRet, hk, asuccRetA, aComparable_eq, h1, orGiveUp]
  | rCmpGo hc hk h1 => simp [asuccR, hc, asuccRet, hk, asuccRetA, aComparable_eq, h1, orGiveUp]
  | @rCmpRaise _ _ _ _ ops rest hc hk h1 =>
    cases ops with
    | nil => simp [asuccR, hc, asuccRet, hk, asuccRetA, aComparable_eq, h1, orGiveUp]
    | cons _ _ => cases rest <;> simp [asuccR, hc, asuccRet, hk, asuccRetA, aComparable_eq, h1, orGiveUp]
  | rCmpOut hc hk h1 => simp [asuccR, hc, asuccRet, hk, asuccRetA, aComparable_eq, h1, orGiveUp]

/-! ## Lock lemmas (L1) for a returned value: the display, operator and statement frames

One lemma per sub-relation: every rule of `RuleRetB` (section 3.3, 19 rules) and of `RuleRetS` (section 3.4,
13 rules) is matched by the reader's dispatcher at the same state. Either the reader proposes the rule's own move
(its store change, control, block and continuation), or the reader gives up there. A rule that sends the semantics
to the outside state is matched by the reader's give-up; so is the computed-key subscript store, where the reader
gives up before it consults a classifier.

Each case unfolds the dispatcher with the control premise, the returned-value dispatcher and the group function
with the frame premise, rewrites the reader's classifier copy with its bridge and the rule's classifier premise,
and the literal list then decides the membership. -/

/-- Lock lemma for `RuleRetB`: a value returned to a display under construction, a unary operator, a boolean
operator or a conditional expression. -/
theorem lock_retB (V : Ident) {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    (h : RuleRetB s l eff ctl ctx k) : none ∈ asuccR V s ∨ some ⟨eff, ctl, ctx, k⟩ ∈ asuccR V s := by
  cases h with
  | rSeq hc hk h1 => simp [asuccR, hc, asuccRet, hk, asuccRetB, aElemOk_eq, h1, orGiveUp]
  | rSeqLast hc hk h1 => simp [asuccR, hc, asuccRet, hk, asuccRetB, aElemOk_eq, h1, orGiveUp]
  | rSeqOut hc hk h1 => simp [asuccR, hc, asuccRet, hk, asuccRetB, aElemOk_eq, h1, orGiveUp]
  | rDictKey hc hk h1 => simp [asuccR, hc, asuccRet, hk, asuccRetB, h1, orGiveUp]
  | rDictKeyOut hc hk h1 => simp [asuccR, hc, asuccRet, hk, asuccRetB, h1, orGiveUp]
  | rDictVal hc hk => simp [asuccR, hc, asuccRet, hk, asuccRetB, orGiveUp]
  | rDictValLast hc hk => simp [asuccR, hc, asuccRet, hk, asuccRetB, orGiveUp]
  | rNot hc hk h1 => simp [asuccR, hc, asuccRet, hk, asuccRetB, aPlainObj_eq, h1, orGiveUp]
  | rNotOut hc hk h1 => simp [asuccR, hc, asuccRet, hk, asuccRetB, aPlainObj_eq, h1, orGiveUp]
  | rUsub hc hk h1 => simp [asuccR, hc, asuccRet, hk, asuccRetB, aIsPrimObj_eq, h1, orGiveUp]
  | rUsubRaise hc hk h1 => simp [asuccR, hc, asuccRet, hk, asuccRetB, aIsPrimObj_eq, h1, orGiveUp]
  | rUsubOut hc hk h1 => simp [asuccR, hc, asuccRet, hk, asuccRetB, aIsPrimObj_eq, h1, orGiveUp]
  | rBoolLast hc hk => simp [asuccR, hc, asuccRet, hk, asuccRetB, orGiveUp]
  | rBoolStop hc hk h1 => simp [asuccR, hc, asuccRet, hk, asuccRetB, aPlainObj_eq, h1, orGiveUp]
  | rBoolGo hc hk h1 => simp [asuccR, hc, asuccRet, hk, asuccRetB, aPlainObj_eq, h1, orGiveUp]
  | rBoolOut hc hk h1 => simp [asuccR, hc, asuccRet, hk, asuccRetB, aPlainObj_eq, h1, orGiveUp]
  | rIfexpThen hc hk h1 => simp [asuccR, hc, asuccRet, hk, asuccRetB, aPlainObj_eq, h1, orGiveUp]
  | rIfexpElse hc hk h1 => simp [asuccR, hc, asuccRet, hk, asuccRetB, aPlainObj_eq, h1, orGiveUp]
  | rIfexpOut hc hk h1 => simp [asuccR, hc, asuccRet, hk, asuccRetB, aPlainObj_eq, h1, orGiveUp]

/-- Lock lemma for `RuleRetS`: a value returned to a statement frame (an expression statement, an assignment and
its dotted and subscript targets, the test of an `If`, a `return`, the use point). -/
theorem lock_retS (V : Ident) {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    (h : RuleRetS s l eff ctl ctx k) : none ∈ asuccR V s ∨ some ⟨eff, ctl, ctx, k⟩ ∈ asuccR V s := by
  cases h with
  | rDiscard hc hk => simp [asuccR, hc, asuccRet, hk, asuccRetS, orGiveUp]
  | rAssign hc hk => simp [asuccR, hc, asuccRet, hk, asuccRetS, orGiveUp]
  | rStoreattr hc hk h1 => simp [asuccR, hc, asuccRet, hk, asuccRetS, aNsTarget_eq, h1, orGiveUp]
  | rStoreattrOut hc hk h1 => simp [asuccR, hc, asuccRet, hk, asuccRetS, aNsTarget_eq, h1, orGiveUp]
  | rStoresub1 hc hk => simp [asuccR, hc, asuccRet, hk, asuccRetS, orGiveUp]
  | rStoresubLit hc hk h1 => simp [asuccR, hc, asuccRet, hk, asuccRetS, aSubTarget_eq, h1, orGiveUp]
  | rStoresubComputed hc hk _ => simp [asuccR, hc, asuccRet, hk, asuccRetS, orGiveUp]
  | @rStoresubOut v k b kl w ts rest hc hk h1 =>
    cases kl with
    | false => simp [asuccR, hc, asuccRet, hk, asuccRetS, orGiveUp]
    | true => simp [asuccR, hc, asuccRet, hk, asuccRetS, aSubTarget_eq, h1, orGiveUp]
  | rIfThen hc hk h1 => simp [asuccR, hc, asuccRet, hk, asuccRetS, aPlainObj_eq, h1, orGiveUp]
  | rIfElse hc hk h1 => simp [asuccR, hc, asuccRet, hk, asuccRetS, aPlainObj_eq, h1, orGiveUp]
  | rIfOut hc hk h1 => simp [asuccR, hc, asuccRet, hk, asuccRetS, aPlainObj_eq, h1, orGiveUp]
  | rRetk hc hk => simp [asuccR, hc, asuccRet, hk, asuccRetS, orGiveUp]
  | rUse hc hk => simp [asuccR, hc, asuccRet, hk, asuccRetS, orGiveUp]

/-! ## Lock lemmas (L1) for the assignment rules and the call rules

For every rule of `RuleAssign` and of `RuleCall` the reader's dispatcher either gives up at the state or proposes
the rule's own successor. One named case per rule: the dispatcher is unfolded with the control premise, the
group function with the rule's premises, and a classifier premise settles the reader's match on its own copy
through the bridge lemma. A rule that sends the semantics outside the model is matched by the reader's give-up. -/

/-- Lock lemma for the nine assignment rules: the reader gives up at the state or proposes the rule's
successor. -/
theorem lock_assign (V : Ident) {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    (h : RuleAssign s l eff ctl ctx k) : none ∈ asuccR V s ∨ some ⟨eff, ctl, ctx, k⟩ ∈ asuccR V s := by
  cases h with
  | assignDone hc => simp [asuccR, hc, asuccAssign, orGiveUp]
  | assignNameModule hc h1 => simp [asuccR, hc, asuccAssign, h1, orGiveUp]
  | assignNameFn hc h1 h2 => simp [asuccR, hc, asuccAssign, h1, aCellTarget_eq, h2, orGiveUp]
  | assignNameFnOut hc h1 h2 => simp [asuccR, hc, asuccAssign, h1, aCellTarget_eq, h2, orGiveUp]
  | assignNameClass hc h1 h2 h3 =>
    simp [asuccR, hc, asuccAssign, h1, h2, h3, orGiveUp, -List.contains_eq_mem]
  | assignNameClassNl hc h1 h2 h3 =>
    simp [asuccR, hc, asuccAssign, h1, h2, aCellTarget_eq, h3, orGiveUp, -List.contains_eq_mem]
  | assignNameClassNlOut hc h1 h2 h3 =>
    simp [asuccR, hc, asuccAssign, h1, h2, aCellTarget_eq, h3, orGiveUp, -List.contains_eq_mem]
  | assignAttr hc => simp [asuccR, hc, asuccAssign, orGiveUp]
  | assignSub hc => simp [asuccR, hc, asuccAssign, orGiveUp]

/-- Lock lemma for the 22 call rules: the reader gives up at the state or proposes the rule's successor. The
reader gives up at a `setattr` whose key is not a literal before it looks at the arguments, and at a call to a
function that already has an activation on the continuation. -/
theorem lock_call (V : Ident) {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    (h : RuleCall s l eff ctl ctx k) : none ∈ asuccR V s ∨ some ⟨eff, ctl, ctx, k⟩ ∈ asuccR V s := by
  cases h with
  | cVerify hc h1 h2 => simp [asuccR, hc, asuccCall, h1, aAllPrims_eq, h2, orGiveUp]
  | cVerifyRaise hc h1 h2 => simp [asuccR, hc, asuccCall, h1, aAllPrims_eq, h2, orGiveUp]
  | cVerifyOut hc h1 h2 => simp [asuccR, hc, asuccCall, h1, aAllPrims_eq, h2, orGiveUp]
  | cLen hc h1 h2 h3 => simp [asuccR, hc, asuccCall, h1, h2, aPlainObj_eq, h3, orGiveUp]
  | cLenRaise hc h1 h2 h3 => simp [asuccR, hc, asuccCall, h1, h2, aPlainObj_eq, h3, orGiveUp]
  | cLenOut hc h1 h2 h3 => simp [asuccR, hc, asuccCall, h1, h2, aPlainObj_eq, h3, orGiveUp]
  | cLenArity hc h1 h2 => simp [asuccR, hc, asuccCall, h1, h2, orGiveUp]
  | cId hc h1 h2 => simp [asuccR, hc, asuccCall, h1, h2, orGiveUp]
  | cIdArity hc h1 h2 => simp [asuccR, hc, asuccCall, h1, h2, orGiveUp]
  | cSetattrLit hc h1 h2 h3 h4 =>
    simp [asuccR, hc, asuccCall, h1, h3, h2, aSetattrTarget_eq, h4, orGiveUp]
  | cSetattrComputed hc h1 _ h3 _ => simp [asuccR, hc, asuccCall, h1, h3, orGiveUp]
  | @cSetattrOut fn args kl o key w hc h1 h2 h3 =>
    cases kl with
    | false => simp [asuccR, hc, asuccCall, h1, orGiveUp]
    | true => simp [asuccR, hc, asuccCall, h1, h2, aSetattrTarget_eq, h3, orGiveUp]
  | @cSetattrArity fn args kl hc h1 h2 =>
    cases kl with
    | false => simp [asuccR, hc, asuccCall, h1, orGiveUp]
    | true => simp [asuccR, hc, asuccCall, h1, h2, orGiveUp]
  | cVars hc h1 h2 => simp [asuccR, hc, asuccCall, h1, aVarsTarget_eq, h2, orGiveUp]
  | cVarsOut hc h1 h2 => simp [asuccR, hc, asuccCall, h1, aVarsTarget_eq, h2, orGiveUp]
  | @cFunc fn args kl ps body env hc h1 h2 =>
    by_cases ha : fn ∈ activeFns s.kont
    · simp [asuccR, hc, asuccCall, h1, ha, orGiveUp]
    · simp [asuccR, hc, asuccCall, h1, ha, h2, aFnLocals_eq, orGiveUp]
  | @cFuncArity fn args kl ps body env hc h1 h2 =>
    by_cases ha : fn ∈ activeFns s.kont
    · simp [asuccR, hc, asuccCall, h1, ha, orGiveUp]
    · simp [asuccR, hc, asuccCall, h1, ha, h2, orGiveUp]
  | cClass hc h1 h2 => simp [asuccR, hc, asuccCall, h1, h2, orGiveUp]
  | cClassArgs hc h1 h2 => simp [asuccR, hc, asuccCall, h1, h2, orGiveUp]
  | cBound hc h1 => simp [asuccR, hc, asuccCall, h1, orGiveUp]
  | @cNotcallable fn args kl hc h1 =>
    cases ho : s.obj? fn with
    | none =>
      rw [ho] at h1
      simp [notCallable] at h1
    | some o =>
      rw [ho] at h1
      cases o <;> simp [notCallable] at h1 <;> simp [asuccR, hc, asuccCall, ho, aNotCallable, orGiveUp]
  | cVresultOut hc h1 => simp [asuccR, hc, asuccCall, h1, orGiveUp]

/-! ## Fact bundles (F1) for `RuleEval`, `RuleExec` and `RuleMisc`

For each of the three sub-relations, the twelve facts of the design's section 5.1: the control the relation starts
from, what an allocation, a cell write, a cell read, a namespace store and a namespace read look like, and the
three label inversions. In every lemma the rule `h` is the first explicit hypothesis; the equation on the label or
on the store change is the second. `RuleEval` has one rule with a label of its own beside the allocations (the
name read from a function cell); `RuleExec` and `RuleMisc` only allocate. A fact about a kind of rule the relation
does not have is closed by constructor disjointness in every case. -/

/-! ### The name read: a value that names a cell is that cell's content -/

/-- A read that goes to the module never names a cell. -/
theorem eval_readGlobal_no_cell {V : Ident} {s : State} {x : Ident} {v : Id} {c : CellId}
    (h : readGlobal V s x = .value v (some c)) : False := by
  unfold readGlobal at h
  split at h
  · cases h
  · split at h <;> cases h

/-- A read through a chain of function scopes that names a cell returns the content of that cell. -/
theorem eval_readChain_cell {V : Ident} {s : State} {env : Env} {x : Ident} {v : Id} {c : CellId}
    (h : readChain V s env x = .value v (some c)) : s.cell? c = some (some v) := by
  unfold readChain at h
  split at h
  · split at h
    · rename_i hcell
      cases h
      exact hcell
    · cases h
    · cases h
  · exact (eval_readGlobal_no_cell h).elim

/-- A name read that names a cell returns the content of that cell, in every kind of block. -/
theorem eval_readName_cell {V : Ident} {s : State} {x : Ident} {v : Id} {c : CellId}
    (h : readName V s x = .value v (some c)) : s.cell? c = some (some v) := by
  unfold readName at h
  split at h
  · exact (eval_readGlobal_no_cell h).elim
  · exact eval_readChain_cell h
  · split at h
    · cases h
    · split at h
      · cases h
      · split at h
        · exact (eval_readGlobal_no_cell h).elim
        · exact eval_readChain_cell h

/-! ### `RuleEval` -/

/-- Source: a rule of `RuleEval` starts from an expression about to be evaluated. -/
theorem eval_source {V : Ident} {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    (h : RuleEval V s l eff ctl ctx k) : ∃ e, s.ctl = .eval e := by
  cases h <;> exact ⟨_, by assumption⟩

/-- Allocation, from the store change: every allocation of `RuleEval` is labelled `alloc` at the next identity
with its cause; none is the verifier's. -/
theorem eval_alloc_eff {V : Ident} {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    {o : Obj} {og : Origin} (h : RuleEval V s l eff ctl ctx k) (he : eff = .alloc o og) :
    (og = .verifier ∧ ∃ args, l = .verifierAlloc s.nextId args) ∨
      ∃ c, og = .other c ∧ l = .alloc s.nextId c := by
  cases h <;> cases he <;> exact Or.inr ⟨_, rfl, rfl⟩

/-- Allocation, from the label: a label of `RuleEval` that names an allocated identity comes with an allocation,
and the identity is the next one. -/
theorem eval_alloc_label {V : Ident} {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    {i : Id} (h : RuleEval V s l eff ctl ctx k) (hl : l.allocId = some i) :
    ∃ o og, eff = .alloc o og ∧ i = s.nextId := by
  cases h <;> cases hl <;> exact ⟨_, _, rfl, rfl⟩

/-- Cell write, from the store change: no rule of `RuleEval` writes a cell. -/
theorem eval_cell_eff {V : Ident} {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    {c : CellId} {v : Id} (h : RuleEval V s l eff ctl ctx k) (he : eff = .setCell c v) :
    l = .cellWrite c v ∧ c < s.cells.length := by
  cases h <;> cases he

/-- Cell write, from the label: no rule of `RuleEval` carries a cell-write label. -/
theorem eval_cell_write {V : Ident} {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    {c : CellId} {v : Id} (h : RuleEval V s l eff ctl ctx k) (hl : l = .cellWrite c v) :
    eff = .setCell c v := by
  cases h <;> cases hl

/-- Cell read: the one rule of `RuleEval` labelled with a cell read (a name whose value comes from a function
cell) read the content of that cell. -/
theorem eval_cell_read {V : Ident} {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    {c : CellId} {v : Id} (h : RuleEval V s l eff ctl ctx k) (hl : l = .cellRead c v) :
    s.cell? c = some (some v) := by
  cases h with
  | eNameCell _ h1 => cases hl; exact eval_readName_cell h1
  | _ => cases hl

/-- Namespace store, from the store change: no rule of `RuleEval` replaces a dictionary. -/
theorem eval_dict_eff {V : Ident} {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    {ns : Id} {es : List (String × Id)} (h : RuleEval V s l eff ctl ctx k) (he : eff = .setDict ns es) :
    ∃ es0 key w, dictOf (s.obj? ns) = some es0 ∧ es = assocPut es0 key w ∧
      (l = .slotStore ns key w ∨ l = .computedStore ns) := by
  cases h <;> cases he

/-- Namespace store, from the label: no rule of `RuleEval` carries a slot-store label. -/
theorem eval_dict_store {V : Ident} {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    {ns : Id} {key : String} {w : Id} (h : RuleEval V s l eff ctl ctx k) (hl : l = .slotStore ns key w) :
    ∃ es0, dictOf (s.obj? ns) = some es0 ∧ eff = .setDict ns (assocPut es0 key w) := by
  cases h <;> cases hl

/-- Namespace read: no rule of `RuleEval` carries a namespace-read label. -/
theorem eval_dict_read {V : Ident} {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    {ns : Id} {key : String} {v : Id} (h : RuleEval V s l eff ctl ctx k) (hl : l = .nsRead ns key v []) :
    ∃ es0, dictOf (s.obj? ns) = some es0 ∧ es0.lookup key = some v := by
  cases h <;> cases hl

/-- Use: no rule of `RuleEval` carries the use label. -/
theorem eval_use {V : Ident} {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    {v : Id} (h : RuleEval V s l eff ctl ctx k) (hl : l = .use v) : ctl = .used v := by
  cases h <;> cases hl

/-- Verifier allocation: no rule of `RuleEval` carries the verifier-allocation label. -/
theorem eval_verifier {V : Ident} {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    {i : Id} {args : List Id} (h : RuleEval V s l eff ctl ctx k) (hl : l = .verifierAlloc i args) :
    ∃ fn kl, s.ctl = .call fn args kl ∧ s.obj? fn = some .verifierFn ∧ i = s.nextId := by
  cases h <;> cases hl

/-- Computed store: no rule of `RuleEval` carries the computed-store label. -/
theorem eval_computed (V : Ident) {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    {ns : Id} (h : RuleEval V s l eff ctl ctx k) (hl : l = .computedStore ns) : none ∈ asuccR V s := by
  cases h <;> cases hl

/-! ### `RuleExec` -/

/-- Source: a rule of `RuleExec` starts from a block of statements about to be executed. -/
theorem exec_source {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    (h : RuleExec s l eff ctl ctx k) : ∃ ss, s.ctl = .exec ss := by
  cases h <;> exact ⟨_, by assumption⟩

/-- Allocation, from the store change: every allocation of `RuleExec` is labelled `alloc` at the next identity
with its cause; none is the verifier's. -/
theorem exec_alloc_eff {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    {o : Obj} {og : Origin} (h : RuleExec s l eff ctl ctx k) (he : eff = .alloc o og) :
    (og = .verifier ∧ ∃ args, l = .verifierAlloc s.nextId args) ∨
      ∃ c, og = .other c ∧ l = .alloc s.nextId c := by
  cases h <;> cases he <;> exact Or.inr ⟨_, rfl, rfl⟩

/-- Allocation, from the label: a label of `RuleExec` that names an allocated identity comes with an allocation,
and the identity is the next one. -/
theorem exec_alloc_label {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    {i : Id} (h : RuleExec s l eff ctl ctx k) (hl : l.allocId = some i) :
    ∃ o og, eff = .alloc o og ∧ i = s.nextId := by
  cases h <;> cases hl <;> exact ⟨_, _, rfl, rfl⟩

/-- Cell write, from the store change: no rule of `RuleExec` writes a cell. -/
theorem exec_cell_eff {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    {c : CellId} {v : Id} (h : RuleExec s l eff ctl ctx k) (he : eff = .setCell c v) :
    l = .cellWrite c v ∧ c < s.cells.length := by
  cases h <;> cases he

/-- Cell write, from the label: no rule of `RuleExec` carries a cell-write label. -/
theorem exec_cell_write {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    {c : CellId} {v : Id} (h : RuleExec s l eff ctl ctx k) (hl : l = .cellWrite c v) :
    eff = .setCell c v := by
  cases h <;> cases hl

/-- Cell read: no rule of `RuleExec` carries a cell-read label. -/
theorem exec_cell_read {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    {c : CellId} {v : Id} (h : RuleExec s l eff ctl ctx k) (hl : l = .cellRead c v) :
    s.cell? c = some (some v) := by
  cases h <;> cases hl

/-- Namespace store, from the store change: no rule of `RuleExec` replaces a dictionary. -/
theorem exec_dict_eff {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    {ns : Id} {es : List (String × Id)} (h : RuleExec s l eff ctl ctx k) (he : eff = .setDict ns es) :
    ∃ es0 key w, dictOf (s.obj? ns) = some es0 ∧ es = assocPut es0 key w ∧
      (l = .slotStore ns key w ∨ l = .computedStore ns) := by
  cases h <;> cases he

/-- Namespace store, from the label: no rule of `RuleExec` carries a slot-store label. -/
theorem exec_dict_store {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    {ns : Id} {key : String} {w : Id} (h : RuleExec s l eff ctl ctx k) (hl : l = .slotStore ns key w) :
    ∃ es0, dictOf (s.obj? ns) = some es0 ∧ eff = .setDict ns (assocPut es0 key w) := by
  cases h <;> cases hl

/-- Namespace read: no rule of `RuleExec` carries a namespace-read label. -/
theorem exec_dict_read {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    {ns : Id} {key : String} {v : Id} (h : RuleExec s l eff ctl ctx k) (hl : l = .nsRead ns key v []) :
    ∃ es0, dictOf (s.obj? ns) = some es0 ∧ es0.lookup key = some v := by
  cases h <;> cases hl

/-- Use: no rule of `RuleExec` carries the use label. -/
theorem exec_use {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    {v : Id} (h : RuleExec s l eff ctl ctx k) (hl : l = .use v) : ctl = .used v := by
  cases h <;> cases hl

/-- Verifier allocation: no rule of `RuleExec` carries the verifier-allocation label. -/
theorem exec_verifier {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    {i : Id} {args : List Id} (h : RuleExec s l eff ctl ctx k) (hl : l = .verifierAlloc i args) :
    ∃ fn kl, s.ctl = .call fn args kl ∧ s.obj? fn = some .verifierFn ∧ i = s.nextId := by
  cases h <;> cases hl

/-- Computed store: no rule of `RuleExec` carries the computed-store label. -/
theorem exec_computed (V : Ident) {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    {ns : Id} (h : RuleExec s l eff ctl ctx k) (hl : l = .computedStore ns) : none ∈ asuccR V s := by
  cases h <;> cases hl

/-! ### `RuleMisc` -/

/-- Source: a rule of `RuleMisc` starts from one of the three one-step controls. -/
theorem misc_source {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    (h : RuleMisc s l eff ctl ctx k) :
    (∃ r f, s.ctl = .bindMethod r f) ∨ (∃ c ns, s.ctl = .mkInst c ns) ∨ ∃ v, s.ctl = .returning v := by
  cases h with
  | mBind hc => exact Or.inl ⟨_, _, hc⟩
  | mInst hc => exact Or.inr (Or.inl ⟨_, _, hc⟩)
  | mReturn hc _ => exact Or.inr (Or.inr ⟨_, hc⟩)

/-- Allocation, from the store change: every allocation of `RuleMisc` is labelled `alloc` at the next identity
with its cause; none is the verifier's. -/
theorem misc_alloc_eff {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    {o : Obj} {og : Origin} (h : RuleMisc s l eff ctl ctx k) (he : eff = .alloc o og) :
    (og = .verifier ∧ ∃ args, l = .verifierAlloc s.nextId args) ∨
      ∃ c, og = .other c ∧ l = .alloc s.nextId c := by
  cases h <;> cases he <;> exact Or.inr ⟨_, rfl, rfl⟩

/-- Allocation, from the label: a label of `RuleMisc` that names an allocated identity comes with an allocation,
and the identity is the next one. -/
theorem misc_alloc_label {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    {i : Id} (h : RuleMisc s l eff ctl ctx k) (hl : l.allocId = some i) :
    ∃ o og, eff = .alloc o og ∧ i = s.nextId := by
  cases h <;> cases hl <;> exact ⟨_, _, rfl, rfl⟩

/-- Cell write, from the store change: no rule of `RuleMisc` writes a cell. -/
theorem misc_cell_eff {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    {c : CellId} {v : Id} (h : RuleMisc s l eff ctl ctx k) (he : eff = .setCell c v) :
    l = .cellWrite c v ∧ c < s.cells.length := by
  cases h <;> cases he

/-- Cell write, from the label: no rule of `RuleMisc` carries a cell-write label. -/
theorem misc_cell_write {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    {c : CellId} {v : Id} (h : RuleMisc s l eff ctl ctx k) (hl : l = .cellWrite c v) :
    eff = .setCell c v := by
  cases h <;> cases hl

/-- Cell read: no rule of `RuleMisc` carries a cell-read label. -/
theorem misc_cell_read {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    {c : CellId} {v : Id} (h : RuleMisc s l eff ctl ctx k) (hl : l = .cellRead c v) :
    s.cell? c = some (some v) := by
  cases h <;> cases hl

/-- Namespace store, from the store change: no rule of `RuleMisc` replaces a dictionary. -/
theorem misc_dict_eff {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    {ns : Id} {es : List (String × Id)} (h : RuleMisc s l eff ctl ctx k) (he : eff = .setDict ns es) :
    ∃ es0 key w, dictOf (s.obj? ns) = some es0 ∧ es = assocPut es0 key w ∧
      (l = .slotStore ns key w ∨ l = .computedStore ns) := by
  cases h <;> cases he

/-- Namespace store, from the label: no rule of `RuleMisc` carries a slot-store label. -/
theorem misc_dict_store {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    {ns : Id} {key : String} {w : Id} (h : RuleMisc s l eff ctl ctx k) (hl : l = .slotStore ns key w) :
    ∃ es0, dictOf (s.obj? ns) = some es0 ∧ eff = .setDict ns (assocPut es0 key w) := by
  cases h <;> cases hl

/-- Namespace read: no rule of `RuleMisc` carries a namespace-read label. -/
theorem misc_dict_read {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    {ns : Id} {key : String} {v : Id} (h : RuleMisc s l eff ctl ctx k) (hl : l = .nsRead ns key v []) :
    ∃ es0, dictOf (s.obj? ns) = some es0 ∧ es0.lookup key = some v := by
  cases h <;> cases hl

/-- Use: no rule of `RuleMisc` carries the use label. -/
theorem misc_use {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    {v : Id} (h : RuleMisc s l eff ctl ctx k) (hl : l = .use v) : ctl = .used v := by
  cases h <;> cases hl

/-- Verifier allocation: no rule of `RuleMisc` carries the verifier-allocation label. -/
theorem misc_verifier {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    {i : Id} {args : List Id} (h : RuleMisc s l eff ctl ctx k) (hl : l = .verifierAlloc i args) :
    ∃ fn kl, s.ctl = .call fn args kl ∧ s.obj? fn = some .verifierFn ∧ i = s.nextId := by
  cases h <;> cases hl

/-- Computed store: no rule of `RuleMisc` carries the computed-store label. -/
theorem misc_computed (V : Ident) {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    {ns : Id} (h : RuleMisc s l eff ctl ctx k) (hl : l = .computedStore ns) : none ∈ asuccR V s := by
  cases h <;> cases hl

/-! # H7-NV-5 LEXICAL-1, package FACT-2: the fact bundle of `RuleRetA`

The facts of DESIGN-FINAL section 5.1 for the sub-relation `RuleRetA` (a returned value whose top frame is an
attribute load, a subscript load, a call under assembly, an `Add` or a comparison; 26 rules). Four rules allocate
(`rAddSeq`, `rAddPrim`, `rCmpLast`, `rCmpStop`), each with a non-verifier cause. Three rules read a namespace with
nothing missed (`rAttrInst`, `rAttrCls`, `rSub`). No rule writes a cell, reads a cell, stores into a dictionary,
reaches the use or allocates a verifier result: those facts hold with every case closed by constructor
disjointness. -/


/-! ## Classifier inversions used by the namespace-read fact -/

/-- K9, `instSlot`: the attribute is an entry of the instance namespace's dictionary. -/
theorem fact2_attrCase_instSlot {s : State} {v : Id} {a : Ident} {ns w : Id}
    (h : attrCase s v a = .instSlot ns w) :
    ∃ es0, dictOf (s.obj? ns) = some es0 ∧ es0.lookup a = some w := by
  unfold attrCase at h
  repeat' (split at h)
  all_goals first
    | (cases h; done)
    | (cases h; exact ⟨_, ‹_›, ‹_›⟩)

/-- K9, `clsSlot`: the attribute is an entry of the class namespace's dictionary. -/
theorem fact2_attrCase_clsSlot {s : State} {v : Id} {a : Ident} {cn w : Id}
    (h : attrCase s v a = .clsSlot cn w) :
    ∃ es0, dictOf (s.obj? cn) = some es0 ∧ es0.lookup a = some w := by
  unfold attrCase at h
  repeat' (split at h)
  all_goals first
    | (cases h; done)
    | (cases h; exact ⟨_, ‹_›, ‹_›⟩)

/-- K11, `hit`: the key is an entry of the base dictionary. -/
theorem fact2_subCase_hit {s : State} {b v : Id} {key : String} {w : Id}
    (h : subCase s b v = .hit key w) :
    ∃ es0, dictOf (s.obj? b) = some es0 ∧ es0.lookup key = some w := by
  unfold subCase at h
  repeat' (split at h)
  all_goals first
    | (cases h; done)
    | (cases h; exact ⟨_, ‹_›, ‹_›⟩)

/-! ## The fact bundle (DESIGN-FINAL section 5.1) -/

/-- Item 0, source: a `RuleRetA` step starts from a returned value with a frame on the continuation. -/
theorem retA_source {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    (h : RuleRetA s l eff ctl ctx k) : ∃ v f k', s.ctl = .ret v ∧ s.kont = f :: k' := by
  cases h <;> exact ⟨_, _, _, ‹_›, ‹_›⟩

/-- Item 0, source, with the frames of the group: the frame consumed is an attribute load, a subscript load, a
call under assembly, an `Add` or a comparison frame. -/
theorem retA_source_frame {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    (h : RuleRetA s l eff ctl ctx k) :
    ∃ v f k', s.ctl = .ret v ∧ s.kont = f :: k' ∧
      ((∃ a, f = .attrK a) ∨ (∃ e, f = .subK1 e) ∨ (∃ b, f = .subK2 b) ∨ (∃ es, f = .callFnK es) ∨
        (∃ fn done rest kl, f = .callArgsK fn done rest kl) ∨ (∃ r, f = .binK1 r) ∨ (∃ x, f = .binK2 x) ∨
        (∃ ops rest, f = .cmpK1 ops rest) ∨ (∃ x op ops rest, f = .cmpK2 x op ops rest)) := by
  cases h <;> refine ⟨_, _, _, ‹_›, ‹_›, ?_⟩ <;> simp

/-- Item 1, alloc: an allocation by a `RuleRetA` step has a non-verifier cause and is labelled with it. -/
theorem retA_alloc_eff {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    (h : RuleRetA s l eff ctl ctx k) {o : Obj} {og : Origin} (he : eff = .alloc o og) :
    (og = .verifier ∧ ∃ args, l = .verifierAlloc s.nextId args) ∨ ∃ c, og = .other c ∧ l = .alloc s.nextId c := by
  cases h <;> cases he <;> exact Or.inr ⟨_, rfl, rfl⟩

/-- Item 1, alloc: a label that names an allocated identity comes with an allocation, of the next identity. -/
theorem retA_alloc_label {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    (h : RuleRetA s l eff ctl ctx k) {i : Id} (hl : l.allocId = some i) :
    ∃ o og, eff = .alloc o og ∧ i = s.nextId := by
  cases h <;> simp [Label.allocId] at hl <;> exact ⟨_, _, rfl, hl.symm⟩

/-- Item 2, cell: no `RuleRetA` step writes a cell. -/
theorem retA_cell_eff {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    (h : RuleRetA s l eff ctl ctx k) {c : CellId} {v : Id} (he : eff = .setCell c v) :
    l = .cellWrite c v ∧ c < s.cells.length := by
  cases h <;> cases he

/-- Item 2, cell: no `RuleRetA` step is labelled as a cell write. -/
theorem retA_cell_write {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    (h : RuleRetA s l eff ctl ctx k) {c : CellId} {v : Id} (hl : l = .cellWrite c v) :
    eff = .setCell c v := by
  cases h <;> cases hl

/-- Item 2, cell: no `RuleRetA` step is labelled as a cell read. -/
theorem retA_cell_read {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    (h : RuleRetA s l eff ctl ctx k) {c : CellId} {v : Id} (hl : l = .cellRead c v) :
    s.cell? c = some (some v) := by
  cases h <;> cases hl

/-- Item 3, dict: no `RuleRetA` step changes a dictionary. -/
theorem retA_dict_eff {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    (h : RuleRetA s l eff ctl ctx k) {ns : Id} {es : List (String × Id)} (he : eff = .setDict ns es) :
    ∃ es0 key w, dictOf (s.obj? ns) = some es0 ∧ es = assocPut es0 key w ∧
      (l = .slotStore ns key w ∨ l = .computedStore ns) := by
  cases h <;> cases he

/-- Item 3, dict: no `RuleRetA` step is labelled as a slot store. -/
theorem retA_dict_store {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    (h : RuleRetA s l eff ctl ctx k) {ns : Id} {key : String} {w : Id} (hl : l = .slotStore ns key w) :
    ∃ es0, dictOf (s.obj? ns) = some es0 ∧ eff = .setDict ns (assocPut es0 key w) := by
  cases h <;> cases hl

/-- Item 3, dict: a namespace read with nothing missed saw the value under the key in that namespace's
dictionary (`rAttrInst`, `rAttrCls`, `rSub`). -/
theorem retA_dict_read {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    (h : RuleRetA s l eff ctl ctx k) {ns : Id} {key : String} {v : Id} (hl : l = .nsRead ns key v []) :
    ∃ es0, dictOf (s.obj? ns) = some es0 ∧ es0.lookup key = some v := by
  cases h with
  | rAttrInst _ _ h1 => cases hl; exact fact2_attrCase_instSlot h1
  | rAttrCls _ _ h1 => cases hl; exact fact2_attrCase_clsSlot h1
  | rSub _ _ h1 => cases hl; exact fact2_subCase_hit h1
  | _ => cases hl

/-- Item 4, inversions: no `RuleRetA` step is labelled as the use. -/
theorem retA_use {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    (h : RuleRetA s l eff ctl ctx k) {v : Id} (hl : l = .use v) : ctl = .used v := by
  cases h <;> cases hl

/-- Item 4, inversions: no `RuleRetA` step is labelled as a verifier allocation. -/
theorem retA_verifier {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    (h : RuleRetA s l eff ctl ctx k) {i : Id} {args : List Id} (hl : l = .verifierAlloc i args) :
    ∃ fn kl, s.ctl = .call fn args kl ∧ s.obj? fn = some .verifierFn ∧ i = s.nextId := by
  cases h <;> cases hl

/-- Item 4, inversions: no `RuleRetA` step is labelled as a computed store. -/
theorem retA_computed (V : Ident) {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    (h : RuleRetA s l eff ctl ctx k) {ns : Id} (hl : l = .computedStore ns) : none ∈ asuccR V s := by
  cases h <;> cases hl

/-! ## Beyond the bundle: the source-indexed inversion at an attribute load on a class (theorem 6, first part) -/

/-- K9 on a class: the load is outside the model or finds the attribute in the class's own namespace. -/
theorem fact2_attrCase_cls {s : State} {c ns : Id} {name a : Ident} (ho : s.obj? c = some (.cls name ns)) :
    attrCase s c a = .out ∨ ∃ w, attrCase s c a = .clsSlot ns w := by
  unfold attrCase
  simp only [ho]
  repeat' split
  all_goals first
    | exact Or.inl rfl
    | exact Or.inr ⟨_, rfl⟩

/-- A `RuleRetA` step from an attribute load whose value is a class with namespace `ns`: the step is outside the
model, or it reads the attribute in `ns` with nothing missed and returns the value found. Neither changes the
store. -/
theorem retA_attr_cls {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    (h : RuleRetA s l eff ctl ctx k) {c ns : Id} {name a : Ident} {k0 : List Frame}
    (hc0 : s.ctl = .ret c) (hk0 : s.kont = .attrK a :: k0) (ho : s.obj? c = some (.cls name ns)) :
    (l = .tau ∧ eff = .none ∧ ctl = .outside) ∨ ∃ v, l = .nsRead ns a v [] ∧ eff = .none ∧ ctl = .ret v := by
  cases h with
  | rAttrInst hc hk h1 =>
    rw [hc0] at hc; cases hc; rw [hk0] at hk; cases hk
    cases fact2_attrCase_cls (a := a) ho with
    | inl h2 => rw [h2] at h1; cases h1
    | inr h2 => obtain ⟨w, h2⟩ := h2; rw [h2] at h1; cases h1
  | rAttrInstCls hc hk h1 =>
    rw [hc0] at hc; cases hc; rw [hk0] at hk; cases hk
    cases fact2_attrCase_cls (a := a) ho with
    | inl h2 => rw [h2] at h1; cases h1
    | inr h2 => obtain ⟨w, h2⟩ := h2; rw [h2] at h1; cases h1
  | rAttrInstMeth hc hk h1 =>
    rw [hc0] at hc; cases hc; rw [hk0] at hk; cases hk
    cases fact2_attrCase_cls (a := a) ho with
    | inl h2 => rw [h2] at h1; cases h1
    | inr h2 => obtain ⟨w, h2⟩ := h2; rw [h2] at h1; cases h1
  | rAttrInstMiss hc hk h1 =>
    rw [hc0] at hc; cases hc; rw [hk0] at hk; cases hk
    cases fact2_attrCase_cls (a := a) ho with
    | inl h2 => rw [h2] at h1; cases h1
    | inr h2 => obtain ⟨w, h2⟩ := h2; rw [h2] at h1; cases h1
  | rAttrCls hc hk h1 =>
    rw [hc0] at hc; cases hc; rw [hk0] at hk; cases hk
    cases fact2_attrCase_cls (a := a) ho with
    | inl h2 => rw [h2] at h1; cases h1
    | inr h2 => obtain ⟨w, h2⟩ := h2; rw [h2] at h1; cases h1; exact Or.inr ⟨_, rfl, rfl, rfl⟩
  | rAttrOut _ _ _ => exact Or.inl ⟨rfl, rfl, rfl⟩
  | rSub1 hc hk => rw [hc0] at hc; cases hc; rw [hk0] at hk; cases hk
  | rSub hc hk _ => rw [hc0] at hc; cases hc; rw [hk0] at hk; cases hk
  | rSubMiss hc hk _ => rw [hc0] at hc; cases hc; rw [hk0] at hk; cases hk
  | rSubOut hc hk _ => rw [hc0] at hc; cases hc; rw [hk0] at hk; cases hk
  | rCallfn0 hc hk => rw [hc0] at hc; cases hc; rw [hk0] at hk; cases hk
  | rCallfn hc hk => rw [hc0] at hc; cases hc; rw [hk0] at hk; cases hk
  | rCallarg hc hk => rw [hc0] at hc; cases hc; rw [hk0] at hk; cases hk
  | rCallargLast hc hk => rw [hc0] at hc; cases hc; rw [hk0] at hk; cases hk
  | rBin1 hc hk => rw [hc0] at hc; cases hc; rw [hk0] at hk; cases hk
  | rAddSeq hc hk _ => rw [hc0] at hc; cases hc; rw [hk0] at hk; cases hk
  | rAddSeqRaise hc hk _ => rw [hc0] at hc; cases hc; rw [hk0] at hk; cases hk
  | rAddPrim hc hk _ => rw [hc0] at hc; cases hc; rw [hk0] at hk; cases hk
  | rAddPrimRaise hc hk _ => rw [hc0] at hc; cases hc; rw [hk0] at hk; cases hk
  | rAddOut hc hk _ => rw [hc0] at hc; cases hc; rw [hk0] at hk; cases hk
  | rCmp1 hc hk => rw [hc0] at hc; cases hc; rw [hk0] at hk; cases hk
  | rCmpLast hc hk _ => rw [hc0] at hc; cases hc; rw [hk0] at hk; cases hk
  | rCmpStop hc hk _ => rw [hc0] at hc; cases hc; rw [hk0] at hk; cases hk
  | rCmpGo hc hk _ => rw [hc0] at hc; cases hc; rw [hk0] at hk; cases hk
  | rCmpRaise hc hk _ => rw [hc0] at hc; cases hc; rw [hk0] at hk; cases hk
  | rCmpOut hc hk _ => rw [hc0] at hc; cases hc; rw [hk0] at hk; cases hk

/-! ## Fact bundle (F1, DESIGN-FINAL section 5.1) for `RuleRetB` and `RuleRetS`

Package FACT-3. For each of the two sub-relations: the source shape (item 0, plain and with the frames of the
group), the allocation facts (item 1), the cell facts (item 2), the dictionary facts (item 3) and the three label
inversions (item 4). Every lemma takes `h : R s l eff ctl ctx k` as its first explicit hypothesis, with every
index left free, and is proved by one `cases h`. A relation with no rule of a kind closes every case by
constructor disjointness. The statements have the form of the `RuleRetA` bundle (`retA_..`), name for name.

`RuleRetB` (19 rules) has four allocating rules (R-SEQ-LAST, R-DICT-VAL-LAST, R-NOT, R-USUB), each with cause
`other`, and no cell, dictionary, use, verifier or computed-store rule. `RuleRetS` (13 rules) has three dictionary
stores (R-STOREATTR, R-STORESUB-LIT, R-STORESUB-COMPUTED), the use point (R-USE), and no allocation, cell or
verifier rule. -/

/-! ### The two store classifiers give the entries of the dictionary they name -/

/-- K10 read back: the namespace an attribute store writes is a dictionary object with the entries the
classifier returns. -/
theorem fact3_nsTarget_dict {s : State} {v ns : Id} {es : List (String × Id)}
    (h : nsTarget s v = some (ns, es)) : dictOf (s.obj? ns) = some es := by
  unfold nsTarget at h
  split at h
  · split at h
    · cases h
      assumption
    · cases h
  · split at h
    · cases h
      assumption
    · cases h
  · cases h

/-- K12 read back: the base a subscript store writes is a dictionary object with the entries the classifier
returns. -/
theorem fact3_subTarget_dict {s : State} {b v : Id} {key : String} {es : List (String × Id)}
    (h : subTarget s b v = some (key, es)) : dictOf (s.obj? b) = some es := by
  unfold subTarget at h
  split at h
  · split at h
    · cases h
      assumption
    · cases h
  · cases h

/-! ### RuleRetB -/

/-- Item 0, source. A `RuleRetB` step starts from a returned value with a frame on the continuation. -/
theorem retB_source {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    (h : RuleRetB s l eff ctl ctx k) : ∃ v f k', s.ctl = .ret v ∧ s.kont = f :: k' := by
  cases h <;> exact ⟨_, _, _, ‹_›, ‹_›⟩

/-- Item 0, source, with the frames of the group: the frame consumed is a display under construction, a unary
operator, a boolean operator or a conditional expression. -/
theorem retB_source_frame {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    (h : RuleRetB s l eff ctl ctx k) :
    ∃ v f k', s.ctl = .ret v ∧ s.kont = f :: k' ∧
      ((∃ q done rest, f = .seqK q done rest) ∨ (∃ acc ve ks vs, f = .dictKeyK acc ve ks vs) ∨
        (∃ acc key ks vs, f = .dictValK acc key ks vs) ∨ (∃ op, f = .unaryK op) ∨
        (∃ op rest, f = .boolK op rest) ∨ (∃ b o, f = .ifExpK b o)) := by
  cases h <;> refine ⟨_, _, _, ‹_›, ‹_›, ?_⟩ <;> simp

/-- Item 0, source, at an attribute load: no `RuleRetB` step consumes an attribute-load frame (the discard that
the class-read theorem needs). -/
theorem retB_no_attrK {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    (h : RuleRetB s l eff ctl ctx k) {a : Ident} {k0 : List Frame} (hk0 : s.kont = .attrK a :: k0) : False := by
  obtain ⟨_, f, _, _, hk, hf⟩ := retB_source_frame h
  rw [hk0] at hk
  cases hk
  simp at hf

/-- Item 1, allocation by effect. Every allocating `RuleRetB` step allocates with a cause other than the
verifier, and its label names the next identity and that cause. -/
theorem retB_alloc_eff {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    (h : RuleRetB s l eff ctl ctx k) {o : Obj} {og : Origin} (he : eff = .alloc o og) :
    (og = .verifier ∧ ∃ args, l = .verifierAlloc s.nextId args) ∨
      ∃ c, og = .other c ∧ l = .alloc s.nextId c := by
  cases h <;> cases he <;> exact Or.inr ⟨_, rfl, rfl⟩

/-- Item 1, allocation by label. A `RuleRetB` label that names an allocated identity comes with an allocation
effect, and the identity is the next one. -/
theorem retB_alloc_label {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    (h : RuleRetB s l eff ctl ctx k) {i : Id} (hl : l.allocId = some i) :
    ∃ o og, eff = .alloc o og ∧ i = s.nextId := by
  cases h <;> simp [Label.allocId] at hl <;> exact ⟨_, _, rfl, hl.symm⟩

/-- Item 2, cell write by effect. No `RuleRetB` step writes a cell. -/
theorem retB_cell_eff {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    (h : RuleRetB s l eff ctl ctx k) {c : CellId} {v : Id} (he : eff = .setCell c v) :
    l = .cellWrite c v ∧ c < s.cells.length := by
  cases h <;> cases he

/-- Item 2, cell write by label. No `RuleRetB` step is labelled a cell write. -/
theorem retB_cell_write {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    (h : RuleRetB s l eff ctl ctx k) {c : CellId} {v : Id} (hl : l = .cellWrite c v) :
    eff = .setCell c v := by
  cases h <;> cases hl

/-- Item 2, cell read. No `RuleRetB` step is labelled a cell read. -/
theorem retB_cell_read {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    (h : RuleRetB s l eff ctl ctx k) {c : CellId} {v : Id} (hl : l = .cellRead c v) :
    s.cell? c = some (some v) := by
  cases h <;> cases hl

/-- Item 3, dictionary store by effect. No `RuleRetB` step replaces a dictionary. -/
theorem retB_dict_eff {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    (h : RuleRetB s l eff ctl ctx k) {ns : Id} {es : List (String × Id)} (he : eff = .setDict ns es) :
    ∃ es0 key w, dictOf (s.obj? ns) = some es0 ∧ es = assocPut es0 key w ∧
      (l = .slotStore ns key w ∨ l = .computedStore ns) := by
  cases h <;> cases he

/-- Item 3, slot store by label. No `RuleRetB` step is labelled a slot store. -/
theorem retB_dict_store {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    (h : RuleRetB s l eff ctl ctx k) {ns : Id} {key : String} {w : Id} (hl : l = .slotStore ns key w) :
    ∃ es0, dictOf (s.obj? ns) = some es0 ∧ eff = .setDict ns (assocPut es0 key w) := by
  cases h <;> cases hl

/-- Item 3, namespace read. No `RuleRetB` step is labelled a namespace read. -/
theorem retB_dict_read {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    (h : RuleRetB s l eff ctl ctx k) {ns : Id} {key : String} {v : Id} (hl : l = .nsRead ns key v []) :
    ∃ es0, dictOf (s.obj? ns) = some es0 ∧ es0.lookup key = some v := by
  cases h <;> cases hl

/-- Item 4, use. No `RuleRetB` step is labelled a use. -/
theorem retB_use {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    (h : RuleRetB s l eff ctl ctx k) {v : Id} (hl : l = .use v) : ctl = .used v := by
  cases h <;> cases hl

/-- Item 4, verifier allocation. No `RuleRetB` step is labelled a verifier allocation. -/
theorem retB_verifier {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    (h : RuleRetB s l eff ctl ctx k) {i : Id} {args : List Id} (hl : l = .verifierAlloc i args) :
    ∃ fn kl, s.ctl = .call fn args kl ∧ s.obj? fn = some .verifierFn ∧ i = s.nextId := by
  cases h <;> cases hl

/-- Item 4, computed store. No `RuleRetB` step is labelled a computed store. -/
theorem retB_computed (V : Ident) {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    (h : RuleRetB s l eff ctl ctx k) {ns : Id} (hl : l = .computedStore ns) : none ∈ asuccR V s := by
  cases h <;> cases hl

/-! ### RuleRetS -/

/-- Item 0, source. A `RuleRetS` step starts from a returned value with a frame on the continuation. -/
theorem retS_source {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    (h : RuleRetS s l eff ctl ctx k) : ∃ v f k', s.ctl = .ret v ∧ s.kont = f :: k' := by
  cases h <;> exact ⟨_, _, _, ‹_›, ‹_›⟩

/-- Item 0, source, with the frames of the group: the frame consumed is a statement frame: an expression
statement, an assignment or one of its attribute and subscript targets, the test of an `If`, a `return`, or the
use point. -/
theorem retS_source_frame {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    (h : RuleRetS s l eff ctl ctx k) :
    ∃ v f k', s.ctl = .ret v ∧ s.kont = f :: k' ∧
      ((∃ rest, f = .discardK rest) ∨ (∃ ts rest, f = .assignK ts rest) ∨
        (∃ a w ts rest, f = .storeAttrK a w ts rest) ∨ (∃ e2 w ts rest, f = .storeSubK1 e2 w ts rest) ∨
        (∃ b kl w ts rest, f = .storeSubK2 b kl w ts rest) ∨ (∃ body orelse rest, f = .ifK body orelse rest) ∨
        f = .retK ∨ f = .useK) := by
  cases h <;> refine ⟨_, _, _, ‹_›, ‹_›, ?_⟩ <;> simp

/-- Item 0, source, at an attribute load: no `RuleRetS` step consumes an attribute-load frame (the discard that
the class-read theorem needs). -/
theorem retS_no_attrK {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    (h : RuleRetS s l eff ctl ctx k) {a : Ident} {k0 : List Frame} (hk0 : s.kont = .attrK a :: k0) : False := by
  obtain ⟨_, f, _, _, hk, hf⟩ := retS_source_frame h
  rw [hk0] at hk
  cases hk
  simp at hf

/-- Item 1, allocation by effect. No `RuleRetS` step allocates. -/
theorem retS_alloc_eff {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    (h : RuleRetS s l eff ctl ctx k) {o : Obj} {og : Origin} (he : eff = .alloc o og) :
    (og = .verifier ∧ ∃ args, l = .verifierAlloc s.nextId args) ∨
      ∃ c, og = .other c ∧ l = .alloc s.nextId c := by
  cases h <;> cases he

/-- Item 1, allocation by label. No `RuleRetS` label names an allocated identity. -/
theorem retS_alloc_label {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    (h : RuleRetS s l eff ctl ctx k) {i : Id} (hl : l.allocId = some i) :
    ∃ o og, eff = .alloc o og ∧ i = s.nextId := by
  cases h <;> simp [Label.allocId] at hl

/-- Item 2, cell write by effect. No `RuleRetS` step writes a cell. -/
theorem retS_cell_eff {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    (h : RuleRetS s l eff ctl ctx k) {c : CellId} {v : Id} (he : eff = .setCell c v) :
    l = .cellWrite c v ∧ c < s.cells.length := by
  cases h <;> cases he

/-- Item 2, cell write by label. No `RuleRetS` step is labelled a cell write. -/
theorem retS_cell_write {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    (h : RuleRetS s l eff ctl ctx k) {c : CellId} {v : Id} (hl : l = .cellWrite c v) :
    eff = .setCell c v := by
  cases h <;> cases hl

/-- Item 2, cell read. No `RuleRetS` step is labelled a cell read. -/
theorem retS_cell_read {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    (h : RuleRetS s l eff ctl ctx k) {c : CellId} {v : Id} (hl : l = .cellRead c v) :
    s.cell? c = some (some v) := by
  cases h <;> cases hl

/-- Item 3, dictionary store by effect. The three `RuleRetS` steps that replace a dictionary (R-STOREATTR,
R-STORESUB-LIT, R-STORESUB-COMPUTED) put one value under one key of the entries the dictionary had, and are
labelled a slot store of that key and value or a computed store of that dictionary. -/
theorem retS_dict_eff {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    (h : RuleRetS s l eff ctl ctx k) {ns : Id} {es : List (String × Id)} (he : eff = .setDict ns es) :
    ∃ es0 key w, dictOf (s.obj? ns) = some es0 ∧ es = assocPut es0 key w ∧
      (l = .slotStore ns key w ∨ l = .computedStore ns) := by
  cases h with
  | rStoreattr _ _ h1 =>
    cases he
    exact ⟨_, _, _, fact3_nsTarget_dict h1, rfl, Or.inl rfl⟩
  | rStoresubLit _ _ h1 =>
    cases he
    exact ⟨_, _, _, fact3_subTarget_dict h1, rfl, Or.inl rfl⟩
  | rStoresubComputed _ _ h1 =>
    cases he
    exact ⟨_, _, _, fact3_subTarget_dict h1, rfl, Or.inr rfl⟩
  | _ => cases he

/-- Item 3, slot store by label. A `RuleRetS` step labelled a slot store (R-STOREATTR, R-STORESUB-LIT) replaces
the dictionary it names by its entries with the value put under the key. -/
theorem retS_dict_store {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    (h : RuleRetS s l eff ctl ctx k) {ns : Id} {key : String} {w : Id} (hl : l = .slotStore ns key w) :
    ∃ es0, dictOf (s.obj? ns) = some es0 ∧ eff = .setDict ns (assocPut es0 key w) := by
  cases h with
  | rStoreattr _ _ h1 =>
    cases hl
    exact ⟨_, fact3_nsTarget_dict h1, rfl⟩
  | rStoresubLit _ _ h1 =>
    cases hl
    exact ⟨_, fact3_subTarget_dict h1, rfl⟩
  | _ => cases hl

/-- Item 3, namespace read. No `RuleRetS` step is labelled a namespace read. -/
theorem retS_dict_read {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    (h : RuleRetS s l eff ctl ctx k) {ns : Id} {key : String} {v : Id} (hl : l = .nsRead ns key v []) :
    ∃ es0, dictOf (s.obj? ns) = some es0 ∧ es0.lookup key = some v := by
  cases h <;> cases hl

/-- Item 4, use. The one `RuleRetS` step labelled a use (R-USE) ends at the use of that value. -/
theorem retS_use {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    (h : RuleRetS s l eff ctl ctx k) {v : Id} (hl : l = .use v) : ctl = .used v := by
  cases h <;> cases hl <;> rfl

/-- Item 4, verifier allocation. No `RuleRetS` step is labelled a verifier allocation. -/
theorem retS_verifier {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    (h : RuleRetS s l eff ctl ctx k) {i : Id} {args : List Id} (hl : l = .verifierAlloc i args) :
    ∃ fn kl, s.ctl = .call fn args kl ∧ s.obj? fn = some .verifierFn ∧ i = s.nextId := by
  cases h <;> cases hl

/-- Item 4, computed store. The one `RuleRetS` step labelled a computed store (R-STORESUB-COMPUTED) starts at a
state where the reader gives up: a subscript store whose key expression is not a `str` literal. -/
theorem retS_computed (V : Ident) {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    (h : RuleRetS s l eff ctl ctx k) {ns : Id} (hl : l = .computedStore ns) : none ∈ asuccR V s := by
  cases h with
  | rStoresubComputed hc hk _ => simp [asuccR, hc, asuccRet, hk, asuccRetS, orGiveUp]
  | _ => cases hl

/-! ## Fact bundle (F1, section 5.1) for `RuleCall` and `RuleAssign`

For each of the two sub-relations: the control shape it starts from, and what a rule's label says about its
store change and about the state before the step. A fact about a kind of rule the relation does not have is
closed by constructor disjointness. `s` is a parameter of both relations, so `cases` on a rule hypothesis leaves
`s` as it is and unifies only the label, the store change, the control, the block and the continuation. -/

/-! ### What the store classifiers say of the state -/

/-- K10: the namespace `nsTarget` names is a dictionary with the entries it returns. -/
theorem fact4_nsTarget_dict {s : State} {v ns : Id} {es : List (String × Id)}
    (h : nsTarget s v = some (ns, es)) : dictOf (s.obj? ns) = some es := by
  unfold nsTarget at h
  split at h
  · split at h
    · cases h; assumption
    · cases h
  · split at h
    · cases h; assumption
    · cases h
  · cases h

/-- K17: the namespace `setattrTarget` names is a dictionary with the entries it returns. -/
theorem fact4_setattrTarget_dict {s : State} {o key ns : Id} {es : List (String × Id)} {a : String}
    (h : setattrTarget s o key = some (ns, es, a)) : dictOf (s.obj? ns) = some es := by
  unfold setattrTarget at h
  split at h
  · split at h
    · split at h
      · cases h; exact fact4_nsTarget_dict (by assumption)
      · cases h
    · cases h
  · cases h

/-- K6: the cell `cellTarget` names is a cell the store holds. -/
theorem fact4_cellTarget_lt {s : State} {env : Env} {x : Ident} {c : CellId}
    (h : cellTarget s env x = some c) : c < s.cells.length := by
  unfold cellTarget at h
  split at h
  · split at h
    · cases h; exact of_decide_eq_true (by assumption)
    · cases h
  · cases h

/-! ### `RuleCall` -/

/-- Source: a call rule starts from a call control. -/
theorem call_source {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    (h : RuleCall s l eff ctl ctx k) : ∃ fn args kl, s.ctl = .call fn args kl := by
  cases h <;> exact ⟨_, _, _, by assumption⟩

/-- Allocation, from the store change: a call rule that allocates is the verifier call, labelled with the new
identity and the arguments, or `len`, `id` or a class call, labelled with the new identity and the cause. -/
theorem call_alloc_eff {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    {o : Obj} {og : Origin} (h : RuleCall s l eff ctl ctx k) (he : eff = .alloc o og) :
    (og = .verifier ∧ ∃ args, l = .verifierAlloc s.nextId args) ∨
      ∃ c, og = .other c ∧ l = .alloc s.nextId c := by
  cases h with
  | cVerify => cases he; exact Or.inl ⟨rfl, _, rfl⟩
  | cLen => cases he; exact Or.inr ⟨_, rfl, rfl⟩
  | cId => cases he; exact Or.inr ⟨_, rfl, rfl⟩
  | cClass => cases he; exact Or.inr ⟨_, rfl, rfl⟩
  | _ => cases he

/-- Allocation, from the label: a call rule whose label names an allocated identity allocates, and the identity
is the next one. -/
theorem call_alloc_label {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    {i : Id} (h : RuleCall s l eff ctl ctx k) (hl : l.allocId = some i) :
    ∃ o og, eff = .alloc o og ∧ i = s.nextId := by
  cases h with
  | cVerify => exact ⟨_, _, rfl, (Option.some.inj hl).symm⟩
  | cLen => exact ⟨_, _, rfl, (Option.some.inj hl).symm⟩
  | cId => exact ⟨_, _, rfl, (Option.some.inj hl).symm⟩
  | cClass => exact ⟨_, _, rfl, (Option.some.inj hl).symm⟩
  | _ => cases hl

/-- Cells, from the store change: no call rule writes a cell. -/
theorem call_cell_eff {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    {c : CellId} {v : Id} (h : RuleCall s l eff ctl ctx k) (he : eff = .setCell c v) :
    l = .cellWrite c v ∧ c < s.cells.length := by
  cases h <;> cases he

/-- Cells, from the label: no call rule is labelled with a cell write. -/
theorem call_cell_write {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    {c : CellId} {v : Id} (h : RuleCall s l eff ctl ctx k) (hl : l = .cellWrite c v) :
    eff = .setCell c v := by
  cases h <;> cases hl

/-- Cells, from the label: no call rule is labelled with a cell read. -/
theorem call_cell_read {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    {c : CellId} {v : Id} (h : RuleCall s l eff ctl ctx k) (hl : l = .cellRead c v) :
    s.cell? c = some (some v) := by
  cases h <;> cases hl

/-- Namespaces, from the store change: a call rule that replaces a dictionary is `setattr`; the dictionary was
there, the new entries are the old ones with one slot put, and the label names the slot (a literal key) or only
the namespace (a computed key). -/
theorem call_dict_eff {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    {ns : Id} {es : List (String × Id)} (h : RuleCall s l eff ctl ctx k) (he : eff = .setDict ns es) :
    ∃ es0 key w, dictOf (s.obj? ns) = some es0 ∧ es = assocPut es0 key w ∧
      (l = .slotStore ns key w ∨ l = .computedStore ns) := by
  cases h with
  | cSetattrLit _ _ _ _ h4 => cases he; exact ⟨_, _, _, fact4_setattrTarget_dict h4, rfl, Or.inl rfl⟩
  | cSetattrComputed _ _ _ _ h4 => cases he; exact ⟨_, _, _, fact4_setattrTarget_dict h4, rfl, Or.inr rfl⟩
  | _ => cases he

/-- Namespaces, from the label: a call rule labelled with a slot store is `setattr` with a literal key; the
dictionary was there and the store change puts that slot. -/
theorem call_dict_store {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    {ns : Id} {key : String} {w : Id} (h : RuleCall s l eff ctl ctx k) (hl : l = .slotStore ns key w) :
    ∃ es0, dictOf (s.obj? ns) = some es0 ∧ eff = .setDict ns (assocPut es0 key w) := by
  cases h with
  | cSetattrLit _ _ _ _ h4 => cases hl; exact ⟨_, fact4_setattrTarget_dict h4, rfl⟩
  | _ => cases hl

/-- Namespaces, from the label: no call rule is labelled with a namespace read. -/
theorem call_dict_read {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    {ns : Id} {key : String} {v : Id} (h : RuleCall s l eff ctl ctx k) (hl : l = .nsRead ns key v []) :
    ∃ es0, dictOf (s.obj? ns) = some es0 ∧ es0.lookup key = some v := by
  cases h <;> cases hl

/-- No call rule is labelled with the use. -/
theorem call_use {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    {v : Id} (h : RuleCall s l eff ctl ctx k) (hl : l = .use v) : ctl = .used v := by
  cases h <;> cases hl

/-- A call rule labelled with a verifier allocation is the call of the designated verifier on those arguments,
and the identity is the next one. -/
theorem call_verifier {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    {i : Id} {args : List Id} (h : RuleCall s l eff ctl ctx k) (hl : l = .verifierAlloc i args) :
    ∃ fn kl, s.ctl = .call fn args kl ∧ s.obj? fn = some .verifierFn ∧ i = s.nextId := by
  cases h with
  | cVerify hc h1 => cases hl; exact ⟨_, _, hc, h1, rfl⟩
  | _ => cases hl

/-- A call rule labelled with a computed store is `setattr` with a key that is not a literal, and there the
reader gives up. -/
theorem call_computed (V : Ident) {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx}
    {k : List Frame} {ns : Id} (h : RuleCall s l eff ctl ctx k) (hl : l = .computedStore ns) :
    none ∈ asuccR V s := by
  cases h with
  | cSetattrComputed hc h1 _ h3 => simp [asuccR, hc, asuccCall, h1, h3, orGiveUp]
  | _ => cases hl

/-! ### `RuleAssign` -/

/-- Source: an assignment rule starts from an assignment control. -/
theorem assign_source {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    (h : RuleAssign s l eff ctl ctx k) : ∃ v ts rest, s.ctl = .assign v ts rest := by
  cases h <;> exact ⟨_, _, _, by assumption⟩

/-- Allocation, from the store change: no assignment rule allocates. -/
theorem assign_alloc_eff {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    {o : Obj} {og : Origin} (h : RuleAssign s l eff ctl ctx k) (he : eff = .alloc o og) :
    (og = .verifier ∧ ∃ args, l = .verifierAlloc s.nextId args) ∨
      ∃ c, og = .other c ∧ l = .alloc s.nextId c := by
  cases h <;> cases he

/-- Allocation, from the label: no assignment rule's label names an allocated identity. -/
theorem assign_alloc_label {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    {i : Id} (h : RuleAssign s l eff ctl ctx k) (hl : l.allocId = some i) :
    ∃ o og, eff = .alloc o og ∧ i = s.nextId := by
  cases h <;> cases hl

/-- Cells, from the store change: an assignment rule that writes a cell is a name store in a function block or
a `nonlocal` name store in a class body; the label is that cell write and the store holds the cell. -/
theorem assign_cell_eff {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    {c : CellId} {v : Id} (h : RuleAssign s l eff ctl ctx k) (he : eff = .setCell c v) :
    l = .cellWrite c v ∧ c < s.cells.length := by
  cases h with
  | assignNameFn _ _ h2 => cases he; exact ⟨rfl, fact4_cellTarget_lt h2⟩
  | assignNameClassNl _ _ _ h3 => cases he; exact ⟨rfl, fact4_cellTarget_lt h3⟩
  | _ => cases he

/-- Cells, from the label: an assignment rule labelled with a cell write makes that cell write. -/
theorem assign_cell_write {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    {c : CellId} {v : Id} (h : RuleAssign s l eff ctl ctx k) (hl : l = .cellWrite c v) :
    eff = .setCell c v := by
  cases h with
  | assignNameFn => cases hl; rfl
  | assignNameClassNl => cases hl; rfl
  | _ => cases hl

/-- Cells, from the label: no assignment rule is labelled with a cell read. -/
theorem assign_cell_read {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    {c : CellId} {v : Id} (h : RuleAssign s l eff ctl ctx k) (hl : l = .cellRead c v) :
    s.cell? c = some (some v) := by
  cases h <;> cases hl

/-- Namespaces, from the store change: an assignment rule that replaces a dictionary is a name store in a class
body; the class namespace was there, the new entries are the old ones with the name put, and the label names
the slot. -/
theorem assign_dict_eff {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    {ns : Id} {es : List (String × Id)} (h : RuleAssign s l eff ctl ctx k) (he : eff = .setDict ns es) :
    ∃ es0 key w, dictOf (s.obj? ns) = some es0 ∧ es = assocPut es0 key w ∧
      (l = .slotStore ns key w ∨ l = .computedStore ns) := by
  cases h with
  | assignNameClass _ _ _ h3 => cases he; exact ⟨_, _, _, h3, rfl, Or.inl rfl⟩
  | _ => cases he

/-- Namespaces, from the label: an assignment rule labelled with a slot store is a name store in a class body;
the class namespace was there and the store change puts that slot. -/
theorem assign_dict_store {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    {ns : Id} {key : String} {w : Id} (h : RuleAssign s l eff ctl ctx k) (hl : l = .slotStore ns key w) :
    ∃ es0, dictOf (s.obj? ns) = some es0 ∧ eff = .setDict ns (assocPut es0 key w) := by
  cases h with
  | assignNameClass _ _ _ h3 => cases hl; exact ⟨_, h3, rfl⟩
  | _ => cases hl

/-- Namespaces, from the label: no assignment rule is labelled with a namespace read. -/
theorem assign_dict_read {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    {ns : Id} {key : String} {v : Id} (h : RuleAssign s l eff ctl ctx k) (hl : l = .nsRead ns key v []) :
    ∃ es0, dictOf (s.obj? ns) = some es0 ∧ es0.lookup key = some v := by
  cases h <;> cases hl

/-- No assignment rule is labelled with the use. -/
theorem assign_use {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    {v : Id} (h : RuleAssign s l eff ctl ctx k) (hl : l = .use v) : ctl = .used v := by
  cases h <;> cases hl

/-- No assignment rule is labelled with a verifier allocation. -/
theorem assign_verifier {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    {i : Id} {args : List Id} (h : RuleAssign s l eff ctl ctx k) (hl : l = .verifierAlloc i args) :
    ∃ fn kl, s.ctl = .call fn args kl ∧ s.obj? fn = some .verifierFn ∧ i = s.nextId := by
  cases h <;> cases hl

/-- No assignment rule is labelled with a computed store. -/
theorem assign_computed (V : Ident) {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx}
    {k : List Frame} {ns : Id} (h : RuleAssign s l eff ctl ctx k) (hl : l = .computedStore ns) :
    none ∈ asuccR V s := by
  cases h <;> cases hl

/-! # FACT-W: the fact bundle over the whole rule relation

Each lemma of the fact bundle (DESIGN-FINAL section 5.1, items 1 to 4) holds of every one of the eight
sub-relations (modules `Fact1` to `Fact4`). Here it is stated once over `Rule`, by cases on the sub-relation the
rule belongs to. The source fact (item 0) differs per sub-relation and has no wrapper. -/


/-- An allocation effect carries the allocation label of the next identity: a verifier allocation or an allocation
with another cause. -/
theorem rule_alloc_eff {V : Ident} {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    {o : Obj} {og : Origin} (h : Rule V s l eff ctl ctx k) (he : eff = .alloc o og) :
    (og = .verifier ∧ ∃ args, l = .verifierAlloc s.nextId args) ∨
      ∃ c, og = .other c ∧ l = .alloc s.nextId c := by
  cases h with
  | eval h => exact eval_alloc_eff h he
  | retA h => exact retA_alloc_eff h he
  | retB h => exact retB_alloc_eff h he
  | retS h => exact retS_alloc_eff h he
  | exec h => exact exec_alloc_eff h he
  | assign h => exact assign_alloc_eff h he
  | call h => exact call_alloc_eff h he
  | misc h => exact misc_alloc_eff h he

/-- A label that names an allocated identity comes with an allocation effect, and the identity is the next one. -/
theorem rule_alloc_label {V : Ident} {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    {i : Id} (h : Rule V s l eff ctl ctx k) (hl : l.allocId = some i) :
    ∃ o og, eff = .alloc o og ∧ i = s.nextId := by
  cases h with
  | eval h => exact eval_alloc_label h hl
  | retA h => exact retA_alloc_label h hl
  | retB h => exact retB_alloc_label h hl
  | retS h => exact retS_alloc_label h hl
  | exec h => exact exec_alloc_label h hl
  | assign h => exact assign_alloc_label h hl
  | call h => exact call_alloc_label h hl
  | misc h => exact misc_alloc_label h hl

/-- A cell-store effect carries the cell-write label, and the cell exists. -/
theorem rule_cell_eff {V : Ident} {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    {c : CellId} {v : Id} (h : Rule V s l eff ctl ctx k) (he : eff = .setCell c v) :
    l = .cellWrite c v ∧ c < s.cells.length := by
  cases h with
  | eval h => exact eval_cell_eff h he
  | retA h => exact retA_cell_eff h he
  | retB h => exact retB_cell_eff h he
  | retS h => exact retS_cell_eff h he
  | exec h => exact exec_cell_eff h he
  | assign h => exact assign_cell_eff h he
  | call h => exact call_cell_eff h he
  | misc h => exact misc_cell_eff h he

/-- A cell-write label comes with the cell-store effect. -/
theorem rule_cell_write {V : Ident} {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    {c : CellId} {v : Id} (h : Rule V s l eff ctl ctx k) (hl : l = .cellWrite c v) :
    eff = .setCell c v := by
  cases h with
  | eval h => exact eval_cell_write h hl
  | retA h => exact retA_cell_write h hl
  | retB h => exact retB_cell_write h hl
  | retS h => exact retS_cell_write h hl
  | exec h => exact exec_cell_write h hl
  | assign h => exact assign_cell_write h hl
  | call h => exact call_cell_write h hl
  | misc h => exact misc_cell_write h hl

/-- A cell-read label reports the value the cell holds. -/
theorem rule_cell_read {V : Ident} {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    {c : CellId} {v : Id} (h : Rule V s l eff ctl ctx k) (hl : l = .cellRead c v) :
    s.cell? c = some (some v) := by
  cases h with
  | eval h => exact eval_cell_read h hl
  | retA h => exact retA_cell_read h hl
  | retB h => exact retB_cell_read h hl
  | retS h => exact retS_cell_read h hl
  | exec h => exact exec_cell_read h hl
  | assign h => exact assign_cell_read h hl
  | call h => exact call_cell_read h hl
  | misc h => exact misc_cell_read h hl

/-- A dictionary-store effect puts one key into the dictionary the state holds, under a slot-store or a
computed-store label. -/
theorem rule_dict_eff {V : Ident} {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    {ns : Id} {es : List (String × Id)} (h : Rule V s l eff ctl ctx k) (he : eff = .setDict ns es) :
    ∃ es0 key w, dictOf (s.obj? ns) = some es0 ∧ es = assocPut es0 key w ∧
      (l = .slotStore ns key w ∨ l = .computedStore ns) := by
  cases h with
  | eval h => exact eval_dict_eff h he
  | retA h => exact retA_dict_eff h he
  | retB h => exact retB_dict_eff h he
  | retS h => exact retS_dict_eff h he
  | exec h => exact exec_dict_eff h he
  | assign h => exact assign_dict_eff h he
  | call h => exact call_dict_eff h he
  | misc h => exact misc_dict_eff h he

/-- A slot-store label comes with the dictionary-store effect that puts that key. -/
theorem rule_dict_store {V : Ident} {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    {ns : Id} {key : String} {w : Id} (h : Rule V s l eff ctl ctx k) (hl : l = .slotStore ns key w) :
    ∃ es0, dictOf (s.obj? ns) = some es0 ∧ eff = .setDict ns (assocPut es0 key w) := by
  cases h with
  | eval h => exact eval_dict_store h hl
  | retA h => exact retA_dict_store h hl
  | retB h => exact retB_dict_store h hl
  | retS h => exact retS_dict_store h hl
  | exec h => exact exec_dict_store h hl
  | assign h => exact assign_dict_store h hl
  | call h => exact call_dict_store h hl
  | misc h => exact misc_dict_store h hl

/-- A direct namespace-read label reports the value the dictionary holds under the key. -/
theorem rule_dict_read {V : Ident} {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    {ns : Id} {key : String} {v : Id} (h : Rule V s l eff ctl ctx k) (hl : l = .nsRead ns key v []) :
    ∃ es0, dictOf (s.obj? ns) = some es0 ∧ es0.lookup key = some v := by
  cases h with
  | eval h => exact eval_dict_read h hl
  | retA h => exact retA_dict_read h hl
  | retB h => exact retB_dict_read h hl
  | retS h => exact retS_dict_read h hl
  | exec h => exact exec_dict_read h hl
  | assign h => exact assign_dict_read h hl
  | call h => exact call_dict_read h hl
  | misc h => exact misc_dict_read h hl

/-- A use label leaves the machine at the use of that value. -/
theorem rule_use {V : Ident} {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    {v : Id} (h : Rule V s l eff ctl ctx k) (hl : l = .use v) :
    ctl = .used v := by
  cases h with
  | eval h => exact eval_use h hl
  | retA h => exact retA_use h hl
  | retB h => exact retB_use h hl
  | retS h => exact retS_use h hl
  | exec h => exact exec_use h hl
  | assign h => exact assign_use h hl
  | call h => exact call_use h hl
  | misc h => exact misc_use h hl

/-- A verifier-allocation label is a call of the verifier function on those arguments, allocating the next identity. -/
theorem rule_verifier {V : Ident} {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    {i : Id} {args : List Id} (h : Rule V s l eff ctl ctx k) (hl : l = .verifierAlloc i args) :
    ∃ fn kl, s.ctl = .call fn args kl ∧ s.obj? fn = some .verifierFn ∧ i = s.nextId := by
  cases h with
  | eval h => exact eval_verifier h hl
  | retA h => exact retA_verifier h hl
  | retB h => exact retB_verifier h hl
  | retS h => exact retS_verifier h hl
  | exec h => exact exec_verifier h hl
  | assign h => exact assign_verifier h hl
  | call h => exact call_verifier h hl
  | misc h => exact misc_verifier h hl

/-- A computed-store label is taken only from a state where the reader gives up. -/
theorem rule_computed {V : Ident} {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    {ns : Id} (h : Rule V s l eff ctl ctx k) (hl : l = .computedStore ns) :
    none ∈ asuccR V s := by
  cases h with
  | eval h => exact eval_computed V h hl
  | retA h => exact retA_computed V h hl
  | retB h => exact retB_computed V h hl
  | retS h => exact retS_computed V h hl
  | exec h => exact exec_computed V h hl
  | assign h => exact assign_computed V h hl
  | call h => exact call_computed V h hl
  | misc h => exact misc_computed V h hl

/-! ## The chain from one rule to a whole run (L1 wrapper, L2, I1, I2, G1, G2, S9)

The eight lock lemmas say, group by group, that the reader matches one rule of the reference semantics: it gives
up at the state, or it lists the rule's own move. This file joins them and carries the result along a run.

* `lock_rule` is the eight-way wrapper over `Rule`; `lock_step` restates it for `Step` and the reader's abstract
  successors; `lock_step_rel` restates it for the relation `Rel` between an abstract state and a machine state.
* `inv_step` (I1) and `inv_trace` (I2): a predicate on summaries that is closed under the join and false of
  `unknown`, once it holds of the exploration from a state, holds of the exploration from every state a run
  reaches, with one unit of fuel spent per step.
* `give_up_unknown` (G1) and `reach_give_up` (G2): a run that reaches a state where the reader gives up makes the
  reader's answer `unknown`.
* `chain1_outside_gives_up` (S9): the reader gives up at a state outside the model.

Nothing here opens a rule: every case is one of the eight group lemmas. -/

/-! ### The relation between the reader's state and the machine state -/

/-- The reader's abstract state `a` covers the machine state `c`: the reader gave up, or it runs exactly `c`. -/
def Rel (a : AState) (c : State) : Prop := a = .gaveUp ∨ a = .run c

/-! ### L1: the eight-way wrapper -/

/-- Lock lemma for one rule of the reference semantics, whatever its group: the reader gives up at the state, or
it proposes the rule's own store change, control, block and continuation. -/
theorem lock_rule (V : Ident) {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    (h : Rule V s l eff ctl ctx k) : none ∈ asuccR V s ∨ some ⟨eff, ctl, ctx, k⟩ ∈ asuccR V s := by
  cases h with
  | eval h => exact lock_eval V h
  | retA h => exact lock_retA V h
  | retB h => exact lock_retB V h
  | retS h => exact lock_retS V h
  | exec h => exact lock_exec V h
  | assign h => exact lock_assign V h
  | call h => exact lock_call V h
  | misc h => exact lock_misc V h

/-! ### L2: one step against the reader's abstract successors -/

/-- A proposal to give up is the abstract successor `gaveUp`. -/
theorem chain1_gaveUp_mem_asucc {V : Ident} {s : State} (h : none ∈ asuccR V s) :
    AState.gaveUp ∈ asucc V (.run s) :=
  List.mem_map.mpr ⟨none, h, rfl⟩

/-- A proposed move is the abstract successor that runs the machine state the move describes. -/
theorem chain1_run_mem_asucc {V : Ident} {s : State} {m : Move} (h : some m ∈ asuccR V s) :
    AState.run (s.next m.eff m.ctl m.ctx m.kont) ∈ asucc V (.run s) :=
  List.mem_map.mpr ⟨some m, h, rfl⟩

/-- Giving up is absorbing: the abstract successor of `gaveUp` is `gaveUp`. -/
theorem chain1_gaveUp_mem_asucc_gaveUp (V : Ident) : AState.gaveUp ∈ asucc V .gaveUp :=
  List.Mem.head _

/-- Lock-step for one step of the reference semantics: among the reader's abstract successors of the state is
`gaveUp`, or the very state the step reaches. -/
theorem lock_step (V : Ident) {s s' : State} {l : Label} (h : Step V s l s') :
    AState.gaveUp ∈ asucc V (.run s) ∨ AState.run s' ∈ asucc V (.run s) := by
  obtain ⟨eff, ctl, ctx, k, hr, hs⟩ := h
  subst hs
  cases lock_rule V hr with
  | inl hn => exact Or.inl (chain1_gaveUp_mem_asucc hn)
  | inr hm => exact Or.inr (chain1_run_mem_asucc hm)

/-- Lock-step in relational form: an abstract state that covers `s` has an abstract successor that covers the
state a step from `s` reaches. -/
theorem lock_step_rel (V : Ident) {a : AState} {s s' : State} {l : Label} (hr : Rel a s) (h : Step V s l s') :
    ∃ a', a' ∈ asucc V a ∧ Rel a' s' := by
  cases hr with
  | inl hg =>
    subst hg
    exact ⟨.gaveUp, chain1_gaveUp_mem_asucc_gaveUp V, Or.inl rfl⟩
  | inr hrun =>
    subst hrun
    cases lock_step V h with
    | inl hm => exact ⟨.gaveUp, hm, Or.inl rfl⟩
    | inr hm => exact ⟨.run s', hm, Or.inr rfl⟩

/-! ### One unfolding of the exploration -/

/-- The exploration from `gaveUp` is `unknown`, whatever the fuel. -/
theorem chain1_explore_gaveUp (V : Ident) (n : Nat) : explore V n .gaveUp = .unknown := by
  cases n <;> rfl

/-- The exploration with no fuel is `unknown`. -/
theorem chain1_explore_zero (V : Ident) (a : AState) : explore V 0 a = .unknown := rfl

/-- The exploration from a running state with fuel: what the state says by itself, joined with the exploration
of every abstract successor on one unit less. -/
theorem chain1_explore_succ_run (V : Ident) (n : Nat) (s : State) :
    explore V (n + 1) (.run s) = (leaf s).join (joinAll ((asucc V (.run s)).map (explore V n))) := rfl

/-- One unfolding under a closed predicate that `unknown` fails: the fuel was not zero, the predicate holds of
what the state says by itself, and it holds of the exploration of every abstract successor on one unit less. -/
theorem chain1_explore_run_inv {Q : Summary → Prop} (hQ : Closed Q) (hU : ¬ Q .unknown) {V : Ident} {n : Nat}
    {s : State} (h : Q (explore V n (.run s))) :
    ∃ m, n = m + 1 ∧ Q (leaf s) ∧ ∀ a, a ∈ asucc V (.run s) → Q (explore V m a) := by
  cases n with
  | zero =>
    rw [chain1_explore_zero] at h
    exact absurd h hU
  | succ m =>
    rw [chain1_explore_succ_run] at h
    have hj := shared_join_joinAll_closed hQ h
    exact ⟨m, rfl, hj.1, fun a ha => hj.2 (explore V m a) (List.mem_map.mpr ⟨a, ha, rfl⟩)⟩

/-! ### I1, I2: the predicate travels along a run -/

/-- I1. A closed predicate that `unknown` fails, true of the exploration from `s`, is true of the exploration
from the state one step reaches, on one unit of fuel less. -/
theorem inv_step {Q : Summary → Prop} (hQ : Closed Q) (hU : ¬ Q .unknown) {V : Ident} {n : Nat} {s s' : State}
    {l : Label} (h : Q (explore V n (.run s))) (hs : Step V s l s') :
    ∃ m, n = m + 1 ∧ Q (explore V m (.run s')) := by
  obtain ⟨m, hn, _, hall⟩ := chain1_explore_run_inv hQ hU h
  cases lock_step V hs with
  | inl hg =>
    have hq := hall _ hg
    rw [chain1_explore_gaveUp] at hq
    exact absurd hq hU
  | inr hr => exact ⟨m, hn, hall _ hr⟩

/-- I2. The same along a run: the predicate is true of the exploration from the state the run reaches, on as
many units of fuel less as the run has steps. -/
theorem inv_trace {Q : Summary → Prop} (hQ : Closed Q) (hU : ¬ Q .unknown) {V : Ident} {n : Nat} {s t : State}
    {ls : List Label} (h : Q (explore V n (.run s))) (hs : Steps V s ls t) :
    ∃ m, n = m + ls.length ∧ Q (explore V m (.run t)) := by
  induction hs generalizing n with
  | refl => exact ⟨n, rfl, h⟩
  | cons hstep _ ih =>
    obtain ⟨m, hn, hq⟩ := inv_step hQ hU h hstep
    obtain ⟨m', hm, hq'⟩ := ih hq
    refine ⟨m', ?_, hq'⟩
    rw [hn, hm, List.length_cons]
    omega

/-! ### G1, G2: a give-up on the way makes the answer `unknown` -/

/-- G1. No closed predicate that `unknown` fails holds of the exploration from a state where the reader gives
up. -/
theorem give_up_unknown {Q : Summary → Prop} (hQ : Closed Q) (hU : ¬ Q .unknown) {V : Ident} {n : Nat} {s : State}
    (h : Q (explore V n (.run s))) (hg : none ∈ asuccR V s) : False := by
  obtain ⟨m, _, _, hall⟩ := chain1_explore_run_inv hQ hU h
  have hq := hall _ (chain1_gaveUp_mem_asucc hg)
  rw [chain1_explore_gaveUp] at hq
  exact hU hq

/-- G2. A program with a run that reaches a state where the reader gives up reads `unknown`, whatever the
fuel. -/
theorem reach_give_up {V : Ident} {fuel : Nat} {p : Program} {ls : List Label} {s : State}
    (hs : Steps V p.initial ls s) (hg : none ∈ asuccR V s) : resolve V fuel p = .unknown := by
  by_cases hu : explore V fuel (.run p.initial) = .unknown
  · simp [resolve, hu]
  · obtain ⟨m, _, hq⟩ := inv_trace (Q := fun x => x ≠ .unknown) shared_closed_ne_unknown (fun hne => hne rfl) hu hs
    exact (give_up_unknown (Q := fun x => x ≠ .unknown) shared_closed_ne_unknown (fun hne => hne rfl) hq hg).elim

/-! ### S9: outside the model -/

/-- S9. The reader gives up at a state outside the model. -/
theorem chain1_outside_gives_up (V : Ident) {s : State} (h : s.ctl = .outside) : none ∈ asuccR V s := by
  simp [asuccR, h]

/-! # CHAIN-2: origins, the allocation counter, and four inversions over one step

DESIGN-FINAL section 5, lemma table: H1 (`step_origin_inv`), H2 (`trace_origin`), H3 (`origin_keep` and the two
allocation-label facts), H4 (`step_nextId`, its run form, `alloc_ids_increase`), S5 (a use step ends at the use),
S6 (a computed store makes the reader give up), S7 (`callRet_mem_activeFns` and the recursive call), S8 (a
verifier allocation is a call of the verifier object). Every lemma is over `Step` or `Steps`; each rests on the
fact bundle over `Rule` (module `Facts`) and on the store accessor facts of the neutral layer. -/


/-! ## H1, H2: where a verifier origin comes from -/

/-- H1. A verifier origin after one step was there before the step, or the step is the verifier allocation of that
identity, which is the next identity of the state before. -/
theorem step_origin_inv {V : Ident} {s s' : State} {l : Label} {i : Id} (h : Step V s l s')
    (ho : s'.origin? i = some .verifier) :
    s.origin? i = some .verifier ∨ ∃ args, l = .verifierAlloc i args ∧ i = s.nextId := by
  obtain ⟨eff, ctl, ctx, k, hr, rfl⟩ := h
  rw [next_origin] at ho
  cases origin_applyEffect_inv s eff i .verifier ho with
  | inl h0 => exact Or.inl h0
  | inr h1 =>
    obtain ⟨o, he, hi⟩ := h1
    cases rule_alloc_eff hr he with
    | inl hv =>
      obtain ⟨_, args, hl⟩ := hv
      exact Or.inr ⟨args, by rw [hl, hi], hi⟩
    | inr hc =>
      obtain ⟨c, hcc, _⟩ := hc
      cases hcc

/-- H2. A verifier origin at the end of a run was there at its start, or the run splits at the step that is the
verifier allocation of that identity. -/
theorem trace_origin {V : Ident} {s t : State} {ls : List Label} {v : Id} (h : Steps V s ls t)
    (ho : t.origin? v = some .verifier) :
    s.origin? v = some .verifier ∨
      ∃ ls1 ls2 s1 s2 args, ls = ls1 ++ .verifierAlloc v args :: ls2 ∧ Steps V s ls1 s1 ∧
        Step V s1 (.verifierAlloc v args) s2 ∧ Steps V s2 ls2 t := by
  induction h with
  | refl => exact Or.inl ho
  | cons hs hr ih =>
    cases ih ho with
    | inl hm =>
      cases step_origin_inv hs hm with
      | inl h0 => exact Or.inl h0
      | inr h1 =>
        obtain ⟨args, hl, _⟩ := h1
        subst hl
        exact Or.inr ⟨[], _, _, _, args, rfl, Steps.refl, hs, hr⟩
    | inr hx =>
      obtain ⟨ls1, ls2, s1, s2, args, hls, h1, h2, h3⟩ := hx
      subst hls
      exact Or.inr ⟨_ :: ls1, ls2, s1, s2, args, rfl, Steps.cons hs h1, h2, h3⟩

/-- No identity of an initial state has a verifier origin. -/
theorem chain2_initial_no_verifier (p : Program) (v : Id) : p.initial.origin? v ≠ some .verifier :=
  ambient_no_verifier v

/-- H2 from an initial state: a verifier origin at the end of a run of a program comes from a verifier allocation
of that identity in the run. -/
theorem chain2_trace_origin_initial {V : Ident} {p : Program} {t : State} {ls : List Label} {v : Id}
    (h : Steps V p.initial ls t) (ho : t.origin? v = some .verifier) :
    ∃ ls1 ls2 s1 s2 args, ls = ls1 ++ .verifierAlloc v args :: ls2 ∧ Steps V p.initial ls1 s1 ∧
      Step V s1 (.verifierAlloc v args) s2 ∧ Steps V s2 ls2 t := by
  cases trace_origin h ho with
  | inl h0 => exact absurd h0 (chain2_initial_no_verifier p v)
  | inr hx => exact hx

/-! ## H3: an origin, once set, stays -/

/-- H3, one step. An identity that has an origin keeps it over a step. -/
theorem chain2_origin_keep_step {V : Ident} {s s' : State} {l : Label} {i : Id} {g : Origin}
    (h : Step V s l s') (ho : s.origin? i = some g) : s'.origin? i = some g := by
  obtain ⟨eff, ctl, ctx, k, _, rfl⟩ := h
  rw [next_origin]
  exact origin_applyEffect s eff i g ho

/-- H3. An identity that has an origin keeps it along a run. -/
theorem origin_keep {V : Ident} {s t : State} {ls : List Label} {i : Id} {g : Origin}
    (h : Steps V s ls t) (ho : s.origin? i = some g) : t.origin? i = some g := by
  induction h with
  | refl => exact ho
  | cons hs _ ih => exact ih (chain2_origin_keep_step hs ho)

/-- H3. A step labelled `alloc i c` leaves the identity `i` with the origin `other c`. -/
theorem chain2_alloc_origin {V : Ident} {s s' : State} {i : Id} {c : Cause} (h : Step V s (.alloc i c) s') :
    s'.origin? i = some (.other c) := by
  obtain ⟨eff, ctl, ctx, k, hr, rfl⟩ := h
  obtain ⟨o, og, he, hi⟩ := rule_alloc_label hr (rfl : (Label.alloc i c).allocId = some i)
  rw [next_origin]
  cases rule_alloc_eff hr he with
  | inl hv =>
    obtain ⟨_, args, hl⟩ := hv
    cases hl
  | inr hc =>
    obtain ⟨c', hog, hl⟩ := hc
    injection hl with _ h2
    subst he
    subst hog
    subst h2
    rw [hi]
    exact origin_alloc_new s o (.other c)

/-- H3. A step labelled `verifierAlloc i args` leaves the identity `i` with the verifier origin. -/
theorem chain2_verifierAlloc_origin {V : Ident} {s s' : State} {i : Id} {args : List Id}
    (h : Step V s (.verifierAlloc i args) s') : s'.origin? i = some .verifier := by
  obtain ⟨eff, ctl, ctx, k, hr, rfl⟩ := h
  obtain ⟨o, og, he, hi⟩ := rule_alloc_label hr (rfl : (Label.verifierAlloc i args).allocId = some i)
  rw [next_origin]
  cases rule_alloc_eff hr he with
  | inl hv =>
    obtain ⟨hog, _⟩ := hv
    subst he
    subst hog
    rw [hi]
    exact origin_alloc_new s o .verifier
  | inr hc =>
    obtain ⟨c', _, hl⟩ := hc
    cases hl

/-- H3 along a run: an `alloc i c` label anywhere in a run leaves `i` with the origin `other c` at its end. -/
theorem chain2_trace_alloc_origin {V : Ident} {s t : State} {ls : List Label} {i : Id} {c : Cause}
    (h : Steps V s ls t) (hm : Label.alloc i c ∈ ls) : t.origin? i = some (.other c) := by
  obtain ⟨ls1, ls2, hls⟩ := List.append_of_mem hm
  subst hls
  obtain ⟨m1, m2, _, hs, hr⟩ := shared_steps_split_at h
  exact origin_keep hr (chain2_alloc_origin hs)

/-- H3 along a run: a `verifierAlloc i args` label anywhere in a run leaves `i` with the verifier origin at its
end. -/
theorem chain2_trace_verifierAlloc_origin {V : Ident} {s t : State} {ls : List Label} {i : Id} {args : List Id}
    (h : Steps V s ls t) (hm : Label.verifierAlloc i args ∈ ls) : t.origin? i = some .verifier := by
  obtain ⟨ls1, ls2, hls⟩ := List.append_of_mem hm
  subst hls
  obtain ⟨m1, m2, _, hs, hr⟩ := shared_steps_split_at h
  exact origin_keep hr (chain2_verifierAlloc_origin hs)

/-! ## H4: the allocation counter -/

/-- H4. A step never lowers the allocation counter. -/
theorem step_nextId {V : Ident} {s s' : State} {l : Label} (h : Step V s l s') : s.nextId ≤ s'.nextId := by
  obtain ⟨eff, ctl, ctx, k, _, rfl⟩ := h
  rw [next_nextId]
  exact nextId_applyEffect_le s eff

/-- H4. A step whose label names an allocated identity allocated the next identity and advanced the counter by
one. -/
theorem chain2_step_nextId_alloc {V : Ident} {s s' : State} {l : Label} {i : Id} (h : Step V s l s')
    (hl : l.allocId = some i) : i = s.nextId ∧ s'.nextId = i + 1 := by
  obtain ⟨eff, ctl, ctx, k, hr, rfl⟩ := h
  obtain ⟨o, og, he, hi⟩ := rule_alloc_label hr hl
  subst he
  subst hi
  exact ⟨rfl, by rw [next_nextId, nextId_applyEffect_alloc]⟩

/-- H4 along a run. A run never lowers the allocation counter. -/
theorem chain2_steps_nextId {V : Ident} {s t : State} {ls : List Label} (h : Steps V s ls t) :
    s.nextId ≤ t.nextId := by
  induction h with
  | refl => exact Nat.le_refl _
  | cons hs _ ih => exact Nat.le_trans (step_nextId hs) ih

/-- H4. Of two allocation labels in one run, the earlier names the smaller identity. -/
theorem alloc_ids_increase {V : Ident} {s t : State} {ls1 ls2 ls3 : List Label} {l1 l2 : Label} {a b : Id}
    (h : Steps V s (ls1 ++ l1 :: (ls2 ++ l2 :: ls3)) t) (h1 : l1.allocId = some a) (h2 : l2.allocId = some b) :
    a < b := by
  obtain ⟨m1, m2, _, hs1, hr⟩ := shared_steps_split_at h
  obtain ⟨m3, m4, hmid, hs2, _⟩ := shared_steps_split_at hr
  obtain ⟨_, hm2⟩ := chain2_step_nextId_alloc hs1 h1
  obtain ⟨hb, _⟩ := chain2_step_nextId_alloc hs2 h2
  have hle : m2.nextId ≤ m3.nextId := chain2_steps_nextId hmid
  rw [hm2, ← hb] at hle
  exact Nat.lt_of_succ_le hle

/-- H4, the form the distinctness theorem reads: two allocation labels of one run name distinct identities. -/
theorem chain2_alloc_ids_ne {V : Ident} {s t : State} {ls1 ls2 ls3 : List Label} {l1 l2 : Label} {a b : Id}
    (h : Steps V s (ls1 ++ l1 :: (ls2 ++ l2 :: ls3)) t) (h1 : l1.allocId = some a) (h2 : l2.allocId = some b) :
    a ≠ b :=
  Nat.ne_of_lt (alloc_ids_increase h h1 h2)

/-! ## S5, S6, S8: inversions of one step by its label -/

/-- S5. A step labelled with a use ends at the use of that value. -/
theorem chain2_step_use {V : Ident} {s s' : State} {v : Id} (h : Step V s (.use v) s') : s'.ctl = .used v := by
  obtain ⟨eff, ctl, ctx, k, hr, rfl⟩ := h
  rw [next_ctl]
  exact rule_use hr rfl

/-- S6. A step labelled with a computed store starts from a state where the reader gives up. -/
theorem chain2_step_computed {V : Ident} {s s' : State} {ns : Id} (h : Step V s (.computedStore ns) s') :
    none ∈ asuccR V s := by
  obtain ⟨eff, ctl, ctx, k, hr, _⟩ := h
  exact rule_computed hr rfl

/-- S8. A step labelled with a verifier allocation starts from a call whose callee is the verifier object, on the
label's arguments, and the identity is the next one. -/
theorem chain2_step_verifier {V : Ident} {s s' : State} {i : Id} {args : List Id}
    (h : Step V s (.verifierAlloc i args) s') :
    ∃ fn kl, s.ctl = .call fn args kl ∧ s.obj? fn = some .verifierFn ∧ i = s.nextId := by
  obtain ⟨eff, ctl, ctx, k, hr, _⟩ := h
  exact rule_verifier hr rfl

/-- H2 with S8, from an initial state: a verifier origin at the end of a run of a program comes from a step of the
run that is a call of the verifier object and allocated that identity. -/
theorem chain2_verifier_origin_call {V : Ident} {p : Program} {t : State} {ls : List Label} {v : Id}
    (h : Steps V p.initial ls t) (ho : t.origin? v = some .verifier) :
    ∃ ls1 ls2 s1 s2 fn args kl,
      ls = ls1 ++ .verifierAlloc v args :: ls2 ∧ Steps V p.initial ls1 s1 ∧
      Step V s1 (.verifierAlloc v args) s2 ∧ Steps V s2 ls2 t ∧
      s1.ctl = .call fn args kl ∧ s1.obj? fn = some .verifierFn ∧ v = s1.nextId := by
  obtain ⟨ls1, ls2, s1, s2, args, hls, h1, hs, h2⟩ := chain2_trace_origin_initial h ho
  obtain ⟨fn, kl, hc, hf, hv⟩ := chain2_step_verifier hs
  exact ⟨ls1, ls2, s1, s2, fn, args, kl, hls, h1, hs, h2, hc, hf, hv⟩

/-! ## S7: a call to a function with an activation on the continuation -/

/-- S7. The function of a `callRet` frame of a continuation is one of its active functions. -/
theorem callRet_mem_activeFns {fn : Id} {saved : Ctx} {k : List Frame} (h : Frame.callRet fn saved ∈ k) :
    fn ∈ activeFns k := by
  induction k with
  | nil => cases h
  | cons f rest ih =>
    cases List.mem_cons.mp h with
    | inl hf =>
      subst hf
      simp [activeFns]
    | inr hr =>
      have hi : fn ∈ activeFns rest := ih hr
      cases f <;> simp [activeFns, hi]

/-- S7. At a call of a function whose `callRet` frame is in the continuation, the reader gives up. -/
theorem chain2_active_call_gives_up (V : Ident) {s : State} {fn : Id} {args : List Id} {kl : Bool}
    {ps : List Ident} {b : List Stmt} {e : Env} {saved : Ctx} (hc : s.ctl = .call fn args kl)
    (ho : s.obj? fn = some (.func ps b e)) (hk : Frame.callRet fn saved ∈ s.kont) : none ∈ asuccR V s := by
  have ha : fn ∈ activeFns s.kont := callRet_mem_activeFns hk
  simp [asuccR, hc, asuccCall, ho, ha, orGiveUp]

/-! # CHAIN-3: cells (C1) and dictionary slots (D1)

What a cell holds and what a key of a namespace dictionary reads, across one step and along a run of the
reference semantics (DESIGN-FINAL section 5, rows C1 and D1). Every lemma is stated for an arbitrary state: no
reachability hypothesis. The step lemmas rest on the fact bundle over `Rule` (module `Facts`) and on the store
accessor facts (module `Shared`); the run lemmas are inductions on `Steps`. The two trace forms,
`cell_read_last_write` and `slot_read_last_store`, say that a read returns the last value stored. -/


/-! ## C1: cells, one step -/

/-- C1. A step whose label is not a write of the cell keeps the cell's content. -/
theorem chain3_cell_keep {V : Ident} {s s' : State} {l : Label} {c : CellId} {x : Option Id}
    (h : Step V s l s') (hl : ∀ w, l ≠ .cellWrite c w) (hc : s.cell? c = some x) :
    s'.cell? c = some x := by
  obtain ⟨eff, ctl, ctx, k, hr, rfl⟩ := h
  rw [shared_next_cell]
  exact shared_cell_applyEffect_keep s eff c x (fun v he => hl v (rule_cell_eff hr he).1) hc

/-- C1. A step labelled as a write of a cell leaves the value written in that cell. -/
theorem chain3_cell_write {V : Ident} {s s' : State} {c : CellId} {w : Id}
    (h : Step V s (.cellWrite c w) s') : s'.cell? c = some (some w) := by
  obtain ⟨eff, ctl, ctx, k, hr, rfl⟩ := h
  have he : eff = .setCell c w := rule_cell_write hr rfl
  subst he
  rw [shared_next_cell]
  exact shared_cell_applyEffect_setCell_same s c w (rule_cell_eff hr rfl).2

/-- C1. A step labelled as a read of a cell saw that value in the cell. -/
theorem chain3_cell_read {V : Ident} {s s' : State} {c : CellId} {v : Id}
    (h : Step V s (.cellRead c v) s') : s.cell? c = some (some v) := by
  obtain ⟨_, _, _, _, hr, _⟩ := h
  exact rule_cell_read hr rfl

/-- A step labelled as a write of a cell is taken from a state where the cell exists. -/
theorem chain3_cell_write_exists {V : Ident} {s s' : State} {c : CellId} {w : Id}
    (h : Step V s (.cellWrite c w) s') : c < s.cells.length := by
  obtain ⟨_, _, _, _, hr, _⟩ := h
  exact (rule_cell_eff hr (rule_cell_write hr rfl)).2

/-! ## C1: cells, along a run -/

/-- C1 along a run: a run with no write of the cell keeps the cell's content. -/
theorem chain3_cells_keep {V : Ident} {s t : State} {ls : List Label} {c : CellId} {x : Option Id}
    (h : Steps V s ls t) (hno : ∀ w, Label.cellWrite c w ∉ ls) (hc : s.cell? c = some x) :
    t.cell? c = some x := by
  induction h with
  | refl => exact hc
  | cons hs _ ih =>
    exact ih (fun w hm => hno w (List.mem_cons_of_mem _ hm))
      (chain3_cell_keep hs (fun w hl => hno w (List.mem_cons.mpr (Or.inl hl.symm))) hc)

/-- C1, a read after a run: when a run ends with a write of a cell followed by labels that hold no write of that
cell, a read of the cell from the state reached returns the value written. -/
theorem chain3_cell_read_after_write {V : Ident} {s0 s s' : State} {ls1 ls2 : List Label} {c : CellId}
    {w v : Id} (h : Steps V s0 (ls1 ++ .cellWrite c w :: ls2) s) (hs : Step V s (.cellRead c v) s')
    (hno : ∀ w', Label.cellWrite c w' ∉ ls2) : v = w := by
  obtain ⟨_, m2, _, hw, h2⟩ := shared_steps_split_at h
  have hc : s.cell? c = some (some w) := chain3_cells_keep h2 hno (chain3_cell_write hw)
  have hc' : s.cell? c = some (some v) := chain3_cell_read hs
  rw [hc] at hc'
  exact (Option.some.inj (Option.some.inj hc')).symm

/-- C1, trace form. In a run, a read of a cell that follows a write of it, with no write of that cell between
the two, returns the value written. -/
theorem cell_read_last_write {V : Ident} {s t : State} {ls1 ls2 ls3 : List Label} {c : CellId} {w v : Id}
    (h : Steps V s (ls1 ++ .cellWrite c w :: (ls2 ++ .cellRead c v :: ls3)) t)
    (hno : ∀ w', Label.cellWrite c w' ∉ ls2) : v = w := by
  rw [← List.cons_append, ← List.append_assoc] at h
  obtain ⟨_, _, h1, hrd, _⟩ := shared_steps_split_at h
  exact chain3_cell_read_after_write h1 hrd hno

/-! ## D1: dictionary slots, one step -/

/-- D1. A step whose label is neither a store to that slot nor a computed store onto that namespace keeps the
namespace a dictionary, and keeps what the key reads in it. -/
theorem chain3_slot_keep {V : Ident} {s s' : State} {l : Label} {ns : Id} {a : String}
    {es : List (String × Id)} (h : Step V s l s') (hd : dictOf (s.obj? ns) = some es)
    (hl : ∀ w, l ≠ .slotStore ns a w) (hcs : l ≠ .computedStore ns) :
    ∃ es', dictOf (s'.obj? ns) = some es' ∧ es'.lookup a = es.lookup a := by
  obtain ⟨eff, ctl, ctx, k, hr, rfl⟩ := h
  rw [shared_next_obj]
  by_cases he : ∃ es1, eff = .setDict ns es1
  · obtain ⟨es1, rfl⟩ := he
    obtain ⟨es0, key, w, hd0, hes, hlab⟩ := rule_dict_eff hr rfl
    rw [hd] at hd0
    have h0 : es0 = es := (Option.some.inj hd0).symm
    rw [h0] at hes
    refine ⟨es1, shared_dictOf_applyEffect_setDict_same s ns es1 es hd, ?_⟩
    cases hlab with
    | inl hst =>
      have hk : a ≠ key := fun hak => hl w (by rw [hak]; exact hst)
      rw [hes]
      exact assocPut_lookup_other es key a w hk
    | inr hc => exact absurd hc hcs
  · exact ⟨es, shared_dictOf_applyEffect_keep s eff ns es (fun es' h' => he ⟨es', h'⟩) hd, rfl⟩

/-- A step labelled as a store to a slot is taken from a state where the namespace is a dictionary. -/
theorem chain3_slot_store_dict {V : Ident} {s s' : State} {ns : Id} {a : String} {w : Id}
    (h : Step V s (.slotStore ns a w) s') : ∃ es, dictOf (s.obj? ns) = some es := by
  obtain ⟨_, _, _, _, hr, _⟩ := h
  obtain ⟨es0, hd0, _⟩ := rule_dict_store hr rfl
  exact ⟨es0, hd0⟩

/-- D1. A step labelled as a store to a slot leaves the namespace's entries with that key put. -/
theorem chain3_slot_store_entries {V : Ident} {s s' : State} {ns : Id} {a : String} {w : Id}
    {es : List (String × Id)} (h : Step V s (.slotStore ns a w) s') (hd : dictOf (s.obj? ns) = some es) :
    dictOf (s'.obj? ns) = some (assocPut es a w) := by
  obtain ⟨eff, ctl, ctx, k, hr, rfl⟩ := h
  obtain ⟨es0, hd0, he⟩ := rule_dict_store hr rfl
  subst he
  rw [hd] at hd0
  rw [shared_next_obj, ← Option.some.inj hd0]
  exact shared_dictOf_applyEffect_setDict_same s ns (assocPut es a w) es hd

/-- D1. A step labelled as a store to a slot sets what the key reads to the value stored. -/
theorem chain3_slot_store {V : Ident} {s s' : State} {ns : Id} {a : String} {w : Id}
    (h : Step V s (.slotStore ns a w) s') :
    ∃ es', dictOf (s'.obj? ns) = some es' ∧ es'.lookup a = some w := by
  obtain ⟨es0, hd0⟩ := chain3_slot_store_dict h
  exact ⟨assocPut es0 a w, chain3_slot_store_entries h hd0, assocPut_lookup_self es0 a w⟩

/-- D1. A step labelled as a direct read of a slot saw that value under the key in the namespace. -/
theorem chain3_slot_read {V : Ident} {s s' : State} {ns : Id} {a : String} {v : Id}
    (h : Step V s (.nsRead ns a v []) s') :
    ∃ es, dictOf (s.obj? ns) = some es ∧ es.lookup a = some v := by
  obtain ⟨_, _, _, _, hr, _⟩ := h
  exact rule_dict_read hr rfl

/-- D1. The same, for the entries the namespace is known to hold. -/
theorem chain3_slot_read_entries {V : Ident} {s s' : State} {ns : Id} {a : String} {v : Id}
    {es : List (String × Id)} (h : Step V s (.nsRead ns a v []) s') (hd : dictOf (s.obj? ns) = some es) :
    es.lookup a = some v := by
  obtain ⟨es0, hd0, hl0⟩ := chain3_slot_read h
  rw [hd] at hd0
  rw [Option.some.inj hd0]
  exact hl0

/-! ## D1: dictionary slots, along a run -/

/-- D1 along a run: a run with no store to that slot and no computed store onto that namespace keeps the
namespace a dictionary, and keeps what the key reads in it. -/
theorem chain3_slots_keep {V : Ident} {s t : State} {ls : List Label} {ns : Id} {a : String}
    {es : List (String × Id)} (h : Steps V s ls t) (hd : dictOf (s.obj? ns) = some es)
    (hno : ∀ w, Label.slotStore ns a w ∉ ls) (hnc : Label.computedStore ns ∉ ls) :
    ∃ es', dictOf (t.obj? ns) = some es' ∧ es'.lookup a = es.lookup a := by
  induction h generalizing es with
  | refl => exact ⟨es, hd, rfl⟩
  | cons hs _ ih =>
    obtain ⟨es1, hd1, hl1⟩ := chain3_slot_keep hs hd
      (fun w hl => hno w (List.mem_cons.mpr (Or.inl hl.symm)))
      (fun hl => hnc (List.mem_cons.mpr (Or.inl hl.symm)))
    obtain ⟨es2, hd2, hl2⟩ := ih hd1 (fun w hm => hno w (List.mem_cons_of_mem _ hm))
      (fun hm => hnc (List.mem_cons_of_mem _ hm))
    exact ⟨es2, hd2, hl2.trans hl1⟩

/-- D1, a read after a run: when a run ends with a store to a slot followed by labels that hold no store to that
slot and no computed store onto its namespace, a direct read of the slot from the state reached returns the
value stored. -/
theorem chain3_slot_read_after_store {V : Ident} {s0 s s' : State} {ls1 ls2 : List Label} {ns : Id}
    {a : String} {w v : Id} (h : Steps V s0 (ls1 ++ .slotStore ns a w :: ls2) s)
    (hs : Step V s (.nsRead ns a v []) s') (hno : ∀ w', Label.slotStore ns a w' ∉ ls2)
    (hnc : Label.computedStore ns ∉ ls2) : v = w := by
  obtain ⟨_, m2, _, hw, h2⟩ := shared_steps_split_at h
  obtain ⟨es2, hd2, hl2⟩ := chain3_slot_store hw
  obtain ⟨es3, hd3, hl3⟩ := chain3_slots_keep h2 hd2 hno hnc
  have hrd : es3.lookup a = some v := chain3_slot_read_entries hs hd3
  rw [hl3, hl2] at hrd
  exact (Option.some.inj hrd).symm

/-- D1, trace form. In a run, a direct read of a slot that follows a store to it, with no store to that slot and
no computed store onto its namespace between the two, returns the value stored: the value a read returns is the
last one stored. -/
theorem slot_read_last_store {V : Ident} {s t : State} {ls1 ls2 ls3 : List Label} {ns : Id} {a : String}
    {w v : Id} (h : Steps V s (ls1 ++ .slotStore ns a w :: (ls2 ++ .nsRead ns a v [] :: ls3)) t)
    (hno : ∀ w', Label.slotStore ns a w' ∉ ls2) (hnc : Label.computedStore ns ∉ ls2) : v = w := by
  rw [← List.cons_append, ← List.append_assoc] at h
  obtain ⟨_, _, h1, hrd, _⟩ := shared_steps_split_at h
  exact chain3_slot_read_after_store h1 hrd hno hnc

/-! # THM-1: distinct verifier identities, and the soundness of a static credit

DESIGN-FINAL section 6, theorems 2 and 1, in that order (the easier first).

* `fresh_identity_distinct`: two verifier allocations of one run of a program name distinct identities, whatever
  their arguments. It is H4 (`chain2_alloc_ids_ne`) read at two `verifierAlloc` labels.
* `resolve_sound`: when the reader answers `credit`, no run of the program reaches a state outside the model, and
  every run that reaches the use of a value splits at a step that is a call of the verifier object and allocated
  the used identity.

The proof of `resolve_sound` follows the design's sketch. The predicate "`credit` or `noUse`" holds of the
exploration from the initial state; I2 (`inv_trace`) carries it to every state a run reaches. At a state outside
the model the reader gives up (S9), which G1 refutes. At a use, one unfolding of the exploration says the state by
itself reads `credit`, so the used identity has a verifier origin; H2 with S8 from an initial state
(`chain2_verifier_origin_call`) gives the split and the call. -/


/-! ## What a credit answer says of the exploration -/

/-- The reader answers `credit` only when the exploration from the initial state is `credit`. -/
theorem thm1_resolve_credit_explore {V : Ident} {fuel : Nat} {p : Program} (h : resolve V fuel p = .credit) :
    explore V fuel (.run p.initial) = .credit := by
  unfold resolve at h
  generalize explore V fuel (.run p.initial) = x at h
  cases x with
  | noUse => cases h
  | credit => rfl
  | noCredit => cases h
  | unknown => cases h

/-- `unknown` is neither `credit` nor `noUse`. -/
theorem thm1_credit_not_unknown : ¬ (Summary.unknown = Summary.credit ∨ Summary.unknown = Summary.noUse) := by
  intro h
  cases h with
  | inl h1 => cases h1
  | inr h2 => cases h2

/-- Under a credit answer, the exploration from every state a run of the program reaches is `credit` or `noUse`,
on some amount of fuel. -/
theorem thm1_credit_trace {V : Ident} {fuel : Nat} {p : Program} (h : resolve V fuel p = .credit)
    {ls : List Label} {t : State} (hs : Steps V p.initial ls t) :
    ∃ m, explore V m (.run t) = .credit ∨ explore V m (.run t) = .noUse := by
  obtain ⟨m, _, hq⟩ :=
    inv_trace (Q := fun x => x = .credit ∨ x = .noUse) shared_closed_credit thm1_credit_not_unknown
      (Or.inl (thm1_resolve_credit_explore h)) hs
  exact ⟨m, hq⟩

/-- A state at the use of a value that by itself reads `credit` or `noUse` holds a verifier origin for that
value. -/
theorem thm1_leaf_used_origin {t : State} {v : Id} (hc : t.ctl = .used v)
    (hl : leaf t = .credit ∨ leaf t = .noUse) : t.origin? v = some .verifier := by
  by_cases ho : t.origin? v = some .verifier
  · exact ho
  · simp [leaf, hc, ho] at hl

/-- Under a credit answer, a run of the program that reaches the use of a value ends in a state where that value
has a verifier origin. -/
theorem thm1_credit_used_origin {V : Ident} {fuel : Nat} {p : Program} (h : resolve V fuel p = .credit)
    {ls : List Label} {t : State} {v : Id} (hs : Steps V p.initial ls t) (hc : t.ctl = .used v) :
    t.origin? v = some .verifier := by
  obtain ⟨m, hq⟩ := thm1_credit_trace h hs
  obtain ⟨_, _, hleaf, _⟩ :=
    chain1_explore_run_inv (Q := fun x => x = .credit ∨ x = .noUse) shared_closed_credit thm1_credit_not_unknown hq
  exact thm1_leaf_used_origin hc hleaf

/-- Under a credit answer, the reader gives up at no state a run of the program reaches. -/
theorem thm1_credit_no_give_up {V : Ident} {fuel : Nat} {p : Program} (h : resolve V fuel p = .credit)
    {ls : List Label} {t : State} (hs : Steps V p.initial ls t) : none ∉ asuccR V t := by
  intro hg
  obtain ⟨m, hq⟩ := thm1_credit_trace h hs
  exact give_up_unknown (Q := fun x => x = .credit ∨ x = .noUse) shared_closed_credit thm1_credit_not_unknown hq hg

/-! ## Theorem 2: two verifier allocations have distinct identities -/

/-- 2. Two verifier allocations of one execution have distinct identities, whatever their arguments. -/
theorem fresh_identity_distinct (V : Ident) (p : Program) (ls1 ls2 ls3 : List Label) (a b : Id)
    (argsA argsB : List Id) (t : State)
    (h : Steps V p.initial (ls1 ++ .verifierAlloc a argsA :: (ls2 ++ .verifierAlloc b argsB :: ls3)) t) :
    a ≠ b :=
  chain2_alloc_ids_ne h (rfl : (Label.verifierAlloc a argsA).allocId = some a)
    (rfl : (Label.verifierAlloc b argsB).allocId = some b)

/-! ## Theorem 1: a static credit is sound -/

/-- 1. Every static credit is realised in every execution by a verifier-call step that allocated the used
identity; and no execution of a credited program reaches a state the model gives no meaning. -/
theorem resolve_sound (V : Ident) (fuel : Nat) (p : Program) (h : resolve V fuel p = .credit) :
    (∀ ls t, Steps V p.initial ls t → t.ctl ≠ .outside) ∧
    (∀ ls t v, Steps V p.initial ls t → t.ctl = .used v →
      ∃ ls1 ls2 s1 s2 fn args kl,
        ls = ls1 ++ .verifierAlloc v args :: ls2 ∧ Steps V p.initial ls1 s1 ∧
        Step V s1 (.verifierAlloc v args) s2 ∧ Steps V s2 ls2 t ∧
        s1.ctl = .call fn args kl ∧ s1.obj? fn = some .verifierFn ∧ v = s1.nextId) := by
  constructor
  · intro ls t hs hout
    exact thm1_credit_no_give_up h hs (chain1_outside_gives_up V hout)
  · intro ls t v hs hc
    exact chain2_verifier_origin_call hs (thm1_credit_used_origin h hs hc)

/-! # THM-2: a computed store reads unknown, and what a credit can never rest on

DESIGN-FINAL section 6, theorems 4 and 5, in that order (the easier first).

* `namespace_store_unknown`: a run that makes a computed-key store onto a namespace reads `unknown`. The run
  splits at the store (T1); the reader gives up at the state the store starts from (S6); a give-up on the way
  makes the answer `unknown` (G2). The read hypothesis is unused, as the design says: it is kept so that a
  per-object refinement proves the same statement.
* `compare_never_credits`, five conjuncts:
  1. the used identity was allocated by a comparison: the answer is not `credit`;
  2. the used identity was allocated under any non-verifier cause: the answer is not `credit`;
  3. a verifier allocation is a call whose callee is the verifier object, on the label's arguments;
  4. a returned value with the activation's frame on top is handed to the caller unchanged, with no store
     change;
  5. a call of a function with an activation on the continuation reads `unknown`.

Conjuncts 1 and 2 put two origins on one identity: a credit answer gives the used identity a verifier origin
(`thm1_credit_used_origin`), and the allocation label gives it the origin of its cause, kept to the end of the
run (H3, `chain2_trace_alloc_origin`). Conjunct 3 is S8. Conjunct 4 is an inversion on the rule relation at the
control `returning`: seven groups start from another control, and of the three one-step rules only the return
starts from this one. Conjunct 5 is S7 and G2. -/


/-! ## Conjuncts 1 and 2: an identity allocated under a non-verifier cause is never credited -/

/-- An identity has one origin: the verifier origin and the origin of a non-verifier cause exclude each
other. -/
theorem thm2_origin_clash {t : State} {v : Id} {cause : Cause} (h1 : t.origin? v = some .verifier)
    (h2 : t.origin? v = some (.other cause)) : False := by
  rw [h1] at h2
  cases h2

/-- A run of a program that reaches the use of an identity allocated under a non-verifier cause does not read
`credit`. -/
theorem thm2_alloc_use_not_credit {V : Ident} {fuel : Nat} {p : Program} {ls : List Label} {t : State} {v : Id}
    {cause : Cause} (hs : Steps V p.initial ls t) (hc : t.ctl = .used v) (hm : Label.alloc v cause ∈ ls) :
    resolve V fuel p ≠ .credit := by
  intro hres
  exact thm2_origin_clash (thm1_credit_used_origin hres hs hc) (chain2_trace_alloc_origin hs hm)

/-! ## Conjunct 4: the one step from a returned value with the activation's frame on top -/

/-- The one-step rules at the control `returning`: only the return applies, and it names no store change, the
returned value as the next control, and the continuation under the activation's frame. -/
theorem thm2_misc_returning {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k' : List Frame}
    {v : Id} {fn : Id} {saved : Ctx} {k : List Frame} (h : RuleMisc s l eff ctl ctx k')
    (hc : s.ctl = .returning v) (hk : s.kont = .callRet fn saved :: k) :
    l = .tau ∧ eff = .none ∧ ctl = .ret v ∧ k' = k := by
  cases h with
  | mBind hc' =>
    rw [hc] at hc'
    cases hc'
  | mInst hc' =>
    rw [hc] at hc'
    cases hc'
  | mReturn hc' hk' =>
    rw [hc] at hc'
    rw [hk] at hk'
    cases hc'
    cases hk'
    exact ⟨rfl, rfl, rfl, rfl⟩

/-- Every rule at the control `returning` with the activation's frame on top: no label, no store change, the
returned value as the next control, and the continuation under the frame. -/
theorem thm2_rule_returning {V : Ident} {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx}
    {k' : List Frame} {v : Id} {fn : Id} {saved : Ctx} {k : List Frame} (h : Rule V s l eff ctl ctx k')
    (hc : s.ctl = .returning v) (hk : s.kont = .callRet fn saved :: k) :
    l = .tau ∧ eff = .none ∧ ctl = .ret v ∧ k' = k := by
  cases h with
  | eval h =>
    obtain ⟨_, he⟩ := eval_source h
    rw [hc] at he
    cases he
  | retA h =>
    obtain ⟨_, _, _, he, _⟩ := retA_source h
    rw [hc] at he
    cases he
  | retB h =>
    obtain ⟨_, _, _, he, _⟩ := retB_source h
    rw [hc] at he
    cases he
  | retS h =>
    obtain ⟨_, _, _, he, _⟩ := retS_source h
    rw [hc] at he
    cases he
  | exec h =>
    obtain ⟨_, he⟩ := exec_source h
    rw [hc] at he
    cases he
  | assign h =>
    obtain ⟨_, _, _, he⟩ := assign_source h
    rw [hc] at he
    cases he
  | call h =>
    obtain ⟨_, _, _, he⟩ := call_source h
    rw [hc] at he
    cases he
  | misc h => exact thm2_misc_returning h hc hk

/-- One step from a returned value with the activation's frame on top: it is unlabelled, it hands the value to
the caller, it leaves the heap as it was, and the continuation is the one under the frame. -/
theorem thm2_step_returning {V : Ident} {s s' : State} {l : Label} {v : Id} {fn : Id} {saved : Ctx}
    {k : List Frame} (h : Step V s l s') (hc : s.ctl = .returning v) (hk : s.kont = .callRet fn saved :: k) :
    l = .tau ∧ s'.ctl = .ret v ∧ s'.heap = s.heap ∧ s'.kont = k := by
  obtain ⟨eff, ctl, ctx, k', hr, rfl⟩ := h
  obtain ⟨hl, he, hctl, hk'⟩ := thm2_rule_returning hr hc hk
  subst hl
  subst he
  subst hctl
  subst hk'
  exact ⟨rfl, rfl, rfl, rfl⟩

/-! ## Theorem 4: a computed store onto a namespace reads unknown -/

/-- 4. After a computed-key store onto a namespace, a program in which a read from that namespace follows
reads unknown. -/
theorem namespace_store_unknown (V : Ident) (fuel : Nat) (p : Program) (ls1 ls2 : List Label) (ns : Id)
    (rd : Label) (t : State)
    (h : Steps V p.initial (ls1 ++ .computedStore ns :: (ls2 ++ [rd])) t)
    (_hread : (∃ k v m, rd = .nsRead ns k v m) ∨ (∃ n k v m, rd = .nsRead n k v m ∧ ns ∈ m) ∨
              (∃ m k, rd = .nsMiss m k ∧ ns ∈ m)) :
    resolve V fuel p = .unknown := by
  obtain ⟨m1, _, h1, hs, _⟩ := shared_steps_split_at h
  exact reach_give_up h1 (chain2_step_computed hs)

/-! ## Theorem 5: what a credit never rests on -/

/-- 5. No Compare result is credited; no result of a call that is neither the verifier's nor read through a
module-defined function is credited; a module-defined call hands over its returned value; a recursive call
reads unknown. -/
theorem compare_never_credits (V : Ident) (fuel : Nat) (p : Program) :
    (∀ ls t v, Steps V p.initial ls t → t.ctl = .used v → Label.alloc v .compare ∈ ls →
      resolve V fuel p ≠ .credit) ∧
    (∀ ls t v cause, Steps V p.initial ls t → t.ctl = .used v → Label.alloc v cause ∈ ls →
      resolve V fuel p ≠ .credit) ∧
    (∀ s s' i args, Step V s (.verifierAlloc i args) s' →
      ∃ fn kl, s.ctl = .call fn args kl ∧ s.obj? fn = some .verifierFn ∧ i = s.nextId) ∧
    (∀ s s' l v fn saved k, Step V s l s' → s.ctl = .returning v → s.kont = .callRet fn saved :: k →
      l = .tau ∧ s'.ctl = .ret v ∧ s'.heap = s.heap ∧ s'.kont = k) ∧
    (∀ ls s fn args kl ps b e saved, Steps V p.initial ls s → s.ctl = .call fn args kl →
      s.obj? fn = some (.func ps b e) → Frame.callRet fn saved ∈ s.kont →
      resolve V fuel p = .unknown) := by
  refine ⟨?_, ?_, ?_, ?_, ?_⟩
  · intro ls t v hs hc hm
    exact thm2_alloc_use_not_credit hs hc hm
  · intro ls t v cause hs hc hm
    exact thm2_alloc_use_not_credit hs hc hm
  · intro s s' i args hs
    exact chain2_step_verifier hs
  · intro s s' l v fn saved k hs hc hk
    exact thm2_step_returning hs hc hk
  · intro ls s fn args kl ps b e saved hs hc ho hk
    exact reach_give_up hs (chain2_active_call_gives_up V hc ho hk)

/-! # THM-3: a rebinding removes credit, and a `nonlocal` name store writes the enclosing cell

DESIGN-FINAL section 6, theorem 3 (`rebind_removes_credit`), two conjuncts.

* The any-position trace form. In a run of a program, a read of a cell that follows a write of it, with no write
  of that cell between the two, returns the value written (C1, `cell_read_last_write`). When the run then reaches
  the use of that value, and no step of the run is a verifier allocation of the value written, the reader does not
  answer `credit`: a `credit` answer would put a verifier allocation of the used identity in the run
  (`resolve_sound`, second conjunct), against the hypothesis.
* The Nonlocal write rule. A name store in a function block, to a name the body declares `nonlocal` and that is
  not a parameter, finds no cell in the activation's own scope (N1, `nonlocal_not_local`), so the chain of scopes
  gives the enclosing cell; with that cell in the store, `cellTarget` names it, the one rule that applies is
  A-NAME-FN (`assignNameFn`), the step is labelled as that cell write and leaves the value in the cell (C1,
  `chain3_cell_write`).

Every lemma is stated for an arbitrary state: no reachability hypothesis. -/


/-! ## The Nonlocal rule: which cell the store names -/

/-- A name the body declares `nonlocal`, and that is not a parameter, is looked up past the activation's own
scope: its cell in the chain is its cell in the enclosing chain. -/
theorem thm3_nonlocal_chainCell {x : Ident} {ps : List Ident} {body : List Stmt} {base : Nat} {outer : Env}
    (hx : x ∈ nonlocalsList body) (hp : ps.contains x = false) :
    chainCell (mkScope (fnLocals ps body) base :: outer) x = chainCell outer x := by
  have hn : (mkScope (fnLocals ps body) base).lookup x = none := nonlocal_not_local hx hp
  rw [chainCell, hn]

/-- A cell of the chain that the cell store holds is the cell a name store writes. -/
theorem thm3_cellTarget_of_chainCell {s : State} {env : Env} {x : Ident} {c : CellId}
    (hch : chainCell env x = some c) (hlt : c < s.cells.length) : cellTarget s env x = some c := by
  have hd : decide (c < s.cells.length) = true := decide_eq_true hlt
  rw [cellTarget, hch]
  simp only [hd]

/-- The cell a name store writes, for a `nonlocal` name in a function block whose enclosing chain holds the
name's cell. -/
theorem thm3_nonlocal_cellTarget {s : State} {x : Ident} {ps : List Ident} {body : List Stmt} {base : Nat}
    {outer : Env} {c : CellId}
    (hctx : s.ctx = { kind := .function, env := mkScope (fnLocals ps body) base :: outer })
    (hx : x ∈ nonlocalsList body) (hp : ps.contains x = false) (hch : chainCell outer x = some c)
    (hlt : c < s.cells.length) : cellTarget s s.ctx.env x = some c := by
  rw [hctx]
  exact thm3_cellTarget_of_chainCell ((thm3_nonlocal_chainCell hx hp).trans hch) hlt

/-! ## The Nonlocal rule: inversion at an assignment control -/

/-- Source-indexed inversion: a rule that holds of a state at an assignment control is an assignment rule. -/
theorem thm3_rule_at_assign {V : Ident} {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx}
    {k : List Frame} {v : Id} {ts : List Target} {rest : List Stmt}
    (h : Rule V s l eff ctl ctx k) (hc : s.ctl = .assign v ts rest) : RuleAssign s l eff ctl ctx k := by
  cases h with
  | eval h =>
    obtain ⟨_, he⟩ := eval_source h
    rw [hc] at he
    cases he
  | retA h =>
    obtain ⟨_, _, _, he, _⟩ := retA_source h
    rw [hc] at he
    cases he
  | retB h =>
    obtain ⟨_, _, _, he, _⟩ := retB_source h
    rw [hc] at he
    cases he
  | retS h =>
    obtain ⟨_, _, _, he, _⟩ := retS_source h
    rw [hc] at he
    cases he
  | exec h =>
    obtain ⟨_, he⟩ := exec_source h
    rw [hc] at he
    cases he
  | assign h => exact h
  | call h =>
    obtain ⟨_, _, _, he⟩ := call_source h
    rw [hc] at he
    cases he
  | misc h =>
    cases misc_source h with
    | inl h1 =>
      obtain ⟨_, _, he⟩ := h1
      rw [hc] at he
      cases he
    | inr h2 =>
      cases h2 with
      | inl h3 =>
        obtain ⟨_, _, he⟩ := h3
        rw [hc] at he
        cases he
      | inr h4 =>
        obtain ⟨_, he⟩ := h4
        rw [hc] at he
        cases he

/-- Inversion on `RuleAssign` at a name target in a function block whose name has a cell to write: the rule is
A-NAME-FN, and its label is the write of that cell with the value stored. A-NAME-FN-OUT contradicts
`cellTarget`; every other rule has another control or another block kind. -/
theorem thm3_assign_name_fn_label {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx}
    {k : List Frame} {v : Id} {x : Ident} {ts : List Target} {rest : List Stmt} {c : CellId}
    (h : RuleAssign s l eff ctl ctx k) (hc : s.ctl = .assign v (.name x :: ts) rest)
    (hk : s.ctx.kind = .function) (ht : cellTarget s s.ctx.env x = some c) : l = .cellWrite c v := by
  cases h with
  | assignDone hc' =>
    rw [hc] at hc'
    cases hc'
  | assignNameModule _ h1 =>
    rw [hk] at h1
    cases h1
  | assignNameFn hc' _ h2 =>
    rw [hc] at hc'
    cases hc'
    rw [ht] at h2
    cases h2
    rfl
  | assignNameFnOut hc' _ h2 =>
    rw [hc] at hc'
    cases hc'
    rw [ht] at h2
    cases h2
  | assignNameClass _ h1 _ _ =>
    rw [hk] at h1
    cases h1
  | assignNameClassNl _ h1 _ _ =>
    rw [hk] at h1
    cases h1
  | assignNameClassNlOut _ h1 _ _ =>
    rw [hk] at h1
    cases h1
  | assignAttr hc' =>
    rw [hc] at hc'
    cases hc'
  | assignSub hc' =>
    rw [hc] at hc'
    cases hc'

/-- The Nonlocal write rule, as a lemma of its own: a step from a name store in a function block, to a name the
body declares `nonlocal` and that is not a parameter, whose enclosing chain holds the name's cell and whose cell
the store holds, is labelled as the write of that cell and leaves the value stored in it. -/
theorem thm3_nonlocal_write {V : Ident} {s s' : State} {l : Label} {v : Id} {x : Ident} {ts : List Target}
    {rest : List Stmt} {ps : List Ident} {body : List Stmt} {base : Nat} {outer : Env} {c : CellId}
    (h : Step V s l s') (hc : s.ctl = .assign v (.name x :: ts) rest)
    (hctx : s.ctx = { kind := .function, env := mkScope (fnLocals ps body) base :: outer })
    (hx : x ∈ nonlocalsList body) (hp : ps.contains x = false) (hch : chainCell outer x = some c)
    (hlt : c < s.cells.length) : l = .cellWrite c v ∧ s'.cell? c = some (some v) := by
  have ht : cellTarget s s.ctx.env x = some c := thm3_nonlocal_cellTarget hctx hx hp hch hlt
  have hk : s.ctx.kind = .function := by rw [hctx]
  have hl : l = .cellWrite c v := by
    obtain ⟨_, _, _, _, hr, _⟩ := h
    exact thm3_assign_name_fn_label (thm3_rule_at_assign hr hc) hc hk ht
  subst hl
  exact ⟨rfl, chain3_cell_write h⟩

/-! ## The trace form: a rebinding before the use removes credit -/

/-- Under a credit answer, a run of the program that reaches the use of a value holds a verifier allocation of
that value (the membership reading of `resolve_sound`, second conjunct). -/
theorem thm3_credit_used_alloc_mem {V : Ident} {fuel : Nat} {p : Program} (h : resolve V fuel p = .credit)
    {ls : List Label} {t : State} {v : Id} (hs : Steps V p.initial ls t) (hu : t.ctl = .used v) :
    ∃ args, Label.verifierAlloc v args ∈ ls := by
  obtain ⟨la, lb, _, _, _, args, _, hls, _⟩ := (resolve_sound V fuel p h).2 ls t v hs hu
  refine ⟨args, ?_⟩
  rw [hls]
  exact List.mem_append_right la (List.mem_cons_self ..)

/-- A run of the program that reaches the use of a value and holds no verifier allocation of that value is not
credited: the reader answers `noCredit` or `unknown`. -/
theorem thm3_no_alloc_no_credit {V : Ident} {fuel : Nat} {p : Program} {ls : List Label} {t : State} {v : Id}
    (hs : Steps V p.initial ls t) (hu : t.ctl = .used v) (hnv : ∀ args, Label.verifierAlloc v args ∉ ls) :
    resolve V fuel p = .noCredit ∨ resolve V fuel p = .unknown := by
  cases hr : resolve V fuel p with
  | credit =>
    obtain ⟨args, hm⟩ := thm3_credit_used_alloc_mem hr hs hu
    exact absurd hm (hnv args)
  | noCredit => exact Or.inl rfl
  | unknown => exact Or.inr rfl

/-! ## Theorem 3 -/

/-- 3. A rebinding of a cell before the use removes credit; and a Name assignment in a function to a name the
block declares nonlocal writes the enclosing scope's cell. -/
theorem rebind_removes_credit (V : Ident) (fuel : Nat) (p : Program) :
    (∀ (ls1 ls2 ls3 : List Label) (c : CellId) (w v : Id) (t : State),
      Steps V p.initial (ls1 ++ .cellWrite c w :: (ls2 ++ .cellRead c v :: ls3)) t →
      t.ctl = .used v →
      (∀ w', Label.cellWrite c w' ∉ ls2) →
      (∀ args, Label.verifierAlloc w args ∉ ls1 ++ .cellWrite c w :: (ls2 ++ .cellRead c v :: ls3)) →
      v = w ∧ (resolve V fuel p = .noCredit ∨ resolve V fuel p = .unknown)) ∧
    (∀ (s s' : State) (l : Label) (v : Id) (x : Ident) (ts : List Target) (rest : List Stmt)
        (ps : List Ident) (body : List Stmt) (base : Nat) (outer : Env) (c : CellId),
      Step V s l s' → s.ctl = .assign v (.name x :: ts) rest →
      s.ctx = { kind := .function, env := mkScope (fnLocals ps body) base :: outer } →
      x ∈ nonlocalsList body → ps.contains x = false →
      chainCell outer x = some c → c < s.cells.length →
      l = .cellWrite c v ∧ s'.cell? c = some (some v)) := by
  constructor
  · intro ls1 ls2 ls3 c w v t hs hu hno hnv
    have hvw : v = w := cell_read_last_write hs hno
    subst hvw
    exact ⟨rfl, thm3_no_alloc_no_credit hs hu hnv⟩
  · intro s s' l v x ts rest ps body base outer c hstep hc hctx hx hp hch hlt
    exact thm3_nonlocal_write hstep hc hctx hx hp hch hlt

/-! # THM-4: a read of an attribute on a class, and a Name binding in a class body

Theorem 6 of DESIGN-FINAL section 6, `class_data_lookup_value`, with the two one-step inversions it rests on.

* `thm4_attr_cls_step`: a step from a returned class value with an attribute-load frame on top either leaves the
  model or reads the attribute in the class's own namespace, with nothing missed, and returns the value found.
  Seven of the eight sub-relations are discarded by their source fact; `RuleRetA` is settled by the attribute
  classifier on a class (`retA_attr_cls`).
* `thm4_class_name_assign`: an assignment rule from a Name target in a class body that does not declare the name
  `nonlocal` is labelled as the store of that name into the class namespace.
* `thm4_class_name_step`: the same over `Step`.

The value read is the last one stored: `chain3_slot_read_after_store` (D1) along the run that reaches the read.
No hypothesis of either conjunct mentions the module bindings. -/


/-- A step from an attribute load on a class with namespace `ns`: the step is silent and leaves the model, or it
is labelled as a read of the attribute in `ns` with nothing missed and returns the value read. -/
theorem thm4_attr_cls_step {V : Ident} {s s' : State} {l : Label} {c ns : Id} {name a : Ident} {k : List Frame}
    (h : Step V s l s') (hc : s.ctl = .ret c) (hk : s.kont = .attrK a :: k)
    (ho : s.obj? c = some (.cls name ns)) :
    (l = .tau ∧ s'.ctl = .outside) ∨ ∃ v, l = .nsRead ns a v [] ∧ s'.ctl = .ret v := by
  obtain ⟨eff, ctl, ctx, k1, hr, rfl⟩ := h
  rw [next_ctl]
  cases hr with
  | eval h => obtain ⟨_, he⟩ := eval_source h; rw [hc] at he; cases he
  | retA h =>
    cases retA_attr_cls h hc hk ho with
    | inl h1 => exact Or.inl ⟨h1.1, h1.2.2⟩
    | inr h1 =>
      obtain ⟨v, hl, _, hctl⟩ := h1
      exact Or.inr ⟨v, hl, hctl⟩
  | retB h => exact (retB_no_attrK h hk).elim
  | retS h => exact (retS_no_attrK h hk).elim
  | exec h => obtain ⟨_, he⟩ := exec_source h; rw [hc] at he; cases he
  | assign h => obtain ⟨_, _, _, he⟩ := assign_source h; rw [hc] at he; cases he
  | call h => obtain ⟨_, _, _, he⟩ := call_source h; rw [hc] at he; cases he
  | misc h =>
    cases misc_source h with
    | inl h1 => obtain ⟨_, _, he⟩ := h1; rw [hc] at he; cases he
    | inr h1 =>
      cases h1 with
      | inl h2 => obtain ⟨_, _, he⟩ := h2; rw [hc] at he; cases he
      | inr h2 => obtain ⟨_, he⟩ := h2; rw [hc] at he; cases he

/-- An assignment rule whose first target is the Name `x`, in a class body with namespace `ns` that does not
declare `x` nonlocal, is labelled as the store of `x` into `ns`. -/
theorem thm4_class_name_assign {s : State} {l : Label} {eff : Effect} {ctl : Ctl} {ctx : Ctx} {k : List Frame}
    (h : RuleAssign s l eff ctl ctx k) {v ns : Id} {x : Ident} {ts : List Target} {rest : List Stmt}
    {b nl : List Ident} (hc0 : s.ctl = .assign v (.name x :: ts) rest)
    (hk0 : s.ctx.kind = .classBody ns b nl) (hnl : nl.contains x = false) :
    l = .slotStore ns x v := by
  cases h with
  | assignDone hc => rw [hc0] at hc; cases hc
  | assignNameModule _ h1 => rw [hk0] at h1; cases h1
  | assignNameFn _ h1 _ => rw [hk0] at h1; cases h1
  | assignNameFnOut _ h1 _ => rw [hk0] at h1; cases h1
  | assignNameClass hc h1 _ _ =>
    rw [hc0] at hc; cases hc
    rw [hk0] at h1; cases h1
    rfl
  | assignNameClassNl hc h1 h2 _ =>
    rw [hc0] at hc; cases hc
    rw [hk0] at h1; cases h1
    rw [hnl] at h2; cases h2
  | assignNameClassNlOut hc h1 h2 _ =>
    rw [hc0] at hc; cases hc
    rw [hk0] at h1; cases h1
    rw [hnl] at h2; cases h2
  | assignAttr hc => rw [hc0] at hc; cases hc
  | assignSub hc => rw [hc0] at hc; cases hc

/-- A step from an assignment whose first target is the Name `x`, in a class body with namespace `ns` that does
not declare `x` nonlocal, is labelled as the store of `x` into `ns`. -/
theorem thm4_class_name_step {V : Ident} {s s' : State} {l : Label} {v ns : Id} {x : Ident} {ts : List Target}
    {rest : List Stmt} {b nl : List Ident} (h : Step V s l s')
    (hc : s.ctl = .assign v (.name x :: ts) rest) (hk : s.ctx.kind = .classBody ns b nl)
    (hnl : nl.contains x = false) : l = .slotStore ns x v := by
  obtain ⟨eff, ctl, ctx, k, hr, _⟩ := h
  cases hr with
  | eval h => obtain ⟨_, he⟩ := eval_source h; rw [hc] at he; cases he
  | retA h => obtain ⟨_, _, _, he, _⟩ := retA_source h; rw [hc] at he; cases he
  | retB h => obtain ⟨_, _, _, he, _⟩ := retB_source h; rw [hc] at he; cases he
  | retS h => obtain ⟨_, _, _, he, _⟩ := retS_source h; rw [hc] at he; cases he
  | exec h => obtain ⟨_, he⟩ := exec_source h; rw [hc] at he; cases he
  | assign h => exact thm4_class_name_assign h hc hk hnl
  | call h => obtain ⟨_, _, _, he⟩ := call_source h; rw [hc] at he; cases he
  | misc h =>
    cases misc_source h with
    | inl h1 => obtain ⟨_, _, he⟩ := h1; rw [hc] at he; cases he
    | inr h1 =>
      cases h1 with
      | inl h2 => obtain ⟨_, _, he⟩ := h2; rw [hc] at he; cases he
      | inr h2 => obtain ⟨_, he⟩ := h2; rw [hc] at he; cases he

/-- 6. A read of an attribute on a class returns the latest binding stored in the class namespace, or the model
gives the read no meaning; a Name binding in a class body is a store into that class namespace. No module
binding reaches either. -/
theorem class_data_lookup_value (V : Ident) (p : Program) :
    (∀ (ls : List Label) (s s' : State) (l : Label) (c ns : Id) (name a : Ident) (k : List Frame),
      Steps V p.initial ls s → Step V s l s' →
      s.ctl = .ret c → s.kont = .attrK a :: k → s.obj? c = some (.cls name ns) →
      (l = .tau ∧ s'.ctl = .outside) ∨
      (∃ v, l = .nsRead ns a v [] ∧ s'.ctl = .ret v ∧
        ∀ ls1 ls2 w, ls = ls1 ++ .slotStore ns a w :: ls2 →
          (∀ w', Label.slotStore ns a w' ∉ ls2) → Label.computedStore ns ∉ ls2 → v = w)) ∧
    (∀ (s s' : State) (l : Label) (v ns : Id) (x : Ident) (ts : List Target) (rest : List Stmt)
        (b nl : List Ident) (env : Env),
      Step V s l s' → s.ctl = .assign v (.name x :: ts) rest →
      s.ctx = { kind := .classBody ns b nl, env := env } → nl.contains x = false →
      l = .slotStore ns x v) := by
  refine ⟨?_, ?_⟩
  · intro ls s s' l c ns name a k hrun hstep hc hk ho
    cases thm4_attr_cls_step hstep hc hk ho with
    | inl h1 => exact Or.inl h1
    | inr h1 =>
      obtain ⟨v, hl, hctl⟩ := h1
      refine Or.inr ⟨v, hl, hctl, ?_⟩
      intro ls1 ls2 w hls hno hnc
      rw [hls] at hrun
      rw [hl] at hstep
      exact chain3_slot_read_after_store hrun hstep hno hnc
  · intro s s' l v ns x ts rest b nl env hstep hc hctx hnl
    have hkind : s.ctx.kind = .classBody ns b nl := by rw [hctx]
    exact thm4_class_name_step hstep hc hkind hnl

/-! # THM-5: what the word `noCredit` claims

DESIGN-FINAL section 6, the optional lemma `no_credit_sound` (not one of the six certified theorems).

When the reader answers `noCredit`, no run of the program that reaches the use of a value carries a verifier
allocation of that value.

The proof follows the design's sketch: I2 with the third predicate, then H3. The predicate "`noCredit` or `noUse`"
holds of the exploration from the initial state; I2 (`inv_trace`) carries it to every state a run reaches. At a
use, one unfolding of the exploration says the state by itself reads `noCredit`, so the used identity has no
verifier origin. H3 along the run (`chain2_trace_verifierAlloc_origin`) says a verifier allocation of that
identity anywhere in the run would leave it with the verifier origin at the end. -/


/-! ## What a `noCredit` answer says of the exploration -/

/-- The reader answers `noCredit` only when the exploration from the initial state is `noCredit`. -/
theorem thm5_resolve_noCredit_explore {V : Ident} {fuel : Nat} {p : Program} (h : resolve V fuel p = .noCredit) :
    explore V fuel (.run p.initial) = .noCredit := by
  unfold resolve at h
  generalize explore V fuel (.run p.initial) = x at h
  cases x with
  | noUse => cases h
  | credit => cases h
  | noCredit => rfl
  | unknown => cases h

/-- `unknown` is neither `noCredit` nor `noUse`. -/
theorem thm5_noCredit_not_unknown : ¬ (Summary.unknown = Summary.noCredit ∨ Summary.unknown = Summary.noUse) := by
  intro h
  cases h with
  | inl h1 => cases h1
  | inr h2 => cases h2

/-- Under a `noCredit` answer, the exploration from every state a run of the program reaches is `noCredit` or
`noUse`, on some amount of fuel. -/
theorem thm5_noCredit_trace {V : Ident} {fuel : Nat} {p : Program} (h : resolve V fuel p = .noCredit)
    {ls : List Label} {t : State} (hs : Steps V p.initial ls t) :
    ∃ m, explore V m (.run t) = .noCredit ∨ explore V m (.run t) = .noUse := by
  obtain ⟨m, _, hq⟩ :=
    inv_trace (Q := fun x => x = .noCredit ∨ x = .noUse) shared_closed_noCredit thm5_noCredit_not_unknown
      (Or.inl (thm5_resolve_noCredit_explore h)) hs
  exact ⟨m, hq⟩

/-- A state at the use of a value that by itself reads `noCredit` or `noUse` holds no verifier origin for that
value. -/
theorem thm5_leaf_used_no_verifier {t : State} {v : Id} (hc : t.ctl = .used v)
    (hl : leaf t = .noCredit ∨ leaf t = .noUse) : t.origin? v ≠ some .verifier := by
  intro ho
  simp [leaf, hc, ho] at hl

/-- Under a `noCredit` answer, a run of the program that reaches the use of a value ends in a state where that
value has no verifier origin. -/
theorem thm5_noCredit_used_origin {V : Ident} {fuel : Nat} {p : Program} (h : resolve V fuel p = .noCredit)
    {ls : List Label} {t : State} {v : Id} (hs : Steps V p.initial ls t) (hc : t.ctl = .used v) :
    t.origin? v ≠ some .verifier := by
  obtain ⟨m, hq⟩ := thm5_noCredit_trace h hs
  obtain ⟨_, _, hleaf, _⟩ :=
    chain1_explore_run_inv (Q := fun x => x = .noCredit ∨ x = .noUse) shared_closed_noCredit
      thm5_noCredit_not_unknown hq
  exact thm5_leaf_used_no_verifier hc hleaf

/-! ## The lemma -/

/-- Optional, not a certified leaf: what the word no_credit claims. -/
theorem no_credit_sound (V : Ident) (fuel : Nat) (p : Program) (h : resolve V fuel p = .noCredit) :
    ∀ ls t v, Steps V p.initial ls t → t.ctl = .used v → ∀ args, Label.verifierAlloc v args ∉ ls := by
  intro ls t v hs hc args hm
  exact thm5_noCredit_used_origin h hs hc (chain2_trace_verifierAlloc_origin hs hm)

/-! ## Converse lemmas (CONV-1) for three groups: `asuccEval`, `asuccExec`, and the three one-step controls

The lock lemmas of module `Lock1` say: the move of every rule is on the reader's list. These are the converses:
every move the reader's group function proposes is the move of a rule that holds of the state. Each lemma splits
the group function's match tree, one split per scrutinee. In a leaf whose list holds a move, the move is read
off the membership, the reader's classifier copy is rewritten to the semantics' classifier with its bridge, and
the rule's constructor is given with the control equation, the frame equation and the classifier equation. A
leaf whose list is empty, or holds only the proposal to give up, has no move: the membership is false.

The split on the expression in `conv_eval` is written as a `match` with one pattern per row: the constructor
`Expr.attribute` cannot be named in a `cases` alternative, because the bare word is a Lean keyword.

No row of these three groups is without a rule. -/

/-- A move on the dispatcher's list is a move on the group function's list: `orGiveUp` only ever adds the
proposal to give up. -/
theorem conv1_some_of_orGiveUp {m : Move} {xs : List (Option Move)} (h : some m ∈ orGiveUp xs) : some m ∈ xs := by
  cases xs with
  | nil => simp [orGiveUp] at h
  | cons x rest => exact h

/-- Converse for `asuccEval` against `RuleEval` (section 3.1): 20 rows with a move, and 21 of the 22 rules.
A name read splits on the semantics' name classifier (through the K5 bridge); a value splits again on whether
it came from a cell (E-NAME-CELL) or not (E-NAME-GLOBAL), and the reader proposes the same move for both. The
22nd rule, E-NAME-OUT, is the reader's give-up: that row proposes no move. A `Dict` with keys and no values or
values and no keys, and a `BoolOp` with no operand, have the empty list. -/
theorem conv_eval (V : Ident) {s : State} {e : Expr} {m : Move} (hc : s.ctl = .eval e)
    (h : some m ∈ asuccEval V s e) : ∃ l, RuleEval V s l m.eff m.ctl m.ctx m.kont := by
  match e with
  | .name x =>
    simp only [asuccEval, aReadName_eq] at h
    cases h1 : readName V s x with
    | value v c =>
      simp only [h1, List.mem_singleton, Option.some.injEq] at h
      subst h
      cases c with
      | some c => exact ⟨_, RuleEval.eNameCell hc h1⟩
      | none => exact ⟨_, RuleEval.eNameGlobal hc h1⟩
    | unbound =>
      simp only [h1, List.mem_singleton, Option.some.injEq] at h
      subst h
      exact ⟨_, RuleEval.eNameUnbound hc h1⟩
    | unmodelled => simp [h1] at h
  | .constant _ =>
    simp only [asuccEval, List.mem_singleton, Option.some.injEq] at h
    subst h
    exact ⟨_, RuleEval.eConst hc⟩
  | .attribute _ _ =>
    simp only [asuccEval, List.mem_singleton, Option.some.injEq] at h
    subst h
    exact ⟨_, RuleEval.eAttr hc⟩
  | .subscript _ _ =>
    simp only [asuccEval, List.mem_singleton, Option.some.injEq] at h
    subst h
    exact ⟨_, RuleEval.eSub hc⟩
  | .lambda _ _ =>
    simp only [asuccEval, List.mem_singleton, Option.some.injEq] at h
    subst h
    exact ⟨_, RuleEval.eLambda hc⟩
  | .call _ _ =>
    simp only [asuccEval, List.mem_singleton, Option.some.injEq] at h
    subst h
    exact ⟨_, RuleEval.eCall hc⟩
  | .binOp _ .add _ =>
    simp only [asuccEval, List.mem_singleton, Option.some.injEq] at h
    subst h
    exact ⟨_, RuleEval.eBinop hc⟩
  | .compare _ _ _ =>
    simp only [asuccEval, List.mem_singleton, Option.some.injEq] at h
    subst h
    exact ⟨_, RuleEval.eCmp hc⟩
  | .list [] =>
    simp only [asuccEval, List.mem_singleton, Option.some.injEq] at h
    subst h
    exact ⟨_, RuleEval.eList0 hc⟩
  | .list (_ :: _) =>
    simp only [asuccEval, List.mem_singleton, Option.some.injEq] at h
    subst h
    exact ⟨_, RuleEval.eList hc⟩
  | .tuple [] =>
    simp only [asuccEval, List.mem_singleton, Option.some.injEq] at h
    subst h
    exact ⟨_, RuleEval.eTuple0 hc⟩
  | .tuple (_ :: _) =>
    simp only [asuccEval, List.mem_singleton, Option.some.injEq] at h
    subst h
    exact ⟨_, RuleEval.eTuple hc⟩
  | .set [] =>
    simp only [asuccEval, List.mem_singleton, Option.some.injEq] at h
    subst h
    exact ⟨_, RuleEval.eSet0 hc⟩
  | .set (_ :: _) =>
    simp only [asuccEval, List.mem_singleton, Option.some.injEq] at h
    subst h
    exact ⟨_, RuleEval.eSet hc⟩
  | .dict [] [] =>
    simp only [asuccEval, List.mem_singleton, Option.some.injEq] at h
    subst h
    exact ⟨_, RuleEval.eDict0 hc⟩
  | .dict [] (_ :: _) => simp [asuccEval] at h
  | .dict (_ :: _) [] => simp [asuccEval] at h
  | .dict (_ :: _) (_ :: _) =>
    simp only [asuccEval, List.mem_singleton, Option.some.injEq] at h
    subst h
    exact ⟨_, RuleEval.eDict hc⟩
  | .unaryOp _ _ =>
    simp only [asuccEval, List.mem_singleton, Option.some.injEq] at h
    subst h
    exact ⟨_, RuleEval.eUnary hc⟩
  | .boolOp _ [] => simp [asuccEval] at h
  | .boolOp _ (_ :: _) =>
    simp only [asuccEval, List.mem_singleton, Option.some.injEq] at h
    subst h
    exact ⟨_, RuleEval.eBool hc⟩
  | .ifExp _ _ _ =>
    simp only [asuccEval, List.mem_singleton, Option.some.injEq] at h
    subst h
    exact ⟨_, RuleEval.eIfexp hc⟩

/-- Converse for `asuccExec` against `RuleExec` (section 3.5): 12 rows with a move, one rule each. A statement at
the head splits on the statement (and a `return` on whether it carries an expression); X-CLASS rewrites the
reader's two class scope tables with their bridges. An empty block splits on the continuation and then on its
top frame: an activation, a class end and the module end have a rule, every other frame has no move. -/
theorem conv_exec {s : State} {ss : List Stmt} {m : Move} (hc : s.ctl = .exec ss)
    (h : some m ∈ asuccExec s ss) : ∃ l, RuleExec s l m.eff m.ctl m.ctx m.kont := by
  cases ss with
  | nil =>
    cases hk : s.kont with
    | nil => simp [asuccExec, hk] at h
    | cons f k =>
      cases f with
      | callRet fn saved =>
        simp only [asuccExec, hk, List.mem_singleton, Option.some.injEq] at h
        subst h
        exact ⟨_, RuleExec.xEndCall hc hk⟩
      | classEnd n ns saved rest =>
        simp only [asuccExec, hk, List.mem_singleton, Option.some.injEq] at h
        subst h
        exact ⟨_, RuleExec.xEndClass hc hk⟩
      | modEnd e =>
        simp only [asuccExec, hk, List.mem_singleton, Option.some.injEq] at h
        subst h
        exact ⟨_, RuleExec.xEndModule hc hk⟩
      | _ => simp [asuccExec, hk] at h
  | cons st rest =>
    cases st with
    | functionDef n args body =>
      simp only [asuccExec, List.mem_singleton, Option.some.injEq] at h
      subst h
      exact ⟨_, RuleExec.xDef hc⟩
    | classDef n body =>
      simp only [asuccExec, aClassBinds_eq, aClassNonlocals_eq, List.mem_singleton, Option.some.injEq] at h
      subst h
      exact ⟨_, RuleExec.xClass hc⟩
    | ret value =>
      cases value with
      | some e =>
        simp only [asuccExec, List.mem_singleton, Option.some.injEq] at h
        subst h
        exact ⟨_, RuleExec.xRet hc⟩
      | none =>
        simp only [asuccExec, List.mem_singleton, Option.some.injEq] at h
        subst h
        exact ⟨_, RuleExec.xRetNone hc⟩
    | assign ts e =>
      simp only [asuccExec, List.mem_singleton, Option.some.injEq] at h
      subst h
      exact ⟨_, RuleExec.xAssign hc⟩
    | expr e =>
      simp only [asuccExec, List.mem_singleton, Option.some.injEq] at h
      subst h
      exact ⟨_, RuleExec.xExpr hc⟩
    | nonlocal xs =>
      simp only [asuccExec, List.mem_singleton, Option.some.injEq] at h
      subst h
      exact ⟨_, RuleExec.xNonlocal hc⟩
    | pass =>
      simp only [asuccExec, List.mem_singleton, Option.some.injEq] at h
      subst h
      exact ⟨_, RuleExec.xPass hc⟩
    | ifStmt t b o =>
      simp only [asuccExec, List.mem_singleton, Option.some.injEq] at h
      subst h
      exact ⟨_, RuleExec.xIf hc⟩

/-- Converse for `asuccReturning` against `RuleMisc` (section 3.8, M-RETURN): the one row with a move is the
activation's frame on top. No frame, or any other top frame, has no move. -/
theorem conv_misc_returning {s : State} {v : Id} {m : Move} (hc : s.ctl = .returning v)
    (h : some m ∈ asuccReturning s v) : ∃ l, RuleMisc s l m.eff m.ctl m.ctx m.kont := by
  cases hk : s.kont with
  | nil => simp [asuccReturning, hk] at h
  | cons f k =>
    cases f with
    | callRet fn saved =>
      simp only [asuccReturning, hk, List.mem_singleton, Option.some.injEq] at h
      subst h
      exact ⟨_, RuleMisc.mReturn hc hk⟩
    | _ => simp [asuccReturning, hk] at h

/-- Converse for the dispatcher's own row at `bindMethod` against `RuleMisc` (M-BIND). -/
theorem conv_misc_bind (V : Ident) {s : State} {r f : Id} {m : Move} (hc : s.ctl = .bindMethod r f)
    (h : some m ∈ asuccR V s) : ∃ l, RuleMisc s l m.eff m.ctl m.ctx m.kont := by
  simp only [asuccR, hc, List.mem_singleton, Option.some.injEq] at h
  subst h
  exact ⟨_, RuleMisc.mBind hc⟩

/-- Converse for the dispatcher's own row at `mkInst` against `RuleMisc` (M-INST). -/
theorem conv_misc_inst (V : Ident) {s : State} {c ns : Id} {m : Move} (hc : s.ctl = .mkInst c ns)
    (h : some m ∈ asuccR V s) : ∃ l, RuleMisc s l m.eff m.ctl m.ctx m.kont := by
  simp only [asuccR, hc, List.mem_singleton, Option.some.injEq] at h
  subst h
  exact ⟨_, RuleMisc.mInst hc⟩

/-- Converse for the three one-step controls against `RuleMisc` (section 3.8), stated on the dispatcher: at a
state whose control is `returning`, `bindMethod` or `mkInst`, every move the reader proposes is the move of
M-RETURN, M-BIND or M-INST. -/
theorem conv_misc (V : Ident) {s : State} {m : Move}
    (hc : (∃ v, s.ctl = .returning v) ∨ (∃ r f, s.ctl = .bindMethod r f) ∨ (∃ c ns, s.ctl = .mkInst c ns))
    (h : some m ∈ asuccR V s) : ∃ l, RuleMisc s l m.eff m.ctl m.ctx m.kont := by
  cases hc with
  | inl h1 =>
    cases h1 with
    | intro v hv =>
      simp only [asuccR, hv] at h
      exact conv_misc_returning hv (conv1_some_of_orGiveUp h)
  | inr h2 =>
    cases h2 with
    | inl h3 =>
      cases h3 with
      | intro r h4 =>
        cases h4 with
        | intro f hf => exact conv_misc_bind V hf h
    | inr h3 =>
      cases h3 with
      | intro c h4 =>
        cases h4 with
        | intro ns hn => exact conv_misc_inst V hn h

/-! ## Converse of the lock lemma for `RuleRetA` (section 3.2: 26 rules)

Every move the reader's group function `asuccRetA` proposes for a returned value is the move of a `RuleRetA` rule
that holds of the state. The proof follows the reader's match tree: one case per frame, then one per classifier
outcome or list shape, with the equation of each scrutinee named. In a leaf whose list holds a move, the move is
read off the membership, the reader's classifier equation is rewritten into the semantics' with the bridge, and
the rule constructor is given. A leaf whose list is empty or holds only the give-up closes by contradiction: the
four give-up rows (`attrK` / `subK2` / `binK2` / `cmpK2` on the outcome the model gives no meaning) and the rows
with no successor (`cmpK1` on a chain with no operator or no comparator, and the 17 frames of the other groups).

Reader rows and their rules: 5 for `attrK` (R-ATTR-INST, -INST-CLS, -INST-METH, -INST-MISS, -CLS), `subK1`
(R-SUB1), 2 for `subK2` (R-SUB, R-SUB-MISS), 2 for `callFnK` (R-CALLFN0, R-CALLFN), 2 for `callArgsK`
(R-CALLARG-LAST, R-CALLARG), `binK1` (R-BIN1), 4 moves for `binK2` (R-ADD-SEQ, R-ADD-SEQ-RAISE, R-ADD-PRIM,
R-ADD-PRIM-RAISE), `cmpK1` (R-CMP1) and 6 moves for `cmpK2` (R-CMP-LAST, R-CMP-STOP, R-CMP-GO, and R-CMP-RAISE
three times). Every proposed move has a rule: no row is excluded. -/

/-- Converse lock-step for `asuccRetA`: a move the reader proposes for the value `v` returned to the frame `f` is
the store change, control, block and continuation of a `RuleRetA` rule at `s`. -/
theorem conv_retA {s : State} {v : Id} {f : Frame} {k : List Frame} {m : Move} (hc : s.ctl = .ret v)
    (hk : s.kont = f :: k) (h : some m ∈ asuccRetA s v f k) : ∃ l, RuleRetA s l m.eff m.ctl m.ctx m.kont := by
  cases f with
  | attrK a =>
    cases h1 : aAttrCase s v a with
    | instSlot ns w =>
      simp only [asuccRetA, h1, List.mem_singleton, Option.some.injEq] at h
      rw [aAttrCase_eq] at h1
      subst h
      exact ⟨_, .rAttrInst hc hk h1⟩
    | viaClass ns cn w =>
      simp only [asuccRetA, h1, List.mem_singleton, Option.some.injEq] at h
      rw [aAttrCase_eq] at h1
      subst h
      exact ⟨_, .rAttrInstCls hc hk h1⟩
    | method ns cn w =>
      simp only [asuccRetA, h1, List.mem_singleton, Option.some.injEq] at h
      rw [aAttrCase_eq] at h1
      subst h
      exact ⟨_, .rAttrInstMeth hc hk h1⟩
    | instMiss ns cn =>
      simp only [asuccRetA, h1, List.mem_singleton, Option.some.injEq] at h
      rw [aAttrCase_eq] at h1
      subst h
      exact ⟨_, .rAttrInstMiss hc hk h1⟩
    | clsSlot cn w =>
      simp only [asuccRetA, h1, List.mem_singleton, Option.some.injEq] at h
      rw [aAttrCase_eq] at h1
      subst h
      exact ⟨_, .rAttrCls hc hk h1⟩
    | out => simp [asuccRetA, h1] at h
  | subK1 e2 =>
    simp only [asuccRetA, List.mem_singleton, Option.some.injEq] at h
    subst h
    exact ⟨_, .rSub1 hc hk⟩
  | subK2 b =>
    cases h1 : aSubCase s b v with
    | hit key w =>
      simp only [asuccRetA, h1, List.mem_singleton, Option.some.injEq] at h
      rw [aSubCase_eq] at h1
      subst h
      exact ⟨_, .rSub hc hk h1⟩
    | miss key =>
      simp only [asuccRetA, h1, List.mem_singleton, Option.some.injEq] at h
      rw [aSubCase_eq] at h1
      subst h
      exact ⟨_, .rSubMiss hc hk h1⟩
    | out => simp [asuccRetA, h1] at h
  | callFnK args =>
    cases args with
    | nil =>
      simp only [asuccRetA, List.mem_singleton, Option.some.injEq] at h
      subst h
      exact ⟨_, .rCallfn0 hc hk⟩
    | cons e es =>
      simp only [asuccRetA, List.mem_singleton, Option.some.injEq] at h
      subst h
      exact ⟨_, .rCallfn hc hk⟩
  | callArgsK fn done rest kl =>
    cases rest with
    | nil =>
      simp only [asuccRetA, List.mem_singleton, Option.some.injEq] at h
      subst h
      exact ⟨_, .rCallargLast hc hk⟩
    | cons e es =>
      simp only [asuccRetA, List.mem_singleton, Option.some.injEq] at h
      subst h
      exact ⟨_, .rCallarg hc hk⟩
  | binK1 r =>
    simp only [asuccRetA, List.mem_singleton, Option.some.injEq] at h
    subst h
    exact ⟨_, .rBin1 hc hk⟩
  | binK2 l =>
    cases h1 : aAddCase (s.obj? l) (s.obj? v) with
    | seqs q items =>
      simp only [asuccRetA, h1, List.mem_singleton, Option.some.injEq] at h
      rw [aAddCase_eq] at h1
      subst h
      exact ⟨_, .rAddSeq hc hk h1⟩
    | seqRaise =>
      simp only [asuccRetA, h1, List.mem_singleton, Option.some.injEq] at h
      rw [aAddCase_eq] at h1
      subst h
      exact ⟨_, .rAddSeqRaise hc hk h1⟩
    | prims =>
      simp only [asuccRetA, h1, List.mem_cons, List.not_mem_nil, or_false, Option.some.injEq] at h
      rw [aAddCase_eq] at h1
      rcases h with h | h
      · subst h
        exact ⟨_, .rAddPrim hc hk h1⟩
      · subst h
        exact ⟨_, .rAddPrimRaise hc hk h1⟩
    | out => simp [asuccRetA, h1] at h
  | cmpK1 ops rest =>
    cases ops with
    | nil => simp [asuccRetA] at h
    | cons op ops' =>
      cases rest with
      | nil => simp [asuccRetA] at h
      | cons e es =>
        simp only [asuccRetA, List.mem_singleton, Option.some.injEq] at h
        subst h
        exact ⟨_, .rCmp1 hc hk⟩
  | cmpK2 l op ops rest =>
    cases h1 : aComparable op (s.obj? l) (s.obj? v) with
    | false => simp [asuccRetA, h1] at h
    | true =>
      cases ops with
      | nil =>
        simp only [asuccRetA, h1, List.mem_cons, List.not_mem_nil, or_false, Option.some.injEq] at h
        rw [aComparable_eq] at h1
        rcases h with h | h
        · subst h
          exact ⟨_, .rCmpLast hc hk h1⟩
        · subst h
          exact ⟨_, .rCmpRaise hc hk h1⟩
      | cons o2 ops' =>
        cases rest with
        | nil =>
          simp only [asuccRetA, h1, List.mem_singleton, Option.some.injEq] at h
          rw [aComparable_eq] at h1
          subst h
          exact ⟨_, .rCmpRaise hc hk h1⟩
        | cons e es =>
          simp only [asuccRetA, h1, List.mem_cons, List.not_mem_nil, or_false, Option.some.injEq] at h
          rw [aComparable_eq] at h1
          rcases h with h | h | h
          · subst h
            exact ⟨_, .rCmpStop hc hk h1⟩
          · subst h
            exact ⟨_, .rCmpGo hc hk h1⟩
          · subst h
            exact ⟨_, .rCmpRaise hc hk h1⟩
  | _ => simp [asuccRetA] at h

/-! ## Converse lemmas for a returned value: the display, operator and statement frames

The lock lemmas of these groups say that every rule is matched by the reader. These are the converses: every move
the reader's group function proposes for a value returned to a frame is the move of a rule that holds of the
state. `conv_retB` covers the display, unary, boolean and conditional-expression frames (`asuccRetB` against
`RuleRetB`), `conv_retS` the statement frames (`asuccRetS` against `RuleRetS`), and `conv_ret` says that whatever
the returned-value dispatcher `asuccRet` lists is listed by the group function of the top frame.

Each case takes the frame apart, unfolds the group function to the match on the reader's classifier, names the
classifier equation, reads the move off the literal list, turns the reader's classifier equation into the
semantics' with the bridge, and gives the rule constructor. A frame of another group, a give-up row and a row
with no successor propose no move. -/

/-- A proposed move in a one-move list is that move. -/
theorem conv3_mem_one {m a : Move} (h : some m ∈ [some a]) : m = a :=
  Option.some.inj (List.mem_singleton.mp h)

/-- A proposed move in a two-move list is one of the two. -/
theorem conv3_mem_two {m a b : Move} (h : some m ∈ [some a, some b]) : m = a ∨ m = b := by
  rcases List.mem_cons.mp h with h1 | h2
  · exact Or.inl (Option.some.inj h1)
  · exact Or.inr (conv3_mem_one h2)

/-- A give-up row proposes no move. -/
theorem conv3_not_mem_none {m : Move} (h : some m ∈ [(none : Option Move)]) : False := by
  cases List.mem_singleton.mp h

/-- A row with no successor proposes no move. -/
theorem conv3_not_mem_nil {m : Move} (h : some m ∈ ([] : List (Option Move))) : False := by
  cases h

/-- Converse for `asuccRetB`: every move the reader proposes for a value returned to a display under
construction, a unary operator, a boolean operator or a conditional expression is the move of a `RuleRetB` rule
at that state. -/
theorem conv_retB {s : State} {v : Id} {f : Frame} {k : List Frame} {m : Move} (hc : s.ctl = .ret v)
    (hk : s.kont = f :: k) (h : some m ∈ asuccRetB s v f k) : ∃ l, RuleRetB s l m.eff m.ctl m.ctx m.kont := by
  cases f with
  | seqK q done rest =>
    simp only [asuccRetB] at h
    cases h1 : aElemOk q (s.obj? v) with
    | false =>
      simp only [h1] at h
      exact (conv3_not_mem_none h).elim
    | true =>
      simp only [h1] at h
      rw [aElemOk_eq] at h1
      cases rest with
      | nil =>
        obtain rfl := conv3_mem_one h
        exact ⟨_, .rSeqLast hc hk h1⟩
      | cons e es =>
        obtain rfl := conv3_mem_one h
        exact ⟨_, .rSeq hc hk h1⟩
  | dictKeyK acc ve ks vs =>
    simp only [asuccRetB] at h
    cases h1 : strKey (s.obj? v) with
    | none =>
      simp only [h1] at h
      exact (conv3_not_mem_none h).elim
    | some key =>
      simp only [h1] at h
      obtain rfl := conv3_mem_one h
      exact ⟨_, .rDictKey hc hk h1⟩
  | dictValK acc key ks vs =>
    simp only [asuccRetB] at h
    cases ks with
    | nil =>
      cases vs with
      | nil =>
        obtain rfl := conv3_mem_one h
        exact ⟨_, .rDictValLast hc hk⟩
      | cons v2 vs' => exact (conv3_not_mem_nil h).elim
    | cons k2 ks' =>
      cases vs with
      | nil => exact (conv3_not_mem_nil h).elim
      | cons v2 vs' =>
        obtain rfl := conv3_mem_one h
        exact ⟨_, .rDictVal hc hk⟩
  | unaryK op =>
    cases op with
    | not =>
      simp only [asuccRetB] at h
      cases h1 : aPlainObj (s.obj? v) with
      | false =>
        simp only [h1] at h
        exact (conv3_not_mem_none h).elim
      | true =>
        simp only [h1] at h
        rw [aPlainObj_eq] at h1
        obtain rfl := conv3_mem_one h
        exact ⟨_, .rNot hc hk h1⟩
    | usub =>
      simp only [asuccRetB] at h
      cases h1 : aIsPrimObj (s.obj? v) with
      | false =>
        simp only [h1] at h
        exact (conv3_not_mem_none h).elim
      | true =>
        simp only [h1] at h
        rw [aIsPrimObj_eq] at h1
        rcases conv3_mem_two h with rfl | rfl
        · exact ⟨_, .rUsub hc hk h1⟩
        · exact ⟨_, .rUsubRaise hc hk h1⟩
  | boolK op rest =>
    simp only [asuccRetB] at h
    cases rest with
    | nil =>
      obtain rfl := conv3_mem_one h
      exact ⟨_, .rBoolLast hc hk⟩
    | cons e es =>
      cases h1 : aPlainObj (s.obj? v) with
      | false =>
        simp only [h1] at h
        exact (conv3_not_mem_none h).elim
      | true =>
        simp only [h1] at h
        rw [aPlainObj_eq] at h1
        rcases conv3_mem_two h with rfl | rfl
        · exact ⟨_, .rBoolStop hc hk h1⟩
        · exact ⟨_, .rBoolGo hc hk h1⟩
  | ifExpK b o =>
    simp only [asuccRetB] at h
    cases h1 : aPlainObj (s.obj? v) with
    | false =>
      simp only [h1] at h
      exact (conv3_not_mem_none h).elim
    | true =>
      simp only [h1] at h
      rw [aPlainObj_eq] at h1
      rcases conv3_mem_two h with rfl | rfl
      · exact ⟨_, .rIfexpThen hc hk h1⟩
      · exact ⟨_, .rIfexpElse hc hk h1⟩
  | attrK _ => exact (conv3_not_mem_nil h).elim
  | subK1 _ => exact (conv3_not_mem_nil h).elim
  | subK2 _ => exact (conv3_not_mem_nil h).elim
  | callFnK _ => exact (conv3_not_mem_nil h).elim
  | callArgsK _ _ _ _ => exact (conv3_not_mem_nil h).elim
  | binK1 _ => exact (conv3_not_mem_nil h).elim
  | binK2 _ => exact (conv3_not_mem_nil h).elim
  | cmpK1 _ _ => exact (conv3_not_mem_nil h).elim
  | cmpK2 _ _ _ _ => exact (conv3_not_mem_nil h).elim
  | discardK _ => exact (conv3_not_mem_nil h).elim
  | assignK _ _ => exact (conv3_not_mem_nil h).elim
  | storeAttrK _ _ _ _ => exact (conv3_not_mem_nil h).elim
  | storeSubK1 _ _ _ _ => exact (conv3_not_mem_nil h).elim
  | storeSubK2 _ _ _ _ _ => exact (conv3_not_mem_nil h).elim
  | ifK _ _ _ => exact (conv3_not_mem_nil h).elim
  | retK => exact (conv3_not_mem_nil h).elim
  | callRet _ _ => exact (conv3_not_mem_nil h).elim
  | classEnd _ _ _ _ => exact (conv3_not_mem_nil h).elim
  | modEnd _ => exact (conv3_not_mem_nil h).elim
  | useK => exact (conv3_not_mem_nil h).elim

/-- Converse for `asuccRetS`: every move the reader proposes for a value returned to a statement frame (an
expression statement, an assignment and its dotted and subscript targets, the test of an `If`, a `return`, the
use point) is the move of a `RuleRetS` rule at that state. The computed-key subscript store proposes no move:
the reader gives up there. -/
theorem conv_retS {s : State} {v : Id} {f : Frame} {k : List Frame} {m : Move} (hc : s.ctl = .ret v)
    (hk : s.kont = f :: k) (h : some m ∈ asuccRetS s v f k) : ∃ l, RuleRetS s l m.eff m.ctl m.ctx m.kont := by
  cases f with
  | discardK rest =>
    obtain rfl := conv3_mem_one h
    exact ⟨_, .rDiscard hc hk⟩
  | assignK ts rest =>
    obtain rfl := conv3_mem_one h
    exact ⟨_, .rAssign hc hk⟩
  | storeAttrK a w ts rest =>
    simp only [asuccRetS] at h
    cases h1 : aNsTarget s v with
    | none =>
      simp only [h1] at h
      exact (conv3_not_mem_none h).elim
    | some p =>
      obtain ⟨ns, es⟩ := p
      simp only [h1] at h
      rw [aNsTarget_eq] at h1
      obtain rfl := conv3_mem_one h
      exact ⟨_, .rStoreattr hc hk h1⟩
  | storeSubK1 e2 w ts rest =>
    obtain rfl := conv3_mem_one h
    exact ⟨_, .rStoresub1 hc hk⟩
  | storeSubK2 b kl w ts rest =>
    cases kl with
    | false => exact (conv3_not_mem_none h).elim
    | true =>
      simp only [asuccRetS] at h
      cases h1 : aSubTarget s b v with
      | none =>
        simp only [h1] at h
        exact (conv3_not_mem_none h).elim
      | some p =>
        obtain ⟨key, es⟩ := p
        simp only [h1] at h
        rw [aSubTarget_eq] at h1
        obtain rfl := conv3_mem_one h
        exact ⟨_, .rStoresubLit hc hk h1⟩
  | ifK body orelse rest =>
    simp only [asuccRetS] at h
    cases h1 : aPlainObj (s.obj? v) with
    | false =>
      simp only [h1] at h
      exact (conv3_not_mem_none h).elim
    | true =>
      simp only [h1] at h
      rw [aPlainObj_eq] at h1
      rcases conv3_mem_two h with rfl | rfl
      · exact ⟨_, .rIfThen hc hk h1⟩
      · exact ⟨_, .rIfElse hc hk h1⟩
  | retK =>
    obtain rfl := conv3_mem_one h
    exact ⟨_, .rRetk hc hk⟩
  | useK =>
    obtain rfl := conv3_mem_one h
    exact ⟨_, .rUse hc hk⟩
  | attrK _ => exact (conv3_not_mem_nil h).elim
  | subK1 _ => exact (conv3_not_mem_nil h).elim
  | subK2 _ => exact (conv3_not_mem_nil h).elim
  | callFnK _ => exact (conv3_not_mem_nil h).elim
  | callArgsK _ _ _ _ => exact (conv3_not_mem_nil h).elim
  | binK1 _ => exact (conv3_not_mem_nil h).elim
  | binK2 _ => exact (conv3_not_mem_nil h).elim
  | cmpK1 _ _ => exact (conv3_not_mem_nil h).elim
  | cmpK2 _ _ _ _ => exact (conv3_not_mem_nil h).elim
  | seqK _ _ _ => exact (conv3_not_mem_nil h).elim
  | dictKeyK _ _ _ _ => exact (conv3_not_mem_nil h).elim
  | dictValK _ _ _ _ => exact (conv3_not_mem_nil h).elim
  | unaryK _ => exact (conv3_not_mem_nil h).elim
  | boolK _ _ => exact (conv3_not_mem_nil h).elim
  | ifExpK _ _ => exact (conv3_not_mem_nil h).elim
  | callRet _ _ => exact (conv3_not_mem_nil h).elim
  | classEnd _ _ _ _ => exact (conv3_not_mem_nil h).elim
  | modEnd _ => exact (conv3_not_mem_nil h).elim

/-- The returned-value dispatcher adds nothing of its own: whatever `asuccRet s v` lists (a move or a give-up)
is listed by the group function of the top frame, applied to that frame and the continuation under it. The
frames of the first group go to `asuccRetA`, the display, operator and conditional-expression frames to
`asuccRetB`, the statement frames to `asuccRetS`; an empty continuation and a frame no value is returned to
(`callRet`, `classEnd`, `modEnd`) list nothing. -/
theorem conv_ret {s : State} {v : Id} {x : Option Move} (h : x ∈ asuccRet s v) :
    ∃ f k, s.kont = f :: k ∧
      (x ∈ asuccRetA s v f k ∨ x ∈ asuccRetB s v f k ∨ x ∈ asuccRetS s v f k) := by
  unfold asuccRet at h
  cases hk : s.kont with
  | nil =>
    simp only [hk] at h
    cases h
  | cons f k =>
    simp only [hk] at h
    refine ⟨f, k, rfl, ?_⟩
    cases f with
    | attrK _ => exact Or.inl h
    | subK1 _ => exact Or.inl h
    | subK2 _ => exact Or.inl h
    | callFnK _ => exact Or.inl h
    | callArgsK _ _ _ _ => exact Or.inl h
    | binK1 _ => exact Or.inl h
    | binK2 _ => exact Or.inl h
    | cmpK1 _ _ => exact Or.inl h
    | cmpK2 _ _ _ _ => exact Or.inl h
    | seqK _ _ _ => exact Or.inr (Or.inl h)
    | dictKeyK _ _ _ _ => exact Or.inr (Or.inl h)
    | dictValK _ _ _ _ => exact Or.inr (Or.inl h)
    | unaryK _ => exact Or.inr (Or.inl h)
    | boolK _ _ => exact Or.inr (Or.inl h)
    | ifExpK _ _ => exact Or.inr (Or.inl h)
    | discardK _ => exact Or.inr (Or.inr h)
    | assignK _ _ => exact Or.inr (Or.inr h)
    | storeAttrK _ _ _ _ => exact Or.inr (Or.inr h)
    | storeSubK1 _ _ _ _ => exact Or.inr (Or.inr h)
    | storeSubK2 _ _ _ _ _ => exact Or.inr (Or.inr h)
    | ifK _ _ _ => exact Or.inr (Or.inr h)
    | retK => exact Or.inr (Or.inr h)
    | useK => exact Or.inr (Or.inr h)
    | callRet _ _ => cases h
    | classEnd _ _ _ _ => cases h
    | modEnd _ => cases h

/-! ## Converse lemmas (L2) for the assignment rules and the call rules

The converse of the lock lemmas of the same group: every move the reader's group function proposes at a state is
the move of a rule of the reference semantics that holds of that state. One leaf per row of the reader's match
tree: the scrutinee is split with its equation named, the reader's classifier is rewritten into the semantics'
through the bridge lemma, the move is read off the membership, and the row's rule is given. A leaf where the
reader gives up, or proposes nothing, has no `some` move and closes by contradiction. -/

/-- Converse lemma for the reader at an assignment: every move `asuccAssign` proposes is the move of an
assignment rule that holds of the state. All seven proposing rows have a rule. -/
theorem conv_assign {s : State} {v : Id} {ts : List Target} {rest : List Stmt} {m : Move}
    (hc : s.ctl = .assign v ts rest) (h : some m ∈ asuccAssign s v ts rest) :
    ∃ l, RuleAssign s l m.eff m.ctl m.ctx m.kont := by
  cases ts with
  | nil =>
    simp [asuccAssign] at h
    subst h
    exact ⟨_, .assignDone hc⟩
  | cons t ts' =>
    rcases t with x | ⟨e, a⟩ | ⟨e1, e2⟩
    · cases h1 : s.ctx.kind with
      | module =>
        simp [asuccAssign, h1] at h
        subst h
        exact ⟨_, .assignNameModule hc h1⟩
      | function =>
        cases h2 : cellTarget s s.ctx.env x with
        | some c =>
          simp [asuccAssign, h1, aCellTarget_eq, h2] at h
          subst h
          exact ⟨_, .assignNameFn hc h1 h2⟩
        | none => simp [asuccAssign, h1, aCellTarget_eq, h2] at h
      | classBody ns b nl =>
        cases h2 : nl.contains x with
        | false =>
          cases h3 : dictOf (s.obj? ns) with
          | some es =>
            simp [asuccAssign, h1, h2, h3, -List.contains_eq_mem] at h
            subst h
            exact ⟨_, .assignNameClass hc h1 h2 h3⟩
          | none => simp [asuccAssign, h1, h2, h3, -List.contains_eq_mem] at h
        | true =>
          cases h3 : cellTarget s s.ctx.env x with
          | some c =>
            simp [asuccAssign, h1, h2, aCellTarget_eq, h3, -List.contains_eq_mem] at h
            subst h
            exact ⟨_, .assignNameClassNl hc h1 h2 h3⟩
          | none => simp [asuccAssign, h1, h2, aCellTarget_eq, h3, -List.contains_eq_mem] at h
    · simp [asuccAssign] at h
      subst h
      exact ⟨_, .assignAttr hc⟩
    · simp [asuccAssign] at h
      subst h
      exact ⟨_, .assignSub hc⟩

/-- Converse lemma for the reader at a call: every move `asuccCall` proposes is the move of a call rule that
holds of the state. All sixteen proposed moves have a rule; the reader's give-up rows (a verifier or `len` on an
argument outside the model, `setattr` through a computed key or to a target outside the model, `vars` of anything
but one instance, a function already active, a verifier result) and its empty row (a missing callee) propose no
move. -/
theorem conv_call {s : State} {fn : Id} {args : List Id} {kl : Bool} {m : Move}
    (hc : s.ctl = .call fn args kl) (h : some m ∈ asuccCall s fn args kl) :
    ∃ l, RuleCall s l m.eff m.ctl m.ctx m.kont := by
  cases h1 : s.obj? fn with
  | none => simp [asuccCall, h1, aNotCallable] at h
  | some o =>
    cases o with
    | constant c =>
      simp [asuccCall, h1, aNotCallable] at h
      subst h
      exact ⟨_, .cNotcallable hc ((congrArg notCallable h1).trans rfl)⟩
    | prim =>
      simp [asuccCall, h1, aNotCallable] at h
      subst h
      exact ⟨_, .cNotcallable hc ((congrArg notCallable h1).trans rfl)⟩
    | vresult => simp [asuccCall, h1] at h
    | verifierFn =>
      cases h2 : allPrims s args with
      | true =>
        simp [asuccCall, h1, aAllPrims_eq, h2] at h
        rcases h with rfl | rfl
        · exact ⟨_, .cVerify hc h1 h2⟩
        · exact ⟨_, .cVerifyRaise hc h1 h2⟩
      | false => simp [asuccCall, h1, aAllPrims_eq, h2] at h
    | builtin b =>
      cases b with
      | len =>
        cases h2 : single? args with
        | none =>
          simp [asuccCall, h1, h2] at h
          subst h
          exact ⟨_, .cLenArity hc h1 h2⟩
        | some x =>
          cases h3 : plainObj (s.obj? x) with
          | true =>
            simp [asuccCall, h1, h2, aPlainObj_eq, h3] at h
            rcases h with rfl | rfl
            · exact ⟨_, .cLen hc h1 h2 h3⟩
            · exact ⟨_, .cLenRaise hc h1 h2 h3⟩
          | false => simp [asuccCall, h1, h2, aPlainObj_eq, h3] at h
      | id =>
        cases h2 : single? args with
        | none =>
          simp [asuccCall, h1, h2] at h
          subst h
          exact ⟨_, .cIdArity hc h1 h2⟩
        | some x =>
          simp [asuccCall, h1, h2] at h
          subst h
          exact ⟨_, .cId hc h1 h2⟩
      | setattr =>
        cases kl with
        | false => simp [asuccCall, h1] at h
        | true =>
          cases h2 : triple? args with
          | none =>
            simp [asuccCall, h1, h2] at h
            subst h
            exact ⟨_, .cSetattrArity hc h1 h2⟩
          | some t =>
            obtain ⟨o, key, w⟩ := t
            cases h4 : setattrTarget s o key with
            | some r =>
              obtain ⟨ns, es, a⟩ := r
              simp [asuccCall, h1, h2, aSetattrTarget_eq, h4] at h
              subst h
              exact ⟨_, .cSetattrLit hc h1 h2 rfl h4⟩
            | none => simp [asuccCall, h1, h2, aSetattrTarget_eq, h4] at h
      | vars =>
        cases h2 : varsTarget s args with
        | some ns =>
          simp [asuccCall, h1, aVarsTarget_eq, h2] at h
          subst h
          exact ⟨_, .cVars hc h1 h2⟩
        | none => simp [asuccCall, h1, aVarsTarget_eq, h2] at h
    | func ps body env =>
      by_cases ha : fn ∈ activeFns s.kont
      · simp [asuccCall, h1, ha] at h
      · cases h2 : (ps.length == args.length) with
        | true =>
          simp [asuccCall, h1, ha, h2, aFnLocals_eq] at h
          subst h
          exact ⟨_, .cFunc hc h1 h2⟩
        | false =>
          simp [asuccCall, h1, ha, h2] at h
          subst h
          exact ⟨_, .cFuncArity hc h1 h2⟩
    | bound r f =>
      simp [asuccCall, h1] at h
      subst h
      exact ⟨_, .cBound hc h1⟩
    | cls n cn =>
      cases args with
      | nil =>
        simp [asuccCall, h1] at h
        subst h
        exact ⟨_, .cClass hc h1 rfl⟩
      | cons a as =>
        simp [asuccCall, h1] at h
        subst h
        exact ⟨_, .cClassArgs hc h1 rfl⟩
    | inst c ns =>
      simp [asuccCall, h1, aNotCallable] at h
      subst h
      exact ⟨_, .cNotcallable hc ((congrArg notCallable h1).trans rfl)⟩
    | dict es =>
      simp [asuccCall, h1, aNotCallable] at h
      subst h
      exact ⟨_, .cNotcallable hc ((congrArg notCallable h1).trans rfl)⟩
    | seq q items =>
      simp [asuccCall, h1, aNotCallable] at h
      subst h
      exact ⟨_, .cNotcallable hc ((congrArg notCallable h1).trans rfl)⟩

/-! # CONV-W: every move the reader proposes is the move of a rule, and a decided answer is never ruleless

The lock lemmas (modules `Lock1` .. `Lock4`, joined by `lock_rule` in `Chain1`) say that the reader matches every
rule of the reference semantics. The converse lemmas (modules `Conv1` .. `Conv4`) say, group function by group
function, that every move the reader proposes is the move of a rule that holds of the state. This module joins
the converses over the dispatcher and draws the corollary for a decided answer.

* `reader_move_is_rule`: a move on the dispatcher's list `asuccR V s` is the store change, control, block and
  continuation of a `Rule` at `s`. By cases on the control. The dispatcher wraps five group functions and
  `asuccReturning` in `orGiveUp`, which only turns the empty list into the one proposal to give up
  (`conv1_some_of_orGiveUp`), so a move of the dispatcher is a move of the group function. A returned value goes
  through `conv_ret` to the group function of the top frame. The two one-step controls `bindMethod` and `mkInst`
  are the dispatcher's own rows (`conv_misc_bind`, `conv_misc_inst`). A use, a raise and a state outside the
  model propose no move.
* `reader_move_is_step`: the same as a step of the machine to the state the move describes.
* `convw_never_ruleless`: when a predicate on summaries that is closed under the join and false of `unknown`
  holds of the exploration from a state, every state a run from it reaches is a use, a raise, or has a step.
  I2 (`inv_trace`) carries the predicate to the reached state; G1 (`give_up_unknown`) says the reader does not
  give up there; so the dispatcher's list is empty (`asuccR_nil`: a use or a raise) or its head is a move, and
  the move is a step.
* `credit_never_ruleless`, `no_credit_never_ruleless`: the two decided answers of `resolve`.

No group lemma came with an excluded row, so none of these statements carries an exclusion. -/


/-! ## The dispatcher: a proposed move is the move of a rule -/

/-- Every move the reader's dispatcher proposes at a state is the store change, control, block and continuation
of a rule of the reference semantics that holds of that state. -/
theorem reader_move_is_rule (V : Ident) (s : State) (m : Move) (h : some m ∈ asuccR V s) :
    ∃ l, Rule V s l m.eff m.ctl m.ctx m.kont := by
  cases hc : s.ctl with
  | eval e =>
    simp only [asuccR, hc] at h
    obtain ⟨l, hr⟩ := conv_eval V hc (conv1_some_of_orGiveUp h)
    exact ⟨l, .eval hr⟩
  | ret v =>
    simp only [asuccR, hc] at h
    obtain ⟨f, k, hk, hm⟩ := conv_ret (conv1_some_of_orGiveUp h)
    cases hm with
    | inl ha =>
      obtain ⟨l, hr⟩ := conv_retA hc hk ha
      exact ⟨l, .retA hr⟩
    | inr hbs =>
      cases hbs with
      | inl hb =>
        obtain ⟨l, hr⟩ := conv_retB hc hk hb
        exact ⟨l, .retB hr⟩
      | inr hs =>
        obtain ⟨l, hr⟩ := conv_retS hc hk hs
        exact ⟨l, .retS hr⟩
  | exec ss =>
    simp only [asuccR, hc] at h
    obtain ⟨l, hr⟩ := conv_exec hc (conv1_some_of_orGiveUp h)
    exact ⟨l, .exec hr⟩
  | assign v ts rest =>
    simp only [asuccR, hc] at h
    obtain ⟨l, hr⟩ := conv_assign hc (conv1_some_of_orGiveUp h)
    exact ⟨l, .assign hr⟩
  | call fn args kl =>
    simp only [asuccR, hc] at h
    obtain ⟨l, hr⟩ := conv_call hc (conv1_some_of_orGiveUp h)
    exact ⟨l, .call hr⟩
  | bindMethod r f =>
    obtain ⟨l, hr⟩ := conv_misc_bind V hc h
    exact ⟨l, .misc hr⟩
  | mkInst c ns =>
    obtain ⟨l, hr⟩ := conv_misc_inst V hc h
    exact ⟨l, .misc hr⟩
  | returning v =>
    simp only [asuccR, hc] at h
    obtain ⟨l, hr⟩ := conv_misc_returning hc (conv1_some_of_orGiveUp h)
    exact ⟨l, .misc hr⟩
  | used v => simp [asuccR, hc] at h
  | raised => simp [asuccR, hc] at h
  | outside => simp [asuccR, hc] at h

/-- Every move the reader's dispatcher proposes at a state is a step of the reference semantics from that state
to the machine state the move describes. -/
theorem reader_move_is_step (V : Ident) (s : State) (m : Move) (h : some m ∈ asuccR V s) :
    ∃ l, Step V s l (s.next m.eff m.ctl m.ctx m.kont) := by
  obtain ⟨l, hr⟩ := reader_move_is_rule V s m h
  exact ⟨l, m.eff, m.ctl, m.ctx, m.kont, hr, rfl⟩

/-! ## A state where the reader does not give up -/

/-- A state where the reader does not give up is a use, a raise, or has a step: the dispatcher's list is empty
only at a use or a raise, and otherwise its head is a move, which is the move of a rule. -/
theorem convw_no_give_up_progress (V : Ident) (t : State) (hg : none ∉ asuccR V t) :
    (∃ v, t.ctl = .used v) ∨ t.ctl = .raised ∨ ∃ l t', Step V t l t' := by
  cases hx : asuccR V t with
  | nil =>
    cases asuccR_nil V t hx with
    | inl hu => exact Or.inl hu
    | inr hr => exact Or.inr (Or.inl hr)
  | cons x rest =>
    have hmem : x ∈ asuccR V t := by
      rw [hx]
      exact List.Mem.head _
    cases x with
    | none => exact absurd hmem hg
    | some mv =>
      obtain ⟨l, hstep⟩ := reader_move_is_step V t mv hmem
      exact Or.inr (Or.inr ⟨l, _, hstep⟩)

/-- Under a predicate on summaries that is closed under the join and false of `unknown`: when it holds of the
exploration from `s`, every state a run from `s` reaches is a use, a raise, or has a step. -/
theorem convw_never_ruleless {Q : Summary → Prop} (hQ : Closed Q) (hU : ¬ Q .unknown) {V : Ident} {n : Nat}
    {s t : State} {ls : List Label} (h : Q (explore V n (.run s))) (hs : Steps V s ls t) :
    (∃ v, t.ctl = .used v) ∨ t.ctl = .raised ∨ ∃ l t', Step V t l t' := by
  obtain ⟨m, _, hq⟩ := inv_trace hQ hU h hs
  exact convw_no_give_up_progress V t (fun hg => give_up_unknown hQ hU hq hg)

/-! ## The two decided answers -/

/-- The reader answers `credit` only when the exploration from the initial state is `credit`. -/
theorem convw_resolve_credit_explore {V : Ident} {fuel : Nat} {p : Program} (h : resolve V fuel p = .credit) :
    explore V fuel (.run p.initial) = .credit := by
  unfold resolve at h
  generalize explore V fuel (.run p.initial) = x at h
  cases x with
  | noUse => cases h
  | credit => rfl
  | noCredit => cases h
  | unknown => cases h

/-- The reader answers `noCredit` only when the exploration from the initial state is `noCredit`. -/
theorem convw_resolve_noCredit_explore {V : Ident} {fuel : Nat} {p : Program} (h : resolve V fuel p = .noCredit) :
    explore V fuel (.run p.initial) = .noCredit := by
  unfold resolve at h
  generalize explore V fuel (.run p.initial) = x at h
  cases x with
  | noUse => cases h
  | credit => cases h
  | noCredit => rfl
  | unknown => cases h

/-- `unknown` is neither `credit` nor `noUse`. -/
theorem convw_credit_not_unknown : ¬ (Summary.unknown = Summary.credit ∨ Summary.unknown = Summary.noUse) := by
  intro h
  cases h with
  | inl h1 => cases h1
  | inr h2 => cases h2

/-- `unknown` is neither `noCredit` nor `noUse`. -/
theorem convw_noCredit_not_unknown :
    ¬ (Summary.unknown = Summary.noCredit ∨ Summary.unknown = Summary.noUse) := by
  intro h
  cases h with
  | inl h1 => cases h1
  | inr h2 => cases h2

/-- When the reader answers `credit`, no run of the program reaches a state without a rule: every state a run
reaches is the use of a value, a raise, or has a step of the reference semantics. -/
theorem credit_never_ruleless (V : Ident) (fuel : Nat) (p : Program) (h : resolve V fuel p = .credit) :
    ∀ ls t, Steps V p.initial ls t → (∃ v, t.ctl = .used v) ∨ t.ctl = .raised ∨ ∃ l t', Step V t l t' := by
  intro ls t hs
  exact convw_never_ruleless (Q := fun x => x = .credit ∨ x = .noUse) shared_closed_credit
    convw_credit_not_unknown (Or.inl (convw_resolve_credit_explore h)) hs

/-- When the reader answers `noCredit`, no run of the program reaches a state without a rule: every state a run
reaches is the use of a value, a raise, or has a step of the reference semantics. -/
theorem no_credit_never_ruleless (V : Ident) (fuel : Nat) (p : Program) (h : resolve V fuel p = .noCredit) :
    ∀ ls t, Steps V p.initial ls t → (∃ v, t.ctl = .used v) ∨ t.ctl = .raised ∨ ∃ l t', Step V t l t' := by
  intro ls t hs
  exact convw_never_ruleless (Q := fun x => x = .noCredit ∨ x = .noUse) shared_closed_noCredit
    convw_noCredit_not_unknown (Or.inl (convw_resolve_noCredit_explore h)) hs

end Assure.H7Lexical
