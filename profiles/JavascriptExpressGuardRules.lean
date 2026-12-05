import profiles.RuleSetLookups
import profiles.RuleSetGaps
import grammar.OpsFold

/-! A profile group's rule set of the fourteenth operator as a term in the operator model's own types: the
print of tools/profile_rules_lean.py over the group's four files RULES.json, KINDS.maker.json,
KINDS.answers.json and WORDS.json, whose sha256 `source` holds. No line of this file is written by hand, and
it holds no theorem. What the term carries of the four files and what it leaves out is the program's own
text. -/

namespace Assure.JavascriptExpressGuardRules

open Assure.Vocab Assure.Ops Assure.RuleSet

/-- The four files this term is the print of, each with the sha256 of its bytes. -/
def source : List (String × String) :=
  [
    ("RULES.json", "5022d2b15668853393d837dc4279e490e0ace13ffb610531261a4460b357f630"),
    ("KINDS.maker.json", "930652ee8230cee5cb0b09cba0a85661bd98ddef1f7fc64c89c7d6db23a797cf"),
    ("KINDS.answers.json", "aa822da193b6b4224710bbef9758954dd380fe4a5007a58b92b8ed48d7de35d1"),
    ("WORDS.json", "7de6dacfccaa4c8c6bc31e072c97eb25ec45be2696bb08223b7079dd03403341")]

/-- RULES.json, row 0. -/
def rule0 : EachRule where
  row :=
    { rule_id := "express_guard_word", profile := "javascript-express", schema_version := 1, phase := .parseBinding,
      priority := 0, source_order := 0, input_kind := ["express.guard"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "expressa.guard", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["express.guard", "express.guard"]
  relation := "express.guard"
  order := .source
  keys := [⟨⟨"state"⟩, .string⟩, ⟨⟨"dispatch"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"state"⟩, "exposed", [], none⟩, ⟨.literal, ⟨"dispatch"⟩, "unsigned_reaches", [], none⟩], .selection, some "fails"⟩,
    ⟨2, [⟨.literal, ⟨"state"⟩, "custom", [], none⟩, ⟨.literal, ⟨"dispatch"⟩, "external_separates", [], none⟩], .selection, some "external_guard"⟩,
    ⟨3, [⟨.literal, ⟨"state"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩,
    ⟨4, [⟨.literal, ⟨"state"⟩, "guarded", [], none⟩, ⟨.literal, ⟨"dispatch"⟩, "identity_separates", [], none⟩], .selection, some "holds"⟩,
    ⟨5, [], .selection, some "unread"⟩]⟩
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "EXPRESS-AUTH-1"⟩]⟩
  expects := []
  cap := 4096

/-- RULES.json: the rows in the file's order. -/
def rules : List EachRule :=
  [rule0]

/-- KINDS.maker.json's kinds. -/
def makerKinds : List KindDecl :=
  [
    ⟨"express.guard", [⟨"state", .string, false, some ["guarded", "exposed", "custom", "unread", "no_case"], .identity, none, none⟩, ⟨"places", .string, false, none, .note, none, none⟩, ⟨"detail", .string, false, none, .note, none, none⟩, ⟨"rules_sha256", .string, false, none, .value, none, none⟩, ⟨"method", .string, true, none, .note, none, none⟩, ⟨"route", .string, true, none, .note, none, none⟩, ⟨"source", .string, true, none, .note, none, none⟩, ⟨"line", .integer, true, none, .note, none, none⟩, ⟨"dispatch", .string, false, some ["unsigned_reaches", "identity_separates", "external_separates", "unknown"], .value, none, none⟩, ⟨"dispatch_sha256", .string, false, none, .value, none, none⟩, ⟨"chains", .string, false, none, .note, none, none⟩], none⟩]

/-- KINDS.answers.json's kinds. -/
def answerKinds : List KindDecl :=
  [
    ⟨"expressa.guard", [⟨"state", .string, true, some ["guarded", "exposed", "custom", "unread", "no_case"], .identity, none, none⟩, ⟨"dispatch", .string, true, some ["unsigned_reaches", "identity_separates", "external_separates", "unknown"], .identity, none, none⟩, ⟨"obligation", .string, false, some ["EXPRESS-AUTH-1"], .identity, none, none⟩, ⟨"word", .string, true, some ["fails", "external_guard", "unread", "holds", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩]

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
    ⟨"fails", some .disproven, none⟩,
    ⟨"external_guard", some .notEstablished, none⟩,
    ⟨"unread", some .notEstablished, none⟩,
    ⟨"holds", some .holds, none⟩,
    ⟨"no_case", none, none⟩]
  order := ["fails", "external_guard", "unread", "holds", "no_case"]

/-- WORDS.json's answer kinds, each with its stamp fields and their literals. -/
def answerStamps : List (String × List (String × List String)) :=
  [("expressa.guard", [("obligation", ["EXPRESS-AUTH-1"])])]

end Assure.JavascriptExpressGuardRules
