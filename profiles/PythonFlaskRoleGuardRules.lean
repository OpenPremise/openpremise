import profiles.RuleSetLookups
import profiles.RuleSetGaps
import grammar.OpsFold

/-! A profile group's rule set of the fourteenth operator as a term in the operator model's own types: the
print of tools/profile_rules_lean.py over the group's four files RULES.json, KINDS.maker.json,
KINDS.answers.json and WORDS.json, whose sha256 `source` holds. No line of this file is written by hand, and
it holds no theorem. What the term carries of the four files and what it leaves out is the program's own
text. -/

namespace Assure.PythonFlaskRoleGuardRules

open Assure.Vocab Assure.Ops Assure.RuleSet

/-- The four files this term is the print of, each with the sha256 of its bytes. -/
def source : List (String × String) :=
  [
    ("RULES.json", "42afad209a5b11985fc66fe164805c890d32f0f5a5c7f597249058365038dfae"),
    ("KINDS.maker.json", "f6d6667febee3e2d66450477ac9e1c79cba991c2280a8cab0c07a8541c7ce652"),
    ("KINDS.answers.json", "c84c00454584da023a2a7a7387fb23aed91f7db1d1df2a52879f1517d7e02f6e"),
    ("WORDS.json", "861a09ef1e93ea0890fc8fce7210268748e2ade75b9105b5f5d84ff79024b485")]

/-- RULES.json, row 0. -/
def rule0 : EachRule where
  row :=
    { rule_id := "auth2_route", profile := "python-flask", schema_version := 1, phase := .parseBinding, priority := 0,
      source_order := 0, input_kind := ["flask.role_guard_route"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "flaska.role_route2", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["flask.role_guard_route", "flask.role_guard_route"]
  relation := "flask.role_guard_route"
  order := .source
  keys := [⟨⟨"at"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"guard_state"⟩, "unauthorized_reach", [], none⟩], .selection, some "fails"⟩,
    ⟨2, [⟨.literal, ⟨"guard_state"⟩, "decorator_above_route", [], none⟩], .selection, some "guard_form_outside_subset"⟩,
    ⟨3, [⟨.literal, ⟨"guard_state"⟩, "alias_bypass", [], none⟩], .selection, some "guard_form_outside_subset"⟩,
    ⟨4, [⟨.literal, ⟨"guard_state"⟩, "empty_roles", [], none⟩], .selection, some "guard_form_outside_subset"⟩,
    ⟨5, [⟨.literal, ⟨"guard_state"⟩, "unread_guard", [], none⟩], .selection, some "guard_form_outside_subset"⟩,
    ⟨6, [⟨.literal, ⟨"guard_state"⟩, "unread_body", [], none⟩], .selection, some "refusal_form_unread"⟩,
    ⟨7, [⟨.literal, ⟨"route_kind"⟩, "role_guarded", [], none⟩, ⟨.literal, ⟨"guard_state"⟩, "enforced", [], none⟩], .selection, some "holds"⟩,
    ⟨8, [⟨.literal, ⟨"route_kind"⟩, "plain", [], none⟩, ⟨.literal, ⟨"guard_state"⟩, "none", [], none⟩], .selection, some "no_case"⟩,
    ⟨9, [⟨.literal, ⟨"route_kind"⟩, "role_guarded", [], none⟩, ⟨.literal, ⟨"guard_state"⟩, "role_source_unread", [], none⟩], .selection, some "holds"⟩]⟩
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "AUTH-2"⟩, ⟨⟨"part"⟩, none, some "r"⟩]⟩
  expects := []
  cap := 4096

/-- RULES.json, row 1. -/
def rule1 : EachRule where
  row :=
    { rule_id := "auth2_list", profile := "python-flask", schema_version := 1, phase := .parseBinding, priority := 0,
      source_order := 1, input_kind := ["flask.role_guard_listing"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "flaska.role_listing2", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["flask.role_guard_listing", "flask.role_guard_listing"]
  relation := "flask.role_guard_listing"
  order := .source
  keys := [⟨⟨"scope"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"listing_complete"⟩, "incomplete", [], none⟩], .selection, some "route_form_unread"⟩,
    ⟨2, [⟨.literal, ⟨"listing_complete"⟩, "complete", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "AUTH-2"⟩, ⟨⟨"part"⟩, none, some "l"⟩]⟩
  expects := []
  cap := 4096

/-- RULES.json, row 2. -/
def rule2 : EachRule where
  row :=
    { rule_id := "auth2_rpart", profile := "python-flask", schema_version := 1, phase := .parseBinding, priority := 1,
      source_order := 2, input_kind := ["flaska.role_route2"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "flaska.role_fold_part", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["flaska.role_route2", "flaska.role_route2"]
  relation := "flaska.role_route2"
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
  stamp := ⟨[⟨⟨"part"⟩, none, some "r2"⟩]⟩
  expects := [⟨"auth2_route", [("obligation", "AUTH-2"), ("part", "r")]⟩]
  cap := 4096

/-- RULES.json, row 3. -/
def rule3 : EachRule where
  row :=
    { rule_id := "auth2_lpart", profile := "python-flask", schema_version := 1, phase := .parseBinding, priority := 1,
      source_order := 3, input_kind := ["flaska.role_listing2"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "flaska.role_fold_part", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["flaska.role_listing2", "flaska.role_listing2"]
  relation := "flaska.role_listing2"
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
  stamp := ⟨[⟨⟨"part"⟩, none, some "l2"⟩]⟩
  expects := [⟨"auth2_list", [("obligation", "AUTH-2"), ("part", "l")]⟩]
  cap := 4096

/-- RULES.json, row 4. -/
def rule4 : EachRule where
  row :=
    { rule_id := "auth2_obligation", profile := "python-flask", schema_version := 1, phase := .parseBinding,
      priority := 2, source_order := 4, input_kind := ["flaska.role_fold_part"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "flaska.obligation", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["flaska.role_fold_part", "flaska.role_fold_part"]
  relation := "flaska.role_fold_part"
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
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "AUTH-2"⟩]⟩
  expects := [⟨"auth2_rpart", [("part", "r2")]⟩, ⟨"auth2_lpart", [("part", "l2")]⟩]
  cap := 4096

/-- RULES.json: the rows in the file's order. -/
def rules : List EachRule :=
  [rule0, rule1, rule2, rule3, rule4]

/-- KINDS.maker.json's kinds. -/
def makerKinds : List KindDecl :=
  [
    ⟨"flask.role_guard_listing", [⟨"scope", .string, false, some ["application"], .identity, none, none⟩, ⟨"listing_complete", .string, false, some ["complete", "incomplete"], .value, none, none⟩, ⟨"role_route_count", .integer, false, none, .value, none, none⟩, ⟨"total_route_count", .integer, false, none, .value, none, none⟩, ⟨"custom_role_decorators", .integer, false, none, .value, none, none⟩, ⟨"stopping_gap", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"flask.role_guard_route", [⟨"at", .string, false, none, .identity, none, none⟩, ⟨"route_kind", .string, false, some ["role_guarded", "plain"], .value, none, none⟩, ⟨"guard_state", .string, false, some ["enforced", "unauthorized_reach", "decorator_above_route", "alias_bypass", "empty_roles", "unread_guard", "unread_body", "none", "role_source_unread"], .value, none, none⟩, ⟨"guard_form", .string, true, none, .note, none, none⟩, ⟨"view_target", .string, true, none, .note, none, none⟩, ⟨"detail", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"flask.role_guard_assumption", [⟨"shape", .string, false, none, .identity, none, none⟩, ⟨"path", .string, false, none, .identity, none, none⟩, ⟨"line", .integer, false, none, .identity, none, none⟩, ⟨"on_kind", .kind, false, none, .identity, none, none⟩, ⟨"on", .reference, false, none, .identity, none, none⟩], none⟩]

/-- KINDS.answers.json's kinds. -/
def answerKinds : List KindDecl :=
  [
    ⟨"flaska.role_route2", [⟨"at", .string, true, none, .identity, none, none⟩, ⟨"obligation", .string, false, some ["AUTH-2"], .identity, none, none⟩, ⟨"part", .string, false, some ["r"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "holds_on_stated_machinery", "holds_on_assumed_machinery", "factory_external_call_not_stated", "holds_on_stated_machinery_and_factory_calls", "holds_on_stated_factory_calls", "fails", "no_case", "public_row_matches_several_rules", "state_written_before_view", "session_interface_replaced", "run_mode_unread", "guard_form_outside_subset", "refusal_form_unread", "route_form_unread", "no_guard_of_a_read_form", "public_list_outside_plain_form", "public_comparison_not_stated", "no_signout_view_declared", "session_model_outside_two_states", "signout_not_registered_once", "signout_form_unread", "state_after_signout_not_shown", "session_model_unread", "folder_not_a_tried_application", "view_parameters_outside_rule", "view_kind_outside_the_rows"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"flaska.role_listing2", [⟨"scope", .string, true, some ["application"], .identity, none, none⟩, ⟨"obligation", .string, false, some ["AUTH-2"], .identity, none, none⟩, ⟨"part", .string, false, some ["l"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "holds_on_stated_machinery", "holds_on_assumed_machinery", "factory_external_call_not_stated", "holds_on_stated_machinery_and_factory_calls", "holds_on_stated_factory_calls", "fails", "no_case", "public_row_matches_several_rules", "state_written_before_view", "session_interface_replaced", "run_mode_unread", "guard_form_outside_subset", "refusal_form_unread", "route_form_unread", "no_guard_of_a_read_form", "public_list_outside_plain_form", "public_comparison_not_stated", "no_signout_view_declared", "session_model_outside_two_states", "signout_not_registered_once", "signout_form_unread", "state_after_signout_not_shown", "session_model_unread", "folder_not_a_tried_application", "view_parameters_outside_rule", "view_kind_outside_the_rows"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"flaska.role_fold_part", [⟨"part", .string, false, some ["r2", "l2"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "holds_on_stated_machinery", "holds_on_assumed_machinery", "factory_external_call_not_stated", "holds_on_stated_machinery_and_factory_calls", "holds_on_stated_factory_calls", "fails", "no_case", "public_row_matches_several_rules", "state_written_before_view", "session_interface_replaced", "run_mode_unread", "guard_form_outside_subset", "refusal_form_unread", "route_form_unread", "no_guard_of_a_read_form", "public_list_outside_plain_form", "public_comparison_not_stated", "no_signout_view_declared", "session_model_outside_two_states", "signout_not_registered_once", "signout_form_unread", "state_after_signout_not_shown", "session_model_unread", "folder_not_a_tried_application", "view_parameters_outside_rule", "view_kind_outside_the_rows"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"flaska.obligation", [⟨"obligation", .string, false, some ["AUTH-1", "AUTH-2", "AUTH-3", "AUTH-4", "AUTH-5", "AUTH-6"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "holds_on_stated_machinery", "holds_on_assumed_machinery", "factory_external_call_not_stated", "holds_on_stated_machinery_and_factory_calls", "holds_on_stated_factory_calls", "fails", "no_case", "public_row_matches_several_rules", "state_written_before_view", "session_interface_replaced", "run_mode_unread", "guard_form_outside_subset", "refusal_form_unread", "route_form_unread", "no_guard_of_a_read_form", "public_list_outside_plain_form", "public_comparison_not_stated", "no_signout_view_declared", "session_model_outside_two_states", "signout_not_registered_once", "signout_form_unread", "state_after_signout_not_shown", "session_model_unread", "folder_not_a_tried_application", "view_parameters_outside_rule", "view_kind_outside_the_rows"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩]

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
  [⟨"flask.role_guard_assumption", "on", some "on_kind", none, none, none⟩]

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

end Assure.PythonFlaskRoleGuardRules
