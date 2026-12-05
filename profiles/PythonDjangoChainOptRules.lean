import profiles.RuleSetLookups
import profiles.RuleSetGaps
import grammar.OpsFold

/-! A profile group's rule set of the fourteenth operator as a term in the operator model's own types: the
print of tools/profile_rules_lean.py over the group's four files RULES.json, KINDS.maker.json,
KINDS.answers.json and WORDS.json, whose sha256 `source` holds. No line of this file is written by hand, and
it holds no theorem. What the term carries of the four files and what it leaves out is the program's own
text. -/

namespace Assure.PythonDjangoChainOptRules

open Assure.Vocab Assure.Ops Assure.RuleSet

/-- The four files this term is the print of, each with the sha256 of its bytes. -/
def source : List (String × String) :=
  [
    ("RULES.json", "be97fa8387a7ad922d2dd99c7664f16577934a384fe51c97ff0446cb5bf72737"),
    ("KINDS.maker.json", "45743e95d8a38757e5d024831c151a0c67bf2a08e135dfdb20ff464936e56dce"),
    ("KINDS.answers.json", "b0ffc30cd9b1330dce7a77015322a738cea8e5cb047bb087d89dae1207dd294c"),
    ("WORDS.json", "bf5323e1bddc46137b93ae98b8d7a7a6fc32b2cda375b79436d6801d11b364a8")]

/-- RULES.json, row 0. -/
def rule0 : EachRule where
  row :=
    { rule_id := "dj_chain10_item", profile := "python-django", schema_version := 1, phase := .parseBinding,
      priority := 0, source_order := 0, input_kind := ["django.filter_chain_item"], bindings := ["over"],
      selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "djangoa.chain10_item", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["django.filter_chain_item", "django.filter_chain_item"]
  relation := "django.filter_chain_item"
  order := .source
  keys := [⟨⟨"chain_id"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"chain_state"⟩, "disproven_subsumed", [], none⟩], .selection, some "fails"⟩,
    ⟨2, [⟨.literal, ⟨"chain_state"⟩, "disproven_no_terminal", [], none⟩], .selection, some "fails"⟩,
    ⟨3, [⟨.literal, ⟨"chain_state"⟩, "unread_pattern", [], none⟩], .selection, some "middleware_not_read"⟩,
    ⟨4, [⟨.literal, ⟨"chain_state"⟩, "unread_chain", [], none⟩], .selection, some "outside_form"⟩,
    ⟨5, [⟨.literal, ⟨"chain_state"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨6, [⟨.literal, ⟨"chain_state"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "chain_item"⟩]⟩
  expects := []
  cap := 4096

/-- RULES.json, row 1. -/
def rule1 : EachRule where
  row :=
    { rule_id := "dj_chain10_summary", profile := "python-django", schema_version := 1, phase := .parseBinding,
      priority := 0, source_order := 1, input_kind := ["django.filter_chain_summary"], bindings := ["over"],
      selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "djangoa.chain10_summary", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["django.filter_chain_summary", "django.filter_chain_summary"]
  relation := "django.filter_chain_summary"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"census_state"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨2, [⟨.literal, ⟨"census_state"⟩, "settings_not_read", [], none⟩], .selection, some "settings_not_read"⟩,
    ⟨3, [⟨.literal, ⟨"census_state"⟩, "middleware_unbound", [], none⟩], .selection, some "middleware_unbound"⟩,
    ⟨4, [⟨.literal, ⟨"census_state"⟩, "middleware_not_read", [], none⟩], .selection, some "middleware_not_read"⟩,
    ⟨5, [⟨.literal, ⟨"census_state"⟩, "middleware_not_stock", [], none⟩], .selection, some "middleware_not_stock"⟩,
    ⟨6, [⟨.literal, ⟨"census_state"⟩, "file_not_read", [], none⟩], .selection, some "file_not_read"⟩,
    ⟨7, [⟨.literal, ⟨"census_state"⟩, "import_not_modelled", [], none⟩], .selection, some "import_not_modelled"⟩,
    ⟨8, [⟨.literal, ⟨"census_state"⟩, "outside_form", [], none⟩], .selection, some "outside_form"⟩,
    ⟨9, [⟨.literal, ⟨"census_state"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "chain_summary"⟩]⟩
  expects := []
  cap := 4096

/-- RULES.json, row 2. -/
def rule2 : EachRule where
  row :=
    { rule_id := "dj_chain10_items_part", profile := "python-django", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 2, input_kind := ["djangoa.chain10_item"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "djangoa.chain10_fold_part", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["djangoa.chain10_item", "djangoa.chain10_item"]
  relation := "djangoa.chain10_item"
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
  stamp := ⟨[⟨⟨"for"⟩, none, some "IDENT-10"⟩, ⟨⟨"part"⟩, none, some "items"⟩]⟩
  expects := [⟨"dj_chain10_item", [("area", "chain_item")]⟩]
  cap := 4096

/-- RULES.json, row 3. -/
def rule3 : EachRule where
  row :=
    { rule_id := "dj_chain10_summary_part", profile := "python-django", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 3, input_kind := ["djangoa.chain10_summary"], bindings := ["over"],
      selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "djangoa.chain10_fold_part", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["djangoa.chain10_summary", "djangoa.chain10_summary"]
  relation := "djangoa.chain10_summary"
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
  stamp := ⟨[⟨⟨"for"⟩, none, some "IDENT-10"⟩, ⟨⟨"part"⟩, none, some "summary"⟩]⟩
  expects := [⟨"dj_chain10_summary", [("area", "chain_summary")]⟩]
  cap := 4096

/-- RULES.json, row 4. -/
def rule4 : EachRule where
  row :=
    { rule_id := "dj_chain10_obligation", profile := "python-django", schema_version := 1, phase := .parseBinding,
      priority := 2, source_order := 4, input_kind := ["djangoa.chain10_fold_part"], bindings := ["over"],
      selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "djangoa.chain10_obligation", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["djangoa.chain10_fold_part", "djangoa.chain10_fold_part"]
  relation := "djangoa.chain10_fold_part"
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
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "IDENT-10"⟩]⟩
  expects := [
    ⟨"dj_chain10_items_part", [("for", "IDENT-10"), ("part", "items")]⟩,
    ⟨"dj_chain10_summary_part", [("for", "IDENT-10"), ("part", "summary")]⟩]
  cap := 4096

/-- RULES.json, row 5. -/
def rule5 : EachRule where
  row :=
    { rule_id := "dj_opt11_item", profile := "python-django", schema_version := 1, phase := .parseBinding,
      priority := 0, source_order := 5, input_kind := ["django.opt_guard_item"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "djangoa.opt11_item", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["django.opt_guard_item", "django.opt_guard_item"]
  relation := "django.opt_guard_item"
  order := .source
  keys := [⟨⟨"item_id"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"guard_state"⟩, "disproven_unlisted", [], none⟩], .selection, some "fails"⟩,
    ⟨2, [⟨.literal, ⟨"guard_state"⟩, "unread_file", [], none⟩], .selection, some "file_not_read"⟩,
    ⟨3, [⟨.literal, ⟨"guard_state"⟩, "unread_import", [], none⟩], .selection, some "import_not_modelled"⟩,
    ⟨4, [⟨.literal, ⟨"guard_state"⟩, "unread_decorator", [], none⟩], .selection, some "decorator_not_credited"⟩,
    ⟨5, [⟨.literal, ⟨"guard_state"⟩, "unread_view", [], none⟩], .selection, some "outside_form"⟩,
    ⟨6, [⟨.literal, ⟨"guard_state"⟩, "listed", [], none⟩], .selection, some "holds"⟩,
    ⟨7, [⟨.literal, ⟨"guard_state"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "opt_item"⟩]⟩
  expects := []
  cap := 4096

/-- RULES.json, row 6. -/
def rule6 : EachRule where
  row :=
    { rule_id := "dj_opt11_listing", profile := "python-django", schema_version := 1, phase := .parseBinding,
      priority := 0, source_order := 6, input_kind := ["django.opt_guard_listing"], bindings := ["over"],
      selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "djangoa.opt11_listing", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["django.opt_guard_listing", "django.opt_guard_listing"]
  relation := "django.opt_guard_listing"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"listing_state"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨2, [⟨.literal, ⟨"listing_state"⟩, "settings_not_read", [], none⟩], .selection, some "settings_not_read"⟩,
    ⟨3, [⟨.literal, ⟨"listing_state"⟩, "middleware_unbound", [], none⟩], .selection, some "middleware_unbound"⟩,
    ⟨4, [⟨.literal, ⟨"listing_state"⟩, "middleware_not_read", [], none⟩], .selection, some "middleware_not_read"⟩,
    ⟨5, [⟨.literal, ⟨"listing_state"⟩, "middleware_not_stock", [], none⟩], .selection, some "middleware_not_stock"⟩,
    ⟨6, [⟨.literal, ⟨"listing_state"⟩, "walk_not_read", [], none⟩], .selection, some "walk_not_read"⟩,
    ⟨7, [⟨.literal, ⟨"listing_state"⟩, "file_not_read", [], none⟩], .selection, some "file_not_read"⟩,
    ⟨8, [⟨.literal, ⟨"listing_state"⟩, "import_not_modelled", [], none⟩], .selection, some "import_not_modelled"⟩,
    ⟨9, [⟨.literal, ⟨"listing_state"⟩, "decorator_not_credited", [], none⟩], .selection, some "decorator_not_credited"⟩,
    ⟨10, [⟨.literal, ⟨"listing_state"⟩, "outside_form", [], none⟩], .selection, some "outside_form"⟩,
    ⟨11, [⟨.literal, ⟨"listing_state"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨12, [], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "opt_listing"⟩]⟩
  expects := []
  cap := 4096

/-- RULES.json, row 7. -/
def rule7 : EachRule where
  row :=
    { rule_id := "dj_opt11_items_part", profile := "python-django", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 7, input_kind := ["djangoa.opt11_item"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "djangoa.opt11_fold_part", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["djangoa.opt11_item", "djangoa.opt11_item"]
  relation := "djangoa.opt11_item"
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
  stamp := ⟨[⟨⟨"for"⟩, none, some "IDENT-11"⟩, ⟨⟨"part"⟩, none, some "items"⟩]⟩
  expects := [⟨"dj_opt11_item", [("area", "opt_item")]⟩]
  cap := 4096

/-- RULES.json, row 8. -/
def rule8 : EachRule where
  row :=
    { rule_id := "dj_opt11_listing_part", profile := "python-django", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 8, input_kind := ["djangoa.opt11_listing"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "djangoa.opt11_fold_part", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["djangoa.opt11_listing", "djangoa.opt11_listing"]
  relation := "djangoa.opt11_listing"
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
  stamp := ⟨[⟨⟨"for"⟩, none, some "IDENT-11"⟩, ⟨⟨"part"⟩, none, some "listing"⟩]⟩
  expects := [⟨"dj_opt11_listing", [("area", "opt_listing")]⟩]
  cap := 4096

/-- RULES.json, row 9. -/
def rule9 : EachRule where
  row :=
    { rule_id := "dj_opt11_obligation", profile := "python-django", schema_version := 1, phase := .parseBinding,
      priority := 2, source_order := 9, input_kind := ["djangoa.opt11_fold_part"], bindings := ["over"],
      selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "djangoa.opt11_obligation", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["djangoa.opt11_fold_part", "djangoa.opt11_fold_part"]
  relation := "djangoa.opt11_fold_part"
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
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "IDENT-11"⟩]⟩
  expects := [
    ⟨"dj_opt11_items_part", [("for", "IDENT-11"), ("part", "items")]⟩,
    ⟨"dj_opt11_listing_part", [("for", "IDENT-11"), ("part", "listing")]⟩]
  cap := 4096

/-- RULES.json: the rows in the file's order. -/
def rules : List EachRule :=
  [rule0, rule1, rule2, rule3, rule4, rule5, rule6, rule7, rule8, rule9]

/-- KINDS.maker.json's kinds. -/
def makerKinds : List KindDecl :=
  [
    ⟨"django.filter_chain_assumption", [⟨"shape", .string, false, none, .identity, none, none⟩, ⟨"path", .string, false, none, .identity, none, none⟩, ⟨"line", .integer, false, none, .identity, none, none⟩, ⟨"on_kind", .kind, false, none, .identity, none, none⟩, ⟨"on", .reference, false, none, .identity, none, none⟩], none⟩,
    ⟨"django.filter_chain_item", [⟨"chain_id", .string, false, none, .identity, none, none⟩, ⟨"source_kind", .string, false, some ["middleware", "declared"], .value, none, none⟩, ⟨"chain_state", .string, false, some ["holds", "disproven_no_terminal", "disproven_subsumed", "unread_pattern", "unread_chain", "no_case"], .value, none, none⟩, ⟨"def_path", .string, true, none, .value, none, none⟩, ⟨"def_line", .integer, true, none, .value, none, none⟩, ⟨"rule_count", .integer, false, none, .value, none, none⟩, ⟨"permit_index", .integer, true, none, .value, none, none⟩, ⟨"permit_pattern", .string, true, none, .value, none, none⟩, ⟨"permit_line", .integer, true, none, .value, none, none⟩, ⟨"deny_index", .integer, true, none, .value, none, none⟩, ⟨"deny_pattern", .string, true, none, .value, none, none⟩, ⟨"deny_line", .integer, true, none, .value, none, none⟩, ⟨"detail", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"django.filter_chain_summary", [⟨"doc", .string, false, some ["filter_chain"], .identity, none, none⟩, ⟨"census_state", .string, false, some ["fails", "settings_not_read", "middleware_unbound", "middleware_not_read", "middleware_not_stock", "file_not_read", "import_not_modelled", "outside_form", "holds", "no_case"], .value, none, none⟩, ⟨"chains_total", .integer, false, none, .value, none, none⟩, ⟨"disproven_count", .integer, false, none, .value, none, none⟩, ⟨"unread_count", .integer, false, none, .value, none, none⟩, ⟨"detail", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"django.opt_guard_item", [⟨"item_id", .string, false, none, .identity, none, none⟩, ⟨"entry", .string, false, none, .value, none, none⟩, ⟨"route", .string, false, none, .value, none, none⟩, ⟨"view_qualified", .string, true, none, .value, none, none⟩, ⟨"guard_state", .string, false, some ["listed", "disproven_unlisted", "unread_decorator", "unread_view", "unread_file", "unread_import", "no_case"], .value, none, none⟩, ⟨"guard_form", .string, false, some ["optional_decorator", "optional_mixin", "declared_optional", "drf_allow_any", "drf_is_authenticated_or_read_only", "drf_model_permissions_or_anon_read_only", "optional_middleware", "unknown"], .value, none, none⟩, ⟨"unlisted_methods", .string, true, none, .value, none, none⟩, ⟨"def_path", .string, true, none, .value, none, none⟩, ⟨"def_line", .integer, true, none, .value, none, none⟩, ⟨"detail", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"django.opt_guard_listing", [⟨"doc", .string, false, some ["opt_guard"], .identity, none, none⟩, ⟨"listing_state", .string, false, some ["fails", "settings_not_read", "middleware_unbound", "middleware_not_read", "middleware_not_stock", "walk_not_read", "file_not_read", "import_not_modelled", "decorator_not_credited", "outside_form", "holds", "no_case"], .value, none, none⟩, ⟨"primary_library", .string, false, some ["django", "djangorestframework", "none"], .value, none, none⟩, ⟨"primary_release", .string, true, none, .value, none, none⟩, ⟨"entries_total", .integer, false, none, .value, none, none⟩, ⟨"optional_only_count", .integer, false, none, .value, none, none⟩, ⟨"disproven_count", .integer, false, none, .value, none, none⟩, ⟨"unread_count", .integer, false, none, .value, none, none⟩, ⟨"detail", .string, true, none, .note, none, none⟩], none⟩]

/-- KINDS.answers.json's kinds. -/
def answerKinds : List KindDecl :=
  [
    ⟨"djangoa.chain10_item", [⟨"chain_id", .string, true, none, .identity, none, none⟩, ⟨"area", .string, false, some ["chain_item"], .identity, none, none⟩, ⟨"word", .string, true, some ["fails", "settings_not_read", "settings_not_declared", "walk_not_read", "middleware_not_read", "middleware_unbound", "middleware_not_stock", "middleware_not_template", "decorator_not_credited", "signin_middleware_absent", "decorators_not_read", "session_engine_not_default", "signin_backends_not_default", "file_not_read", "import_not_modelled", "no_entry", "view_parameter_default_not_read", "view_name_use_not_read", "view_store_effect_not_read", "view_store_not_read", "view_parts_use_not_read", "view_handed_on", "outside_form", "holds", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"djangoa.chain10_summary", [⟨"area", .string, false, some ["chain_summary"], .identity, none, none⟩, ⟨"word", .string, true, some ["fails", "settings_not_read", "settings_not_declared", "walk_not_read", "middleware_not_read", "middleware_unbound", "middleware_not_stock", "middleware_not_template", "decorator_not_credited", "signin_middleware_absent", "decorators_not_read", "session_engine_not_default", "signin_backends_not_default", "file_not_read", "import_not_modelled", "no_entry", "view_parameter_default_not_read", "view_name_use_not_read", "view_store_effect_not_read", "view_store_not_read", "view_parts_use_not_read", "view_handed_on", "outside_form", "holds", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"djangoa.chain10_fold_part", [⟨"for", .string, false, some ["IDENT-10"], .identity, none, none⟩, ⟨"part", .string, false, some ["items", "summary"], .identity, none, none⟩, ⟨"word", .string, true, some ["fails", "settings_not_read", "settings_not_declared", "walk_not_read", "middleware_not_read", "middleware_unbound", "middleware_not_stock", "middleware_not_template", "decorator_not_credited", "signin_middleware_absent", "decorators_not_read", "session_engine_not_default", "signin_backends_not_default", "file_not_read", "import_not_modelled", "no_entry", "view_parameter_default_not_read", "view_name_use_not_read", "view_store_effect_not_read", "view_store_not_read", "view_parts_use_not_read", "view_handed_on", "outside_form", "holds", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"djangoa.chain10_obligation", [⟨"obligation", .string, false, some ["IDENT-10"], .identity, none, none⟩, ⟨"word", .string, true, some ["fails", "settings_not_read", "settings_not_declared", "walk_not_read", "middleware_not_read", "middleware_unbound", "middleware_not_stock", "middleware_not_template", "decorator_not_credited", "signin_middleware_absent", "decorators_not_read", "session_engine_not_default", "signin_backends_not_default", "file_not_read", "import_not_modelled", "no_entry", "view_parameter_default_not_read", "view_name_use_not_read", "view_store_effect_not_read", "view_store_not_read", "view_parts_use_not_read", "view_handed_on", "outside_form", "holds", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"djangoa.opt11_item", [⟨"item_id", .string, true, none, .identity, none, none⟩, ⟨"area", .string, false, some ["opt_item"], .identity, none, none⟩, ⟨"word", .string, true, some ["fails", "settings_not_read", "settings_not_declared", "walk_not_read", "middleware_not_read", "middleware_unbound", "middleware_not_stock", "middleware_not_template", "decorator_not_credited", "signin_middleware_absent", "decorators_not_read", "session_engine_not_default", "signin_backends_not_default", "file_not_read", "import_not_modelled", "no_entry", "view_parameter_default_not_read", "view_name_use_not_read", "view_store_effect_not_read", "view_store_not_read", "view_parts_use_not_read", "view_handed_on", "outside_form", "holds", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"djangoa.opt11_listing", [⟨"area", .string, false, some ["opt_listing"], .identity, none, none⟩, ⟨"word", .string, true, some ["fails", "settings_not_read", "settings_not_declared", "walk_not_read", "middleware_not_read", "middleware_unbound", "middleware_not_stock", "middleware_not_template", "decorator_not_credited", "signin_middleware_absent", "decorators_not_read", "session_engine_not_default", "signin_backends_not_default", "file_not_read", "import_not_modelled", "no_entry", "view_parameter_default_not_read", "view_name_use_not_read", "view_store_effect_not_read", "view_store_not_read", "view_parts_use_not_read", "view_handed_on", "outside_form", "holds", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"djangoa.opt11_fold_part", [⟨"for", .string, false, some ["IDENT-11"], .identity, none, none⟩, ⟨"part", .string, false, some ["items", "listing"], .identity, none, none⟩, ⟨"word", .string, true, some ["fails", "settings_not_read", "settings_not_declared", "walk_not_read", "middleware_not_read", "middleware_unbound", "middleware_not_stock", "middleware_not_template", "decorator_not_credited", "signin_middleware_absent", "decorators_not_read", "session_engine_not_default", "signin_backends_not_default", "file_not_read", "import_not_modelled", "no_entry", "view_parameter_default_not_read", "view_name_use_not_read", "view_store_effect_not_read", "view_store_not_read", "view_parts_use_not_read", "view_handed_on", "outside_form", "holds", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"djangoa.opt11_obligation", [⟨"obligation", .string, false, some ["IDENT-11"], .identity, none, none⟩, ⟨"word", .string, true, some ["fails", "settings_not_read", "settings_not_declared", "walk_not_read", "middleware_not_read", "middleware_unbound", "middleware_not_stock", "middleware_not_template", "decorator_not_credited", "signin_middleware_absent", "decorators_not_read", "session_engine_not_default", "signin_backends_not_default", "file_not_read", "import_not_modelled", "no_entry", "view_parameter_default_not_read", "view_name_use_not_read", "view_store_effect_not_read", "view_store_not_read", "view_parts_use_not_read", "view_handed_on", "outside_form", "holds", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩]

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
  [⟨"django.filter_chain_assumption", "on", some "on_kind", none, none, none⟩]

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

end Assure.PythonDjangoChainOptRules
