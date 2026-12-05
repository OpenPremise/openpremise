import profiles.RuleSetLookups
import profiles.RuleSetGaps
import grammar.OpsFold

/-! A profile group's rule set of the fourteenth operator as a term in the operator model's own types: the
print of tools/profile_rules_lean.py over the group's four files RULES.json, KINDS.maker.json,
KINDS.answers.json and WORDS.json, whose sha256 `source` holds. No line of this file is written by hand, and
it holds no theorem. What the term carries of the four files and what it leaves out is the program's own
text. -/

namespace Assure.PqcK8sStrictRules

open Assure.Vocab Assure.Ops Assure.RuleSet

/-- The four files this term is the print of, each with the sha256 of its bytes. -/
def source : List (String × String) :=
  [
    ("RULES.json", "ff63b8878b1b12a1121521f9d5e44a9d11e9dea52a4515bafe7977e91b0bf53a"),
    ("KINDS.maker.json", "0532d17627390c7a6e36d45722a5fd986bd09c824cbaa7eaf64012d3c55442ba"),
    ("KINDS.answers.json", "05ae923fbe001c5675f545c208c851ab12ec5788266580e6510b1d3c3f6d1cc0"),
    ("WORDS.json", "07ee25506215a5bde35211b8b1b5ef4e295ebcbed7c252d617b35c285296d0b9")]

/-- RULES.json, row 0. -/
def rule0 : EachRule where
  row :=
    { rule_id := "bundle_each", profile := "pqc-k8s", schema_version := 1, phase := .parseBinding, priority := 0,
      source_order := 0, input_kind := ["pqk8s.bundle"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pqk8sa.route", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pqk8s.bundle", "pqk8s.bundle"]
  relation := "pqk8s.bundle"
  order := .source
  keys := [⟨⟨"site"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"state"⟩, "disallowed", [], none⟩], .selection, some "fails"⟩,
    ⟨2, [⟨.literal, ⟨"state"⟩, "transition", [], none⟩], .selection, some "fails"⟩,
    ⟨3, [⟨.literal, ⟨"state"⟩, "unknown", [], none⟩], .selection, some "not_observed"⟩,
    ⟨4, [⟨.literal, ⟨"state"⟩, "strict", [], none⟩], .selection, some "holds"⟩,
    ⟨5, [], .selection, some "not_observed"⟩]⟩
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "PQC-K8S-TLS-1"⟩]⟩
  expects := []
  cap := 4096

/-- RULES.json, row 1. -/
def rule1 : EachRule where
  row :=
    { rule_id := "fold.strict", profile := "pqc-k8s", schema_version := 1, phase := .parseBinding, priority := 1,
      source_order := 1, input_kind := ["pqk8sa.route"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pqk8sa.obligation", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["pqk8sa.route", "pqk8sa.route"]
  relation := "pqk8sa.route"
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
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "PQC-K8S-TLS-1"⟩]⟩
  expects := [⟨"bundle_each", [("obligation", "PQC-K8S-TLS-1")]⟩]
  cap := 64

/-- RULES.json: the rows in the file's order. -/
def rules : List EachRule :=
  [rule0, rule1]

/-- KINDS.maker.json's kinds. -/
def makerKinds : List KindDecl :=
  [
    ⟨"pqk8s.bundle", [⟨"site", .string, false, none, .identity, none, none⟩, ⟨"state", .string, false, some ["strict", "transition", "disallowed", "unknown"], .value, none, none⟩], none⟩]

/-- KINDS.answers.json's kinds. -/
def answerKinds : List KindDecl :=
  [
    ⟨"pqk8sa.route", [⟨"site", .string, true, none, .identity, none, none⟩, ⟨"obligation", .string, false, some ["PQC-K8S-TLS-1"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "missing_method", "our_limit", "missing_premise", "vacuous", "not_observed", "no_case", "representation", "not_evaluated"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"pqk8sa.obligation", [⟨"obligation", .string, false, some ["PQC-K8S-TLS-1"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "missing_method", "our_limit", "missing_premise", "vacuous", "not_observed", "no_case", "representation", "not_evaluated"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩]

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
  [("pqk8sa.route", [("obligation", ["PQC-K8S-TLS-1"])]), ("pqk8sa.obligation", [("obligation", ["PQC-K8S-TLS-1"])])]

end Assure.PqcK8sStrictRules
