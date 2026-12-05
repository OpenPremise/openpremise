/-! Records of the gap constructs and the four operand keys a group's kinds files declare, as a printed rule-set term
carries them: definitions of this file's own, beside the rule set (profiles/RuleSet.lean) and changing nothing in it.
They are data: no check and no read is modelled here.

WHAT THEY ARE. These are records of what a group's OWN two kinds files declare, as a printed rule-set term carries
them: the declaration's fields and nothing of what the read does with them. A construct is one entry of a file's
`gap_constructs` (kernel/src/eval/kinds.rs, its opening text, `Construct`, `ConstructKinds` and `construct`); the
four keys are those an operand may carry beyond the six a printed term knows (kernel/src/eval/kinds.rs, `Operand`:
`kind_operand`, `construct_kind_operand`, `construct_extent_operand`, `construct_ground_operand`).

WHAT A TERM DOES NOT CARRY. Where a profile's head hands tree vocabulary files to the read, those files declare more
gap constructs and the gap kind itself, and A TERM CARRIES NONE OF THAT: a term is the print of its group's four
files. So a group's rows may be read over kinds its term does not print, and the constructs a gap is held to are
those of EVERY handed file (kernel/src/eval/values.rs, `check_gap`, over every file of the list), of which a term's
list is only the group's own.

WHAT READS THEM. No row and no lookup reads a construct. Through the four operand keys the read decides a fact's
admission: a reference's text must name, before its colon, the kind that the operand named by `kind_operand` holds
(kernel/src/eval/values.rs, in `check_value`). And it finds a gap's parts: a kind one of whose operands carries
both `construct_kind_operand` and `construct_extent_operand` is a gap kind (kernel/src/eval/values.rs, `gap_operand`;
kernel/src/eval/lookup.rs, `is_gap_kind`), those two keys name the operands that hold the withheld kind and the extent
(kernel/src/eval/lookup.rs, `withheld_operand` and `extent_operand`), `construct_ground_operand` names the operand
that holds the gap's ground, and where exactly one reference operand of the gap kind, the ground apart, has the
withheld-kind operand as its `kind_operand`, the text the gap holds on it is the id of the fact the gap names
(kernel/src/eval/lookup.rs, `named_fact`).

WHAT IS MODELLED ELSEWHERE. What a gap withholds from a lookup is modelled, for every list of gap kinds:
grammar/OpsLookup.lean's `GapKind` and `withholds`, whose entries are these same keys, read from a gap kind's
declaration. The run's covering of rows by gaps (kernel/src/eval/run.rs, `covering`) has a model of its own in the
operator model (grammar/OpsCover.lean, `gapCovers`, asked in the runs `runGW` and `runGB`). The rows' composition at
this layer, profiles/RuleSet.lean's `compose`, does not use that model: it takes the withheld kinds handed in, for
every list of them.

NOT MODELLED. THE READ's CHECK OF A GAP AGAINST ITS CONSTRUCT IS MODELLED NOWHERE (kernel/src/eval/values.rs,
`check_gap`: the construct is one some handed file declares, the withheld kind is in its kinds or they are every
kind, the extent is one of its extents; and where a gap's ground is a gap of the same kind, the named gap's construct
is asked in place of the declaration). So no statement may take from this file that a document's gaps were held to
these constructs.

WHAT A STATEMENT NAMES. A statement over a group that declares gap constructs names one more condition on its
document: every gap of the document is of a construct some handed file declares, as that check holds it; it is of
the standing of the document conditions a statement already names (profiles/RuleSet.lean, `DocumentCondition`): a
refusal of the evaluator's own read, made before any operator runs.

THE WORK THAT WOULD LIFT IT: the operator model's form of that check beside its model of what a gap withholds
(grammar/OpsLookup.lean), and then a statement at this layer over the lists a term carries and the lists the tree's
files declare. -/

namespace Assure.RuleSet

/-- The kinds a gap construct may withhold: a list of kind ids, or every kind of every handed file. -/
inductive ConstructKinds where
  /-- A list of kind ids, in the declaring file's order. -/
  | list (kinds : List String)
  /-- Every kind of every handed file: the form file's fixed word, which the read refuses in every file but the one
  of the prefix the form file names, so a group's file never holds it. -/
  | every
  deriving DecidableEq, Repr

/-- One entry of a kinds file's `gap_constructs`: its id, its work words in the file's order, its kinds, and its
extents in the file's order. -/
structure GapConstruct where
  id : String
  work : List String
  kinds : ConstructKinds
  extents : List String
  deriving DecidableEq, Repr

/-- One operand of a kind that carries at least one of the four keys: the kind's id, the operand's name, and each
key's value, none where the operand does not carry that key. -/
structure OperandKeys where
  kind : String
  operand : String
  kindOperand : Option String
  constructKind : Option String
  constructExtent : Option String
  constructGround : Option String
  deriving DecidableEq, Repr

end Assure.RuleSet
