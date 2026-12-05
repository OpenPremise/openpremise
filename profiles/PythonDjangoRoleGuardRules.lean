import profiles.RuleSetLookups
import profiles.RuleSetGaps
import grammar.OpsFold

/-! A profile group's rule set of the fourteenth operator as a term in the operator model's own types: the
print of tools/profile_rules_lean.py over the group's four files RULES.json, KINDS.maker.json,
KINDS.answers.json and WORDS.json, whose sha256 `source` holds. No line of this file is written by hand, and
it holds no theorem. What the term carries of the four files and what it leaves out is the program's own
text. -/

namespace Assure.PythonDjangoRoleGuardRules

open Assure.Vocab Assure.Ops Assure.RuleSet

/-- The four files this term is the print of, each with the sha256 of its bytes. -/
def source : List (String × String) :=
  [
    ("RULES.json", "7160490fd5fdf1d1f47b06fb354992328a74dd6150ff2edd7fad2bb2e9ac24cf"),
    ("KINDS.maker.json", "0d58a3856bb50116515bf8495cc11811f5ee266861d244a13670aba553ce3052"),
    ("KINDS.answers.json", "aaba29eb6cfae8a73b00e90a6d04b5dd0ffa91d37e05baca39d8272e8b3da1a5"),
    ("WORDS.json", "bf5323e1bddc46137b93ae98b8d7a7a6fc32b2cda375b79436d6801d11b364a8")]

/-- RULES.json, row 0. -/
def rule0 : EachRule where
  row :=
    { rule_id := "dj_role_entry2", profile := "python-django", schema_version := 1, phase := .parseBinding,
      priority := 0, source_order := 0, input_kind := ["django.role_guard_entry"], bindings := ["over"],
      selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "djangoa.role_entry2", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["django.role_guard_entry", "django.role_guard_entry"]
  relation := "django.role_guard_entry"
  order := .source
  keys := [⟨⟨"entry"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"guard_state"⟩, "disproven_alias", [], none⟩], .selection, some "fails"⟩,
    ⟨2, [⟨.literal, ⟨"guard_state"⟩, "disproven_vacuous", [], none⟩], .selection, some "fails"⟩,
    ⟨3, [⟨.literal, ⟨"guard_state"⟩, "disproven_fallthrough", [], none⟩], .selection, some "fails"⟩,
    ⟨4, [⟨.literal, ⟨"guard_state"⟩, "disproven_empty_perm", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"guard_state"⟩, "unread_listing", [], none⟩], .selection, some "walk_not_read"⟩,
    ⟨6, [⟨.literal, ⟨"guard_state"⟩, "unread_file", [], none⟩], .selection, some "file_not_read"⟩,
    ⟨7, [⟨.literal, ⟨"guard_state"⟩, "unread_import", [], none⟩], .selection, some "import_not_modelled"⟩,
    ⟨8, [⟨.literal, ⟨"guard_state"⟩, "unread_predicate", [], none⟩], .selection, some "view_name_use_not_read"⟩,
    ⟨9, [⟨.literal, ⟨"guard_state"⟩, "unread_decorator", [], none⟩], .selection, some "decorator_not_credited"⟩,
    ⟨10, [⟨.literal, ⟨"guard_state"⟩, "unread_view", [], none⟩], .selection, some "outside_form"⟩,
    ⟨11, [⟨.literal, ⟨"guard_state"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨12, [⟨.literal, ⟨"guard_state"⟩, "none", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "entry"⟩]⟩
  expects := []
  cap := 4096

/-- RULES.json, row 1. -/
def rule1 : EachRule where
  row :=
    { rule_id := "dj_role_listing2", profile := "python-django", schema_version := 1, phase := .parseBinding,
      priority := 0, source_order := 1, input_kind := ["django.role_guard_listing"], bindings := ["over"],
      selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "djangoa.role_listing2", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["django.role_guard_listing", "django.role_guard_listing"]
  relation := "django.role_guard_listing"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.cmp, ⟨"disproven_count"⟩, "1", [], some .ge⟩], .selection, some "fails"⟩,
    ⟨2, [⟨.literal, ⟨"listing_read"⟩, "settings_gap", [], none⟩], .selection, some "walk_not_read"⟩,
    ⟨3, [⟨.literal, ⟨"listing_read"⟩, "walk_gap", [], none⟩], .selection, some "walk_not_read"⟩,
    ⟨4, [⟨.literal, ⟨"listing_read"⟩, "file_gap", [], none⟩], .selection, some "file_not_read"⟩,
    ⟨5, [⟨.literal, ⟨"listing_read"⟩, "import_gap", [], none⟩], .selection, some "import_not_modelled"⟩,
    ⟨6, [⟨.cmp, ⟨"unread_count"⟩, "1", [], some .ge⟩], .selection, some "decorator_not_credited"⟩,
    ⟨7, [⟨.literal, ⟨"listing_read"⟩, "complete", [], none⟩, ⟨.cmp, ⟨"role_guarded_count"⟩, "1", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨8, [], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "listing"⟩]⟩
  expects := []
  cap := 4096

/-- RULES.json, row 2. -/
def rule2 : EachRule where
  row :=
    { rule_id := "dj_role_entry2_part", profile := "python-django", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 2, input_kind := ["djangoa.role_entry2"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "djangoa.role_fold_part", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["djangoa.role_entry2", "djangoa.role_entry2"]
  relation := "djangoa.role_entry2"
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
  stamp := ⟨[⟨⟨"for"⟩, none, some "IDENT-2"⟩, ⟨⟨"part"⟩, none, some "entries"⟩]⟩
  expects := [⟨"dj_role_entry2", [("area", "entry")]⟩]
  cap := 4096

/-- RULES.json, row 3. -/
def rule3 : EachRule where
  row :=
    { rule_id := "dj_role_listing2_part", profile := "python-django", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 3, input_kind := ["djangoa.role_listing2"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "djangoa.role_fold_part", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["djangoa.role_listing2", "djangoa.role_listing2"]
  relation := "djangoa.role_listing2"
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
  stamp := ⟨[⟨⟨"for"⟩, none, some "IDENT-2"⟩, ⟨⟨"part"⟩, none, some "listing"⟩]⟩
  expects := [⟨"dj_role_listing2", [("area", "listing")]⟩]
  cap := 4096

/-- RULES.json, row 4. -/
def rule4 : EachRule where
  row :=
    { rule_id := "dj_role2_obligation", profile := "python-django", schema_version := 1, phase := .parseBinding,
      priority := 2, source_order := 4, input_kind := ["djangoa.role_fold_part"], bindings := ["over"],
      selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "djangoa.role_obligation", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["djangoa.role_fold_part", "djangoa.role_fold_part"]
  relation := "djangoa.role_fold_part"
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
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "IDENT-2"⟩]⟩
  expects := [
    ⟨"dj_role_entry2_part", [("for", "IDENT-2"), ("part", "entries")]⟩,
    ⟨"dj_role_listing2_part", [("for", "IDENT-2"), ("part", "listing")]⟩]
  cap := 4096

/-- RULES.json: the rows in the file's order. -/
def rules : List EachRule :=
  [rule0, rule1, rule2, rule3, rule4]

/-- KINDS.maker.json's kinds. -/
def makerKinds : List KindDecl :=
  [
    ⟨"django.role_guard_entry", [⟨"entry", .string, false, none, .identity, none, none⟩, ⟨"module", .string, false, none, .value, none, none⟩, ⟨"index", .integer, false, none, .value, none, none⟩, ⟨"route", .string, false, none, .value, none, none⟩, ⟨"view_qualified", .string, true, none, .value, none, none⟩, ⟨"view_kind", .string, false, some ["function_def", "class_def", "unresolved"], .value, none, none⟩, ⟨"guard_state", .string, false, some ["none", "holds", "disproven_alias", "disproven_vacuous", "disproven_fallthrough", "disproven_empty_perm", "unread_predicate", "unread_decorator", "unread_view", "unread_listing", "unread_file", "unread_import"], .value, none, none⟩, ⟨"guard_form", .string, false, some ["none", "permission_required", "staff_member_required", "user_passes_test", "permission_required_mixin", "user_passes_test_mixin", "inbody_role", "method_decorator", "unknown"], .value, none, none⟩, ⟨"alias_entry", .string, true, none, .value, none, none⟩, ⟨"def_path", .string, true, none, .value, none, none⟩, ⟨"def_line", .integer, true, none, .value, none, none⟩], none⟩,
    ⟨"django.role_guard_listing", [⟨"doc", .string, false, none, .identity, none, none⟩, ⟨"listing_read", .string, false, some ["complete", "settings_gap", "walk_gap", "file_gap", "import_gap"], .value, none, none⟩, ⟨"entries_total", .integer, false, none, .value, none, none⟩, ⟨"role_guarded_count", .integer, false, none, .value, none, none⟩, ⟨"disproven_count", .integer, false, none, .value, none, none⟩, ⟨"unread_count", .integer, false, none, .value, none, none⟩], none⟩,
    ⟨"django.role_guard_assumption", [⟨"shape", .string, false, some ["selected_role_source"], .identity, none, none⟩, ⟨"path", .string, false, none, .identity, none, none⟩, ⟨"line", .integer, false, none, .identity, none, none⟩, ⟨"on_kind", .kind, false, none, .identity, none, none⟩, ⟨"on", .reference, false, none, .identity, none, none⟩], none⟩]

/-- KINDS.answers.json's kinds. -/
def answerKinds : List KindDecl :=
  [
    ⟨"djangoa.role_entry2", [⟨"entry", .string, true, none, .identity, none, none⟩, ⟨"area", .string, false, some ["entry"], .identity, none, none⟩, ⟨"word", .string, true, some ["fails", "settings_not_read", "settings_not_declared", "walk_not_read", "middleware_not_read", "middleware_unbound", "middleware_not_stock", "middleware_not_template", "decorator_not_credited", "signin_middleware_absent", "decorators_not_read", "session_engine_not_default", "signin_backends_not_default", "file_not_read", "import_not_modelled", "no_entry", "view_parameter_default_not_read", "view_name_use_not_read", "view_store_effect_not_read", "view_store_not_read", "view_parts_use_not_read", "view_handed_on", "outside_form", "holds", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"djangoa.role_listing2", [⟨"area", .string, false, some ["listing"], .identity, none, none⟩, ⟨"word", .string, true, some ["fails", "settings_not_read", "settings_not_declared", "walk_not_read", "middleware_not_read", "middleware_unbound", "middleware_not_stock", "middleware_not_template", "decorator_not_credited", "signin_middleware_absent", "decorators_not_read", "session_engine_not_default", "signin_backends_not_default", "file_not_read", "import_not_modelled", "no_entry", "view_parameter_default_not_read", "view_name_use_not_read", "view_store_effect_not_read", "view_store_not_read", "view_parts_use_not_read", "view_handed_on", "outside_form", "holds", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"djangoa.role_fold_part", [⟨"for", .string, false, some ["IDENT-2"], .identity, none, none⟩, ⟨"part", .string, false, some ["entries", "listing"], .identity, none, none⟩, ⟨"word", .string, true, some ["fails", "settings_not_read", "settings_not_declared", "walk_not_read", "middleware_not_read", "middleware_unbound", "middleware_not_stock", "middleware_not_template", "decorator_not_credited", "signin_middleware_absent", "decorators_not_read", "session_engine_not_default", "signin_backends_not_default", "file_not_read", "import_not_modelled", "no_entry", "view_parameter_default_not_read", "view_name_use_not_read", "view_store_effect_not_read", "view_store_not_read", "view_parts_use_not_read", "view_handed_on", "outside_form", "holds", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"djangoa.role_obligation", [⟨"obligation", .string, false, some ["IDENT-2"], .identity, none, none⟩, ⟨"word", .string, true, some ["fails", "settings_not_read", "settings_not_declared", "walk_not_read", "middleware_not_read", "middleware_unbound", "middleware_not_stock", "middleware_not_template", "decorator_not_credited", "signin_middleware_absent", "decorators_not_read", "session_engine_not_default", "signin_backends_not_default", "file_not_read", "import_not_modelled", "no_entry", "view_parameter_default_not_read", "view_name_use_not_read", "view_store_effect_not_read", "view_store_not_read", "view_parts_use_not_read", "view_handed_on", "outside_form", "holds", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩]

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
  [⟨"django.role_guard_assumption", "on", some "on_kind", none, none, none⟩]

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

end Assure.PythonDjangoRoleGuardRules
