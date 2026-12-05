/-! The Lean side of the two syntax vocabulary files of the vocabulary file form:
kernel/vocab/SYN-KINDS.json (prefix `syn`) and kernel/vocab/PYSYN-KINDS.json (prefix `pysyn`), one constructor
per kind in its file's order, each list held to its file by a row of ci/spec/vocab/ROWS.json; and of the
syntax kinds' caps file kernel/vocab/SYNTAX-CAPS.json, one constructor per entry, each figure a one-line
definition, held to the file by its rows. -/

namespace VocabSyntax

/-- The kinds of SYN-KINDS.json, in its order. -/
inductive SynKind where
  | synFileOutcome | synScope | synBinding | synBindingCount | synImport | synImportTarget | synReference | synLiteral
  | synDefinition | synParameter | synDecorator | synClassBase | synCall | synCallArgument | synStatement
  | synEnclosure | synExit | synControlReach | synBindingSite | synDynamicSite | synDefinitionEdge | synGap | synNode
  deriving DecidableEq, Repr

/-- Every kind of SYN-KINDS.json, once, in its order. -/
def SynKind.all : List SynKind :=
  [.synFileOutcome, .synScope, .synBinding, .synBindingCount, .synImport, .synImportTarget, .synReference,
   .synLiteral, .synDefinition, .synParameter, .synDecorator, .synClassBase, .synCall, .synCallArgument,
   .synStatement, .synEnclosure, .synExit, .synControlReach, .synBindingSite, .synDynamicSite, .synDefinitionEdge,
   .synGap, .synNode]

/-- The list is closed at 23. -/
theorem synKind_card : SynKind.all.length = 23 := by decide

/-- Every kind of the file is in the list. -/
theorem SynKind.mem_all (k : SynKind) : k ∈ SynKind.all := by
  cases k <;> decide

/-- The kinds of PYSYN-KINDS.json, in its order. -/
inductive PysynKind where
  | pysynModuleName | pysynScopeDeclaration | pysynComparison | pysynPathPart | pysynImportLink
  | pysynConditionalExpression | pysynDeclaredInterpreterRelease | pysynPinnedPackage | pysynBooleanOperand
  | pysynReceiverWrite | pysynPackageImportedUnread | pysynDeclaredImportRoot
  | pysynSourceFileUnderNoAppRoot | pysynInterpreterFileRelease
  deriving DecidableEq, Repr

/-- Every kind of PYSYN-KINDS.json, once, in its order. -/
def PysynKind.all : List PysynKind :=
  [.pysynModuleName, .pysynScopeDeclaration, .pysynComparison, .pysynPathPart, .pysynImportLink,
   .pysynConditionalExpression, .pysynDeclaredInterpreterRelease, .pysynPinnedPackage, .pysynBooleanOperand,
   .pysynReceiverWrite, .pysynPackageImportedUnread, .pysynDeclaredImportRoot,
   .pysynSourceFileUnderNoAppRoot, .pysynInterpreterFileRelease]

/-- The list is closed at 14. -/
theorem pysynKind_card : PysynKind.all.length = 14 := by decide

/-- Every kind of the file is in the list. -/
theorem PysynKind.mem_all (k : PysynKind) : k ∈ PysynKind.all := by
  cases k <;> decide

/-- The caps of kernel/vocab/SYNTAX-CAPS.json, in its order. -/
inductive SynCap where
  | synEnclosureDepth
  deriving DecidableEq, Repr

/-- The figure of the cap syn.enclosure_depth (SYNTAX-CAPS.json `value`). -/
def synEnclosureDepth : Nat := 32

/-- Each cap's figure: the definition of the cap's own name. -/
def SynCap.value : SynCap → Nat
  | .synEnclosureDepth => VocabSyntax.synEnclosureDepth

end VocabSyntax
