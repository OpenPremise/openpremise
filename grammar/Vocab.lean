/-! The closed vocabulary every later unit uses, the Lean side of kernel/vocab/*.json: the fourteen evaluator operators
(OPERATORS.json), the three fact statuses and the uncertainty reasons, the evaluation strata in their total order
(STRATA.json), the operators' contract types and the strata that may produce them (TYPES.json), and the rule-table row
(ROW-SCHEMA.json) with a decidable validity check, and the evaluator's caps (EVALUATOR-CAPS.json). Nothing here adds an operator,
a status or a stratum the data files do not list. -/

namespace Assure.Vocab

/-- The fourteen evaluator operators, O01-O14, in their ids' order. -/
inductive Op where
  | selectMatch | identityJoin | project | stableOrder | groupSet | aggregate | choose
  | boundedReach | orderedCompose | domainClose | closedAntiJoin | orderedDecide | dependencyProject | decideEach
  deriving DecidableEq, Repr

/-- Every operator, once, in O01-O14 order. -/
def Op.all : List Op :=
  [.selectMatch, .identityJoin, .project, .stableOrder, .groupSet, .aggregate, .choose,
   .boundedReach, .orderedCompose, .domainClose, .closedAntiJoin, .orderedDecide, .dependencyProject, .decideEach]

/-- The list is closed at fourteen. -/
theorem op_card : Op.all.length = 14 := by decide

/-- Every operator is in the list. -/
theorem Op.mem_all (o : Op) : o ∈ Op.all := by
  cases o <;> decide

/-- The operators that take or produce a type existing only from the closure stratum on, so run only at the closure
stratum or later (O10 DOMAIN_CLOSE, O11 CLOSED_ANTI_JOIN, O13 DEPENDENCY_PROJECT); `closure_ops_exact` checks the list. -/
def Op.closureStratum : Op → Bool
  | .domainClose => true
  | .closedAntiJoin => true
  | .dependencyProject => true
  | _ => false

/-- The operator that always needs a completed domain certificate (O11). -/
def Op.coverageRequired : Op → Bool
  | .closedAntiJoin => true
  | _ => false

/-- The operators whose bounds must be explicit (O08, O14). -/
def Op.capRequired : Op → Bool
  | .boundedReach => true
  | .decideEach => true
  | _ => false

/-- A fact's status: known, absent over a closed domain, or uncertain with a reason (spec choice S-2). -/
inductive Status where
  | known | absent | uncertain
  deriving DecidableEq, Repr

/-- There are exactly three statuses. -/
theorem status_cases (s : Status) : s = .known ∨ s = .absent ∨ s = .uncertain := by
  cases s <;> decide

/-- Why a fact is uncertain: the union of both papers' lists, each kept distinct (spec choice S-3). -/
inductive Reason where
  | unread | ambiguous | unsupported | parseFailed | boundExhausted | missingInput | incompleteTraversal
  deriving DecidableEq, Repr

/-- The evaluation strata, in the stage order (spec choice S-5). -/
inductive Stratum where
  | sourceSnapshot | parseBinding | registrationComposition | guardCredentialControl
  | closure | candidateModelProjection | explorationGrading | servedProjection
  deriving DecidableEq, Repr

/-- A stratum's rank: rank 1 runs first. -/
def Stratum.rank : Stratum → Nat
  | .sourceSnapshot => 1
  | .parseBinding => 2
  | .registrationComposition => 3
  | .guardCredentialControl => 4
  | .closure => 5
  | .candidateModelProjection => 6
  | .explorationGrading => 7
  | .servedProjection => 8

instance : LT Stratum := ⟨fun a b => a.rank < b.rank⟩

instance (a b : Stratum) : Decidable (a < b) := inferInstanceAs (Decidable (a.rank < b.rank))

/-- No two strata share a rank. -/
theorem Stratum.rank_inj {a b : Stratum} (h : a.rank = b.rank) : a = b := by
  cases a <;> cases b <;> first | rfl | (simp [Stratum.rank] at h)

/-- `<` on strata is a strict total order: irreflexive, transitive and trichotomous. -/
theorem strata_total :
    (∀ a : Stratum, ¬ a < a) ∧
    (∀ a b c : Stratum, a < b → b < c → a < c) ∧
    (∀ a b : Stratum, a < b ∨ a = b ∨ b < a) := by
  refine ⟨fun a h => Nat.lt_irrefl a.rank h, fun _ _ _ h₁ h₂ => Nat.lt_trans h₁ h₂, fun a b => ?_⟩
  rcases Nat.lt_trichotomy a.rank b.rank with h | h | h
  · exact Or.inl h
  · exact Or.inr (Or.inl (Stratum.rank_inj h))
  · exact Or.inr (Or.inr h)

/-- The operators' contract types (TYPES.json), in its order: the types the operators name, then their parts. -/
inductive TypeName where
  | aggregateKind | certificate | choosePolicy | compositionEdge | compositionPolicy | decision
  | dependencies | domainRef | duplicatePolicy | edgeKind | expected | field | fieldMap
  | frameMap | graph | group | groups | identityKey | inventoryRef
  | joinPredicate | keyTuple | nodeRef | orderedBindings | orderedGroup | orderedRelation
  | precedenceTable | predicate | purposeKey | reach | relation | scalarFact
  | selection | terminationPolicy | tiePolicy | worklist | binding | capture
  | disposition | fact | fieldMapEntry | frameMapEntry | graphEdge | precedenceRow | value
  deriving DecidableEq, Repr

/-- Every contract type, once. -/
def TypeName.all : List TypeName :=
  [.aggregateKind, .certificate, .choosePolicy, .compositionEdge, .compositionPolicy, .decision, .dependencies,
   .domainRef, .duplicatePolicy, .edgeKind, .expected, .field, .fieldMap, .frameMap, .graph,
   .group, .groups, .identityKey, .inventoryRef, .joinPredicate, .keyTuple, .nodeRef,
   .orderedBindings, .orderedGroup, .orderedRelation, .precedenceTable, .predicate, .purposeKey, .reach,
   .relation, .scalarFact, .selection, .terminationPolicy, .tiePolicy, .worklist, .binding,
   .capture, .disposition, .fact, .fieldMapEntry, .frameMapEntry, .graphEdge, .precedenceRow, .value]

/-- The type list is closed at 44. -/
theorem type_card : TypeName.all.length = 44 := by decide

/-- The earliest stratum that may produce a value of the type (TYPES.json `min_stratum`). -/
def TypeName.minStratum : TypeName → Stratum
  | .certificate => .closure
  | .dependencies => .closure
  | _ => .sourceSnapshot

/-- Each operator's output type (OPERATORS.json `output`). -/
def Op.output : Op → TypeName
  | .selectMatch => .orderedBindings
  | .identityJoin => .relation
  | .project => .relation
  | .stableOrder => .orderedRelation
  | .groupSet => .groups
  | .aggregate => .scalarFact
  | .choose => .selection
  | .boundedReach => .reach
  | .orderedCompose => .relation
  | .domainClose => .certificate
  | .closedAntiJoin => .relation
  | .orderedDecide => .decision
  | .dependencyProject => .dependencies
  | .decideEach => .relation

/-- Each operator's input types, list element types taken (OPERATORS.json `inputs`). -/
def Op.inputs : Op → List TypeName
  | .selectMatch => [.relation, .predicate, .field]
  | .identityJoin => [.relation, .relation, .identityKey]
  | .project => [.relation, .fieldMap]
  | .stableOrder => [.relation, .keyTuple, .tiePolicy]
  | .groupSet => [.relation, .identityKey, .duplicatePolicy]
  | .aggregate => [.group, .aggregateKind, .domainRef]
  | .choose => [.orderedGroup, .choosePolicy]
  | .boundedReach => [.graph, .nodeRef, .edgeKind, .purposeKey, .terminationPolicy]
  | .orderedCompose => [.compositionEdge, .compositionPolicy]
  | .domainClose => [.inventoryRef, .relation, .relation, .worklist]
  | .closedAntiJoin => [.relation, .certificate, .joinPredicate]
  | .orderedDecide => [.relation, .precedenceTable]
  | .dependencyProject => [.relation, .relation, .relation, .certificate, .frameMap]
  | .decideEach => [.relation, .identityKey, .precedenceTable, .fieldMap, .expected]

/-- An operator runs only at the closure stratum or later exactly when it takes or produces a type that exists only
from the closure stratum on. -/
theorem closure_ops_exact :
    ∀ o ∈ Op.all, ((o.output.minStratum == .closure) || o.inputs.any (·.minStratum == .closure)) = o.closureStratum := by
  decide

/-- The kind of question an O06 AGGREGATE or O07 CHOOSE row asks (ROW-SCHEMA.json `question`); every other row asks
`other`. -/
inductive Question where
  | exactCount | existsFalse | allTrue | unique | empty | other
  deriving DecidableEq, Repr

/-- The questions whose answer needs the domain's closure: an exact count, `exists = false` and `all = true` (O06), a
unique choice and an empty selection (O07). -/
def Question.closureConditional : Question → Bool
  | .other => false
  | _ => true

/-- The operators that take a question other than `other`. -/
def Op.asksQuestion : Op → Bool
  | .aggregate => true
  | .choose => true
  | _ => false

/-- A row's consequence when it cannot decide: scoped to its proposition, or global. -/
inductive Scope where
  | scoped | global
  deriving DecidableEq, Repr

/-- The rule-table row: the 23 columns of ROW-SCHEMA.json, in its order. Columns that are JSON objects there are
carried here as their identifier lists. -/
structure Row where
  rule_id : String
  profile : String
  schema_version : Nat
  phase : Stratum
  priority : Nat
  source_order : Nat
  input_kind : List String
  bindings : List String
  selector : List String
  operation : Op
  parameters : List (String × String)
  domain : Option String
  cap : Option Nat
  coverage_required : Bool
  question : Question
  unknown : Reason
  refusal : Option String
  scope : Scope
  emit : String
  evidence : List String
  order : List String
  literal_refs : List String
  policy_refs : List String
  deriving Repr

/-- The row's own checks: identity present, schema 1, at least one input kind; a closure operator only at the closure
stratum or later; O11 only with coverage required; a coverage-requiring row names its domain and runs at the closure
stratum or later; O08 and O14 with a cap; any cap at least 1; a question other than `other` only on O06 or O07, and a
closure-conditional question only with coverage required at the closure stratum or later. -/
def Row.valid (r : Row) : Bool :=
  !r.rule_id.isEmpty && !r.profile.isEmpty && r.schema_version == 1 && !r.input_kind.isEmpty &&
  (!r.operation.closureStratum || decide (Stratum.closure.rank ≤ r.phase.rank)) &&
  (!r.operation.coverageRequired || r.coverage_required) &&
  (!r.coverage_required || (r.domain.isSome && decide (Stratum.closure.rank ≤ r.phase.rank))) &&
  (!r.operation.capRequired || r.cap.isSome) &&
  (r.operation.asksQuestion || r.question == .other) &&
  (!r.question.closureConditional ||
    (r.coverage_required && decide (Stratum.closure.rank ≤ r.phase.rank))) &&
  (match r.cap with
   | some c => decide (1 ≤ c)
   | none => true)

/-- A row is valid when its own checks pass. -/
def RowValid (r : Row) : Prop := r.valid = true

instance : DecidablePred RowValid := fun r => inferInstanceAs (Decidable (r.valid = true))

/-- A closed anti-join at the closure stratum, over a named domain, reads valid. -/
def Row.exampleAbsence : Row :=
  { rule_id := "r1", profile := "p", schema_version := 1, phase := .closure, priority := 0, source_order := 0,
    input_kind := ["f4.route"], bindings := [], selector := [], operation := .closedAntiJoin, parameters := [],
    domain := some "routes", cap := none, coverage_required := true, question := .other, unknown := .unread,
    refusal := none,
    scope := .scoped, emit := "f4.route_absent", evidence := [], order := [], literal_refs := [], policy_refs := [] }

example : RowValid Row.exampleAbsence := by decide

/-- The same anti-join one stratum early, before its domain can be closed, does not. -/
example : ¬ RowValid { Row.exampleAbsence with phase := .guardCredentialControl } := by decide

/-- An aggregate asking `exists = false`, at the closure stratum over a named domain, reads valid. -/
def Row.exampleExistsFalse : Row :=
  { Row.exampleAbsence with operation := .aggregate, question := .existsFalse }

example : RowValid Row.exampleExistsFalse := by decide

/-- The same aggregate at the parse-and-binding stratum, without coverage required, does not: its answer needs a closure
that does not exist yet. Only the question rule refuses it. -/
example : ¬ RowValid { Row.exampleExistsFalse with phase := .parseBinding, coverage_required := false } := by decide

/-- Nor at the closure stratum without coverage required: the question kind, not the author, sets what it needs. -/
example : ¬ RowValid { Row.exampleExistsFalse with coverage_required := false } := by decide

/-- The caps of kernel/vocab/EVALUATOR-CAPS.json, in its order. -/
inductive EvalCap where
  | valueStringBytes | valueIntegerMagnitude
  deriving DecidableEq, Repr

/-- The figure of the cap value.string_bytes (EVALUATOR-CAPS.json `value`). -/
def valueStringBytes : Nat := 4096

/-- The figure of the cap value.integer_magnitude (EVALUATOR-CAPS.json `value_text`). -/
def valueIntegerMagnitude : Nat := 9223372036854775807

/-- Each cap's figure: the definition of the cap's own name. -/
def EvalCap.value : EvalCap → Nat
  | .valueStringBytes => Assure.Vocab.valueStringBytes
  | .valueIntegerMagnitude => Assure.Vocab.valueIntegerMagnitude

end Assure.Vocab
