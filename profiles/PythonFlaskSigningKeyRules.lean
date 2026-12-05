import profiles.RuleSetLookups
import profiles.RuleSetGaps
import grammar.OpsFold

/-! A profile group's rule set of the fourteenth operator as a term in the operator model's own types: the
print of tools/profile_rules_lean.py over the group's four files RULES.json, KINDS.maker.json,
KINDS.answers.json and WORDS.json, whose sha256 `source` holds. No line of this file is written by hand, and
it holds no theorem. What the term carries of the four files and what it leaves out is the program's own
text. -/

namespace Assure.PythonFlaskSigningKeyRules

open Assure.Vocab Assure.Ops Assure.RuleSet

/-- The four files this term is the print of, each with the sha256 of its bytes. -/
def source : List (String × String) :=
  [
    ("RULES.json", "a6d2b2c74357933152e7b604f050af7ad8f46c522aa062bb73ce144203d6a7e9"),
    ("KINDS.maker.json", "d2966e51de0afcf7b707afe7e89e3dacdfa5c5e7b66c9eb0e572e0a3a8aeffa5"),
    ("KINDS.answers.json", "cb1c4e15aa5b622370bd4a816b7e46d3e8c1cdaa55e08f8b8c61f74c9ed3bfc3"),
    ("WORDS.json", "861a09ef1e93ea0890fc8fce7210268748e2ade75b9105b5f5d84ff79024b485")]

/-- RULES.json, row 0. -/
def rule0 : EachRule where
  row :=
    { rule_id := "flask_ident8_key", profile := "python-flask", schema_version := 1, phase := .parseBinding,
      priority := 0, source_order := 3, input_kind := ["flask.signing_key"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "flaska.q_ident8", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["flask.signing_key", "flask.signing_key"]
  relation := "flask.signing_key"
  order := .source
  keys := []
  table := ⟨[
    ⟨0, [⟨.literal, ⟨"state"⟩, "ident8_environment", [], none⟩], .selection, some "holds"⟩,
    ⟨1, [⟨.literal, ⟨"state"⟩, "ident8_literal", [], none⟩], .selection, some "fails"⟩,
    ⟨2, [⟨.literal, ⟨"subject_condition"⟩, "assumed", [], none⟩], .selection, some "holds"⟩]⟩
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "IDENT-8"⟩]⟩
  expects := []
  cap := 4096

/-- RULES.json, row 1. -/
def rule1 : EachRule where
  row :=
    { rule_id := "flask_ident8_obligation", profile := "python-flask", schema_version := 1, phase := .parseBinding,
      priority := 2, source_order := 4, input_kind := ["flaska.q_ident8"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "flaska.ident8_obligation", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["flaska.q_ident8", "flaska.q_ident8"]
  relation := "flaska.q_ident8"
  order := .source
  keys := []
  table := ⟨[
    ⟨0, [⟨.literal, ⟨"word"⟩, "factory_external_call_not_stated", [], none⟩], .selection, some "factory_external_call_not_stated"⟩,
    ⟨1, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "no_guard_of_a_read_form", [], none⟩], .selection, some "no_guard_of_a_read_form"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "public_list_outside_plain_form", [], none⟩], .selection, some "public_list_outside_plain_form"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "public_comparison_not_stated", [], none⟩], .selection, some "public_comparison_not_stated"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "public_row_matches_several_rules", [], none⟩], .selection, some "public_row_matches_several_rules"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "state_written_before_view", [], none⟩], .selection, some "state_written_before_view"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "session_interface_replaced", [], none⟩], .selection, some "session_interface_replaced"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "run_mode_unread", [], none⟩], .selection, some "run_mode_unread"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "view_parameters_outside_rule", [], none⟩], .selection, some "view_parameters_outside_rule"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "view_kind_outside_the_rows", [], none⟩], .selection, some "view_kind_outside_the_rows"⟩,
    ⟨11, [⟨.literal, ⟨"word"⟩, "guard_form_outside_subset", [], none⟩], .selection, some "guard_form_outside_subset"⟩,
    ⟨12, [⟨.literal, ⟨"word"⟩, "refusal_form_unread", [], none⟩], .selection, some "refusal_form_unread"⟩,
    ⟨13, [⟨.literal, ⟨"word"⟩, "route_form_unread", [], none⟩], .selection, some "route_form_unread"⟩,
    ⟨14, [⟨.literal, ⟨"word"⟩, "no_signout_view_declared", [], none⟩], .selection, some "no_signout_view_declared"⟩,
    ⟨15, [⟨.literal, ⟨"word"⟩, "session_model_outside_two_states", [], none⟩], .selection, some "session_model_outside_two_states"⟩,
    ⟨16, [⟨.literal, ⟨"word"⟩, "signout_not_registered_once", [], none⟩], .selection, some "signout_not_registered_once"⟩,
    ⟨17, [⟨.literal, ⟨"word"⟩, "signout_form_unread", [], none⟩], .selection, some "signout_form_unread"⟩,
    ⟨18, [⟨.literal, ⟨"word"⟩, "state_after_signout_not_shown", [], none⟩], .selection, some "state_after_signout_not_shown"⟩,
    ⟨19, [⟨.literal, ⟨"word"⟩, "session_model_unread", [], none⟩], .selection, some "session_model_unread"⟩,
    ⟨20, [⟨.literal, ⟨"word"⟩, "folder_not_a_tried_application", [], none⟩], .selection, some "folder_not_a_tried_application"⟩,
    ⟨21, [⟨.literal, ⟨"word"⟩, "holds_on_assumed_machinery", [], none⟩], .selection, some "holds_on_assumed_machinery"⟩,
    ⟨22, [⟨.literal, ⟨"word"⟩, "holds_on_stated_machinery_and_factory_calls", [], none⟩], .selection, some "holds_on_stated_machinery_and_factory_calls"⟩,
    ⟨23, [⟨.literal, ⟨"word"⟩, "holds_on_stated_machinery", [], none⟩], .selection, some "holds_on_stated_machinery"⟩,
    ⟨24, [⟨.literal, ⟨"word"⟩, "holds_on_stated_factory_calls", [], none⟩], .selection, some "holds_on_stated_factory_calls"⟩,
    ⟨25, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨26, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "IDENT-8"⟩]⟩
  expects := [⟨"flask_ident8_key", [("obligation", "IDENT-8")]⟩]
  cap := 4096

/-- RULES.json: the rows in the file's order. -/
def rules : List EachRule :=
  [rule0, rule1]

/-- KINDS.maker.json's kinds. -/
def makerKinds : List KindDecl :=
  [
    ⟨"flask.signing_key", [⟨"state", .string, false, some ["ident8_environment", "ident8_literal", "ident8_unread", "ident8_choice", "ident8_missing"], .value, none, none⟩, ⟨"places", .string, false, none, .value, none, none⟩, ⟨"subject_condition", .string, false, some ["assumed", "none"], .value, none, none⟩], none⟩,
    ⟨"flask.signing_key_assumption", [⟨"shape", .string, false, none, .identity, none, none⟩, ⟨"path", .string, false, none, .identity, none, none⟩, ⟨"line", .integer, false, none, .identity, none, none⟩, ⟨"on_kind", .kind, false, none, .identity, none, none⟩, ⟨"on", .reference, false, none, .identity, none, none⟩], none⟩]

/-- KINDS.answers.json's kinds. -/
def answerKinds : List KindDecl :=
  [
    ⟨"flaska.q_ident8", [⟨"obligation", .string, false, some ["IDENT-8"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "holds_on_stated_machinery", "holds_on_assumed_machinery", "factory_external_call_not_stated", "holds_on_stated_machinery_and_factory_calls", "holds_on_stated_factory_calls", "fails", "no_case", "public_row_matches_several_rules", "state_written_before_view", "session_interface_replaced", "run_mode_unread", "guard_form_outside_subset", "refusal_form_unread", "route_form_unread", "no_guard_of_a_read_form", "public_list_outside_plain_form", "public_comparison_not_stated", "no_signout_view_declared", "session_model_outside_two_states", "signout_not_registered_once", "signout_form_unread", "state_after_signout_not_shown", "session_model_unread", "folder_not_a_tried_application", "view_parameters_outside_rule", "view_kind_outside_the_rows"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"flaska.ident8_obligation", [⟨"obligation", .string, false, some ["IDENT-8"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "holds_on_stated_machinery", "holds_on_assumed_machinery", "factory_external_call_not_stated", "holds_on_stated_machinery_and_factory_calls", "holds_on_stated_factory_calls", "fails", "no_case", "public_row_matches_several_rules", "state_written_before_view", "session_interface_replaced", "run_mode_unread", "guard_form_outside_subset", "refusal_form_unread", "route_form_unread", "no_guard_of_a_read_form", "public_list_outside_plain_form", "public_comparison_not_stated", "no_signout_view_declared", "session_model_outside_two_states", "signout_not_registered_once", "signout_form_unread", "state_after_signout_not_shown", "session_model_unread", "folder_not_a_tried_application", "view_parameters_outside_rule", "view_kind_outside_the_rows"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩]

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
  [⟨"flask.signing_key_assumption", "on", some "on_kind", none, none, none⟩]

/-- WORDS.json: the no-case word, each word with its reading, and the order. -/
def words : Fold.WordsFile where
  noCase := "no_case"
  words := [
    ⟨"holds", some .holds, none⟩,
    ⟨"holds_on_stated_machinery", some .holds, none⟩,
    ⟨"holds_on_assumed_machinery", some .notEstablished, none⟩,
    ⟨"factory_external_call_not_stated", some .notEstablished, none⟩,
    ⟨"holds_on_stated_machinery_and_factory_calls", some .holds, none⟩,
    ⟨"holds_on_stated_factory_calls", some .holds, none⟩,
    ⟨"fails", some .disproven, none⟩,
    ⟨"no_case", none, none⟩,
    ⟨"public_row_matches_several_rules", some .notEstablished, none⟩,
    ⟨"state_written_before_view", some .notEstablished, none⟩,
    ⟨"session_interface_replaced", some .notEstablished, none⟩,
    ⟨"run_mode_unread", some .notEstablished, none⟩,
    ⟨"guard_form_outside_subset", some .notEstablished, none⟩,
    ⟨"refusal_form_unread", some .notEstablished, none⟩,
    ⟨"route_form_unread", some .notEstablished, none⟩,
    ⟨"no_guard_of_a_read_form", some .notEstablished, none⟩,
    ⟨"public_list_outside_plain_form", some .notEstablished, none⟩,
    ⟨"public_comparison_not_stated", some .notEstablished, none⟩,
    ⟨"no_signout_view_declared", some .notEstablished, none⟩,
    ⟨"session_model_outside_two_states", some .notEstablished, none⟩,
    ⟨"signout_not_registered_once", some .notEstablished, none⟩,
    ⟨"signout_form_unread", some .notEstablished, none⟩,
    ⟨"state_after_signout_not_shown", some .notEstablished, none⟩,
    ⟨"session_model_unread", some .notEstablished, none⟩,
    ⟨"folder_not_a_tried_application", some .notEstablished, none⟩,
    ⟨"view_parameters_outside_rule", some .notEstablished, none⟩,
    ⟨"view_kind_outside_the_rows", some .notEstablished, none⟩]
  order := ["factory_external_call_not_stated", "fails", "no_guard_of_a_read_form", "public_list_outside_plain_form", "public_comparison_not_stated", "public_row_matches_several_rules", "state_written_before_view", "session_interface_replaced", "run_mode_unread", "view_parameters_outside_rule", "view_kind_outside_the_rows", "guard_form_outside_subset", "refusal_form_unread", "route_form_unread", "no_signout_view_declared", "session_model_outside_two_states", "signout_not_registered_once", "signout_form_unread", "state_after_signout_not_shown", "session_model_unread", "folder_not_a_tried_application", "holds_on_assumed_machinery", "holds_on_stated_machinery_and_factory_calls", "holds_on_stated_machinery", "holds_on_stated_factory_calls", "holds", "no_case"]

/-- WORDS.json's answer kinds, each with its stamp fields and their literals. -/
def answerStamps : List (String × List (String × List String)) :=
  [
    ("flaska.q_route", [("obligation", ["AUTH-1"]), ("part", ["route"])]),
    ("flaska.q_model", [("obligation", ["AUTH-4"]), ("part", ["model"])]),
    ("flaska.q_tried1", [("obligation", ["AUTH-1"]), ("part", ["tried"])]),
    ("flaska.q_tried4", [("obligation", ["AUTH-4"]), ("part", ["tried"])]),
    ("flaska.fold_part_auth1", [("part", ["q_route", "q_tried1"])]),
    ("flaska.fold_part_auth4", [("part", ["q_model", "q_tried4"])]),
    ("flaska.obligation", [("obligation", ["AUTH-1", "AUTH-2", "AUTH-3", "AUTH-4", "AUTH-5", "AUTH-6"])]),
    ("flaska.role_route2", [("obligation", ["AUTH-2"]), ("part", ["r"])]),
    ("flaska.role_listing2", [("obligation", ["AUTH-2"]), ("part", ["l"])]),
    ("flaska.role_fold_part", [("part", ["r2", "l2"])]),
    ("flaska.bearer_obligation", [("obligation", ["AUTH-6"])]),
    ("flaska.principal_read", [("obligation", ["IDENT-6"])]),
    ("flaska.q_signout", [("obligation", ["AUTH-4"])]),
    ("flaska.signout_obligation", [("obligation", ["AUTH-4"])]),
    ("flaska.q_ident8", [("obligation", ["IDENT-8"])]),
    ("flaska.ident8_obligation", [("obligation", ["IDENT-8"])]),
    ("flaska.second_factor_obligation", [("obligation", ["AUTH-3"])]),
    ("flaska.auth5_route", [("obligation", ["AUTH-5"])]),
    ("flaska.auth5_obligation", [("obligation", ["AUTH-5"])])]

end Assure.PythonFlaskSigningKeyRules
