import profiles.RuleSetLookups
import profiles.RuleSetGaps
import grammar.OpsFold

/-! A profile group's rule set of the fourteenth operator as a term in the operator model's own types: the
print of tools/profile_rules_lean.py over the group's four files RULES.json, KINDS.maker.json,
KINDS.answers.json and WORDS.json, whose sha256 `source` holds. No line of this file is written by hand, and
it holds no theorem. What the term carries of the four files and what it leaves out is the program's own
text. -/

namespace Assure.PythonDjangoSignOutRules

open Assure.Vocab Assure.Ops Assure.RuleSet

/-- The four files this term is the print of, each with the sha256 of its bytes. -/
def source : List (String × String) :=
  [
    ("RULES.json", "c3621856dcacdbbc7b4f4a1145e054d8e0123c381c48048141d49089a200adbf"),
    ("KINDS.maker.json", "e1c4d5afe6c71250934943a5921e4683687d611d26f91bfcf640f9b28ae9349b"),
    ("KINDS.answers.json", "ea32209a8807c6a4f336d128df279eaa6d0b59f2269ed9438e7a8db9e21d0bd9"),
    ("WORDS.json", "bf5323e1bddc46137b93ae98b8d7a7a6fc32b2cda375b79436d6801d11b364a8")]

/-- RULES.json, row 0. -/
def rule0 : EachRule where
  row :=
    { rule_id := "django_signout_route", profile := "python-django", schema_version := 1, phase := .parseBinding,
      priority := 0, source_order := 5, input_kind := ["django.signout"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "djangoa.q_signout", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["django.signout", "django.signout"]
  relation := "django.signout"
  order := .source
  keys := []
  table := ⟨[
    ⟨0, [⟨.literal, ⟨"state"⟩, "signout_missing", [], none⟩], .selection, some "fails"⟩,
    ⟨1, [⟨.literal, ⟨"state"⟩, "signout_uncleared", [], none⟩], .selection, some "fails"⟩,
    ⟨2, [⟨.literal, ⟨"state"⟩, "signout_role_guarded", [], none⟩], .selection, some "fails"⟩,
    ⟨3, [⟨.literal, ⟨"state"⟩, "signout_listing_unread", [], none⟩], .selection, some "walk_not_read"⟩,
    ⟨4, [⟨.literal, ⟨"state"⟩, "signout_form_unread", [], none⟩], .selection, some "outside_form"⟩,
    ⟨5, [⟨.literal, ⟨"state"⟩, "signout_revocation_unread", [], none⟩], .selection, some "view_store_not_read"⟩,
    ⟨6, [⟨.literal, ⟨"state"⟩, "signout_backend_unread", [], none⟩], .selection, some "session_engine_not_default"⟩,
    ⟨7, [⟨.literal, ⟨"state"⟩, "signout_withheld", [], none⟩], .selection, some "view_store_effect_not_read"⟩,
    ⟨8, [⟨.literal, ⟨"state"⟩, "signout_holds", [], none⟩], .selection, some "holds"⟩,
    ⟨9, [⟨.literal, ⟨"state"⟩, "signout_no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "IDENT-4"⟩]⟩
  expects := []
  cap := 4096

/-- RULES.json, row 1. -/
def rule1 : EachRule where
  row :=
    { rule_id := "django_signout_obligation", profile := "python-django", schema_version := 1, phase := .parseBinding,
      priority := 2, source_order := 6, input_kind := ["djangoa.q_signout"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "djangoa.signout_obligation", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["djangoa.q_signout", "djangoa.q_signout"]
  relation := "djangoa.q_signout"
  order := .source
  keys := []
  table := ⟨[
    ⟨0, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨1, [⟨.literal, ⟨"word"⟩, "settings_not_read", [], none⟩], .selection, some "settings_not_read"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "settings_not_declared", [], none⟩], .selection, some "settings_not_declared"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "walk_not_read", [], none⟩], .selection, some "walk_not_read"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "middleware_not_read", [], none⟩], .selection, some "middleware_not_read"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "middleware_unbound", [], none⟩], .selection, some "middleware_unbound"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "middleware_not_stock", [], none⟩], .selection, some "middleware_not_stock"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "middleware_not_template", [], none⟩], .selection, some "middleware_not_template"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "decorator_not_credited", [], none⟩], .selection, some "decorator_not_credited"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "signin_middleware_absent", [], none⟩], .selection, some "signin_middleware_absent"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "decorators_not_read", [], none⟩], .selection, some "decorators_not_read"⟩,
    ⟨11, [⟨.literal, ⟨"word"⟩, "session_engine_not_default", [], none⟩], .selection, some "session_engine_not_default"⟩,
    ⟨12, [⟨.literal, ⟨"word"⟩, "signin_backends_not_default", [], none⟩], .selection, some "signin_backends_not_default"⟩,
    ⟨13, [⟨.literal, ⟨"word"⟩, "file_not_read", [], none⟩], .selection, some "file_not_read"⟩,
    ⟨14, [⟨.literal, ⟨"word"⟩, "import_not_modelled", [], none⟩], .selection, some "import_not_modelled"⟩,
    ⟨15, [⟨.literal, ⟨"word"⟩, "no_entry", [], none⟩], .selection, some "no_entry"⟩,
    ⟨16, [⟨.literal, ⟨"word"⟩, "view_parameter_default_not_read", [], none⟩], .selection, some "view_parameter_default_not_read"⟩,
    ⟨17, [⟨.literal, ⟨"word"⟩, "view_name_use_not_read", [], none⟩], .selection, some "view_name_use_not_read"⟩,
    ⟨18, [⟨.literal, ⟨"word"⟩, "view_store_effect_not_read", [], none⟩], .selection, some "view_store_effect_not_read"⟩,
    ⟨19, [⟨.literal, ⟨"word"⟩, "view_store_not_read", [], none⟩], .selection, some "view_store_not_read"⟩,
    ⟨20, [⟨.literal, ⟨"word"⟩, "view_parts_use_not_read", [], none⟩], .selection, some "view_parts_use_not_read"⟩,
    ⟨21, [⟨.literal, ⟨"word"⟩, "view_handed_on", [], none⟩], .selection, some "view_handed_on"⟩,
    ⟨22, [⟨.literal, ⟨"word"⟩, "outside_form", [], none⟩], .selection, some "outside_form"⟩,
    ⟨23, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨24, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "IDENT-4"⟩]⟩
  expects := [⟨"django_signout_route", [("obligation", "IDENT-4")]⟩]
  cap := 4096

/-- RULES.json: the rows in the file's order. -/
def rules : List EachRule :=
  [rule0, rule1]

/-- KINDS.maker.json's kinds. -/
def makerKinds : List KindDecl :=
  [
    ⟨"django.signout", [⟨"state", .string, false, some ["signout_holds", "signout_missing", "signout_uncleared", "signout_role_guarded", "signout_no_case", "signout_listing_unread", "signout_form_unread", "signout_revocation_unread", "signout_backend_unread", "signout_withheld"], .value, none, none⟩, ⟨"places", .string, false, none, .value, none, none⟩, ⟨"detail", .string, false, none, .value, none, none⟩, ⟨"entry_found", .string, false, some ["yes", "no", "unread"], .value, none, none⟩], none⟩,
    ⟨"django.signout_assumption", [⟨"shape", .string, false, some ["django.signout_listing", "django.signout_consumer", "django.signout_handler", "django.signout_backend", "django.signout_token_revocation"], .identity, none, none⟩, ⟨"path", .string, false, none, .identity, none, none⟩, ⟨"line", .integer, false, none, .identity, none, none⟩, ⟨"on_kind", .kind, false, none, .value, none, none⟩, ⟨"on", .reference, false, none, .value, none, none⟩], none⟩]

/-- KINDS.answers.json's kinds. -/
def answerKinds : List KindDecl :=
  [
    ⟨"djangoa.q_signout", [⟨"obligation", .string, false, some ["IDENT-4"], .identity, none, none⟩, ⟨"word", .string, true, some ["fails", "settings_not_read", "settings_not_declared", "walk_not_read", "middleware_not_read", "middleware_unbound", "middleware_not_stock", "middleware_not_template", "decorator_not_credited", "signin_middleware_absent", "decorators_not_read", "session_engine_not_default", "signin_backends_not_default", "file_not_read", "import_not_modelled", "no_entry", "view_parameter_default_not_read", "view_name_use_not_read", "view_store_effect_not_read", "view_store_not_read", "view_parts_use_not_read", "view_handed_on", "outside_form", "holds", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"djangoa.signout_obligation", [⟨"obligation", .string, false, some ["IDENT-4"], .identity, none, none⟩, ⟨"word", .string, true, some ["fails", "settings_not_read", "settings_not_declared", "walk_not_read", "middleware_not_read", "middleware_unbound", "middleware_not_stock", "middleware_not_template", "decorator_not_credited", "signin_middleware_absent", "decorators_not_read", "session_engine_not_default", "signin_backends_not_default", "file_not_read", "import_not_modelled", "no_entry", "view_parameter_default_not_read", "view_name_use_not_read", "view_store_effect_not_read", "view_store_not_read", "view_parts_use_not_read", "view_handed_on", "outside_form", "holds", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩]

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
  [⟨"django.signout_assumption", "on", some "on_kind", none, none, none⟩]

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

end Assure.PythonDjangoSignOutRules
