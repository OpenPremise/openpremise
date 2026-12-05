import profiles.RuleSetLookups
import profiles.RuleSetGaps
import grammar.OpsFold

/-! A profile group's rule set of the fourteenth operator as a term in the operator model's own types: the
print of tools/profile_rules_lean.py over the group's four files RULES.json, KINDS.maker.json,
KINDS.answers.json and WORDS.json, whose sha256 `source` holds. No line of this file is written by hand, and
it holds no theorem. What the term carries of the four files and what it leaves out is the program's own
text. -/

namespace Assure.PythonFlaskBearerTokenRules

open Assure.Vocab Assure.Ops Assure.RuleSet

/-- The four files this term is the print of, each with the sha256 of its bytes. -/
def source : List (String × String) :=
  [
    ("RULES.json", "ae09901cddba84fc3b6142039a45bcdfcf6a58974b1170032c61a11a8049f10a"),
    ("KINDS.maker.json", "c88b27a7ecfdaf8b0a5d5e49440690733724ca3db2de2c4e6aae79aabbe858d2"),
    ("KINDS.answers.json", "9685ac65df7b102d892c136257f4c3a0bc0c0418dd0d2ca9b1f4477dbea953dd"),
    ("WORDS.json", "861a09ef1e93ea0890fc8fce7210268748e2ade75b9105b5f5d84ff79024b485")]

/-- RULES.json, row 0. -/
def rule0 : EachRule where
  row :=
    { rule_id := "fl_auth6_obligation", profile := "python-flask", schema_version := 1, phase := .parseBinding,
      priority := 0, source_order := 0, input_kind := ["flask.bearer_token"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "flaska.bearer_obligation", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["flask.bearer_token", "flask.bearer_token"]
  relation := "flask.bearer_token"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"outcome"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨2, [⟨.literal, ⟨"outcome"⟩, "route_form_unread", [], none⟩], .selection, some "route_form_unread"⟩,
    ⟨3, [⟨.literal, ⟨"outcome"⟩, "guard_form_outside_subset", [], none⟩], .selection, some "guard_form_outside_subset"⟩,
    ⟨4, [⟨.literal, ⟨"outcome"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨5, [], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "AUTH-6"⟩]⟩
  expects := []
  cap := 4096

/-- RULES.json: the rows in the file's order. -/
def rules : List EachRule :=
  [rule0]

/-- KINDS.maker.json's kinds. -/
def makerKinds : List KindDecl :=
  [
    ⟨"flask.bearer_token", [⟨"doc", .string, false, some ["bearer"], .identity, none, none⟩, ⟨"outcome", .string, false, some ["fails", "route_form_unread", "guard_form_outside_subset", "holds", "no_case"], .value, none, none⟩, ⟨"primary_library", .string, true, none, .value, none, none⟩, ⟨"primary_release", .string, true, none, .value, none, none⟩, ⟨"routes_read", .integer, false, none, .value, none, none⟩, ⟨"bearer_routes_seen", .integer, false, none, .value, none, none⟩, ⟨"failing_routes", .integer, false, none, .value, none, none⟩, ⟨"unreadable_routes", .integer, false, none, .value, none, none⟩, ⟨"listing_closed", .boolean, false, none, .value, none, none⟩, ⟨"first_finding", .string, true, none, .note, none, none⟩, ⟨"detail", .string, true, none, .note, none, none⟩, ⟨"httpauth_release", .string, true, none, .value, none, none⟩, ⟨"itsdangerous_release", .string, true, none, .value, none, none⟩, ⟨"pyjwt_release", .string, true, none, .value, none, none⟩], none⟩,
    ⟨"flask.bearer_assumption", [⟨"shape", .string, false, none, .identity, none, none⟩, ⟨"path", .string, false, none, .identity, none, none⟩, ⟨"line", .integer, false, none, .identity, none, none⟩, ⟨"on_kind", .kind, false, none, .identity, none, none⟩, ⟨"on", .reference, false, none, .identity, none, none⟩], none⟩]

/-- KINDS.answers.json's kinds. -/
def answerKinds : List KindDecl :=
  [
    ⟨"flaska.bearer_obligation", [⟨"obligation", .string, false, some ["AUTH-6"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "holds_on_stated_machinery", "holds_on_assumed_machinery", "factory_external_call_not_stated", "holds_on_stated_machinery_and_factory_calls", "holds_on_stated_factory_calls", "fails", "no_case", "public_row_matches_several_rules", "state_written_before_view", "session_interface_replaced", "run_mode_unread", "guard_form_outside_subset", "refusal_form_unread", "route_form_unread", "no_guard_of_a_read_form", "public_list_outside_plain_form", "public_comparison_not_stated", "no_signout_view_declared", "session_model_outside_two_states", "signout_not_registered_once", "signout_form_unread", "state_after_signout_not_shown", "session_model_unread", "folder_not_a_tried_application", "view_parameters_outside_rule", "view_kind_outside_the_rows"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩]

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
  [⟨"flask.bearer_assumption", "on", some "on_kind", none, none, none⟩]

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

end Assure.PythonFlaskBearerTokenRules
