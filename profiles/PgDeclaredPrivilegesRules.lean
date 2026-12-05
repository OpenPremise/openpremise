import profiles.RuleSetLookups
import profiles.RuleSetGaps
import grammar.OpsFold

/-! A profile group's rule set of the fourteenth operator as a term in the operator model's own types: the
print of tools/profile_rules_lean.py over the group's four files RULES.json, KINDS.maker.json,
KINDS.answers.json and WORDS.json, whose sha256 `source` holds. No line of this file is written by hand, and
it holds no theorem. What the term carries of the four files and what it leaves out is the program's own
text. -/

namespace Assure.PgDeclaredPrivilegesRules

open Assure.Vocab Assure.Ops Assure.RuleSet

/-- The four files this term is the print of, each with the sha256 of its bytes. -/
def source : List (String × String) :=
  [
    ("RULES.json", "6231352d91f27c91b26ef215400d2c4d8f089b270b946956894bcee13498b40a"),
    ("KINDS.maker.json", "ae7dc7cd127fb6fcee6de876ce60f4ac21e1d3cd0493b83f55dee2a4fd25552d"),
    ("KINDS.answers.json", "d99b983c1bd12ffb49a485ecafcf5b47d041550b0de4efdb942a01b5012f9e84"),
    ("WORDS.json", "017cb3c737b7ca0f5e30911613dead461509e88de46057a2d0669e916b65b0e8")]

/-- RULES.json, row 0. -/
def rule0 : EachRule where
  row :=
    { rule_id := "priv-1", profile := "pg-declared", schema_version := 1, phase := .parseBinding, priority := 0,
      source_order := 100, input_kind := ["pd.priv1_case"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.obligation", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pd.priv1_case", "pd.priv1_case"]
  relation := "pd.priv1_case"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"inputs"⟩, "refused", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.member, ⟨"inputs"⟩, "", ["major_unpinned", "predefined_unpinned"], none⟩], .selection, some "missing_premise"⟩,
    ⟨3, [⟨.member, ⟨"inputs"⟩, "", ["snapshot_unread", "roles_not_whole", "role_fields_not_whole", "dbowner_not_role", "collection_adds", "members_not_whole", "objects_not_whole", "acl_not_whole", "admins_not_whole", "owners_not_whole", "decl_not_whole", "defaults_not_whole"], none⟩], .selection, some "not_observed"⟩,
    ⟨4, [⟨.literal, ⟨"subjects"⟩, "absent", [], none⟩], .selection, some "no_case"⟩,
    ⟨5, [⟨.literal, ⟨"limit"⟩, "true", [], none⟩], .selection, some "not_evaluated"⟩,
    ⟨6, [⟨.literal, ⟨"premise_gap"⟩, "true", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨7, [⟨.literal, ⟨"method_gap"⟩, "true", [], none⟩], .selection, some "missing_method"⟩,
    ⟨8, [⟨.literal, ⟨"subjects"⟩, "none", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"inputs"⟩, "whole", [], none⟩, ⟨.literal, ⟨"subjects"⟩, "some", [], none⟩, ⟨.literal, ⟨"witness"⟩, "false", [], none⟩, ⟨.literal, ⟨"premise_gap"⟩, "false", [], none⟩, ⟨.literal, ⟨"method_gap"⟩, "false", [], none⟩, ⟨.literal, ⟨"limit"⟩, "false", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [], .selection, some "not_evaluated"⟩]⟩
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "PRIV-1"⟩]⟩
  expects := []
  cap := 64

/-- RULES.json, row 1. -/
def rule1 : EachRule where
  row :=
    { rule_id := "priv-2", profile := "pg-declared", schema_version := 1, phase := .parseBinding, priority := 0,
      source_order := 101, input_kind := ["pd.priv2_case"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.obligation", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pd.priv2_case", "pd.priv2_case"]
  relation := "pd.priv2_case"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"inputs"⟩, "refused", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.member, ⟨"inputs"⟩, "", ["major_unpinned", "predefined_unpinned"], none⟩], .selection, some "missing_premise"⟩,
    ⟨3, [⟨.member, ⟨"inputs"⟩, "", ["snapshot_unread", "roles_not_whole", "role_fields_not_whole", "dbowner_not_role", "collection_adds", "members_not_whole", "objects_not_whole", "acl_not_whole", "admins_not_whole", "owners_not_whole", "decl_not_whole", "defaults_not_whole"], none⟩], .selection, some "not_observed"⟩,
    ⟨4, [⟨.literal, ⟨"subjects"⟩, "absent", [], none⟩], .selection, some "no_case"⟩,
    ⟨5, [⟨.literal, ⟨"limit"⟩, "true", [], none⟩], .selection, some "not_evaluated"⟩,
    ⟨6, [⟨.literal, ⟨"subjects"⟩, "none", [], none⟩], .selection, some "vacuous"⟩,
    ⟨7, [⟨.literal, ⟨"witness"⟩, "true", [], none⟩], .selection, some "fails"⟩,
    ⟨8, [⟨.literal, ⟨"premise_gap"⟩, "true", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨9, [⟨.literal, ⟨"method_gap"⟩, "true", [], none⟩], .selection, some "missing_method"⟩,
    ⟨10, [⟨.literal, ⟨"inputs"⟩, "whole", [], none⟩, ⟨.literal, ⟨"subjects"⟩, "some", [], none⟩, ⟨.literal, ⟨"witness"⟩, "false", [], none⟩, ⟨.literal, ⟨"premise_gap"⟩, "false", [], none⟩, ⟨.literal, ⟨"method_gap"⟩, "false", [], none⟩, ⟨.literal, ⟨"limit"⟩, "false", [], none⟩], .selection, some "holds"⟩,
    ⟨11, [], .selection, some "not_evaluated"⟩]⟩
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "PRIV-2"⟩]⟩
  expects := []
  cap := 64

/-- RULES.json, row 2. -/
def rule2 : EachRule where
  row :=
    { rule_id := "priv-3", profile := "pg-declared", schema_version := 1, phase := .parseBinding, priority := 0,
      source_order := 102, input_kind := ["pd.priv3_case"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.obligation", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pd.priv3_case", "pd.priv3_case"]
  relation := "pd.priv3_case"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"inputs"⟩, "refused", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.member, ⟨"inputs"⟩, "", ["major_unpinned", "predefined_unpinned"], none⟩], .selection, some "missing_premise"⟩,
    ⟨3, [⟨.member, ⟨"inputs"⟩, "", ["snapshot_unread", "roles_not_whole", "role_fields_not_whole", "dbowner_not_role", "collection_adds", "members_not_whole", "objects_not_whole", "acl_not_whole", "admins_not_whole", "owners_not_whole", "decl_not_whole", "defaults_not_whole"], none⟩], .selection, some "not_observed"⟩,
    ⟨4, [⟨.literal, ⟨"subjects"⟩, "absent", [], none⟩], .selection, some "no_case"⟩,
    ⟨5, [⟨.literal, ⟨"limit"⟩, "true", [], none⟩], .selection, some "not_evaluated"⟩,
    ⟨6, [⟨.literal, ⟨"subjects"⟩, "none", [], none⟩], .selection, some "vacuous"⟩,
    ⟨7, [⟨.literal, ⟨"witness"⟩, "true", [], none⟩], .selection, some "fails"⟩,
    ⟨8, [⟨.literal, ⟨"premise_gap"⟩, "true", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨9, [⟨.literal, ⟨"method_gap"⟩, "true", [], none⟩], .selection, some "missing_method"⟩,
    ⟨10, [⟨.literal, ⟨"inputs"⟩, "whole", [], none⟩, ⟨.literal, ⟨"subjects"⟩, "some", [], none⟩, ⟨.literal, ⟨"witness"⟩, "false", [], none⟩, ⟨.literal, ⟨"premise_gap"⟩, "false", [], none⟩, ⟨.literal, ⟨"method_gap"⟩, "false", [], none⟩, ⟨.literal, ⟨"limit"⟩, "false", [], none⟩], .selection, some "holds"⟩,
    ⟨11, [], .selection, some "not_evaluated"⟩]⟩
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "PRIV-3"⟩]⟩
  expects := []
  cap := 64

/-- RULES.json, row 3. -/
def rule3 : EachRule where
  row :=
    { rule_id := "priv-4", profile := "pg-declared", schema_version := 1, phase := .parseBinding, priority := 0,
      source_order := 103, input_kind := ["pd.priv4_case"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.obligation", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pd.priv4_case", "pd.priv4_case"]
  relation := "pd.priv4_case"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"inputs"⟩, "refused", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.member, ⟨"inputs"⟩, "", ["major_unpinned", "predefined_unpinned"], none⟩], .selection, some "missing_premise"⟩,
    ⟨3, [⟨.member, ⟨"inputs"⟩, "", ["snapshot_unread", "roles_not_whole", "role_fields_not_whole", "dbowner_not_role", "collection_adds", "members_not_whole", "objects_not_whole", "acl_not_whole", "admins_not_whole", "owners_not_whole", "decl_not_whole", "defaults_not_whole"], none⟩], .selection, some "not_observed"⟩,
    ⟨4, [⟨.literal, ⟨"subjects"⟩, "absent", [], none⟩], .selection, some "no_case"⟩,
    ⟨5, [⟨.literal, ⟨"limit"⟩, "true", [], none⟩], .selection, some "not_evaluated"⟩,
    ⟨6, [⟨.literal, ⟨"subjects"⟩, "none", [], none⟩], .selection, some "vacuous"⟩,
    ⟨7, [⟨.literal, ⟨"witness"⟩, "true", [], none⟩], .selection, some "fails"⟩,
    ⟨8, [⟨.literal, ⟨"inputs"⟩, "whole", [], none⟩, ⟨.literal, ⟨"subjects"⟩, "some", [], none⟩, ⟨.literal, ⟨"witness"⟩, "false", [], none⟩, ⟨.literal, ⟨"premise_gap"⟩, "false", [], none⟩, ⟨.literal, ⟨"method_gap"⟩, "false", [], none⟩, ⟨.literal, ⟨"limit"⟩, "false", [], none⟩], .selection, some "holds"⟩,
    ⟨9, [], .selection, some "not_evaluated"⟩]⟩
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "PRIV-4"⟩]⟩
  expects := []
  cap := 64

/-- RULES.json, row 4. -/
def rule4 : EachRule where
  row :=
    { rule_id := "priv-5", profile := "pg-declared", schema_version := 1, phase := .parseBinding, priority := 0,
      source_order := 104, input_kind := ["pd.priv5_case"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.obligation", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pd.priv5_case", "pd.priv5_case"]
  relation := "pd.priv5_case"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"inputs"⟩, "refused", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.member, ⟨"inputs"⟩, "", ["major_unpinned", "predefined_unpinned"], none⟩], .selection, some "missing_premise"⟩,
    ⟨3, [⟨.member, ⟨"inputs"⟩, "", ["snapshot_unread", "roles_not_whole", "role_fields_not_whole", "dbowner_not_role", "collection_adds", "members_not_whole", "objects_not_whole", "acl_not_whole", "admins_not_whole", "owners_not_whole", "decl_not_whole", "defaults_not_whole"], none⟩], .selection, some "not_observed"⟩,
    ⟨4, [⟨.literal, ⟨"subjects"⟩, "absent", [], none⟩], .selection, some "no_case"⟩,
    ⟨5, [⟨.literal, ⟨"limit"⟩, "true", [], none⟩], .selection, some "not_evaluated"⟩,
    ⟨6, [⟨.literal, ⟨"subjects"⟩, "none", [], none⟩], .selection, some "vacuous"⟩,
    ⟨7, [⟨.literal, ⟨"premise_gap"⟩, "true", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨8, [⟨.literal, ⟨"witness"⟩, "true", [], none⟩], .selection, some "fails"⟩,
    ⟨9, [⟨.literal, ⟨"inputs"⟩, "whole", [], none⟩, ⟨.literal, ⟨"subjects"⟩, "some", [], none⟩, ⟨.literal, ⟨"witness"⟩, "false", [], none⟩, ⟨.literal, ⟨"premise_gap"⟩, "false", [], none⟩, ⟨.literal, ⟨"method_gap"⟩, "false", [], none⟩, ⟨.literal, ⟨"limit"⟩, "false", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [], .selection, some "not_evaluated"⟩]⟩
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "PRIV-5"⟩]⟩
  expects := []
  cap := 64

/-- RULES.json, row 5. -/
def rule5 : EachRule where
  row :=
    { rule_id := "priv-6", profile := "pg-declared", schema_version := 1, phase := .parseBinding, priority := 0,
      source_order := 105, input_kind := ["pd.priv6_case"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.obligation", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pd.priv6_case", "pd.priv6_case"]
  relation := "pd.priv6_case"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"inputs"⟩, "refused", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.member, ⟨"inputs"⟩, "", ["major_unpinned", "predefined_unpinned"], none⟩], .selection, some "missing_premise"⟩,
    ⟨3, [⟨.member, ⟨"inputs"⟩, "", ["snapshot_unread", "roles_not_whole", "role_fields_not_whole", "dbowner_not_role", "collection_adds", "members_not_whole", "objects_not_whole", "acl_not_whole", "admins_not_whole", "owners_not_whole", "decl_not_whole", "defaults_not_whole"], none⟩], .selection, some "not_observed"⟩,
    ⟨4, [⟨.literal, ⟨"subjects"⟩, "absent", [], none⟩], .selection, some "no_case"⟩,
    ⟨5, [⟨.literal, ⟨"limit"⟩, "true", [], none⟩], .selection, some "not_evaluated"⟩,
    ⟨6, [⟨.literal, ⟨"method_gap"⟩, "true", [], none⟩], .selection, some "missing_method"⟩,
    ⟨7, [⟨.literal, ⟨"witness"⟩, "true", [], none⟩], .selection, some "fails"⟩,
    ⟨8, [⟨.literal, ⟨"subjects"⟩, "none", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"inputs"⟩, "whole", [], none⟩, ⟨.literal, ⟨"subjects"⟩, "some", [], none⟩, ⟨.literal, ⟨"witness"⟩, "false", [], none⟩, ⟨.literal, ⟨"premise_gap"⟩, "false", [], none⟩, ⟨.literal, ⟨"method_gap"⟩, "false", [], none⟩, ⟨.literal, ⟨"limit"⟩, "false", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [], .selection, some "not_evaluated"⟩]⟩
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "PRIV-6"⟩]⟩
  expects := []
  cap := 64

/-- RULES.json, row 6. -/
def rule6 : EachRule where
  row :=
    { rule_id := "grant-option-policy", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 0, source_order := 106, input_kind := ["pd.gop_case"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.obligation", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pd.gop_case", "pd.gop_case"]
  relation := "pd.gop_case"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"inputs"⟩, "refused", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.member, ⟨"inputs"⟩, "", ["major_unpinned", "predefined_unpinned"], none⟩], .selection, some "missing_premise"⟩,
    ⟨3, [⟨.member, ⟨"inputs"⟩, "", ["snapshot_unread", "roles_not_whole", "role_fields_not_whole", "dbowner_not_role", "collection_adds", "members_not_whole", "objects_not_whole", "acl_not_whole", "admins_not_whole", "owners_not_whole", "decl_not_whole", "defaults_not_whole"], none⟩], .selection, some "not_observed"⟩,
    ⟨4, [⟨.literal, ⟨"subjects"⟩, "absent", [], none⟩], .selection, some "no_case"⟩,
    ⟨5, [⟨.literal, ⟨"limit"⟩, "true", [], none⟩], .selection, some "not_evaluated"⟩,
    ⟨6, [⟨.literal, ⟨"subjects"⟩, "none", [], none⟩], .selection, some "vacuous"⟩,
    ⟨7, [⟨.literal, ⟨"witness"⟩, "true", [], none⟩], .selection, some "fails"⟩,
    ⟨8, [⟨.literal, ⟨"inputs"⟩, "whole", [], none⟩, ⟨.literal, ⟨"subjects"⟩, "some", [], none⟩, ⟨.literal, ⟨"witness"⟩, "false", [], none⟩, ⟨.literal, ⟨"premise_gap"⟩, "false", [], none⟩, ⟨.literal, ⟨"method_gap"⟩, "false", [], none⟩, ⟨.literal, ⟨"limit"⟩, "false", [], none⟩], .selection, some "holds"⟩,
    ⟨9, [], .selection, some "not_evaluated"⟩]⟩
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "GRANT-OPTION-POLICY"⟩]⟩
  expects := []
  cap := 64

/-- RULES.json: the rows in the file's order. -/
def rules : List EachRule :=
  [rule0, rule1, rule2, rule3, rule4, rule5, rule6]

/-- KINDS.maker.json's kinds. -/
def makerKinds : List KindDecl :=
  [
    ⟨"pd.priv1_case", [⟨"doc", .string, false, some ["privileges"], .identity, none, none⟩, ⟨"inputs", .string, false, some ["whole", "snapshot_unread", "major_unpinned", "roles_not_whole", "role_fields_not_whole", "refused", "predefined_unpinned", "dbowner_not_role", "collection_adds", "members_not_whole", "objects_not_whole", "acl_not_whole", "admins_not_whole", "owners_not_whole", "decl_not_whole", "defaults_not_whole"], .value, none, none⟩, ⟨"subjects", .string, false, some ["absent", "none", "some"], .value, none, none⟩, ⟨"witness", .boolean, false, none, .value, none, none⟩, ⟨"premise_gap", .boolean, false, none, .value, none, none⟩, ⟨"method_gap", .boolean, false, none, .value, none, none⟩, ⟨"limit", .boolean, false, none, .value, none, none⟩], none⟩,
    ⟨"pd.priv2_case", [⟨"doc", .string, false, some ["privileges"], .identity, none, none⟩, ⟨"inputs", .string, false, some ["whole", "snapshot_unread", "major_unpinned", "roles_not_whole", "role_fields_not_whole", "refused", "predefined_unpinned", "dbowner_not_role", "collection_adds", "members_not_whole", "objects_not_whole", "acl_not_whole", "admins_not_whole", "owners_not_whole", "decl_not_whole", "defaults_not_whole"], .value, none, none⟩, ⟨"subjects", .string, false, some ["absent", "none", "some"], .value, none, none⟩, ⟨"witness", .boolean, false, none, .value, none, none⟩, ⟨"premise_gap", .boolean, false, none, .value, none, none⟩, ⟨"method_gap", .boolean, false, none, .value, none, none⟩, ⟨"limit", .boolean, false, none, .value, none, none⟩], none⟩,
    ⟨"pd.priv3_case", [⟨"doc", .string, false, some ["privileges"], .identity, none, none⟩, ⟨"inputs", .string, false, some ["whole", "snapshot_unread", "major_unpinned", "roles_not_whole", "role_fields_not_whole", "refused", "predefined_unpinned", "dbowner_not_role", "collection_adds", "members_not_whole", "objects_not_whole", "acl_not_whole", "admins_not_whole", "owners_not_whole", "decl_not_whole", "defaults_not_whole"], .value, none, none⟩, ⟨"subjects", .string, false, some ["absent", "none", "some"], .value, none, none⟩, ⟨"witness", .boolean, false, none, .value, none, none⟩, ⟨"premise_gap", .boolean, false, none, .value, none, none⟩, ⟨"method_gap", .boolean, false, none, .value, none, none⟩, ⟨"limit", .boolean, false, none, .value, none, none⟩], none⟩,
    ⟨"pd.priv4_case", [⟨"doc", .string, false, some ["privileges"], .identity, none, none⟩, ⟨"inputs", .string, false, some ["whole", "snapshot_unread", "major_unpinned", "roles_not_whole", "role_fields_not_whole", "refused", "predefined_unpinned", "dbowner_not_role", "collection_adds", "members_not_whole", "objects_not_whole", "acl_not_whole", "admins_not_whole", "owners_not_whole", "decl_not_whole", "defaults_not_whole"], .value, none, none⟩, ⟨"subjects", .string, false, some ["absent", "none", "some"], .value, none, none⟩, ⟨"witness", .boolean, false, none, .value, none, none⟩, ⟨"premise_gap", .boolean, false, none, .value, none, none⟩, ⟨"method_gap", .boolean, false, none, .value, none, none⟩, ⟨"limit", .boolean, false, none, .value, none, none⟩], none⟩,
    ⟨"pd.priv5_case", [⟨"doc", .string, false, some ["privileges"], .identity, none, none⟩, ⟨"inputs", .string, false, some ["whole", "snapshot_unread", "major_unpinned", "roles_not_whole", "role_fields_not_whole", "refused", "predefined_unpinned", "dbowner_not_role", "collection_adds", "members_not_whole", "objects_not_whole", "acl_not_whole", "admins_not_whole", "owners_not_whole", "decl_not_whole", "defaults_not_whole"], .value, none, none⟩, ⟨"subjects", .string, false, some ["absent", "none", "some"], .value, none, none⟩, ⟨"witness", .boolean, false, none, .value, none, none⟩, ⟨"premise_gap", .boolean, false, none, .value, none, none⟩, ⟨"method_gap", .boolean, false, none, .value, none, none⟩, ⟨"limit", .boolean, false, none, .value, none, none⟩], none⟩,
    ⟨"pd.priv6_case", [⟨"doc", .string, false, some ["privileges"], .identity, none, none⟩, ⟨"inputs", .string, false, some ["whole", "snapshot_unread", "major_unpinned", "roles_not_whole", "role_fields_not_whole", "refused", "predefined_unpinned", "dbowner_not_role", "collection_adds", "members_not_whole", "objects_not_whole", "acl_not_whole", "admins_not_whole", "owners_not_whole", "decl_not_whole", "defaults_not_whole"], .value, none, none⟩, ⟨"subjects", .string, false, some ["absent", "none", "some"], .value, none, none⟩, ⟨"witness", .boolean, false, none, .value, none, none⟩, ⟨"premise_gap", .boolean, false, none, .value, none, none⟩, ⟨"method_gap", .boolean, false, none, .value, none, none⟩, ⟨"limit", .boolean, false, none, .value, none, none⟩], none⟩,
    ⟨"pd.gop_case", [⟨"doc", .string, false, some ["privileges"], .identity, none, none⟩, ⟨"inputs", .string, false, some ["whole", "snapshot_unread", "major_unpinned", "roles_not_whole", "role_fields_not_whole", "refused", "predefined_unpinned", "dbowner_not_role", "collection_adds", "members_not_whole", "objects_not_whole", "acl_not_whole", "admins_not_whole", "owners_not_whole", "decl_not_whole", "defaults_not_whole"], .value, none, none⟩, ⟨"subjects", .string, false, some ["absent", "none", "some"], .value, none, none⟩, ⟨"witness", .boolean, false, none, .value, none, none⟩, ⟨"premise_gap", .boolean, false, none, .value, none, none⟩, ⟨"method_gap", .boolean, false, none, .value, none, none⟩, ⟨"limit", .boolean, false, none, .value, none, none⟩], none⟩]

/-- KINDS.answers.json's kinds. -/
def answerKinds : List KindDecl :=
  [
    ⟨"pda.obligation", [⟨"obligation", .string, false, some ["PRIV-1", "PRIV-2", "PRIV-3", "PRIV-4", "PRIV-5", "PRIV-6", "GRANT-OPTION-POLICY", "HBA-1", "HBA-2", "HBA-3", "HBA-4", "HBA-5", "HBA-6", "TLS-1", "TLS-2", "TLS-3", "TLS-4", "TLS-5", "REP-1", "REP-2", "REP-3", "REP-3-CONFIG", "RLS-1", "RLS-2", "RLS-3", "RLS-4", "SD-1", "SD-2", "SD-3", "SD-4", "SU-1", "SU-2", "SU-3", "SU-4", "LR-1", "LR-1-SCOPE", "LR-2", "LR-2-APPLY", "LR-3", "LR-4"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "missing_method", "our_limit", "missing_premise", "vacuous", "not_observed", "no_case", "representation", "not_evaluated"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩]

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
  []

/-- WORDS.json: the no-case word, each word with its reading, and the order. -/
def words : Fold.WordsFile where
  noCase := "no_case"
  words := [
    ⟨"holds", some .holds, none⟩,
    ⟨"fails", some .disproven, none⟩,
    ⟨"missing_method", some .notEstablished, none⟩,
    ⟨"our_limit", some .notEstablished, none⟩,
    ⟨"missing_premise", some .notEstablished, none⟩,
    ⟨"vacuous", some .notEstablished, none⟩,
    ⟨"not_observed", some .notEstablished, none⟩,
    ⟨"no_case", none, none⟩,
    ⟨"representation", some .notEstablished, none⟩,
    ⟨"not_evaluated", some .notEstablished, none⟩]
  order := ["not_evaluated", "representation", "missing_method", "our_limit", "missing_premise", "fails", "not_observed", "vacuous", "holds", "no_case"]

/-- WORDS.json's answer kinds, each with its stamp fields and their literals. -/
def answerStamps : List (String × List (String × List String)) :=
  [
    ("pda.su1", [("area", ["m7"]), ("obligation", ["SU-1"])]),
    ("pda.premr_part", [("area", ["premises"]), ("check", ["release_conflict"])]),
    ("pda.b67p_m7", [("area", ["m7"]), ("check", ["m7_prefix", "m7_name_empty", "m7_name_long", "m7_name_public", "m7_declname", "m7_roles_twice"])]),
    ("pda.b67p_m7_k2", [("area", ["m7"]), ("check", ["m7_prefix", "m7_name_empty", "m7_name_long", "m7_name_public", "m7_declname", "m7_roles_twice"])]),
    ("pda.fold_part", [("for", ["SU-1"]), ("part", ["su1", "premr", "b67p_m7", "b67p_m7_k2"])]),
    ("pda.obligation", [("obligation", ["PRIV-1", "PRIV-2", "PRIV-3", "PRIV-4", "PRIV-5", "PRIV-6", "GRANT-OPTION-POLICY", "HBA-1", "HBA-2", "HBA-3", "HBA-4", "HBA-5", "HBA-6", "TLS-1", "TLS-2", "TLS-3", "TLS-4", "TLS-5", "REP-1", "REP-2", "REP-3", "REP-3-CONFIG", "RLS-1", "RLS-2", "RLS-3", "RLS-4", "SD-1", "SD-2", "SD-3", "SD-4", "SU-1", "SU-2", "SU-3", "SU-4", "LR-1", "LR-1-SCOPE", "LR-2", "LR-2-APPLY", "LR-3", "LR-4"])]),
    ("pda.su2", [("area", ["m7"]), ("obligation", ["SU-2"])]),
    ("pda.su3", [("area", ["m7"]), ("obligation", ["SU-3"])]),
    ("pda.su4", [("area", ["m7"]), ("obligation", ["SU-4"])]),
    ("pda.su4_owner", [("area", ["m7"]), ("obligation", ["SU-4"])]),
    ("pda.fold_part_su2", [("for", ["SU-2"]), ("part", ["su2", "premr", "b67p_m7", "b67p_m7_k2"])]),
    ("pda.fold_part_su3", [("for", ["SU-3"]), ("part", ["su3", "premr", "b67p_m7", "b67p_m7_k2"])]),
    ("pda.fold_part_su4", [("for", ["SU-4"]), ("part", ["su4", "su4_owner", "premr", "b67p_m7", "b67p_m7_k2"])]),
    ("pda.tls_1", [("area", ["m3"]), ("obligation", ["TLS-1"])]),
    ("pda.tls_1_doc", [("area", ["m3"]), ("obligation", ["TLS-1"])]),
    ("pda.tls_2", [("area", ["m3"]), ("obligation", ["TLS-2"])]),
    ("pda.tls_2_doc", [("area", ["m3"]), ("obligation", ["TLS-2"])]),
    ("pda.tls_3", [("area", ["m3"]), ("obligation", ["TLS-3"])]),
    ("pda.tls_3_doc", [("area", ["m3"]), ("obligation", ["TLS-3"])]),
    ("pda.tls_4", [("area", ["m3"]), ("obligation", ["TLS-4"])]),
    ("pda.tls_5", [("area", ["m3"]), ("obligation", ["TLS-5"])]),
    ("pda.tlsp_m3_23", [("area", ["m3"]), ("check", ["tlsp_uentry", "tlsp_uentry_len", "tlsp_ext", "tlsp_method"])]),
    ("pda.tlsp_m3_23r", [("area", ["m3"]), ("check", ["tlsp_uentry", "tlsp_uentry_len", "tlsp_ext", "tlsp_method"])]),
    ("pda.tlsp_m3_2", [("area", ["m3"]), ("check", ["tlsp_sslfiles"])]),
    ("pda.tlsp_m3_3", [("area", ["m3"]), ("check", ["tlsp_ccert", "tlsp_ccert_nossl", "tlsp_cert_nossl"])]),
    ("pda.tlsp_m3_4", [("area", ["m3"]), ("check", ["tlsp_minp", "tlsp_floor"])]),
    ("pda.tlsp_m3_4d", [("area", ["m3"]), ("check", ["tlsp_minp", "tlsp_floor"])]),
    ("pda.tlsp_m3_5", [("area", ["m3"]), ("check", ["tlsp_kmode", "tlsp_kowner"])]),
    ("pda.tlsp_m3_g03", [("area", ["m3"]), ("check", ["tlsp_applying"])]),
    ("pda.tlsp_m3_ch", [("area", ["m3"]), ("check", ["tlsp_channel"])]),
    ("pda.tls_fold_1", [("for", ["TLS-1"]), ("part", ["tls_1", "tls_1_doc", "tlsp_m3_g03", "tlsp_m3_ch", "tlsp_m3_23", "tlsp_m3_23r", "tlsp_m3_2", "tlsp_m3_3", "tlsp_m3_4", "tlsp_m3_4d", "tlsp_m3_5"])]),
    ("pda.tls_fold_2", [("for", ["TLS-2"]), ("part", ["tls_2", "tls_2_doc", "tlsp_m3_g03", "tlsp_m3_ch", "tlsp_m3_23", "tlsp_m3_23r", "tlsp_m3_2", "tlsp_m3_3", "tlsp_m3_4", "tlsp_m3_4d", "tlsp_m3_5"])]),
    ("pda.tls_fold_3", [("for", ["TLS-3"]), ("part", ["tls_3", "tls_3_doc", "tlsp_m3_g03", "tlsp_m3_ch", "tlsp_m3_23", "tlsp_m3_23r", "tlsp_m3_2", "tlsp_m3_3", "tlsp_m3_4", "tlsp_m3_4d", "tlsp_m3_5"])]),
    ("pda.tls_fold_4", [("for", ["TLS-4"]), ("part", ["tls_4", "tlsp_m3_g03", "tlsp_m3_ch", "tlsp_m3_23", "tlsp_m3_23r", "tlsp_m3_2", "tlsp_m3_3", "tlsp_m3_4", "tlsp_m3_4d", "tlsp_m3_5"])]),
    ("pda.tls_fold_5", [("for", ["TLS-5"]), ("part", ["tls_5", "tlsp_m3_g03", "tlsp_m3_ch", "tlsp_m3_23", "tlsp_m3_23r", "tlsp_m3_2", "tlsp_m3_3", "tlsp_m3_4", "tlsp_m3_4d", "tlsp_m3_5"])]),
    ("pda.rls_premr_part", [("area", ["premises"]), ("check", ["release_conflict"])]),
    ("pda.rls_rls1", [("area", ["m5"]), ("obligation", ["RLS-1"])]),
    ("pda.rls_rls2", [("area", ["m5"]), ("obligation", ["RLS-2"])]),
    ("pda.rls_rls2_req", [("area", ["m5"]), ("obligation", ["RLS-2"])]),
    ("pda.rls_rls3", [("area", ["m5"]), ("obligation", ["RLS-3"])]),
    ("pda.rls_rls4", [("area", ["m5"]), ("obligation", ["RLS-4"])]),
    ("pda.rlsp_part", [("area", ["m5"]), ("check", ["c01", "c03", "c04", "c20"])]),
    ("pda.rlsp_part_234", [("area", ["m5"]), ("check", ["c02"])]),
    ("pda.rlsp_part_2", [("area", ["m5"]), ("check", ["c10"])]),
    ("pda.rlsp_part_3", [("area", ["m5"]), ("check", ["c11"])]),
    ("pda.rlsp_part_k2", [("area", ["m5"]), ("check", ["c01", "c03", "c04", "c20"])]),
    ("pda.rls_fold_1", [("for", ["RLS-1"]), ("part", ["rls1", "rlsp", "rlsp_k2", "premr"])]),
    ("pda.rls_fold_2", [("for", ["RLS-2"]), ("part", ["rls2", "rls2req", "rlsp", "rlsp_k2", "rlsp_234", "rlsp_2", "premr"])]),
    ("pda.rls_fold_3", [("for", ["RLS-3"]), ("part", ["rls3", "rlsp", "rlsp_k2", "rlsp_234", "rlsp_3", "premr"])]),
    ("pda.rls_fold_4", [("for", ["RLS-4"]), ("part", ["rls4", "rlsp", "rlsp_k2", "rlsp_234", "premr"])]),
    ("pda.hba_1", [("area", ["m2"]), ("obligation", ["HBA-1"])]),
    ("pda.hba_2", [("area", ["m2"]), ("obligation", ["HBA-2"])]),
    ("pda.hba_3", [("area", ["m2"]), ("obligation", ["HBA-3"])]),
    ("pda.hba_4", [("area", ["m2"]), ("obligation", ["HBA-4"])]),
    ("pda.hba_5", [("area", ["m2"]), ("obligation", ["HBA-5"])]),
    ("pda.hba_6", [("area", ["m2"]), ("obligation", ["HBA-6"])]),
    ("pda.hbap_part", [("area", ["m2"]), ("check", ["entry_form", "user_quoted", "db_quoted", "rule_addr", "rule_ext", "user_form", "db_form", "entry_repeat", "rule_method"])]),
    ("pda.hbap_part_cc", [("area", ["m2"]), ("check", ["rule_cc", "rule_cc_type", "rule_cert_type"])]),
    ("pda.hbap_part_flow", [("area", ["m2"]), ("check", ["flow_addr", "flow_fields", "flow_method", "flow_rid"])]),
    ("pda.hbap_part_doc", [("area", ["m2"]), ("check", ["doc_domain"])]),
    ("pda.hbap_part_docflow", [("area", ["m2"]), ("check", ["doc_flow"])]),
    ("pda.hba_fold_hba1", [("for", ["HBA-1"]), ("part", ["hba_1", "hbap_part", "hbap_part_cc", "hbap_part_flow", "hbap_part_doc", "hbap_part_docflow", "hba_roles_read"])]),
    ("pda.hba_fold_hba2", [("for", ["HBA-2"]), ("part", ["hba_2", "hbap_part", "hbap_part_cc", "hbap_part_flow", "hbap_part_doc", "hbap_part_docflow", "hba_roles_read"])]),
    ("pda.hba_fold_hba3", [("for", ["HBA-3"]), ("part", ["hba_3", "hbap_part", "hbap_part_cc", "hbap_part_flow", "hbap_part_doc", "hbap_part_docflow", "hba_roles_read"])]),
    ("pda.hba_fold_hba4", [("for", ["HBA-4"]), ("part", ["hba_4", "hbap_part", "hbap_part_cc", "hbap_part_flow", "hbap_part_doc", "hbap_part_docflow", "hba_roles_read"])]),
    ("pda.hba_fold_hba5", [("for", ["HBA-5"]), ("part", ["hba_5", "hbap_part", "hbap_part_cc", "hbap_part_flow", "hbap_part_doc", "hbap_part_docflow", "hba_roles_read"])]),
    ("pda.hba_fold_hba6", [("for", ["HBA-6"]), ("part", ["hba_6", "hbap_part", "hbap_part_cc", "hbap_part_flow", "hbap_part_doc", "hbap_part_docflow", "hba_roles_read"])]),
    ("pda.hba_roles_read", [("area", ["m2"]), ("check", ["roles_read"])]),
    ("pda.sd1", [("area", ["m6"]), ("obligation", ["SD-1"])]),
    ("pda.sd1_auth", [("area", ["m6"]), ("obligation", ["SD-1"])]),
    ("pda.sd1_schema", [("area", ["m6"]), ("obligation", ["SD-1"])]),
    ("pda.sd1_acl", [("area", ["m6"]), ("obligation", ["SD-1"])]),
    ("pda.sd1_db", [("area", ["m6"]), ("obligation", ["SD-1"])]),
    ("pda.sd3", [("area", ["m6"]), ("obligation", ["SD-3"])]),
    ("pda.sd3_auth", [("area", ["m6"]), ("obligation", ["SD-3"])]),
    ("pda.sd3_schema", [("area", ["m6"]), ("obligation", ["SD-3"])]),
    ("pda.sd3_acl", [("area", ["m6"]), ("obligation", ["SD-3"])]),
    ("pda.sd3_db", [("area", ["m6"]), ("obligation", ["SD-3"])]),
    ("pda.sd2", [("area", ["m6"]), ("obligation", ["SD-2"])]),
    ("pda.sd4", [("area", ["m6"]), ("obligation", ["SD-4"])]),
    ("pda.sd2_auth", [("area", ["m6"]), ("obligation", ["SD-2"])]),
    ("pda.sd4_auth", [("area", ["m6"]), ("obligation", ["SD-4"])]),
    ("pda.sd1_fold_part", [("for", ["SD-1"]), ("part", ["sd1", "sd1auth", "sd1schema", "sd1acl", "sd1db", "premr"])]),
    ("pda.sd3_fold_part", [("for", ["SD-3"]), ("part", ["sd3", "sd3auth", "sd3schema", "sd3acl", "sd3db", "premr"])]),
    ("pda.sd2_fold_part", [("for", ["SD-2"]), ("part", ["sd2", "sd2auth", "premr"])]),
    ("pda.sd4_fold_part", [("for", ["SD-4"]), ("part", ["sd4", "sd4auth", "premr"])])]

end Assure.PgDeclaredPrivilegesRules
