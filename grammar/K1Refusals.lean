/-! The Lean side of kernel/vocab/K1-REFUSALS.json: the K1 ingest refusal rules and parse-error classes of the old
core's FastAPI reader (assure/checkers/identity/adapters/python_fastapi/pipeline.py at
343cd51a700ea3a00f4b4943435cfcebc5bb1001), one constructor per row in the table's row order, each rule's emission slot,
and the file bound. vocab-agree (ci/spec/vocab/ROWS.json, row k1-refusals/rule) ties the constructors to the rows;
grammar/K1Spec.lean is the functional spec over them. -/

namespace Assure.K1Refusals

/-- The seventeen rows of K1-REFUSALS.json, in its row order (the emission order). -/
inductive Rule where
  | declarationType | declarationSchema | declarationStack | declarationListType | declarationRequired
  | declarationFlag | declarationSha256 | path | symlinkEntry | unsupportedMode | size | utf8
  | parserPin | syntaxError | valueError | recursionError | outcomeWord
  deriving DecidableEq, Repr

/-- Each rule's 0-based emission slot, the table's `order` column. -/
def Rule.order : Rule → Nat
  | .declarationType => 0
  | .declarationSchema => 1
  | .declarationStack => 2
  | .declarationListType => 3
  | .declarationRequired => 4
  | .declarationFlag => 5
  | .declarationSha256 => 6
  | .path => 7
  | .symlinkEntry => 8
  | .unsupportedMode => 9
  | .size => 10
  | .utf8 => 11
  | .parserPin => 12
  | .syntaxError => 13
  | .valueError => 14
  | .recursionError => 15
  | .outcomeWord => 16

/-- Every rule, once, in the table's row order. -/
def Rule.all : List Rule :=
  [.declarationType, .declarationSchema, .declarationStack, .declarationListType, .declarationRequired,
   .declarationFlag, .declarationSha256, .path, .symlinkEntry, .unsupportedMode, .size, .utf8,
   .parserPin, .syntaxError, .valueError, .recursionError, .outcomeWord]

/-- The vocabulary is closed at seventeen rules. -/
theorem rule_card : Rule.all.length = 17 := by decide

/-- Every rule is in the list. -/
theorem Rule.mem_all (r : Rule) : r ∈ Rule.all := by
  cases r <;> decide

/-- No two rules share an order slot. -/
theorem order_inj {a b : Rule} (h : a.order = b.order) : a = b := by
  cases a <;> cases b <;> simp_all [Rule.order]

/-- The order as defined is the table's emission order: the list in row order carries slots 0..16. -/
theorem all_ordered : Rule.all.map Rule.order = List.range 17 := by decide

/-- FILE_BYTES_BOUND, assure/checkers/identity/adapters/python_fastapi/pipeline.py:23, mirrored from the table's
`file_bytes_bound`: a definition, not a theorem. -/
def fileBytesBound : Nat := 512 * 1024

/-- The snapshot's `error.kind` for a UTF-8 .py file that does not parse (tools/py_ast_snapshot.py:91-94). -/
inductive ParseErrorKind where
  | syntaxError | valueError | recursionError
  deriving DecidableEq, Repr

end Assure.K1Refusals
