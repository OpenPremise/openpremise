import profiles.RuleSetLookups
import profiles.RuleSetGaps
import grammar.OpsFold

/-! A profile group's rule set of the fourteenth operator as a term in the operator model's own types: the
print of tools/profile_rules_lean.py over the group's four files RULES.json, KINDS.maker.json,
KINDS.answers.json and WORDS.json, whose sha256 `source` holds. No line of this file is written by hand, and
it holds no theorem. What the term carries of the four files and what it leaves out is the program's own
text. -/

namespace Assure.PqcAwsEdgeStrictRules

open Assure.Vocab Assure.Ops Assure.RuleSet

/-- The four files this term is the print of, each with the sha256 of its bytes. -/
def source : List (String × String) :=
  [
    ("RULES.json", "9b4c96383eb7c19b605deec3a65adc8d60494cdcb9486ccf96eaeeb62c8d9387"),
    ("KINDS.maker.json", "ed72e047ec92775263b8d263c08f4d6618136d04b60b37762285c8a50db520d8"),
    ("KINDS.answers.json", "6bd752f5c10fb23c9e80149a646e7e9f3bb73d2a7827a839ec333c1b790cde73"),
    ("WORDS.json", "dfdc3ad924d292120c82b173b91c169a0387e3977a90d83a0a69a33a6bdcd9ef")]

/-- RULES.json, row 0. -/
def rule0 : EachRule where
  row :=
    { rule_id := "bundle_each", profile := "pqc-aws-edge", schema_version := 1, phase := .parseBinding, priority := 0,
      source_order := 0, input_kind := ["pqaws.bundle"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pqawsa.route", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pqaws.bundle", "pqaws.bundle"]
  relation := "pqaws.bundle"
  order := .source
  keys := [⟨⟨"site"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"state"⟩, "disallowed", [], none⟩], .selection, some "fails"⟩,
    ⟨2, [⟨.literal, ⟨"state"⟩, "transition", [], none⟩], .selection, some "fails"⟩,
    ⟨3, [⟨.literal, ⟨"state"⟩, "unknown", [], none⟩], .selection, some "not_observed"⟩,
    ⟨4, [⟨.literal, ⟨"state"⟩, "strict", [], none⟩], .selection, some "holds"⟩,
    ⟨5, [], .selection, some "not_observed"⟩]⟩
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "PQC-AWS-EDGE-1"⟩]⟩
  expects := []
  cap := 4096

/-- RULES.json, row 1. -/
def rule1 : EachRule where
  row :=
    { rule_id := "fold.strict", profile := "pqc-aws-edge", schema_version := 1, phase := .parseBinding, priority := 1,
      source_order := 1, input_kind := ["pqawsa.route"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pqawsa.obligation", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["pqawsa.route", "pqawsa.route"]
  relation := "pqawsa.route"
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
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "PQC-AWS-EDGE-1"⟩]⟩
  expects := [⟨"bundle_each", [("obligation", "PQC-AWS-EDGE-1")]⟩]
  cap := 64

/-- RULES.json: the rows in the file's order. -/
def rules : List EachRule :=
  [rule0, rule1]

/-- KINDS.maker.json's kinds. -/
def makerKinds : List KindDecl :=
  [
    ⟨"pqaws.bundle", [⟨"site", .string, false, none, .identity, none, none⟩, ⟨"state", .string, false, some ["strict", "transition", "disallowed", "unknown"], .value, none, none⟩], none⟩]

/-- KINDS.answers.json's kinds. -/
def answerKinds : List KindDecl :=
  [
    ⟨"pqawsa.route", [⟨"site", .string, true, none, .identity, none, none⟩, ⟨"obligation", .string, false, some ["PQC-AWS-EDGE-1"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "missing_method", "our_limit", "missing_premise", "vacuous", "not_observed", "no_case", "representation", "not_evaluated"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"pqawsa.obligation", [⟨"obligation", .string, false, some ["PQC-AWS-EDGE-1"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "missing_method", "our_limit", "missing_premise", "vacuous", "not_observed", "no_case", "representation", "not_evaluated"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩]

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
    ("pqawsa.route", [("obligation", ["PQC-AWS-EDGE-1"])]),
    ("pqawsa.obligation", [("obligation", ["PQC-AWS-EDGE-1"])])]

end Assure.PqcAwsEdgeStrictRules
