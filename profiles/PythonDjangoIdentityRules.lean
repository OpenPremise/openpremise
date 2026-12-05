import profiles.RuleSetLookups
import profiles.RuleSetGaps
import grammar.OpsFold

/-! A profile group's rule set of the fourteenth operator as a term in the operator model's own types: the
print of tools/profile_rules_lean.py over the group's four files RULES.json, KINDS.maker.json,
KINDS.answers.json and WORDS.json, whose sha256 `source` holds. No line of this file is written by hand, and
it holds no theorem. What the term carries of the four files and what it leaves out is the program's own
text. -/

namespace Assure.PythonDjangoIdentityRules

open Assure.Vocab Assure.Ops Assure.RuleSet

/-- The four files this term is the print of, each with the sha256 of its bytes. -/
def source : List (String × String) :=
  [
    ("RULES.json", "f75beaa74746768cd0b152de88ac41894463c5182e8d9795087ff4c9ae105009"),
    ("KINDS.maker.json", "4f6a1f81db5d5b4d15344f76e42e33e1ea001225a618738639fd954afcd47a61"),
    ("KINDS.answers.json", "af1fb4f1332a9970c596f2f81d3161a8fb0c1687ca4414c495e8384709d95548"),
    ("WORDS.json", "bf5323e1bddc46137b93ae98b8d7a7a6fc32b2cda375b79436d6801d11b364a8")]

/-- RULES.json, row 0. -/
def rule0 : EachRule where
  row :=
    { rule_id := "dj_entry1", profile := "python-django", schema_version := 1, phase := .parseBinding, priority := 0,
      source_order := 0, input_kind := ["django.entry_guard"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "djangoa.entry1", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["django.entry_guard", "django.entry_guard"]
  relation := "django.entry_guard"
  order := .source
  keys := [⟨⟨"entry"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"s_settings_read"⟩, "gap", [], none⟩], .selection, some "settings_not_read"⟩,
    ⟨2, [⟨.literal, ⟨"s_named_by"⟩, "launcher", [], none⟩], .selection, some "settings_not_declared"⟩,
    ⟨3, [⟨.literal, ⟨"l_routes_read"⟩, "gap", [], none⟩], .selection, some "walk_not_read"⟩,
    ⟨4, [⟨.literal, ⟨"mw_read"⟩, "gap", [], none⟩], .selection, some "middleware_not_read"⟩,
    ⟨5, [⟨.literal, ⟨"mw_read"⟩, "unbound", [], none⟩], .selection, some "middleware_unbound"⟩,
    ⟨6, [⟨.literal, ⟨"decorators_read"⟩, "gap", [], none⟩], .selection, some "decorators_not_read"⟩,
    ⟨7, [⟨.literal, ⟨"decorators_read"⟩, "seed_and_store", [], none⟩], .selection, some "view_store_effect_not_read"⟩,
    ⟨8, [⟨.literal, ⟨"decorators_read"⟩, "name_used", [], none⟩], .selection, some "view_name_use_not_read"⟩,
    ⟨9, [⟨.literal, ⟨"decorators_read"⟩, "store_outside", [], none⟩], .selection, some "view_store_not_read"⟩,
    ⟨10, [⟨.literal, ⟨"decorators_read"⟩, "parts_used", [], none⟩], .selection, some "view_parts_use_not_read"⟩,
    ⟨11, [⟨.literal, ⟨"decorators_read"⟩, "handed_on", [], none⟩], .selection, some "view_handed_on"⟩,
    ⟨12, [⟨.cmp, ⟨"mw_not_stock"⟩, "1", [], some .ge⟩], .selection, some "middleware_not_stock"⟩,
    ⟨13, [⟨.literal, ⟨"s_settings_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"s_named_by"⟩, "declaration", [], none⟩, ⟨.literal, ⟨"l_routes_read"⟩, "complete", [], none⟩, ⟨.cmp, ⟨"l_entries"⟩, "1", [], some .ge⟩, ⟨.cmp, ⟨"l_unviewed"⟩, "0", [], some .le⟩, ⟨.cmp, ⟨"l_files_not_read"⟩, "0", [], some .le⟩, ⟨.cmp, ⟨"l_imports_not_modelled"⟩, "0", [], some .le⟩, ⟨.literal, ⟨"mw_read"⟩, "complete", [], none⟩, ⟨.cmp, ⟨"mw_not_stock"⟩, "0", [], some .le⟩, ⟨.literal, ⟨"s_session_engine_form"⟩, "default", [], none⟩, ⟨.literal, ⟨"s_backends_form"⟩, "default", [], none⟩, ⟨.cmp, ⟨"mw_signin"⟩, "1", [], some .ge⟩, ⟨.literal, ⟨"decorators_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"is_async"⟩, "false", [], none⟩, ⟨.literal, ⟨"verified_outer_denial"⟩, "true", [], none⟩], .selection, some "holds"⟩,
    ⟨14, [⟨.literal, ⟨"decorators_read"⟩, "complete", [], none⟩, ⟨.cmp, ⟨"decorators_uncredited"⟩, "1", [], some .ge⟩], .selection, some "decorator_not_credited"⟩,
    ⟨15, [⟨.literal, ⟨"s_settings_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"s_named_by"⟩, "declaration", [], none⟩, ⟨.literal, ⟨"l_routes_read"⟩, "complete", [], none⟩, ⟨.cmp, ⟨"l_entries"⟩, "1", [], some .ge⟩, ⟨.cmp, ⟨"l_not_plain"⟩, "0", [], some .le⟩, ⟨.cmp, ⟨"l_repeated"⟩, "0", [], some .le⟩, ⟨.cmp, ⟨"l_unviewed"⟩, "0", [], some .le⟩, ⟨.cmp, ⟨"l_files_not_read"⟩, "0", [], some .le⟩, ⟨.cmp, ⟨"l_imports_not_modelled"⟩, "0", [], some .le⟩, ⟨.literal, ⟨"mw_read"⟩, "complete", [], none⟩, ⟨.cmp, ⟨"mw_not_stock"⟩, "0", [], some .le⟩, ⟨.literal, ⟨"s_session_engine_form"⟩, "default", [], none⟩, ⟨.literal, ⟨"s_backends_form"⟩, "default", [], none⟩, ⟨.cmp, ⟨"mw_signin"⟩, "1", [], some .ge⟩, ⟨.literal, ⟨"decorators_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"is_async"⟩, "false", [], none⟩, ⟨.cmp, ⟨"decorators"⟩, "1", [], some .ge⟩, ⟨.cmp, ⟨"signin_decorators"⟩, "1", [], some .ge⟩, ⟨.cmp, ⟨"signin_decorators"⟩, "1", [], some .le⟩, ⟨.cmp, ⟨"decorators_uncredited"⟩, "0", [], some .le⟩], .selection, some "holds"⟩,
    ⟨16, [⟨.literal, ⟨"s_settings_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"s_named_by"⟩, "declaration", [], none⟩, ⟨.literal, ⟨"l_routes_read"⟩, "complete", [], none⟩, ⟨.cmp, ⟨"l_entries"⟩, "1", [], some .ge⟩, ⟨.cmp, ⟨"l_not_plain"⟩, "0", [], some .le⟩, ⟨.cmp, ⟨"l_repeated"⟩, "0", [], some .le⟩, ⟨.cmp, ⟨"l_unviewed"⟩, "0", [], some .le⟩, ⟨.cmp, ⟨"l_files_not_read"⟩, "0", [], some .le⟩, ⟨.cmp, ⟨"l_imports_not_modelled"⟩, "0", [], some .le⟩, ⟨.literal, ⟨"mw_read"⟩, "complete", [], none⟩, ⟨.cmp, ⟨"mw_not_stock"⟩, "0", [], some .le⟩, ⟨.literal, ⟨"s_session_engine_form"⟩, "default", [], none⟩, ⟨.literal, ⟨"s_backends_form"⟩, "default", [], none⟩, ⟨.cmp, ⟨"mw_signin"⟩, "1", [], some .ge⟩, ⟨.literal, ⟨"decorators_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"is_async"⟩, "false", [], none⟩, ⟨.cmp, ⟨"signin_decorators"⟩, "0", [], some .le⟩, ⟨.cmp, ⟨"decorators_uncredited"⟩, "0", [], some .le⟩, ⟨.literal, ⟨"ib_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"ib_first"⟩, "not_is_authenticated", [], none⟩, ⟨.literal, ⟨"ib_request"⟩, "true", [], none⟩, ⟨.literal, ⟨"ib_orelse"⟩, "false", [], none⟩, ⟨.literal, ⟨"ib_answer"⟩, "true", [], none⟩, ⟨.cmp, ⟨"ib_unlisted"⟩, "0", [], some .le⟩], .selection, some "holds"⟩,
    ⟨17, [⟨.literal, ⟨"s_settings_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"s_named_by"⟩, "declaration", [], none⟩, ⟨.literal, ⟨"l_routes_read"⟩, "complete", [], none⟩, ⟨.cmp, ⟨"l_entries"⟩, "1", [], some .ge⟩, ⟨.cmp, ⟨"l_not_plain"⟩, "0", [], some .le⟩, ⟨.cmp, ⟨"l_repeated"⟩, "0", [], some .le⟩, ⟨.cmp, ⟨"l_unviewed"⟩, "0", [], some .le⟩, ⟨.cmp, ⟨"l_files_not_read"⟩, "0", [], some .le⟩, ⟨.cmp, ⟨"l_imports_not_modelled"⟩, "0", [], some .le⟩, ⟨.literal, ⟨"mw_read"⟩, "complete", [], none⟩, ⟨.cmp, ⟨"mw_not_stock"⟩, "0", [], some .le⟩, ⟨.literal, ⟨"s_session_engine_form"⟩, "default", [], none⟩, ⟨.literal, ⟨"s_backends_form"⟩, "default", [], none⟩, ⟨.cmp, ⟨"mw_signin"⟩, "1", [], some .ge⟩, ⟨.literal, ⟨"decorators_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"is_async"⟩, "false", [], none⟩, ⟨.cmp, ⟨"signin_decorators"⟩, "0", [], some .le⟩, ⟨.cmp, ⟨"decorators_uncredited"⟩, "0", [], some .le⟩, ⟨.literal, ⟨"ib_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"ib_first"⟩, "is_anonymous", [], none⟩, ⟨.literal, ⟨"ib_request"⟩, "true", [], none⟩, ⟨.literal, ⟨"ib_orelse"⟩, "false", [], none⟩, ⟨.literal, ⟨"ib_answer"⟩, "true", [], none⟩, ⟨.cmp, ⟨"ib_unlisted"⟩, "0", [], some .le⟩], .selection, some "holds"⟩,
    ⟨18, [⟨.literal, ⟨"s_settings_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"s_named_by"⟩, "declaration", [], none⟩, ⟨.literal, ⟨"l_routes_read"⟩, "complete", [], none⟩, ⟨.cmp, ⟨"l_entries"⟩, "1", [], some .ge⟩, ⟨.cmp, ⟨"l_not_plain"⟩, "0", [], some .le⟩, ⟨.cmp, ⟨"l_repeated"⟩, "0", [], some .le⟩, ⟨.cmp, ⟨"l_unviewed"⟩, "0", [], some .le⟩, ⟨.cmp, ⟨"l_files_not_read"⟩, "0", [], some .le⟩, ⟨.cmp, ⟨"l_imports_not_modelled"⟩, "0", [], some .le⟩, ⟨.literal, ⟨"mw_read"⟩, "complete", [], none⟩, ⟨.cmp, ⟨"mw_not_stock"⟩, "0", [], some .le⟩, ⟨.literal, ⟨"s_session_engine_form"⟩, "default", [], none⟩, ⟨.literal, ⟨"s_backends_form"⟩, "default", [], none⟩, ⟨.cmp, ⟨"mw_signin"⟩, "1", [], some .ge⟩, ⟨.literal, ⟨"decorators_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"is_async"⟩, "false", [], none⟩, ⟨.cmp, ⟨"signin_decorators"⟩, "0", [], some .le⟩, ⟨.cmp, ⟨"decorators_uncredited"⟩, "0", [], some .le⟩, ⟨.literal, ⟨"ib_read"⟩, "default_not_read", [], none⟩, ⟨.literal, ⟨"ib_first"⟩, "not_is_authenticated", [], none⟩, ⟨.literal, ⟨"ib_request"⟩, "true", [], none⟩, ⟨.literal, ⟨"ib_orelse"⟩, "false", [], none⟩, ⟨.literal, ⟨"ib_answer"⟩, "true", [], none⟩, ⟨.cmp, ⟨"ib_unlisted"⟩, "0", [], some .le⟩], .selection, some "view_parameter_default_not_read"⟩,
    ⟨19, [⟨.literal, ⟨"s_settings_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"s_named_by"⟩, "declaration", [], none⟩, ⟨.literal, ⟨"l_routes_read"⟩, "complete", [], none⟩, ⟨.cmp, ⟨"l_entries"⟩, "1", [], some .ge⟩, ⟨.cmp, ⟨"l_not_plain"⟩, "0", [], some .le⟩, ⟨.cmp, ⟨"l_repeated"⟩, "0", [], some .le⟩, ⟨.cmp, ⟨"l_unviewed"⟩, "0", [], some .le⟩, ⟨.cmp, ⟨"l_files_not_read"⟩, "0", [], some .le⟩, ⟨.cmp, ⟨"l_imports_not_modelled"⟩, "0", [], some .le⟩, ⟨.literal, ⟨"mw_read"⟩, "complete", [], none⟩, ⟨.cmp, ⟨"mw_not_stock"⟩, "0", [], some .le⟩, ⟨.literal, ⟨"s_session_engine_form"⟩, "default", [], none⟩, ⟨.literal, ⟨"s_backends_form"⟩, "default", [], none⟩, ⟨.cmp, ⟨"mw_signin"⟩, "1", [], some .ge⟩, ⟨.literal, ⟨"decorators_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"is_async"⟩, "false", [], none⟩, ⟨.cmp, ⟨"signin_decorators"⟩, "0", [], some .le⟩, ⟨.cmp, ⟨"decorators_uncredited"⟩, "0", [], some .le⟩, ⟨.literal, ⟨"ib_read"⟩, "default_not_read", [], none⟩, ⟨.literal, ⟨"ib_first"⟩, "is_anonymous", [], none⟩, ⟨.literal, ⟨"ib_request"⟩, "true", [], none⟩, ⟨.literal, ⟨"ib_orelse"⟩, "false", [], none⟩, ⟨.literal, ⟨"ib_answer"⟩, "true", [], none⟩, ⟨.cmp, ⟨"ib_unlisted"⟩, "0", [], some .le⟩], .selection, some "view_parameter_default_not_read"⟩,
    ⟨20, [⟨.literal, ⟨"s_settings_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"s_named_by"⟩, "declaration", [], none⟩, ⟨.literal, ⟨"l_routes_read"⟩, "complete", [], none⟩, ⟨.cmp, ⟨"l_entries"⟩, "1", [], some .ge⟩, ⟨.cmp, ⟨"l_not_plain"⟩, "0", [], some .le⟩, ⟨.cmp, ⟨"l_repeated"⟩, "0", [], some .le⟩, ⟨.cmp, ⟨"l_unviewed"⟩, "0", [], some .le⟩, ⟨.cmp, ⟨"l_files_not_read"⟩, "0", [], some .le⟩, ⟨.cmp, ⟨"l_imports_not_modelled"⟩, "0", [], some .le⟩, ⟨.literal, ⟨"mw_read"⟩, "complete", [], none⟩, ⟨.cmp, ⟨"mw_not_stock"⟩, "0", [], some .le⟩, ⟨.cmp, ⟨"public_listed"⟩, "0", [], some .le⟩, ⟨.cmp, ⟨"excluded_listed"⟩, "0", [], some .le⟩, ⟨.literal, ⟨"decorators_read"⟩, "complete", [], none⟩, ⟨.cmp, ⟨"decorators"⟩, "0", [], some .le⟩, ⟨.literal, ⟨"is_async"⟩, "false", [], none⟩, ⟨.cmp, ⟨"params"⟩, "1", [], some .ge⟩, ⟨.cmp, ⟨"params"⟩, "1", [], some .le⟩, ⟨.literal, ⟨"body_plain"⟩, "true", [], none⟩, ⟨.cmp, ⟨"mw_template"⟩, "0", [], some .le⟩], .selection, some "middleware_not_template"⟩,
    ⟨21, [⟨.literal, ⟨"s_settings_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"s_named_by"⟩, "declaration", [], none⟩, ⟨.literal, ⟨"l_routes_read"⟩, "complete", [], none⟩, ⟨.cmp, ⟨"l_entries"⟩, "1", [], some .ge⟩, ⟨.cmp, ⟨"l_not_plain"⟩, "0", [], some .le⟩, ⟨.cmp, ⟨"l_repeated"⟩, "0", [], some .le⟩, ⟨.cmp, ⟨"l_unviewed"⟩, "0", [], some .le⟩, ⟨.cmp, ⟨"l_files_not_read"⟩, "0", [], some .le⟩, ⟨.cmp, ⟨"l_imports_not_modelled"⟩, "0", [], some .le⟩, ⟨.literal, ⟨"mw_read"⟩, "complete", [], none⟩, ⟨.cmp, ⟨"mw_not_stock"⟩, "0", [], some .le⟩, ⟨.cmp, ⟨"public_listed"⟩, "0", [], some .le⟩, ⟨.cmp, ⟨"excluded_listed"⟩, "0", [], some .le⟩, ⟨.literal, ⟨"decorators_read"⟩, "complete", [], none⟩, ⟨.cmp, ⟨"decorators"⟩, "0", [], some .le⟩, ⟨.literal, ⟨"is_async"⟩, "false", [], none⟩, ⟨.cmp, ⟨"params"⟩, "1", [], some .ge⟩, ⟨.cmp, ⟨"params"⟩, "1", [], some .le⟩, ⟨.literal, ⟨"body_raises"⟩, "true", [], none⟩, ⟨.cmp, ⟨"mw_template"⟩, "0", [], some .le⟩], .selection, some "middleware_not_template"⟩,
    ⟨22, [⟨.literal, ⟨"s_settings_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"s_named_by"⟩, "declaration", [], none⟩, ⟨.literal, ⟨"l_routes_read"⟩, "complete", [], none⟩, ⟨.cmp, ⟨"l_entries"⟩, "1", [], some .ge⟩, ⟨.cmp, ⟨"l_not_plain"⟩, "0", [], some .le⟩, ⟨.cmp, ⟨"l_repeated"⟩, "0", [], some .le⟩, ⟨.cmp, ⟨"l_unviewed"⟩, "0", [], some .le⟩, ⟨.cmp, ⟨"l_files_not_read"⟩, "0", [], some .le⟩, ⟨.cmp, ⟨"l_imports_not_modelled"⟩, "0", [], some .le⟩, ⟨.literal, ⟨"mw_read"⟩, "complete", [], none⟩, ⟨.cmp, ⟨"mw_not_stock"⟩, "0", [], some .le⟩, ⟨.cmp, ⟨"public_listed"⟩, "0", [], some .le⟩, ⟨.cmp, ⟨"excluded_listed"⟩, "0", [], some .le⟩, ⟨.literal, ⟨"decorators_read"⟩, "complete", [], none⟩, ⟨.cmp, ⟨"decorators"⟩, "0", [], some .le⟩, ⟨.literal, ⟨"is_async"⟩, "false", [], none⟩, ⟨.cmp, ⟨"params"⟩, "1", [], some .ge⟩, ⟨.cmp, ⟨"params"⟩, "1", [], some .le⟩, ⟨.literal, ⟨"body_plain"⟩, "true", [], none⟩, ⟨.cmp, ⟨"mw_template"⟩, "1", [], some .ge⟩], .selection, some "fails"⟩,
    ⟨23, [⟨.literal, ⟨"s_settings_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"s_named_by"⟩, "declaration", [], none⟩, ⟨.literal, ⟨"l_routes_read"⟩, "complete", [], none⟩, ⟨.cmp, ⟨"l_entries"⟩, "1", [], some .ge⟩, ⟨.cmp, ⟨"l_not_plain"⟩, "0", [], some .le⟩, ⟨.cmp, ⟨"l_repeated"⟩, "0", [], some .le⟩, ⟨.cmp, ⟨"l_unviewed"⟩, "0", [], some .le⟩, ⟨.cmp, ⟨"l_files_not_read"⟩, "0", [], some .le⟩, ⟨.cmp, ⟨"l_imports_not_modelled"⟩, "0", [], some .le⟩, ⟨.literal, ⟨"mw_read"⟩, "complete", [], none⟩, ⟨.cmp, ⟨"mw_not_stock"⟩, "0", [], some .le⟩, ⟨.cmp, ⟨"public_listed"⟩, "0", [], some .le⟩, ⟨.cmp, ⟨"excluded_listed"⟩, "0", [], some .le⟩, ⟨.literal, ⟨"decorators_read"⟩, "complete", [], none⟩, ⟨.cmp, ⟨"decorators"⟩, "0", [], some .le⟩, ⟨.literal, ⟨"is_async"⟩, "false", [], none⟩, ⟨.cmp, ⟨"params"⟩, "1", [], some .ge⟩, ⟨.cmp, ⟨"params"⟩, "1", [], some .le⟩, ⟨.literal, ⟨"body_raises"⟩, "true", [], none⟩, ⟨.cmp, ⟨"mw_template"⟩, "1", [], some .ge⟩], .selection, some "fails"⟩,
    ⟨24, [⟨.literal, ⟨"s_session_engine_form"⟩, "off_default", [], none⟩], .selection, some "session_engine_not_default"⟩,
    ⟨25, [⟨.literal, ⟨"s_session_engine_form"⟩, "unread", [], none⟩], .selection, some "session_engine_not_default"⟩,
    ⟨26, [⟨.literal, ⟨"s_backends_form"⟩, "off_default", [], none⟩], .selection, some "signin_backends_not_default"⟩,
    ⟨27, [⟨.literal, ⟨"s_backends_form"⟩, "unread", [], none⟩], .selection, some "signin_backends_not_default"⟩,
    ⟨28, [⟨.cmp, ⟨"mw_signin"⟩, "0", [], some .le⟩, ⟨.literal, ⟨"mw_read"⟩, "complete", [], none⟩], .selection, some "signin_middleware_absent"⟩,
    ⟨29, [], .selection, some "outside_form"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "entry"⟩]⟩
  expects := []
  cap := 4096

/-- RULES.json, row 1. -/
def rule1 : EachRule where
  row :=
    { rule_id := "dj_listing1", profile := "python-django", schema_version := 1, phase := .parseBinding,
      priority := 0, source_order := 1, input_kind := ["django.listing_state"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "djangoa.listing1", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["django.listing_state", "django.listing_state"]
  relation := "django.listing_state"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"routes_read"⟩, "gap", [], none⟩], .selection, some "walk_not_read"⟩,
    ⟨2, [⟨.cmp, ⟨"files_not_read"⟩, "1", [], some .ge⟩], .selection, some "file_not_read"⟩,
    ⟨3, [⟨.cmp, ⟨"imports_not_modelled"⟩, "1", [], some .ge⟩], .selection, some "import_not_modelled"⟩,
    ⟨4, [⟨.cmp, ⟨"entries"⟩, "0", [], some .le⟩], .selection, some "no_entry"⟩,
    ⟨5, [], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "listing"⟩]⟩
  expects := []
  cap := 4096

/-- RULES.json, row 2. -/
def rule2 : EachRule where
  row :=
    { rule_id := "dj_entry1_part", profile := "python-django", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 2, input_kind := ["djangoa.entry1"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "djangoa.fold_part", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["djangoa.entry1", "djangoa.entry1"]
  relation := "djangoa.entry1"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "settings_not_read", [], none⟩], .selection, some "settings_not_read"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "settings_not_declared", [], none⟩], .selection, some "settings_not_declared"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "walk_not_read", [], none⟩], .selection, some "walk_not_read"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "middleware_not_read", [], none⟩], .selection, some "middleware_not_read"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "middleware_unbound", [], none⟩], .selection, some "middleware_unbound"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "middleware_not_stock", [], none⟩], .selection, some "middleware_not_stock"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "middleware_not_template", [], none⟩], .selection, some "middleware_not_template"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "decorator_not_credited", [], none⟩], .selection, some "decorator_not_credited"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "signin_middleware_absent", [], none⟩], .selection, some "signin_middleware_absent"⟩,
    ⟨11, [⟨.literal, ⟨"word"⟩, "decorators_not_read", [], none⟩], .selection, some "decorators_not_read"⟩,
    ⟨12, [⟨.literal, ⟨"word"⟩, "session_engine_not_default", [], none⟩], .selection, some "session_engine_not_default"⟩,
    ⟨13, [⟨.literal, ⟨"word"⟩, "signin_backends_not_default", [], none⟩], .selection, some "signin_backends_not_default"⟩,
    ⟨14, [⟨.literal, ⟨"word"⟩, "file_not_read", [], none⟩], .selection, some "file_not_read"⟩,
    ⟨15, [⟨.literal, ⟨"word"⟩, "import_not_modelled", [], none⟩], .selection, some "import_not_modelled"⟩,
    ⟨16, [⟨.literal, ⟨"word"⟩, "no_entry", [], none⟩], .selection, some "no_entry"⟩,
    ⟨17, [⟨.literal, ⟨"word"⟩, "view_parameter_default_not_read", [], none⟩], .selection, some "view_parameter_default_not_read"⟩,
    ⟨18, [⟨.literal, ⟨"word"⟩, "view_name_use_not_read", [], none⟩], .selection, some "view_name_use_not_read"⟩,
    ⟨19, [⟨.literal, ⟨"word"⟩, "view_store_effect_not_read", [], none⟩], .selection, some "view_store_effect_not_read"⟩,
    ⟨20, [⟨.literal, ⟨"word"⟩, "view_store_not_read", [], none⟩], .selection, some "view_store_not_read"⟩,
    ⟨21, [⟨.literal, ⟨"word"⟩, "view_parts_use_not_read", [], none⟩], .selection, some "view_parts_use_not_read"⟩,
    ⟨22, [⟨.literal, ⟨"word"⟩, "view_handed_on", [], none⟩], .selection, some "view_handed_on"⟩,
    ⟨23, [⟨.literal, ⟨"word"⟩, "outside_form", [], none⟩], .selection, some "outside_form"⟩,
    ⟨24, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨25, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"for"⟩, none, some "IDENT-1"⟩, ⟨⟨"part"⟩, none, some "entries"⟩]⟩
  expects := [⟨"dj_entry1", [("area", "entry")]⟩]
  cap := 4096

/-- RULES.json, row 3. -/
def rule3 : EachRule where
  row :=
    { rule_id := "dj_listing1_part", profile := "python-django", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 3, input_kind := ["djangoa.listing1"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "djangoa.fold_part", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["djangoa.listing1", "djangoa.listing1"]
  relation := "djangoa.listing1"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "settings_not_read", [], none⟩], .selection, some "settings_not_read"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "settings_not_declared", [], none⟩], .selection, some "settings_not_declared"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "walk_not_read", [], none⟩], .selection, some "walk_not_read"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "middleware_not_read", [], none⟩], .selection, some "middleware_not_read"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "middleware_unbound", [], none⟩], .selection, some "middleware_unbound"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "middleware_not_stock", [], none⟩], .selection, some "middleware_not_stock"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "middleware_not_template", [], none⟩], .selection, some "middleware_not_template"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "decorator_not_credited", [], none⟩], .selection, some "decorator_not_credited"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "signin_middleware_absent", [], none⟩], .selection, some "signin_middleware_absent"⟩,
    ⟨11, [⟨.literal, ⟨"word"⟩, "decorators_not_read", [], none⟩], .selection, some "decorators_not_read"⟩,
    ⟨12, [⟨.literal, ⟨"word"⟩, "session_engine_not_default", [], none⟩], .selection, some "session_engine_not_default"⟩,
    ⟨13, [⟨.literal, ⟨"word"⟩, "signin_backends_not_default", [], none⟩], .selection, some "signin_backends_not_default"⟩,
    ⟨14, [⟨.literal, ⟨"word"⟩, "file_not_read", [], none⟩], .selection, some "file_not_read"⟩,
    ⟨15, [⟨.literal, ⟨"word"⟩, "import_not_modelled", [], none⟩], .selection, some "import_not_modelled"⟩,
    ⟨16, [⟨.literal, ⟨"word"⟩, "no_entry", [], none⟩], .selection, some "no_entry"⟩,
    ⟨17, [⟨.literal, ⟨"word"⟩, "view_parameter_default_not_read", [], none⟩], .selection, some "view_parameter_default_not_read"⟩,
    ⟨18, [⟨.literal, ⟨"word"⟩, "view_name_use_not_read", [], none⟩], .selection, some "view_name_use_not_read"⟩,
    ⟨19, [⟨.literal, ⟨"word"⟩, "view_store_effect_not_read", [], none⟩], .selection, some "view_store_effect_not_read"⟩,
    ⟨20, [⟨.literal, ⟨"word"⟩, "view_store_not_read", [], none⟩], .selection, some "view_store_not_read"⟩,
    ⟨21, [⟨.literal, ⟨"word"⟩, "view_parts_use_not_read", [], none⟩], .selection, some "view_parts_use_not_read"⟩,
    ⟨22, [⟨.literal, ⟨"word"⟩, "view_handed_on", [], none⟩], .selection, some "view_handed_on"⟩,
    ⟨23, [⟨.literal, ⟨"word"⟩, "outside_form", [], none⟩], .selection, some "outside_form"⟩,
    ⟨24, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨25, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"for"⟩, none, some "IDENT-1"⟩, ⟨⟨"part"⟩, none, some "listing"⟩]⟩
  expects := [⟨"dj_listing1", [("area", "listing")]⟩]
  cap := 4096

/-- RULES.json, row 4. -/
def rule4 : EachRule where
  row :=
    { rule_id := "dj_guard1_obligation", profile := "python-django", schema_version := 1, phase := .parseBinding,
      priority := 2, source_order := 4, input_kind := ["djangoa.fold_part"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "djangoa.obligation", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["djangoa.fold_part", "djangoa.fold_part"]
  relation := "djangoa.fold_part"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "settings_not_read", [], none⟩], .selection, some "settings_not_read"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "settings_not_declared", [], none⟩], .selection, some "settings_not_declared"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "walk_not_read", [], none⟩], .selection, some "walk_not_read"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "middleware_not_read", [], none⟩], .selection, some "middleware_not_read"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "middleware_unbound", [], none⟩], .selection, some "middleware_unbound"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "middleware_not_stock", [], none⟩], .selection, some "middleware_not_stock"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "middleware_not_template", [], none⟩], .selection, some "middleware_not_template"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "decorator_not_credited", [], none⟩], .selection, some "decorator_not_credited"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "signin_middleware_absent", [], none⟩], .selection, some "signin_middleware_absent"⟩,
    ⟨11, [⟨.literal, ⟨"word"⟩, "decorators_not_read", [], none⟩], .selection, some "decorators_not_read"⟩,
    ⟨12, [⟨.literal, ⟨"word"⟩, "session_engine_not_default", [], none⟩], .selection, some "session_engine_not_default"⟩,
    ⟨13, [⟨.literal, ⟨"word"⟩, "signin_backends_not_default", [], none⟩], .selection, some "signin_backends_not_default"⟩,
    ⟨14, [⟨.literal, ⟨"word"⟩, "file_not_read", [], none⟩], .selection, some "file_not_read"⟩,
    ⟨15, [⟨.literal, ⟨"word"⟩, "import_not_modelled", [], none⟩], .selection, some "import_not_modelled"⟩,
    ⟨16, [⟨.literal, ⟨"word"⟩, "no_entry", [], none⟩], .selection, some "no_entry"⟩,
    ⟨17, [⟨.literal, ⟨"word"⟩, "view_parameter_default_not_read", [], none⟩], .selection, some "view_parameter_default_not_read"⟩,
    ⟨18, [⟨.literal, ⟨"word"⟩, "view_name_use_not_read", [], none⟩], .selection, some "view_name_use_not_read"⟩,
    ⟨19, [⟨.literal, ⟨"word"⟩, "view_store_effect_not_read", [], none⟩], .selection, some "view_store_effect_not_read"⟩,
    ⟨20, [⟨.literal, ⟨"word"⟩, "view_store_not_read", [], none⟩], .selection, some "view_store_not_read"⟩,
    ⟨21, [⟨.literal, ⟨"word"⟩, "view_parts_use_not_read", [], none⟩], .selection, some "view_parts_use_not_read"⟩,
    ⟨22, [⟨.literal, ⟨"word"⟩, "view_handed_on", [], none⟩], .selection, some "view_handed_on"⟩,
    ⟨23, [⟨.literal, ⟨"word"⟩, "outside_form", [], none⟩], .selection, some "outside_form"⟩,
    ⟨24, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨25, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "IDENT-1"⟩]⟩
  expects := [
    ⟨"dj_entry1_part", [("for", "IDENT-1"), ("part", "entries")]⟩,
    ⟨"dj_listing1_part", [("for", "IDENT-1"), ("part", "listing")]⟩]
  cap := 4096

/-- RULES.json, row 5. -/
def rule5 : EachRule where
  row :=
    { rule_id := "dj_key8_obligation", profile := "python-django", schema_version := 1, phase := .parseBinding,
      priority := 2, source_order := 5, input_kind := ["django.key_form"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "djangoa.obligation", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["django.key_form", "django.key_form"]
  relation := "django.key_form"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"key_issuer"⟩, "none", [], none⟩], .selection, some "no_case"⟩,
    ⟨2, [⟨.literal, ⟨"key_form"⟩, "literal", [], none⟩], .selection, some "fails"⟩,
    ⟨3, [⟨.literal, ⟨"key_form"⟩, "literal_default", [], none⟩], .selection, some "fails"⟩,
    ⟨4, [⟨.literal, ⟨"fallbacks_form"⟩, "literal", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"key_form"⟩, "unread_module", [], none⟩], .selection, some "import_not_modelled"⟩,
    ⟨6, [⟨.literal, ⟨"key_issuer"⟩, "candidate", [], none⟩], .selection, some "outside_form"⟩,
    ⟨7, [⟨.literal, ⟨"key_issuer"⟩, "unread", [], none⟩], .selection, some "settings_not_read"⟩,
    ⟨8, [⟨.literal, ⟨"key_form"⟩, "not_read", [], none⟩], .selection, some "settings_not_read"⟩,
    ⟨9, [⟨.literal, ⟨"key_form"⟩, "environment", [], none⟩, ⟨.literal, ⟨"fallbacks_form"⟩, "unbound", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"key_form"⟩, "environment", [], none⟩, ⟨.literal, ⟨"fallbacks_form"⟩, "empty", [], none⟩], .selection, some "holds"⟩,
    ⟨11, [⟨.literal, ⟨"key_form"⟩, "assumed_environment", [], none⟩, ⟨.literal, ⟨"fallbacks_form"⟩, "empty", [], none⟩], .selection, some "holds"⟩,
    ⟨12, [], .selection, some "outside_form"⟩]⟩
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "IDENT-8"⟩]⟩
  expects := []
  cap := 4096

/-- RULES.json: the rows in the file's order. -/
def rules : List EachRule :=
  [rule0, rule1, rule2, rule3, rule4, rule5]

/-- KINDS.maker.json's kinds. -/
def makerKinds : List KindDecl :=
  [
    ⟨"django.assumed_shape", [⟨"shape", .string, false, none, .identity, none, none⟩, ⟨"path", .string, false, none, .identity, none, none⟩, ⟨"line", .integer, false, none, .identity, none, none⟩, ⟨"on_kind", .kind, false, none, .value, none, none⟩, ⟨"on", .reference, false, none, .identity, none, none⟩], none⟩,
    ⟨"django.decl_settings_module", [⟨"pointer", .string, false, none, .identity, none, none⟩, ⟨"module", .string, false, none, .value, none, none⟩], none⟩,
    ⟨"django.launcher_default", [⟨"path", .string, false, none, .identity, none, none⟩, ⟨"line", .integer, false, none, .identity, none, none⟩, ⟨"col", .integer, false, none, .identity, none, none⟩, ⟨"end_line", .integer, false, none, .value, none, none⟩, ⟨"end_col", .integer, false, none, .value, none, none⟩, ⟨"launcher", .string, false, some ["manage", "wsgi", "asgi"], .value, none, none⟩, ⟨"module_level", .boolean, false, none, .value, none, none⟩, ⟨"value_str", .string, true, none, .value, none, none⟩], none⟩,
    ⟨"django.settings_binding", [⟨"settings_module", .string, false, none, .identity, none, none⟩, ⟨"name", .string, false, none, .identity, none, none⟩, ⟨"path", .string, false, none, .value, none, none⟩, ⟨"line", .integer, true, none, .value, none, none⟩, ⟨"col", .integer, true, none, .value, none, none⟩, ⟨"end_line", .integer, true, none, .value, none, none⟩, ⟨"end_col", .integer, true, none, .value, none, none⟩, ⟨"form", .string, false, some ["str", "int", "bool", "none", "list", "tuple", "dict"], .value, none, none⟩, ⟨"value_str", .string, true, none, .value, none, none⟩, ⟨"value_int", .integer, true, none, .value, none, none⟩, ⟨"value_bool", .boolean, true, none, .value, none, none⟩, ⟨"items", .integer, true, none, .value, none, none⟩], none⟩,
    ⟨"django.settings_item", [⟨"settings_module", .string, false, none, .identity, none, none⟩, ⟨"name", .string, false, none, .identity, none, none⟩, ⟨"index", .integer, false, none, .identity, none, none⟩, ⟨"binding", .string, false, none, .value, none, some "django.settings_binding"⟩, ⟨"key_str", .string, true, none, .value, none, none⟩, ⟨"value_str", .string, true, none, .value, none, none⟩, ⟨"value_form", .string, false, some ["str", "int", "bool", "none", "list", "tuple", "dict"], .value, none, none⟩], none⟩,
    ⟨"django.urlconf_list", [⟨"module", .string, false, none, .identity, none, none⟩, ⟨"path", .string, false, none, .value, none, none⟩, ⟨"line", .integer, true, none, .value, none, none⟩, ⟨"col", .integer, true, none, .value, none, none⟩, ⟨"end_line", .integer, true, none, .value, none, none⟩, ⟨"end_col", .integer, true, none, .value, none, none⟩, ⟨"form", .string, false, some ["literal_list"], .value, none, none⟩, ⟨"entries", .integer, false, none, .value, none, none⟩], none⟩,
    ⟨"django.url_entry", [⟨"module", .string, false, none, .identity, none, none⟩, ⟨"index", .integer, false, none, .identity, none, none⟩, ⟨"urlconf", .string, false, none, .value, none, some "django.urlconf_list"⟩, ⟨"path", .string, false, none, .value, none, none⟩, ⟨"line", .integer, true, none, .value, none, none⟩, ⟨"col", .integer, true, none, .value, none, none⟩, ⟨"end_line", .integer, true, none, .value, none, none⟩, ⟨"end_col", .integer, true, none, .value, none, none⟩, ⟨"constructor", .string, false, some ["path", "re_path"], .value, none, none⟩, ⟨"route_value", .string, false, none, .value, none, none⟩, ⟨"route_form", .string, false, some ["route", "regex"], .value, none, none⟩, ⟨"target", .string, false, some ["include", "view"], .value, none, none⟩], none⟩,
    ⟨"django.include_edge", [⟨"module", .string, false, none, .identity, none, none⟩, ⟨"index", .integer, false, none, .identity, none, none⟩, ⟨"entry", .string, false, none, .value, none, some "django.url_entry"⟩, ⟨"child", .string, false, some ["module"], .value, none, none⟩, ⟨"child_module", .string, false, none, .value, none, none⟩], none⟩,
    ⟨"django.view_ref", [⟨"module", .string, false, none, .identity, none, none⟩, ⟨"index", .integer, false, none, .identity, none, none⟩, ⟨"entry", .string, false, none, .value, none, some "django.url_entry"⟩, ⟨"view_kind", .string, false, some ["function_def", "class_def"], .value, none, none⟩, ⟨"definition", .string, false, none, .value, none, some "syn.definition"⟩, ⟨"qualified", .string, false, none, .value, none, none⟩, ⟨"def_path", .string, false, none, .value, none, none⟩, ⟨"def_line", .integer, true, none, .value, none, none⟩, ⟨"is_async", .boolean, true, none, .value, none, none⟩], none⟩,
    ⟨"django.path_component", [⟨"module", .string, false, none, .identity, none, none⟩, ⟨"index", .integer, false, none, .identity, none, none⟩, ⟨"layer", .string, false, some ["middleware", "decorator"], .identity, none, none⟩, ⟨"position", .integer, false, none, .identity, none, none⟩, ⟨"view", .string, false, none, .value, none, some "django.view_ref"⟩, ⟨"settings_module", .string, true, none, .value, none, none⟩, ⟨"qualified", .string, false, none, .value, none, none⟩, ⟨"origin", .string, false, some ["library", "repository"], .value, none, none⟩, ⟨"site_args", .string, false, some ["bare", "keywords", "other"], .value, none, none⟩, ⟨"path", .string, false, none, .value, none, none⟩, ⟨"line", .integer, true, none, .value, none, none⟩, ⟨"col", .integer, true, none, .value, none, none⟩, ⟨"end_line", .integer, true, none, .value, none, none⟩, ⟨"end_col", .integer, true, none, .value, none, none⟩], none⟩,
    ⟨"django.settings_state", [⟨"doc", .string, false, some ["settings"], .identity, none, none⟩, ⟨"settings_read", .string, false, some ["complete", "gap"], .value, none, none⟩, ⟨"settings_module", .string, true, none, .value, none, none⟩, ⟨"named_by", .string, true, some ["declaration", "launcher"], .value, none, none⟩, ⟨"release", .string, true, none, .value, none, none⟩, ⟨"secret_key_bound", .boolean, false, none, .value, none, none⟩, ⟨"mw", .integer, true, none, .value, none, none⟩, ⟨"mw0", .string, true, none, .value, none, none⟩, ⟨"mw1", .string, true, none, .value, none, none⟩, ⟨"session_engine", .string, true, none, .value, none, none⟩, ⟨"apps", .integer, true, none, .value, none, none⟩, ⟨"app0", .string, true, none, .value, none, none⟩, ⟨"app1", .string, true, none, .value, none, none⟩, ⟨"app2", .string, true, none, .value, none, none⟩, ⟨"login_url_slash", .boolean, true, none, .value, none, none⟩, ⟨"allowed_hosts", .integer, true, none, .value, none, none⟩, ⟨"allowed_host_plain", .boolean, true, none, .value, none, none⟩, ⟨"others_off_default", .integer, true, none, .value, none, none⟩, ⟨"session_engine_form", .string, true, some ["default", "off_default", "unread"], .value, none, none⟩, ⟨"backends_form", .string, true, some ["default", "off_default", "unread"], .value, none, none⟩], none⟩,
    ⟨"django.key_form", [⟨"doc", .string, false, some ["key"], .identity, none, none⟩, ⟨"key_form", .string, false, some ["not_read", "literal", "literal_default", "environment", "assumed_environment", "unread_module", "unread", "unbound"], .value, none, none⟩, ⟨"fallbacks_form", .string, false, some ["not_read", "unbound", "empty", "literal", "unread"], .value, none, none⟩, ⟨"key_issuer", .string, false, some ["auth_app", "signing", "none", "unread", "candidate"], .value, none, none⟩, ⟨"path", .string, true, none, .value, none, none⟩, ⟨"line", .integer, true, none, .value, none, none⟩, ⟨"col", .integer, true, none, .value, none, none⟩, ⟨"end_line", .integer, true, none, .value, none, none⟩, ⟨"end_col", .integer, true, none, .value, none, none⟩, ⟨"fallbacks_path", .string, true, none, .value, none, none⟩, ⟨"fallbacks_line", .integer, true, none, .value, none, none⟩, ⟨"fallbacks_col", .integer, true, none, .value, none, none⟩, ⟨"fallbacks_end_line", .integer, true, none, .value, none, none⟩, ⟨"fallbacks_end_col", .integer, true, none, .value, none, none⟩], none⟩,
    ⟨"django.key_form_assumption", [⟨"shape", .string, false, some ["unread_settings_key_import"], .identity, none, none⟩, ⟨"path", .string, false, none, .identity, none, none⟩, ⟨"line", .integer, false, none, .identity, none, none⟩, ⟨"on_kind", .kind, false, none, .value, none, none⟩, ⟨"on", .reference, false, none, .value, none, none⟩], none⟩,
    ⟨"django.listing_state", [⟨"doc", .string, false, some ["urls"], .identity, none, none⟩, ⟨"routes_read", .string, false, some ["complete", "gap"], .value, none, none⟩, ⟨"entries", .integer, false, none, .value, none, none⟩, ⟨"not_plain", .integer, false, none, .value, none, none⟩, ⟨"repeated", .integer, false, none, .value, none, none⟩, ⟨"unviewed", .integer, false, none, .value, none, none⟩, ⟨"other_views", .integer, false, none, .value, none, none⟩, ⟨"files_not_read", .integer, false, none, .value, none, none⟩, ⟨"imports_not_modelled", .integer, false, none, .value, none, none⟩], none⟩,
    ⟨"django.entry_guard", [⟨"entry", .string, false, none, .identity, none, some "django.view_ref"⟩, ⟨"verified_outer_denial", .boolean, true, none, .value, none, none⟩, ⟨"is_async", .boolean, true, none, .value, none, none⟩, ⟨"params", .integer, false, none, .value, none, none⟩, ⟨"body_plain", .boolean, false, none, .value, none, none⟩, ⟨"body_raises", .boolean, false, none, .value, none, none⟩, ⟨"decorators_read", .string, false, some ["complete", "gap", "seed_and_store", "name_used", "store_outside", "parts_used", "handed_on"], .value, none, none⟩, ⟨"decorators", .integer, true, none, .value, none, none⟩, ⟨"signin_decorators", .integer, true, none, .value, none, none⟩, ⟨"outer", .string, true, none, .value, none, none⟩, ⟨"outer_origin", .string, true, some ["library", "repository"], .value, none, none⟩, ⟨"outer_call", .boolean, true, none, .value, none, none⟩, ⟨"method_decorators", .integer, true, none, .value, none, none⟩, ⟨"decorators_uncredited", .integer, true, none, .value, none, none⟩, ⟨"mw_read", .string, false, some ["complete", "gap", "unbound"], .value, none, none⟩, ⟨"mw_listed", .integer, true, none, .value, none, none⟩, ⟨"mw_not_stock", .integer, true, none, .value, none, none⟩, ⟨"mw_signin", .integer, true, none, .value, none, none⟩, ⟨"mw_template", .integer, true, none, .value, none, none⟩, ⟨"public_listed", .integer, true, none, .value, none, none⟩, ⟨"excluded_listed", .integer, true, none, .value, none, none⟩, ⟨"ib_read", .string, false, some ["complete", "gap", "default_not_read"], .value, none, none⟩, ⟨"ib_first", .string, true, some ["not_is_authenticated", "is_anonymous", "other", "no_if"], .value, none, none⟩, ⟨"ib_request", .boolean, true, none, .value, none, none⟩, ⟨"ib_orelse", .boolean, true, none, .value, none, none⟩, ⟨"ib_answer", .boolean, true, none, .value, none, none⟩, ⟨"ib_unlisted", .integer, true, none, .value, none, none⟩, ⟨"s_settings_read", .string, false, some ["complete", "gap"], .value, none, none⟩, ⟨"s_named_by", .string, true, some ["declaration", "launcher"], .value, none, none⟩, ⟨"s_release", .string, true, none, .value, none, none⟩, ⟨"s_secret_key_bound", .boolean, false, none, .value, none, none⟩, ⟨"s_mw", .integer, true, none, .value, none, none⟩, ⟨"s_mw0", .string, true, none, .value, none, none⟩, ⟨"s_mw1", .string, true, none, .value, none, none⟩, ⟨"s_session_engine", .string, true, none, .value, none, none⟩, ⟨"s_apps", .integer, true, none, .value, none, none⟩, ⟨"s_app0", .string, true, none, .value, none, none⟩, ⟨"s_app1", .string, true, none, .value, none, none⟩, ⟨"s_app2", .string, true, none, .value, none, none⟩, ⟨"s_login_url_slash", .boolean, true, none, .value, none, none⟩, ⟨"s_allowed_hosts", .integer, true, none, .value, none, none⟩, ⟨"s_allowed_host_plain", .boolean, true, none, .value, none, none⟩, ⟨"s_others_off_default", .integer, true, none, .value, none, none⟩, ⟨"s_session_engine_form", .string, true, some ["default", "off_default", "unread"], .value, none, none⟩, ⟨"s_backends_form", .string, true, some ["default", "off_default", "unread"], .value, none, none⟩, ⟨"l_routes_read", .string, false, some ["complete", "gap"], .value, none, none⟩, ⟨"l_entries", .integer, false, none, .value, none, none⟩, ⟨"l_not_plain", .integer, false, none, .value, none, none⟩, ⟨"l_repeated", .integer, false, none, .value, none, none⟩, ⟨"l_unviewed", .integer, false, none, .value, none, none⟩, ⟨"l_other_views", .integer, false, none, .value, none, none⟩, ⟨"l_files_not_read", .integer, false, none, .value, none, none⟩, ⟨"l_imports_not_modelled", .integer, false, none, .value, none, none⟩], none⟩]

/-- KINDS.answers.json's kinds. -/
def answerKinds : List KindDecl :=
  [
    ⟨"djangoa.entry1", [⟨"entry", .string, true, none, .identity, none, none⟩, ⟨"area", .string, false, some ["entry"], .identity, none, none⟩, ⟨"word", .string, true, some ["fails", "settings_not_read", "settings_not_declared", "walk_not_read", "middleware_not_read", "middleware_unbound", "middleware_not_stock", "middleware_not_template", "decorator_not_credited", "signin_middleware_absent", "decorators_not_read", "session_engine_not_default", "signin_backends_not_default", "file_not_read", "import_not_modelled", "no_entry", "view_parameter_default_not_read", "view_name_use_not_read", "view_store_effect_not_read", "view_store_not_read", "view_parts_use_not_read", "view_handed_on", "outside_form", "holds", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"djangoa.listing1", [⟨"area", .string, false, some ["listing"], .identity, none, none⟩, ⟨"word", .string, true, some ["fails", "settings_not_read", "settings_not_declared", "walk_not_read", "middleware_not_read", "middleware_unbound", "middleware_not_stock", "middleware_not_template", "decorator_not_credited", "signin_middleware_absent", "decorators_not_read", "session_engine_not_default", "signin_backends_not_default", "file_not_read", "import_not_modelled", "no_entry", "view_parameter_default_not_read", "view_name_use_not_read", "view_store_effect_not_read", "view_store_not_read", "view_parts_use_not_read", "view_handed_on", "outside_form", "holds", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"djangoa.fold_part", [⟨"for", .string, false, some ["IDENT-1"], .identity, none, none⟩, ⟨"part", .string, false, some ["entries", "listing"], .identity, none, none⟩, ⟨"word", .string, true, some ["fails", "settings_not_read", "settings_not_declared", "walk_not_read", "middleware_not_read", "middleware_unbound", "middleware_not_stock", "middleware_not_template", "decorator_not_credited", "signin_middleware_absent", "decorators_not_read", "session_engine_not_default", "signin_backends_not_default", "file_not_read", "import_not_modelled", "no_entry", "view_parameter_default_not_read", "view_name_use_not_read", "view_store_effect_not_read", "view_store_not_read", "view_parts_use_not_read", "view_handed_on", "outside_form", "holds", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"djangoa.obligation", [⟨"obligation", .string, false, some ["IDENT-1", "IDENT-8"], .identity, none, none⟩, ⟨"word", .string, true, some ["fails", "settings_not_read", "settings_not_declared", "walk_not_read", "middleware_not_read", "middleware_unbound", "middleware_not_stock", "middleware_not_template", "decorator_not_credited", "signin_middleware_absent", "decorators_not_read", "session_engine_not_default", "signin_backends_not_default", "file_not_read", "import_not_modelled", "no_entry", "view_parameter_default_not_read", "view_name_use_not_read", "view_store_effect_not_read", "view_store_not_read", "view_parts_use_not_read", "view_handed_on", "outside_form", "holds", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩]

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
    ⟨"django.launcher_default_computed", ["reader_construct"], .list ["django.launcher_default"], ["fact"]⟩,
    ⟨"django.settings_module_not_named", ["declaration"], .list ["django.settings_binding"], ["input"]⟩,
    ⟨"django.launcher_defaults_differ", ["declaration"], .list ["django.settings_binding"], ["input"]⟩,
    ⟨"django.declared_module_not_in_input", ["declaration", "input"], .list ["django.settings_binding"], ["input"]⟩,
    ⟨"django.declared_module_below_top", ["declaration"], .list ["django.listing_state"], ["input"]⟩,
    ⟨"django.declared_modules_differ", ["declaration"], .list ["django.settings_binding"], ["input"]⟩,
    ⟨"django.settings_module_unread", ["reader_construct", "input"], .list ["django.settings_binding"], ["input"]⟩,
    ⟨"django.settings_value_unread", ["reader_construct"], .list ["django.settings_binding"], ["name_in_scope"]⟩,
    ⟨"django.root_urlconf_unread", ["reader_construct", "input"], .list ["django.urlconf_list"], ["input"]⟩,
    ⟨"django.urlconf_form_outside", ["reader_construct"], .list ["django.urlconf_list"], ["module"]⟩,
    ⟨"django.include_target_unread", ["reader_construct", "input"], .list ["django.urlconf_list", "django.include_edge"], ["module", "fact"]⟩,
    ⟨"django.entry_form_outside", ["reader_construct"], .list ["django.url_entry"], ["fact"]⟩,
    ⟨"django.view_unresolved", ["reader_construct"], .list ["django.view_ref"], ["fact"]⟩,
    ⟨"django.middleware_unread", ["reader_construct", "input"], .list ["django.path_component"], ["input"]⟩,
    ⟨"django.decorator_unresolved", ["reader_construct"], .list ["django.path_component"], ["fact"]⟩]

/-- The operands that carry one of the four operand keys, each key as some text or none. -/
def operandKeys : List OperandKeys :=
  [
    ⟨"django.assumed_shape", "on", some "on_kind", none, none, none⟩,
    ⟨"django.key_form_assumption", "on", some "on_kind", none, none, none⟩]

/-- WORDS.json: the no-case word, each word with its reading, and the order. -/
def words : Fold.WordsFile where
  noCase := "no_case"
  words := [
    ⟨"fails", some .disproven, none⟩,
    ⟨"settings_not_read", some .notEstablished, none⟩,
    ⟨"settings_not_declared", some .notEstablished, none⟩,
    ⟨"walk_not_read", some .notEstablished, none⟩,
    ⟨"middleware_not_read", some .notEstablished, none⟩,
    ⟨"middleware_unbound", some .notEstablished, none⟩,
    ⟨"middleware_not_stock", some .notEstablished, none⟩,
    ⟨"middleware_not_template", some .notEstablished, none⟩,
    ⟨"decorator_not_credited", some .notEstablished, none⟩,
    ⟨"signin_middleware_absent", some .notEstablished, none⟩,
    ⟨"decorators_not_read", some .notEstablished, none⟩,
    ⟨"session_engine_not_default", some .notEstablished, none⟩,
    ⟨"signin_backends_not_default", some .notEstablished, none⟩,
    ⟨"file_not_read", some .notEstablished, none⟩,
    ⟨"import_not_modelled", some .notEstablished, none⟩,
    ⟨"no_entry", some .notEstablished, none⟩,
    ⟨"view_parameter_default_not_read", some .notEstablished, none⟩,
    ⟨"view_name_use_not_read", some .notEstablished, none⟩,
    ⟨"view_store_effect_not_read", some .notEstablished, none⟩,
    ⟨"view_store_not_read", some .notEstablished, none⟩,
    ⟨"view_parts_use_not_read", some .notEstablished, none⟩,
    ⟨"view_handed_on", some .notEstablished, none⟩,
    ⟨"outside_form", some .notEstablished, none⟩,
    ⟨"holds", some .holds, none⟩,
    ⟨"no_case", none, none⟩]
  order := ["fails", "settings_not_read", "settings_not_declared", "walk_not_read", "middleware_not_read", "middleware_unbound", "middleware_not_stock", "middleware_not_template", "decorator_not_credited", "signin_middleware_absent", "decorators_not_read", "session_engine_not_default", "signin_backends_not_default", "file_not_read", "import_not_modelled", "no_entry", "view_parameter_default_not_read", "view_name_use_not_read", "view_store_effect_not_read", "view_store_not_read", "view_parts_use_not_read", "view_handed_on", "outside_form", "holds", "no_case"]

/-- WORDS.json's answer kinds, each with its stamp fields and their literals. -/
def answerStamps : List (String × List (String × List String)) :=
  [
    ("djangoa.entry1", [("area", ["entry"])]),
    ("djangoa.listing1", [("area", ["listing"])]),
    ("djangoa.fold_part", [("for", ["IDENT-1"]), ("part", ["entries", "listing"])]),
    ("djangoa.obligation", [("obligation", ["IDENT-1", "IDENT-8"])]),
    ("djangoa.role_entry2", [("area", ["entry"])]),
    ("djangoa.role_listing2", [("area", ["listing"])]),
    ("djangoa.role_fold_part", [("for", ["IDENT-2"]), ("part", ["entries", "listing"])]),
    ("djangoa.role_obligation", [("obligation", ["IDENT-2"])]),
    ("djangoa.token_obligation", [("obligation", ["IDENT-7", "IDENT-9"])]),
    ("djangoa.principal_read", [("obligation", ["IDENT-6"])]),
    ("djangoa.q_signout", [("obligation", ["IDENT-4"])]),
    ("djangoa.signout_obligation", [("obligation", ["IDENT-4"])]),
    ("djangoa.second_factor_obligation", [("obligation", ["IDENT-3"])]),
    ("djangoa.chain10_item", [("area", ["chain_item"])]),
    ("djangoa.chain10_summary", [("area", ["chain_summary"])]),
    ("djangoa.chain10_fold_part", [("for", ["IDENT-10"]), ("part", ["items", "summary"])]),
    ("djangoa.chain10_obligation", [("obligation", ["IDENT-10"])]),
    ("djangoa.opt11_item", [("area", ["opt_item"])]),
    ("djangoa.opt11_listing", [("area", ["opt_listing"])]),
    ("djangoa.opt11_fold_part", [("for", ["IDENT-11"]), ("part", ["items", "listing"])]),
    ("djangoa.opt11_obligation", [("obligation", ["IDENT-11"])]),
    ("djangoa.ident5_entry", [("obligation", ["IDENT-5"])]),
    ("djangoa.ident5_obligation", [("obligation", ["IDENT-5"])])]

end Assure.PythonDjangoIdentityRules
