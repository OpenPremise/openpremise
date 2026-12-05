import profiles.RuleSetLookups
import profiles.RuleSetGaps
import grammar.OpsFold

/-! A profile group's rule set of the fourteenth operator as a term in the operator model's own types: the
print of tools/profile_rules_lean.py over the group's four files RULES.json, KINDS.maker.json,
KINDS.answers.json and WORDS.json, whose sha256 `source` holds. No line of this file is written by hand, and
it holds no theorem. What the term carries of the four files and what it leaves out is the program's own
text. -/

namespace Assure.PythonFlaskElevationRules

open Assure.Vocab Assure.Ops Assure.RuleSet

/-- The four files this term is the print of, each with the sha256 of its bytes. -/
def source : List (String × String) :=
  [
    ("RULES.json", "1638ccee5040526c8c83135a20d81dea20a5c493e983b98f67352d46752adeee"),
    ("KINDS.maker.json", "d93424bb834e837ae5fa2411a869b1a4375b7fd67790fde8fb5d0ee6c13364d6"),
    ("KINDS.answers.json", "cab0310c903059b2a56acaa53d8bc4dfcb71d783935169386816698edd9d8021"),
    ("WORDS.json", "861a09ef1e93ea0890fc8fce7210268748e2ade75b9105b5f5d84ff79024b485")]

/-- RULES.json, row 0. -/
def rule0 : EachRule where
  row :=
    { rule_id := "auth5_route", profile := "python-flask", schema_version := 1, phase := .parseBinding, priority := 0,
      source_order := 200, input_kind := ["flask.elevation_route"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "flaska.auth5_route", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["flask.elevation_route", "flask.elevation_route"]
  relation := "flask.elevation_route"
  order := .source
  keys := [⟨⟨"at"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.member, ⟨"elevation_kind"⟩, "", ["session_write", "both"], none⟩, ⟨.literal, ⟨"signed_in"⟩, "unguarded", [], none⟩], .selection, some "fails"⟩,
    ⟨2, [⟨.member, ⟨"elevation_kind"⟩, "", ["session_write", "both"], none⟩, ⟨.member, ⟨"role_guard"⟩, "", ["missing", "bypassed"], none⟩], .selection, some "fails"⟩,
    ⟨3, [⟨.member, ⟨"elevation_kind"⟩, "", ["orm_write", "both"], none⟩, ⟨.member, ⟨"role_guard"⟩, "", ["missing", "bypassed"], none⟩, ⟨.literal, ⟨"unplaced_decorator"⟩, "none", [], none⟩], .selection, some "fails"⟩,
    ⟨4, [⟨.member, ⟨"elevation_kind"⟩, "", ["session_write", "both"], none⟩, ⟨.literal, ⟨"signed_in"⟩, "unread", [], none⟩], .selection, some "guard_form_outside_subset"⟩,
    ⟨5, [⟨.member, ⟨"elevation_kind"⟩, "", ["session_write", "both"], none⟩, ⟨.literal, ⟨"role_guard"⟩, "unread", [], none⟩], .selection, some "guard_form_outside_subset"⟩,
    ⟨6, [⟨.member, ⟨"elevation_kind"⟩, "", ["session_write", "both"], none⟩, ⟨.literal, ⟨"helper_unread"⟩, "some", [], none⟩], .selection, some "guard_form_outside_subset"⟩,
    ⟨7, [⟨.member, ⟨"elevation_kind"⟩, "", ["orm_write", "both"], none⟩, ⟨.literal, ⟨"unplaced_decorator"⟩, "some", [], none⟩], .selection, some "guard_form_outside_subset"⟩,
    ⟨8, [⟨.member, ⟨"elevation_kind"⟩, "", ["orm_write", "both"], none⟩, ⟨.literal, ⟨"role_guard"⟩, "unread", [], none⟩], .selection, some "guard_form_outside_subset"⟩,
    ⟨9, [⟨.member, ⟨"elevation_kind"⟩, "", ["orm_write", "both"], none⟩, ⟨.literal, ⟨"helper_unread"⟩, "some", [], none⟩], .selection, some "guard_form_outside_subset"⟩,
    ⟨10, [⟨.member, ⟨"elevation_kind"⟩, "", ["session_write", "both"], none⟩, ⟨.literal, ⟨"signed_in"⟩, "guarded", [], none⟩, ⟨.literal, ⟨"role_guard"⟩, "effective", [], none⟩, ⟨.literal, ⟨"helper_unread"⟩, "none", [], none⟩], .selection, some "holds"⟩,
    ⟨11, [⟨.literal, ⟨"elevation_kind"⟩, "orm_write", [], none⟩, ⟨.literal, ⟨"role_guard"⟩, "effective", [], none⟩, ⟨.literal, ⟨"unplaced_decorator"⟩, "none", [], none⟩, ⟨.literal, ⟨"helper_unread"⟩, "none", [], none⟩], .selection, some "no_case"⟩,
    ⟨12, [⟨.literal, ⟨"elevation_kind"⟩, "none", [], none⟩], .selection, some "no_case"⟩,
    ⟨13, [⟨.literal, ⟨"elevation_kind"⟩, "possible_orm_write", [], none⟩], .selection, some "guard_form_outside_subset"⟩]⟩
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "AUTH-5"⟩]⟩
  expects := []
  cap := 4096

/-- RULES.json, row 1. -/
def rule1 : EachRule where
  row :=
    { rule_id := "auth5_obligation", profile := "python-flask", schema_version := 1, phase := .parseBinding,
      priority := 0, source_order := 201, input_kind := ["flask.elevation_app"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "flaska.auth5_obligation", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["flask.elevation_app", "flask.elevation_app"]
  relation := "flask.elevation_app"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"listing"⟩, "closed", [], none⟩, ⟨.literal, ⟨"footing_exception"⟩, "none", [], none⟩, ⟨.literal, ⟨"footing_reach"⟩, "closes", [], none⟩, ⟨.member, ⟨"footing_key"⟩, "", ["as_sent", "absent"], none⟩, ⟨.member, ⟨"violation"⟩, "", ["session", "orm", "both"], none⟩], .selection, some "fails"⟩,
    ⟨2, [⟨.literal, ⟨"listing"⟩, "closed", [], none⟩, ⟨.literal, ⟨"footing_exception"⟩, "none", [], none⟩, ⟨.literal, ⟨"footing_reach"⟩, "not", [], none⟩, ⟨.literal, ⟨"footing_key"⟩, "as_sent", [], none⟩, ⟨.member, ⟨"violation"⟩, "", ["session", "orm", "both"], none⟩], .selection, some "fails"⟩,
    ⟨3, [⟨.literal, ⟨"listing"⟩, "unread", [], none⟩], .selection, some "route_form_unread"⟩,
    ⟨4, [⟨.member, ⟨"guard_unread"⟩, "", ["session", "orm", "both"], none⟩], .selection, some "guard_form_outside_subset"⟩,
    ⟨5, [⟨.literal, ⟨"footing_exception"⟩, "some", [], none⟩], .selection, some "session_interface_replaced"⟩,
    ⟨6, [⟨.literal, ⟨"footing_key"⟩, "other", [], none⟩], .selection, some "run_mode_unread"⟩,
    ⟨7, [⟨.literal, ⟨"listing"⟩, "closed", [], none⟩, ⟨.literal, ⟨"model_state"⟩, "no_case", [], none⟩, ⟨.literal, ⟨"violation"⟩, "none", [], none⟩, ⟨.literal, ⟨"guard_unread"⟩, "none", [], none⟩], .selection, some "no_case"⟩,
    ⟨8, [⟨.member, ⟨"model_state"⟩, "", ["malformed", "claimed_no_keys", "no_writers"], none⟩], .selection, some "session_model_unread"⟩,
    ⟨9, [⟨.literal, ⟨"listing"⟩, "closed", [], none⟩, ⟨.literal, ⟨"model_state"⟩, "ready", [], none⟩, ⟨.literal, ⟨"violation"⟩, "none", [], none⟩, ⟨.literal, ⟨"guard_unread"⟩, "none", [], none⟩, ⟨.literal, ⟨"footing_exception"⟩, "none", [], none⟩, ⟨.literal, ⟨"footing_reach"⟩, "not", [], none⟩, ⟨.literal, ⟨"footing_key"⟩, "absent", [], none⟩], .selection, some "holds_on_assumed_machinery"⟩,
    ⟨10, [⟨.literal, ⟨"listing"⟩, "closed", [], none⟩, ⟨.literal, ⟨"model_state"⟩, "ready", [], none⟩, ⟨.literal, ⟨"violation"⟩, "none", [], none⟩, ⟨.literal, ⟨"guard_unread"⟩, "none", [], none⟩, ⟨.literal, ⟨"footing_exception"⟩, "none", [], none⟩, ⟨.literal, ⟨"footing_reach"⟩, "closes", [], none⟩, ⟨.member, ⟨"footing_key"⟩, "", ["as_sent", "absent"], none⟩], .selection, some "holds"⟩,
    ⟨11, [⟨.literal, ⟨"listing"⟩, "closed", [], none⟩, ⟨.literal, ⟨"model_state"⟩, "ready", [], none⟩, ⟨.literal, ⟨"violation"⟩, "none", [], none⟩, ⟨.literal, ⟨"guard_unread"⟩, "none", [], none⟩, ⟨.literal, ⟨"footing_exception"⟩, "none", [], none⟩, ⟨.literal, ⟨"footing_reach"⟩, "not", [], none⟩, ⟨.literal, ⟨"footing_key"⟩, "as_sent", [], none⟩], .selection, some "holds_on_stated_machinery"⟩]⟩
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "AUTH-5"⟩]⟩
  expects := []
  cap := 4096

/-- RULES.json: the rows in the file's order. -/
def rules : List EachRule :=
  [rule0, rule1]

/-- KINDS.maker.json's kinds. -/
def makerKinds : List KindDecl :=
  [
    ⟨"flask.elevation_app", [⟨"doc", .string, false, some ["app"], .identity, none, none⟩, ⟨"listing", .string, false, some ["closed", "unread"], .value, none, none⟩, ⟨"model_state", .string, false, some ["ready", "no_case", "malformed", "claimed_no_keys", "no_writers"], .value, none, none⟩, ⟨"violation", .string, false, some ["none", "session", "orm", "both"], .value, none, none⟩, ⟨"guard_unread", .string, false, some ["none", "session", "orm", "both"], .value, none, none⟩, ⟨"footing_reach", .string, false, some ["closes", "not"], .value, none, none⟩, ⟨"footing_key", .string, false, some ["as_sent", "absent", "other"], .value, none, none⟩, ⟨"footing_exception", .string, false, some ["none", "some"], .value, none, none⟩], none⟩,
    ⟨"flask.elevation_assumption", [⟨"shape", .string, false, none, .identity, none, none⟩, ⟨"path", .string, false, none, .identity, none, none⟩, ⟨"line", .integer, false, none, .identity, none, none⟩, ⟨"on_kind", .kind, false, none, .identity, none, none⟩, ⟨"on", .reference, false, none, .identity, none, none⟩], none⟩,
    ⟨"flask.elevation_route", [⟨"at", .string, false, none, .identity, none, none⟩, ⟨"method", .string, false, none, .value, none, none⟩, ⟨"route_key", .string, false, none, .value, none, none⟩, ⟨"view_form", .string, false, some ["repository", "release"], .value, none, none⟩, ⟨"elevation_kind", .string, false, some ["none", "session_write", "orm_write", "both", "possible_orm_write"], .value, none, none⟩, ⟨"write_line", .integer, true, none, .value, none, none⟩, ⟨"signed_in", .string, false, some ["guarded", "unguarded", "unread"], .value, none, none⟩, ⟨"role_guard", .string, false, some ["effective", "missing", "bypassed", "unread"], .value, none, none⟩, ⟨"unplaced_decorator", .string, false, some ["none", "some"], .value, none, none⟩, ⟨"helper_unread", .string, false, some ["none", "some"], .value, none, none⟩], none⟩]

/-- KINDS.answers.json's kinds. -/
def answerKinds : List KindDecl :=
  [
    ⟨"flaska.auth5_route", [⟨"at", .string, true, none, .identity, none, none⟩, ⟨"obligation", .string, false, some ["AUTH-5"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "holds_on_stated_machinery", "holds_on_assumed_machinery", "factory_external_call_not_stated", "holds_on_stated_machinery_and_factory_calls", "holds_on_stated_factory_calls", "fails", "no_case", "public_row_matches_several_rules", "state_written_before_view", "session_interface_replaced", "run_mode_unread", "guard_form_outside_subset", "refusal_form_unread", "route_form_unread", "no_guard_of_a_read_form", "public_list_outside_plain_form", "public_comparison_not_stated", "no_signout_view_declared", "session_model_outside_two_states", "signout_not_registered_once", "signout_form_unread", "state_after_signout_not_shown", "session_model_unread", "folder_not_a_tried_application", "view_parameters_outside_rule", "view_kind_outside_the_rows"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"flaska.auth5_obligation", [⟨"obligation", .string, false, some ["AUTH-5"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "holds_on_stated_machinery", "holds_on_assumed_machinery", "factory_external_call_not_stated", "holds_on_stated_machinery_and_factory_calls", "holds_on_stated_factory_calls", "fails", "no_case", "public_row_matches_several_rules", "state_written_before_view", "session_interface_replaced", "run_mode_unread", "guard_form_outside_subset", "refusal_form_unread", "route_form_unread", "no_guard_of_a_read_form", "public_list_outside_plain_form", "public_comparison_not_stated", "no_signout_view_declared", "session_model_outside_two_states", "signout_not_registered_once", "signout_form_unread", "state_after_signout_not_shown", "session_model_unread", "folder_not_a_tried_application", "view_parameters_outside_rule", "view_kind_outside_the_rows"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩]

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
  [⟨"flask.elevation_assumption", "on", some "on_kind", none, none, none⟩]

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

end Assure.PythonFlaskElevationRules
