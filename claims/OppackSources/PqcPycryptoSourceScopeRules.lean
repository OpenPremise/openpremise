import profiles.RuleSetLookups
import profiles.RuleSetGaps
import grammar.OpsFold

/-! A profile group's rule set of the fourteenth operator as a term in the operator model's own types: the
print of tools/profile_rules_lean.py over the group's four files RULES.json, KINDS.maker.json,
KINDS.answers.json and WORDS.json, whose sha256 `source` holds. No line of this file is written by hand, and
it holds no theorem. What the term carries of the four files and what it leaves out is the program's own
text. -/

namespace Assure.PqcPycryptoSourceScopeRules

open Assure.Vocab Assure.Ops Assure.RuleSet

/-- The four files this term is the print of, each with the sha256 of its bytes. -/
def source : List (String × String) :=
  [
    ("RULES.json", "aca648cbc1e9c67a54101975c80d059b583860dc55c13a6c0b75caba80848000"),
    ("KINDS.maker.json", "400613c629a2348470cdfb4cd0445121f2eecf68bbaf36359c0b7ee3a7410f39"),
    ("KINDS.answers.json", "6d9d3ebe7ca6890ab00630c0d664254cc03f01bb9c704c153b1ed0f1649d192d"),
    ("WORDS.json", "172214922eeecd52480d34d98ec892187b4073112f6ad2e4b0f06fe3f3ee1d00")]

/-- RULES.json, row 0. -/
def rule0 : EachRule where
  row :=
    { rule_id := "pqc_pycrypto", profile := "pqc-pycrypto", schema_version := 1, phase := .parseBinding,
      priority := 0, source_order := 0, input_kind := ["pqc.pycrypto_summary"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pqca.pycrypto_answer", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["pqc.pycrypto_summary", "pqc.pycrypto_summary"]
  relation := "pqc.pycrypto_summary"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"prohibited"⟩, "true", [], none⟩], .selection, some "fails"⟩,
    ⟨2, [⟨.literal, ⟨"complete"⟩, "false", [], none⟩], .selection, some "not_observed"⟩,
    ⟨3, [⟨.literal, ⟨"nonempty"⟩, "false", [], none⟩], .selection, some "not_observed"⟩,
    ⟨4, [⟨.literal, ⟨"prohibited"⟩, "false", [], none⟩, ⟨.literal, ⟨"complete"⟩, "true", [], none⟩, ⟨.literal, ⟨"nonempty"⟩, "true", [], none⟩], .selection, some "holds"⟩,
    ⟨5, [], .selection, some "not_observed"⟩]⟩
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "PQC-PYCRYPTO-1"⟩]⟩
  expects := []
  cap := 4096

/-- RULES.json: the rows in the file's order. -/
def rules : List EachRule :=
  [rule0]

/-- KINDS.maker.json's kinds. -/
def makerKinds : List KindDecl :=
  [
    ⟨"pqc.pycrypto_summary", [⟨"site", .string, false, none, .identity, none, none⟩, ⟨"prohibited", .boolean, false, none, .value, none, none⟩, ⟨"complete", .boolean, false, none, .value, none, none⟩, ⟨"nonempty", .boolean, false, none, .value, none, none⟩], none⟩]

/-- KINDS.answers.json's kinds. -/
def answerKinds : List KindDecl :=
  [
    ⟨"pqca.pycrypto_answer", [⟨"obligation", .string, false, some ["PQC-PYCRYPTO-1"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "missing_method", "our_limit", "missing_premise", "vacuous", "not_observed", "no_case", "representation", "not_evaluated"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩]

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
  [("pqca.pycrypto_answer", [("obligation", ["PQC-PYCRYPTO-1"])])]

end Assure.PqcPycryptoSourceScopeRules
