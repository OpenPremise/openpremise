import grammar.Ops
import grammar.OpsLookup
import profiles.RuleSetGaps

/-! A kinds file of the tree's own vocabulary as a term in the operator model's own types: the print of
tools/profile_rules_lean.py --vocabulary over the one file whose name and sha256 `source` holds. No line of
this file is written by hand, and it holds no theorem. What the term carries of the file and what it leaves
out is the program's own text. -/

namespace Assure.Vocabulary.TrunkKind

open Assure.Vocab Assure.Ops Assure.RuleSet

/-- The file this term is the print of, with the sha256 of its bytes. -/
def source : String × String :=
  ("TRUNK-KINDS.json", "32aecd169f4e877a77d03f50cb47d366f071699c66696d0b766fa77a4f57703c")

/-- The file's kinds, in its order. -/
def kinds : List KindDecl :=
  [
    ⟨"trunk.input_listing", [⟨"listing_sha256", .string, false, none, .value, none, none⟩], none⟩,
    ⟨"trunk.input_pair", [⟨"pair_sha256", .string, false, none, .value, none, none⟩], none⟩,
    ⟨"trunk.walk_left_out", [⟨"symlinks", .integer, false, none, .value, none, none⟩, ⟨"under_pycache", .integer, false, none, .value, none, none⟩, ⟨"not_regular", .integer, false, none, .value, none, none⟩, ⟨"folders_with_no_listed_file", .integer, false, none, .value, none, none⟩], none⟩,
    ⟨"trunk.decl_note", [⟨"member", .string, false, none, .identity, none, none⟩, ⟨"note", .string, false, some ["default_taken", "not_given", "added", "moved", "not_carried"], .value, none, none⟩, ⟨"other_name", .string, true, none, .value, none, none⟩, ⟨"left_out_by_pattern", .integer, true, none, .value, none, none⟩, ⟨"left_out_by_cap", .integer, true, none, .value, none, none⟩], none⟩,
    ⟨"trunk.decl_default", [⟨"member", .string, false, none, .identity, none, none⟩, ⟨"place", .integer, false, none, .identity, none, none⟩, ⟨"entry", .string, false, none, .value, none, none⟩], none⟩,
    ⟨"trunk.decl_mark", [⟨"place", .string, false, some ["leading"], .identity, none, none⟩], none⟩]

/-- The file's gap kinds, in its order: each kind one of whose operands carries both construct keys. -/
def gapKinds : List GapKind :=
  []

/-- The operands that carry one of the four operand keys, each key as some text or none. -/
def operandKeys : List OperandKeys :=
  []

/-- The gap constructs the file declares. -/
def gapConstructs : List GapConstruct :=
  [
    ⟨"trunk.no_built_maker", ["unit"], .every, ["input"]⟩,
    ⟨"trunk.input_listing_not_summed", ["input", "reader_construct"], .list ["trunk.input_listing"], ["input"]⟩,
    ⟨"trunk.maker_stopped", ["unit"], .every, ["input"]⟩,
    ⟨"trunk.input_pair_not_summed", ["input", "reader_construct"], .list ["trunk.input_pair"], ["input"]⟩,
    ⟨"trunk.walk_left_out_not_told", ["input", "reader_construct"], .list ["trunk.walk_left_out"], ["input"]⟩,
    ⟨"trunk.input_holds_entries_not_listed", ["input"], .list ["trunk.input_pair"], ["input"]⟩]

end Assure.Vocabulary.TrunkKind
