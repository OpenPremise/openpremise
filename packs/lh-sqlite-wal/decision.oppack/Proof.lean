import profiles.RuleSetLookups
import profiles.RuleSetGaps
import grammar.OpsFold

/-! A profile group's rule set of the fourteenth operator as a term in the operator model's own types: the
print of tools/profile_rules_lean.py over the group's four files RULES.json, KINDS.maker.json,
KINDS.answers.json and WORDS.json, whose sha256 `source` holds. No line of this file is written by hand, and
it holds no theorem. What the term carries of the four files and what it leaves out is the program's own
text. -/

namespace Assure.LhSqliteWalDecisionRules

open Assure.Vocab Assure.Ops Assure.RuleSet

/-- The four files this term is the print of, each with the sha256 of its bytes. -/
def source : List (String × String) :=
  [
    ("RULES.json", "b2ca9c32fcddd913481e6a29586dbaf127d6260b5f84ac7137c27f7a3a8eb235"),
    ("KINDS.maker.json", "15036f23fc56f1a35ccdff6c5f967ccaf1517167f9986e725ef4702e23334b50"),
    ("KINDS.answers.json", "3bffb56c8fc7fecd6af931ad0945d88f8b92ff221d9c2231f3cf6307765c4b2d"),
    ("WORDS.json", "ef3ad93ed8a293a7a116258c770713d6f7fc325bc88962d050e1c0f3adc681df")]

/-- RULES.json, row 0. -/
def rule0 : EachRule where
  row :=
    { rule_id := "site_each", profile := "lh-sqlite-wal", schema_version := 1, phase := .parseBinding, priority := 0,
      source_order := 0, input_kind := ["l6f9b9.site"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "l6f9b9a.site", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["l6f9b9.site", "l6f9b9.site"]
  relation := "l6f9b9.site"
  order := .source
  keys := [⟨⟨"site"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"reader_view"⟩, "lagged", [], none⟩], .selection, some "fails"⟩,
    ⟨2, [⟨.literal, ⟨"reader_view"⟩, "latest", [], none⟩], .selection, some "holds"⟩,
    ⟨3, [], .selection, some "not_observed"⟩]⟩
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "HARVEST-SQLITE-WAL"⟩]⟩
  expects := []
  cap := 4096

/-- RULES.json, row 1. -/
def rule1 : EachRule where
  row :=
    { rule_id := "fold.sites", profile := "lh-sqlite-wal", schema_version := 1, phase := .parseBinding, priority := 1,
      source_order := 1, input_kind := ["l6f9b9a.site"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "l6f9b9a.obligation", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["l6f9b9a.site", "l6f9b9a.site"]
  relation := "l6f9b9a.site"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "not_evaluated", [], none⟩], .selection, some "not_evaluated"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "our_limit", [], none⟩], .selection, some "our_limit"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "missing_premise", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "HARVEST-SQLITE-WAL"⟩]⟩
  expects := [⟨"site_each", [("obligation", "HARVEST-SQLITE-WAL")]⟩]
  cap := 4096

/-- RULES.json: the rows in the file's order. -/
def rules : List EachRule :=
  [rule0, rule1]

/-- KINDS.maker.json's kinds. -/
def makerKinds : List KindDecl :=
  [
    ⟨"l6f9b9.site", [⟨"site", .string, false, none, .identity, none, none⟩, ⟨"reader_view", .string, false, some ["latest", "lagged", "unknown"], .value, none, none⟩], none⟩]

/-- KINDS.answers.json's kinds. -/
def answerKinds : List KindDecl :=
  [
    ⟨"l6f9b9a.site", [⟨"site", .string, true, none, .identity, none, none⟩, ⟨"obligation", .string, false, some ["HARVEST-SQLITE-WAL"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "missing_method", "our_limit", "missing_premise", "vacuous", "not_observed", "no_case", "representation", "not_evaluated"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"l6f9b9a.obligation", [⟨"obligation", .string, false, some ["HARVEST-SQLITE-WAL"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "missing_method", "our_limit", "missing_premise", "vacuous", "not_observed", "no_case", "representation", "not_evaluated"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩]

/-- The member lookups the two kinds files declare. -/
def members : List Member :=
  []

/-- Every lookup the two kinds files declare: a membership, a copy or a count. -/
def lookups : List Lookup :=
  []

/-- The kinds that declare an `empty`. -/
def emptyKinds : List String :=
  []

/-- The gap constructs the two kinds files declare. -/
def gapConstructs : List GapConstruct :=
  []

/-- The operands that carry one of the four operand keys, each key as some text or none. -/
def operandKeys : List OperandKeys :=
  []

/-- WORDS.json: the no-case word, each word with its reading, and the order. -/
def words : Fold.WordsFile where
  noCase := "no_case"
  words := [
    ⟨"holds", some .holds, none⟩,
    ⟨"fails", some .disproven, none⟩,
    ⟨"missing_method", some .notEstablished, none⟩,
    ⟨"our_limit", some .notEstablished, none⟩,
    ⟨"missing_premise", some .notEstablished, none⟩,
    ⟨"vacuous", some .notEstablished, none⟩,
    ⟨"not_observed", some .notEstablished, none⟩,
    ⟨"no_case", none, none⟩,
    ⟨"representation", some .notEstablished, none⟩,
    ⟨"not_evaluated", some .notEstablished, none⟩]
  order := ["not_evaluated", "representation", "missing_method", "our_limit", "missing_premise", "fails", "not_observed", "vacuous", "holds", "no_case"]

/-- WORDS.json's answer kinds, each with its stamp fields and their literals. -/
def answerStamps : List (String × List (String × List String)) :=
  [
    ("l6f9b9a.site", [("obligation", ["HARVEST-SQLITE-WAL"])]),
    ("l6f9b9a.obligation", [("obligation", ["HARVEST-SQLITE-WAL"])])]

end Assure.LhSqliteWalDecisionRules
