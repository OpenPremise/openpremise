import grammar.Vocab
import grammar.VocabKinds

/-! The reference model of the evaluator operators (E1) over finite lists: the contract types of
kernel/vocab/TYPES.json, field for field, and one total function per operator of kernel/vocab/OPERATORS.json, named by
its `lean` key, taking its `inputs` in order and returning its `output`. Statuses, reasons, the scope and the strata are
Assure.Vocab's (grammar/Vocab.lean), not redefined here. The semantics and completeness rules are OPERATORS.json's
(FACT-VOCAB-v1.md:98-110); where K0 leaves a reading open, the definition's docstring states the one the model takes.

All thirteen operators are here with K0's signatures unchanged. The four closure operators (O06 AGGREGATE, O07 CHOOSE,
O10 DOMAIN_CLOSE, O11 CLOSED_ANTI_JOIN) are evaluated at the row's closure gate (closure form (b)): the row's
ROW-SCHEMA.json `domain`, `coverage_required` and `question` (Assure.Vocab.Row), in STRATA.json's closure stratum, and
the closure stratum's certificate for the row's domain when one exists (`certFor`, a total lookup). An answer that
needs the domain's closure is produced only with that certificate; otherwise it reads uncertain with the row's own
`unknown` reason. No operator is made partial: O10 keeps its non-nullable Certificate output, and a domain that does not
close yields no certificate at its gate. -/

namespace Assure.Ops

open Assure.Vocab

/-! ## The contract types (TYPES.json) -/

/-- `DomainRef`: a named finite universe. -/
structure DomainRef where
  id : String
  deriving DecidableEq, Repr

/-- `Field`: a field name of a fact or record. -/
structure Field where
  name : String
  deriving DecidableEq, Repr

/-- `NodeRef`: a graph node, a fact id or a locator. -/
structure NodeRef where
  id : String
  deriving DecidableEq, Repr

/-- `EdgeKind`: an admitted edge kind. -/
structure EdgeKind where
  id : String
  deriving DecidableEq, Repr

/-- `Certificate`: a coverage certificate binding producer, options, snapshot, domain and caps. -/
structure Certificate where
  id : String
  producer : String
  options_ref : String
  snapshot : String
  domain : DomainRef
  caps : List Int
  deriving DecidableEq, Repr

/-- `Value`: one scalar a fact carries for an operand its kind declares: a string, an integer, a boolean, or null. No
list, no record, no float. An integer is held as a Lean `Int`, so its order is the order on integers. A null reads
unknown in every test. -/
inductive Value where
  | str : String → Value
  | int : Int → Value
  | bool : Bool → Value
  | null : Value
  deriving DecidableEq, Repr

/-- Whether a value is of an operand's declared type (Assure.VocabKinds' `OperandType`): a string for an operand of
type string, kind (a kind's id) or reference (a fact's id), an integer for integer, a boolean for boolean. A null is
of no type. -/
def Value.fits : Value → VocabKinds.OperandType → Bool
  | .str _, .string => true
  | .str _, .kind => true
  | .str _, .reference => true
  | .int _, .integer => true
  | .bool _, .boolean => true
  | _, _ => false

/-- The read's bounds on a value: a string of at most 4096 bytes, an integer of magnitude below 2^63. -/
def Value.inBounds : Value → Bool
  | .str s => decide (s.utf8ByteSize ≤ 4096)
  | .int n => decide (n.natAbs < 2 ^ 63)
  | _ => true

/-- The canonical decimal digits of an integer: a minus sign for a negative one, then the digits of its magnitude. -/
def intDigits (n : Int) : List Char :=
  if n < 0 then '-' :: Nat.toDigits 10 n.natAbs else Nat.toDigits 10 n.natAbs

/-- A value as text, the form a fixed field has: a string as it is, an integer as its canonical decimal, a boolean as
`true` or `false`. A null is never rendered. -/
def Value.render : Value → Option String
  | .str s => some s
  | .int n => some (String.ofList (intDigits n))
  | .bool b => some (if b then "true" else "false")
  | .null => none

/-- `Fact`: one typed fact; `reason` is set when uncertain, `certificate` when absent; `values` is a list of pairs, a
name and a scalar value. -/
structure Fact where
  id : String
  kind : String
  status : Status
  reason : Option Reason
  certificate : Option String
  evidence : List NodeRef
  producer : String
  values : List (String × Value)
  deriving DecidableEq, Repr

/-- `Relation.order`. -/
inductive RelOrder where
  | source | registration | precedence | witness | unordered
  deriving DecidableEq, Repr

/-- `Relation`: a finite fact relation; the order kinds stay distinct. -/
structure Relation where
  facts : List Fact
  order : RelOrder
  deriving DecidableEq, Repr

/-- `OrderedRelation.order`. -/
inductive DeclaredOrder where
  | source | registration | precedence | witness
  deriving DecidableEq, Repr

/-- `KeyTuple`: a declared ordering key. -/
structure KeyTuple where
  fields : List Field
  deriving DecidableEq, Repr

/-- `TiePolicy.policy`: ties keep their original order; there is no other value. -/
inductive TieKind where
  | originalOrder
  deriving DecidableEq, Repr

/-- `TiePolicy`. -/
structure TiePolicy where
  policy : TieKind
  deriving DecidableEq, Repr

/-- `OrderedRelation`: a relation in a declared order. -/
structure OrderedRelation where
  facts : List Fact
  order : DeclaredOrder
  key : KeyTuple
  tie : TiePolicy
  deriving DecidableEq, Repr

/-- `Capture.presence`: omitted, null and empty stay distinct. -/
inductive Presence where
  | present | omitted | null | empty
  deriving DecidableEq, Repr

/-- `Capture`: a captured value. -/
structure Capture where
  field : Field
  value : String
  presence : Presence
  deriving DecidableEq, Repr

/-- `Binding`: one match, its parent fact and captured values. -/
structure Binding where
  parent : String
  captures : List Capture
  deriving DecidableEq, Repr

/-- `OrderedBindings`: matching bindings in order. -/
structure OrderedBindings where
  rows : List Binding
  deriving DecidableEq, Repr

/-- `Predicate.kind`. -/
inductive PredicateKind where
  | literal | member | «type» | cmp
  deriving DecidableEq, Repr

/-- `Predicate.op`: the order a `cmp` predicate tests. -/
inductive CmpOp where
  | lt | le | eq | ge | gt
  deriving DecidableEq, Repr

/-- `Predicate`: a closed literal, member, type or cmp predicate; never an executable string. `value` is a literal's
text, or a `cmp` bound's decimal; `set` is a `member` predicate's literals; `op` is a `cmp` predicate's order. -/
structure Predicate where
  kind : PredicateKind
  field : Field
  value : String
  set : List String
  op : Option CmpOp
  deriving DecidableEq, Repr

/-- `IdentityKey.key_type`. -/
inductive KeyType where
  | string | int | locator | identity
  deriving DecidableEq, Repr

/-- `IdentityKey`: a typed identity key; same spelling or an approximate locator is not identity. -/
structure IdentityKey where
  field : Field
  key_type : KeyType
  deriving DecidableEq, Repr

/-- `FieldMapEntry`: one output field from an input field or a literal, exactly one of the two. -/
structure FieldMapEntry where
  out : Field
  from_field : Option Field
  literal : Option String
  deriving DecidableEq, Repr

/-- `FieldMap`: a closed field/literal mapping. -/
structure FieldMap where
  entries : List FieldMapEntry
  deriving DecidableEq, Repr

/-- `DuplicatePolicy.policy`. -/
inductive DuplicateKind where
  | keepAll | collapseKeepFirst
  deriving DecidableEq, Repr

/-- `DuplicatePolicy.keep_provenance`: TYPES.json admits only `true`. -/
inductive ProvenanceKept where
  | kept
  deriving DecidableEq, Repr

/-- `DuplicatePolicy`: how duplicates collapse; provenance is always kept. -/
structure DuplicatePolicy where
  policy : DuplicateKind
  keep_provenance : ProvenanceKept
  deriving DecidableEq, Repr

/-- `Group`: one group of a relation. -/
structure Group where
  key : List Capture
  members : Relation
  deriving DecidableEq, Repr

/-- `Groups`: the finite groups of a relation. -/
structure Groups where
  groups : List Group
  deriving DecidableEq, Repr

/-- `GraphEdge`: one typed edge. -/
structure GraphEdge where
  source : NodeRef
  target : NodeRef
  kind : EdgeKind
  deriving DecidableEq, Repr

/-- `Graph`: a supplied finite typed graph. -/
structure Graph where
  nodes : List NodeRef
  edges : List GraphEdge
  deriving DecidableEq, Repr

/-- `PurposeKey.purpose`. -/
inductive Purpose where
  | attribution | diagnostic
  deriving DecidableEq, Repr

/-- `PurposeKey`: attribution caps stay separate from cycle-safe diagnostic discovery. -/
structure PurposeKey where
  purpose : Purpose
  context : String
  deriving DecidableEq, Repr

/-- `TerminationPolicy.on_cycle`. -/
inductive OnCycle where
  | stopAtSeen
  deriving DecidableEq, Repr

/-- `TerminationPolicy.order`. -/
inductive WalkOrder where
  | breadthFirst | depthFirst | sourceOrder
  deriving DecidableEq, Repr

/-- `TerminationPolicy`: the exact existing termination policy; `depth_cap` is the row's `cap` (ROW-SCHEMA.json). -/
structure TerminationPolicy where
  depth_cap : Option Nat
  on_cycle : OnCycle
  order : WalkOrder
  deriving DecidableEq, Repr

/-- `Reach`: visited facts, frontier and coverage; truncation never means complete empty. -/
structure Reach where
  visited : List NodeRef
  frontier : List NodeRef
  truncated : Bool
  coverage : Option String
  deriving DecidableEq, Repr

/-- `CompositionEdge`: one composition event with its prefix, original position and entry context. -/
structure CompositionEdge where
  parent : NodeRef
  child : NodeRef
  «prefix» : Option String
  position : Nat
  context : String
  deriving DecidableEq, Repr

/-- `CompositionPolicy`: a pinned existing prefix/method/dependency/context policy. -/
structure CompositionPolicy where
  policy_ref : String
  deriving DecidableEq, Repr

/-- `Disposition.kind`. -/
inductive DispositionKind where
  | withheld | refused
  deriving DecidableEq, Repr

/-- `Disposition`: the reader's exact reason, class, stage, locator and scope. -/
structure Disposition where
  kind : DispositionKind
  reason : String
  refusal_class : Option String
  stage : String
  locator : Option NodeRef
  scope : Scope
  deriving DecidableEq, Repr

/-- `Selection.kind`. -/
inductive SelectionKind where
  | row | ambiguous | empty | disposition
  deriving DecidableEq, Repr

/-- `Selection`: a chosen row, an ambiguity, an empty selection or a disposition. -/
structure Selection where
  kind : SelectionKind
  row : Option String
  disposition : Option Disposition
  deriving DecidableEq, Repr

/-- `PrecedenceRow.outcome`. -/
inductive Outcome where
  | selection | withheld | refused | emit | unknown
  deriving DecidableEq, Repr

/-- `PrecedenceRow`: one precedence row; unknown branches are explicit. -/
structure PrecedenceRow where
  rank : Nat
  «when» : List Predicate
  outcome : Outcome
  reason_ref : Option String
  deriving DecidableEq, Repr

/-- `PrecedenceTable`: a finite precedence table in its current rule order. -/
structure PrecedenceTable where
  rows : List PrecedenceRow
  deriving DecidableEq, Repr

/-- `Decision.kind`. -/
inductive DecisionKind where
  | selection | withheld | refused | emit
  deriving DecidableEq, Repr

/-- `Decision`: a scoped selection, a withheld or refused disposition, or an emission instruction. -/
structure Decision where
  kind : DecisionKind
  selection : Option Selection
  disposition : Option Disposition
  emit : Option String
  deriving DecidableEq, Repr

/-- `FrameMapEntry`: one frame translation. -/
structure FrameMapEntry where
  source_frame : String
  target_frame : String
  deriving DecidableEq, Repr

/-- `FrameMap`: an explicit coordinate-frame mapping. -/
structure FrameMap where
  entries : List FrameMapEntry
  deriving DecidableEq, Repr

/-- `Dependencies`: positive and negative dependencies with their certificates; unresolved stays unresolved. -/
structure Dependencies where
  positive : List NodeRef
  negative : List NodeRef
  reads : List NodeRef
  certificates : List NodeRef
  unresolved : List NodeRef
  deriving DecidableEq, Repr

/-- `AggregateKind`: the aggregate asked. -/
inductive AggregateKind where
  | count | «exists» | all
  deriving DecidableEq, Repr

/-- `ChoosePolicy`: first or unique. -/
inductive ChoosePolicy where
  | first | unique
  deriving DecidableEq, Repr

/-- `ScalarFact`: an aggregate's answer; a count without the domain's closure is a lower bound (exact false). -/
structure ScalarFact where
  kind : AggregateKind
  value : String
  exact : Bool
  domain : DomainRef
  certificate : Option String
  deriving DecidableEq, Repr

/-- `OrderedGroup`: a group in a declared order. -/
structure OrderedGroup where
  key : List Capture
  members : OrderedRelation
  deriving DecidableEq, Repr

/-- `InventoryRef`: a producer-bound inventory or selector. -/
structure InventoryRef where
  producer : String
  selector : List Predicate
  snapshot : String
  deriving DecidableEq, Repr

/-- `Worklist`: closure needs it empty and not truncated. -/
structure Worklist where
  pending : List NodeRef
  truncated : Bool
  deriving DecidableEq, Repr

/-- `JoinPredicate`: a typed join predicate. -/
structure JoinPredicate where
  left : IdentityKey
  right : IdentityKey
  deriving DecidableEq, Repr

/-! ## Reading a fact's fields -/

/-- STATUS.json's id of a status. -/
def statusIdent : Status → String
  | .known => "known"
  | .absent => "absent"
  | .uncertain => "uncertain"

/-- REASONS.json's id of a reason. -/
def reasonIdent : Reason → String
  | .unread => "unread"
  | .ambiguous => "ambiguous"
  | .unsupported => "unsupported"
  | .parseFailed => "parse_failed"
  | .boundExhausted => "bound_exhausted"
  | .missingInput => "missing_input"
  | .incompleteTraversal => "incomplete_traversal"

/-- A fact's field by its TYPES.json name, as a string: `none` for a null field or a name the type does not have. -/
def Fact.get (f : Fact) : String → Option String
  | "id" => some f.id
  | "kind" => some f.kind
  | "status" => some (statusIdent f.status)
  | "reason" => f.reason.map reasonIdent
  | "certificate" => f.certificate
  | "producer" => some f.producer
  | _ => none

/-- The six fixed names: the fixed fields of a fact that `Fact.get` reads. -/
def fixedNames : List String :=
  ["id", "kind", "status", "reason", "certificate", "producer"]

/-- A fact's value of a name, as it carries it: `none` for a name it does not carry. -/
def Fact.value? (f : Fact) (n : String) : Option Value :=
  f.values.lookup n

/-- The read of the predicate test and of the capture: on the six fixed names it is `Fact.get`; on any other name it
is the rendering of the fact's value of that name, `none` where the value is null or the fact carries no such name.
Only `Predicate.holds` and `Fact.capture` read it. -/
def Fact.getV (f : Fact) (n : String) : Option String :=
  if fixedNames.contains n then f.get n else (f.value? n).bind Value.render

/-- A fact's field as a capture: present, null (a nullable fixed field with no value, or a value the fact carries as
null) or omitted (a name the type lacks and the fact does not carry). -/
def Fact.capture (f : Fact) (fl : Field) : Capture :=
  match f.getV fl.name with
  | some v => ⟨fl, v, .present⟩
  | none => ⟨fl, "", if fl.name = "reason" ∨ fl.name = "certificate" ∨ (f.value? fl.name).isSome then .null
      else .omitted⟩

/-- A three-valued answer: a missing operand is unknown, never a negative match (FACT-VOCAB-v1.md:98). -/
inductive Tri where
  | yes | no | unknown
  deriving DecidableEq, Repr

/-- A `cmp` order over two integers. -/
def CmpOp.test : CmpOp → Int → Int → Bool
  | .lt, a, b => decide (a < b)
  | .le, a, b => decide (a ≤ b)
  | .eq, a, b => decide (a = b)
  | .ge, a, b => decide (a ≥ b)
  | .gt, a, b => decide (a > b)

/-- A `cmp` predicate's bound: the integer its `value` is the canonical decimal of, where it is one. -/
def Predicate.bound? (p : Predicate) : Option Int :=
  p.value.toInt?.filter (fun b => String.ofList (intDigits b) == p.value)

/-- Reading: a literal predicate compares the field's text with its value, and a member predicate
looks the field's text up in its set, each yes or no where the field has a text and unknown where it is null or
missing; a cmp predicate compares an integer value with its bound by the order on integers, and is unknown where the
value is null, missing or not an integer, or the predicate has no order or no canonical decimal bound; a type
predicate uses a pinned catalogue K0 does not carry (OPERATORS.json O01 completeness), so the model leaves it
unknown. -/
def Predicate.holds (p : Predicate) (f : Fact) : Tri :=
  match p.kind with
  | .literal =>
    match f.getV p.field.name with
    | some v => if v = p.value then .yes else .no
    | none => .unknown
  | .member =>
    match f.getV p.field.name with
    | some v => if p.set.contains v then .yes else .no
    | none => .unknown
  | .cmp =>
    match f.value? p.field.name, p.op, p.bound? with
    | some (.int n), some o, some b => if o.test n b then .yes else .no
    | _, _, _ => .unknown
  | .type => .unknown

/-- A conjunction of predicates over one fact: `no` when one is `no`, `yes` when all are `yes`, else `unknown`. -/
def allHold (ps : List Predicate) (f : Fact) : Tri :=
  if ps.any (fun p => p.holds f == .no) then .no
  else if ps.all (fun p => p.holds f == .yes) then .yes else .unknown

/-! ## The operators -/

/-- O01 SELECT_MATCH (FACT-VOCAB-v1.md:98): every fact no predicate rejects, in order, with its captures. A fact
with an unknown operand stays a binding (its parent carries its status); only a `no` drops it. -/
def selectMatch (relation : Relation) (predicates : List Predicate) (captures : List Field) : OrderedBindings :=
  ⟨(relation.facts.filter (fun f => allHold predicates f != .no)).map
    (fun f => ⟨f.id, captures.map f.capture⟩)⟩

/-- One identity key over two facts: a locator is never identity; a missing value is unknown. -/
def keyAgrees (l r : Fact) (k : IdentityKey) : Tri :=
  match k.key_type, l.get k.field.name, r.get k.field.name with
  | .locator, _, _ => .unknown
  | _, some a, some b => if a = b then .yes else .no
  | _, _, _ => .unknown

/-- O02 IDENTITY_JOIN (FACT-VOCAB-v1.md:99): each left-right pair no key separates, with both parents as evidence.
A pair every key identifies, of two known facts, is known; a may-resolve pair stays, uncertain `ambiguous`; a pair with
a non-known parent is uncertain with that parent's reason (`unread` when it has none). Reading: the joined fact's id is
`left:right` and its kind the left's (the evaluator stamps the row's `emit`). -/
def identityJoin (left right : Relation) (keys : List IdentityKey) : Relation :=
  ⟨left.facts.flatMap (fun l => (right.facts.filter (fun r => !keys.any (fun k => keyAgrees l r k == .no))).map
    (fun r =>
      let decided := keys.all (fun k => keyAgrees l r k == .yes)
      let known := decided && l.status == .known && r.status == .known
      { id := l.id ++ ":" ++ r.id, kind := l.kind,
        status := if known then .known else .uncertain,
        reason := if known then none
          else if !decided then some .ambiguous
          else some ((l.reason <|> r.reason).getD .unread),
        certificate := none, evidence := [⟨l.id⟩, ⟨r.id⟩], producer := l.producer,
        values := l.values ++ r.values })),
   left.order⟩

/-- Sets one output field; status, reason and evidence are never set (no authority promotion), and a null certificate
stays null. -/
def Fact.set (f : Fact) : String → Option String → Fact
  | "id", some v => { f with id := v }
  | "kind", some v => { f with kind := v }
  | "producer", some v => { f with producer := v }
  | "certificate", v => { f with certificate := v }
  | _, _ => f

/-- One entry's value over the source fact: its field or its literal, exactly one; any other entry sets nothing. -/
def FieldMapEntry.apply (e : FieldMapEntry) (src out : Fact) : Fact :=
  match e.from_field, e.literal with
  | some fl, none => out.set e.out.name (src.get fl.name)
  | none, some v => out.set e.out.name (some v)
  | _, _ => out

/-- O03 PROJECT (FACT-VOCAB-v1.md:100): each fact through the mapping, read from the source fact, in order. -/
def project (facts : Relation) (mapping : FieldMap) : Relation :=
  ⟨facts.facts.map (fun f => mapping.entries.foldl (fun out e => e.apply f out) f), facts.order⟩

/-- A fact's key tuple: its fields' values, `none` where null or absent. -/
def keyOf (key : KeyTuple) (f : Fact) : List (Option String) :=
  key.fields.map (fun fl => f.get fl.name)

/-- One key component before another: an absent value first, then String order. -/
def optLt : Option String → Option String → Bool
  | none, some _ => true
  | some a, some b => decide (a < b)
  | _, _ => false

/-- Key tuples in lexicographic order, reflexive. -/
def keyLe : List (Option String) → List (Option String) → Bool
  | [], _ => true
  | _ :: _, [] => false
  | a :: as, b :: bs => if a = b then keyLe as bs else optLt a b

theorem keyLe_refl : ∀ k, keyLe k k = true
  | [] => rfl
  | a :: as => by simp [keyLe, keyLe_refl as]

/-- Inserts a fact before the first fact whose key is not below its own. -/
def insertByKey (key : KeyTuple) (x : Fact) : List Fact → List Fact
  | [] => [x]
  | y :: ys => if keyLe (keyOf key x) (keyOf key y) then x :: y :: ys else y :: insertByKey key x ys

/-- Insertion sort: an earlier fact is inserted after the later ones are placed, so it lands before every equal one. -/
def sortByKey (key : KeyTuple) : List Fact → List Fact
  | [] => []
  | x :: xs => insertByKey key x (sortByKey key xs)

/-- Reading: an unordered relation's list order is its source order. -/
def RelOrder.declared : RelOrder → DeclaredOrder
  | .source => .source
  | .registration => .registration
  | .precedence => .precedence
  | .witness => .witness
  | .unordered => .source

/-- O04 STABLE_ORDER (FACT-VOCAB-v1.md:101): the facts sorted by the key tuple, ties in their input order. -/
def stableOrder (relation : Relation) (key : KeyTuple) (tie : TiePolicy) : OrderedRelation :=
  ⟨sortByKey key relation.facts, relation.order.declared, key, tie⟩

/-- The distinct values of `k` over a list, in first-occurrence order. -/
def firstKeys (k : Fact → List (Option String)) (fs : List Fact) : List (List (Option String)) :=
  fs.foldl (fun acc f => if acc.contains (k f) then acc else acc ++ [k f]) []

/-- Collapse keeping the first fact of each id; a collapsed duplicate's evidence moves to the one kept. -/
def collapseKeepFirst (fs : List Fact) : List Fact :=
  fs.foldl (fun acc f => if acc.any (·.id == f.id)
    then acc.map (fun g => if g.id == f.id then { g with evidence := g.evidence ++ f.evidence } else g)
    else acc ++ [f]) []

/-- O05 GROUP_SET (FACT-VOCAB-v1.md:102): one group per distinct key value, in first-occurrence order, members in
source order; `collapse_keep_first` collapses equal ids within a group, keeping provenance. -/
def groupSet (relation : Relation) (keys : List IdentityKey) (duplicates : DuplicatePolicy) : Groups :=
  let k := fun (f : Fact) => keys.map (fun ik => f.get ik.field.name)
  ⟨(firstKeys k relation.facts).filterMap (fun v =>
    let ms := relation.facts.filter (fun f => k f == v)
    ms.head?.map (fun rep =>
      ⟨keys.map (fun ik => rep.capture ik.field),
       ⟨match duplicates.policy with
        | .keepAll => ms
        | .collapseKeepFirst => collapseKeepFirst ms, relation.order⟩⟩))⟩

/-- The nodes one step from a frontier along admitted edge kinds, not yet seen, in edge order, each once. -/
def stepFrom (graph : Graph) (kinds : List EdgeKind) (frontier seen : List NodeRef) : List NodeRef :=
  (graph.edges.filter (fun e => frontier.contains e.source && kinds.contains e.kind)).foldl
    (fun acc e => if seen.contains e.target || acc.contains e.target then acc else acc ++ [e.target]) []

/-- `n` expansions from (frontier, seen): the seen nodes and the unexpanded frontier. -/
def walk (graph : Graph) (kinds : List EdgeKind) : Nat → List NodeRef → List NodeRef → List NodeRef × List NodeRef
  | 0, frontier, seen => (seen, frontier)
  | n + 1, frontier, seen =>
    let next := stepFrom graph kinds frontier seen
    if next.isEmpty then (seen, []) else walk graph kinds n next (seen ++ next)

/-- O08 BOUNDED_REACH (FACT-VOCAB-v1.md:105): a cycle-safe walk (stop at seen) from the seeds along the admitted edge
kinds, as many levels as the policy's depth cap and no other bound; with no cap, as many as the graph has edges, which
a finite walk cannot exceed. It is truncated when the last frontier still has an unseen successor: then the frontier is
kept and the coverage is not established. Reading: the visited order is level order for every walk order. The purpose
key selects the policy the row supplies and does not change the walk. -/
def boundedReach (graph : Graph) (seeds : List NodeRef) (edge_kinds : List EdgeKind) (_purpose : PurposeKey)
    (termination : TerminationPolicy) : Reach :=
  let start := seeds.foldl (fun acc s => if acc.contains s then acc else acc ++ [s]) []
  let levels := termination.depth_cap.getD (graph.edges.length + 1)
  let r := walk graph edge_kinds levels start start
  let cut := !(stepFrom graph edge_kinds r.2 r.1).isEmpty
  ⟨r.1, if cut then r.2 else [], cut, if cut then none else some "complete"⟩

/-- Inserts an edge before the first edge at a later position. -/
def insertByPosition (x : CompositionEdge) : List CompositionEdge → List CompositionEdge
  | [] => [x]
  | y :: ys => if x.position ≤ y.position then x :: y :: ys else y :: insertByPosition x ys

/-- O09 ORDERED_COMPOSE (FACT-VOCAB-v1.md:106): one composition fact per edge, in original-position order (ties in
event order), conflicting roots kept side by side. An unknown prefix stays unknown: the fact is uncertain `unread`.
Reading: the fact's id is the child's, its kind is left empty for the evaluator to stamp the row's `emit`, its
producer is the policy, its evidence the parent then the child. The policy names a pinned existing composition rule;
new composition semantics are producer capability, not computed here. -/
def orderedCompose (edges : List CompositionEdge) (policy : CompositionPolicy) : Relation :=
  ⟨(edges.foldr insertByPosition []).map (fun e =>
    { id := e.child.id, kind := "", status := if e.prefix.isSome then .known else .uncertain,
      reason := if e.prefix.isSome then none else some .unread, certificate := none,
      evidence := [e.parent, e.child], producer := policy.policy_ref, values := [] }), .registration⟩

/-- A precedence row over the facts: `yes` when some fact meets every condition, `unknown` when none does but some
fact is not ruled out, else `no`. -/
def PrecedenceRow.fires (row : PrecedenceRow) (facts : List Fact) : Tri :=
  if facts.any (fun f => allHold row.when f == .yes) then .yes
  else if facts.any (fun f => allHold row.when f != .no) then .unknown else .no

/-- The first fact meeting every condition of a row, if any. -/
def PrecedenceRow.witness (row : PrecedenceRow) (facts : List Fact) : Option Fact :=
  facts.find? (fun f => allHold row.when f == .yes)

/-- A withheld decision with the given reason, scoped (reading: the evaluator stamps the stage). -/
def withheldFor (reason : String) (at_ : Option NodeRef) : Decision :=
  ⟨.withheld, none, some ⟨.withheld, reason, none, "", at_, .scoped⟩, none⟩

/-- A firing row's decision; an explicit unknown branch withholds with the row's reason (`unread` when it has none). -/
def PrecedenceRow.decide (row : PrecedenceRow) (w : Option Fact) : Decision :=
  let at_ := w.map (fun f => (⟨f.id⟩ : NodeRef))
  let why := row.reason_ref.getD "unread"
  match row.outcome with
  | .selection => ⟨.selection, some ⟨.row, w.map (·.id), none⟩, none, none⟩
  | .withheld => withheldFor why at_
  | .refused => ⟨.refused, none, some ⟨.refused, why, row.reason_ref, "", at_, .scoped⟩, none⟩
  | .emit => ⟨.emit, none, none, w.map (·.kind)⟩
  | .unknown => withheldFor why at_

/-- The table in rule order: the first row that fires decides; a row that may fire (`unknown`) cannot be skipped, so
it withholds with its reason; no row firing withholds `unread`, never a default-public result. -/
def decideRows (facts : List Fact) : List PrecedenceRow → Decision
  | [] => withheldFor "unread" none
  | row :: rest =>
    match row.fires facts with
    | .yes => row.decide (row.witness facts)
    | .unknown => withheldFor (row.reason_ref.getD "unread") none
    | .no => decideRows facts rest

/-- O12 ORDERED_DECIDE (FACT-VOCAB-v1.md:109): the precedence table in its current rule order over the facts. -/
def orderedDecide (facts : Relation) (table : PrecedenceTable) : Decision :=
  decideRows facts.facts table.rows

/-- O13 DEPENDENCY_PROJECT (FACT-VOCAB-v1.md:110): known parents are positive dependencies; an absent probe is a
negative dependency only when it names one of the supplied certificates (a witness list is not closure), and
otherwise unresolved, as is every uncertain parent or probe; the reads and the certificates are kept as given.
Reading: TYPES.json's Fact carries no frame, so the frame map translates nothing and leaves nothing unresolved. -/
def dependencyProject (parents reads probes : Relation) (certificates : List Certificate) (_frame : FrameMap) :
    Dependencies :=
  let ids := certificates.map (·.id)
  let closed := fun (f : Fact) => f.status == .absent && (f.certificate.map ids.contains).getD false
  ⟨(parents.facts.filter (·.status == .known)).map (fun f => ⟨f.id⟩),
   (probes.facts.filter closed).map (fun f => ⟨f.id⟩),
   reads.facts.map (fun f => ⟨f.id⟩),
   ids.map NodeRef.mk,
   ((parents.facts.filter (·.status == .uncertain)) ++
     probes.facts.filter (fun f => !closed f && f.status != .known)).map (fun f => ⟨f.id⟩)⟩

/-- O06 AGGREGATE (FACT-VOCAB-v1.md:103), the operator alone: it holds no certificate, so it never answers exact from
closure. `count` is the number of known members, a lower bound (exact false); `exists` is true when a known member
witnesses it (exact) and otherwise false, not established; `all` is false when an absent member is a counterexample
(exact) and otherwise true, not established. Uncertain members are not counted and witness nothing (no vacuity
inference from unobserved input). The certificate stays null: the row's gate stamps it (`aggregateAt`). -/
def aggregate (group : Group) (kind : AggregateKind) (domain : DomainRef) : ScalarFact :=
  let ms := group.members.facts
  match kind with
  | .count => ⟨.count, toString (ms.filter (·.status == .known)).length, false, domain, none⟩
  | .exists =>
    let w := ms.any (·.status == .known)
    ⟨.exists, if w then "true" else "false", w, domain, none⟩
  | .all =>
    let c := ms.any (·.status == .absent)
    ⟨.all, if c then "false" else "true", c, domain, none⟩

/-- The disposition an unresolved member reads: withheld with its reason (`unread` when it has none), scoped, at the
member (reading: the evaluator stamps the stage). -/
def withheldAt (f : Fact) : Selection :=
  ⟨.disposition, none, some ⟨.withheld, reasonIdent (f.reason.getD .unread), none, "", some ⟨f.id⟩, .scoped⟩⟩

/-- `first` over the members in order: an absent member is resolved and skipped, the first known member is chosen,
and an uncertain member before it is an unresolved prefix that cannot be skipped. No member chosen is empty. -/
def chooseFirst : List Fact → Selection
  | [] => ⟨.empty, none, none⟩
  | f :: fs =>
    match f.status with
    | .known => ⟨.row, some f.id, none⟩
    | .absent => chooseFirst fs
    | .uncertain => withheldAt f

/-- O07 CHOOSE (FACT-VOCAB-v1.md:104), the operator alone: `first` as `chooseFirst`; `unique` is ambiguous with two
or more known members (uniqueness is not invented), withheld at an uncertain member, the one known member, or empty.
Whether a unique row or an empty selection is produced is the row's gate (`chooseAt`). -/
def choose (group : OrderedGroup) (policy : ChoosePolicy) : Selection :=
  let ms := group.members.facts
  match policy with
  | .first => chooseFirst ms
  | .unique =>
    match ms.filter (·.status == .known), ms.find? (·.status == .uncertain) with
    | _ :: _ :: _, _ => ⟨.ambiguous, none, none⟩
    | _, some f => withheldAt f
    | [k], none => ⟨.row, some k.id, none⟩
    | [], none => ⟨.empty, none, none⟩

/-- O10 DOMAIN_CLOSE (FACT-VOCAB-v1.md:107), the operator alone: the certificate binding the inventory's producer and
snapshot. Reading: its id, options, domain and caps are the row's, stamped at the row's gate (`domainCloseAt`), which
alone decides whether the domain closes; the output stays a Certificate, never "no certificate". -/
def domainClose (inventory : InventoryRef) (_observations _probes : Relation) (_worklist : Worklist) : Certificate :=
  ⟨"", inventory.producer, "", inventory.snapshot, ⟨""⟩, []⟩

/-- A candidate read uncertain with a reason: no certificate, the candidate itself as evidence. -/
def uncertainOf (r : Reason) (c : Fact) : Fact :=
  { c with status := .uncertain, reason := some r, certificate := none, evidence := [⟨c.id⟩] }

/-- A candidate's established absence over a certificate's domain. -/
def absentOf (cert : Certificate) (c : Fact) : Fact :=
  { c with status := .absent, reason := none, certificate := some cert.id, evidence := [⟨c.id⟩]
           producer := cert.producer }

/-- O11 CLOSED_ANTI_JOIN (FACT-VOCAB-v1.md:108), the operator alone, over the certificate the row's gate supplies.
Reading: the candidates are the closed comparison domain's facts; a candidate with a value under the predicate's left
field is matched by another candidate whose right field holds that value. A known match drops it; an uncertain
candidate stays uncertain with its reason, and a locator key (not identity) or a match only through uncertain facts
reads uncertain `ambiguous`; an unmatched candidate is absent with the certificate. -/
def closedAntiJoin (candidates : Relation) (domain : Certificate) (predicate : JoinPredicate) : Relation :=
  ⟨candidates.facts.filterMap (fun c =>
    match c.get predicate.left.field.name with
    | none => none
    | some v =>
      let hits := candidates.facts.filter (fun d => d.id != c.id && d.get predicate.right.field.name == some v)
      if c.status == .uncertain then some (uncertainOf (c.reason.getD .unread) c)
      else if predicate.left.key_type == .locator || predicate.right.key_type == .locator then
        some (uncertainOf .ambiguous c)
      else if hits.any (·.status == .known) then none
      else if hits.any (·.status == .uncertain) then some (uncertainOf .ambiguous c)
      else some (absentOf domain c)), candidates.order⟩

/-! ## The row's closure gate -/

/-- A reading at the row's closure gate: the operator's output, produced, or uncertain with its reason. -/
inductive Gated (α : Type) where
  | produced : α → Gated α
  | uncertain : Reason → Gated α
  deriving DecidableEq, Repr

/-- The closure stratum's certificate for the row's domain, the gate's total lookup: none for a row that does not
require coverage, a row placed before the closure stratum, or a row with no domain; else the first certificate whose
domain is the row's, if one exists. -/
def certFor (row : Row) (certs : List Certificate) : Option Certificate :=
  if row.coverage_required && decide (Stratum.closure.rank ≤ row.phase.rank) then
    match row.domain with
    | some d => certs.find? (fun c => c.domain.id == d)
    | none => none
  else none

/-- An aggregate answer that needs the domain's closure: one not established without it, other than a count the row
does not ask exact (a lower bound). -/
def ScalarFact.needsClosure (row : Row) (s : ScalarFact) : Bool :=
  !s.exact && (s.kind != .count || row.question == .exactCount)

/-- An aggregate answer of the closure-conditional kind: a count, `exists = false` or `all = true`. -/
def ScalarFact.closureAnswer (s : ScalarFact) : Bool :=
  match s.kind with
  | .count => true
  | .exists => s.value == "false"
  | .all => s.value == "true"

/-- O06 at the row's gate: an answer needing closure is produced exact, with the certificate's id, only under the
certificate for the row's domain, when that certificate's domain is the aggregate's and no member is uncertain (an
uncertain member reads its reason); without it the row reads uncertain with its `unknown` reason. -/
def aggregateAt (row : Row) (certs : List Certificate) (group : Group) (kind : AggregateKind) (domain : DomainRef) :
    Gated ScalarFact :=
  let s := aggregate group kind domain
  if s.needsClosure row then
    match certFor row certs with
    | some c =>
      if c.domain = domain then
        match group.members.facts.find? (·.status == .uncertain) with
        | some f => .uncertain (f.reason.getD row.unknown)
        | none => .produced { s with exact := true, certificate := some c.id }
      else .uncertain row.unknown
    | none => .uncertain row.unknown
  else .produced s

/-- A selection that needs the candidate domain's closure: an empty one, or a unique row. -/
def Selection.needsClosure (policy : ChoosePolicy) (s : Selection) : Bool :=
  s.kind == .empty || (policy == .unique && s.kind == .row)

/-- O07 at the row's gate: a unique row or an empty selection is produced only under the certificate for the row's
domain; without it the row reads uncertain with its `unknown` reason. -/
def chooseAt (row : Row) (certs : List Certificate) (group : OrderedGroup) (policy : ChoosePolicy) : Gated Selection :=
  let s := choose group policy
  if s.needsClosure policy then
    match certFor row certs with
    | some _ => .produced s
    | none => .uncertain row.unknown
  else .produced s

/-- Whether a domain closes: the worklist completed without a pending or cap-truncated frontier, at least one
observation (no completion from an empty list), and no observation or probe unresolved. -/
def domainCloses (observations probes : Relation) (worklist : Worklist) : Bool :=
  worklist.pending.isEmpty && !worklist.truncated && !observations.facts.isEmpty &&
    observations.facts.all (·.status != .uncertain) && probes.facts.all (·.status != .uncertain)

/-- O10 at the row's gate: a certificate exists only when the domain closes and the row names its domain; it is the
operator's, with the row's domain as its id and domain, the row's first policy ref as its options (reading) and the
row's cap as its caps. Otherwise no certificate exists: a truncated worklist reads `bound_exhausted`, any other
failure the row's `unknown` reason. -/
def domainCloseAt (row : Row) (inventory : InventoryRef) (observations probes : Relation) (worklist : Worklist) :
    Gated Certificate :=
  match row.domain with
  | some d =>
    if domainCloses observations probes worklist then
      .produced { domainClose inventory observations probes worklist with
        id := d, options_ref := row.policy_refs.headD "", domain := ⟨d⟩, caps := row.cap.toList.map Int.ofNat }
    else .uncertain (if worklist.truncated then .boundExhausted else row.unknown)
  | none => .uncertain row.unknown

/-- O11 at the row's gate: under the certificate for the row's domain, the operator; without it, every candidate
reads uncertain with the row's `unknown` reason, never absent. -/
def closedAntiJoinAt (row : Row) (certs : List Certificate) (candidates : Relation) (predicate : JoinPredicate) :
    Relation :=
  match certFor row certs with
  | some c => closedAntiJoin candidates c predicate
  | none => ⟨candidates.facts.map (uncertainOf row.unknown), candidates.order⟩

/-! ## A kind's declared operands and the read

The model takes the kinds' declarations as an argument. It adds no kind and reads no vocabulary file. An operand's type
and sort are Assure.VocabKinds' (grammar/VocabKinds.lean), not redefined here. -/

/-- One operand a kind declares: its name, its type, whether it is nullable, an optional closed list of words (for a
string operand), its sort (identity, value or note), the count kind it is a copy of, if any, and the kind its value
names, if it holds another fact's id. -/
structure OperandDecl where
  name : String
  type : VocabKinds.OperandType
  nullable : Bool
  enum : Option (List String)
  sort : VocabKinds.OperandSort
  copy_of : Option String
  names_kind : Option String
  deriving DecidableEq, Repr

/-- A kind's declaration: its id, its operands in their declared order, and, for a count kind, the operand that holds
its number. -/
structure KindDecl where
  kind : String
  operands : List OperandDecl
  count : Option String
  deriving DecidableEq, Repr

/-- The names an operand may not take: the six fixed fields and `evidence`. -/
def reservedNames : List String :=
  ["id", "kind", "status", "reason", "certificate", "producer", "evidence"]

/-- A declaration the model admits: no two operands share a name, no operand takes a reserved name, a closed list of
words only on a string operand, and a count kind's number is one of its integer operands. -/
def KindDecl.wellFormed (k : KindDecl) : Bool :=
  decide (k.operands.map (·.name)).Nodup && k.operands.all (fun o => !reservedNames.contains o.name) &&
  k.operands.all (fun o => o.enum.isNone || o.type == .string) &&
  (match k.count with
   | some n => k.operands.any (fun o => o.name == n && o.type == .integer)
   | none => true)

/-- One value against its operand's declaration: in bounds, and null or of the declared type and, where the operand
declares a closed list of words, one of them. -/
def OperandDecl.admits (o : OperandDecl) (v : Value) : Bool :=
  v.inBounds && (v == .null || (v.fits o.type &&
    match o.enum, v with
    | some ws, .str s => ws.contains s
    | _, _ => true))

/-- The read's check of one fact against its kind's declaration, position by position: the fact is of the kind; no
value of an operand that `KindDecl.count` names or that declares a `copy_of` is an integer below zero
(`count_not_below_zero`); its values name exactly the declared operands in their order, each value is admitted by its
operand; on a fact that is known, an operand not declared nullable is not null; on a fact that is not known, every
operand of sort value is null whatever it declares. Identity and notes may stand on a fact that is not known. -/
def Fact.valid (k : KindDecl) (f : Fact) : Bool :=
  f.kind == k.kind &&
  (f.values.zip k.operands).all (fun (p, o) => (k.count != some o.name && o.copy_of.isNone) ||
    (match p.2 with
     | .int n => decide (0 ≤ n)
     | _ => true)) &&
  f.values.map (·.1) == k.operands.map (·.name) &&
  (f.values.zip k.operands).all (fun (p, o) => o.admits p.2 &&
    (f.status != .known || o.nullable || p.2 != .null) &&
    (f.status == .known || o.sort != .value || p.2 == .null))

/-- The declaration of a fact's kind among those handed in: the first that names it. -/
def kindOf (decls : List KindDecl) (f : Fact) : Option KindDecl :=
  decls.find? (·.kind == f.kind)

/-- The declarations handed in are well formed, no kind is declared twice, and every count kind an operand is a copy
of is declared with the one operand that holds its number. -/
def DeclsWellFormed (decls : List KindDecl) : Prop :=
  (∀ k ∈ decls, k.wellFormed = true) ∧ (decls.map (·.kind)).Nodup ∧
  (∀ k ∈ decls, ∀ o ∈ k.operands, ∀ c, o.copy_of = some c → ∃ kc ∈ decls, kc.kind = c ∧ kc.count.isSome = true)

/-- A fact the entry admits: its kind is declared and it is valid under that declaration. -/
def Admits (decls : List KindDecl) (f : Fact) : Prop :=
  ∃ k, kindOf decls f = some k ∧ f.valid k = true

/-- A count fact's number: its value under its kind's count operand, null where it has none. -/
def countValue (decls : List KindDecl) (g : Fact) : Value :=
  match kindOf decls g with
  | some k =>
    match k.count with
    | some n => (g.value? n).getD .null
    | none => .null
  | none => .null

/-- The facts of a kind that a fact's evidence names, among the run's facts. -/
def namedOfKind (facts : List Fact) (f : Fact) (c : String) : List Fact :=
  facts.filter (fun g => g.kind == c && f.evidence.contains ⟨g.id⟩)

/-- The read's check of every copy of a count, position by position: for each operand declared a copy of a count
kind, the fact's evidence names exactly one fact of that kind among the run's facts, and the copy is that fact's
number. -/
def Fact.copiesHold (decls : List KindDecl) (facts : List Fact) (k : KindDecl) (f : Fact) : Bool :=
  (f.values.zip k.operands).all (fun (p, o) =>
    match o.copy_of with
    | some c =>
      match namedOfKind facts f c with
      | [g] => p.2 == countValue decls g
      | _ => false
    | none => true)

/-- A fact the read admits from a facts document: one of the document's facts, admitted by the entry, every copy it
carries its count. -/
def ReadAdmits (decls : List KindDecl) (facts : List Fact) (f : Fact) : Prop :=
  f ∈ facts ∧ ∃ k, kindOf decls f = some k ∧ f.valid k = true ∧ f.copiesHold decls facts k = true

/-! ## The laws -/

/-- Inserting a fact whose key is not `c` leaves the facts with key `c` as they were. -/
theorem filter_insert_other (key : KeyTuple) (c : List (Option String)) (x : Fact) (hx : keyOf key x ≠ c) :
    ∀ l, (insertByKey key x l).filter (fun g => decide (keyOf key g = c)) = l.filter (fun g => decide (keyOf key g = c))
  | [] => by simp [insertByKey, hx]
  | y :: ys => by
    unfold insertByKey
    split
    · simp [hx]
    · simp only [List.filter_cons]
      rw [filter_insert_other key c x hx ys]

/-- Inserting a fact whose key is `c` puts it before every fact with key `c`. -/
theorem filter_insert_same (key : KeyTuple) (c : List (Option String)) (x : Fact) (hx : keyOf key x = c) :
    ∀ l, (insertByKey key x l).filter (fun g => decide (keyOf key g = c)) =
      x :: l.filter (fun g => decide (keyOf key g = c))
  | [] => by simp [insertByKey, hx]
  | y :: ys => by
    unfold insertByKey
    split
    · simp [hx]
    · rename_i h
      have hy : keyOf key y ≠ c := by
        intro e
        apply h
        rw [hx, ← e]
        exact keyLe_refl _
      simp only [List.filter_cons, hy, decide_false]
      rw [filter_insert_same key c x hx ys]
      simp

/-- Sorting keeps the sub-list of the facts with any one key exactly as it was. -/
theorem sortByKey_filter (key : KeyTuple) (c : List (Option String)) :
    ∀ l, (sortByKey key l).filter (fun g => decide (keyOf key g = c)) = l.filter (fun g => decide (keyOf key g = c))
  | [] => rfl
  | x :: xs => by
    simp only [sortByKey]
    by_cases hx : keyOf key x = c
    · rw [filter_insert_same key c x hx, sortByKey_filter key c xs]
      simp [hx]
    · rw [filter_insert_other key c x hx, sortByKey_filter key c xs]
      simp [hx]

/-- STABLE_ORDER keeps ties: two facts equal under the key tuple, in that relative order in the input, are in that
relative order in the output. -/
theorem stable_order_keeps_ties (relation : Relation) (key : KeyTuple) (tie : TiePolicy) (a b : Fact)
    (hab : keyOf key a = keyOf key b) (h : List.Sublist [a, b] relation.facts) :
    List.Sublist [a, b] (stableOrder relation key tie).facts := by
  have hf := List.Sublist.filter (fun g => decide (keyOf key g = keyOf key a)) h
  rw [← sortByKey_filter key (keyOf key a) relation.facts] at hf
  have hab' : List.filter (fun g => decide (keyOf key g = keyOf key a)) [a, b] = [a, b] := by
    simp [hab]
  rw [hab'] at hf
  exact hf.trans List.filter_sublist

/-- An expansion step from an empty frontier reaches nothing. -/
theorem stepFrom_nil (graph : Graph) (kinds : List EdgeKind) (seen : List NodeRef) :
    stepFrom graph kinds [] seen = [] := by
  unfold stepFrom
  rw [List.filter_eq_nil_iff.mpr (by simp)]
  rfl

/-- BOUNDED_REACH: a truncated walk never reads complete, and its frontier is not empty. -/
theorem bounded_reach_truncation_is_not_empty (graph : Graph) (seeds : List NodeRef) (edge_kinds : List EdgeKind)
    (purpose : PurposeKey) (termination : TerminationPolicy)
    (h : (boundedReach graph seeds edge_kinds purpose termination).truncated = true) :
    (boundedReach graph seeds edge_kinds purpose termination).coverage ≠ some "complete" ∧
    (boundedReach graph seeds edge_kinds purpose termination).frontier ≠ [] := by
  simp only [boundedReach] at h ⊢
  generalize walk graph edge_kinds _ _ _ = r at h ⊢
  refine ⟨by simp [h], ?_⟩
  simp only [h, ite_true]
  intro e
  rw [e, stepFrom_nil] at h
  simp at h

/-- AGGREGATE at the row's gate: an exact answer of the closure-conditional kind (a count, `exists = false`,
`all = true`) is produced only under the certificate for the row's domain, which is the aggregate's domain and whose id
it carries; and without that certificate an answer needing closure reads uncertain with the row's `unknown` reason. -/
theorem aggregate_exact_needs_closure (row : Row) (certs : List Certificate) (group : Group) (kind : AggregateKind)
    (domain : DomainRef) :
    (∀ s, aggregateAt row certs group kind domain = .produced s → s.exact = true → s.closureAnswer = true →
      ∃ c, certFor row certs = some c ∧ c.domain = domain ∧ s.certificate = some c.id) ∧
    (certFor row certs = none → (aggregate group kind domain).needsClosure row = true →
      aggregateAt row certs group kind domain = .uncertain row.unknown) := by
  constructor
  · intro s h hx hc
    simp only [aggregateAt] at h
    split at h
    · split at h
      · rename_i c hcert
        split at h
        · rename_i hdom
          split at h
          · cases h
          · cases h
            exact ⟨c, hcert, hdom, rfl⟩
        · cases h
      · cases h
    · cases h
      cases kind <;> simp_all [aggregate, ScalarFact.closureAnswer]
  · intro hn hneed
    simp [aggregateAt, hneed, hn]

/-- CHOOSE at the row's gate reads a unique row only under the certificate for the row's domain. -/
theorem choose_unique_needs_closed_domain (row : Row) (certs : List Certificate) (group : OrderedGroup) (s : Selection)
    (h : chooseAt row certs group .unique = .produced s) (hs : s.kind = .row) : ∃ c, certFor row certs = some c := by
  simp only [chooseAt] at h
  split at h
  · split at h
    · exact ⟨_, by assumption⟩
    · cases h
  · rename_i hn
    cases h
    simp [Selection.needsClosure, hs] at hn

/-- CLOSED_ANTI_JOIN at the row's gate, without the certificate for the row's domain, reads every fact uncertain,
never absent. -/
theorem anti_join_unknown_without_certificate (row : Row) (certs : List Certificate) (candidates : Relation)
    (predicate : JoinPredicate) (h : certFor row certs = none) :
    ∀ f ∈ (closedAntiJoinAt row certs candidates predicate).facts, f.status = .uncertain := by
  intro f hf
  simp only [closedAntiJoinAt, h, List.mem_map] at hf
  obtain ⟨c, _, rfl⟩ := hf
  rfl

/-- Each operator, and each closure operator at the row's gate, is a function of its inputs: equal inputs give equal
outputs. -/
theorem deterministic :
    (∀ a₁ a₂ b₁ b₂ c₁ c₂, a₁ = a₂ → b₁ = b₂ → c₁ = c₂ →
      selectMatch a₁ b₁ c₁ = selectMatch a₂ b₂ c₂) ∧
    (∀ a₁ a₂ b₁ b₂ c₁ c₂, a₁ = a₂ → b₁ = b₂ → c₁ = c₂ →
      identityJoin a₁ b₁ c₁ = identityJoin a₂ b₂ c₂) ∧
    (∀ a₁ a₂ b₁ b₂, a₁ = a₂ → b₁ = b₂ →
      project a₁ b₁ = project a₂ b₂) ∧
    (∀ a₁ a₂ b₁ b₂ c₁ c₂, a₁ = a₂ → b₁ = b₂ → c₁ = c₂ →
      stableOrder a₁ b₁ c₁ = stableOrder a₂ b₂ c₂) ∧
    (∀ a₁ a₂ b₁ b₂ c₁ c₂, a₁ = a₂ → b₁ = b₂ → c₁ = c₂ →
      groupSet a₁ b₁ c₁ = groupSet a₂ b₂ c₂) ∧
    (∀ a₁ a₂ b₁ b₂ c₁ c₂, a₁ = a₂ → b₁ = b₂ → c₁ = c₂ →
      aggregate a₁ b₁ c₁ = aggregate a₂ b₂ c₂) ∧
    (∀ a₁ a₂ b₁ b₂, a₁ = a₂ → b₁ = b₂ →
      choose a₁ b₁ = choose a₂ b₂) ∧
    (∀ a₁ a₂ b₁ b₂ c₁ c₂ d₁ d₂ e₁ e₂, a₁ = a₂ → b₁ = b₂ → c₁ = c₂ → d₁ = d₂ → e₁ = e₂ →
      boundedReach a₁ b₁ c₁ d₁ e₁ = boundedReach a₂ b₂ c₂ d₂ e₂) ∧
    (∀ a₁ a₂ b₁ b₂, a₁ = a₂ → b₁ = b₂ →
      orderedCompose a₁ b₁ = orderedCompose a₂ b₂) ∧
    (∀ a₁ a₂ b₁ b₂ c₁ c₂ d₁ d₂, a₁ = a₂ → b₁ = b₂ → c₁ = c₂ → d₁ = d₂ →
      domainClose a₁ b₁ c₁ d₁ = domainClose a₂ b₂ c₂ d₂) ∧
    (∀ a₁ a₂ b₁ b₂ c₁ c₂, a₁ = a₂ → b₁ = b₂ → c₁ = c₂ →
      closedAntiJoin a₁ b₁ c₁ = closedAntiJoin a₂ b₂ c₂) ∧
    (∀ a₁ a₂ b₁ b₂, a₁ = a₂ → b₁ = b₂ →
      orderedDecide a₁ b₁ = orderedDecide a₂ b₂) ∧
    (∀ a₁ a₂ b₁ b₂ c₁ c₂ d₁ d₂ e₁ e₂, a₁ = a₂ → b₁ = b₂ → c₁ = c₂ → d₁ = d₂ → e₁ = e₂ →
      dependencyProject a₁ b₁ c₁ d₁ e₁ = dependencyProject a₂ b₂ c₂ d₂ e₂) ∧
    (∀ a₁ a₂ b₁ b₂ c₁ c₂ d₁ d₂ e₁ e₂, a₁ = a₂ → b₁ = b₂ → c₁ = c₂ → d₁ = d₂ → e₁ = e₂ →
      aggregateAt a₁ b₁ c₁ d₁ e₁ = aggregateAt a₂ b₂ c₂ d₂ e₂) ∧
    (∀ a₁ a₂ b₁ b₂ c₁ c₂ d₁ d₂, a₁ = a₂ → b₁ = b₂ → c₁ = c₂ → d₁ = d₂ →
      chooseAt a₁ b₁ c₁ d₁ = chooseAt a₂ b₂ c₂ d₂) ∧
    (∀ a₁ a₂ b₁ b₂ c₁ c₂ d₁ d₂ e₁ e₂, a₁ = a₂ → b₁ = b₂ → c₁ = c₂ → d₁ = d₂ → e₁ = e₂ →
      domainCloseAt a₁ b₁ c₁ d₁ e₁ = domainCloseAt a₂ b₂ c₂ d₂ e₂) ∧
    (∀ a₁ a₂ b₁ b₂ c₁ c₂ d₁ d₂, a₁ = a₂ → b₁ = b₂ → c₁ = c₂ → d₁ = d₂ →
      closedAntiJoinAt a₁ b₁ c₁ d₁ = closedAntiJoinAt a₂ b₂ c₂ d₂) := by
  repeat' apply And.intro
  all_goals
    intros
    subst_vars
    rfl

/-! ## The laws of values and predicates -/

/-- The digits of a natural number, read back. -/
def readDigits (cs : List Char) : Nat :=
  cs.foldl (fun acc c => 10 * acc + (c.toNat - 48)) 0

theorem readDigits_toDigits (n : Nat) : readDigits (Nat.toDigits 10 n) = n := by
  induction n using Nat.strongRecOn with
  | _ n ih =>
    rw [Nat.toDigits_eq_ite (by decide)]
    split
    · rename_i h
      simp [readDigits, Nat.toNat_digitChar_of_lt_ten h]
    · rename_i h
      have hlt : n / 10 < n := Nat.div_lt_self (by omega) (by decide)
      have ih' := ih (n / 10) hlt
      simp only [readDigits, List.foldl_append, List.foldl_cons, List.foldl_nil] at ih' ⊢
      rw [ih', Nat.toNat_digitChar_of_lt_ten (Nat.mod_lt _ (by decide))]
      omega

theorem toDigits_injective {a b : Nat} (h : Nat.toDigits 10 a = Nat.toDigits 10 b) : a = b := by
  rw [← readDigits_toDigits a, ← readDigits_toDigits b, h]

theorem minus_not_mem_toDigits (n : Nat) : '-' ∉ Nat.toDigits 10 n := by
  intro h
  have := Nat.isDigit_of_mem_toDigits (by decide) (by decide) h
  simp at this

theorem intDigits_injective {a b : Int} (h : intDigits a = intDigits b) : a = b := by
  unfold intDigits at h
  split at h <;> split at h
  · simp only [List.cons.injEq, true_and] at h
    have := toDigits_injective h
    omega
  · rename_i _ hb
    have : '-' ∈ Nat.toDigits 10 b.natAbs := by rw [← h]; simp
    exact absurd this (minus_not_mem_toDigits _)
  · rename_i ha _
    have : '-' ∈ Nat.toDigits 10 a.natAbs := by rw [h]; simp
    exact absurd this (minus_not_mem_toDigits _)
  · have := toDigits_injective h
    omega

/-- A rendering is injective within a type: two values of one declared type with one rendering are one value. -/
theorem render_injective_within_type (a b : Value) (t : VocabKinds.OperandType) (ha : a.fits t = true)
    (hb : b.fits t = true) (h : a.render = b.render) : a = b := by
  cases a <;> cases b <;> cases t <;> simp only [Value.fits, Bool.false_eq_true] at ha hb <;>
    simp only [Value.render, Option.some.injEq] at h
  all_goals first
    | rw [h]
    | rw [intDigits_injective (String.ofList_injective h)]
    | (rename_i x y; cases x <;> cases y <;> simp_all)

/-- On the six fixed names `Fact.getV` is `Fact.get`. -/
theorem get_fixed (f : Fact) (n : String) (hn : n ∈ fixedNames) : f.getV n = f.get n := by
  simp [Fact.getV, hn]

/-- On any other name, outside `evidence`, `Fact.getV` is the rendering of the fact's value of that name. -/
theorem get_value (f : Fact) (n : String) (hn : n ∉ reservedNames) : f.getV n = (f.value? n).bind Value.render := by
  have : n ∉ fixedNames := by
    intro h
    apply hn
    simp only [fixedNames, reservedNames, List.mem_cons, List.not_mem_nil, or_false] at h ⊢
    rcases h with h | h | h | h | h | h <;> simp [h]
  simp [Fact.getV, this]

/-- `Predicate.holds` is total: every predicate reads yes, no or unknown on every fact. -/
theorem holds_total (p : Predicate) (f : Fact) :
    p.holds f = .yes ∨ p.holds f = .no ∨ p.holds f = .unknown := by
  cases h : p.holds f <;> simp

/-- On a value operand, a literal or member predicate reads unknown exactly when the value is null or the field is
missing, and then never yes and never no; and a member predicate reads yes exactly when the value's rendering is in
its set. -/
theorem holds_value_operand (p : Predicate) (f : Fact) (hn : p.field.name ∉ reservedNames)
    (hk : p.kind = .literal ∨ p.kind = .member) :
    (p.holds f = .unknown ↔ (f.value? p.field.name = none ∨ f.value? p.field.name = some .null)) ∧
    (p.kind = .member → (p.holds f = .yes ↔ ∃ v s, f.value? p.field.name = some v ∧ v.render = some s ∧ s ∈ p.set)) := by
  have hg := get_value f p.field.name hn
  constructor
  · rcases hk with hk | hk <;>
    · simp only [Predicate.holds, hk, hg]
      cases hv : f.value? p.field.name with
      | none => simp
      | some v =>
        cases v <;> simp only [Value.render, Option.bind_some] <;> (repeat' split) <;> simp
  · intro hm
    simp only [Predicate.holds, hm, hg]
    cases hv : f.value? p.field.name with
    | none => simp
    | some v =>
      cases hr : v.render with
      | none => simp [hr]
      | some s => simp [hr]

/-- A `cmp` predicate reads as the order on integers: with its order and a canonical decimal bound, on an integer
value it reads yes exactly when the order holds and no otherwise; on a null value or a missing field it reads
unknown. -/
theorem cmp_reads_int_order (p : Predicate) (f : Fact) (o : CmpOp) (b : Int) (hk : p.kind = .cmp)
    (ho : p.op = some o) (hb : p.bound? = some b) :
    (∀ n, f.value? p.field.name = some (.int n) → p.holds f = if o.test n b then .yes else .no) ∧
    (f.value? p.field.name = none → p.holds f = .unknown) ∧
    (f.value? p.field.name = some .null → p.holds f = .unknown) := by
  refine ⟨fun n hv => ?_, fun hv => ?_, fun hv => ?_⟩ <;> simp [Predicate.holds, hk, ho, hb, hv]

/-- A type predicate reads unknown. -/
theorem type_unknown (p : Predicate) (f : Fact) (hk : p.kind = .type) : p.holds f = .unknown := by
  simp [Predicate.holds, hk]

/-- A position of a zip whose checks all pass: every operand of the declaration has the pair at its position. -/
theorem zip_all_operand {P : (String × Value) × OperandDecl → Bool} :
    ∀ (vs : List (String × Value)) (os : List OperandDecl), vs.map (·.1) = os.map (·.name) →
      (vs.zip os).all P = true → ∀ o ∈ os, ∃ v, (o.name, v) ∈ vs ∧ P ((o.name, v), o) = true
  | [], [], _, _, o, ho => by simp at ho
  | [], _ :: _, h, _, _, _ => by simp at h
  | _ :: _, [], h, _, _, _ => by simp at h
  | (n, v) :: vs, o' :: os, h, hall, o, ho => by
    simp only [List.map_cons, List.cons.injEq] at h
    simp only [List.zip_cons_cons, List.all_cons, Bool.and_eq_true] at hall
    rcases List.mem_cons.mp ho with rfl | ho'
    · refine ⟨v, ?_, ?_⟩
      · rw [← h.1]; exact List.mem_cons_self
      · rw [← h.1]; exact hall.1
    · obtain ⟨w, hw, hp⟩ := zip_all_operand vs os h.2 hall.2 o ho'
      exact ⟨w, List.mem_cons_of_mem _ hw, hp⟩

/-- A pair of a zip whose checks all pass has its operand of the same name beside it. -/
theorem zip_all_pair {P : (String × Value) × OperandDecl → Bool} :
    ∀ (vs : List (String × Value)) (os : List OperandDecl), vs.map (·.1) = os.map (·.name) →
      (vs.zip os).all P = true → ∀ p ∈ vs, ∃ o ∈ os, o.name = p.1 ∧ P (p, o) = true
  | [], _, _, _, p, hp => by simp at hp
  | _ :: _, [], h, _, _, _ => by simp at h
  | q :: vs, o' :: os, h, hall, p, hp => by
    simp only [List.map_cons, List.cons.injEq] at h
    simp only [List.zip_cons_cons, List.all_cons, Bool.and_eq_true] at hall
    rcases List.mem_cons.mp hp with rfl | hp'
    · exact ⟨o', List.mem_cons_self, h.1.symm, hall.1⟩
    · obtain ⟨o, ho, hn, hP⟩ := zip_all_pair vs os h.2 hall.2 p hp'
      exact ⟨o, List.mem_cons_of_mem _ ho, hn, hP⟩

/-- Two operands of one name, in a declaration whose names are distinct, are one operand. -/
theorem operand_of_name : ∀ (os : List OperandDecl), (os.map (·.name)).Nodup →
    ∀ a ∈ os, ∀ b ∈ os, a.name = b.name → a = b
  | [], _, _, ha, _, _, _ => by simp at ha
  | o :: os, hnd, a, ha, b, hb, h => by
    simp only [List.map_cons, List.nodup_cons] at hnd
    rcases List.mem_cons.mp ha with ha' | ha' <;> rcases List.mem_cons.mp hb with hb' | hb'
    · rw [ha', hb']
    · exact absurd (List.mem_map.mpr ⟨b, hb', by rw [← h, ha']⟩) hnd.1
    · exact absurd (List.mem_map.mpr ⟨a, ha', by rw [h, hb']⟩) hnd.1
    · exact operand_of_name os hnd.2 a ha' b hb' h

/-- **`gap_values_null`**: for every fact `f` the entry admits, of kind `k`: if `f.status` is not `known`, then every
pair `(n, v)` of `f.values` with `n` an operand of sort value of `k` has `v = null`. The declarations are a hypothesis:
they are well formed (`DeclsWellFormed`). -/
theorem gap_values_null (decls : List KindDecl) (f : Fact) (k : KindDecl) (hd : DeclsWellFormed decls)
    (hadm : kindOf decls f = some k ∧ f.valid k = true) (hs : f.status ≠ .known) :
    ∀ n v, (n, v) ∈ f.values → (∃ o ∈ k.operands, o.name = n ∧ o.sort = .value) → v = .null := by
  intro n v hm hval
  have hwf := hd.1 k (List.mem_of_find?_eq_some hadm.1)
  simp only [KindDecl.wellFormed, Bool.and_eq_true, decide_eq_true_eq] at hwf
  have ha := hadm.2
  simp only [Fact.valid, Bool.and_eq_true, beq_iff_eq] at ha
  obtain ⟨⟨_, hnames⟩, hall⟩ := ha
  obtain ⟨o, ho, hon, hP⟩ := zip_all_pair f.values k.operands hnames hall (n, v) hm
  obtain ⟨o', ho', hon', hsort⟩ := hval
  have heq : o = o' := operand_of_name k.operands hwf.1.1.1 o ho o' ho' (hon.trans hon'.symm)
  subst heq
  simp only [Bool.and_eq_true, Bool.or_eq_true, beq_iff_eq, bne_iff_ne, ne_eq] at hP
  rcases hP.2 with (h | h) | h
  · exact absurd h hs
  · exact absurd hsort h
  · exact h

/-- Among well-formed declarations, on a fact the entry admits that is known, every pair `(n, v)` of its values with
`n` an operand of its kind not declared nullable has `v` not null. -/
theorem known_values_not_null (decls : List KindDecl) (f : Fact) (k : KindDecl) (hd : DeclsWellFormed decls)
    (hadm : kindOf decls f = some k ∧ f.valid k = true) (hs : f.status = .known) :
    ∀ n v, (n, v) ∈ f.values → (∃ o ∈ k.operands, o.name = n ∧ o.nullable = false) → v ≠ .null := by
  intro n v hm hnn
  have hwf := hd.1 k (List.mem_of_find?_eq_some hadm.1)
  simp only [KindDecl.wellFormed, Bool.and_eq_true, decide_eq_true_eq] at hwf
  have ha := hadm.2
  simp only [Fact.valid, Bool.and_eq_true, beq_iff_eq] at ha
  obtain ⟨⟨_, hnames⟩, hall⟩ := ha
  obtain ⟨o, ho, hon, hP⟩ := zip_all_pair f.values k.operands hnames hall (n, v) hm
  obtain ⟨o', ho', hon', hnul⟩ := hnn
  have heq : o = o' := operand_of_name k.operands hwf.1.1.1 o ho o' ho' (hon.trans hon'.symm)
  subst heq
  simp only [Bool.and_eq_true, Bool.or_eq_true, bne_iff_ne, ne_eq] at hP
  rcases hP.1.2 with (h | h) | h
  · exact absurd hs h
  · rw [hnul] at h; cases h
  · exact h

/-- A name a fact carries once is looked up to its value. -/
theorem lookup_of_mem_nodup : ∀ (vs : List (String × Value)) (n : String) (v : Value),
    (vs.map (·.1)).Nodup → (n, v) ∈ vs → vs.lookup n = some v
  | [], _, _, _, h => by simp at h
  | (m, w) :: vs, n, v, hnd, h => by
    simp only [List.map_cons, List.nodup_cons] at hnd
    rcases List.mem_cons.mp h with h | h
    · cases h; simp [List.lookup]
    · have hne : m ≠ n := by
        intro e; subst e
        exact hnd.1 (List.mem_map.mpr ⟨(m, v), h, rfl⟩)
      simp only [List.lookup]
      have : (n == m) = false := by simp [Ne.symm hne]
      rw [this]
      exact lookup_of_mem_nodup vs n v hnd.2 h

/-- **`copy_is_its_count`**: among well-formed declarations, for every fact `f` the read admits, of kind `k`, and every
operand `n` of `k` declared a copy of count kind `c`: `f.evidence` names exactly one fact `g` of kind `c` among the
run's facts, and the value of `n` in `f` equals the value of `g` (null where `g` has none). -/
theorem copy_is_its_count (decls : List KindDecl) (facts : List Fact) (f : Fact) (k : KindDecl)
    (hd : DeclsWellFormed decls) (hk : kindOf decls f = some k) (hv : f.valid k = true)
    (hc : f.copiesHold decls facts k = true) :
    ∀ o ∈ k.operands, ∀ c, o.copy_of = some c →
      ∃ g, g ∈ facts ∧ g.kind = c ∧ f.evidence.contains ⟨g.id⟩ = true ∧
        (∀ g' ∈ facts, g'.kind = c → f.evidence.contains ⟨g'.id⟩ = true → g' = g) ∧
        f.value? o.name = some (countValue decls g) := by
  intro o ho c hcopy
  have hkm : k ∈ decls := List.mem_of_find?_eq_some hk
  have hwf := hd.1 k hkm
  simp only [KindDecl.wellFormed, Bool.and_eq_true, decide_eq_true_eq] at hwf
  simp only [Fact.valid, Bool.and_eq_true, beq_iff_eq] at hv
  obtain ⟨⟨_, hnames⟩, _⟩ := hv
  obtain ⟨v, hvm, hP⟩ := zip_all_operand f.values k.operands hnames hc o ho
  simp only [hcopy] at hP
  split at hP
  · rename_i g hg
    have hgm : g ∈ namedOfKind facts f c := by rw [hg]; exact List.mem_singleton_self g
    simp only [namedOfKind, List.mem_filter, Bool.and_eq_true, beq_iff_eq] at hgm
    refine ⟨g, hgm.1, hgm.2.1, hgm.2.2, ?_, ?_⟩
    · intro g' hg' hgk hge
      have : g' ∈ namedOfKind facts f c := by
        simp only [namedOfKind, List.mem_filter, Bool.and_eq_true, beq_iff_eq]
        exact ⟨hg', hgk, hge⟩
      rw [hg] at this
      exact List.mem_singleton.mp this
    · have hnd : (f.values.map (·.1)).Nodup := by rw [hnames]; exact hwf.1.1.1
      have := lookup_of_mem_nodup f.values o.name v hnd hvm
      simp only [beq_iff_eq] at hP
      rw [Fact.value?, this, hP]
  · cases hP

/-- A pair a lookup finds is one of the pairs. -/
theorem mem_of_lookup (vs : List (String × Value)) (n : String) (v : Value) (h : vs.lookup n = some v) :
    (n, v) ∈ vs := by
  obtain ⟨l₁, l₂, rfl, -⟩ := List.lookup_eq_some_iff.mp h
  simp

/-- **`count_not_below_zero`**: for every fact `f` the entry admits, of kind `k`, among well-formed declarations: the
value in `f` of an operand of `k` that `k.count` names, or that is declared a copy of a count kind, is never an integer
below zero; and `countValue decls f`, where it is an integer, is not below zero. -/
theorem count_not_below_zero (decls : List KindDecl) (f : Fact) (k : KindDecl) (hd : DeclsWellFormed decls)
    (hadm : kindOf decls f = some k ∧ f.valid k = true) :
    (∀ o ∈ k.operands, (k.count = some o.name ∨ o.copy_of.isSome = true) →
      ∀ n : Int, f.value? o.name = some (.int n) → 0 ≤ n) ∧
    (∀ n : Int, countValue decls f = .int n → 0 ≤ n) := by
  have hwf := hd.1 k (List.mem_of_find?_eq_some hadm.1)
  simp only [KindDecl.wellFormed, Bool.and_eq_true, decide_eq_true_eq] at hwf
  have ha := hadm.2
  simp only [Fact.valid, Bool.and_eq_true, beq_iff_eq] at ha
  obtain ⟨⟨⟨_, hz⟩, hnames⟩, _⟩ := ha
  have h1 : ∀ o ∈ k.operands, (k.count = some o.name ∨ o.copy_of.isSome = true) →
      ∀ n : Int, f.value? o.name = some (.int n) → 0 ≤ n := by
    intro o ho hc n hv
    have hm := mem_of_lookup f.values o.name (.int n) hv
    obtain ⟨o', ho', hon', hP⟩ := zip_all_pair f.values k.operands hnames hz (o.name, .int n) hm
    have heq : o' = o := operand_of_name k.operands hwf.1.1.1 o' ho' o ho hon'
    subst heq
    simp only [Bool.or_eq_true, Bool.and_eq_true, bne_iff_ne, ne_eq, Option.isNone_iff_eq_none,
      decide_eq_true_eq] at hP
    rcases hP with ⟨hn1, hn2⟩ | h
    · rcases hc with hc | hc
      · exact absurd hc hn1
      · rw [hn2] at hc; cases hc
    · exact h
  refine ⟨h1, fun n hn => ?_⟩
  simp only [countValue, hadm.1] at hn
  cases hcount : k.count with
  | none => rw [hcount] at hn; cases hn
  | some c =>
    rw [hcount] at hn
    simp only at hn
    cases hv : f.value? c with
    | none => rw [hv] at hn; cases hn
    | some v =>
      rw [hv] at hn
      simp only [Option.getD_some] at hn
      subst hn
      have hany := hwf.2
      rw [hcount] at hany
      simp only [List.any_eq_true, Bool.and_eq_true, beq_iff_eq] at hany
      obtain ⟨o, ho, hon, -⟩ := hany
      subst hon
      exact h1 o ho (Or.inl hcount) n hv

/-- Among well-formed declarations, on an admitted fact that is not known, a predicate on an operand of sort value
reads unknown. -/
theorem gap_test_unknown (decls : List KindDecl) (f : Fact) (k : KindDecl) (p : Predicate)
    (hd : DeclsWellFormed decls) (hadm : kindOf decls f = some k ∧ f.valid k = true) (hs : f.status ≠ .known)
    (hid : ∃ o ∈ k.operands, o.name = p.field.name ∧ o.sort = .value) : p.holds f = .unknown := by
  have hn : p.field.name ∉ reservedNames := by
    have hwf := hd.1 k (List.mem_of_find?_eq_some hadm.1)
    simp only [KindDecl.wellFormed, Bool.and_eq_true, decide_eq_true_eq, List.all_eq_true, Bool.not_eq_true'] at hwf
    obtain ⟨o, ho, hon, -⟩ := hid
    have := hwf.1.1.2 o ho
    rw [hon] at this
    simpa using this
  have hnull : f.value? p.field.name = none ∨ f.value? p.field.name = some .null := by
    cases h : f.value? p.field.name with
    | none => exact Or.inl rfl
    | some v =>
      right
      have hm : (p.field.name, v) ∈ f.values := mem_of_lookup f.values p.field.name v h
      rw [gap_values_null decls f k hd hadm hs p.field.name v hm hid]
  have hg := get_value f p.field.name hn
  cases hkind : p.kind with
  | literal => exact ((holds_value_operand p f hn (Or.inl hkind)).1).mpr hnull
  | member => exact ((holds_value_operand p f hn (Or.inr hkind)).1).mpr hnull
  | «type» => exact type_unknown p f hkind
  | cmp =>
    simp only [Predicate.holds, hkind]
    rcases hnull with h | h <;> simp [h]

/-- A literal or member predicate never reads yes across types: among well-formed declarations, on an admitted fact,
where it reads yes on a declared operand, the fact's value of that operand is of the operand's declared type. -/
theorem yes_within_type (decls : List KindDecl) (f : Fact) (k : KindDecl) (p : Predicate) (o : OperandDecl)
    (hd : DeclsWellFormed decls) (hadm : kindOf decls f = some k ∧ f.valid k = true) (ho : o ∈ k.operands)
    (hon : o.name = p.field.name) (hk : p.kind = .literal ∨ p.kind = .member) (hy : p.holds f = .yes) :
    ∃ v, f.value? p.field.name = some v ∧ v.fits o.type = true := by
  have hwf := hd.1 k (List.mem_of_find?_eq_some hadm.1)
  simp only [KindDecl.wellFormed, Bool.and_eq_true, decide_eq_true_eq, List.all_eq_true, Bool.not_eq_true'] at hwf
  have hn : p.field.name ∉ reservedNames := by
    have := hwf.1.1.2 o ho
    rw [hon] at this
    simpa using this
  have ha := hadm.2
  simp only [Fact.valid, Bool.and_eq_true, beq_iff_eq] at ha
  obtain ⟨⟨_, hnames⟩, hall⟩ := ha
  obtain ⟨v, hvm, hP⟩ := zip_all_operand f.values k.operands hnames hall o ho
  have hnd : (f.values.map (·.1)).Nodup := by rw [hnames]; exact hwf.1.1.1
  have hv : f.value? p.field.name = some v := by
    rw [← hon]; exact lookup_of_mem_nodup f.values o.name v hnd hvm
  refine ⟨v, hv, ?_⟩
  have hnn : v ≠ .null := by
    intro e
    have hu := ((holds_value_operand p f hn hk).1).mpr (Or.inr (by rw [hv, e]))
    rw [hy] at hu
    cases hu
  simp only [OperandDecl.admits, Bool.and_eq_true, Bool.or_eq_true, beq_iff_eq] at hP
  rcases hP.1.1.2 with h | h
  · exact absurd h hnn
  · exact h.1

/-- Among well-formed declarations, a literal predicate on a declared operand that reads yes on two admitted facts of
one kind reads it on one value. -/
theorem literal_yes_one_value (decls : List KindDecl) (f g : Fact) (k : KindDecl) (p : Predicate) (o : OperandDecl)
    (hd : DeclsWellFormed decls) (hf : kindOf decls f = some k ∧ f.valid k = true)
    (hg : kindOf decls g = some k ∧ g.valid k = true) (ho : o ∈ k.operands) (hon : o.name = p.field.name)
    (hk : p.kind = .literal) (hyf : p.holds f = .yes) (hyg : p.holds g = .yes) :
    f.value? p.field.name = g.value? p.field.name := by
  obtain ⟨a, ha, hta⟩ := yes_within_type decls f k p o hd hf ho hon (Or.inl hk) hyf
  obtain ⟨b, hb, htb⟩ := yes_within_type decls g k p o hd hg ho hon (Or.inl hk) hyg
  have hwf := hd.1 k (List.mem_of_find?_eq_some hf.1)
  simp only [KindDecl.wellFormed, Bool.and_eq_true, decide_eq_true_eq, List.all_eq_true, Bool.not_eq_true'] at hwf
  have hn : p.field.name ∉ reservedNames := by
    have := hwf.1.1.2 o ho
    rw [hon] at this
    simpa using this
  have hgf := get_value f p.field.name hn
  have hgg := get_value g p.field.name hn
  have hr : a.render = b.render := by
    simp only [Predicate.holds, hk, hgf, hgg, ha, hb, Option.bind_some] at hyf hyg
    cases hra : a.render <;> cases hrb : b.render <;> simp_all
  rw [ha, hb, render_injective_within_type a b o.type hta htb hr]

/-- Setting a fixed field never touches the values. -/
theorem set_values (f : Fact) (n : String) (v : Option String) : (f.set n v).values = f.values := by
  unfold Fact.set
  split <;> rfl

/-- One mapping entry never touches the values of the fact it writes. -/
theorem apply_values (e : FieldMapEntry) (src out : Fact) : (e.apply src out).values = out.values := by
  unfold FieldMapEntry.apply
  split <;> simp [set_values]

/-- A whole mapping never touches the values. -/
theorem foldl_apply_values (src : Fact) : ∀ (es : List FieldMapEntry) (out : Fact),
    (es.foldl (fun o e => e.apply src o) out).values = out.values
  | [], _ => rfl
  | e :: es, out => by
    simp only [List.foldl_cons]
    rw [foldl_apply_values src es, apply_values]

/-- The values four of the existing operators write. -/
theorem operators_write_values :
    (∀ left right keys, ∀ j ∈ (identityJoin left right keys).facts,
      ∃ l ∈ left.facts, ∃ r ∈ right.facts, j.values = l.values ++ r.values) ∧
    (∀ facts mapping, (project facts mapping).facts.map (·.values) = facts.facts.map (·.values)) ∧
    (∀ edges policy, ∀ c ∈ (orderedCompose edges policy).facts, c.values = []) ∧
    (∀ candidates domain predicate, ∀ a ∈ (closedAntiJoin candidates domain predicate).facts,
      ∃ c ∈ candidates.facts, a.values = c.values) := by
  refine ⟨?_, ?_, ?_, ?_⟩
  · intro left right keys j hj
    simp only [identityJoin, List.mem_flatMap, List.mem_map, List.mem_filter] at hj
    obtain ⟨l, hl, r, ⟨hr, -⟩, rfl⟩ := hj
    exact ⟨l, hl, r, hr, rfl⟩
  · intro facts mapping
    simp only [project, List.map_map]
    apply List.map_congr_left
    intro f _
    simp [foldl_apply_values]
  · intro edges policy c hc
    simp only [orderedCompose, List.mem_map] at hc
    obtain ⟨e, -, rfl⟩ := hc
    rfl
  · intro candidates domain predicate a ha
    simp only [closedAntiJoin, List.mem_filterMap] at ha
    obtain ⟨c, hc, hca⟩ := ha
    refine ⟨c, hc, ?_⟩
    split at hca
    · cases hca
    · split at hca
      · cases hca; rfl
      · split at hca
        · cases hca; rfl
        · split at hca
          · cases hca
          · split at hca
            · cases hca; rfl
            · cases hca; rfl

/-- A count fact whose number is minus one is not admitted. -/
theorem count_minus_one_not_admitted :
    ¬ Admits [⟨"t.count", [⟨"n", .integer, false, none, .value, none, none⟩], some "n"⟩,
      ⟨"t.table", [⟨"c", .integer, false, none, .value, some "t.count", none⟩], none⟩]
      ⟨"t.count:1", "t.count", .known, none, none, [], "maker", [("n", .int (-1))]⟩ := by
  rintro ⟨k, hk, hv⟩
  simp only [kindOf, List.find?] at hk
  cases hk
  revert hv
  decide

/-- A fact whose copy of a count is minus one is not admitted. -/
theorem copy_minus_one_not_admitted :
    ¬ Admits [⟨"t.count", [⟨"n", .integer, false, none, .value, none, none⟩], some "n"⟩,
      ⟨"t.table", [⟨"c", .integer, false, none, .value, some "t.count", none⟩], none⟩]
      ⟨"t.table:1", "t.table", .known, none, none, [⟨"t.count:1"⟩], "maker", [("c", .int (-1))]⟩ := by
  rintro ⟨k, hk, hv⟩
  simp only [kindOf, List.find?] at hk
  cases hk
  revert hv
  decide

/-- The same count fact with the number zero is admitted. -/
theorem count_zero_admitted :
    Admits [⟨"t.count", [⟨"n", .integer, false, none, .value, none, none⟩], some "n"⟩,
      ⟨"t.table", [⟨"c", .integer, false, none, .value, some "t.count", none⟩], none⟩]
      ⟨"t.count:1", "t.count", .known, none, none, [], "maker", [("n", .int 0)]⟩ :=
  ⟨_, rfl, by decide⟩

/-- The same fact with its copy of a count zero is admitted. -/
theorem copy_zero_admitted :
    Admits [⟨"t.count", [⟨"n", .integer, false, none, .value, none, none⟩], some "n"⟩,
      ⟨"t.table", [⟨"c", .integer, false, none, .value, some "t.count", none⟩], none⟩]
      ⟨"t.table:1", "t.table", .known, none, none, [⟨"t.count:1"⟩], "maker", [("c", .int 0)]⟩ :=
  ⟨_, rfl, by decide⟩

/-- A count fact whose number, an identity operand, is minus one is not admitted when it is uncertain, nor when it is
absent. -/
theorem count_minus_one_not_known_not_admitted :
    ¬ Admits [⟨"t.count", [⟨"n", .integer, false, none, .identity, none, none⟩], some "n"⟩]
      ⟨"t.count:1", "t.count", .uncertain, some .unread, none, [], "maker", [("n", .int (-1))]⟩ ∧
    ¬ Admits [⟨"t.count", [⟨"n", .integer, false, none, .identity, none, none⟩], some "n"⟩]
      ⟨"t.count:1", "t.count", .absent, none, some "t.cert", [], "maker", [("n", .int (-1))]⟩ := by
  refine ⟨?_, ?_⟩ <;>
  · rintro ⟨k, hk, hv⟩
    simp only [kindOf, List.find?] at hk
    cases hk
    revert hv
    decide

end Assure.Ops
