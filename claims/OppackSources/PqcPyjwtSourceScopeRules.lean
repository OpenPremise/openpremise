import profiles.RuleSetLookups
import profiles.RuleSetGaps
import grammar.OpsFold

/-! A profile group's rule set of the fourteenth operator as a term in the operator model's own types: the
print of tools/profile_rules_lean.py over the group's four files RULES.json, KINDS.maker.json,
KINDS.answers.json and WORDS.json, whose sha256 `source` holds. No line of this file is written by hand, and
it holds no theorem. What the term carries of the four files and what it leaves out is the program's own
text. -/

namespace Assure.PqcPyjwtSourceScopeRules

open Assure.Vocab Assure.Ops Assure.RuleSet

/-- The four files this term is the print of, each with the sha256 of its bytes. -/
def source : List (String × String) :=
  [
    ("RULES.json", "5a0f069c99fe026b3c3f5ccd356a62470d887d1021035d9bf53d1f51cb684abd"),
    ("KINDS.maker.json", "e9b46abcac79ee07fac3aeaf5d82c8d90c1a7707be56333bbd1ccdc678b88a60"),
    ("KINDS.answers.json", "a7f5d5395f5acff8136b078a6e112e351b9e9fbe5c7458c2bda47f826edd0eb9"),
    ("WORDS.json", "5626af5b4c4f3ec43da8e82a368a4306e1cb7402ae883480f4944fb09e5e908b")]

/-- RULES.json, row 0. -/
def rule0 : EachRule where
  row :=
    { rule_id := "pqc_pyjwt", profile := "pqc-pyjwt", schema_version := 1, phase := .parseBinding, priority := 0,
      source_order := 0, input_kind := ["pqc.pyjwt_summary"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pqca.pyjwt_answer", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["pqc.pyjwt_summary", "pqc.pyjwt_summary"]
  relation := "pqc.pyjwt_summary"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"prohibited"⟩, "true", [], none⟩], .selection, some "fails"⟩,
    ⟨2, [⟨.literal, ⟨"complete"⟩, "false", [], none⟩], .selection, some "not_observed"⟩,
    ⟨3, [⟨.literal, ⟨"nonempty"⟩, "false", [], none⟩], .selection, some "not_observed"⟩,
    ⟨4, [⟨.literal, ⟨"prohibited"⟩, "false", [], none⟩, ⟨.literal, ⟨"complete"⟩, "true", [], none⟩, ⟨.literal, ⟨"nonempty"⟩, "true", [], none⟩], .selection, some "holds"⟩,
    ⟨5, [], .selection, some "not_observed"⟩]⟩
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "PQC-JWT-1"⟩]⟩
  expects := []
  cap := 4096

/-- RULES.json: the rows in the file's order. -/
def rules : List EachRule :=
  [rule0]

/-- KINDS.maker.json's kinds. -/
def makerKinds : List KindDecl :=
  [
    ⟨"pqc.pyjwt_summary", [⟨"site", .string, false, none, .identity, none, none⟩, ⟨"prohibited", .boolean, false, none, .value, none, none⟩, ⟨"complete", .boolean, false, none, .value, none, none⟩, ⟨"nonempty", .boolean, false, none, .value, none, none⟩], none⟩]

/-- KINDS.answers.json's kinds. -/
def answerKinds : List KindDecl :=
  [
    ⟨"pqca.pyjwt_answer", [⟨"obligation", .string, false, some ["PQC-JWT-1"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "missing_method", "our_limit", "missing_premise", "vacuous", "not_observed", "no_case", "representation", "not_evaluated"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩]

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
  [("pqca.pyjwt_answer", [("obligation", ["PQC-JWT-1"])])]

end Assure.PqcPyjwtSourceScopeRules
