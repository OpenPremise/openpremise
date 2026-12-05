import grammar.footing.Neutral

/-! The shape of an emitted application, as data: one value of `Shape` is one file of the schema
`footing.shape/v1`. The emitter writes an application from such a file; a model states what a release does with
that application. Every text of the file (a name, a
path, a prefix) is given as the list of its code points. -/
namespace Assure.Footing

/-- A method a route may be registered for: the grammar's `methods`, in its order. -/
inductive Method where
  | DELETE
  | GET
  | PATCH
  | POST
  | PUT

/-- A parameter of a function whose default is a dependency on a guard: the keys `name` and `depends`. -/
structure Param where
  name : List Nat
  depends : List Nat

/-- One object of a module: the grammar's `constructs`, in its order. A field the schema marks optional and a
shape leaves out is `none` for a prefix and the empty list for a list. -/
inductive Obj where
  | application (name : List Nat) (guards : List (List Nat))
  | router (name : List Nat) (pfx : Option (List Nat)) (guards : List (List Nat))
  | includeAfter (parent : List Nat) (router : List Nat) (pfx : Option (List Nat)) (guards : List (List Nat))
  | guardDependency (name : List Nat) (params : List Param)
  | guardDecorator (name : List Nat)
  | route (name : List Nat) (onName : List Nat) (method : Method) (path : List Nat) (guards : List (List Nat)) (params : List Param) (above : List (List Nat)) (below : List (List Nat))
  | importFrom (modName : List Nat) (name : List Nat)
  | includeBefore (parent : List Nat) (router : List Nat) (pfx : Option (List Nat)) (guards : List (List Nat))

/-- The object a way out stands on: by its name, or by its place in its module's list, counted from 0 (an
include has no name). -/
inductive ObjRef where
  | named (name : List Nat)
  | place (index : Nat)

/-- A way out: the grammar's `ways_out`, in its order. -/
inductive WayOut where
  | routerSumPrefix (modName : List Nat) (object : ObjRef) (head : List Nat) (tail : List Nat)
  | includeSumPrefix (modName : List Nat) (object : ObjRef) (head : List Nat) (tail : List Nat)
  | routePlainDecorator (modName : List Nat) (object : ObjRef) (function : List Nat)
  | guardsCall (modName : List Nat) (object : ObjRef) (function : List Nat)
  | doubleDependency (modName : List Nat) (object : ObjRef) (param : List Nat) (second : List Nat)
  | routeInIfTrue (modName : List Nat) (object : ObjRef)
  | routeInOuterFunction (modName : List Nat) (object : ObjRef) (function : List Nat)
  | includeInLoop (modName : List Nat) (object : ObjRef) (list : List Nat) (routers : List (List Nat))
  | applicationPrefix (modName : List Nat) (object : ObjRef) (pfx : List Nat)

/-- One module of a shape: its name and its objects, in the order written. -/
structure Module where
  name : List Nat
  objects : List Obj

/-- A shape: its modules in order, and its ways out (the grammar's bound is one). -/
structure Shape where
  modules : List Module
  waysOut : List WayOut

/-- An object of an emitted application, a function or an application object: the module that defines it and
its name there, as the shape gives them. A name other than a guard's is given once in its module and may
stand in two modules. -/
structure FnRef where
  modName : List Nat
  name : List Nat
deriving DecidableEq

/-- A request: its method and its path by their code points; its query, its header pairs and its body as
bytes. -/
structure Request where
  method : List Nat
  path : List Nat
  query : List UInt8
  headers : List (List UInt8 × List UInt8)
  body : List UInt8

/-- What a case sets a function of the application to do when it is entered: return a value; raise the
release's own HTTP error; or raise another class. A raise is given as the record gives one. -/
inductive Answer where
  | returned (v : Value)
  | httpError (r : Raise)
  | otherRaise (r : Raise)

/-- A case of an application call: a shape, the object of it the call is made on, an answer for each of its
functions, and one request. -/
structure AppCase where
  shape : Shape
  called : FnRef
  answers : List (FnRef × Answer)
  request : Request

/-- One entering of a function of the application: which function, the arguments it was entered with, and
how it ended. -/
structure Entered where
  fn : FnRef
  args : List Arg
  ended : Form

/-- The record of an application call: how the call itself ended, with its warnings; each call the release
made of the start function or of the send, in order, by its arguments; the byte strings a result gave, in
order; and the functions of the application the release entered, in order. -/
structure AppRecord where
  record : Record
  delivered : List (List Arg)
  body : List (List UInt8)
  entered : List Entered

end Assure.Footing
