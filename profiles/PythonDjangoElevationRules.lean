import profiles.RuleSetLookups
import profiles.RuleSetGaps
import grammar.OpsFold

/-! A profile group's rule set of the fourteenth operator as a term in the operator model's own types: the
print of tools/profile_rules_lean.py over the group's four files RULES.json, KINDS.maker.json,
KINDS.answers.json and WORDS.json, whose sha256 `source` holds. No line of this file is written by hand, and
it holds no theorem. What the term carries of the four files and what it leaves out is the program's own
text. -/

namespace Assure.PythonDjangoElevationRules

open Assure.Vocab Assure.Ops Assure.RuleSet

/-- The four files this term is the print of, each with the sha256 of its bytes. -/
def source : List (String × String) :=
  [
    ("RULES.json", "612b38c320f59ab65f166ed464cd9b12b909f1e4b4f619d5920b4d20ac763182"),
    ("KINDS.maker.json", "7b0c98a65cc5a2044384241b32a66d6e65d1bbc96a3fded1e2282f1453d6bb30"),
    ("KINDS.answers.json", "855cebcc0bc9fc12d1984bfa5e864613f811b474dbf3936f4bbb87b74e56bfb3"),
    ("WORDS.json", "bf5323e1bddc46137b93ae98b8d7a7a6fc32b2cda375b79436d6801d11b364a8")]

/-- RULES.json, row 0. -/
def rule0 : EachRule where
  row :=
    { rule_id := "dj_ident5_entry", profile := "python-django", schema_version := 1, phase := .parseBinding,
      priority := 0, source_order := 200, input_kind := ["django.elevation_entry"], bindings := ["over"],
      selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "djangoa.ident5_entry", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["django.elevation_entry", "django.elevation_entry"]
  relation := "django.elevation_entry"
  order := .source
  keys := [⟨⟨"at"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.member, ⟨"elevation_kind"⟩, "", ["session_write", "both"], none⟩, ⟨.literal, ⟨"signed_in"⟩, "unguarded", [], none⟩], .selection, some "fails"⟩,
    ⟨2, [⟨.member, ⟨"elevation_kind"⟩, "", ["session_write", "both"], none⟩, ⟨.member, ⟨"role_guard"⟩, "", ["missing", "bypassed"], none⟩], .selection, some "fails"⟩,
    ⟨3, [⟨.member, ⟨"elevation_kind"⟩, "", ["orm_write", "both"], none⟩, ⟨.member, ⟨"role_guard"⟩, "", ["missing", "bypassed"], none⟩, ⟨.literal, ⟨"unplaced_guard"⟩, "none", [], none⟩], .selection, some "fails"⟩,
    ⟨4, [⟨.member, ⟨"elevation_kind"⟩, "", ["session_write", "both"], none⟩, ⟨.literal, ⟨"unplaced_guard"⟩, "some", [], none⟩], .selection, some "decorator_not_credited"⟩,
    ⟨5, [⟨.member, ⟨"elevation_kind"⟩, "", ["orm_write", "both"], none⟩, ⟨.literal, ⟨"unplaced_guard"⟩, "some", [], none⟩], .selection, some "decorator_not_credited"⟩,
    ⟨6, [⟨.member, ⟨"elevation_kind"⟩, "", ["session_write", "both"], none⟩, ⟨.literal, ⟨"signed_in"⟩, "unread", [], none⟩], .selection, some "outside_form"⟩,
    ⟨7, [⟨.member, ⟨"elevation_kind"⟩, "", ["session_write", "both"], none⟩, ⟨.literal, ⟨"role_guard"⟩, "unread", [], none⟩], .selection, some "outside_form"⟩,
    ⟨8, [⟨.member, ⟨"elevation_kind"⟩, "", ["session_write", "both"], none⟩, ⟨.literal, ⟨"helper_unread"⟩, "some", [], none⟩], .selection, some "outside_form"⟩,
    ⟨9, [⟨.member, ⟨"elevation_kind"⟩, "", ["orm_write", "both"], none⟩, ⟨.literal, ⟨"role_guard"⟩, "unread", [], none⟩], .selection, some "outside_form"⟩,
    ⟨10, [⟨.member, ⟨"elevation_kind"⟩, "", ["orm_write", "both"], none⟩, ⟨.literal, ⟨"helper_unread"⟩, "some", [], none⟩], .selection, some "outside_form"⟩,
    ⟨11, [⟨.member, ⟨"elevation_kind"⟩, "", ["session_write", "both"], none⟩, ⟨.literal, ⟨"signed_in"⟩, "guarded", [], none⟩, ⟨.literal, ⟨"role_guard"⟩, "effective", [], none⟩, ⟨.literal, ⟨"unplaced_guard"⟩, "none", [], none⟩, ⟨.literal, ⟨"helper_unread"⟩, "none", [], none⟩], .selection, some "holds"⟩,
    ⟨12, [⟨.literal, ⟨"elevation_kind"⟩, "orm_write", [], none⟩, ⟨.literal, ⟨"role_guard"⟩, "effective", [], none⟩, ⟨.literal, ⟨"unplaced_guard"⟩, "none", [], none⟩, ⟨.literal, ⟨"helper_unread"⟩, "none", [], none⟩], .selection, some "no_case"⟩,
    ⟨13, [⟨.literal, ⟨"elevation_kind"⟩, "none", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "IDENT-5"⟩]⟩
  expects := []
  cap := 4096

/-- RULES.json, row 1. -/
def rule1 : EachRule where
  row :=
    { rule_id := "dj_ident5_obligation", profile := "python-django", schema_version := 1, phase := .parseBinding,
      priority := 0, source_order := 201, input_kind := ["django.elevation_app"], bindings := ["over"],
      selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "djangoa.ident5_obligation", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["django.elevation_app", "django.elevation_app"]
  relation := "django.elevation_app"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"settings_state"⟩, "not_read", [], none⟩], .selection, some "settings_not_read"⟩,
    ⟨2, [⟨.literal, ⟨"settings_state"⟩, "not_declared", [], none⟩], .selection, some "settings_not_declared"⟩,
    ⟨3, [⟨.literal, ⟨"middleware_state"⟩, "not_read", [], none⟩], .selection, some "middleware_not_read"⟩,
    ⟨4, [⟨.literal, ⟨"middleware_state"⟩, "unbound", [], none⟩], .selection, some "middleware_unbound"⟩,
    ⟨5, [⟨.literal, ⟨"middleware_state"⟩, "not_stock", [], none⟩], .selection, some "middleware_not_stock"⟩,
    ⟨6, [⟨.literal, ⟨"middleware_state"⟩, "signin_absent", [], none⟩], .selection, some "signin_middleware_absent"⟩,
    ⟨7, [⟨.literal, ⟨"signin_settings"⟩, "session_not_default", [], none⟩], .selection, some "session_engine_not_default"⟩,
    ⟨8, [⟨.literal, ⟨"signin_settings"⟩, "backends_not_default", [], none⟩], .selection, some "signin_backends_not_default"⟩,
    ⟨9, [⟨.literal, ⟨"listing"⟩, "walk_not_read", [], none⟩], .selection, some "walk_not_read"⟩,
    ⟨10, [⟨.literal, ⟨"listing"⟩, "file_not_read", [], none⟩], .selection, some "file_not_read"⟩,
    ⟨11, [⟨.literal, ⟨"listing"⟩, "import_not_modelled", [], none⟩], .selection, some "import_not_modelled"⟩,
    ⟨12, [⟨.literal, ⟨"listing"⟩, "no_entry", [], none⟩], .selection, some "no_entry"⟩,
    ⟨13, [⟨.literal, ⟨"settings_state"⟩, "ready", [], none⟩, ⟨.literal, ⟨"middleware_state"⟩, "ready", [], none⟩, ⟨.literal, ⟨"signin_settings"⟩, "ready", [], none⟩, ⟨.literal, ⟨"listing"⟩, "closed", [], none⟩, ⟨.member, ⟨"violation"⟩, "", ["session", "orm", "both"], none⟩], .selection, some "fails"⟩,
    ⟨14, [⟨.literal, ⟨"settings_state"⟩, "ready", [], none⟩, ⟨.literal, ⟨"middleware_state"⟩, "ready", [], none⟩, ⟨.literal, ⟨"signin_settings"⟩, "ready", [], none⟩, ⟨.literal, ⟨"listing"⟩, "closed", [], none⟩, ⟨.literal, ⟨"violation"⟩, "none", [], none⟩, ⟨.literal, ⟨"unresolved_kind"⟩, "decorator_not_credited", [], none⟩], .selection, some "decorator_not_credited"⟩,
    ⟨15, [⟨.literal, ⟨"settings_state"⟩, "ready", [], none⟩, ⟨.literal, ⟨"middleware_state"⟩, "ready", [], none⟩, ⟨.literal, ⟨"signin_settings"⟩, "ready", [], none⟩, ⟨.literal, ⟨"listing"⟩, "closed", [], none⟩, ⟨.literal, ⟨"violation"⟩, "none", [], none⟩, ⟨.literal, ⟨"unresolved_kind"⟩, "outside_form", [], none⟩], .selection, some "outside_form"⟩,
    ⟨16, [⟨.literal, ⟨"settings_state"⟩, "ready", [], none⟩, ⟨.literal, ⟨"middleware_state"⟩, "ready", [], none⟩, ⟨.literal, ⟨"signin_settings"⟩, "ready", [], none⟩, ⟨.literal, ⟨"listing"⟩, "closed", [], none⟩, ⟨.literal, ⟨"violation"⟩, "none", [], none⟩, ⟨.literal, ⟨"unresolved_kind"⟩, "none", [], none⟩, ⟨.literal, ⟨"model_state"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩,
    ⟨17, [⟨.literal, ⟨"settings_state"⟩, "ready", [], none⟩, ⟨.literal, ⟨"middleware_state"⟩, "ready", [], none⟩, ⟨.literal, ⟨"signin_settings"⟩, "ready", [], none⟩, ⟨.literal, ⟨"listing"⟩, "closed", [], none⟩, ⟨.literal, ⟨"violation"⟩, "none", [], none⟩, ⟨.literal, ⟨"unresolved_kind"⟩, "none", [], none⟩, ⟨.literal, ⟨"model_state"⟩, "ready", [], none⟩], .selection, some "holds"⟩]⟩
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "IDENT-5"⟩]⟩
  expects := []
  cap := 4096

/-- RULES.json: the rows in the file's order. -/
def rules : List EachRule :=
  [rule0, rule1]

/-- KINDS.maker.json's kinds. -/
def makerKinds : List KindDecl :=
  [
    ⟨"django.elevation_app", [⟨"doc", .string, false, some ["app"], .identity, none, none⟩, ⟨"settings_state", .string, false, some ["ready", "not_read", "not_declared"], .value, none, none⟩, ⟨"middleware_state", .string, false, some ["ready", "not_read", "unbound", "not_stock", "signin_absent"], .value, none, none⟩, ⟨"signin_settings", .string, false, some ["ready", "session_not_default", "backends_not_default"], .value, none, none⟩, ⟨"listing", .string, false, some ["closed", "walk_not_read", "file_not_read", "import_not_modelled", "no_entry"], .value, none, none⟩, ⟨"model_state", .string, false, some ["ready", "no_case", "malformed", "claimed_no_keys", "no_writers"], .value, none, none⟩, ⟨"violation", .string, false, some ["none", "session", "orm", "both"], .value, none, none⟩, ⟨"unresolved_kind", .string, false, some ["none", "decorator_not_credited", "outside_form"], .value, none, none⟩], none⟩,
    ⟨"django.elevation_assumption", [⟨"shape", .string, false, none, .identity, none, none⟩, ⟨"path", .string, false, none, .identity, none, none⟩, ⟨"line", .integer, false, none, .identity, none, none⟩, ⟨"on_kind", .kind, false, none, .value, none, none⟩, ⟨"on", .reference, false, none, .identity, none, none⟩], none⟩,
    ⟨"django.elevation_entry", [⟨"at", .string, false, none, .identity, none, none⟩, ⟨"route_value", .string, false, none, .value, none, none⟩, ⟨"view_kind", .string, false, some ["fbv", "cbv"], .value, none, none⟩, ⟨"elevation_kind", .string, false, some ["none", "session_write", "orm_write", "both"], .value, none, none⟩, ⟨"write_line", .integer, true, none, .value, none, none⟩, ⟨"signed_in", .string, false, some ["guarded", "unguarded", "unread"], .value, none, none⟩, ⟨"role_guard", .string, false, some ["effective", "missing", "bypassed", "unread"], .value, none, none⟩, ⟨"unplaced_guard", .string, false, some ["none", "some"], .value, none, none⟩, ⟨"helper_unread", .string, false, some ["none", "some"], .value, none, none⟩], none⟩]

/-- KINDS.answers.json's kinds. -/
def answerKinds : List KindDecl :=
  [
    ⟨"djangoa.ident5_entry", [⟨"at", .string, true, none, .identity, none, none⟩, ⟨"obligation", .string, false, some ["IDENT-5"], .identity, none, none⟩, ⟨"word", .string, true, some ["fails", "settings_not_read", "settings_not_declared", "walk_not_read", "middleware_not_read", "middleware_unbound", "middleware_not_stock", "middleware_not_template", "decorator_not_credited", "signin_middleware_absent", "decorators_not_read", "session_engine_not_default", "signin_backends_not_default", "file_not_read", "import_not_modelled", "no_entry", "view_parameter_default_not_read", "view_name_use_not_read", "view_store_effect_not_read", "view_store_not_read", "view_parts_use_not_read", "view_handed_on", "outside_form", "holds", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"djangoa.ident5_obligation", [⟨"obligation", .string, false, some ["IDENT-5"], .identity, none, none⟩, ⟨"word", .string, true, some ["fails", "settings_not_read", "settings_not_declared", "walk_not_read", "middleware_not_read", "middleware_unbound", "middleware_not_stock", "middleware_not_template", "decorator_not_credited", "signin_middleware_absent", "decorators_not_read", "session_engine_not_default", "signin_backends_not_default", "file_not_read", "import_not_modelled", "no_entry", "view_parameter_default_not_read", "view_name_use_not_read", "view_store_effect_not_read", "view_store_not_read", "view_parts_use_not_read", "view_handed_on", "outside_form", "holds", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩]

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
  [⟨"django.elevation_assumption", "on", some "on_kind", none, none, none⟩]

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

end Assure.PythonDjangoElevationRules
