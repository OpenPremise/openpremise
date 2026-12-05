import profiles.RuleSetLookups
import profiles.RuleSetGaps
import grammar.OpsFold

/-! A profile group's rule set of the fourteenth operator as a term in the operator model's own types: the
print of tools/profile_rules_lean.py over the group's four files RULES.json, KINDS.maker.json,
KINDS.answers.json and WORDS.json, whose sha256 `source` holds. No line of this file is written by hand, and
it holds no theorem. What the term carries of the four files and what it leaves out is the program's own
text. -/

namespace Assure.JavascriptNextjsGuardRules

open Assure.Vocab Assure.Ops Assure.RuleSet

/-- The four files this term is the print of, each with the sha256 of its bytes. -/
def source : List (String × String) :=
  [
    ("RULES.json", "f6b965619f7945b5de082b2a502a2ff815872f8c3dc2245aaf4cd73364ce59c2"),
    ("KINDS.maker.json", "23ec98ed09ad85f1591ab2cfd3041a45a2113124dde3027480d495f49c4b0ce9"),
    ("KINDS.answers.json", "16d351738d48f1ab872a58e55373f583eeefde0f4644f446211879d67046e8b4"),
    ("WORDS.json", "799d1d1f5dc2632db9dfbc77cd561d1420e6a22122fcac9e9698e9b9d40e26aa")]

/-- RULES.json, row 0. -/
def rule0 : EachRule where
  row :=
    { rule_id := "nextjs_guard_word", profile := "javascript-nextjs", schema_version := 1, phase := .parseBinding,
      priority := 0, source_order := 0, input_kind := ["nextjs.guard"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "nextjsa.guard", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["nextjs.guard", "nextjs.guard"]
  relation := "nextjs.guard"
  order := .source
  keys := [⟨⟨"state"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"state"⟩, "exposed", [], none⟩], .selection, some "fails"⟩,
    ⟨2, [⟨.literal, ⟨"state"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩,
    ⟨3, [⟨.literal, ⟨"state"⟩, "guarded", [], none⟩], .selection, some "holds"⟩,
    ⟨4, [], .selection, some "unread"⟩]⟩
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "NEXTJS-AUTH-1"⟩]⟩
  expects := []
  cap := 4096

/-- RULES.json: the rows in the file's order. -/
def rules : List EachRule :=
  [rule0]

/-- KINDS.maker.json's kinds. -/
def makerKinds : List KindDecl :=
  [
    ⟨"nextjs.assumed_shape", [⟨"shape", .string, false, none, .identity, none, none⟩, ⟨"path", .string, false, none, .identity, none, none⟩, ⟨"line", .integer, false, none, .identity, none, none⟩, ⟨"on_kind", .kind, false, none, .value, none, none⟩, ⟨"on", .reference, false, none, .identity, none, none⟩], none⟩,
    ⟨"nextjs.guard", [⟨"state", .string, false, some ["guarded", "exposed", "unread", "no_case"], .identity, none, none⟩, ⟨"method", .string, true, none, .note, none, none⟩, ⟨"route", .string, true, none, .note, none, none⟩, ⟨"source", .string, true, none, .note, none, none⟩, ⟨"line", .integer, true, none, .note, none, none⟩, ⟨"release", .string, true, none, .value, none, none⟩], none⟩]

/-- KINDS.answers.json's kinds. -/
def answerKinds : List KindDecl :=
  [
    ⟨"nextjsa.guard", [⟨"state", .string, true, some ["guarded", "exposed", "unread", "no_case"], .identity, none, none⟩, ⟨"obligation", .string, false, some ["NEXTJS-AUTH-1"], .identity, none, none⟩, ⟨"word", .string, true, some ["fails", "unread", "holds", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩]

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
  [⟨"nextjs.assumed_shape", "on", some "on_kind", none, none, none⟩]

/-- WORDS.json: the no-case word, each word with its reading, and the order. -/
def words : Fold.WordsFile where
  noCase := "no_case"
  words := [
    ⟨"fails", some .disproven, none⟩,
    ⟨"unread", some .notEstablished, none⟩,
    ⟨"holds", some .holds, none⟩,
    ⟨"no_case", none, none⟩]
  order := ["fails", "unread", "holds", "no_case"]

/-- WORDS.json's answer kinds, each with its stamp fields and their literals. -/
def answerStamps : List (String × List (String × List String)) :=
  [("nextjsa.guard", [("obligation", ["NEXTJS-AUTH-1"])])]

end Assure.JavascriptNextjsGuardRules
