import profiles.RuleSetLookups
import profiles.RuleSetGaps
import grammar.OpsFold

/-! A profile group's rule set of the fourteenth operator as a term in the operator model's own types: the
print of tools/profile_rules_lean.py over the group's four files RULES.json, KINDS.maker.json,
KINDS.answers.json and WORDS.json, whose sha256 `source` holds. No line of this file is written by hand, and
it holds no theorem. What the term carries of the four files and what it leaves out is the program's own
text. -/

namespace Assure.PythonDjangoTokenRulesRules

open Assure.Vocab Assure.Ops Assure.RuleSet

/-- The four files this term is the print of, each with the sha256 of its bytes. -/
def source : List (String × String) :=
  [
    ("RULES.json", "712685bce6b0c009d0b3d83e60df2fe34e7777154050b7b903d7bfb7cf821d2f"),
    ("KINDS.maker.json", "65b3e35899af53aaeb3ca6cd1a5f472eea9d8f5bb0c7261cb2cf2c0c14b9b52e"),
    ("KINDS.answers.json", "492807aa31fe0f438c1aa349311227acc4063f9ddfbe76a400c356b1b6b39dba"),
    ("WORDS.json", "bf5323e1bddc46137b93ae98b8d7a7a6fc32b2cda375b79436d6801d11b364a8")]

/-- RULES.json, row 0. -/
def rule0 : EachRule where
  row :=
    { rule_id := "dj_token7_obligation", profile := "python-django", schema_version := 1, phase := .parseBinding,
      priority := 0, source_order := 0, input_kind := ["django.token_expiry"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "djangoa.token_obligation", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["django.token_expiry", "django.token_expiry"]
  relation := "django.token_expiry"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"outcome"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨2, [⟨.literal, ⟨"outcome"⟩, "file_not_read", [], none⟩], .selection, some "file_not_read"⟩,
    ⟨3, [⟨.literal, ⟨"outcome"⟩, "import_not_modelled", [], none⟩], .selection, some "import_not_modelled"⟩,
    ⟨4, [⟨.literal, ⟨"outcome"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨5, [⟨.literal, ⟨"outcome"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩,
    ⟨6, [], .selection, some "outside_form"⟩]⟩
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "IDENT-7"⟩]⟩
  expects := []
  cap := 4096

/-- RULES.json, row 1. -/
def rule1 : EachRule where
  row :=
    { rule_id := "dj_token9_obligation", profile := "python-django", schema_version := 1, phase := .parseBinding,
      priority := 0, source_order := 1, input_kind := ["django.token_verifier"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "djangoa.token_obligation", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["django.token_verifier", "django.token_verifier"]
  relation := "django.token_verifier"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"outcome"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨2, [⟨.literal, ⟨"outcome"⟩, "file_not_read", [], none⟩], .selection, some "file_not_read"⟩,
    ⟨3, [⟨.literal, ⟨"outcome"⟩, "import_not_modelled", [], none⟩], .selection, some "import_not_modelled"⟩,
    ⟨4, [⟨.literal, ⟨"outcome"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨5, [⟨.literal, ⟨"outcome"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩,
    ⟨6, [], .selection, some "outside_form"⟩]⟩
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "IDENT-9"⟩]⟩
  expects := []
  cap := 4096

/-- RULES.json: the rows in the file's order. -/
def rules : List EachRule :=
  [rule0, rule1]

/-- KINDS.maker.json's kinds. -/
def makerKinds : List KindDecl :=
  [
    ⟨"django.token_expiry", [⟨"doc", .string, false, some ["tokens"], .identity, none, none⟩, ⟨"outcome", .string, false, some ["fails", "file_not_read", "import_not_modelled", "outside_form", "holds", "no_case"], .value, none, none⟩, ⟨"primary_library", .string, true, some ["django", "pyjwt", "djangorestframework", "djangorestframework-simplejwt", "itsdangerous", "authlib", "multi", "none"], .value, none, none⟩, ⟨"primary_release", .string, true, none, .value, none, none⟩, ⟨"credentials_seen", .integer, false, none, .value, none, none⟩, ⟨"failing_count", .integer, false, none, .value, none, none⟩, ⟨"gap_count", .integer, false, none, .value, none, none⟩, ⟨"detail", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"django.token_verifier", [⟨"doc", .string, false, some ["tokens"], .identity, none, none⟩, ⟨"outcome", .string, false, some ["fails", "file_not_read", "import_not_modelled", "outside_form", "holds", "no_case"], .value, none, none⟩, ⟨"primary_library", .string, true, some ["django", "pyjwt", "djangorestframework", "djangorestframework-simplejwt", "itsdangerous", "authlib", "multi", "none"], .value, none, none⟩, ⟨"primary_release", .string, true, none, .value, none, none⟩, ⟨"decode_sites", .integer, false, none, .value, none, none⟩, ⟨"test_decode_sites", .integer, false, none, .value, none, none⟩, ⟨"colliding_keys", .integer, false, none, .value, none, none⟩, ⟨"detail", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"django.token_assumption", [⟨"shape", .string, false, some ["django.token_test_entry", "django.token_settings"], .identity, none, none⟩, ⟨"path", .string, false, none, .identity, none, none⟩, ⟨"line", .integer, false, none, .identity, none, none⟩, ⟨"on_kind", .kind, false, none, .identity, none, none⟩, ⟨"on", .reference, false, none, .value, none, none⟩], none⟩]

/-- KINDS.answers.json's kinds. -/
def answerKinds : List KindDecl :=
  [
    ⟨"djangoa.token_obligation", [⟨"obligation", .string, false, some ["IDENT-7", "IDENT-9"], .identity, none, none⟩, ⟨"word", .string, true, some ["fails", "settings_not_read", "settings_not_declared", "walk_not_read", "middleware_not_read", "middleware_unbound", "middleware_not_stock", "middleware_not_template", "decorator_not_credited", "signin_middleware_absent", "decorators_not_read", "session_engine_not_default", "signin_backends_not_default", "file_not_read", "import_not_modelled", "no_entry", "view_parameter_default_not_read", "view_name_use_not_read", "view_store_effect_not_read", "view_store_not_read", "view_parts_use_not_read", "view_handed_on", "outside_form", "holds", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩]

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
  [⟨"django.token_assumption", "on", some "on_kind", none, none, none⟩]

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

end Assure.PythonDjangoTokenRulesRules
