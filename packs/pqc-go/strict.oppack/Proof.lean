import profiles.RuleSetLookups
import profiles.RuleSetGaps
import grammar.OpsFold

/-! A profile group's rule set of the fourteenth operator as a term in the operator model's own types: the
print of tools/profile_rules_lean.py over the group's four files RULES.json, KINDS.maker.json,
KINDS.answers.json and WORDS.json, whose sha256 `source` holds. No line of this file is written by hand, and
it holds no theorem. What the term carries of the four files and what it leaves out is the program's own
text. -/

namespace Assure.PqcGoStrictRules

open Assure.Vocab Assure.Ops Assure.RuleSet

/-- The four files this term is the print of, each with the sha256 of its bytes. -/
def source : List (String × String) :=
  [
    ("RULES.json", "a2b2623d2c9892fdf9da20758a4c20340d94d76e514343b40f0d73c28d9a1fc4"),
    ("KINDS.maker.json", "d3e2b38a0702832cac1ee6e743b7125ded924756afd3ee7af1d03dec246ad71a"),
    ("KINDS.answers.json", "31e6b7aaa46210e7e13cec0103b2678464feaadcc9ecb0251981d952c6f8497a"),
    ("WORDS.json", "6a9754436e81a9f591d2505553d4e1317163240c83d02abd5ed74541a5157d81")]

/-- RULES.json, row 0. -/
def rule0 : EachRule where
  row :=
    { rule_id := "bundle_each", profile := "pqc-go", schema_version := 1, phase := .parseBinding, priority := 0,
      source_order := 0, input_kind := ["pqgo.bundle"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pqgoa.route", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pqgo.bundle", "pqgo.bundle"]
  relation := "pqgo.bundle"
  order := .source
  keys := [⟨⟨"site"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"state"⟩, "disallowed", [], none⟩], .selection, some "fails"⟩,
    ⟨2, [⟨.literal, ⟨"state"⟩, "transition", [], none⟩], .selection, some "fails"⟩,
    ⟨3, [⟨.literal, ⟨"state"⟩, "unknown", [], none⟩], .selection, some "not_observed"⟩,
    ⟨4, [⟨.literal, ⟨"state"⟩, "strict", [], none⟩], .selection, some "holds"⟩,
    ⟨5, [], .selection, some "not_observed"⟩]⟩
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "PQC-GO-TLS-1"⟩]⟩
  expects := []
  cap := 4096

/-- RULES.json, row 1. -/
def rule1 : EachRule where
  row :=
    { rule_id := "fold.strict", profile := "pqc-go", schema_version := 1, phase := .parseBinding, priority := 1,
      source_order := 1, input_kind := ["pqgoa.route"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pqgoa.obligation", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["pqgoa.route", "pqgoa.route"]
  relation := "pqgoa.route"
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
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "PQC-GO-TLS-1"⟩]⟩
  expects := [⟨"bundle_each", [("obligation", "PQC-GO-TLS-1")]⟩]
  cap := 64

/-- RULES.json: the rows in the file's order. -/
def rules : List EachRule :=
  [rule0, rule1]

/-- KINDS.maker.json's kinds. -/
def makerKinds : List KindDecl :=
  [
    ⟨"pqgo.bundle", [⟨"site", .string, false, none, .identity, none, none⟩, ⟨"state", .string, false, some ["strict", "transition", "disallowed", "unknown"], .value, none, none⟩], none⟩]

/-- KINDS.answers.json's kinds. -/
def answerKinds : List KindDecl :=
  [
    ⟨"pqgoa.route", [⟨"site", .string, true, none, .identity, none, none⟩, ⟨"obligation", .string, false, some ["PQC-GO-TLS-1"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "missing_method", "our_limit", "missing_premise", "vacuous", "not_observed", "no_case", "representation", "not_evaluated"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"pqgoa.obligation", [⟨"obligation", .string, false, some ["PQC-GO-TLS-1"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "missing_method", "our_limit", "missing_premise", "vacuous", "not_observed", "no_case", "representation", "not_evaluated"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩]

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
  [("pqgoa.route", [("obligation", ["PQC-GO-TLS-1"])]), ("pqgoa.obligation", [("obligation", ["PQC-GO-TLS-1"])])]

end Assure.PqcGoStrictRules
