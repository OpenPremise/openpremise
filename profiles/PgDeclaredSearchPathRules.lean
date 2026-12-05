import profiles.RuleSetLookups
import profiles.RuleSetGaps
import grammar.OpsFold

/-! A profile group's rule set of the fourteenth operator as a term in the operator model's own types: the
print of tools/profile_rules_lean.py over the group's four files RULES.json, KINDS.maker.json,
KINDS.answers.json and WORDS.json, whose sha256 `source` holds. No line of this file is written by hand, and
it holds no theorem. What the term carries of the four files and what it leaves out is the program's own
text. -/

namespace Assure.PgDeclaredSearchPathRules

open Assure.Vocab Assure.Ops Assure.RuleSet

/-- The four files this term is the print of, each with the sha256 of its bytes. -/
def source : List (String × String) :=
  [
    ("RULES.json", "a4fc4fc4a41e632e0156cf10ca2051e010d9d03b17c360de70ad817f88a7031a"),
    ("KINDS.maker.json", "b9d21d5391261fd2cc5870715da509e6ecb0c4e57e9f5fe73acbc2a48879bf2a"),
    ("KINDS.answers.json", "c4e79e171c0e521a1df3f1337cbb8de6d41562c18278e85c5b3dd4506d96c46b"),
    ("WORDS.json", "017cb3c737b7ca0f5e30911613dead461509e88de46057a2d0669e916b65b0e8")]

/-- RULES.json, row 0. -/
def rule0 : EachRule where
  row :=
    { rule_id := "sd1", profile := "pg-declared", schema_version := 1, phase := .parseBinding, priority := 0,
      source_order := 13, input_kind := ["pd.function"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.sd1", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pd.function", "pd.function"]
  relation := "pd.function"
  order := .source
  keys := [⟨⟨"function"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.member, ⟨"auth_given"⟩, "", ["false", "absent"], none⟩], .selection, some "missing_premise"⟩,
    ⟨2, [⟨.literal, ⟨"auth_given"⟩, "not_bool", [], none⟩], .selection, some "representation"⟩,
    ⟨3, [⟨.literal, ⟨"untr_state"⟩, "absent", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨4, [⟨.member, ⟨"untr_state"⟩, "", ["not_of_type", "item_empty", "item_over_length", "name_twice"], none⟩], .selection, some "representation"⟩,
    ⟨5, [⟨.literal, ⟨"ool_given"⟩, "true", [], none⟩, ⟨.literal, ⟨"untr_listed"⟩, "nonempty", [], none⟩], .selection, some "representation"⟩,
    ⟨6, [⟨.literal, ⟨"sp_state"⟩, "no_caller", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨7, [⟨.literal, ⟨"fn_state"⟩, "no_definer", [], none⟩], .selection, some "no_case"⟩,
    ⟨8, [⟨.literal, ⟨"fn_state"⟩, "several_definers", [], none⟩], .selection, some "representation"⟩,
    ⟨9, [⟨.member, ⟨"fn_state"⟩, "", ["list_absent", "not_a_list", "row_unreadable"], none⟩], .selection, some "not_observed"⟩,
    ⟨10, [⟨.literal, ⟨"fn_path_state"⟩, "not_set", [], none⟩, ⟨.literal, ⟨"own_super_sent"⟩, "yes", [], none⟩, ⟨.literal, ⟨"own_super_t"⟩, "yes", [], none⟩], .selection, some "fails"⟩,
    ⟨11, [⟨.literal, ⟨"fn_path_state"⟩, "not_set", [], none⟩, ⟨.literal, ⟨"own_bypass_sent"⟩, "yes", [], none⟩, ⟨.literal, ⟨"own_bypass_t"⟩, "yes", [], none⟩], .selection, some "fails"⟩,
    ⟨12, [⟨.literal, ⟨"fn_path_state"⟩, "not_set", [], none⟩, ⟨.literal, ⟨"own_cr_sent"⟩, "yes", [], none⟩, ⟨.literal, ⟨"own_cr_t"⟩, "yes", [], none⟩], .selection, some "fails"⟩,
    ⟨13, [⟨.literal, ⟨"fn_path_state"⟩, "set", [], none⟩, ⟨.literal, ⟨"fn_path_last_temp"⟩, "false", [], none⟩, ⟨.literal, ⟨"own_super_sent"⟩, "yes", [], none⟩, ⟨.literal, ⟨"own_super_t"⟩, "yes", [], none⟩], .selection, some "fails"⟩,
    ⟨14, [⟨.literal, ⟨"fn_path_state"⟩, "set", [], none⟩, ⟨.literal, ⟨"fn_path_last_temp"⟩, "false", [], none⟩, ⟨.literal, ⟨"own_bypass_sent"⟩, "yes", [], none⟩, ⟨.literal, ⟨"own_bypass_t"⟩, "yes", [], none⟩], .selection, some "fails"⟩,
    ⟨15, [⟨.literal, ⟨"fn_path_state"⟩, "set", [], none⟩, ⟨.literal, ⟨"fn_path_last_temp"⟩, "false", [], none⟩, ⟨.literal, ⟨"own_cr_sent"⟩, "yes", [], none⟩, ⟨.literal, ⟨"own_cr_t"⟩, "yes", [], none⟩], .selection, some "fails"⟩,
    ⟨16, [⟨.literal, ⟨"own_super_sent"⟩, "yes", [], none⟩, ⟨.literal, ⟨"own_super_f"⟩, "yes", [], none⟩, ⟨.literal, ⟨"own_bypass_sent"⟩, "yes", [], none⟩, ⟨.literal, ⟨"own_bypass_f"⟩, "yes", [], none⟩, ⟨.literal, ⟨"own_cr_sent"⟩, "yes", [], none⟩, ⟨.literal, ⟨"own_cr_f"⟩, "yes", [], none⟩], .selection, some "vacuous"⟩,
    ⟨17, [⟨.literal, ⟨"fn_path_state"⟩, "not_known", [], none⟩], .selection, some "not_observed"⟩,
    ⟨18, [⟨.literal, ⟨"fn_path_state"⟩, "not_sent", [], none⟩], .selection, some "not_observed"⟩,
    ⟨19, [⟨.member, ⟨"edges_read"⟩, "", ["unread", "row_unreadable"], none⟩], .selection, some "not_observed"⟩,
    ⟨20, [⟨.literal, ⟨"role_absent"⟩, "found", [], none⟩], .selection, some "not_observed"⟩,
    ⟨21, [⟨.literal, ⟨"fn_path_state"⟩, "set", [], none⟩, ⟨.literal, ⟨"fn_path_last_temp"⟩, "true", [], none⟩, ⟨.literal, ⟨"own_super_sent"⟩, "yes", [], none⟩, ⟨.literal, ⟨"own_super_t"⟩, "yes", [], none⟩, ⟨.literal, ⟨"roles_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"schemas_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"fpath_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"edges_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"auth_given"⟩, "true", [], none⟩, ⟨.literal, ⟨"untr_state"⟩, "declared", [], none⟩], .selection, some "holds"⟩,
    ⟨22, [⟨.literal, ⟨"fn_path_state"⟩, "set", [], none⟩, ⟨.literal, ⟨"fn_path_last_temp"⟩, "true", [], none⟩, ⟨.literal, ⟨"own_bypass_sent"⟩, "yes", [], none⟩, ⟨.literal, ⟨"own_bypass_t"⟩, "yes", [], none⟩, ⟨.literal, ⟨"roles_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"schemas_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"fpath_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"edges_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"auth_given"⟩, "true", [], none⟩, ⟨.literal, ⟨"untr_state"⟩, "declared", [], none⟩], .selection, some "holds"⟩,
    ⟨23, [⟨.literal, ⟨"fn_path_state"⟩, "set", [], none⟩, ⟨.literal, ⟨"fn_path_last_temp"⟩, "true", [], none⟩, ⟨.literal, ⟨"own_cr_sent"⟩, "yes", [], none⟩, ⟨.literal, ⟨"own_cr_t"⟩, "yes", [], none⟩, ⟨.literal, ⟨"roles_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"schemas_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"fpath_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"edges_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"auth_given"⟩, "true", [], none⟩, ⟨.literal, ⟨"untr_state"⟩, "declared", [], none⟩], .selection, some "holds"⟩,
    ⟨24, [], .selection, some "not_observed"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "m6"⟩, ⟨⟨"obligation"⟩, none, some "SD-1"⟩]⟩
  expects := []
  cap := 4

/-- RULES.json, row 1. -/
def rule1 : EachRule where
  row :=
    { rule_id := "sd1auth", profile := "pg-declared", schema_version := 1, phase := .parseBinding, priority := 0,
      source_order := 14, input_kind := ["pd.sd_role"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.sd1_auth", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pd.sd_role", "pd.sd_role"]
  relation := "pd.sd_role"
  order := .source
  keys := [⟨⟨"name"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"sd1_vacuous"⟩, "true", [], none⟩], .selection, some "no_case"⟩,
    ⟨2, [⟨.member, ⟨"untr_state"⟩, "", ["absent", "not_of_type", "item_empty", "item_over_length", "name_twice"], none⟩], .selection, some "no_case"⟩,
    ⟨3, [⟨.literal, ⟨"is_untr"⟩, "unlisted", [], none⟩, ⟨.literal, ⟨"untr_state"⟩, "declared", [], none⟩, ⟨.literal, ⟨"granted"⟩, "not_granted", [], none⟩, ⟨.literal, ⟨"edges_read"⟩, "complete", [], none⟩], .selection, some "no_case"⟩,
    ⟨4, [⟨.literal, ⟨"is_untr"⟩, "unlisted", [], none⟩, ⟨.literal, ⟨"untr_state"⟩, "declared", [], none⟩, ⟨.literal, ⟨"superuser_sent"⟩, "true", [], none⟩, ⟨.literal, ⟨"su_f"⟩, "yes", [], none⟩, ⟨.literal, ⟨"createrole_sent"⟩, "true", [], none⟩, ⟨.literal, ⟨"cr_f"⟩, "yes", [], none⟩], .selection, some "no_case"⟩,
    ⟨5, [⟨.literal, ⟨"is_untr"⟩, "unlisted", [], none⟩, ⟨.literal, ⟨"untr_state"⟩, "declared", [], none⟩], .selection, some "not_observed"⟩,
    ⟨6, [⟨.literal, ⟨"is_untr"⟩, "listed", [], none⟩, ⟨.literal, ⟨"superuser_sent"⟩, "true", [], none⟩, ⟨.literal, ⟨"superuser"⟩, "true", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨7, [⟨.literal, ⟨"is_untr"⟩, "listed", [], none⟩, ⟨.literal, ⟨"createrole_sent"⟩, "true", [], none⟩, ⟨.literal, ⟨"createrole"⟩, "true", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨8, [⟨.literal, ⟨"is_untr"⟩, "listed", [], none⟩, ⟨.literal, ⟨"superuser_sent"⟩, "true", [], none⟩, ⟨.literal, ⟨"superuser"⟩, "false", [], none⟩, ⟨.literal, ⟨"createrole_sent"⟩, "true", [], none⟩, ⟨.literal, ⟨"createrole"⟩, "false", [], none⟩], .selection, some "no_case"⟩,
    ⟨9, [], .selection, some "not_observed"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "m6"⟩, ⟨⟨"obligation"⟩, none, some "SD-1"⟩]⟩
  expects := []
  cap := 4096

/-- RULES.json, row 2. -/
def rule2 : EachRule where
  row :=
    { rule_id := "sd1schema", profile := "pg-declared", schema_version := 1, phase := .parseBinding, priority := 0,
      source_order := 15, input_kind := ["pd.schema"], bindings := ["over"], selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.sd1_schema", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pd.schema", "pd.schema"]
  relation := "pd.schema"
  order := .source
  keys := [⟨⟨"name"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"fpath_read"⟩, "not_known", [], none⟩], .selection, some "no_case"⟩,
    ⟨2, [⟨.literal, ⟨"on_fpath"⟩, "off", [], none⟩, ⟨.literal, ⟨"fpath_read"⟩, "complete", [], none⟩], .selection, some "no_case"⟩,
    ⟨3, [⟨.literal, ⟨"own_super_sent"⟩, "yes", [], none⟩, ⟨.literal, ⟨"own_super_f"⟩, "yes", [], none⟩, ⟨.literal, ⟨"own_bypass_sent"⟩, "yes", [], none⟩, ⟨.literal, ⟨"own_bypass_f"⟩, "yes", [], none⟩, ⟨.literal, ⟨"own_cr_sent"⟩, "yes", [], none⟩, ⟨.literal, ⟨"own_cr_f"⟩, "yes", [], none⟩], .selection, some "no_case"⟩,
    ⟨4, [⟨.literal, ⟨"on_fpath"⟩, "on", [], none⟩, ⟨.literal, ⟨"owner_held"⟩, "no_owner", [], none⟩], .selection, some "not_observed"⟩,
    ⟨5, [⟨.literal, ⟨"on_fpath"⟩, "on", [], none⟩, ⟨.literal, ⟨"owner_untr"⟩, "listed", [], none⟩, ⟨.literal, ⟨"own_super_sent"⟩, "yes", [], none⟩, ⟨.literal, ⟨"own_super_t"⟩, "yes", [], none⟩], .selection, some "fails"⟩,
    ⟨6, [⟨.literal, ⟨"on_fpath"⟩, "on", [], none⟩, ⟨.literal, ⟨"owner_untr"⟩, "listed", [], none⟩, ⟨.literal, ⟨"own_bypass_sent"⟩, "yes", [], none⟩, ⟨.literal, ⟨"own_bypass_t"⟩, "yes", [], none⟩, ⟨.literal, ⟨"own_usage"⟩, "yes", [], none⟩], .selection, some "fails"⟩,
    ⟨7, [⟨.literal, ⟨"on_fpath"⟩, "on", [], none⟩, ⟨.literal, ⟨"owner_untr"⟩, "listed", [], none⟩, ⟨.literal, ⟨"own_bypass_sent"⟩, "yes", [], none⟩, ⟨.literal, ⟨"own_bypass_t"⟩, "yes", [], none⟩, ⟨.literal, ⟨"pub_usage"⟩, "yes", [], none⟩], .selection, some "fails"⟩,
    ⟨8, [⟨.literal, ⟨"on_fpath"⟩, "on", [], none⟩, ⟨.literal, ⟨"owner_untr"⟩, "listed", [], none⟩, ⟨.literal, ⟨"own_bypass_sent"⟩, "yes", [], none⟩, ⟨.literal, ⟨"own_bypass_t"⟩, "yes", [], none⟩, ⟨.literal, ⟨"owner_is_fn"⟩, "yes", [], none⟩, ⟨.literal, ⟨"acl_state"⟩, "null", [], none⟩], .selection, some "fails"⟩,
    ⟨9, [⟨.literal, ⟨"on_fpath"⟩, "on", [], none⟩, ⟨.literal, ⟨"owner_untr"⟩, "listed", [], none⟩, ⟨.literal, ⟨"own_cr_sent"⟩, "yes", [], none⟩, ⟨.literal, ⟨"own_cr_t"⟩, "yes", [], none⟩, ⟨.literal, ⟨"own_usage"⟩, "yes", [], none⟩], .selection, some "fails"⟩,
    ⟨10, [⟨.literal, ⟨"on_fpath"⟩, "on", [], none⟩, ⟨.literal, ⟨"owner_untr"⟩, "listed", [], none⟩, ⟨.literal, ⟨"own_cr_sent"⟩, "yes", [], none⟩, ⟨.literal, ⟨"own_cr_t"⟩, "yes", [], none⟩, ⟨.literal, ⟨"pub_usage"⟩, "yes", [], none⟩], .selection, some "fails"⟩,
    ⟨11, [⟨.literal, ⟨"on_fpath"⟩, "on", [], none⟩, ⟨.literal, ⟨"owner_untr"⟩, "listed", [], none⟩, ⟨.literal, ⟨"own_cr_sent"⟩, "yes", [], none⟩, ⟨.literal, ⟨"own_cr_t"⟩, "yes", [], none⟩, ⟨.literal, ⟨"owner_is_fn"⟩, "yes", [], none⟩, ⟨.literal, ⟨"acl_state"⟩, "null", [], none⟩], .selection, some "fails"⟩,
    ⟨12, [⟨.literal, ⟨"on_fpath"⟩, "on", [], none⟩, ⟨.literal, ⟨"owner_untr"⟩, "listed", [], none⟩, ⟨.literal, ⟨"own_bypass_sent"⟩, "yes", [], none⟩, ⟨.literal, ⟨"own_bypass_t"⟩, "yes", [], none⟩], .selection, some "not_observed"⟩,
    ⟨13, [⟨.literal, ⟨"on_fpath"⟩, "on", [], none⟩, ⟨.literal, ⟨"owner_untr"⟩, "listed", [], none⟩, ⟨.literal, ⟨"own_cr_sent"⟩, "yes", [], none⟩, ⟨.literal, ⟨"own_cr_t"⟩, "yes", [], none⟩], .selection, some "not_observed"⟩,
    ⟨14, [⟨.literal, ⟨"on_fpath"⟩, "on", [], none⟩, ⟨.member, ⟨"acl_state"⟩, "", ["null", "unreadable", "not_sent"], none⟩], .selection, some "not_observed"⟩,
    ⟨15, [⟨.literal, ⟨"on_fpath"⟩, "on", [], none⟩, ⟨.literal, ⟨"owner"⟩, "pg_database_owner", [], none⟩], .selection, some "not_observed"⟩,
    ⟨16, [⟨.literal, ⟨"on_fpath"⟩, "on", [], none⟩, ⟨.literal, ⟨"owner_granted"⟩, "granted", [], none⟩], .selection, some "not_observed"⟩,
    ⟨17, [⟨.literal, ⟨"on_fpath"⟩, "on", [], none⟩, ⟨.literal, ⟨"owner_untr"⟩, "unlisted", [], none⟩, ⟨.literal, ⟨"owner_granted"⟩, "not_granted", [], none⟩, ⟨.literal, ⟨"owner_held"⟩, "held", [], none⟩, ⟨.literal, ⟨"acl_state"⟩, "listed", [], none⟩, ⟨.literal, ⟨"untr_state"⟩, "declared", [], none⟩, ⟨.literal, ⟨"edges_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"fpath_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"roles_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"schemas_read"⟩, "complete", [], none⟩], .selection, some "holds"⟩,
    ⟨18, [], .selection, some "not_observed"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "m6"⟩, ⟨⟨"obligation"⟩, none, some "SD-1"⟩]⟩
  expects := []
  cap := 4096

/-- RULES.json, row 3. -/
def rule3 : EachRule where
  row :=
    { rule_id := "sd1acl", profile := "pg-declared", schema_version := 1, phase := .parseBinding, priority := 0,
      source_order := 16, input_kind := ["pd.schema_acl_item"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.sd1_acl", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pd.schema_acl_item", "pd.schema_acl_item"]
  relation := "pd.schema_acl_item"
  order := .source
  keys := [⟨⟨"schema"⟩, .string⟩, ⟨⟨"index"⟩, .int⟩]
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"fpath_read"⟩, "not_known", [], none⟩], .selection, some "no_case"⟩,
    ⟨2, [⟨.literal, ⟨"on_fpath"⟩, "off", [], none⟩, ⟨.literal, ⟨"fpath_read"⟩, "complete", [], none⟩], .selection, some "no_case"⟩,
    ⟨3, [⟨.literal, ⟨"create"⟩, "false", [], none⟩], .selection, some "no_case"⟩,
    ⟨4, [⟨.literal, ⟨"own_super_sent"⟩, "yes", [], none⟩, ⟨.literal, ⟨"own_super_f"⟩, "yes", [], none⟩, ⟨.literal, ⟨"own_bypass_sent"⟩, "yes", [], none⟩, ⟨.literal, ⟨"own_bypass_f"⟩, "yes", [], none⟩, ⟨.literal, ⟨"own_cr_sent"⟩, "yes", [], none⟩, ⟨.literal, ⟨"own_cr_f"⟩, "yes", [], none⟩], .selection, some "no_case"⟩,
    ⟨5, [⟨.literal, ⟨"on_fpath"⟩, "on", [], none⟩, ⟨.literal, ⟨"create"⟩, "true", [], none⟩, ⟨.literal, ⟨"to_all"⟩, "true", [], none⟩, ⟨.literal, ⟨"untr_listed"⟩, "nonempty", [], none⟩, ⟨.literal, ⟨"own_super_sent"⟩, "yes", [], none⟩, ⟨.literal, ⟨"own_super_t"⟩, "yes", [], none⟩], .selection, some "fails"⟩,
    ⟨6, [⟨.literal, ⟨"on_fpath"⟩, "on", [], none⟩, ⟨.literal, ⟨"create"⟩, "true", [], none⟩, ⟨.literal, ⟨"to_all"⟩, "true", [], none⟩, ⟨.literal, ⟨"untr_listed"⟩, "nonempty", [], none⟩, ⟨.literal, ⟨"own_bypass_sent"⟩, "yes", [], none⟩, ⟨.literal, ⟨"own_bypass_t"⟩, "yes", [], none⟩, ⟨.literal, ⟨"own_usage"⟩, "yes", [], none⟩], .selection, some "fails"⟩,
    ⟨7, [⟨.literal, ⟨"on_fpath"⟩, "on", [], none⟩, ⟨.literal, ⟨"create"⟩, "true", [], none⟩, ⟨.literal, ⟨"to_all"⟩, "true", [], none⟩, ⟨.literal, ⟨"untr_listed"⟩, "nonempty", [], none⟩, ⟨.literal, ⟨"own_bypass_sent"⟩, "yes", [], none⟩, ⟨.literal, ⟨"own_bypass_t"⟩, "yes", [], none⟩, ⟨.literal, ⟨"pub_usage"⟩, "yes", [], none⟩], .selection, some "fails"⟩,
    ⟨8, [⟨.literal, ⟨"on_fpath"⟩, "on", [], none⟩, ⟨.literal, ⟨"create"⟩, "true", [], none⟩, ⟨.literal, ⟨"to_all"⟩, "true", [], none⟩, ⟨.literal, ⟨"untr_listed"⟩, "nonempty", [], none⟩, ⟨.literal, ⟨"own_cr_sent"⟩, "yes", [], none⟩, ⟨.literal, ⟨"own_cr_t"⟩, "yes", [], none⟩, ⟨.literal, ⟨"own_usage"⟩, "yes", [], none⟩], .selection, some "fails"⟩,
    ⟨9, [⟨.literal, ⟨"on_fpath"⟩, "on", [], none⟩, ⟨.literal, ⟨"create"⟩, "true", [], none⟩, ⟨.literal, ⟨"to_all"⟩, "true", [], none⟩, ⟨.literal, ⟨"untr_listed"⟩, "nonempty", [], none⟩, ⟨.literal, ⟨"own_cr_sent"⟩, "yes", [], none⟩, ⟨.literal, ⟨"own_cr_t"⟩, "yes", [], none⟩, ⟨.literal, ⟨"pub_usage"⟩, "yes", [], none⟩], .selection, some "fails"⟩,
    ⟨10, [⟨.literal, ⟨"on_fpath"⟩, "on", [], none⟩, ⟨.literal, ⟨"create"⟩, "true", [], none⟩, ⟨.literal, ⟨"to_all"⟩, "true", [], none⟩, ⟨.literal, ⟨"untr_listed"⟩, "nonempty", [], none⟩, ⟨.literal, ⟨"own_bypass_sent"⟩, "yes", [], none⟩, ⟨.literal, ⟨"own_bypass_t"⟩, "yes", [], none⟩], .selection, some "not_observed"⟩,
    ⟨11, [⟨.literal, ⟨"on_fpath"⟩, "on", [], none⟩, ⟨.literal, ⟨"create"⟩, "true", [], none⟩, ⟨.literal, ⟨"to_all"⟩, "true", [], none⟩, ⟨.literal, ⟨"untr_listed"⟩, "nonempty", [], none⟩, ⟨.literal, ⟨"own_cr_sent"⟩, "yes", [], none⟩, ⟨.literal, ⟨"own_cr_t"⟩, "yes", [], none⟩], .selection, some "not_observed"⟩,
    ⟨12, [⟨.literal, ⟨"on_fpath"⟩, "on", [], none⟩, ⟨.literal, ⟨"create"⟩, "true", [], none⟩, ⟨.literal, ⟨"to_all"⟩, "false", [], none⟩, ⟨.literal, ⟨"g_untr"⟩, "listed", [], none⟩, ⟨.literal, ⟨"own_super_sent"⟩, "yes", [], none⟩, ⟨.literal, ⟨"own_super_t"⟩, "yes", [], none⟩], .selection, some "fails"⟩,
    ⟨13, [⟨.literal, ⟨"on_fpath"⟩, "on", [], none⟩, ⟨.literal, ⟨"create"⟩, "true", [], none⟩, ⟨.literal, ⟨"to_all"⟩, "false", [], none⟩, ⟨.literal, ⟨"g_untr"⟩, "listed", [], none⟩, ⟨.literal, ⟨"own_bypass_sent"⟩, "yes", [], none⟩, ⟨.literal, ⟨"own_bypass_t"⟩, "yes", [], none⟩, ⟨.literal, ⟨"own_usage"⟩, "yes", [], none⟩], .selection, some "fails"⟩,
    ⟨14, [⟨.literal, ⟨"on_fpath"⟩, "on", [], none⟩, ⟨.literal, ⟨"create"⟩, "true", [], none⟩, ⟨.literal, ⟨"to_all"⟩, "false", [], none⟩, ⟨.literal, ⟨"g_untr"⟩, "listed", [], none⟩, ⟨.literal, ⟨"own_bypass_sent"⟩, "yes", [], none⟩, ⟨.literal, ⟨"own_bypass_t"⟩, "yes", [], none⟩, ⟨.literal, ⟨"pub_usage"⟩, "yes", [], none⟩], .selection, some "fails"⟩,
    ⟨15, [⟨.literal, ⟨"on_fpath"⟩, "on", [], none⟩, ⟨.literal, ⟨"create"⟩, "true", [], none⟩, ⟨.literal, ⟨"to_all"⟩, "false", [], none⟩, ⟨.literal, ⟨"g_untr"⟩, "listed", [], none⟩, ⟨.literal, ⟨"own_cr_sent"⟩, "yes", [], none⟩, ⟨.literal, ⟨"own_cr_t"⟩, "yes", [], none⟩, ⟨.literal, ⟨"own_usage"⟩, "yes", [], none⟩], .selection, some "fails"⟩,
    ⟨16, [⟨.literal, ⟨"on_fpath"⟩, "on", [], none⟩, ⟨.literal, ⟨"create"⟩, "true", [], none⟩, ⟨.literal, ⟨"to_all"⟩, "false", [], none⟩, ⟨.literal, ⟨"g_untr"⟩, "listed", [], none⟩, ⟨.literal, ⟨"own_cr_sent"⟩, "yes", [], none⟩, ⟨.literal, ⟨"own_cr_t"⟩, "yes", [], none⟩, ⟨.literal, ⟨"pub_usage"⟩, "yes", [], none⟩], .selection, some "fails"⟩,
    ⟨17, [⟨.literal, ⟨"on_fpath"⟩, "on", [], none⟩, ⟨.literal, ⟨"create"⟩, "true", [], none⟩, ⟨.literal, ⟨"g_untr"⟩, "listed", [], none⟩, ⟨.literal, ⟨"own_bypass_sent"⟩, "yes", [], none⟩, ⟨.literal, ⟨"own_bypass_t"⟩, "yes", [], none⟩], .selection, some "not_observed"⟩,
    ⟨18, [⟨.literal, ⟨"on_fpath"⟩, "on", [], none⟩, ⟨.literal, ⟨"create"⟩, "true", [], none⟩, ⟨.literal, ⟨"g_untr"⟩, "listed", [], none⟩, ⟨.literal, ⟨"own_cr_sent"⟩, "yes", [], none⟩, ⟨.literal, ⟨"own_cr_t"⟩, "yes", [], none⟩], .selection, some "not_observed"⟩,
    ⟨19, [⟨.literal, ⟨"on_fpath"⟩, "on", [], none⟩, ⟨.literal, ⟨"create"⟩, "true", [], none⟩, ⟨.literal, ⟨"to_all"⟩, "true", [], none⟩, ⟨.literal, ⟨"untr_listed"⟩, "nonempty", [], none⟩], .selection, some "not_observed"⟩,
    ⟨20, [⟨.literal, ⟨"on_fpath"⟩, "on", [], none⟩, ⟨.literal, ⟨"create"⟩, "true", [], none⟩, ⟨.literal, ⟨"grantee"⟩, "pg_database_owner", [], none⟩], .selection, some "not_observed"⟩,
    ⟨21, [⟨.literal, ⟨"on_fpath"⟩, "on", [], none⟩, ⟨.literal, ⟨"create"⟩, "true", [], none⟩, ⟨.literal, ⟨"g_granted"⟩, "granted", [], none⟩], .selection, some "not_observed"⟩,
    ⟨22, [⟨.literal, ⟨"on_fpath"⟩, "on", [], none⟩, ⟨.literal, ⟨"create"⟩, "true", [], none⟩, ⟨.literal, ⟨"g_untr"⟩, "unlisted", [], none⟩, ⟨.literal, ⟨"g_granted"⟩, "not_granted", [], none⟩, ⟨.literal, ⟨"grantee_held"⟩, "held", [], none⟩, ⟨.literal, ⟨"untr_state"⟩, "declared", [], none⟩, ⟨.literal, ⟨"edges_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"fpath_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"roles_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"schemas_read"⟩, "complete", [], none⟩], .selection, some "holds"⟩,
    ⟨23, [], .selection, some "not_observed"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "m6"⟩, ⟨⟨"obligation"⟩, none, some "SD-1"⟩]⟩
  expects := []
  cap := 4096

/-- RULES.json, row 4. -/
def rule4 : EachRule where
  row :=
    { rule_id := "sd1db", profile := "pg-declared", schema_version := 1, phase := .parseBinding, priority := 0,
      source_order := 17, input_kind := ["pd.sd_database"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.sd1_db", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pd.sd_database", "pd.sd_database"]
  relation := "pd.sd_database"
  order := .source
  keys := [⟨⟨"db"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"sd1_vacuous"⟩, "true", [], none⟩], .selection, some "no_case"⟩,
    ⟨2, [⟨.literal, ⟨"fpath_read"⟩, "not_known", [], none⟩], .selection, some "no_case"⟩,
    ⟨3, [⟨.literal, ⟨"fpath_absent"⟩, "none_found", [], none⟩, ⟨.literal, ⟨"fpath_read"⟩, "complete", [], none⟩], .selection, some "no_case"⟩,
    ⟨4, [⟨.member, ⟨"db_current"⟩, "", ["none", "several", "unread", "row_unreadable"], none⟩], .selection, some "not_observed"⟩,
    ⟨5, [⟨.literal, ⟨"db_owner_held"⟩, "no_owner", [], none⟩], .selection, some "not_observed"⟩,
    ⟨6, [⟨.literal, ⟨"owner_untr"⟩, "listed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"create_untr"⟩, "found", [], none⟩], .selection, some "not_observed"⟩,
    ⟨8, [⟨.literal, ⟨"create_all"⟩, "found", [], none⟩, ⟨.literal, ⟨"untr_listed"⟩, "nonempty", [], none⟩], .selection, some "not_observed"⟩,
    ⟨9, [⟨.member, ⟨"untr_state"⟩, "", ["absent", "not_of_type", "item_empty", "item_over_length", "name_twice"], none⟩], .selection, some "not_observed"⟩,
    ⟨10, [⟨.member, ⟨"roles_read"⟩, "", ["unread", "row_no_name", "name_twice", "no_role"], none⟩], .selection, some "not_observed"⟩,
    ⟨11, [⟨.member, ⟨"edges_read"⟩, "", ["unread", "row_unreadable"], none⟩], .selection, some "not_observed"⟩,
    ⟨12, [⟨.literal, ⟨"owner_granted"⟩, "granted", [], none⟩], .selection, some "not_observed"⟩,
    ⟨13, [⟨.member, ⟨"db_owner_held"⟩, "", ["absent", "not_known"], none⟩], .selection, some "not_observed"⟩,
    ⟨14, [⟨.literal, ⟨"create_granted"⟩, "found", [], none⟩], .selection, some "not_observed"⟩,
    ⟨15, [⟨.literal, ⟨"create_ghost"⟩, "found", [], none⟩], .selection, some "not_observed"⟩,
    ⟨16, [⟨.literal, ⟨"create_quoted"⟩, "found", [], none⟩], .selection, some "not_observed"⟩,
    ⟨17, [⟨.member, ⟨"db_acl_state"⟩, "", ["not_of_type", "unreadable", "not_sent"], none⟩], .selection, some "not_observed"⟩,
    ⟨18, [⟨.literal, ⟨"db_acl_state"⟩, "given", [], none⟩, ⟨.literal, ⟨"holders_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"owner_untr"⟩, "unlisted", [], none⟩, ⟨.literal, ⟨"owner_granted"⟩, "not_granted", [], none⟩, ⟨.literal, ⟨"db_owner_held"⟩, "held", [], none⟩, ⟨.literal, ⟨"create_untr"⟩, "none_found", [], none⟩, ⟨.literal, ⟨"create_granted"⟩, "none_found", [], none⟩, ⟨.literal, ⟨"create_ghost"⟩, "none_found", [], none⟩, ⟨.literal, ⟨"create_quoted"⟩, "none_found", [], none⟩, ⟨.literal, ⟨"untr_state"⟩, "declared", [], none⟩, ⟨.literal, ⟨"roles_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"edges_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"fpath_read"⟩, "complete", [], none⟩], .selection, some "no_case"⟩,
    ⟨19, [⟨.literal, ⟨"db_acl_state"⟩, "null", [], none⟩, ⟨.literal, ⟨"holders_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"owner_untr"⟩, "unlisted", [], none⟩, ⟨.literal, ⟨"owner_granted"⟩, "not_granted", [], none⟩, ⟨.literal, ⟨"db_owner_held"⟩, "held", [], none⟩, ⟨.literal, ⟨"untr_state"⟩, "declared", [], none⟩, ⟨.literal, ⟨"roles_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"edges_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"fpath_read"⟩, "complete", [], none⟩], .selection, some "no_case"⟩,
    ⟨20, [], .selection, some "not_observed"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "m6"⟩, ⟨⟨"obligation"⟩, none, some "SD-1"⟩]⟩
  expects := []
  cap := 4

/-- RULES.json, row 5. -/
def rule5 : EachRule where
  row :=
    { rule_id := "sd3", profile := "pg-declared", schema_version := 1, phase := .parseBinding, priority := 0,
      source_order := 18, input_kind := ["pd.function"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.sd3", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pd.function", "pd.function"]
  relation := "pd.function"
  order := .source
  keys := [⟨⟨"function"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.member, ⟨"auth_given"⟩, "", ["false", "absent"], none⟩], .selection, some "missing_premise"⟩,
    ⟨2, [⟨.literal, ⟨"auth_given"⟩, "not_bool", [], none⟩], .selection, some "representation"⟩,
    ⟨3, [⟨.literal, ⟨"untr_state"⟩, "absent", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨4, [⟨.member, ⟨"untr_state"⟩, "", ["not_of_type", "item_empty", "item_over_length", "name_twice"], none⟩], .selection, some "representation"⟩,
    ⟨5, [⟨.literal, ⟨"ool_given"⟩, "true", [], none⟩, ⟨.literal, ⟨"untr_listed"⟩, "nonempty", [], none⟩], .selection, some "representation"⟩,
    ⟨6, [⟨.literal, ⟨"sp_state"⟩, "no_caller", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨7, [⟨.literal, ⟨"sp_state"⟩, "not_found", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨8, [⟨.literal, ⟨"sp_state"⟩, "not_known", [], none⟩], .selection, some "not_observed"⟩,
    ⟨9, [⟨.literal, ⟨"sp_state"⟩, "not_shown", [], none⟩], .selection, some "not_observed"⟩,
    ⟨10, [⟨.literal, ⟨"sp_state"⟩, "role_setting", [], none⟩], .selection, some "not_observed"⟩,
    ⟨11, [⟨.literal, ⟨"sp_names_temp"⟩, "true", [], none⟩], .selection, some "not_observed"⟩,
    ⟨12, [⟨.member, ⟨"edges_read"⟩, "", ["unread", "row_unreadable"], none⟩], .selection, some "not_observed"⟩,
    ⟨13, [⟨.literal, ⟨"role_absent"⟩, "found", [], none⟩], .selection, some "not_observed"⟩,
    ⟨14, [⟨.member, ⟨"sp_state"⟩, "", ["caller_setting", "all_roles_setting", "auto_file", "conf_file"], none⟩, ⟨.literal, ⟨"sp_names_temp"⟩, "false", [], none⟩, ⟨.literal, ⟨"spath_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"schemas_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"roles_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"edges_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"auth_given"⟩, "true", [], none⟩, ⟨.literal, ⟨"untr_state"⟩, "declared", [], none⟩], .selection, some "holds"⟩,
    ⟨15, [], .selection, some "not_observed"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "m6"⟩, ⟨⟨"obligation"⟩, none, some "SD-3"⟩]⟩
  expects := []
  cap := 4

/-- RULES.json, row 6. -/
def rule6 : EachRule where
  row :=
    { rule_id := "sd3auth", profile := "pg-declared", schema_version := 1, phase := .parseBinding, priority := 0,
      source_order := 19, input_kind := ["pd.sd_role"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.sd3_auth", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pd.sd_role", "pd.sd_role"]
  relation := "pd.sd_role"
  order := .source
  keys := [⟨⟨"name"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.member, ⟨"untr_state"⟩, "", ["absent", "not_of_type", "item_empty", "item_over_length", "name_twice"], none⟩], .selection, some "no_case"⟩,
    ⟨2, [⟨.literal, ⟨"is_untr"⟩, "unlisted", [], none⟩, ⟨.literal, ⟨"untr_state"⟩, "declared", [], none⟩, ⟨.literal, ⟨"granted"⟩, "not_granted", [], none⟩, ⟨.literal, ⟨"edges_read"⟩, "complete", [], none⟩], .selection, some "no_case"⟩,
    ⟨3, [⟨.literal, ⟨"is_untr"⟩, "unlisted", [], none⟩, ⟨.literal, ⟨"untr_state"⟩, "declared", [], none⟩, ⟨.literal, ⟨"superuser_sent"⟩, "true", [], none⟩, ⟨.literal, ⟨"su_f"⟩, "yes", [], none⟩, ⟨.literal, ⟨"createrole_sent"⟩, "true", [], none⟩, ⟨.literal, ⟨"cr_f"⟩, "yes", [], none⟩], .selection, some "no_case"⟩,
    ⟨4, [⟨.literal, ⟨"is_untr"⟩, "unlisted", [], none⟩, ⟨.literal, ⟨"untr_state"⟩, "declared", [], none⟩], .selection, some "not_observed"⟩,
    ⟨5, [⟨.literal, ⟨"is_untr"⟩, "listed", [], none⟩, ⟨.literal, ⟨"superuser_sent"⟩, "true", [], none⟩, ⟨.literal, ⟨"superuser"⟩, "true", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨6, [⟨.literal, ⟨"is_untr"⟩, "listed", [], none⟩, ⟨.literal, ⟨"createrole_sent"⟩, "true", [], none⟩, ⟨.literal, ⟨"createrole"⟩, "true", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨7, [⟨.literal, ⟨"is_untr"⟩, "listed", [], none⟩, ⟨.literal, ⟨"superuser_sent"⟩, "true", [], none⟩, ⟨.literal, ⟨"superuser"⟩, "false", [], none⟩, ⟨.literal, ⟨"createrole_sent"⟩, "true", [], none⟩, ⟨.literal, ⟨"createrole"⟩, "false", [], none⟩], .selection, some "no_case"⟩,
    ⟨8, [], .selection, some "not_observed"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "m6"⟩, ⟨⟨"obligation"⟩, none, some "SD-3"⟩]⟩
  expects := []
  cap := 4096

/-- RULES.json, row 7. -/
def rule7 : EachRule where
  row :=
    { rule_id := "sd3schema", profile := "pg-declared", schema_version := 1, phase := .parseBinding, priority := 0,
      source_order := 20, input_kind := ["pd.schema"], bindings := ["over"], selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.sd3_schema", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pd.schema", "pd.schema"]
  relation := "pd.schema"
  order := .source
  keys := [⟨⟨"name"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"on_spath"⟩, "off", [], none⟩, ⟨.literal, ⟨"spath_read"⟩, "complete", [], none⟩], .selection, some "no_case"⟩,
    ⟨2, [⟨.literal, ⟨"on_spath"⟩, "on", [], none⟩, ⟨.literal, ⟨"owner_held"⟩, "no_owner", [], none⟩], .selection, some "not_observed"⟩,
    ⟨3, [⟨.literal, ⟨"on_spath"⟩, "on", [], none⟩, ⟨.literal, ⟨"owner_untr"⟩, "listed", [], none⟩], .selection, some "fails"⟩,
    ⟨4, [⟨.literal, ⟨"on_spath"⟩, "on", [], none⟩, ⟨.member, ⟨"acl_state"⟩, "", ["null", "unreadable", "not_sent"], none⟩], .selection, some "not_observed"⟩,
    ⟨5, [⟨.literal, ⟨"on_spath"⟩, "on", [], none⟩, ⟨.literal, ⟨"owner"⟩, "pg_database_owner", [], none⟩], .selection, some "not_observed"⟩,
    ⟨6, [⟨.literal, ⟨"on_spath"⟩, "on", [], none⟩, ⟨.literal, ⟨"owner_granted"⟩, "granted", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"on_spath"⟩, "on", [], none⟩, ⟨.literal, ⟨"owner_untr"⟩, "unlisted", [], none⟩, ⟨.literal, ⟨"owner_granted"⟩, "not_granted", [], none⟩, ⟨.literal, ⟨"owner_held"⟩, "held", [], none⟩, ⟨.literal, ⟨"acl_state"⟩, "listed", [], none⟩, ⟨.literal, ⟨"untr_state"⟩, "declared", [], none⟩, ⟨.literal, ⟨"edges_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"spath_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"roles_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"schemas_read"⟩, "complete", [], none⟩], .selection, some "holds"⟩,
    ⟨8, [], .selection, some "not_observed"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "m6"⟩, ⟨⟨"obligation"⟩, none, some "SD-3"⟩]⟩
  expects := []
  cap := 4096

/-- RULES.json, row 8. -/
def rule8 : EachRule where
  row :=
    { rule_id := "sd3acl", profile := "pg-declared", schema_version := 1, phase := .parseBinding, priority := 0,
      source_order := 21, input_kind := ["pd.schema_acl_item"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.sd3_acl", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pd.schema_acl_item", "pd.schema_acl_item"]
  relation := "pd.schema_acl_item"
  order := .source
  keys := [⟨⟨"schema"⟩, .string⟩, ⟨⟨"index"⟩, .int⟩]
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"on_spath"⟩, "off", [], none⟩, ⟨.literal, ⟨"spath_read"⟩, "complete", [], none⟩], .selection, some "no_case"⟩,
    ⟨2, [⟨.literal, ⟨"create"⟩, "false", [], none⟩], .selection, some "no_case"⟩,
    ⟨3, [⟨.literal, ⟨"on_spath"⟩, "on", [], none⟩, ⟨.literal, ⟨"create"⟩, "true", [], none⟩, ⟨.literal, ⟨"to_all"⟩, "true", [], none⟩, ⟨.literal, ⟨"untr_listed"⟩, "nonempty", [], none⟩], .selection, some "fails"⟩,
    ⟨4, [⟨.literal, ⟨"on_spath"⟩, "on", [], none⟩, ⟨.literal, ⟨"create"⟩, "true", [], none⟩, ⟨.literal, ⟨"g_untr"⟩, "listed", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"on_spath"⟩, "on", [], none⟩, ⟨.literal, ⟨"create"⟩, "true", [], none⟩, ⟨.literal, ⟨"to_all"⟩, "true", [], none⟩, ⟨.literal, ⟨"untr_listed"⟩, "nonempty", [], none⟩], .selection, some "not_observed"⟩,
    ⟨6, [⟨.literal, ⟨"on_spath"⟩, "on", [], none⟩, ⟨.literal, ⟨"create"⟩, "true", [], none⟩, ⟨.literal, ⟨"grantee"⟩, "pg_database_owner", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"on_spath"⟩, "on", [], none⟩, ⟨.literal, ⟨"create"⟩, "true", [], none⟩, ⟨.literal, ⟨"g_granted"⟩, "granted", [], none⟩], .selection, some "not_observed"⟩,
    ⟨8, [⟨.literal, ⟨"on_spath"⟩, "on", [], none⟩, ⟨.literal, ⟨"create"⟩, "true", [], none⟩, ⟨.literal, ⟨"g_untr"⟩, "unlisted", [], none⟩, ⟨.literal, ⟨"g_granted"⟩, "not_granted", [], none⟩, ⟨.literal, ⟨"grantee_held"⟩, "held", [], none⟩, ⟨.literal, ⟨"untr_state"⟩, "declared", [], none⟩, ⟨.literal, ⟨"edges_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"spath_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"roles_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"schemas_read"⟩, "complete", [], none⟩], .selection, some "holds"⟩,
    ⟨9, [], .selection, some "not_observed"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "m6"⟩, ⟨⟨"obligation"⟩, none, some "SD-3"⟩]⟩
  expects := []
  cap := 4096

/-- RULES.json, row 9. -/
def rule9 : EachRule where
  row :=
    { rule_id := "sd3db", profile := "pg-declared", schema_version := 1, phase := .parseBinding, priority := 0,
      source_order := 22, input_kind := ["pd.sd_database"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.sd3_db", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pd.sd_database", "pd.sd_database"]
  relation := "pd.sd_database"
  order := .source
  keys := [⟨⟨"db"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"spath_read"⟩, "not_known", [], none⟩], .selection, some "no_case"⟩,
    ⟨2, [⟨.literal, ⟨"spath_absent"⟩, "none_found", [], none⟩, ⟨.literal, ⟨"spath_read"⟩, "complete", [], none⟩], .selection, some "no_case"⟩,
    ⟨3, [⟨.member, ⟨"db_current"⟩, "", ["none", "several", "unread", "row_unreadable"], none⟩], .selection, some "not_observed"⟩,
    ⟨4, [⟨.literal, ⟨"db_owner_held"⟩, "no_owner", [], none⟩], .selection, some "not_observed"⟩,
    ⟨5, [⟨.literal, ⟨"owner_untr"⟩, "listed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨6, [⟨.literal, ⟨"create_untr"⟩, "found", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"create_all"⟩, "found", [], none⟩, ⟨.literal, ⟨"untr_listed"⟩, "nonempty", [], none⟩], .selection, some "not_observed"⟩,
    ⟨8, [⟨.member, ⟨"untr_state"⟩, "", ["absent", "not_of_type", "item_empty", "item_over_length", "name_twice"], none⟩], .selection, some "not_observed"⟩,
    ⟨9, [⟨.member, ⟨"roles_read"⟩, "", ["unread", "row_no_name", "name_twice", "no_role"], none⟩], .selection, some "not_observed"⟩,
    ⟨10, [⟨.member, ⟨"edges_read"⟩, "", ["unread", "row_unreadable"], none⟩], .selection, some "not_observed"⟩,
    ⟨11, [⟨.literal, ⟨"owner_granted"⟩, "granted", [], none⟩], .selection, some "not_observed"⟩,
    ⟨12, [⟨.member, ⟨"db_owner_held"⟩, "", ["absent", "not_known"], none⟩], .selection, some "not_observed"⟩,
    ⟨13, [⟨.literal, ⟨"create_granted"⟩, "found", [], none⟩], .selection, some "not_observed"⟩,
    ⟨14, [⟨.literal, ⟨"create_ghost"⟩, "found", [], none⟩], .selection, some "not_observed"⟩,
    ⟨15, [⟨.literal, ⟨"create_quoted"⟩, "found", [], none⟩], .selection, some "not_observed"⟩,
    ⟨16, [⟨.member, ⟨"db_acl_state"⟩, "", ["not_of_type", "unreadable", "not_sent"], none⟩], .selection, some "not_observed"⟩,
    ⟨17, [⟨.literal, ⟨"db_acl_state"⟩, "given", [], none⟩, ⟨.literal, ⟨"holders_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"owner_untr"⟩, "unlisted", [], none⟩, ⟨.literal, ⟨"owner_granted"⟩, "not_granted", [], none⟩, ⟨.literal, ⟨"db_owner_held"⟩, "held", [], none⟩, ⟨.literal, ⟨"create_untr"⟩, "none_found", [], none⟩, ⟨.literal, ⟨"create_granted"⟩, "none_found", [], none⟩, ⟨.literal, ⟨"create_ghost"⟩, "none_found", [], none⟩, ⟨.literal, ⟨"create_quoted"⟩, "none_found", [], none⟩, ⟨.literal, ⟨"untr_state"⟩, "declared", [], none⟩, ⟨.literal, ⟨"roles_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"edges_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"spath_read"⟩, "complete", [], none⟩], .selection, some "no_case"⟩,
    ⟨18, [⟨.literal, ⟨"db_acl_state"⟩, "null", [], none⟩, ⟨.literal, ⟨"holders_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"owner_untr"⟩, "unlisted", [], none⟩, ⟨.literal, ⟨"owner_granted"⟩, "not_granted", [], none⟩, ⟨.literal, ⟨"db_owner_held"⟩, "held", [], none⟩, ⟨.literal, ⟨"untr_state"⟩, "declared", [], none⟩, ⟨.literal, ⟨"roles_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"edges_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"spath_read"⟩, "complete", [], none⟩], .selection, some "no_case"⟩,
    ⟨19, [], .selection, some "not_observed"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "m6"⟩, ⟨⟨"obligation"⟩, none, some "SD-3"⟩]⟩
  expects := []
  cap := 4

/-- RULES.json, row 10. -/
def rule10 : EachRule where
  row :=
    { rule_id := "sd2", profile := "pg-declared", schema_version := 1, phase := .parseBinding, priority := 0,
      source_order := 23, input_kind := ["pd.function"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.sd2", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pd.function", "pd.function"]
  relation := "pd.function"
  order := .source
  keys := [⟨⟨"function"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.member, ⟨"auth_given"⟩, "", ["false", "absent"], none⟩], .selection, some "missing_premise"⟩,
    ⟨2, [⟨.literal, ⟨"auth_given"⟩, "not_bool", [], none⟩], .selection, some "representation"⟩,
    ⟨3, [⟨.literal, ⟨"untr_state"⟩, "absent", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨4, [⟨.member, ⟨"untr_state"⟩, "", ["not_of_type", "item_empty", "item_over_length", "name_twice"], none⟩], .selection, some "representation"⟩,
    ⟨5, [⟨.literal, ⟨"ool_given"⟩, "true", [], none⟩, ⟨.literal, ⟨"untr_listed"⟩, "nonempty", [], none⟩], .selection, some "representation"⟩,
    ⟨6, [⟨.literal, ⟨"sp_state"⟩, "no_caller", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨7, [⟨.literal, ⟨"fn_state"⟩, "no_definer", [], none⟩], .selection, some "no_case"⟩,
    ⟨8, [⟨.literal, ⟨"fn_state"⟩, "several_definers", [], none⟩], .selection, some "representation"⟩,
    ⟨9, [⟨.member, ⟨"fn_state"⟩, "", ["list_absent", "not_a_list", "row_unreadable"], none⟩], .selection, some "not_observed"⟩,
    ⟨10, [⟨.literal, ⟨"fn_acl_state"⟩, "listed", [], none⟩, ⟨.literal, ⟨"pub_exec"⟩, "found", [], none⟩, ⟨.literal, ⟨"own_super_sent"⟩, "yes", [], none⟩, ⟨.literal, ⟨"own_super_t"⟩, "yes", [], none⟩], .selection, some "fails"⟩,
    ⟨11, [⟨.literal, ⟨"fn_acl_state"⟩, "listed", [], none⟩, ⟨.literal, ⟨"pub_exec"⟩, "found", [], none⟩, ⟨.literal, ⟨"own_bypass_sent"⟩, "yes", [], none⟩, ⟨.literal, ⟨"own_bypass_t"⟩, "yes", [], none⟩], .selection, some "fails"⟩,
    ⟨12, [⟨.literal, ⟨"fn_acl_state"⟩, "listed", [], none⟩, ⟨.literal, ⟨"pub_exec"⟩, "found", [], none⟩, ⟨.literal, ⟨"own_cr_sent"⟩, "yes", [], none⟩, ⟨.literal, ⟨"own_cr_t"⟩, "yes", [], none⟩], .selection, some "fails"⟩,
    ⟨13, [⟨.literal, ⟨"own_super_sent"⟩, "yes", [], none⟩, ⟨.literal, ⟨"own_super_f"⟩, "yes", [], none⟩, ⟨.literal, ⟨"own_bypass_sent"⟩, "yes", [], none⟩, ⟨.literal, ⟨"own_bypass_f"⟩, "yes", [], none⟩, ⟨.literal, ⟨"own_cr_sent"⟩, "yes", [], none⟩, ⟨.literal, ⟨"own_cr_f"⟩, "yes", [], none⟩], .selection, some "vacuous"⟩,
    ⟨14, [⟨.literal, ⟨"fn_acl_state"⟩, "null", [], none⟩, ⟨.literal, ⟨"own_super_sent"⟩, "yes", [], none⟩, ⟨.literal, ⟨"own_super_t"⟩, "yes", [], none⟩], .selection, some "fails"⟩,
    ⟨15, [⟨.literal, ⟨"fn_acl_state"⟩, "null", [], none⟩, ⟨.literal, ⟨"own_bypass_sent"⟩, "yes", [], none⟩, ⟨.literal, ⟨"own_bypass_t"⟩, "yes", [], none⟩], .selection, some "fails"⟩,
    ⟨16, [⟨.literal, ⟨"fn_acl_state"⟩, "null", [], none⟩, ⟨.literal, ⟨"own_cr_sent"⟩, "yes", [], none⟩, ⟨.literal, ⟨"own_cr_t"⟩, "yes", [], none⟩], .selection, some "fails"⟩,
    ⟨17, [⟨.literal, ⟨"fn_acl_state"⟩, "null", [], none⟩], .selection, some "not_observed"⟩,
    ⟨18, [⟨.literal, ⟨"fn_acl_state"⟩, "not_sent", [], none⟩], .selection, some "not_observed"⟩,
    ⟨19, [⟨.literal, ⟨"fn_acl_state"⟩, "listed", [], none⟩, ⟨.literal, ⟨"pub_exec"⟩, "none_found", [], none⟩, ⟨.literal, ⟨"own_super_sent"⟩, "yes", [], none⟩, ⟨.literal, ⟨"own_super_t"⟩, "yes", [], none⟩, ⟨.literal, ⟨"roles_read"⟩, "complete", [], none⟩], .selection, some "holds"⟩,
    ⟨20, [⟨.literal, ⟨"fn_acl_state"⟩, "listed", [], none⟩, ⟨.literal, ⟨"pub_exec"⟩, "none_found", [], none⟩, ⟨.literal, ⟨"own_bypass_sent"⟩, "yes", [], none⟩, ⟨.literal, ⟨"own_bypass_t"⟩, "yes", [], none⟩, ⟨.literal, ⟨"roles_read"⟩, "complete", [], none⟩], .selection, some "holds"⟩,
    ⟨21, [⟨.literal, ⟨"fn_acl_state"⟩, "listed", [], none⟩, ⟨.literal, ⟨"pub_exec"⟩, "none_found", [], none⟩, ⟨.literal, ⟨"own_cr_sent"⟩, "yes", [], none⟩, ⟨.literal, ⟨"own_cr_t"⟩, "yes", [], none⟩, ⟨.literal, ⟨"roles_read"⟩, "complete", [], none⟩], .selection, some "holds"⟩,
    ⟨22, [], .selection, some "not_observed"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "m6"⟩, ⟨⟨"obligation"⟩, none, some "SD-2"⟩]⟩
  expects := []
  cap := 4

/-- RULES.json, row 11. -/
def rule11 : EachRule where
  row :=
    { rule_id := "sd4", profile := "pg-declared", schema_version := 1, phase := .parseBinding, priority := 0,
      source_order := 24, input_kind := ["pd.function"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.sd4", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pd.function", "pd.function"]
  relation := "pd.function"
  order := .source
  keys := [⟨⟨"function"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.member, ⟨"auth_given"⟩, "", ["false", "absent"], none⟩], .selection, some "missing_premise"⟩,
    ⟨2, [⟨.literal, ⟨"auth_given"⟩, "not_bool", [], none⟩], .selection, some "representation"⟩,
    ⟨3, [⟨.literal, ⟨"untr_state"⟩, "absent", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨4, [⟨.member, ⟨"untr_state"⟩, "", ["not_of_type", "item_empty", "item_over_length", "name_twice"], none⟩], .selection, some "representation"⟩,
    ⟨5, [⟨.literal, ⟨"ool_given"⟩, "true", [], none⟩, ⟨.literal, ⟨"untr_listed"⟩, "nonempty", [], none⟩], .selection, some "representation"⟩,
    ⟨6, [⟨.literal, ⟨"sp_state"⟩, "no_caller", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨7, [⟨.member, ⟨"pubacl_state"⟩, "", ["no_schema", "null", "unreadable", "not_sent"], none⟩], .selection, some "not_observed"⟩,
    ⟨8, [⟨.literal, ⟨"pub_create"⟩, "none_found", [], none⟩, ⟨.literal, ⟨"pubacl_state"⟩, "listed", [], none⟩, ⟨.literal, ⟨"roles_read"⟩, "complete", [], none⟩], .selection, some "holds"⟩,
    ⟨9, [⟨.literal, ⟨"pub_create"⟩, "found", [], none⟩, ⟨.literal, ⟨"ool_given"⟩, "not_bool", [], none⟩], .selection, some "representation"⟩,
    ⟨10, [⟨.literal, ⟨"pub_create"⟩, "found", [], none⟩, ⟨.literal, ⟨"ool_given"⟩, "true", [], none⟩, ⟨.literal, ⟨"untr_listed"⟩, "nonempty", [], none⟩], .selection, some "representation"⟩,
    ⟨11, [⟨.literal, ⟨"pub_create"⟩, "found", [], none⟩, ⟨.literal, ⟨"ool_given"⟩, "true", [], none⟩, ⟨.literal, ⟨"untr_listed"⟩, "empty", [], none⟩, ⟨.literal, ⟨"untr_state"⟩, "declared", [], none⟩, ⟨.literal, ⟨"roles_read"⟩, "complete", [], none⟩], .selection, some "vacuous"⟩,
    ⟨12, [⟨.literal, ⟨"pub_create"⟩, "found", [], none⟩, ⟨.member, ⟨"ool_given"⟩, "", ["false", "absent"], none⟩], .selection, some "fails"⟩,
    ⟨13, [], .selection, some "not_observed"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "m6"⟩, ⟨⟨"obligation"⟩, none, some "SD-4"⟩]⟩
  expects := []
  cap := 4

/-- RULES.json, row 12. -/
def rule12 : EachRule where
  row :=
    { rule_id := "sd2auth", profile := "pg-declared", schema_version := 1, phase := .parseBinding, priority := 0,
      source_order := 25, input_kind := ["pd.sd_role"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.sd2_auth", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pd.sd_role", "pd.sd_role"]
  relation := "pd.sd_role"
  order := .source
  keys := [⟨⟨"name"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.member, ⟨"untr_state"⟩, "", ["absent", "not_of_type", "item_empty", "item_over_length", "name_twice"], none⟩], .selection, some "no_case"⟩,
    ⟨2, [⟨.literal, ⟨"is_untr"⟩, "unlisted", [], none⟩, ⟨.literal, ⟨"untr_state"⟩, "declared", [], none⟩], .selection, some "no_case"⟩,
    ⟨3, [⟨.literal, ⟨"is_untr"⟩, "listed", [], none⟩, ⟨.literal, ⟨"superuser_sent"⟩, "true", [], none⟩, ⟨.literal, ⟨"superuser"⟩, "true", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨4, [⟨.literal, ⟨"is_untr"⟩, "listed", [], none⟩, ⟨.literal, ⟨"createrole_sent"⟩, "true", [], none⟩, ⟨.literal, ⟨"createrole"⟩, "true", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨5, [⟨.literal, ⟨"is_untr"⟩, "listed", [], none⟩, ⟨.literal, ⟨"superuser_sent"⟩, "true", [], none⟩, ⟨.literal, ⟨"superuser"⟩, "false", [], none⟩, ⟨.literal, ⟨"createrole_sent"⟩, "true", [], none⟩, ⟨.literal, ⟨"createrole"⟩, "false", [], none⟩], .selection, some "no_case"⟩,
    ⟨6, [], .selection, some "not_observed"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "m6"⟩, ⟨⟨"obligation"⟩, none, some "SD-2"⟩]⟩
  expects := []
  cap := 4096

/-- RULES.json, row 13. -/
def rule13 : EachRule where
  row :=
    { rule_id := "sd4auth", profile := "pg-declared", schema_version := 1, phase := .parseBinding, priority := 0,
      source_order := 26, input_kind := ["pd.sd_role"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.sd4_auth", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pd.sd_role", "pd.sd_role"]
  relation := "pd.sd_role"
  order := .source
  keys := [⟨⟨"name"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.member, ⟨"untr_state"⟩, "", ["absent", "not_of_type", "item_empty", "item_over_length", "name_twice"], none⟩], .selection, some "no_case"⟩,
    ⟨2, [⟨.literal, ⟨"is_untr"⟩, "unlisted", [], none⟩, ⟨.literal, ⟨"untr_state"⟩, "declared", [], none⟩], .selection, some "no_case"⟩,
    ⟨3, [⟨.literal, ⟨"is_untr"⟩, "listed", [], none⟩, ⟨.literal, ⟨"superuser_sent"⟩, "true", [], none⟩, ⟨.literal, ⟨"superuser"⟩, "true", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨4, [⟨.literal, ⟨"is_untr"⟩, "listed", [], none⟩, ⟨.literal, ⟨"createrole_sent"⟩, "true", [], none⟩, ⟨.literal, ⟨"createrole"⟩, "true", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨5, [⟨.literal, ⟨"is_untr"⟩, "listed", [], none⟩, ⟨.literal, ⟨"superuser_sent"⟩, "true", [], none⟩, ⟨.literal, ⟨"superuser"⟩, "false", [], none⟩, ⟨.literal, ⟨"createrole_sent"⟩, "true", [], none⟩, ⟨.literal, ⟨"createrole"⟩, "false", [], none⟩], .selection, some "no_case"⟩,
    ⟨6, [], .selection, some "not_observed"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "m6"⟩, ⟨⟨"obligation"⟩, none, some "SD-4"⟩]⟩
  expects := []
  cap := 4096

/-- RULES.json, row 14. -/
def rule14 : EachRule where
  row :=
    { rule_id := "fold.sd-1.sd1", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 27, input_kind := ["pda.sd1"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.sd1_fold_part", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["pda.sd1", "pda.sd1"]
  relation := "pda.sd1"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "not_evaluated", [], none⟩], .selection, some "not_evaluated"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "our_limit", [], none⟩], .selection, some "our_limit"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "missing_premise", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"for"⟩, none, some "SD-1"⟩, ⟨⟨"part"⟩, none, some "sd1"⟩]⟩
  expects := [⟨"sd1", [("area", "m6"), ("obligation", "SD-1")]⟩]
  cap := 64

/-- RULES.json, row 15. -/
def rule15 : EachRule where
  row :=
    { rule_id := "fold.sd-1.sd1auth", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 28, input_kind := ["pda.sd1_auth"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.sd1_fold_part", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["pda.sd1_auth", "pda.sd1_auth"]
  relation := "pda.sd1_auth"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "not_evaluated", [], none⟩], .selection, some "not_evaluated"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "our_limit", [], none⟩], .selection, some "our_limit"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "missing_premise", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"for"⟩, none, some "SD-1"⟩, ⟨⟨"part"⟩, none, some "sd1auth"⟩]⟩
  expects := [⟨"sd1auth", [("area", "m6"), ("obligation", "SD-1")]⟩]
  cap := 64

/-- RULES.json, row 16. -/
def rule16 : EachRule where
  row :=
    { rule_id := "fold.sd-1.sd1schema", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 29, input_kind := ["pda.sd1_schema"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.sd1_fold_part", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["pda.sd1_schema", "pda.sd1_schema"]
  relation := "pda.sd1_schema"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "not_evaluated", [], none⟩], .selection, some "not_evaluated"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "our_limit", [], none⟩], .selection, some "our_limit"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "missing_premise", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"for"⟩, none, some "SD-1"⟩, ⟨⟨"part"⟩, none, some "sd1schema"⟩]⟩
  expects := [⟨"sd1schema", [("area", "m6"), ("obligation", "SD-1")]⟩]
  cap := 64

/-- RULES.json, row 17. -/
def rule17 : EachRule where
  row :=
    { rule_id := "fold.sd-1.sd1acl", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 30, input_kind := ["pda.sd1_acl"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.sd1_fold_part", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["pda.sd1_acl", "pda.sd1_acl"]
  relation := "pda.sd1_acl"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "not_evaluated", [], none⟩], .selection, some "not_evaluated"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "our_limit", [], none⟩], .selection, some "our_limit"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "missing_premise", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"for"⟩, none, some "SD-1"⟩, ⟨⟨"part"⟩, none, some "sd1acl"⟩]⟩
  expects := [⟨"sd1acl", [("area", "m6"), ("obligation", "SD-1")]⟩]
  cap := 64

/-- RULES.json, row 18. -/
def rule18 : EachRule where
  row :=
    { rule_id := "fold.sd-1.sd1db", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 31, input_kind := ["pda.sd1_db"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.sd1_fold_part", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["pda.sd1_db", "pda.sd1_db"]
  relation := "pda.sd1_db"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "not_evaluated", [], none⟩], .selection, some "not_evaluated"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "our_limit", [], none⟩], .selection, some "our_limit"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "missing_premise", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"for"⟩, none, some "SD-1"⟩, ⟨⟨"part"⟩, none, some "sd1db"⟩]⟩
  expects := [⟨"sd1db", [("area", "m6"), ("obligation", "SD-1")]⟩]
  cap := 64

/-- RULES.json, row 19. -/
def rule19 : EachRule where
  row :=
    { rule_id := "fold.sd-1.premr", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 32, input_kind := ["pda.premr_part"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.sd1_fold_part", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["pda.premr_part", "pda.premr_part"]
  relation := "pda.premr_part"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "not_evaluated", [], none⟩], .selection, some "not_evaluated"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "our_limit", [], none⟩], .selection, some "our_limit"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "missing_premise", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"for"⟩, none, some "SD-1"⟩, ⟨⟨"part"⟩, none, some "premr"⟩]⟩
  expects := [⟨"premrelease", [("area", "premises"), ("check", "release_conflict")]⟩]
  cap := 64

/-- RULES.json, row 20. -/
def rule20 : EachRule where
  row :=
    { rule_id := "fold.sd-1", profile := "pg-declared", schema_version := 1, phase := .parseBinding, priority := 2,
      source_order := 33, input_kind := ["pda.sd1_fold_part"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.obligation", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pda.sd1_fold_part", "pda.sd1_fold_part"]
  relation := "pda.sd1_fold_part"
  order := .source
  keys := [⟨⟨"for"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "not_evaluated", [], none⟩], .selection, some "not_evaluated"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "our_limit", [], none⟩], .selection, some "our_limit"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "missing_premise", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "SD-1"⟩]⟩
  expects := [
    ⟨"fold.sd-1.sd1", [("for", "SD-1"), ("part", "sd1")]⟩,
    ⟨"fold.sd-1.sd1auth", [("for", "SD-1"), ("part", "sd1auth")]⟩,
    ⟨"fold.sd-1.sd1schema", [("for", "SD-1"), ("part", "sd1schema")]⟩,
    ⟨"fold.sd-1.sd1acl", [("for", "SD-1"), ("part", "sd1acl")]⟩,
    ⟨"fold.sd-1.sd1db", [("for", "SD-1"), ("part", "sd1db")]⟩,
    ⟨"fold.sd-1.premr", [("for", "SD-1"), ("part", "premr")]⟩]
  cap := 64

/-- RULES.json, row 21. -/
def rule21 : EachRule where
  row :=
    { rule_id := "fold.sd-3.sd3", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 34, input_kind := ["pda.sd3"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.sd3_fold_part", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["pda.sd3", "pda.sd3"]
  relation := "pda.sd3"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "not_evaluated", [], none⟩], .selection, some "not_evaluated"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "our_limit", [], none⟩], .selection, some "our_limit"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "missing_premise", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"for"⟩, none, some "SD-3"⟩, ⟨⟨"part"⟩, none, some "sd3"⟩]⟩
  expects := [⟨"sd3", [("area", "m6"), ("obligation", "SD-3")]⟩]
  cap := 64

/-- RULES.json, row 22. -/
def rule22 : EachRule where
  row :=
    { rule_id := "fold.sd-3.sd3auth", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 35, input_kind := ["pda.sd3_auth"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.sd3_fold_part", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["pda.sd3_auth", "pda.sd3_auth"]
  relation := "pda.sd3_auth"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "not_evaluated", [], none⟩], .selection, some "not_evaluated"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "our_limit", [], none⟩], .selection, some "our_limit"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "missing_premise", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"for"⟩, none, some "SD-3"⟩, ⟨⟨"part"⟩, none, some "sd3auth"⟩]⟩
  expects := [⟨"sd3auth", [("area", "m6"), ("obligation", "SD-3")]⟩]
  cap := 64

/-- RULES.json, row 23. -/
def rule23 : EachRule where
  row :=
    { rule_id := "fold.sd-3.sd3schema", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 36, input_kind := ["pda.sd3_schema"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.sd3_fold_part", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["pda.sd3_schema", "pda.sd3_schema"]
  relation := "pda.sd3_schema"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "not_evaluated", [], none⟩], .selection, some "not_evaluated"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "our_limit", [], none⟩], .selection, some "our_limit"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "missing_premise", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"for"⟩, none, some "SD-3"⟩, ⟨⟨"part"⟩, none, some "sd3schema"⟩]⟩
  expects := [⟨"sd3schema", [("area", "m6"), ("obligation", "SD-3")]⟩]
  cap := 64

/-- RULES.json, row 24. -/
def rule24 : EachRule where
  row :=
    { rule_id := "fold.sd-3.sd3acl", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 37, input_kind := ["pda.sd3_acl"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.sd3_fold_part", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["pda.sd3_acl", "pda.sd3_acl"]
  relation := "pda.sd3_acl"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "not_evaluated", [], none⟩], .selection, some "not_evaluated"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "our_limit", [], none⟩], .selection, some "our_limit"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "missing_premise", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"for"⟩, none, some "SD-3"⟩, ⟨⟨"part"⟩, none, some "sd3acl"⟩]⟩
  expects := [⟨"sd3acl", [("area", "m6"), ("obligation", "SD-3")]⟩]
  cap := 64

/-- RULES.json, row 25. -/
def rule25 : EachRule where
  row :=
    { rule_id := "fold.sd-3.sd3db", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 38, input_kind := ["pda.sd3_db"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.sd3_fold_part", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["pda.sd3_db", "pda.sd3_db"]
  relation := "pda.sd3_db"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "not_evaluated", [], none⟩], .selection, some "not_evaluated"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "our_limit", [], none⟩], .selection, some "our_limit"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "missing_premise", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"for"⟩, none, some "SD-3"⟩, ⟨⟨"part"⟩, none, some "sd3db"⟩]⟩
  expects := [⟨"sd3db", [("area", "m6"), ("obligation", "SD-3")]⟩]
  cap := 64

/-- RULES.json, row 26. -/
def rule26 : EachRule where
  row :=
    { rule_id := "fold.sd-3.premr", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 39, input_kind := ["pda.premr_part"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.sd3_fold_part", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["pda.premr_part", "pda.premr_part"]
  relation := "pda.premr_part"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "not_evaluated", [], none⟩], .selection, some "not_evaluated"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "our_limit", [], none⟩], .selection, some "our_limit"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "missing_premise", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"for"⟩, none, some "SD-3"⟩, ⟨⟨"part"⟩, none, some "premr"⟩]⟩
  expects := [⟨"premrelease", [("area", "premises"), ("check", "release_conflict")]⟩]
  cap := 64

/-- RULES.json, row 27. -/
def rule27 : EachRule where
  row :=
    { rule_id := "fold.sd-3", profile := "pg-declared", schema_version := 1, phase := .parseBinding, priority := 2,
      source_order := 40, input_kind := ["pda.sd3_fold_part"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.obligation", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pda.sd3_fold_part", "pda.sd3_fold_part"]
  relation := "pda.sd3_fold_part"
  order := .source
  keys := [⟨⟨"for"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "not_evaluated", [], none⟩], .selection, some "not_evaluated"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "our_limit", [], none⟩], .selection, some "our_limit"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "missing_premise", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "SD-3"⟩]⟩
  expects := [
    ⟨"fold.sd-3.sd3", [("for", "SD-3"), ("part", "sd3")]⟩,
    ⟨"fold.sd-3.sd3auth", [("for", "SD-3"), ("part", "sd3auth")]⟩,
    ⟨"fold.sd-3.sd3schema", [("for", "SD-3"), ("part", "sd3schema")]⟩,
    ⟨"fold.sd-3.sd3acl", [("for", "SD-3"), ("part", "sd3acl")]⟩,
    ⟨"fold.sd-3.sd3db", [("for", "SD-3"), ("part", "sd3db")]⟩,
    ⟨"fold.sd-3.premr", [("for", "SD-3"), ("part", "premr")]⟩]
  cap := 64

/-- RULES.json, row 28. -/
def rule28 : EachRule where
  row :=
    { rule_id := "fold.sd-2.sd2", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 41, input_kind := ["pda.sd2"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.sd2_fold_part", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["pda.sd2", "pda.sd2"]
  relation := "pda.sd2"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "not_evaluated", [], none⟩], .selection, some "not_evaluated"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "our_limit", [], none⟩], .selection, some "our_limit"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "missing_premise", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"for"⟩, none, some "SD-2"⟩, ⟨⟨"part"⟩, none, some "sd2"⟩]⟩
  expects := [⟨"sd2", [("area", "m6"), ("obligation", "SD-2")]⟩]
  cap := 64

/-- RULES.json, row 29. -/
def rule29 : EachRule where
  row :=
    { rule_id := "fold.sd-2.sd2auth", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 42, input_kind := ["pda.sd2_auth"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.sd2_fold_part", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["pda.sd2_auth", "pda.sd2_auth"]
  relation := "pda.sd2_auth"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "not_evaluated", [], none⟩], .selection, some "not_evaluated"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "our_limit", [], none⟩], .selection, some "our_limit"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "missing_premise", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"for"⟩, none, some "SD-2"⟩, ⟨⟨"part"⟩, none, some "sd2auth"⟩]⟩
  expects := [⟨"sd2auth", [("area", "m6"), ("obligation", "SD-2")]⟩]
  cap := 64

/-- RULES.json, row 30. -/
def rule30 : EachRule where
  row :=
    { rule_id := "fold.sd-2.premr", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 43, input_kind := ["pda.premr_part"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.sd2_fold_part", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["pda.premr_part", "pda.premr_part"]
  relation := "pda.premr_part"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "not_evaluated", [], none⟩], .selection, some "not_evaluated"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "our_limit", [], none⟩], .selection, some "our_limit"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "missing_premise", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"for"⟩, none, some "SD-2"⟩, ⟨⟨"part"⟩, none, some "premr"⟩]⟩
  expects := [⟨"premrelease", [("area", "premises"), ("check", "release_conflict")]⟩]
  cap := 64

/-- RULES.json, row 31. -/
def rule31 : EachRule where
  row :=
    { rule_id := "fold.sd-2", profile := "pg-declared", schema_version := 1, phase := .parseBinding, priority := 2,
      source_order := 44, input_kind := ["pda.sd2_fold_part"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.obligation", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pda.sd2_fold_part", "pda.sd2_fold_part"]
  relation := "pda.sd2_fold_part"
  order := .source
  keys := [⟨⟨"for"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "not_evaluated", [], none⟩], .selection, some "not_evaluated"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "our_limit", [], none⟩], .selection, some "our_limit"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "missing_premise", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "SD-2"⟩]⟩
  expects := [
    ⟨"fold.sd-2.sd2", [("for", "SD-2"), ("part", "sd2")]⟩,
    ⟨"fold.sd-2.sd2auth", [("for", "SD-2"), ("part", "sd2auth")]⟩,
    ⟨"fold.sd-2.premr", [("for", "SD-2"), ("part", "premr")]⟩]
  cap := 64

/-- RULES.json, row 32. -/
def rule32 : EachRule where
  row :=
    { rule_id := "fold.sd-4.sd4", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 45, input_kind := ["pda.sd4"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.sd4_fold_part", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["pda.sd4", "pda.sd4"]
  relation := "pda.sd4"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "not_evaluated", [], none⟩], .selection, some "not_evaluated"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "our_limit", [], none⟩], .selection, some "our_limit"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "missing_premise", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"for"⟩, none, some "SD-4"⟩, ⟨⟨"part"⟩, none, some "sd4"⟩]⟩
  expects := [⟨"sd4", [("area", "m6"), ("obligation", "SD-4")]⟩]
  cap := 64

/-- RULES.json, row 33. -/
def rule33 : EachRule where
  row :=
    { rule_id := "fold.sd-4.sd4auth", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 46, input_kind := ["pda.sd4_auth"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.sd4_fold_part", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["pda.sd4_auth", "pda.sd4_auth"]
  relation := "pda.sd4_auth"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "not_evaluated", [], none⟩], .selection, some "not_evaluated"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "our_limit", [], none⟩], .selection, some "our_limit"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "missing_premise", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"for"⟩, none, some "SD-4"⟩, ⟨⟨"part"⟩, none, some "sd4auth"⟩]⟩
  expects := [⟨"sd4auth", [("area", "m6"), ("obligation", "SD-4")]⟩]
  cap := 64

/-- RULES.json, row 34. -/
def rule34 : EachRule where
  row :=
    { rule_id := "fold.sd-4.premr", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 47, input_kind := ["pda.premr_part"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.sd4_fold_part", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["pda.premr_part", "pda.premr_part"]
  relation := "pda.premr_part"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "not_evaluated", [], none⟩], .selection, some "not_evaluated"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "our_limit", [], none⟩], .selection, some "our_limit"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "missing_premise", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"for"⟩, none, some "SD-4"⟩, ⟨⟨"part"⟩, none, some "premr"⟩]⟩
  expects := [⟨"premrelease", [("area", "premises"), ("check", "release_conflict")]⟩]
  cap := 64

/-- RULES.json, row 35. -/
def rule35 : EachRule where
  row :=
    { rule_id := "fold.sd-4", profile := "pg-declared", schema_version := 1, phase := .parseBinding, priority := 2,
      source_order := 48, input_kind := ["pda.sd4_fold_part"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.obligation", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pda.sd4_fold_part", "pda.sd4_fold_part"]
  relation := "pda.sd4_fold_part"
  order := .source
  keys := [⟨⟨"for"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "not_evaluated", [], none⟩], .selection, some "not_evaluated"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "our_limit", [], none⟩], .selection, some "our_limit"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "missing_premise", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "SD-4"⟩]⟩
  expects := [
    ⟨"fold.sd-4.sd4", [("for", "SD-4"), ("part", "sd4")]⟩,
    ⟨"fold.sd-4.sd4auth", [("for", "SD-4"), ("part", "sd4auth")]⟩,
    ⟨"fold.sd-4.premr", [("for", "SD-4"), ("part", "premr")]⟩]
  cap := 64

/-- RULES.json: the rows in the file's order. -/
def rules : List EachRule :=
  [
    rule0,
    rule1,
    rule2,
    rule3,
    rule4,
    rule5,
    rule6,
    rule7,
    rule8,
    rule9,
    rule10,
    rule11,
    rule12,
    rule13,
    rule14,
    rule15,
    rule16,
    rule17,
    rule18,
    rule19,
    rule20,
    rule21,
    rule22,
    rule23,
    rule24,
    rule25,
    rule26,
    rule27,
    rule28,
    rule29,
    rule30,
    rule31,
    rule32,
    rule33,
    rule34,
    rule35]

/-- KINDS.maker.json's kinds. -/
def makerKinds : List KindDecl :=
  [
    ⟨"pd.untrusted_role", [⟨"name", .string, false, none, .identity, none, none⟩], none⟩,
    ⟨"pd.sd_role", [⟨"name", .string, false, none, .identity, none, none⟩, ⟨"superuser", .boolean, true, none, .value, none, none⟩, ⟨"createrole", .boolean, true, none, .value, none, none⟩, ⟨"bypassrls", .boolean, true, none, .value, none, none⟩, ⟨"untr_state", .string, false, some ["declared", "absent", "not_of_type", "item_empty", "item_over_length", "name_twice"], .value, none, none⟩, ⟨"roles_read", .string, false, some ["complete", "unread", "row_no_name", "name_twice", "no_role"], .value, none, none⟩, ⟨"edges_read", .string, false, some ["complete", "unread", "row_unreadable"], .value, none, none⟩, ⟨"superuser_sent", .boolean, false, none, .value, none, none⟩, ⟨"createrole_sent", .boolean, false, none, .value, none, none⟩, ⟨"bypassrls_sent", .boolean, false, none, .value, none, none⟩, ⟨"sd1_vacuous", .boolean, false, none, .value, none, none⟩], none⟩,
    ⟨"pd.sd_membership", [⟨"row", .integer, false, none, .identity, none, none⟩, ⟨"role", .string, false, none, .value, none, none⟩, ⟨"role_held", .string, false, some ["held", "absent", "not_known"], .value, none, none⟩], none⟩,
    ⟨"pd.function", [⟨"function", .string, false, some ["declared_function"], .identity, none, none⟩, ⟨"fn_state", .string, false, some ["one_definer", "no_definer", "several_definers", "list_absent", "not_a_list", "row_unreadable"], .value, none, none⟩, ⟨"fn_owner", .string, true, none, .value, none, none⟩, ⟨"fn_path_state", .string, false, some ["set", "not_set", "not_known", "not_sent", "no_function"], .value, none, none⟩, ⟨"fn_path_last_temp", .boolean, true, none, .value, none, none⟩, ⟨"fn_acl_state", .string, false, some ["listed", "null", "unreadable", "not_sent", "no_function"], .value, none, none⟩, ⟨"auth_given", .string, false, some ["true", "false", "absent", "not_bool"], .value, none, none⟩, ⟨"ool_given", .string, false, some ["true", "false", "absent", "not_bool"], .value, none, none⟩, ⟨"sp_state", .string, false, some ["no_caller", "not_shown", "not_known", "role_setting", "caller_setting", "all_roles_setting", "auto_file", "conf_file", "not_found"], .value, none, none⟩, ⟨"sp_names_temp", .boolean, true, none, .value, none, none⟩, ⟨"pubacl_state", .string, false, some ["listed", "null", "unreadable", "not_sent", "no_schema"], .value, none, none⟩, ⟨"roles_read", .string, false, some ["complete", "unread", "row_no_name", "name_twice", "no_role"], .value, none, none⟩, ⟨"schemas_read", .string, false, some ["complete", "unread", "row_unreadable", "name_twice"], .value, none, none⟩, ⟨"untr_state", .string, false, some ["declared", "absent", "not_of_type", "item_empty", "item_over_length", "name_twice"], .value, none, none⟩, ⟨"untr_listed", .string, false, some ["empty", "nonempty", "not_known"], .value, none, none⟩, ⟨"fpath_read", .string, false, some ["complete", "not_known"], .value, none, none⟩, ⟨"spath_read", .string, false, some ["complete", "not_known"], .value, none, none⟩, ⟨"edges_read", .string, false, some ["complete", "unread", "row_unreadable"], .value, none, none⟩], none⟩,
    ⟨"pd.function_acl", [⟨"index", .integer, false, none, .identity, none, none⟩, ⟨"grantee", .string, false, none, .value, none, none⟩, ⟨"execute", .boolean, false, none, .value, none, none⟩, ⟨"to_all", .boolean, false, none, .value, none, none⟩], none⟩,
    ⟨"pd.schema", [⟨"name", .string, false, none, .identity, none, none⟩, ⟨"owner", .string, true, none, .value, none, none⟩, ⟨"acl_state", .string, false, some ["listed", "null", "unreadable", "not_sent"], .value, none, none⟩, ⟨"owner_held", .string, false, some ["held", "absent", "not_known", "no_owner"], .value, none, none⟩, ⟨"fn_owner", .string, true, none, .value, none, none⟩, ⟨"roles_read", .string, false, some ["complete", "unread", "row_no_name", "name_twice", "no_role"], .value, none, none⟩, ⟨"untr_state", .string, false, some ["declared", "absent", "not_of_type", "item_empty", "item_over_length", "name_twice"], .value, none, none⟩, ⟨"edges_read", .string, false, some ["complete", "unread", "row_unreadable"], .value, none, none⟩, ⟨"fpath_read", .string, false, some ["complete", "not_known"], .value, none, none⟩, ⟨"spath_read", .string, false, some ["complete", "not_known"], .value, none, none⟩, ⟨"schemas_read", .string, false, some ["complete", "unread", "row_unreadable", "name_twice"], .value, none, none⟩], none⟩,
    ⟨"pd.schema_acl_item", [⟨"schema", .string, false, none, .identity, none, none⟩, ⟨"index", .integer, false, none, .identity, none, none⟩, ⟨"grantee", .string, false, none, .value, none, none⟩, ⟨"create", .boolean, false, none, .value, none, none⟩, ⟨"usage", .boolean, false, none, .value, none, none⟩, ⟨"to_all", .boolean, false, none, .value, none, none⟩, ⟨"grantee_held", .string, false, some ["held", "absent", "not_known", "quoted"], .value, none, none⟩, ⟨"fn_owner", .string, true, none, .value, none, none⟩, ⟨"roles_read", .string, false, some ["complete", "unread", "row_no_name", "name_twice", "no_role"], .value, none, none⟩, ⟨"untr_state", .string, false, some ["declared", "absent", "not_of_type", "item_empty", "item_over_length", "name_twice"], .value, none, none⟩, ⟨"untr_listed", .string, false, some ["empty", "nonempty", "not_known"], .value, none, none⟩, ⟨"edges_read", .string, false, some ["complete", "unread", "row_unreadable"], .value, none, none⟩, ⟨"fpath_read", .string, false, some ["complete", "not_known"], .value, none, none⟩, ⟨"spath_read", .string, false, some ["complete", "not_known"], .value, none, none⟩, ⟨"schemas_read", .string, false, some ["complete", "unread", "row_unreadable", "name_twice"], .value, none, none⟩], none⟩,
    ⟨"pd.path_entry", [⟨"path", .string, false, some ["function", "session"], .identity, none, none⟩, ⟨"pos", .integer, false, none, .identity, none, none⟩, ⟨"schema", .string, false, none, .value, none, none⟩, ⟨"schema_held", .string, false, some ["held", "absent", "temp", "not_known"], .value, none, none⟩], none⟩,
    ⟨"pd.sd_database", [⟨"db", .string, false, some ["current"], .identity, none, none⟩, ⟨"db_current", .string, false, some ["one", "none", "several", "unread", "row_unreadable"], .value, none, none⟩, ⟨"db_owner", .string, true, none, .value, none, none⟩, ⟨"db_owner_held", .string, false, some ["held", "absent", "not_known", "no_owner"], .value, none, none⟩, ⟨"db_acl_state", .string, false, some ["given", "null", "not_of_type", "unreadable", "not_sent", "no_database"], .value, none, none⟩, ⟨"holders_read", .string, false, some ["complete", "not_known"], .value, none, none⟩, ⟨"roles_read", .string, false, some ["complete", "unread", "row_no_name", "name_twice", "no_role"], .value, none, none⟩, ⟨"edges_read", .string, false, some ["complete", "unread", "row_unreadable"], .value, none, none⟩, ⟨"untr_state", .string, false, some ["declared", "absent", "not_of_type", "item_empty", "item_over_length", "name_twice"], .value, none, none⟩, ⟨"untr_listed", .string, false, some ["empty", "nonempty", "not_known"], .value, none, none⟩, ⟨"fpath_read", .string, false, some ["complete", "not_known"], .value, none, none⟩, ⟨"spath_read", .string, false, some ["complete", "not_known"], .value, none, none⟩, ⟨"sd1_vacuous", .boolean, false, none, .value, none, none⟩], none⟩,
    ⟨"pd.sd_db_create", [⟨"index", .integer, false, none, .identity, none, none⟩, ⟨"to_all", .boolean, false, none, .value, none, none⟩, ⟨"grantee_held", .string, false, some ["held", "absent", "not_known", "quoted"], .value, none, none⟩, ⟨"grantee_untr", .string, false, some ["listed", "unlisted", "not_known"], .value, none, none⟩, ⟨"grantee_granted", .string, false, some ["granted", "not_granted", "not_known"], .value, none, none⟩], none⟩]

/-- KINDS.answers.json's kinds. -/
def answerKinds : List KindDecl :=
  [
    ⟨"pda.sd1", [⟨"function", .string, true, some ["declared_function"], .identity, none, none⟩, ⟨"area", .string, false, some ["m6"], .identity, none, none⟩, ⟨"obligation", .string, false, some ["SD-1"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "missing_method", "our_limit", "missing_premise", "vacuous", "not_observed", "no_case", "representation", "not_evaluated"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"pda.sd1_auth", [⟨"name", .string, true, none, .identity, none, none⟩, ⟨"area", .string, false, some ["m6"], .identity, none, none⟩, ⟨"obligation", .string, false, some ["SD-1"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "missing_method", "our_limit", "missing_premise", "vacuous", "not_observed", "no_case", "representation", "not_evaluated"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"pda.sd1_schema", [⟨"name", .string, true, none, .identity, none, none⟩, ⟨"area", .string, false, some ["m6"], .identity, none, none⟩, ⟨"obligation", .string, false, some ["SD-1"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "missing_method", "our_limit", "missing_premise", "vacuous", "not_observed", "no_case", "representation", "not_evaluated"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"pda.sd1_acl", [⟨"schema", .string, true, none, .identity, none, none⟩, ⟨"index", .integer, true, none, .identity, none, none⟩, ⟨"area", .string, false, some ["m6"], .identity, none, none⟩, ⟨"obligation", .string, false, some ["SD-1"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "missing_method", "our_limit", "missing_premise", "vacuous", "not_observed", "no_case", "representation", "not_evaluated"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"pda.sd1_db", [⟨"db", .string, true, some ["current"], .identity, none, none⟩, ⟨"area", .string, false, some ["m6"], .identity, none, none⟩, ⟨"obligation", .string, false, some ["SD-1"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "missing_method", "our_limit", "missing_premise", "vacuous", "not_observed", "no_case", "representation", "not_evaluated"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"pda.sd3", [⟨"function", .string, true, some ["declared_function"], .identity, none, none⟩, ⟨"area", .string, false, some ["m6"], .identity, none, none⟩, ⟨"obligation", .string, false, some ["SD-3"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "missing_method", "our_limit", "missing_premise", "vacuous", "not_observed", "no_case", "representation", "not_evaluated"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"pda.sd3_auth", [⟨"name", .string, true, none, .identity, none, none⟩, ⟨"area", .string, false, some ["m6"], .identity, none, none⟩, ⟨"obligation", .string, false, some ["SD-3"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "missing_method", "our_limit", "missing_premise", "vacuous", "not_observed", "no_case", "representation", "not_evaluated"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"pda.sd3_schema", [⟨"name", .string, true, none, .identity, none, none⟩, ⟨"area", .string, false, some ["m6"], .identity, none, none⟩, ⟨"obligation", .string, false, some ["SD-3"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "missing_method", "our_limit", "missing_premise", "vacuous", "not_observed", "no_case", "representation", "not_evaluated"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"pda.sd3_acl", [⟨"schema", .string, true, none, .identity, none, none⟩, ⟨"index", .integer, true, none, .identity, none, none⟩, ⟨"area", .string, false, some ["m6"], .identity, none, none⟩, ⟨"obligation", .string, false, some ["SD-3"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "missing_method", "our_limit", "missing_premise", "vacuous", "not_observed", "no_case", "representation", "not_evaluated"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"pda.sd3_db", [⟨"db", .string, true, some ["current"], .identity, none, none⟩, ⟨"area", .string, false, some ["m6"], .identity, none, none⟩, ⟨"obligation", .string, false, some ["SD-3"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "missing_method", "our_limit", "missing_premise", "vacuous", "not_observed", "no_case", "representation", "not_evaluated"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"pda.sd2", [⟨"function", .string, true, some ["declared_function"], .identity, none, none⟩, ⟨"area", .string, false, some ["m6"], .identity, none, none⟩, ⟨"obligation", .string, false, some ["SD-2"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "missing_method", "our_limit", "missing_premise", "vacuous", "not_observed", "no_case", "representation", "not_evaluated"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"pda.sd4", [⟨"function", .string, true, some ["declared_function"], .identity, none, none⟩, ⟨"area", .string, false, some ["m6"], .identity, none, none⟩, ⟨"obligation", .string, false, some ["SD-4"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "missing_method", "our_limit", "missing_premise", "vacuous", "not_observed", "no_case", "representation", "not_evaluated"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"pda.sd2_auth", [⟨"name", .string, true, none, .identity, none, none⟩, ⟨"area", .string, false, some ["m6"], .identity, none, none⟩, ⟨"obligation", .string, false, some ["SD-2"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "missing_method", "our_limit", "missing_premise", "vacuous", "not_observed", "no_case", "representation", "not_evaluated"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"pda.sd4_auth", [⟨"name", .string, true, none, .identity, none, none⟩, ⟨"area", .string, false, some ["m6"], .identity, none, none⟩, ⟨"obligation", .string, false, some ["SD-4"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "missing_method", "our_limit", "missing_premise", "vacuous", "not_observed", "no_case", "representation", "not_evaluated"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"pda.sd1_fold_part", [⟨"for", .string, false, some ["SD-1"], .identity, none, none⟩, ⟨"part", .string, false, some ["sd1", "sd1auth", "sd1schema", "sd1acl", "sd1db", "premr"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "missing_method", "our_limit", "missing_premise", "vacuous", "not_observed", "no_case", "representation", "not_evaluated"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"pda.sd3_fold_part", [⟨"for", .string, false, some ["SD-3"], .identity, none, none⟩, ⟨"part", .string, false, some ["sd3", "sd3auth", "sd3schema", "sd3acl", "sd3db", "premr"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "missing_method", "our_limit", "missing_premise", "vacuous", "not_observed", "no_case", "representation", "not_evaluated"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"pda.sd2_fold_part", [⟨"for", .string, false, some ["SD-2"], .identity, none, none⟩, ⟨"part", .string, false, some ["sd2", "sd2auth", "premr"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "missing_method", "our_limit", "missing_premise", "vacuous", "not_observed", "no_case", "representation", "not_evaluated"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"pda.sd4_fold_part", [⟨"for", .string, false, some ["SD-4"], .identity, none, none⟩, ⟨"part", .string, false, some ["sd4", "sd4auth", "premr"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "missing_method", "our_limit", "missing_premise", "vacuous", "not_observed", "no_case", "representation", "not_evaluated"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"pda.obligation", [⟨"obligation", .string, false, some ["PRIV-1", "PRIV-2", "PRIV-3", "PRIV-4", "PRIV-5", "PRIV-6", "GRANT-OPTION-POLICY", "HBA-1", "HBA-2", "HBA-3", "HBA-4", "HBA-5", "HBA-6", "TLS-1", "TLS-2", "TLS-3", "TLS-4", "TLS-5", "REP-1", "REP-2", "REP-3", "REP-3-CONFIG", "RLS-1", "RLS-2", "RLS-3", "RLS-4", "SD-1", "SD-2", "SD-3", "SD-4", "SU-1", "SU-2", "SU-3", "SU-4", "LR-1", "LR-1-SCOPE", "LR-2", "LR-2-APPLY", "LR-3", "LR-4"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "missing_method", "our_limit", "missing_premise", "vacuous", "not_observed", "no_case", "representation", "not_evaluated"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"pda.premr_part", [⟨"doc", .string, true, some ["server"], .identity, none, none⟩, ⟨"area", .string, false, some ["premises"], .identity, none, none⟩, ⟨"check", .string, false, some ["release_conflict"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "missing_method", "our_limit", "missing_premise", "vacuous", "not_observed", "no_case", "representation", "not_evaluated"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩]

/-- The member lookups the two kinds files declare. -/
def members : List Member :=
  [
    ⟨"pd.sd_role", ["name"], "is_untr", "pd.untrusted_role", [(.operand "name", "name")], "listed", "unlisted", .at "untr_state" "declared"⟩,
    ⟨"pd.sd_role", ["name"], "granted", "pd.sd_membership", [(.operand "name", "role")], "granted", "not_granted", .at "edges_read" "complete"⟩,
    ⟨"pd.sd_role", ["name"], "su_f", "pd.sd_role", [(.operand "name", "name"), (.literal (.bool false), "superuser")], "yes", "no", .at "roles_read" "complete"⟩,
    ⟨"pd.sd_role", ["name"], "cr_f", "pd.sd_role", [(.operand "name", "name"), (.literal (.bool false), "createrole")], "yes", "no", .at "roles_read" "complete"⟩,
    ⟨"pd.function", ["function"], "own_super_t", "pd.sd_role", [(.operand "fn_owner", "name"), (.literal (.bool true), "superuser")], "yes", "no", .at "roles_read" "complete"⟩,
    ⟨"pd.function", ["function"], "own_super_f", "pd.sd_role", [(.operand "fn_owner", "name"), (.literal (.bool false), "superuser")], "yes", "no", .at "roles_read" "complete"⟩,
    ⟨"pd.function", ["function"], "own_bypass_t", "pd.sd_role", [(.operand "fn_owner", "name"), (.literal (.bool true), "bypassrls")], "yes", "no", .at "roles_read" "complete"⟩,
    ⟨"pd.function", ["function"], "own_bypass_f", "pd.sd_role", [(.operand "fn_owner", "name"), (.literal (.bool false), "bypassrls")], "yes", "no", .at "roles_read" "complete"⟩,
    ⟨"pd.function", ["function"], "own_cr_t", "pd.sd_role", [(.operand "fn_owner", "name"), (.literal (.bool true), "createrole")], "yes", "no", .at "roles_read" "complete"⟩,
    ⟨"pd.function", ["function"], "own_cr_f", "pd.sd_role", [(.operand "fn_owner", "name"), (.literal (.bool false), "createrole")], "yes", "no", .at "roles_read" "complete"⟩,
    ⟨"pd.function", ["function"], "own_super_sent", "pd.sd_role", [(.operand "fn_owner", "name"), (.literal (.bool true), "superuser_sent")], "yes", "no", .at "roles_read" "complete"⟩,
    ⟨"pd.function", ["function"], "own_bypass_sent", "pd.sd_role", [(.operand "fn_owner", "name"), (.literal (.bool true), "bypassrls_sent")], "yes", "no", .at "roles_read" "complete"⟩,
    ⟨"pd.function", ["function"], "own_cr_sent", "pd.sd_role", [(.operand "fn_owner", "name"), (.literal (.bool true), "createrole_sent")], "yes", "no", .at "roles_read" "complete"⟩,
    ⟨"pd.function", ["function"], "role_absent", "pd.sd_membership", [(.literal (.str "absent"), "role_held")], "found", "none_found", .at "edges_read" "complete"⟩,
    ⟨"pd.function", ["function"], "pub_exec", "pd.function_acl", [(.literal (.bool true), "to_all"), (.literal (.bool true), "execute")], "found", "none_found", .at "fn_acl_state" "listed"⟩,
    ⟨"pd.function", ["function"], "pub_create", "pd.schema_acl_item", [(.literal (.str "public"), "schema"), (.literal (.bool true), "to_all"), (.literal (.bool true), "create")], "found", "none_found", .at "pubacl_state" "listed"⟩,
    ⟨"pd.schema", ["name"], "on_fpath", "pd.path_entry", [(.operand "name", "schema"), (.literal (.str "function"), "path")], "on", "off", .at "fpath_read" "complete"⟩,
    ⟨"pd.schema", ["name"], "on_spath", "pd.path_entry", [(.operand "name", "schema"), (.literal (.str "session"), "path")], "on", "off", .at "spath_read" "complete"⟩,
    ⟨"pd.schema", ["name"], "owner_untr", "pd.untrusted_role", [(.operand "owner", "name")], "listed", "unlisted", .at "untr_state" "declared"⟩,
    ⟨"pd.schema", ["name"], "owner_granted", "pd.sd_membership", [(.operand "owner", "role")], "granted", "not_granted", .at "edges_read" "complete"⟩,
    ⟨"pd.schema", ["name"], "own_super_t", "pd.sd_role", [(.operand "fn_owner", "name"), (.literal (.bool true), "superuser")], "yes", "no", .at "roles_read" "complete"⟩,
    ⟨"pd.schema", ["name"], "own_super_f", "pd.sd_role", [(.operand "fn_owner", "name"), (.literal (.bool false), "superuser")], "yes", "no", .at "roles_read" "complete"⟩,
    ⟨"pd.schema", ["name"], "own_bypass_t", "pd.sd_role", [(.operand "fn_owner", "name"), (.literal (.bool true), "bypassrls")], "yes", "no", .at "roles_read" "complete"⟩,
    ⟨"pd.schema", ["name"], "own_bypass_f", "pd.sd_role", [(.operand "fn_owner", "name"), (.literal (.bool false), "bypassrls")], "yes", "no", .at "roles_read" "complete"⟩,
    ⟨"pd.schema", ["name"], "own_cr_t", "pd.sd_role", [(.operand "fn_owner", "name"), (.literal (.bool true), "createrole")], "yes", "no", .at "roles_read" "complete"⟩,
    ⟨"pd.schema", ["name"], "own_cr_f", "pd.sd_role", [(.operand "fn_owner", "name"), (.literal (.bool false), "createrole")], "yes", "no", .at "roles_read" "complete"⟩,
    ⟨"pd.schema", ["name"], "own_super_sent", "pd.sd_role", [(.operand "fn_owner", "name"), (.literal (.bool true), "superuser_sent")], "yes", "no", .at "roles_read" "complete"⟩,
    ⟨"pd.schema", ["name"], "own_bypass_sent", "pd.sd_role", [(.operand "fn_owner", "name"), (.literal (.bool true), "bypassrls_sent")], "yes", "no", .at "roles_read" "complete"⟩,
    ⟨"pd.schema", ["name"], "own_cr_sent", "pd.sd_role", [(.operand "fn_owner", "name"), (.literal (.bool true), "createrole_sent")], "yes", "no", .at "roles_read" "complete"⟩,
    ⟨"pd.schema", ["name"], "own_usage", "pd.schema_acl_item", [(.operand "name", "schema"), (.operand "fn_owner", "grantee"), (.literal (.bool false), "to_all"), (.literal (.bool true), "usage")], "yes", "no", .at "acl_state" "listed"⟩,
    ⟨"pd.schema", ["name"], "pub_usage", "pd.schema_acl_item", [(.operand "name", "schema"), (.literal (.bool true), "to_all"), (.literal (.bool true), "usage")], "yes", "no", .at "acl_state" "listed"⟩,
    ⟨"pd.schema", ["name"], "owner_is_fn", "pd.schema", [(.operand "name", "name"), (.operand "fn_owner", "owner")], "yes", "no", .at "schemas_read" "complete"⟩,
    ⟨"pd.schema_acl_item", ["schema", "index"], "on_fpath", "pd.path_entry", [(.operand "schema", "schema"), (.literal (.str "function"), "path")], "on", "off", .at "fpath_read" "complete"⟩,
    ⟨"pd.schema_acl_item", ["schema", "index"], "on_spath", "pd.path_entry", [(.operand "schema", "schema"), (.literal (.str "session"), "path")], "on", "off", .at "spath_read" "complete"⟩,
    ⟨"pd.schema_acl_item", ["schema", "index"], "g_untr", "pd.untrusted_role", [(.operand "grantee", "name")], "listed", "unlisted", .at "untr_state" "declared"⟩,
    ⟨"pd.schema_acl_item", ["schema", "index"], "g_granted", "pd.sd_membership", [(.operand "grantee", "role")], "granted", "not_granted", .at "edges_read" "complete"⟩,
    ⟨"pd.schema_acl_item", ["schema", "index"], "own_super_t", "pd.sd_role", [(.operand "fn_owner", "name"), (.literal (.bool true), "superuser")], "yes", "no", .at "roles_read" "complete"⟩,
    ⟨"pd.schema_acl_item", ["schema", "index"], "own_super_f", "pd.sd_role", [(.operand "fn_owner", "name"), (.literal (.bool false), "superuser")], "yes", "no", .at "roles_read" "complete"⟩,
    ⟨"pd.schema_acl_item", ["schema", "index"], "own_bypass_t", "pd.sd_role", [(.operand "fn_owner", "name"), (.literal (.bool true), "bypassrls")], "yes", "no", .at "roles_read" "complete"⟩,
    ⟨"pd.schema_acl_item", ["schema", "index"], "own_bypass_f", "pd.sd_role", [(.operand "fn_owner", "name"), (.literal (.bool false), "bypassrls")], "yes", "no", .at "roles_read" "complete"⟩,
    ⟨"pd.schema_acl_item", ["schema", "index"], "own_cr_t", "pd.sd_role", [(.operand "fn_owner", "name"), (.literal (.bool true), "createrole")], "yes", "no", .at "roles_read" "complete"⟩,
    ⟨"pd.schema_acl_item", ["schema", "index"], "own_cr_f", "pd.sd_role", [(.operand "fn_owner", "name"), (.literal (.bool false), "createrole")], "yes", "no", .at "roles_read" "complete"⟩,
    ⟨"pd.schema_acl_item", ["schema", "index"], "own_super_sent", "pd.sd_role", [(.operand "fn_owner", "name"), (.literal (.bool true), "superuser_sent")], "yes", "no", .at "roles_read" "complete"⟩,
    ⟨"pd.schema_acl_item", ["schema", "index"], "own_bypass_sent", "pd.sd_role", [(.operand "fn_owner", "name"), (.literal (.bool true), "bypassrls_sent")], "yes", "no", .at "roles_read" "complete"⟩,
    ⟨"pd.schema_acl_item", ["schema", "index"], "own_cr_sent", "pd.sd_role", [(.operand "fn_owner", "name"), (.literal (.bool true), "createrole_sent")], "yes", "no", .at "roles_read" "complete"⟩,
    ⟨"pd.schema_acl_item", ["schema", "index"], "own_usage", "pd.schema_acl_item", [(.operand "schema", "schema"), (.operand "fn_owner", "grantee"), (.literal (.bool false), "to_all"), (.literal (.bool true), "usage")], "yes", "no", .at "schemas_read" "complete"⟩,
    ⟨"pd.schema_acl_item", ["schema", "index"], "pub_usage", "pd.schema_acl_item", [(.operand "schema", "schema"), (.literal (.bool true), "to_all"), (.literal (.bool true), "usage")], "yes", "no", .at "schemas_read" "complete"⟩,
    ⟨"pd.sd_database", ["db"], "owner_untr", "pd.untrusted_role", [(.operand "db_owner", "name")], "listed", "unlisted", .at "untr_state" "declared"⟩,
    ⟨"pd.sd_database", ["db"], "owner_granted", "pd.sd_membership", [(.operand "db_owner", "role")], "granted", "not_granted", .at "edges_read" "complete"⟩,
    ⟨"pd.sd_database", ["db"], "fpath_absent", "pd.path_entry", [(.literal (.str "function"), "path"), (.literal (.str "absent"), "schema_held")], "found", "none_found", .at "fpath_read" "complete"⟩,
    ⟨"pd.sd_database", ["db"], "spath_absent", "pd.path_entry", [(.literal (.str "session"), "path"), (.literal (.str "absent"), "schema_held")], "found", "none_found", .at "spath_read" "complete"⟩,
    ⟨"pd.sd_database", ["db"], "create_all", "pd.sd_db_create", [(.literal (.bool true), "to_all")], "found", "none_found", .at "holders_read" "complete"⟩,
    ⟨"pd.sd_database", ["db"], "create_untr", "pd.sd_db_create", [(.literal (.str "listed"), "grantee_untr")], "found", "none_found", .at "holders_read" "complete"⟩,
    ⟨"pd.sd_database", ["db"], "create_granted", "pd.sd_db_create", [(.literal (.str "granted"), "grantee_granted")], "found", "none_found", .at "holders_read" "complete"⟩,
    ⟨"pd.sd_database", ["db"], "create_ghost", "pd.sd_db_create", [(.literal (.str "absent"), "grantee_held")], "found", "none_found", .at "holders_read" "complete"⟩,
    ⟨"pd.sd_database", ["db"], "create_quoted", "pd.sd_db_create", [(.literal (.str "quoted"), "grantee_held")], "found", "none_found", .at "holders_read" "complete"⟩]

/-- Every lookup the two kinds files declare: a membership, a copy or a count. -/
def lookups : List Lookup :=
  [
    .member ⟨"pd.sd_role", ["name"], "is_untr", "pd.untrusted_role", [(.operand "name", "name")], "listed", "unlisted", .at "untr_state" "declared"⟩,
    .member ⟨"pd.sd_role", ["name"], "granted", "pd.sd_membership", [(.operand "name", "role")], "granted", "not_granted", .at "edges_read" "complete"⟩,
    .member ⟨"pd.sd_role", ["name"], "su_f", "pd.sd_role", [(.operand "name", "name"), (.literal (.bool false), "superuser")], "yes", "no", .at "roles_read" "complete"⟩,
    .member ⟨"pd.sd_role", ["name"], "cr_f", "pd.sd_role", [(.operand "name", "name"), (.literal (.bool false), "createrole")], "yes", "no", .at "roles_read" "complete"⟩,
    .member ⟨"pd.function", ["function"], "own_super_t", "pd.sd_role", [(.operand "fn_owner", "name"), (.literal (.bool true), "superuser")], "yes", "no", .at "roles_read" "complete"⟩,
    .member ⟨"pd.function", ["function"], "own_super_f", "pd.sd_role", [(.operand "fn_owner", "name"), (.literal (.bool false), "superuser")], "yes", "no", .at "roles_read" "complete"⟩,
    .member ⟨"pd.function", ["function"], "own_bypass_t", "pd.sd_role", [(.operand "fn_owner", "name"), (.literal (.bool true), "bypassrls")], "yes", "no", .at "roles_read" "complete"⟩,
    .member ⟨"pd.function", ["function"], "own_bypass_f", "pd.sd_role", [(.operand "fn_owner", "name"), (.literal (.bool false), "bypassrls")], "yes", "no", .at "roles_read" "complete"⟩,
    .member ⟨"pd.function", ["function"], "own_cr_t", "pd.sd_role", [(.operand "fn_owner", "name"), (.literal (.bool true), "createrole")], "yes", "no", .at "roles_read" "complete"⟩,
    .member ⟨"pd.function", ["function"], "own_cr_f", "pd.sd_role", [(.operand "fn_owner", "name"), (.literal (.bool false), "createrole")], "yes", "no", .at "roles_read" "complete"⟩,
    .member ⟨"pd.function", ["function"], "own_super_sent", "pd.sd_role", [(.operand "fn_owner", "name"), (.literal (.bool true), "superuser_sent")], "yes", "no", .at "roles_read" "complete"⟩,
    .member ⟨"pd.function", ["function"], "own_bypass_sent", "pd.sd_role", [(.operand "fn_owner", "name"), (.literal (.bool true), "bypassrls_sent")], "yes", "no", .at "roles_read" "complete"⟩,
    .member ⟨"pd.function", ["function"], "own_cr_sent", "pd.sd_role", [(.operand "fn_owner", "name"), (.literal (.bool true), "createrole_sent")], "yes", "no", .at "roles_read" "complete"⟩,
    .member ⟨"pd.function", ["function"], "role_absent", "pd.sd_membership", [(.literal (.str "absent"), "role_held")], "found", "none_found", .at "edges_read" "complete"⟩,
    .member ⟨"pd.function", ["function"], "pub_exec", "pd.function_acl", [(.literal (.bool true), "to_all"), (.literal (.bool true), "execute")], "found", "none_found", .at "fn_acl_state" "listed"⟩,
    .member ⟨"pd.function", ["function"], "pub_create", "pd.schema_acl_item", [(.literal (.str "public"), "schema"), (.literal (.bool true), "to_all"), (.literal (.bool true), "create")], "found", "none_found", .at "pubacl_state" "listed"⟩,
    .member ⟨"pd.schema", ["name"], "on_fpath", "pd.path_entry", [(.operand "name", "schema"), (.literal (.str "function"), "path")], "on", "off", .at "fpath_read" "complete"⟩,
    .member ⟨"pd.schema", ["name"], "on_spath", "pd.path_entry", [(.operand "name", "schema"), (.literal (.str "session"), "path")], "on", "off", .at "spath_read" "complete"⟩,
    .member ⟨"pd.schema", ["name"], "owner_untr", "pd.untrusted_role", [(.operand "owner", "name")], "listed", "unlisted", .at "untr_state" "declared"⟩,
    .member ⟨"pd.schema", ["name"], "owner_granted", "pd.sd_membership", [(.operand "owner", "role")], "granted", "not_granted", .at "edges_read" "complete"⟩,
    .member ⟨"pd.schema", ["name"], "own_super_t", "pd.sd_role", [(.operand "fn_owner", "name"), (.literal (.bool true), "superuser")], "yes", "no", .at "roles_read" "complete"⟩,
    .member ⟨"pd.schema", ["name"], "own_super_f", "pd.sd_role", [(.operand "fn_owner", "name"), (.literal (.bool false), "superuser")], "yes", "no", .at "roles_read" "complete"⟩,
    .member ⟨"pd.schema", ["name"], "own_bypass_t", "pd.sd_role", [(.operand "fn_owner", "name"), (.literal (.bool true), "bypassrls")], "yes", "no", .at "roles_read" "complete"⟩,
    .member ⟨"pd.schema", ["name"], "own_bypass_f", "pd.sd_role", [(.operand "fn_owner", "name"), (.literal (.bool false), "bypassrls")], "yes", "no", .at "roles_read" "complete"⟩,
    .member ⟨"pd.schema", ["name"], "own_cr_t", "pd.sd_role", [(.operand "fn_owner", "name"), (.literal (.bool true), "createrole")], "yes", "no", .at "roles_read" "complete"⟩,
    .member ⟨"pd.schema", ["name"], "own_cr_f", "pd.sd_role", [(.operand "fn_owner", "name"), (.literal (.bool false), "createrole")], "yes", "no", .at "roles_read" "complete"⟩,
    .member ⟨"pd.schema", ["name"], "own_super_sent", "pd.sd_role", [(.operand "fn_owner", "name"), (.literal (.bool true), "superuser_sent")], "yes", "no", .at "roles_read" "complete"⟩,
    .member ⟨"pd.schema", ["name"], "own_bypass_sent", "pd.sd_role", [(.operand "fn_owner", "name"), (.literal (.bool true), "bypassrls_sent")], "yes", "no", .at "roles_read" "complete"⟩,
    .member ⟨"pd.schema", ["name"], "own_cr_sent", "pd.sd_role", [(.operand "fn_owner", "name"), (.literal (.bool true), "createrole_sent")], "yes", "no", .at "roles_read" "complete"⟩,
    .member ⟨"pd.schema", ["name"], "own_usage", "pd.schema_acl_item", [(.operand "name", "schema"), (.operand "fn_owner", "grantee"), (.literal (.bool false), "to_all"), (.literal (.bool true), "usage")], "yes", "no", .at "acl_state" "listed"⟩,
    .member ⟨"pd.schema", ["name"], "pub_usage", "pd.schema_acl_item", [(.operand "name", "schema"), (.literal (.bool true), "to_all"), (.literal (.bool true), "usage")], "yes", "no", .at "acl_state" "listed"⟩,
    .member ⟨"pd.schema", ["name"], "owner_is_fn", "pd.schema", [(.operand "name", "name"), (.operand "fn_owner", "owner")], "yes", "no", .at "schemas_read" "complete"⟩,
    .member ⟨"pd.schema_acl_item", ["schema", "index"], "on_fpath", "pd.path_entry", [(.operand "schema", "schema"), (.literal (.str "function"), "path")], "on", "off", .at "fpath_read" "complete"⟩,
    .member ⟨"pd.schema_acl_item", ["schema", "index"], "on_spath", "pd.path_entry", [(.operand "schema", "schema"), (.literal (.str "session"), "path")], "on", "off", .at "spath_read" "complete"⟩,
    .member ⟨"pd.schema_acl_item", ["schema", "index"], "g_untr", "pd.untrusted_role", [(.operand "grantee", "name")], "listed", "unlisted", .at "untr_state" "declared"⟩,
    .member ⟨"pd.schema_acl_item", ["schema", "index"], "g_granted", "pd.sd_membership", [(.operand "grantee", "role")], "granted", "not_granted", .at "edges_read" "complete"⟩,
    .member ⟨"pd.schema_acl_item", ["schema", "index"], "own_super_t", "pd.sd_role", [(.operand "fn_owner", "name"), (.literal (.bool true), "superuser")], "yes", "no", .at "roles_read" "complete"⟩,
    .member ⟨"pd.schema_acl_item", ["schema", "index"], "own_super_f", "pd.sd_role", [(.operand "fn_owner", "name"), (.literal (.bool false), "superuser")], "yes", "no", .at "roles_read" "complete"⟩,
    .member ⟨"pd.schema_acl_item", ["schema", "index"], "own_bypass_t", "pd.sd_role", [(.operand "fn_owner", "name"), (.literal (.bool true), "bypassrls")], "yes", "no", .at "roles_read" "complete"⟩,
    .member ⟨"pd.schema_acl_item", ["schema", "index"], "own_bypass_f", "pd.sd_role", [(.operand "fn_owner", "name"), (.literal (.bool false), "bypassrls")], "yes", "no", .at "roles_read" "complete"⟩,
    .member ⟨"pd.schema_acl_item", ["schema", "index"], "own_cr_t", "pd.sd_role", [(.operand "fn_owner", "name"), (.literal (.bool true), "createrole")], "yes", "no", .at "roles_read" "complete"⟩,
    .member ⟨"pd.schema_acl_item", ["schema", "index"], "own_cr_f", "pd.sd_role", [(.operand "fn_owner", "name"), (.literal (.bool false), "createrole")], "yes", "no", .at "roles_read" "complete"⟩,
    .member ⟨"pd.schema_acl_item", ["schema", "index"], "own_super_sent", "pd.sd_role", [(.operand "fn_owner", "name"), (.literal (.bool true), "superuser_sent")], "yes", "no", .at "roles_read" "complete"⟩,
    .member ⟨"pd.schema_acl_item", ["schema", "index"], "own_bypass_sent", "pd.sd_role", [(.operand "fn_owner", "name"), (.literal (.bool true), "bypassrls_sent")], "yes", "no", .at "roles_read" "complete"⟩,
    .member ⟨"pd.schema_acl_item", ["schema", "index"], "own_cr_sent", "pd.sd_role", [(.operand "fn_owner", "name"), (.literal (.bool true), "createrole_sent")], "yes", "no", .at "roles_read" "complete"⟩,
    .member ⟨"pd.schema_acl_item", ["schema", "index"], "own_usage", "pd.schema_acl_item", [(.operand "schema", "schema"), (.operand "fn_owner", "grantee"), (.literal (.bool false), "to_all"), (.literal (.bool true), "usage")], "yes", "no", .at "schemas_read" "complete"⟩,
    .member ⟨"pd.schema_acl_item", ["schema", "index"], "pub_usage", "pd.schema_acl_item", [(.operand "schema", "schema"), (.literal (.bool true), "to_all"), (.literal (.bool true), "usage")], "yes", "no", .at "schemas_read" "complete"⟩,
    .member ⟨"pd.sd_database", ["db"], "owner_untr", "pd.untrusted_role", [(.operand "db_owner", "name")], "listed", "unlisted", .at "untr_state" "declared"⟩,
    .member ⟨"pd.sd_database", ["db"], "owner_granted", "pd.sd_membership", [(.operand "db_owner", "role")], "granted", "not_granted", .at "edges_read" "complete"⟩,
    .member ⟨"pd.sd_database", ["db"], "fpath_absent", "pd.path_entry", [(.literal (.str "function"), "path"), (.literal (.str "absent"), "schema_held")], "found", "none_found", .at "fpath_read" "complete"⟩,
    .member ⟨"pd.sd_database", ["db"], "spath_absent", "pd.path_entry", [(.literal (.str "session"), "path"), (.literal (.str "absent"), "schema_held")], "found", "none_found", .at "spath_read" "complete"⟩,
    .member ⟨"pd.sd_database", ["db"], "create_all", "pd.sd_db_create", [(.literal (.bool true), "to_all")], "found", "none_found", .at "holders_read" "complete"⟩,
    .member ⟨"pd.sd_database", ["db"], "create_untr", "pd.sd_db_create", [(.literal (.str "listed"), "grantee_untr")], "found", "none_found", .at "holders_read" "complete"⟩,
    .member ⟨"pd.sd_database", ["db"], "create_granted", "pd.sd_db_create", [(.literal (.str "granted"), "grantee_granted")], "found", "none_found", .at "holders_read" "complete"⟩,
    .member ⟨"pd.sd_database", ["db"], "create_ghost", "pd.sd_db_create", [(.literal (.str "absent"), "grantee_held")], "found", "none_found", .at "holders_read" "complete"⟩,
    .member ⟨"pd.sd_database", ["db"], "create_quoted", "pd.sd_db_create", [(.literal (.str "quoted"), "grantee_held")], "found", "none_found", .at "holders_read" "complete"⟩]

/-- The kinds that declare an `empty`. -/
def emptyKinds : List String :=
  ["pd.sd_role", "pd.schema", "pd.schema_acl_item", "pd.sd_db_create"]

/-- The gap constructs the two kinds files declare. -/
def gapConstructs : List GapConstruct :=
  [
    ⟨"pd.member_not_handed", ["unit"], .list ["pd.function", "pd.schema", "pd.schema_acl_item", "pd.path_entry", "pd.sd_database"], ["input"]⟩]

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

end Assure.PgDeclaredSearchPathRules
