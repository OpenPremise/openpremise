import profiles.RuleSetLookups
import profiles.RuleSetGaps
import grammar.OpsFold

/-! A profile group's rule set of the fourteenth operator as a term in the operator model's own types: the
print of tools/profile_rules_lean.py over the group's four files RULES.json, KINDS.maker.json,
KINDS.answers.json and WORDS.json, whose sha256 `source` holds. No line of this file is written by hand, and
it holds no theorem. What the term carries of the four files and what it leaves out is the program's own
text. -/

namespace Assure.PythonFlaskIdentityRules

open Assure.Vocab Assure.Ops Assure.RuleSet

/-- The four files this term is the print of, each with the sha256 of its bytes. -/
def source : List (String × String) :=
  [
    ("RULES.json", "b61537b4c3683f7a8a9e869128c5c2ba1044f4b5f73af07aa90b1922d258b335"),
    ("KINDS.maker.json", "a4f26aa3eafb5646218475ebdf9b3aa5e81b09430c7d616052320d2ed10ece45"),
    ("KINDS.answers.json", "ed995038cac91926e68c1a26a3218b878ab6836ca348f4de8728e23d272c8a2a"),
    ("WORDS.json", "861a09ef1e93ea0890fc8fce7210268748e2ade75b9105b5f5d84ff79024b485")]

/-- RULES.json, row 0. -/
def rule0 : EachRule where
  row :=
    { rule_id := "auth1_route", profile := "python-flask", schema_version := 1, phase := .parseBinding, priority := 0,
      source_order := 0, input_kind := ["flask.route"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4095, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "flaska.q_route", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["flask.route", "flask.route"]
  relation := "flask.route"
  order := .source
  keys := [⟨⟨"at"⟩, .string⟩]
  table := ⟨[
    ⟨0, [⟨.literal, ⟨"public_declared"⟩, "declared", [], none⟩, ⟨.literal, ⟨"public_list_form"⟩, "plain", [], none⟩, ⟨.literal, ⟨"view_form"⟩, "repository", [], none⟩, ⟨.literal, ⟨"listed"⟩, "closed", [], none⟩, ⟨.literal, ⟨"signals"⟩, "none", [], none⟩, ⟨.literal, ⟨"session_interface_stored"⟩, "false", [], none⟩, ⟨.literal, ⟨"app_objects_declared"⟩, "all", [], none⟩, ⟨.literal, ⟨"same_reduced"⟩, "one", [], none⟩, ⟨.literal, ⟨"operative_gate"⟩, "true", [], none⟩, ⟨.literal, ⟨"footing_exception"⟩, "none", [], none⟩, ⟨.literal, ⟨"footing_reach"⟩, "closes", [], none⟩, ⟨.literal, ⟨"footing_key"⟩, "as_sent", [], none⟩, ⟨.literal, ⟨"factory_ext_condition"⟩, "none_needed", [], none⟩], .selection, some "holds"⟩,
    ⟨1, [⟨.literal, ⟨"view_form"⟩, "release", [], none⟩, ⟨.literal, ⟨"in_scope"⟩, "no", [], none⟩], .selection, some "no_case"⟩,
    ⟨2, [⟨.literal, ⟨"view_form"⟩, "release", [], none⟩, ⟨.literal, ⟨"in_scope"⟩, "yes", [], none⟩], .selection, some "route_form_unread"⟩,
    ⟨3, [⟨.literal, ⟨"view_form"⟩, "repository", [], none⟩, ⟨.literal, ⟨"listed"⟩, "closed", [], none⟩, ⟨.literal, ⟨"factory_ext_condition"⟩, "unstated", [], none⟩], .selection, some "factory_external_call_not_stated"⟩,
    ⟨4, [⟨.literal, ⟨"view_form"⟩, "repository", [], none⟩, ⟨.literal, ⟨"listed"⟩, "closed", [], none⟩, ⟨.literal, ⟨"pre_view"⟩, "none", [], none⟩, ⟨.literal, ⟨"signals"⟩, "none", [], none⟩, ⟨.literal, ⟨"session_interface_stored"⟩, "false", [], none⟩, ⟨.literal, ⟨"run_mode_test"⟩, "false", [], none⟩, ⟨.literal, ⟨"app_objects_declared"⟩, "all", [], none⟩, ⟨.literal, ⟨"same_reduced"⟩, "one", [], none⟩, ⟨.literal, ⟨"decorator_guard"⟩, "true", [], none⟩, ⟨.literal, ⟨"decorator_declared"⟩, "all", [], none⟩, ⟨.literal, ⟨"decorator_key_declared"⟩, "true", [], none⟩, ⟨.literal, ⟨"decorator_ends"⟩, "true", [], none⟩, ⟨.literal, ⟨"footing_exception"⟩, "none", [], none⟩, ⟨.literal, ⟨"footing_reach"⟩, "closes", [], none⟩, ⟨.literal, ⟨"footing_key"⟩, "as_sent", [], none⟩, ⟨.literal, ⟨"factory_ext_condition"⟩, "none_needed", [], none⟩], .selection, some "holds"⟩,
    ⟨5, [⟨.literal, ⟨"view_form"⟩, "repository", [], none⟩, ⟨.literal, ⟨"listed"⟩, "closed", [], none⟩, ⟨.literal, ⟨"pre_view"⟩, "none", [], none⟩, ⟨.literal, ⟨"signals"⟩, "none", [], none⟩, ⟨.literal, ⟨"session_interface_stored"⟩, "false", [], none⟩, ⟨.literal, ⟨"run_mode_test"⟩, "false", [], none⟩, ⟨.literal, ⟨"app_objects_declared"⟩, "all", [], none⟩, ⟨.literal, ⟨"same_reduced"⟩, "one", [], none⟩, ⟨.literal, ⟨"decorator_guard"⟩, "true", [], none⟩, ⟨.literal, ⟨"decorator_declared"⟩, "all", [], none⟩, ⟨.literal, ⟨"decorator_key_declared"⟩, "true", [], none⟩, ⟨.literal, ⟨"decorator_ends"⟩, "true", [], none⟩, ⟨.literal, ⟨"footing_exception"⟩, "none", [], none⟩, ⟨.literal, ⟨"footing_reach"⟩, "closes", [], none⟩, ⟨.literal, ⟨"footing_key"⟩, "absent", [], none⟩, ⟨.literal, ⟨"factory_ext_condition"⟩, "none_needed", [], none⟩], .selection, some "holds"⟩,
    ⟨6, [⟨.literal, ⟨"view_form"⟩, "repository", [], none⟩, ⟨.literal, ⟨"listed"⟩, "closed", [], none⟩, ⟨.literal, ⟨"pre_view"⟩, "none", [], none⟩, ⟨.literal, ⟨"signals"⟩, "none", [], none⟩, ⟨.literal, ⟨"session_interface_stored"⟩, "false", [], none⟩, ⟨.literal, ⟨"run_mode_test"⟩, "false", [], none⟩, ⟨.literal, ⟨"app_objects_declared"⟩, "all", [], none⟩, ⟨.literal, ⟨"same_reduced"⟩, "one", [], none⟩, ⟨.literal, ⟨"decorator_guard"⟩, "true", [], none⟩, ⟨.literal, ⟨"decorator_declared"⟩, "all", [], none⟩, ⟨.literal, ⟨"decorator_key_declared"⟩, "true", [], none⟩, ⟨.literal, ⟨"decorator_ends"⟩, "true", [], none⟩, ⟨.literal, ⟨"footing_exception"⟩, "none", [], none⟩, ⟨.literal, ⟨"footing_reach"⟩, "not", [], none⟩, ⟨.literal, ⟨"footing_key"⟩, "as_sent", [], none⟩, ⟨.literal, ⟨"factory_ext_condition"⟩, "none_needed", [], none⟩], .selection, some "holds_on_stated_machinery"⟩,
    ⟨7, [⟨.literal, ⟨"view_form"⟩, "repository", [], none⟩, ⟨.literal, ⟨"listed"⟩, "closed", [], none⟩, ⟨.literal, ⟨"pre_view"⟩, "none", [], none⟩, ⟨.literal, ⟨"signals"⟩, "none", [], none⟩, ⟨.literal, ⟨"session_interface_stored"⟩, "false", [], none⟩, ⟨.literal, ⟨"run_mode_test"⟩, "false", [], none⟩, ⟨.literal, ⟨"app_objects_declared"⟩, "all", [], none⟩, ⟨.literal, ⟨"same_reduced"⟩, "one", [], none⟩, ⟨.literal, ⟨"decorator_guard"⟩, "true", [], none⟩, ⟨.literal, ⟨"decorator_declared"⟩, "all", [], none⟩, ⟨.literal, ⟨"decorator_key_declared"⟩, "true", [], none⟩, ⟨.literal, ⟨"decorator_ends"⟩, "true", [], none⟩, ⟨.literal, ⟨"footing_exception"⟩, "none", [], none⟩, ⟨.literal, ⟨"footing_reach"⟩, "not", [], none⟩, ⟨.literal, ⟨"footing_key"⟩, "absent", [], none⟩, ⟨.literal, ⟨"factory_ext_condition"⟩, "none_needed", [], none⟩], .selection, some "holds_on_assumed_machinery"⟩,
    ⟨8, [⟨.literal, ⟨"view_form"⟩, "repository", [], none⟩, ⟨.literal, ⟨"listed"⟩, "closed", [], none⟩, ⟨.literal, ⟨"pre_view"⟩, "none", [], none⟩, ⟨.literal, ⟨"signals"⟩, "none", [], none⟩, ⟨.literal, ⟨"session_interface_stored"⟩, "false", [], none⟩, ⟨.literal, ⟨"run_mode_test"⟩, "false", [], none⟩, ⟨.literal, ⟨"app_objects_declared"⟩, "all", [], none⟩, ⟨.literal, ⟨"same_reduced"⟩, "one", [], none⟩, ⟨.literal, ⟨"decorator_guard"⟩, "true", [], none⟩, ⟨.literal, ⟨"decorator_declared"⟩, "all", [], none⟩, ⟨.literal, ⟨"decorator_key_declared"⟩, "true", [], none⟩, ⟨.literal, ⟨"decorator_ends"⟩, "true", [], none⟩, ⟨.literal, ⟨"footing_exception"⟩, "none", [], none⟩, ⟨.literal, ⟨"footing_reach"⟩, "closes", [], none⟩, ⟨.literal, ⟨"footing_key"⟩, "as_sent", [], none⟩, ⟨.literal, ⟨"factory_ext_condition"⟩, "stated", [], none⟩], .selection, some "holds_on_stated_factory_calls"⟩,
    ⟨9, [⟨.literal, ⟨"view_form"⟩, "repository", [], none⟩, ⟨.literal, ⟨"listed"⟩, "closed", [], none⟩, ⟨.literal, ⟨"pre_view"⟩, "none", [], none⟩, ⟨.literal, ⟨"signals"⟩, "none", [], none⟩, ⟨.literal, ⟨"session_interface_stored"⟩, "false", [], none⟩, ⟨.literal, ⟨"run_mode_test"⟩, "false", [], none⟩, ⟨.literal, ⟨"app_objects_declared"⟩, "all", [], none⟩, ⟨.literal, ⟨"same_reduced"⟩, "one", [], none⟩, ⟨.literal, ⟨"decorator_guard"⟩, "true", [], none⟩, ⟨.literal, ⟨"decorator_declared"⟩, "all", [], none⟩, ⟨.literal, ⟨"decorator_key_declared"⟩, "true", [], none⟩, ⟨.literal, ⟨"decorator_ends"⟩, "true", [], none⟩, ⟨.literal, ⟨"footing_exception"⟩, "none", [], none⟩, ⟨.literal, ⟨"footing_reach"⟩, "closes", [], none⟩, ⟨.literal, ⟨"footing_key"⟩, "absent", [], none⟩, ⟨.literal, ⟨"factory_ext_condition"⟩, "stated", [], none⟩], .selection, some "holds_on_stated_factory_calls"⟩,
    ⟨10, [⟨.literal, ⟨"view_form"⟩, "repository", [], none⟩, ⟨.literal, ⟨"listed"⟩, "closed", [], none⟩, ⟨.literal, ⟨"pre_view"⟩, "none", [], none⟩, ⟨.literal, ⟨"signals"⟩, "none", [], none⟩, ⟨.literal, ⟨"session_interface_stored"⟩, "false", [], none⟩, ⟨.literal, ⟨"run_mode_test"⟩, "false", [], none⟩, ⟨.literal, ⟨"app_objects_declared"⟩, "all", [], none⟩, ⟨.literal, ⟨"same_reduced"⟩, "one", [], none⟩, ⟨.literal, ⟨"decorator_guard"⟩, "true", [], none⟩, ⟨.literal, ⟨"decorator_declared"⟩, "all", [], none⟩, ⟨.literal, ⟨"decorator_key_declared"⟩, "true", [], none⟩, ⟨.literal, ⟨"decorator_ends"⟩, "true", [], none⟩, ⟨.literal, ⟨"footing_exception"⟩, "none", [], none⟩, ⟨.literal, ⟨"footing_reach"⟩, "not", [], none⟩, ⟨.literal, ⟨"footing_key"⟩, "as_sent", [], none⟩, ⟨.literal, ⟨"factory_ext_condition"⟩, "stated", [], none⟩], .selection, some "holds_on_stated_machinery_and_factory_calls"⟩,
    ⟨11, [⟨.literal, ⟨"view_form"⟩, "repository", [], none⟩, ⟨.literal, ⟨"listed"⟩, "closed", [], none⟩, ⟨.literal, ⟨"pre_view"⟩, "none", [], none⟩, ⟨.literal, ⟨"signals"⟩, "none", [], none⟩, ⟨.literal, ⟨"session_interface_stored"⟩, "false", [], none⟩, ⟨.literal, ⟨"run_mode_test"⟩, "false", [], none⟩, ⟨.literal, ⟨"app_objects_declared"⟩, "all", [], none⟩, ⟨.literal, ⟨"same_reduced"⟩, "one", [], none⟩, ⟨.literal, ⟨"decorator_guard"⟩, "true", [], none⟩, ⟨.literal, ⟨"decorator_declared"⟩, "all", [], none⟩, ⟨.literal, ⟨"decorator_key_declared"⟩, "true", [], none⟩, ⟨.literal, ⟨"decorator_ends"⟩, "true", [], none⟩, ⟨.literal, ⟨"footing_exception"⟩, "none", [], none⟩, ⟨.literal, ⟨"footing_reach"⟩, "not", [], none⟩, ⟨.literal, ⟨"footing_key"⟩, "absent", [], none⟩, ⟨.literal, ⟨"factory_ext_condition"⟩, "stated", [], none⟩], .selection, some "holds_on_assumed_machinery"⟩,
    ⟨12, [⟨.literal, ⟨"view_form"⟩, "repository", [], none⟩, ⟨.literal, ⟨"listed"⟩, "closed", [], none⟩, ⟨.literal, ⟨"pre_view"⟩, "none", [], none⟩, ⟨.literal, ⟨"signals"⟩, "none", [], none⟩, ⟨.literal, ⟨"session_interface_stored"⟩, "false", [], none⟩, ⟨.literal, ⟨"run_mode_test"⟩, "false", [], none⟩, ⟨.literal, ⟨"app_objects_declared"⟩, "all", [], none⟩, ⟨.literal, ⟨"same_reduced"⟩, "one", [], none⟩, ⟨.literal, ⟨"public_declared"⟩, "declared", [], none⟩, ⟨.literal, ⟨"public_list_form"⟩, "plain", [], none⟩, ⟨.literal, ⟨"decorator_guard"⟩, "false", [], none⟩, ⟨.literal, ⟨"decorator_declared"⟩, "none", [], none⟩, ⟨.literal, ⟨"guard_decorators"⟩, "none", [], none⟩, ⟨.literal, ⟨"inbody_guard"⟩, "false", [], none⟩, ⟨.literal, ⟨"declared_public"⟩, "unlisted", [], none⟩, ⟨.literal, ⟨"get_declared_public"⟩, "unlisted", [], none⟩, ⟨.literal, ⟨"first_form"⟩, "return_plain", [], none⟩, ⟨.literal, ⟨"footing_exception"⟩, "none", [], none⟩, ⟨.literal, ⟨"footing_reach"⟩, "closes", [], none⟩, ⟨.literal, ⟨"footing_key"⟩, "as_sent", [], none⟩, ⟨.literal, ⟨"factory_ext_condition"⟩, "none_needed", [], none⟩], .selection, some "fails"⟩,
    ⟨13, [⟨.literal, ⟨"view_form"⟩, "repository", [], none⟩, ⟨.literal, ⟨"listed"⟩, "closed", [], none⟩, ⟨.literal, ⟨"pre_view"⟩, "none", [], none⟩, ⟨.literal, ⟨"signals"⟩, "none", [], none⟩, ⟨.literal, ⟨"session_interface_stored"⟩, "false", [], none⟩, ⟨.literal, ⟨"run_mode_test"⟩, "false", [], none⟩, ⟨.literal, ⟨"app_objects_declared"⟩, "all", [], none⟩, ⟨.literal, ⟨"same_reduced"⟩, "one", [], none⟩, ⟨.literal, ⟨"public_declared"⟩, "declared", [], none⟩, ⟨.literal, ⟨"public_list_form"⟩, "plain", [], none⟩, ⟨.literal, ⟨"decorator_guard"⟩, "false", [], none⟩, ⟨.literal, ⟨"decorator_declared"⟩, "none", [], none⟩, ⟨.literal, ⟨"guard_decorators"⟩, "none", [], none⟩, ⟨.literal, ⟨"inbody_guard"⟩, "false", [], none⟩, ⟨.literal, ⟨"declared_public"⟩, "unlisted", [], none⟩, ⟨.literal, ⟨"get_declared_public"⟩, "unlisted", [], none⟩, ⟨.literal, ⟨"first_form"⟩, "return_plain", [], none⟩, ⟨.literal, ⟨"footing_exception"⟩, "none", [], none⟩, ⟨.literal, ⟨"footing_reach"⟩, "closes", [], none⟩, ⟨.literal, ⟨"footing_key"⟩, "as_sent", [], none⟩, ⟨.literal, ⟨"factory_ext_condition"⟩, "stated", [], none⟩], .selection, some "fails"⟩,
    ⟨14, [⟨.literal, ⟨"view_form"⟩, "repository", [], none⟩, ⟨.literal, ⟨"public_declared"⟩, "declared", [], none⟩, ⟨.literal, ⟨"public_list_form"⟩, "plain", [], none⟩, ⟨.literal, ⟨"decorator_guard"⟩, "false", [], none⟩, ⟨.literal, ⟨"same_reduced"⟩, "one", [], none⟩, ⟨.literal, ⟨"declared_public"⟩, "listed", [], none⟩], .selection, some "no_case"⟩,
    ⟨15, [⟨.literal, ⟨"view_form"⟩, "repository", [], none⟩, ⟨.literal, ⟨"implicit"⟩, "head", [], none⟩, ⟨.literal, ⟨"public_declared"⟩, "declared", [], none⟩, ⟨.literal, ⟨"public_list_form"⟩, "plain", [], none⟩, ⟨.literal, ⟨"decorator_guard"⟩, "false", [], none⟩, ⟨.literal, ⟨"get_same_reduced"⟩, "one", [], none⟩, ⟨.literal, ⟨"get_declared_public"⟩, "listed", [], none⟩], .selection, some "no_case"⟩,
    ⟨16, [⟨.literal, ⟨"view_form"⟩, "repository", [], none⟩, ⟨.literal, ⟨"public_declared"⟩, "absent", [], none⟩, ⟨.literal, ⟨"decorator_guard"⟩, "false", [], none⟩], .selection, some "public_comparison_not_stated"⟩,
    ⟨17, [⟨.literal, ⟨"view_form"⟩, "repository", [], none⟩, ⟨.literal, ⟨"public_list_form"⟩, "other", [], none⟩], .selection, some "public_list_outside_plain_form"⟩,
    ⟨18, [⟨.literal, ⟨"view_form"⟩, "repository", [], none⟩, ⟨.literal, ⟨"decorator_guard"⟩, "true", [], none⟩], .selection, some "guard_form_outside_subset"⟩,
    ⟨19, [⟨.literal, ⟨"view_form"⟩, "repository", [], none⟩, ⟨.literal, ⟨"decorator_guard"⟩, "false", [], none⟩], .selection, some "no_guard_of_a_read_form"⟩]⟩
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "AUTH-1"⟩, ⟨⟨"part"⟩, none, some "route"⟩]⟩
  expects := []
  cap := 4095

/-- RULES.json, row 1. -/
def rule1 : EachRule where
  row :=
    { rule_id := "auth1_part", profile := "python-flask", schema_version := 1, phase := .parseBinding, priority := 1,
      source_order := 1, input_kind := ["flaska.q_route"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "flaska.fold_part_auth1", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["flaska.q_route", "flaska.q_route"]
  relation := "flaska.q_route"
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
  stamp := ⟨[⟨⟨"part"⟩, none, some "q_route"⟩]⟩
  expects := [⟨"auth1_route", [("obligation", "AUTH-1"), ("part", "route")]⟩]
  cap := 4096

/-- RULES.json, row 2. -/
def rule2 : EachRule where
  row :=
    { rule_id := "auth1_obligation", profile := "python-flask", schema_version := 1, phase := .parseBinding,
      priority := 2, source_order := 2, input_kind := ["flaska.fold_part_auth1"], bindings := ["over"],
      selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "flaska.obligation", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["flaska.fold_part_auth1", "flaska.fold_part_auth1"]
  relation := "flaska.fold_part_auth1"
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
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "AUTH-1"⟩]⟩
  expects := [⟨"auth1_part", [("part", "q_route")]⟩]
  cap := 4096

/-- RULES.json: the rows in the file's order. -/
def rules : List EachRule :=
  [rule0, rule1, rule2]

/-- KINDS.maker.json's kinds. -/
def makerKinds : List KindDecl :=
  [
    ⟨"flask.assumed_shape", [⟨"shape", .string, false, none, .identity, none, none⟩, ⟨"path", .string, false, none, .identity, none, none⟩, ⟨"line", .integer, false, none, .identity, none, none⟩, ⟨"on_kind", .kind, false, none, .value, none, none⟩, ⟨"on", .reference, false, none, .identity, none, none⟩], none⟩,
    ⟨"flask.decl_public", [⟨"route_key", .string, false, none, .identity, none, none⟩], none⟩,
    ⟨"flask.route", [⟨"at", .string, false, none, .identity, none, none⟩, ⟨"method", .string, false, some ["GET", "HEAD", "OPTIONS", "POST", "PUT", "DELETE", "PATCH", "other"], .value, none, none⟩, ⟨"implicit", .string, false, some ["no", "head", "options"], .value, none, none⟩, ⟨"view_form", .string, false, some ["repository", "release"], .value, none, none⟩, ⟨"in_scope", .string, true, some ["yes", "no"], .value, none, none⟩, ⟨"route_key", .string, false, none, .value, none, none⟩, ⟨"get_key", .string, false, none, .value, none, none⟩, ⟨"same_reduced", .string, true, some ["one", "several"], .value, none, none⟩, ⟨"get_same_reduced", .string, true, some ["one", "several"], .value, none, none⟩, ⟨"public_declared", .string, false, some ["declared", "absent", "not_of_type", "over_length"], .value, none, none⟩, ⟨"listed", .string, true, some ["closed"], .value, none, none⟩, ⟨"pre_view", .string, true, some ["none", "hooks_clear", "store", "unread_call"], .value, none, none⟩, ⟨"signals", .string, true, some ["none", "some"], .value, none, none⟩, ⟨"session_interface_stored", .boolean, true, none, .value, none, none⟩, ⟨"run_mode_test", .boolean, true, none, .value, none, none⟩, ⟨"guard_decorators", .string, true, some ["none", "some"], .value, none, none⟩, ⟨"below_decorators", .string, true, some ["none_or_identity", "other"], .value, none, none⟩, ⟨"inbody_guard", .boolean, true, none, .value, none, none⟩, ⟨"inbody_key_declared", .boolean, true, none, .value, none, none⟩, ⟨"inbody_ends", .boolean, true, none, .value, none, none⟩, ⟨"inbody_ending", .string, true, some ["abort", "raise", "return_literal", "return_redirect", "return_jsonify"], .value, none, none⟩, ⟨"first_form", .string, true, some ["return_plain", "ends", "reads", "calls_unread", "other"], .value, none, none⟩, ⟨"declared_public", .string, true, some ["listed", "unlisted"], .value, none, none⟩, ⟨"get_declared_public", .string, true, some ["listed", "unlisted"], .value, none, none⟩, ⟨"public_list_form", .string, true, some ["plain", "other"], .value, none, none⟩, ⟨"rule_form", .string, true, some ["plain", "variable"], .value, none, none⟩, ⟨"decorator_guard", .boolean, true, none, .value, none, none⟩, ⟨"decorator_count", .string, true, some ["one", "two"], .value, none, none⟩, ⟨"decorator_key_declared", .boolean, true, none, .value, none, none⟩, ⟨"decorator_ends", .boolean, true, none, .value, none, none⟩, ⟨"decorator_ending", .string, true, some ["abort", "raise", "return_literal", "return_redirect", "return_jsonify"], .value, none, none⟩, ⟨"view_parameters", .string, true, some ["rule_variables", "other"], .value, none, none⟩, ⟨"decorator_declared", .string, true, some ["none", "all", "not_all"], .value, none, none⟩, ⟨"app_objects_declared", .string, true, some ["all", "not_all"], .value, none, none⟩, ⟨"reach_opener", .string, false, none, .value, none, none⟩, ⟨"footing_reach", .string, true, some ["closes", "not"], .value, none, none⟩, ⟨"footing_key", .string, true, some ["as_sent", "absent", "other"], .value, none, none⟩, ⟨"footing_exception", .string, true, none, .value, none, none⟩, ⟨"factory_ext_condition", .string, false, some ["none_needed", "stated", "unstated"], .value, none, none⟩, ⟨"factory_startup_binding", .string, false, none, .value, none, none⟩, ⟨"operative_gate", .boolean, false, none, .value, none, none⟩, ⟨"operative_gate_source", .string, false, none, .note, none, none⟩], none⟩,
    ⟨"flask.machinery", [⟨"doc", .string, false, some ["declaration"], .identity, none, none⟩, ⟨"machinery", .string, false, some ["as_sent", "absent", "other"], .value, none, none⟩, ⟨"census", .string, false, some ["read", "application_not_read", "files_not_read"], .value, none, none⟩, ⟨"libraries", .string, false, none, .value, none, none⟩, ⟨"exceptions", .integer, false, none, .value, none, none⟩, ⟨"not_read", .integer, false, none, .value, none, none⟩, ⟨"reflective_unresolved", .integer, false, none, .value, none, none⟩, ⟨"listing", .string, false, some ["closed", "not_closed"], .value, none, none⟩, ⟨"files_not_read", .string, false, none, .value, none, none⟩, ⟨"name_table", .string, false, some ["handed", "absent"], .value, none, none⟩], none⟩,
    ⟨"flask.sink", [⟨"at", .string, false, none, .identity, none, none⟩, ⟨"path", .string, false, none, .value, none, none⟩, ⟨"line", .integer, false, none, .value, none, none⟩, ⟨"machinery", .string, false, some ["session", "pre_view", "routing", "wrapping", "signal", "none"], .value, none, none⟩, ⟨"form", .string, false, some ["store", "registration", "call", "reflective_store", "hand_out", "definition", "mutation", "literal", "captured"], .value, none, none⟩, ⟨"class", .string, false, some ["change_read", "change_not_read", "handed_out", "reflective_unresolved", "registration_unread"], .value, none, none⟩, ⟨"exception", .string, false, some ["none", "e1_session", "e2a_credential_key", "e2b_guard_value", "e3_wsgi_wrapped", "e3b_request_response", "e4_library_session", "e5_not_read", "e6_view_replaced"], .value, none, none⟩, ⟨"value", .string, false, none, .value, none, none⟩, ⟨"scope", .string, false, some ["application", "blueprint", "route"], .value, none, none⟩, ⟨"blueprint", .string, false, none, .value, none, none⟩, ⟨"library", .string, false, none, .value, none, none⟩, ⟨"name", .string, false, none, .value, none, none⟩, ⟨"receiver", .string, false, some ["application", "blueprint", "flask_name", "library_object", "own_object"], .value, none, none⟩, ⟨"what", .string, false, none, .value, none, none⟩], none⟩,
    ⟨"flask.route_reach", [⟨"at", .string, false, none, .identity, none, none⟩, ⟨"reach_closes", .string, false, some ["yes", "no"], .value, none, none⟩, ⟨"blueprint", .string, false, none, .value, none, none⟩, ⟨"footing_reach", .string, true, some ["closes", "not"], .value, none, none⟩, ⟨"footing_key", .string, true, some ["as_sent", "absent", "other"], .value, none, none⟩, ⟨"footing_exception", .string, true, none, .value, none, none⟩], none⟩,
    ⟨"flask.guard_basis", [⟨"doc", .string, false, some ["application"], .identity, none, none⟩, ⟨"mode", .string, false, some ["custom", "flask_login"], .value, none, none⟩, ⟨"flask_release", .string, true, none, .value, none, none⟩], none⟩,
    ⟨"flask.factory_extension_condition", [⟨"doc", .string, false, some ["declaration"], .identity, none, none⟩, ⟨"condition_state", .string, false, some ["none_needed", "stated", "unstated"], .value, none, none⟩, ⟨"stated_calls", .string, false, none, .value, none, none⟩], none⟩]

/-- KINDS.answers.json's kinds. -/
def answerKinds : List KindDecl :=
  [
    ⟨"flaska.q_route", [⟨"at", .string, true, none, .identity, none, none⟩, ⟨"obligation", .string, false, some ["AUTH-1"], .identity, none, none⟩, ⟨"part", .string, false, some ["route"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "holds_on_stated_machinery", "holds_on_assumed_machinery", "factory_external_call_not_stated", "holds_on_stated_machinery_and_factory_calls", "holds_on_stated_factory_calls", "fails", "no_case", "public_row_matches_several_rules", "state_written_before_view", "session_interface_replaced", "run_mode_unread", "guard_form_outside_subset", "refusal_form_unread", "route_form_unread", "no_guard_of_a_read_form", "public_list_outside_plain_form", "public_comparison_not_stated", "no_signout_view_declared", "session_model_outside_two_states", "signout_not_registered_once", "signout_form_unread", "state_after_signout_not_shown", "session_model_unread", "folder_not_a_tried_application", "view_parameters_outside_rule", "view_kind_outside_the_rows"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"flaska.q_model", [⟨"app", .string, true, none, .identity, none, none⟩, ⟨"obligation", .string, false, some ["AUTH-4"], .identity, none, none⟩, ⟨"part", .string, false, some ["model"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "holds_on_stated_machinery", "holds_on_assumed_machinery", "factory_external_call_not_stated", "holds_on_stated_machinery_and_factory_calls", "holds_on_stated_factory_calls", "fails", "no_case", "public_row_matches_several_rules", "state_written_before_view", "session_interface_replaced", "run_mode_unread", "guard_form_outside_subset", "refusal_form_unread", "route_form_unread", "no_guard_of_a_read_form", "public_list_outside_plain_form", "public_comparison_not_stated", "no_signout_view_declared", "session_model_outside_two_states", "signout_not_registered_once", "signout_form_unread", "state_after_signout_not_shown", "session_model_unread", "folder_not_a_tried_application", "view_parameters_outside_rule", "view_kind_outside_the_rows"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"flaska.q_tried1", [⟨"app", .string, true, none, .identity, none, none⟩, ⟨"width1_form", .string, true, some ["inside", "application_binding", "flask_import", "folder_entries", "helper_def", "hook", "literal_assignment", "main_guard", "module_outcome", "name_bound_twice", "name_form", "order", "other_import", "rule_text", "signing_statement", "source_text", "statement_outside_list", "view_decorators", "view_def", "view_registration"], .identity, none, none⟩, ⟨"obligation", .string, false, some ["AUTH-1"], .identity, none, none⟩, ⟨"part", .string, false, some ["tried"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "holds_on_stated_machinery", "holds_on_assumed_machinery", "factory_external_call_not_stated", "holds_on_stated_machinery_and_factory_calls", "holds_on_stated_factory_calls", "fails", "no_case", "public_row_matches_several_rules", "state_written_before_view", "session_interface_replaced", "run_mode_unread", "guard_form_outside_subset", "refusal_form_unread", "route_form_unread", "no_guard_of_a_read_form", "public_list_outside_plain_form", "public_comparison_not_stated", "no_signout_view_declared", "session_model_outside_two_states", "signout_not_registered_once", "signout_form_unread", "state_after_signout_not_shown", "session_model_unread", "folder_not_a_tried_application", "view_parameters_outside_rule", "view_kind_outside_the_rows"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"flaska.q_tried4", [⟨"app", .string, true, none, .identity, none, none⟩, ⟨"obligation", .string, false, some ["AUTH-4"], .identity, none, none⟩, ⟨"part", .string, false, some ["tried"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "holds_on_stated_machinery", "holds_on_assumed_machinery", "factory_external_call_not_stated", "holds_on_stated_machinery_and_factory_calls", "holds_on_stated_factory_calls", "fails", "no_case", "public_row_matches_several_rules", "state_written_before_view", "session_interface_replaced", "run_mode_unread", "guard_form_outside_subset", "refusal_form_unread", "route_form_unread", "no_guard_of_a_read_form", "public_list_outside_plain_form", "public_comparison_not_stated", "no_signout_view_declared", "session_model_outside_two_states", "signout_not_registered_once", "signout_form_unread", "state_after_signout_not_shown", "session_model_unread", "folder_not_a_tried_application", "view_parameters_outside_rule", "view_kind_outside_the_rows"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"flaska.fold_part_auth1", [⟨"part", .string, false, some ["q_route", "q_tried1"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "holds_on_stated_machinery", "holds_on_assumed_machinery", "factory_external_call_not_stated", "holds_on_stated_machinery_and_factory_calls", "holds_on_stated_factory_calls", "fails", "no_case", "public_row_matches_several_rules", "state_written_before_view", "session_interface_replaced", "run_mode_unread", "guard_form_outside_subset", "refusal_form_unread", "route_form_unread", "no_guard_of_a_read_form", "public_list_outside_plain_form", "public_comparison_not_stated", "no_signout_view_declared", "session_model_outside_two_states", "signout_not_registered_once", "signout_form_unread", "state_after_signout_not_shown", "session_model_unread", "folder_not_a_tried_application", "view_parameters_outside_rule", "view_kind_outside_the_rows"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"flaska.fold_part_auth4", [⟨"part", .string, false, some ["q_model", "q_tried4"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "holds_on_stated_machinery", "holds_on_assumed_machinery", "factory_external_call_not_stated", "holds_on_stated_machinery_and_factory_calls", "holds_on_stated_factory_calls", "fails", "no_case", "public_row_matches_several_rules", "state_written_before_view", "session_interface_replaced", "run_mode_unread", "guard_form_outside_subset", "refusal_form_unread", "route_form_unread", "no_guard_of_a_read_form", "public_list_outside_plain_form", "public_comparison_not_stated", "no_signout_view_declared", "session_model_outside_two_states", "signout_not_registered_once", "signout_form_unread", "state_after_signout_not_shown", "session_model_unread", "folder_not_a_tried_application", "view_parameters_outside_rule", "view_kind_outside_the_rows"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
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
  [
    ⟨"flask.file_refused", ["input"], .list ["flask.route", "flask.route_reach"], ["module", "fact"]⟩,
    ⟨"flask.syntax_gap", ["reader_construct"], .list ["flask.route"], ["module", "fact"]⟩,
    ⟨"flask.application_use_unread", ["reader_construct"], .list ["flask.route"], ["module"]⟩,
    ⟨"flask.registration_unread", ["reader_construct"], .list ["flask.route"], ["module"]⟩,
    ⟨"flask.current_application_used", ["reader_construct"], .list ["flask.route"], ["module"]⟩,
    ⟨"flask.name_off_list", ["reader_construct"], .list ["flask.route"], ["module"]⟩,
    ⟨"flask.store_through_import", ["reader_construct"], .list ["flask.route"], ["module"]⟩,
    ⟨"flask.route_twice", ["reader_construct"], .list ["flask.route"], ["fact", "module"]⟩,
    ⟨"flask.route_over_length", ["reader_construct"], .list ["flask.route"], ["fact", "module"]⟩,
    ⟨"flask.static_rule_unknown", ["pin_release"], .list ["flask.route"], ["module"]⟩,
    ⟨"flask.own_routes_unruled", ["requirement_text"], .list ["flask.route"], ["fact"]⟩,
    ⟨"flask.rule_part_not_reduced", ["reader_construct"], .list ["flask.route"], ["fact"]⟩,
    ⟨"flask.listing_not_closed", ["reader_construct"], .list ["flask.route"], ["module", "fact"]⟩,
    ⟨"flask.hook_may_answer", ["reader_construct"], .list ["flask.route"], ["module"]⟩,
    ⟨"flask.signal_use_unread", ["reader_construct"], .list ["flask.route"], ["module"]⟩,
    ⟨"flask.run_mode_form_unread", ["reader_construct"], .list ["flask.route"], ["fact"]⟩,
    ⟨"flask.view_not_plain_function", ["reader_construct"], .list ["flask.route"], ["fact"]⟩,
    ⟨"flask.decorator_unread", ["reader_construct"], .list ["flask.route"], ["fact"]⟩,
    ⟨"flask.ending_form_unread", ["reader_construct"], .list ["flask.route"], ["fact"]⟩,
    ⟨"flask.app_objects_absent", ["declaration"], .list ["flask.route"], ["module"]⟩,
    ⟨"flask.app_objects_several", ["reader_construct"], .list ["flask.route"], ["module"]⟩,
    ⟨"flask.factory_declared", ["reader_construct"], .list ["flask.route"], ["module"]⟩,
    ⟨"flask.module_not_found", ["input", "declaration"], .list ["flask.route"], ["module"]⟩,
    ⟨"flask.binding_not_one", ["reader_construct", "declaration"], .list ["flask.route"], ["module"]⟩,
    ⟨"flask.constructor_not_read", ["reader_construct"], .list ["flask.route", "flask.route_reach"], ["module", "fact"]⟩,
    ⟨"flask.public_list_not_of_type", ["declaration"], .list ["flask.route", "flask.decl_public"], ["module", "input", "fact"]⟩,
    ⟨"flask.file_in_no_root", ["declaration"], .list ["flask.route"], ["module"]⟩,
    ⟨"flask.public_row_over_length", ["reader_construct"], .list ["flask.route", "flask.decl_public"], ["module", "input"]⟩,
    ⟨"flask.file_over_bound", ["reader_construct"], .list ["flask.route", "flask.route_reach"], ["module", "fact"]⟩,
    ⟨"flask.file_not_decoded", ["reader_construct"], .list ["flask.route", "flask.route_reach"], ["module", "fact"]⟩,
    ⟨"flask.decorator_fact_missing", ["reader_construct"], .list ["flask.route"], ["fact"]⟩,
    ⟨"flask.decorator_def_elsewhere", ["reader_construct"], .list ["flask.route"], ["fact"]⟩,
    ⟨"flask.decorator_called", ["reader_construct"], .list ["flask.route"], ["fact"]⟩,
    ⟨"flask.decorator_above_registration", ["reader_construct"], .list ["flask.route"], ["fact"]⟩,
    ⟨"flask.decorator_count_over", ["reader_construct"], .list ["flask.route"], ["fact"]⟩,
    ⟨"flask.decorator_form_unread", ["reader_construct"], .list ["flask.route"], ["fact"]⟩,
    ⟨"flask.decorator_name_rebound", ["reader_construct"], .list ["flask.route"], ["fact"]⟩,
    ⟨"flask.decorator_stack_unread", ["reader_construct"], .list ["flask.route"], ["fact"]⟩,
    ⟨"flask.view_object_written", ["reader_construct"], .list ["flask.route"], ["fact"]⟩,
    ⟨"flask.leaned_name_written", ["reader_construct"], .list ["flask.route"], ["module"]⟩,
    ⟨"flask.session_keys_not_of_type", ["declaration"], .list ["flask.route"], ["fact"]⟩,
    ⟨"flask.handoffs_not_of_type", ["declaration"], .list ["flask.route"], ["fact"]⟩,
    ⟨"flask.app_objects_not_of_type", ["declaration"], .list ["flask.route"], ["input"]⟩,
    ⟨"flask.application_outside_roots", ["declaration"], .list ["flask.route"], ["module"]⟩,
    ⟨"flask.decorator_not_declared", ["declaration"], .list ["flask.route"], ["module", "fact"]⟩,
    ⟨"flask.decorator_name_unread", ["reader_construct"], .list ["flask.route"], ["fact"]⟩,
    ⟨"flask.guards_not_read", ["reader_construct"], .list ["flask.route"], ["fact", "module"]⟩,
    ⟨"flask.app_object_undeclared", ["declaration"], .list ["flask.route"], ["module"]⟩,
    ⟨"flask.app_construction_unread", ["reader_construct"], .list ["flask.route"], ["module"]⟩,
    ⟨"flask.guard_definition_differs", ["declaration"], .list ["flask.route"], ["module", "fact"]⟩,
    ⟨"flask.name_table_absent", ["pin_release"], .list ["flask.route_reach"], ["fact"]⟩,
    ⟨"flask.extension_release_unlisted", ["pin_release"], .list ["flask.route"], ["module", "fact"]⟩,
    ⟨"flask.extension_setup_twice", ["reader_construct"], .list ["flask.route"], ["module", "fact"]⟩,
    ⟨"flask.login_manager_not_the_apps", ["reader_construct"], .list ["flask.route"], ["module", "fact"]⟩,
    ⟨"flask.extension_setup_unread", ["reader_construct"], .list ["flask.route"], ["module", "fact"]⟩,
    ⟨"flask.module_dunder_unread", ["reader_construct"], .list ["flask.route"], ["module"]⟩,
    ⟨"flask.factory_shadowed_by_app", ["reader_construct"], .list ["flask.route"], ["module"]⟩,
    ⟨"flask.factory_shadowed_by_create_app", ["reader_construct"], .list ["flask.route"], ["module"]⟩,
    ⟨"flask.factory_required_param_unbound", ["declaration"], .list ["flask.route"], ["module"]⟩,
    ⟨"flask.factory_arity_mismatch", ["declaration"], .list ["flask.route"], ["module"]⟩,
    ⟨"flask.factory_multiple_apps", ["reader_construct"], .list ["flask.route"], ["module"]⟩,
    ⟨"flask.factory_return_unbound", ["reader_construct"], .list ["flask.route"], ["module"]⟩,
    ⟨"flask.factory_unadmitted_ctor_arg", ["reader_construct"], .list ["flask.route"], ["module"]⟩,
    ⟨"flask.factory_non_literal_default", ["reader_construct"], .list ["flask.route"], ["module"]⟩,
    ⟨"flask.factory_statement_outside_list", ["reader_construct"], .list ["flask.route"], ["module"]⟩,
    ⟨"flask.factory_import_side_effect", ["reader_construct"], .list ["flask.route"], ["module"]⟩,
    ⟨"flask.factory_external_config_unread", ["reader_construct"], .list ["flask.route"], ["module"]⟩,
    ⟨"flask.factory_sensitive_config_write", ["reader_construct"], .list ["flask.route"], ["module"]⟩,
    ⟨"flask.factory_reserved_attr_write", ["reader_construct"], .list ["flask.route"], ["module"]⟩,
    ⟨"flask.factory_app_escape", ["reader_construct"], .list ["flask.route"], ["module"]⟩,
    ⟨"flask.factory_bp_mutated", ["reader_construct"], .list ["flask.route"], ["module"]⟩,
    ⟨"flask.factory_blueprint_mutated", ["reader_construct"], .list ["flask.route"], ["module"]⟩,
    ⟨"flask.factory_conditional_registration", ["reader_construct"], .list ["flask.route"], ["module"]⟩,
    ⟨"flask.factory_conditional_import_or_hook", ["reader_construct"], .list ["flask.route"], ["module"]⟩,
    ⟨"flask.factory_with_app_context_unread", ["reader_construct"], .list ["flask.route"], ["module"]⟩,
    ⟨"flask.factory_non_literal_prefix", ["reader_construct"], .list ["flask.route"], ["module"]⟩,
    ⟨"flask.factory_dotted_name_or_endpoint", ["reader_construct"], .list ["flask.route"], ["module"]⟩,
    ⟨"flask.factory_duplicate_bp", ["reader_construct"], .list ["flask.route"], ["module"]⟩,
    ⟨"flask.factory_nested_bp", ["reader_construct"], .list ["flask.route"], ["module"]⟩,
    ⟨"flask.factory_bp_static_folder", ["reader_construct"], .list ["flask.route"], ["module"]⟩,
    ⟨"flask.factory_setup_after_registration", ["reader_construct"], .list ["flask.route"], ["module"]⟩,
    ⟨"flask.factory_add_url_rule_missing_view_func", ["reader_construct"], .list ["flask.route"], ["module"]⟩,
    ⟨"flask.factory_unadmitted_route_or_bp_arg", ["reader_construct"], .list ["flask.route"], ["module"]⟩,
    ⟨"flask.factory_helper_diamond_or_global", ["reader_construct"], .list ["flask.route"], ["module"]⟩,
    ⟨"flask.factory_external_call_unread", ["reader_construct"], .list ["flask.route"], ["module"]⟩,
    ⟨"flask.factory_extension_active", ["reader_construct"], .list ["flask.route"], ["module"]⟩,
    ⟨"flask.factory_extension_version_unpinned_or_unlisted", ["declaration"], .list ["flask.route"], ["module"]⟩,
    ⟨"flask.factory_external_call_conditions_not_of_type", ["input"], .list ["flask.route", "flask.factory_extension_condition"], ["input"]⟩]

/-- The operands that carry one of the four operand keys, each key as some text or none. -/
def operandKeys : List OperandKeys :=
  [⟨"flask.assumed_shape", "on", some "on_kind", none, none, none⟩]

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

end Assure.PythonFlaskIdentityRules
