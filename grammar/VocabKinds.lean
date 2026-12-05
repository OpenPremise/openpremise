/-! The Lean side of the vocabulary file form's closed words (kernel/vocab/KIND-FILE.json), of one vocabulary file
of the form (kernel/vocab/PLANT-KINDS.json, named `plants`) and, beside it, of the trunk's own file of the form
(kernel/vocab/TRUNK-KINDS.json, named `trunk`), each held to its file by a vocab_agree row (ci/spec/vocab/ROWS.json).
The plants file declares an operand of each type and of each sort. -/

namespace Assure.VocabKinds

/-- Who writes a kind (KIND-FILE.json `writers`). -/
inductive Writer where
  | factMaker | evaluator
  deriving DecidableEq, Repr

/-- An operand's type (KIND-FILE.json `types`). -/
inductive OperandType where
  | string | integer | boolean | kind | reference
  deriving DecidableEq, Repr

/-- An operand's sort (KIND-FILE.json `sorts`). -/
inductive OperandSort where
  | identity | value | note
  deriving DecidableEq, Repr

/-- Whose work a gap is (KIND-FILE.json `work_kinds`). -/
inductive WorkKind where
  | requirementText | pinRelease | readerConstruct | certificate | unit | footing | modelPremise | input | declaration
  deriving DecidableEq, Repr

/-- The plants file's kinds, in its order (PLANT-KINDS.json `kinds[*].lean`). -/
inductive PlantKind where
  | plantItem | plantCount | plantRecord | plantAnswer | plantGap
  deriving DecidableEq, Repr

/-- The trunk's own file's kinds, in its order (TRUNK-KINDS.json `kinds[*].lean`). -/
inductive TrunkKind where
  | trunkInputListing | trunkInputPair | trunkWalkLeftOut | trunkDeclNote | trunkDeclDefault | trunkDeclMark
  deriving DecidableEq, Repr

/-- Every one of the trunk's own file's kinds, once, in its order. -/
def TrunkKind.all : List TrunkKind :=
  [.trunkInputListing, .trunkInputPair, .trunkWalkLeftOut, .trunkDeclNote, .trunkDeclDefault, .trunkDeclMark]

/-- The trunk's own file is closed at six kinds. -/
theorem TrunkKind.all_length : TrunkKind.all.length = 6 := by decide

/-- The trunk's own file's gap constructs, in its order (the last part of each TRUNK-KINDS.json `gap_constructs[*].id`). -/
inductive TrunkConstruct where
  | no_built_maker | input_listing_not_summed
  | maker_stopped
  | input_pair_not_summed | walk_left_out_not_told | input_holds_entries_not_listed
  deriving DecidableEq, Repr

/-- Every one of the trunk's own file's gap constructs, once, in its order. -/
def TrunkConstruct.all : List TrunkConstruct :=
  [.no_built_maker, .input_listing_not_summed, .maker_stopped, .input_pair_not_summed, .walk_left_out_not_told,
   .input_holds_entries_not_listed]

/-- The trunk's own file is closed at six gap constructs. -/
theorem TrunkConstruct.all_length : TrunkConstruct.all.length = 6 := by decide

end Assure.VocabKinds
