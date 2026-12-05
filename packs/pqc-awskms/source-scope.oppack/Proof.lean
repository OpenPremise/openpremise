import profiles.RuleSetLookups
import profiles.RuleSetGaps
import grammar.OpsFold

/-! A profile group's rule set of the fourteenth operator as a term in the operator model's own types: the
print of tools/profile_rules_lean.py over the group's four files RULES.json, KINDS.maker.json,
KINDS.answers.json and WORDS.json, whose sha256 `source` holds. No line of this file is written by hand, and
it holds no theorem. What the term carries of the four files and what it leaves out is the program's own
text. -/

namespace Assure.PqcAwskmsSourceScopeRules

open Assure.Vocab Assure.Ops Assure.RuleSet

/-- The four files this term is the print of, each with the sha256 of its bytes. -/
def source : List (String × String) :=
  [
    ("RULES.json", "fe1b09fb4d7fc0f1b801ba9779a74ed683d5db680f75ddfac023bbb515c0cca8"),
    ("KINDS.maker.json", "4b84fd6d222681c19135c73e8668ef329d21d9aeff597bbb568a17d45c940744"),
    ("KINDS.answers.json", "93e4bab98151ff7ccaf559283bae3123427669d32257aa51b95783cb44b646e5"),
    ("WORDS.json", "2edc8c7cae7b50f2084f6697056c0998309bd592dc2811911ec7a4503a1f7a1a")]

/-- RULES.json, row 0. -/
def rule0 : EachRule where
  row :=
    { rule_id := "pqc_awskms", profile := "pqc-awskms", schema_version := 1, phase := .parseBinding, priority := 0,
      source_order := 0, input_kind := ["pqc.awskms_summary"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pqca.awskms_answer", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["pqc.awskms_summary", "pqc.awskms_summary"]
  relation := "pqc.awskms_summary"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"prohibited"⟩, "true", [], none⟩], .selection, some "fails"⟩,
    ⟨2, [⟨.literal, ⟨"complete"⟩, "false", [], none⟩], .selection, some "not_observed"⟩,
    ⟨3, [⟨.literal, ⟨"nonempty"⟩, "false", [], none⟩], .selection, some "not_observed"⟩,
    ⟨4, [⟨.literal, ⟨"prohibited"⟩, "false", [], none⟩, ⟨.literal, ⟨"complete"⟩, "true", [], none⟩, ⟨.literal, ⟨"nonempty"⟩, "true", [], none⟩], .selection, some "holds"⟩,
    ⟨5, [], .selection, some "not_observed"⟩]⟩
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "PQC-KMS-1"⟩]⟩
  expects := []
  cap := 4096

/-- RULES.json: the rows in the file's order. -/
def rules : List EachRule :=
  [rule0]

/-- KINDS.maker.json's kinds. -/
def makerKinds : List KindDecl :=
  [
    ⟨"pqc.awskms_summary", [⟨"site", .string, false, none, .identity, none, none⟩, ⟨"prohibited", .boolean, false, none, .value, none, none⟩, ⟨"complete", .boolean, false, none, .value, none, none⟩, ⟨"nonempty", .boolean, false, none, .value, none, none⟩], none⟩]

/-- KINDS.answers.json's kinds. -/
def answerKinds : List KindDecl :=
  [
    ⟨"pqca.awskms_answer", [⟨"obligation", .string, false, some ["PQC-KMS-1"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "missing_method", "our_limit", "missing_premise", "vacuous", "not_observed", "no_case", "representation", "not_evaluated"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩]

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
  [("pqca.awskms_answer", [("obligation", ["PQC-KMS-1"])])]

end Assure.PqcAwskmsSourceScopeRules
