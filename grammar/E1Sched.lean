import grammar.Vocab
import grammar.K1Json

/-! M-E1-SCHED: a Lean model of E1's row reader and stratum scheduler, stated from the vocabulary files.

Sources (the exact release is premises/nodes/M-E1-SCHED/CITATION.json):
- kernel/vocab/ROW-SCHEMA.json (`assure-core.vocab.row-schema/v1`): the 23 columns in their order, each column's
  machine constraint (anchored pattern, enum, range, ref, items, fields, min_items, keys_ref, values), `nullable`,
  `required_when` and `unique_within`; its note: keys in this order, not sorted.
- kernel/vocab/STRATA.json (`assure-core.vocab.strata/v1`, spec choice S-5): the strata in their total order, rank 1
  runs first; its note: absence rows run only in the closure stratum or later.
- kernel/vocab/OPERATORS.json (`assure-core.vocab.operators/v1`): the operator ids O01-O14 and each one's input names.
- kernel/vocab/FACT-KINDS.json (`assure-core.vocab.fact-kinds`): the fact-kind ids, the `ref` target of `input_kind`,
  `bindings.fact_kind` and `emit`.
- grammar/Vocab.lean (`Assure.Vocab.Row`, `Row.valid`): the row type and its own checks, reused as they stand.
- grammar/K1Json.lean (M-K1-JSON, `Assure.K1Json.Value`): a profile row is one object K1's reader returns.

The reader and the scheduler are parametric in a `Vocabulary` (the fact-kind ids and each operator's input names), so
every theorem quantifies over vocabularies as well as rows; `Vocabulary.pinned` is the transcription of the files at
the release cited. The constants `rowSchema`, `stratumOf` and `opOf` are transcriptions too (the `checked` kind: a
vocab_agree-style gate holds them to the JSON bytes; no theorem evaluates them). -/

namespace Assure.E1Sched

open Assure.Vocab
open Assure.K1Json (Value)

/-! ## Raw rows and the vocabulary -/

/-- A raw row: one profile-document row object's entries in document order, as K1's reader (M-K1-JSON) returns an
object (no key repeated: the profile is read with `parse_unique`). -/
abbrev RawRow := List (String × Value)

/-- The vocabulary data. -/
structure Vocabulary where
  factKinds : List String
  inputs : Op → List String

/-- OPERATORS.json `operators[*].inputs[*].name`, per operator. -/
def opInputs : Op → List String
  | .selectMatch => ["relation", "predicates", "captures"]
  | .identityJoin => ["left", "right", "keys"]
  | .project => ["facts", "mapping"]
  | .stableOrder => ["relation", "key", "tie"]
  | .groupSet => ["relation", "keys", "duplicates"]
  | .aggregate => ["group", "kind", "domain"]
  | .choose => ["group", "policy"]
  | .boundedReach => ["graph", "seeds", "edge_kinds", "purpose", "termination"]
  | .orderedCompose => ["edges", "policy"]
  | .domainClose => ["inventory", "observations", "probes", "worklist"]
  | .closedAntiJoin => ["candidates", "domain", "predicate"]
  | .orderedDecide => ["facts", "table"]
  | .dependencyProject => ["parents", "reads", "probes", "certificates", "frame"]
  | .decideEach => ["relation", "keys", "table", "stamp", "expects"]

/-- The vocabulary at the cited release: FACT-KINDS.json `kinds[*].id` (35 ids, in the file's order) and `opInputs`. -/
def Vocabulary.pinned : Vocabulary where
  factKinds :=
    ["f1.parser_pins", "f1.repository", "f1.gaps", "f1.parse", "f4.registration_condition", "f4.prefix_source",
     "f4.routes", "f4.app_objects", "f4.scopes", "f5.guards", "f5.inbody_guard", "f5.credential_reads", "f5.writes",
     "f6.decode_sites", "f6.credentials", "f6.principal_reads", "f6.library", "f6.expiry_source", "f6.read_site",
     "f6.key_source", "f7.completeness", "f7.refusals", "f7.premises", "f8.adapter", "f8.extract", "f8.extractor",
     "f8.evidence", "f8.engine", "f8.states", "f8.expected", "f8.credentials_present", "f8.transitions",
     "f8.principals", "f8.parser", "f8.invariants"]
  inputs := opInputs

/-- STRATA.json `strata[*].id` to the stratum (S-5). -/
def stratumOf : String → Option Stratum
  | "source_snapshot" => some .sourceSnapshot
  | "parse_binding" => some .parseBinding
  | "registration_composition" => some .registrationComposition
  | "guard_credential_control" => some .guardCredentialControl
  | "closure" => some .closure
  | "candidate_model_projection" => some .candidateModelProjection
  | "exploration_grading" => some .explorationGrading
  | "served_projection" => some .servedProjection
  | _ => none

/-- OPERATORS.json `operators[*].id` to the operator. -/
def opOf : String → Option Op
  | "O01" => some .selectMatch
  | "O02" => some .identityJoin
  | "O03" => some .project
  | "O04" => some .stableOrder
  | "O05" => some .groupSet
  | "O06" => some .aggregate
  | "O07" => some .choose
  | "O08" => some .boundedReach
  | "O09" => some .orderedCompose
  | "O10" => some .domainClose
  | "O11" => some .closedAntiJoin
  | "O12" => some .orderedDecide
  | "O13" => some .dependencyProject
  | "O14" => some .decideEach
  | _ => none

/-- ROW-SCHEMA.json `question`'s enum. -/
def questionOf : String → Option Question
  | "exact_count" => some .exactCount
  | "exists_false" => some .existsFalse
  | "all_true" => some .allTrue
  | "unique" => some .unique
  | "empty" => some .empty
  | "other" => some .other
  | _ => none

/-- ROW-SCHEMA.json `unknown`'s enum (S-3's reasons). -/
def reasonOf : String → Option Reason
  | "unread" => some .unread
  | "ambiguous" => some .ambiguous
  | "unsupported" => some .unsupported
  | "parse_failed" => some .parseFailed
  | "bound_exhausted" => some .boundExhausted
  | "missing_input" => some .missingInput
  | "incomplete_traversal" => some .incompleteTraversal
  | _ => none

/-- ROW-SCHEMA.json `scope`'s enum. -/
def scopeOf : String → Option Scope
  | "scoped" => some .scoped
  | "global" => some .global
  | _ => none

/-! ## Column constraints (ROW-SCHEMA.json's machine forms) -/

/-- A JSON value's kind, as a column's `type` reads it (a null has none). -/
inductive Kind where
  | str | int | bool | list | object
  deriving DecidableEq, Repr

/-- The kind of a value; `null` has no kind (a null is decided by `nullable`). -/
def kindOf : Value → Option Kind
  | .null => none
  | .bool _ => some .bool
  | .int _ => some .int
  | .str _ => some .str
  | .arr _ => some .list
  | .obj _ => some .object

/-- A character class `[...]`: a list of inclusive ranges. -/
abbrev CharClass := List (Char × Char)

/-- Whether the class holds the character. -/
def CharClass.has (k : CharClass) (c : Char) : Bool :=
  k.any (fun r => decide (r.1.val ≤ c.val) && decide (c.val ≤ r.2.val))

/-- An anchored pattern. -/
structure Pat where
  heads : List CharClass
  tail : CharClass
  maxTail : Nat

/-- The anchored match: each head class holds its character, then the rest is at most `maxTail` characters of `tail`. -/
def Pat.matchChars (p : Pat) : List CharClass → List Char → Bool
  | [], cs => cs.all p.tail.has && decide (cs.length ≤ p.maxTail)
  | h :: hs, c :: cs => h.has c && p.matchChars hs cs
  | _ :: _, [] => false

/-- `p` matches the whole string. -/
def Pat.matches (p : Pat) (s : String) : Bool := p.matchChars p.heads s.toList

/-- `[a-z]`, `[0-9]`. -/
def lower : CharClass := [('a', 'z')]
def digit : CharClass := [('0', '9')]

/-- `^[a-z0-9][a-z0-9._-]{0,127}$` (rule_id). -/
def patRuleId : Pat := ⟨[lower ++ digit], lower ++ digit ++ [('.', '.'), ('_', '_'), ('-', '-')], 127⟩
/-- `^[a-z0-9][a-z0-9-]{0,63}$` (profile). -/
def patProfile : Pat := ⟨[lower ++ digit], lower ++ digit ++ [('-', '-')], 63⟩
/-- `^[a-z][a-z0-9_]{0,63}$` (the identifier pattern of domain, refusal, the evidence/order/literal/policy items and
the binding and selector field names). -/
def patIdent : Pat := ⟨[lower], lower ++ digit ++ [('_', '_')], 63⟩
/-- `^[a-z][a-z0-9]{0,7}$` (a vocabulary file's prefix). -/
def patPrefix : Pat := ⟨[lower], lower ++ digit, 7⟩

/-- A fact kind's pattern: a prefix, a full stop, a name. The prefix's class holds no full stop, so the first full stop
of the string is the one the pattern names. -/
structure KindPat where
  pre : Pat
  name : Pat

/-- The anchored match: the characters before the first full stop meet `pre`, those after it meet `name`. -/
def KindPat.matches (k : KindPat) (s : String) : Bool :=
  match s.toList.span (· != '.') with
  | (p, '.' :: n) => k.pre.matchChars k.pre.heads p && k.name.matchChars k.name.heads n
  | _ => false

/-- `^[a-z][a-z0-9]{0,7}\.[a-z][a-z0-9_]{0,63}$` (a fact kind). -/
def patFactKind : KindPat := ⟨patPrefix, patIdent⟩

/-- A `ref` target. -/
inductive RefKind where
  | strata | operators | factKinds
  deriving DecidableEq, Repr

/-- A constraint on one scalar value. -/
inductive Leaf where
  | pattern (p : Pat)
  | kindPattern (p : KindPat)
  | enum (vs : List Value)
  | ref (k : RefKind)
  | min (n : Int)
  | kind (k : Kind)

/-- One column check, the machine forms ROW-SCHEMA.json writes: a scalar leaf, `items` of scalar leaves, `items` of
`fields` (an object with exactly those fields, each meeting its leaves), `min_items`, `keys_ref` (the row's operation's
input names, exactly), `values: bounded` (any value K1's reader admits), and `unique_within: row (name)`. -/
inductive Check where
  | leaf (l : Leaf)
  | items (ls : List Leaf)
  | itemFields (fs : List (String × List Leaf))
  | minItems (n : Nat)
  | keysOfOperation
  | boundedValues
  | uniqueItemField (f : String)

/-- Equality of two JSON scalars (an enum's values are scalars). -/
def same : Value → Value → Bool
  | .null, .null => true
  | .bool a, .bool b => a == b
  | .int a, .int b => a == b
  | .str a, .str b => a == b
  | _, _ => false

/-- The value an object holds at a key (the first entry; K1's `parse_unique` leaves one). -/
def objGet (m : List (String × Value)) (k : String) : Option Value := (m.find? (·.1 == k)).map (·.2)

/-- Whether a list of names repeats none. -/
def distinctB : List String → Bool
  | [] => true
  | x :: xs => !xs.contains x && distinctB xs

/-- The value of a non-empty run of decimal digits. -/
def digitsVal : List Char → Option Nat
  | [] => none
  | cs => if cs.all Char.isDigit then some (cs.foldl (fun n c => 10 * n + (c.toNat - '0'.toNat)) 0) else none

/-- The integer a JSON integer's decimal text (K1 keeps it as written: an optional `-`, then digits) denotes. -/
def intVal (s : String) : Option Int :=
  match s.toList with
  | '-' :: cs => (digitsVal cs).map (fun n => -(n : Int))
  | cs => (digitsVal cs).map (fun n => (n : Int))

/-- The natural number a JSON integer's text denotes, when it is not negative (`-0` is `0`). -/
def natVal (s : String) : Option Nat :=
  match intVal s with
  | some i => if 0 ≤ i then some i.toNat else none
  | none => none

/-- A scalar leaf over a value. -/
def leafOk (V : Vocabulary) : Leaf → Value → Bool
  | .pattern p, .str s => p.matches s
  | .pattern _, _ => false
  | .kindPattern p, .str s => p.matches s
  | .kindPattern _, _ => false
  | .enum vs, v => vs.any (same · v)
  | .ref .strata, .str s => (stratumOf s).isSome
  | .ref .operators, .str s => (opOf s).isSome
  | .ref .factKinds, .str s => V.factKinds.contains s
  | .ref _, _ => false
  | .min n, .int s => match intVal s with
    | some i => decide (n ≤ i)
    | none => false
  | .min _, _ => false
  | .kind k, v => kindOf v == some k

/-- An object meets `fields`: every key is a listed field and every listed field is present and meets its leaves. -/
def fieldsOk (V : Vocabulary) (fs : List (String × List Leaf)) (m : List (String × Value)) : Bool :=
  m.all (fun e => fs.any (·.1 == e.1)) &&
  fs.all (fun f => match objGet m f.1 with
    | some y => f.2.all (leafOk V · y)
    | none => false)

/-- A string value's text. -/
def strOpt : Value → Option String
  | .str s => some s
  | _ => none

/-- One check over a value; `inputs` is the row's operation's input names, when its operation is an operator. -/
def checkOk (V : Vocabulary) (inputs : Option (List String)) : Check → Value → Bool
  | .leaf l, v => leafOk V l v
  | .items ls, .arr a => a.all (fun x => ls.all (leafOk V · x))
  | .itemFields fs, .arr a => a.all (fun x => match x with
    | .obj m => fieldsOk V fs m
    | _ => false)
  | .minItems n, .arr a => decide (n ≤ a.length)
  | .keysOfOperation, .obj m => match inputs with
    | some ns => m.all (fun e => ns.contains e.1) && ns.all (fun n => (objGet m n).isSome)
    | none => false
  | .boundedValues, .obj _ => true
  | .uniqueItemField f, .arr a =>
    distinctB (a.filterMap (fun x => match x with
      | .obj m => (objGet m f).bind strOpt
      | _ => none))
  | _, _ => false

/-- `required_when`: the other column is `true`, or the other column is the given string. -/
inductive When where
  | isTrue (col : String)
  | equals (col : String) (v : String)

/-- One ROW-SCHEMA.json column. -/
structure Column where
  name : String
  kind : Kind
  checks : List Check
  nullable : Bool := false
  requiredWhen : Option When := none

/-- A row's cell at a column (`null` when the row lacks it; the shape checks refuse that first). -/
def cell (raw : RawRow) (name : String) : Value := (objGet raw name).getD .null

/-- Whether a `required_when` holds of the row. -/
def When.holds (raw : RawRow) : When → Bool
  | .isTrue c => match cell raw c with
    | .bool b => b
    | _ => false
  | .equals c s => match cell raw c with
    | .str t => t == s
    | _ => false

/-- The row's operation's input names, when its operation cell names an operator. -/
def inputsOf (V : Vocabulary) (raw : RawRow) : Option (List String) :=
  match cell raw "operation" with
  | .str s => (opOf s).map V.inputs
  | _ => none

/-- A column's constraint over the row's cell: a null is admitted exactly when the column is nullable and its
`required_when` does not hold; any other value has the column's kind and meets each of its checks. -/
def colOk (V : Vocabulary) (raw : RawRow) (col : Column) : Bool :=
  match cell raw col.name with
  | .null => col.nullable && !((col.requiredWhen.map (When.holds raw)).getD false)
  | v => kindOf v == some col.kind && col.checks.all (fun c => checkOk V (inputsOf V raw) c v)

/-- ROW-SCHEMA.json `columns`, transcribed in the file's order. -/
def rowSchema : List Column :=
  [ { name := "rule_id", kind := .str, checks := [.leaf (.pattern patRuleId)] },
    { name := "profile", kind := .str, checks := [.leaf (.pattern patProfile)] },
    { name := "schema_version", kind := .int, checks := [.leaf (.enum [.int "1"])] },
    { name := "phase", kind := .str, checks := [.leaf (.ref .strata)] },
    { name := "priority", kind := .int, checks := [.leaf (.min 0)] },
    { name := "source_order", kind := .int, checks := [.leaf (.min 0)] },
    { name := "input_kind", kind := .list,
      checks := [.items [.kindPattern patFactKind, .ref .factKinds], .minItems 1] },
    { name := "bindings", kind := .list,
      checks := [.itemFields [("name", [.pattern patIdent]),
                              ("fact_kind", [.kindPattern patFactKind, .ref .factKinds]),
                              ("key", [.pattern patIdent])],
                 .uniqueItemField "name"] },
    { name := "selector", kind := .list,
      checks := [.itemFields [("kind", [.enum [.str "literal", .str "member", .str "type"]]),
                              ("field", [.pattern patIdent]),
                              ("value", [.kind .str])]] },
    { name := "operation", kind := .str, checks := [.leaf (.ref .operators)] },
    { name := "parameters", kind := .object, checks := [.keysOfOperation, .boundedValues] },
    { name := "domain", kind := .str, checks := [.leaf (.pattern patIdent)], nullable := true,
      requiredWhen := some (.isTrue "coverage_required") },
    { name := "cap", kind := .int, checks := [.leaf (.min 1)], nullable := true,
      requiredWhen := some (.equals "operation" "O08") },
    { name := "coverage_required", kind := .bool, checks := [.leaf (.enum [.bool true, .bool false])] },
    { name := "question", kind := .str,
      checks := [.leaf (.enum [.str "exact_count", .str "exists_false", .str "all_true", .str "unique",
                               .str "empty", .str "other"])] },
    { name := "unknown", kind := .str,
      checks := [.leaf (.enum [.str "unread", .str "ambiguous", .str "unsupported", .str "parse_failed",
                               .str "bound_exhausted", .str "missing_input", .str "incomplete_traversal"])] },
    { name := "refusal", kind := .str, checks := [.leaf (.pattern patIdent)], nullable := true },
    { name := "scope", kind := .str, checks := [.leaf (.enum [.str "scoped", .str "global"])] },
    { name := "emit", kind := .str, checks := [.leaf (.kindPattern patFactKind), .leaf (.ref .factKinds)] },
    { name := "evidence", kind := .list, checks := [.items [.pattern patIdent]] },
    { name := "order", kind := .list, checks := [.items [.pattern patIdent]] },
    { name := "literal_refs", kind := .list, checks := [.items [.pattern patIdent]] },
    { name := "policy_refs", kind := .list, checks := [.items [.pattern patIdent]] } ]

/-! ## Decoding a row -/

/-- A cell's text (`""` when it is none). -/
def strOf (v : Value) : String := (strOpt v).getD ""

/-- A cell's natural number (`0` when it is none; the columns' `min` admits only non-negative integers). -/
def natOf : Value → Nat
  | .int s => (natVal s).getD 0
  | _ => 0

/-- A nullable integer cell. -/
def optNat : Value → Option Nat
  | .int s => natVal s
  | _ => none

/-- A list cell's strings. -/
def strsOf : Value → List String
  | .arr a => a.filterMap strOpt
  | _ => []

/-- A list-of-objects cell's values at one field (a binding's name, a predicate's field). -/
def fieldsOf (f : String) : Value → List String
  | .arr a => a.filterMap (fun x => match x with
    | .obj m => (objGet m f).bind strOpt
    | _ => none)
  | _ => []

/-- A boolean cell. -/
def boolOf : Value → Bool
  | .bool b => b
  | _ => false

/-- An object cell's entries, each value's text (`""` for a value that is not a string). -/
def entriesOf : Value → List (String × String)
  | .obj m => m.map (fun e => (e.1, strOf e.2))
  | _ => []

/-- The `Assure.Vocab.Row` a raw row reads as. Total: on a row the checks admit, every cell has the shape read here. -/
def decode (raw : RawRow) : Vocab.Row where
  rule_id := strOf (cell raw "rule_id")
  profile := strOf (cell raw "profile")
  schema_version := natOf (cell raw "schema_version")
  phase := (stratumOf (strOf (cell raw "phase"))).getD .sourceSnapshot
  priority := natOf (cell raw "priority")
  source_order := natOf (cell raw "source_order")
  input_kind := strsOf (cell raw "input_kind")
  bindings := fieldsOf "name" (cell raw "bindings")
  selector := fieldsOf "field" (cell raw "selector")
  operation := (opOf (strOf (cell raw "operation"))).getD .selectMatch
  parameters := entriesOf (cell raw "parameters")
  domain := strOpt (cell raw "domain")
  cap := optNat (cell raw "cap")
  coverage_required := boolOf (cell raw "coverage_required")
  question := (questionOf (strOf (cell raw "question"))).getD .other
  unknown := (reasonOf (strOf (cell raw "unknown"))).getD .unread
  refusal := strOpt (cell raw "refusal")
  scope := (scopeOf (strOf (cell raw "scope"))).getD .scoped
  emit := strOf (cell raw "emit")
  evidence := strsOf (cell raw "evidence")
  order := strsOf (cell raw "order")
  literal_refs := strsOf (cell raw "literal_refs")
  policy_refs := strsOf (cell raw "policy_refs")

/-- A read row: its 0-based place in the profile document, the row as `Assure.Vocab.Row`, and every cell as read. -/
structure Row where
  pos : Nat
  v : Vocab.Row
  cells : RawRow

/-- The row's STRATA.json rank. -/
def Row.rank (r : Row) : Nat := r.v.phase.rank

/-! ## The reader -/

/-- A refusal: a row and the column that fails (the reader, and the scheduler's placement check), or the rows on an
intra-stratum emit→read cycle, each named by its place and rule_id. -/
inductive Refusal where
  | row (pos : Nat) (column : String)
  | cycle (rows : List (Nat × String))
  deriving DecidableEq, Repr

/-- `Row.valid`'s clauses that do not place the row in a stratum, in its order, each with the column it refuses. -/
def validClauses : List (String × (Vocab.Row → Bool)) :=
  [ ("rule_id", fun r => !r.rule_id.isEmpty),
    ("profile", fun r => !r.profile.isEmpty),
    ("schema_version", fun r => r.schema_version == 1),
    ("input_kind", fun r => !r.input_kind.isEmpty),
    ("coverage_required", fun r => !r.operation.coverageRequired || r.coverage_required),
    ("domain", fun r => !r.coverage_required || r.domain.isSome),
    ("cap", fun r => !r.operation.capRequired || r.cap.isSome),
    ("question", fun r => r.operation.asksQuestion || r.question == .other),
    ("question", fun r => !r.question.closureConditional || r.coverage_required),
    ("cap", fun r => match r.cap with
      | some c => decide (1 ≤ c)
      | none => true) ]

/-- `Row.valid`'s placement clauses (the scheduler's): a closure-stratum operator, and a row with coverage_required
true, run at the closure stratum or later (STRATA.json's note). -/
def placed (r : Vocab.Row) : Bool :=
  (!r.operation.closureStratum || decide (Stratum.closure.rank ≤ r.phase.rank)) &&
  (!r.coverage_required || decide (Stratum.closure.rank ≤ r.phase.rank))

/-- `unique_within: profile` on rule_id: no row read before has the same (profile, rule_id). -/
def fresh (prev : List Vocab.Row) (r : Vocab.Row) : Bool :=
  !prev.any (fun p => p.profile == r.profile && p.rule_id == r.rule_id)

/-- The row's shape: at each index the schema's column, in ROW-SCHEMA.json's order, and no further key. A failure
names the key found there when it is no schema column at all, and the schema's column otherwise (missing, or out of
order). -/
def shapeChecks (raw : RawRow) : List (String × Bool) :=
  rowSchema.mapIdx (fun i c => match raw[i]? with
    | some e => (if rowSchema.any (·.name == e.1) then c.name else e.1, e.1 == c.name)
    | none => (c.name, false)) ++
  (match raw[rowSchema.length]? with
   | some e => [(e.1, false)]
   | none => [])

/-- Every check the reader applies to one row, in order, each with the column it names: the shape, each column's
constraint in column order, `Row.valid`'s non-placement clauses, then rule_id's uniqueness within its profile. -/
def rowChecks (V : Vocabulary) (prev : List Vocab.Row) (raw : RawRow) : List (String × Bool) :=
  shapeChecks raw ++ rowSchema.map (fun c => (c.name, colOk V raw c)) ++
  validClauses.map (fun c => (c.1, c.2 (decode raw))) ++ [("rule_id", fresh prev (decode raw))]

/-- The column of the first failing check, if any. -/
def firstFail (l : List (String × Bool)) : Option String := (l.find? (fun p => !p.2)).map Prod.fst

/-- One row: refused at its first failing check, or read. -/
def readRow (V : Vocabulary) (prev : List Vocab.Row) (pos : Nat) (raw : RawRow) : Except Refusal Row :=
  match firstFail (rowChecks V prev raw) with
  | some c => .error (.row pos c)
  | none => .ok ⟨pos, decode raw, raw⟩

/-- The rows from place `pos` on, `prev` the rows read before them. -/
def readFrom (V : Vocabulary) : List Vocab.Row → Nat → List RawRow → Except Refusal (List Row)
  | _, _, [] => .ok []
  | prev, pos, raw :: rest =>
    match readRow V prev pos raw with
    | .error e => .error e
    | .ok r => match readFrom V (prev ++ [r.v]) (pos + 1) rest with
      | .error e => .error e
      | .ok rs => .ok (r :: rs)

/-- The row reader: every row, in document order, or the refusal of the first row that fails, at its first failing
check. -/
def readRows (V : Vocabulary) (rs : List RawRow) : Except Refusal (List Row) := readFrom V [] 0 rs

/-! ## The scheduler -/

/-- The order key, strictly: STRATA rank, then priority, then source_order, then the place the row was read in. -/
def keyLt (a b : Row) : Bool :=
  decide (a.rank < b.rank) || (a.rank == b.rank && (decide (a.v.priority < b.v.priority) ||
    (a.v.priority == b.v.priority && (decide (a.v.source_order < b.v.source_order) ||
      (a.v.source_order == b.v.source_order && decide (a.pos < b.pos))))))

/-- The order key's `≤`. -/
def keyLe (a b : Row) : Bool := !keyLt b a

/-- Insert `x` before the first row it is `le`. -/
def insertBy (le : Row → Row → Bool) (x : Row) : List Row → List Row
  | [] => [x]
  | y :: ys => if le x y then x :: y :: ys else y :: insertBy le x ys

/-- Insertion sort by `le` (stable: a row goes before the rows after it that it is `le`). -/
def sortBy (le : Row → Row → Bool) : List Row → List Row
  | [] => []
  | x :: xs => insertBy le x (sortBy le xs)

/-- The rows in key order. -/
def sortRows (rows : List Row) : List Row := sortBy keyLe rows

/-- An intra-stratum emit→read edge: `b` is another row of `a`'s stratum that reads the fact kind `a` emits. -/
def edge (a b : Row) : Bool :=
  a.v.phase == b.v.phase && a.pos != b.pos && b.v.input_kind.contains a.v.emit

/-- `x` has nothing left to wait for among the rows not yet run: no edge into it, and no row of an earlier stratum. -/
def ready (rem : List Row) (x : Row) : Bool := rem.all (fun y => !edge y x && decide (x.rank ≤ y.rank))

/-- The first element meeting `p`, with the elements before and after it. -/
def split (p : Row → Bool) : List Row → Option (List Row × Row × List Row)
  | [] => none
  | x :: xs => if p x then some ([], x, xs) else (split p xs).map (fun t => (x :: t.1, t.2.1, t.2.2))

/-- The rows `v` reaches through one to `k + 1` edges among `rem`. -/
def reachIn (rem : List Row) : Nat → Row → List Row
  | 0, v => rem.filter (edge v ·)
  | k + 1, v =>
    let s := reachIn rem k v
    s ++ rem.filter (fun y => s.any (edge · y) && !s.any (·.pos == y.pos))

/-- Whether `v` reaches a row at its own place through the edges among `rem`. -/
def onCycle (rem : List Row) (v : Row) : Bool := (reachIn rem rem.length v).any (·.pos == v.pos)

/-- The order a cycle refusal names its rows in: rule_id, then place. -/
def nameLe (a b : Row) : Bool :=
  decide (a.v.rule_id < b.v.rule_id) || (a.v.rule_id == b.v.rule_id && decide (a.pos ≤ b.pos))

/-- The rows a cycle refusal names: of the rows left in the earliest stratum left, those on a cycle. -/
def cycleRows (rem : List Row) : List (Nat × String) :=
  ((rem.filter (fun r => rem.all (fun y => decide (r.rank ≤ y.rank)))).filter (onCycle rem)
    |> sortBy nameLe).map (fun r => (r.pos, r.v.rule_id))

/-- Run order: of the rows with nothing left to wait for, the first in key order runs next; when rows are left and
none is ready, the refusal names the cycle. `f` is fuel, one per row. -/
def kahn : Nat → List Row → Except Refusal (List Row)
  | _, [] => .ok []
  | 0, rem@(_ :: _) => .error (.cycle (cycleRows rem))
  | f + 1, rem@(_ :: _) =>
    match split (ready rem) rem with
    | none => .error (.cycle (cycleRows rem))
    | some (a, x, b) => match kahn f (a ++ b) with
      | .error e => .error e
      | .ok out => .ok (x :: out)

/-- The scheduler: first each row's placement, in the order read (the first misplaced row refuses, at `phase`); then
the rows in key order, intra-stratum edges respected. -/
def scheduleRows (rows : List Row) : Except Refusal (List Row) :=
  match rows.find? (fun r => !placed r.v) with
  | some r => .error (.row r.pos "phase")
  | none => kahn rows.length (sortRows rows)

/-- A load: the reader, and the scheduler over what it read. Nothing is scheduled unless every row reads. -/
def load (V : Vocabulary) (rs : List RawRow) : Except Refusal (List Row) :=
  match readRows V rs with
  | .error e => .error e
  | .ok rows => scheduleRows rows

end Assure.E1Sched
