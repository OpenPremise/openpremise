import profiles.RuleSetLookups
import profiles.RuleSetGaps
import grammar.OpsFold

/-! A profile group's rule set of the fourteenth operator as a term in the operator model's own types: the
print of tools/profile_rules_lean.py over the group's four files RULES.json, KINDS.maker.json,
KINDS.answers.json and WORDS.json, whose sha256 `source` holds. No line of this file is written by hand, and
it holds no theorem. What the term carries of the four files and what it leaves out is the program's own
text. -/

namespace Assure.PgDeclaredSuperuserRules

open Assure.Vocab Assure.Ops Assure.RuleSet

/-- The four files this term is the print of, each with the sha256 of its bytes. -/
def source : List (String × String) :=
  [
    ("RULES.json", "11c6e2d85f82933e7b8f4bc87c828b0f207f852d5954be238c0c9672bc889a51"),
    ("KINDS.maker.json", "b0cce40c8e75884b443a6e09655c50a6c406e9fae2949b4e935540edc503a065"),
    ("KINDS.answers.json", "4567577f46a68e8c3fd55231ff42e02dc107862377885683a3e2eced181c98f4"),
    ("WORDS.json", "017cb3c737b7ca0f5e30911613dead461509e88de46057a2d0669e916b65b0e8")]

/-- RULES.json, row 0. -/
def rule0 : EachRule where
  row :=
    { rule_id := "su1", profile := "pg-declared", schema_version := 1, phase := .parseBinding, priority := 0,
      source_order := 0, input_kind := ["pd.role"], bindings := ["over"], selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.su1", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pd.role", "pd.role"]
  relation := "pd.role"
  order := .source
  keys := [⟨⟨"name"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.member, ⟨"su1_major"⟩, "", ["outside", "not_a_major", "not_integer", "absent", "unread"], none⟩], .selection, some "no_case"⟩,
    ⟨2, [⟨.literal, ⟨"first_super_held"⟩, "true", [], none⟩, ⟨.literal, ⟨"first_super"⟩, "true", [], none⟩, ⟨.literal, ⟨"superuser"⟩, "false", [], none⟩, ⟨.member, ⟨"su1_major"⟩, "", ["14", "15"], none⟩], .selection, some "our_limit"⟩,
    ⟨3, [⟨.literal, ⟨"superuser"⟩, "false", [], none⟩, ⟨.literal, ⟨"is_admin"⟩, "listed", [], none⟩], .selection, some "fails"⟩,
    ⟨4, [⟨.literal, ⟨"superuser"⟩, "false", [], none⟩, ⟨.literal, ⟨"is_admin"⟩, "unlisted", [], none⟩, ⟨.literal, ⟨"admins_declared"⟩, "declared", [], none⟩], .selection, some "holds"⟩,
    ⟨5, [⟨.literal, ⟨"superuser"⟩, "true", [], none⟩, ⟨.literal, ⟨"is_admin"⟩, "unlisted", [], none⟩, ⟨.literal, ⟨"admins_declared"⟩, "declared", [], none⟩], .selection, some "fails"⟩,
    ⟨6, [⟨.literal, ⟨"superuser"⟩, "true", [], none⟩, ⟨.literal, ⟨"is_app"⟩, "listed", [], none⟩], .selection, some "fails"⟩,
    ⟨7, [⟨.literal, ⟨"superuser"⟩, "true", [], none⟩, ⟨.literal, ⟨"is_admin"⟩, "listed", [], none⟩, ⟨.literal, ⟨"is_app"⟩, "unlisted", [], none⟩, ⟨.literal, ⟨"apps_declared"⟩, "declared", [], none⟩], .selection, some "holds"⟩,
    ⟨8, [], .selection, some "not_observed"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "m7"⟩, ⟨⟨"obligation"⟩, none, some "SU-1"⟩]⟩
  expects := []
  cap := 4096

/-- RULES.json, row 1. -/
def rule1 : EachRule where
  row :=
    { rule_id := "premrelease", profile := "pg-declared", schema_version := 1, phase := .parseBinding, priority := 0,
      source_order := 1, input_kind := ["pd.server_release"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.premr_part", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pd.server_release", "pd.server_release"]
  relation := "pd.server_release"
  order := .source
  keys := [⟨⟨"doc"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"major"⟩, "unread", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"major"⟩, "absent", [], none⟩], .selection, some "representation"⟩,
    ⟨3, [⟨.literal, ⟨"major"⟩, "not_integer", [], none⟩], .selection, some "representation"⟩,
    ⟨4, [⟨.literal, ⟨"major"⟩, "not_a_major", [], none⟩], .selection, some "representation"⟩,
    ⟨5, [⟨.literal, ⟨"major"⟩, "outside", [], none⟩], .selection, some "our_limit"⟩,
    ⟨6, [⟨.literal, ⟨"release_state"⟩, "unreadable", [], none⟩], .selection, some "representation"⟩,
    ⟨7, [⟨.literal, ⟨"side_major_state"⟩, "unreadable", [], none⟩], .selection, some "representation"⟩,
    ⟨8, [⟨.literal, ⟨"snap_release_state"⟩, "unreadable", [], none⟩], .selection, some "representation"⟩,
    ⟨9, [⟨.literal, ⟨"snap_release_state"⟩, "snapshot_not_read", [], none⟩], .selection, some "representation"⟩,
    ⟨10, [⟨.literal, ⟨"release_held"⟩, "false", [], none⟩, ⟨.literal, ⟨"side_major_held"⟩, "false", [], none⟩, ⟨.literal, ⟨"snap_release_held"⟩, "false", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨11, [⟨.literal, ⟨"release_pair"⟩, "differ", [], none⟩], .selection, some "representation"⟩,
    ⟨12, [⟨.literal, ⟨"release_held"⟩, "true", [], none⟩, ⟨.literal, ⟨"major"⟩, "14", [], none⟩, ⟨.cmp, ⟨"release_int"⟩, "139999", [], some .le⟩], .selection, some "representation"⟩,
    ⟨13, [⟨.literal, ⟨"release_held"⟩, "true", [], none⟩, ⟨.literal, ⟨"major"⟩, "14", [], none⟩, ⟨.cmp, ⟨"release_int"⟩, "150000", [], some .ge⟩], .selection, some "representation"⟩,
    ⟨14, [⟨.literal, ⟨"release_held"⟩, "true", [], none⟩, ⟨.literal, ⟨"major"⟩, "15", [], none⟩, ⟨.cmp, ⟨"release_int"⟩, "149999", [], some .le⟩], .selection, some "representation"⟩,
    ⟨15, [⟨.literal, ⟨"release_held"⟩, "true", [], none⟩, ⟨.literal, ⟨"major"⟩, "15", [], none⟩, ⟨.cmp, ⟨"release_int"⟩, "160000", [], some .ge⟩], .selection, some "representation"⟩,
    ⟨16, [⟨.literal, ⟨"release_held"⟩, "true", [], none⟩, ⟨.literal, ⟨"major"⟩, "16", [], none⟩, ⟨.cmp, ⟨"release_int"⟩, "159999", [], some .le⟩], .selection, some "representation"⟩,
    ⟨17, [⟨.literal, ⟨"release_held"⟩, "true", [], none⟩, ⟨.literal, ⟨"major"⟩, "16", [], none⟩, ⟨.cmp, ⟨"release_int"⟩, "170000", [], some .ge⟩], .selection, some "representation"⟩,
    ⟨18, [⟨.literal, ⟨"release_held"⟩, "true", [], none⟩, ⟨.literal, ⟨"major"⟩, "17", [], none⟩, ⟨.cmp, ⟨"release_int"⟩, "169999", [], some .le⟩], .selection, some "representation"⟩,
    ⟨19, [⟨.literal, ⟨"release_held"⟩, "true", [], none⟩, ⟨.literal, ⟨"major"⟩, "17", [], none⟩, ⟨.cmp, ⟨"release_int"⟩, "180000", [], some .ge⟩], .selection, some "representation"⟩,
    ⟨20, [⟨.literal, ⟨"release_held"⟩, "true", [], none⟩, ⟨.literal, ⟨"major"⟩, "18", [], none⟩, ⟨.cmp, ⟨"release_int"⟩, "179999", [], some .le⟩], .selection, some "representation"⟩,
    ⟨21, [⟨.literal, ⟨"release_held"⟩, "true", [], none⟩, ⟨.literal, ⟨"major"⟩, "18", [], none⟩, ⟨.cmp, ⟨"release_int"⟩, "190000", [], some .ge⟩], .selection, some "representation"⟩,
    ⟨22, [⟨.literal, ⟨"side_major_held"⟩, "true", [], none⟩, ⟨.literal, ⟨"major"⟩, "14", [], none⟩, ⟨.cmp, ⟨"side_major"⟩, "13", [], some .le⟩], .selection, some "representation"⟩,
    ⟨23, [⟨.literal, ⟨"side_major_held"⟩, "true", [], none⟩, ⟨.literal, ⟨"major"⟩, "14", [], none⟩, ⟨.cmp, ⟨"side_major"⟩, "15", [], some .ge⟩], .selection, some "representation"⟩,
    ⟨24, [⟨.literal, ⟨"side_major_held"⟩, "true", [], none⟩, ⟨.literal, ⟨"major"⟩, "15", [], none⟩, ⟨.cmp, ⟨"side_major"⟩, "14", [], some .le⟩], .selection, some "representation"⟩,
    ⟨25, [⟨.literal, ⟨"side_major_held"⟩, "true", [], none⟩, ⟨.literal, ⟨"major"⟩, "15", [], none⟩, ⟨.cmp, ⟨"side_major"⟩, "16", [], some .ge⟩], .selection, some "representation"⟩,
    ⟨26, [⟨.literal, ⟨"side_major_held"⟩, "true", [], none⟩, ⟨.literal, ⟨"major"⟩, "16", [], none⟩, ⟨.cmp, ⟨"side_major"⟩, "15", [], some .le⟩], .selection, some "representation"⟩,
    ⟨27, [⟨.literal, ⟨"side_major_held"⟩, "true", [], none⟩, ⟨.literal, ⟨"major"⟩, "16", [], none⟩, ⟨.cmp, ⟨"side_major"⟩, "17", [], some .ge⟩], .selection, some "representation"⟩,
    ⟨28, [⟨.literal, ⟨"side_major_held"⟩, "true", [], none⟩, ⟨.literal, ⟨"major"⟩, "17", [], none⟩, ⟨.cmp, ⟨"side_major"⟩, "16", [], some .le⟩], .selection, some "representation"⟩,
    ⟨29, [⟨.literal, ⟨"side_major_held"⟩, "true", [], none⟩, ⟨.literal, ⟨"major"⟩, "17", [], none⟩, ⟨.cmp, ⟨"side_major"⟩, "18", [], some .ge⟩], .selection, some "representation"⟩,
    ⟨30, [⟨.literal, ⟨"side_major_held"⟩, "true", [], none⟩, ⟨.literal, ⟨"major"⟩, "18", [], none⟩, ⟨.cmp, ⟨"side_major"⟩, "17", [], some .le⟩], .selection, some "representation"⟩,
    ⟨31, [⟨.literal, ⟨"side_major_held"⟩, "true", [], none⟩, ⟨.literal, ⟨"major"⟩, "18", [], none⟩, ⟨.cmp, ⟨"side_major"⟩, "19", [], some .ge⟩], .selection, some "representation"⟩,
    ⟨32, [⟨.literal, ⟨"snap_release_held"⟩, "true", [], none⟩, ⟨.literal, ⟨"major"⟩, "14", [], none⟩, ⟨.cmp, ⟨"snap_release_int"⟩, "139999", [], some .le⟩], .selection, some "representation"⟩,
    ⟨33, [⟨.literal, ⟨"snap_release_held"⟩, "true", [], none⟩, ⟨.literal, ⟨"major"⟩, "14", [], none⟩, ⟨.cmp, ⟨"snap_release_int"⟩, "150000", [], some .ge⟩], .selection, some "representation"⟩,
    ⟨34, [⟨.literal, ⟨"snap_release_held"⟩, "true", [], none⟩, ⟨.literal, ⟨"major"⟩, "15", [], none⟩, ⟨.cmp, ⟨"snap_release_int"⟩, "149999", [], some .le⟩], .selection, some "representation"⟩,
    ⟨35, [⟨.literal, ⟨"snap_release_held"⟩, "true", [], none⟩, ⟨.literal, ⟨"major"⟩, "15", [], none⟩, ⟨.cmp, ⟨"snap_release_int"⟩, "160000", [], some .ge⟩], .selection, some "representation"⟩,
    ⟨36, [⟨.literal, ⟨"snap_release_held"⟩, "true", [], none⟩, ⟨.literal, ⟨"major"⟩, "16", [], none⟩, ⟨.cmp, ⟨"snap_release_int"⟩, "159999", [], some .le⟩], .selection, some "representation"⟩,
    ⟨37, [⟨.literal, ⟨"snap_release_held"⟩, "true", [], none⟩, ⟨.literal, ⟨"major"⟩, "16", [], none⟩, ⟨.cmp, ⟨"snap_release_int"⟩, "170000", [], some .ge⟩], .selection, some "representation"⟩,
    ⟨38, [⟨.literal, ⟨"snap_release_held"⟩, "true", [], none⟩, ⟨.literal, ⟨"major"⟩, "17", [], none⟩, ⟨.cmp, ⟨"snap_release_int"⟩, "169999", [], some .le⟩], .selection, some "representation"⟩,
    ⟨39, [⟨.literal, ⟨"snap_release_held"⟩, "true", [], none⟩, ⟨.literal, ⟨"major"⟩, "17", [], none⟩, ⟨.cmp, ⟨"snap_release_int"⟩, "180000", [], some .ge⟩], .selection, some "representation"⟩,
    ⟨40, [⟨.literal, ⟨"snap_release_held"⟩, "true", [], none⟩, ⟨.literal, ⟨"major"⟩, "18", [], none⟩, ⟨.cmp, ⟨"snap_release_int"⟩, "179999", [], some .le⟩], .selection, some "representation"⟩,
    ⟨41, [⟨.literal, ⟨"snap_release_held"⟩, "true", [], none⟩, ⟨.literal, ⟨"major"⟩, "18", [], none⟩, ⟨.cmp, ⟨"snap_release_int"⟩, "190000", [], some .ge⟩], .selection, some "representation"⟩,
    ⟨42, [], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "premises"⟩, ⟨⟨"check"⟩, none, some "release_conflict"⟩]⟩
  expects := []
  cap := 4

/-- RULES.json, row 2. -/
def rule2 : EachRule where
  row :=
    { rule_id := "b67p_m7_prefix", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 0, source_order := 2, input_kind := ["pd.b67p_m7_role"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.b67p_m7", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pd.b67p_m7_role", "pd.b67p_m7_role"]
  relation := "pd.b67p_m7_role"
  order := .source
  keys := [⟨⟨"b67p_at"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"b67p_pg"⟩, "true", [], none⟩, ⟨.literal, ⟨"b67p_pinned"⟩, "not_pinned", [], none⟩, ⟨.member, ⟨"b67p_major"⟩, "", ["14", "15", "16", "17", "18"], none⟩], .selection, some "our_limit"⟩,
    ⟨2, [], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "m7"⟩, ⟨⟨"check"⟩, none, some "m7_prefix"⟩]⟩
  expects := []
  cap := 4096

/-- RULES.json, row 3. -/
def rule3 : EachRule where
  row :=
    { rule_id := "b67p_m7_name_empty", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 0, source_order := 3, input_kind := ["pd.b67p_m7_role"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.b67p_m7", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pd.b67p_m7_role", "pd.b67p_m7_role"]
  relation := "pd.b67p_m7_role"
  order := .source
  keys := [⟨⟨"b67p_at"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.cmp, ⟨"b67p_len"⟩, "0", [], some .le⟩], .selection, some "representation"⟩,
    ⟨2, [], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "m7"⟩, ⟨⟨"check"⟩, none, some "m7_name_empty"⟩]⟩
  expects := []
  cap := 4096

/-- RULES.json, row 4. -/
def rule4 : EachRule where
  row :=
    { rule_id := "b67p_m7_name_long", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 0, source_order := 4, input_kind := ["pd.b67p_m7_role"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.b67p_m7", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pd.b67p_m7_role", "pd.b67p_m7_role"]
  relation := "pd.b67p_m7_role"
  order := .source
  keys := [⟨⟨"b67p_at"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.cmp, ⟨"b67p_len"⟩, "81", [], some .ge⟩], .selection, some "representation"⟩,
    ⟨2, [], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "m7"⟩, ⟨⟨"check"⟩, none, some "m7_name_long"⟩]⟩
  expects := []
  cap := 4096

/-- RULES.json, row 5. -/
def rule5 : EachRule where
  row :=
    { rule_id := "b67p_m7_name_public", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 0, source_order := 5, input_kind := ["pd.b67p_m7_role"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.b67p_m7", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pd.b67p_m7_role", "pd.b67p_m7_role"]
  relation := "pd.b67p_m7_role"
  order := .source
  keys := [⟨⟨"b67p_at"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"b67p_at"⟩, "PUBLIC", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "m7"⟩, ⟨⟨"check"⟩, none, some "m7_name_public"⟩]⟩
  expects := []
  cap := 4096

/-- RULES.json, row 6. -/
def rule6 : EachRule where
  row :=
    { rule_id := "b67p_m7_declname", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 0, source_order := 6, input_kind := ["pd.b67p_m7_dname"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.b67p_m7", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pd.b67p_m7_dname", "pd.b67p_m7_dname"]
  relation := "pd.b67p_m7_dname"
  order := .source
  keys := [⟨⟨"b67p_at"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"b67p_held"⟩, "true", [], none⟩, ⟨.member, ⟨"b67p_list"⟩, "", ["administrators", "applications"], none⟩, ⟨.literal, ⟨"b67p_dname_role"⟩, "not_role", [], none⟩, ⟨.literal, ⟨"b67p_roles_read"⟩, "complete", [], none⟩], .selection, some "not_observed"⟩,
    ⟨2, [⟨.literal, ⟨"b67p_held"⟩, "true", [], none⟩, ⟨.member, ⟨"b67p_list"⟩, "", ["administrators", "applications"], none⟩, ⟨.literal, ⟨"b67p_dname_role"⟩, "role", [], none⟩], .selection, some "no_case"⟩,
    ⟨3, [⟨.literal, ⟨"b67p_held"⟩, "true", [], none⟩, ⟨.member, ⟨"b67p_list"⟩, "", ["administrators", "applications"], none⟩, ⟨.literal, ⟨"b67p_dname_role"⟩, "not_role", [], none⟩], .selection, some "not_observed"⟩,
    ⟨4, [], .selection, some "not_observed"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "m7"⟩, ⟨⟨"check"⟩, none, some "m7_declname"⟩]⟩
  expects := []
  cap := 4096

/-- RULES.json, row 7. -/
def rule7 : EachRule where
  row :=
    { rule_id := "b67p_m7_roles_twice", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 0, source_order := 7, input_kind := ["pd.b67p_m7_decl"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.b67p_m7_k2", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pd.b67p_m7_decl", "pd.b67p_m7_decl"]
  relation := "pd.b67p_m7_decl"
  order := .source
  keys := [⟨⟨"b67p_at"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"b67p_roles_read"⟩, "name_twice", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"b67p_roles_read"⟩, "complete", [], none⟩], .selection, some "no_case"⟩,
    ⟨3, [], .selection, some "not_observed"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "m7"⟩, ⟨⟨"check"⟩, none, some "m7_roles_twice"⟩]⟩
  expects := []
  cap := 4

/-- RULES.json, row 8. -/
def rule8 : EachRule where
  row :=
    { rule_id := "fold.su-1.su1", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 8, input_kind := ["pda.su1"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.fold_part", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pda.su1", "pda.su1"]
  relation := "pda.su1"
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
  stamp := ⟨[⟨⟨"for"⟩, none, some "SU-1"⟩, ⟨⟨"part"⟩, none, some "su1"⟩]⟩
  expects := [⟨"su1", [("area", "m7"), ("obligation", "SU-1")]⟩]
  cap := 64

/-- RULES.json, row 9. -/
def rule9 : EachRule where
  row :=
    { rule_id := "fold.su-1.premr", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 9, input_kind := ["pda.premr_part"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.fold_part", evidence := [], order := [], literal_refs := [], policy_refs := [] }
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
  stamp := ⟨[⟨⟨"for"⟩, none, some "SU-1"⟩, ⟨⟨"part"⟩, none, some "premr"⟩]⟩
  expects := [⟨"premrelease", [("area", "premises"), ("check", "release_conflict")]⟩]
  cap := 64

/-- RULES.json, row 10. -/
def rule10 : EachRule where
  row :=
    { rule_id := "fold.su-1.b67p_m7", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 10, input_kind := ["pda.b67p_m7"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.fold_part", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pda.b67p_m7", "pda.b67p_m7"]
  relation := "pda.b67p_m7"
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
  stamp := ⟨[⟨⟨"for"⟩, none, some "SU-1"⟩, ⟨⟨"part"⟩, none, some "b67p_m7"⟩]⟩
  expects := [
    ⟨"b67p_m7_prefix", [("area", "m7"), ("check", "m7_prefix")]⟩,
    ⟨"b67p_m7_name_empty", [("area", "m7"), ("check", "m7_name_empty")]⟩,
    ⟨"b67p_m7_name_long", [("area", "m7"), ("check", "m7_name_long")]⟩,
    ⟨"b67p_m7_name_public", [("area", "m7"), ("check", "m7_name_public")]⟩,
    ⟨"b67p_m7_declname", [("area", "m7"), ("check", "m7_declname")]⟩]
  cap := 64

/-- RULES.json, row 11. -/
def rule11 : EachRule where
  row :=
    { rule_id := "fold.su-1.b67p_m7_k2", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 11, input_kind := ["pda.b67p_m7_k2"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.fold_part", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pda.b67p_m7_k2", "pda.b67p_m7_k2"]
  relation := "pda.b67p_m7_k2"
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
  stamp := ⟨[⟨⟨"for"⟩, none, some "SU-1"⟩, ⟨⟨"part"⟩, none, some "b67p_m7_k2"⟩]⟩
  expects := [⟨"b67p_m7_roles_twice", [("area", "m7"), ("check", "m7_roles_twice")]⟩]
  cap := 64

/-- RULES.json, row 12. -/
def rule12 : EachRule where
  row :=
    { rule_id := "fold.su-1", profile := "pg-declared", schema_version := 1, phase := .parseBinding, priority := 2,
      source_order := 12, input_kind := ["pda.fold_part"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.obligation", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pda.fold_part", "pda.fold_part"]
  relation := "pda.fold_part"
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
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "SU-1"⟩]⟩
  expects := [
    ⟨"fold.su-1.su1", [("for", "SU-1"), ("part", "su1")]⟩,
    ⟨"fold.su-1.premr", [("for", "SU-1"), ("part", "premr")]⟩,
    ⟨"fold.su-1.b67p_m7", [("for", "SU-1"), ("part", "b67p_m7")]⟩,
    ⟨"fold.su-1.b67p_m7_k2", [("for", "SU-1"), ("part", "b67p_m7_k2")]⟩]
  cap := 64

/-- RULES.json: the rows in the file's order. -/
def rules : List EachRule :=
  [rule0, rule1, rule2, rule3, rule4, rule5, rule6, rule7, rule8, rule9, rule10, rule11, rule12]

/-- KINDS.maker.json's kinds. -/
def makerKinds : List KindDecl :=
  [
    ⟨"pd.decl_admin", [⟨"name", .string, false, none, .identity, none, none⟩], none⟩,
    ⟨"pd.decl_app", [⟨"name", .string, false, none, .identity, none, none⟩], none⟩,
    ⟨"pd.server_release", [⟨"doc", .string, false, some ["server"], .identity, none, none⟩, ⟨"major", .string, false, some ["14", "15", "16", "17", "18", "outside", "not_a_major", "not_integer", "absent", "unread"], .value, none, none⟩, ⟨"side_major", .integer, true, none, .value, none, none⟩, ⟨"release_int", .integer, true, none, .value, none, none⟩, ⟨"snap_release_int", .integer, true, none, .value, none, none⟩, ⟨"release_held", .boolean, false, none, .value, none, none⟩, ⟨"side_major_held", .boolean, false, none, .value, none, none⟩, ⟨"snap_release_held", .boolean, false, none, .value, none, none⟩, ⟨"release_state", .string, false, some ["held", "unreadable", "absent"], .value, none, none⟩, ⟨"side_major_state", .string, false, some ["held", "unreadable", "absent"], .value, none, none⟩, ⟨"snap_release_state", .string, false, some ["held", "unreadable", "absent", "snapshot_not_read"], .value, none, none⟩, ⟨"release_pair", .string, false, some ["same", "differ", "one_held", "none_held", "snapshot_not_read"], .value, none, none⟩], none⟩,
    ⟨"pd.role", [⟨"name", .string, false, none, .identity, none, none⟩, ⟨"superuser", .boolean, true, none, .value, none, none⟩, ⟨"first_super", .boolean, true, none, .value, none, none⟩, ⟨"first_super_held", .boolean, false, none, .value, none, none⟩, ⟨"su1_major", .string, false, some ["14", "15", "16", "17", "18", "outside", "not_a_major", "not_integer", "absent", "unread"], .value, none, none⟩, ⟨"admins_declared", .string, false, some ["declared", "absent", "not_of_type", "item_over_length"], .value, none, none⟩, ⟨"apps_declared", .string, false, some ["declared", "absent", "not_of_type", "item_over_length"], .value, none, none⟩, ⟨"roles_read", .string, false, some ["complete", "unread", "row_no_name", "name_twice", "no_role"], .value, none, none⟩], none⟩,
    ⟨"pd.b67p_m7_roster", [⟨"name", .string, false, none, .identity, none, none⟩], none⟩,
    ⟨"pd.b67p_m7_role", [⟨"b67p_at", .string, false, none, .identity, none, none⟩, ⟨"b67p_len", .integer, false, none, .value, none, none⟩, ⟨"b67p_pg", .boolean, false, none, .value, none, none⟩, ⟨"b67p_major", .string, false, some ["14", "15", "16", "17", "18", "outside", "not_a_major", "not_integer", "absent", "unread"], .value, none, none⟩], none⟩,
    ⟨"pd.b67p_m7_dname", [⟨"b67p_at", .string, false, none, .identity, none, none⟩, ⟨"b67p_list", .string, false, some ["administrators", "applications"], .value, none, none⟩, ⟨"b67p_name", .string, true, none, .value, none, none⟩, ⟨"b67p_roles_read", .string, false, some ["complete", "unread", "row_no_name", "name_twice", "no_role"], .value, none, none⟩, ⟨"b67p_held", .boolean, false, none, .value, none, none⟩], none⟩,
    ⟨"pd.b67p_m7_decl", [⟨"b67p_at", .string, false, some ["declaration"], .identity, none, none⟩, ⟨"b67p_roles_read", .string, false, some ["complete", "unread", "row_no_name", "name_twice", "no_role"], .value, none, none⟩], none⟩,
    ⟨"pd.collector", [⟨"doc", .string, false, some ["collector"], .identity, none, none⟩, ⟨"tool", .string, true, none, .value, none, none⟩, ⟨"tool_sum", .string, true, none, .value, none, none⟩, ⟨"tool_state", .string, false, some ["held", "side_not_handed", "side_unread", "member_absent", "sum_not_of_form"], .value, none, none⟩], none⟩]

/-- KINDS.answers.json's kinds. -/
def answerKinds : List KindDecl :=
  [
    ⟨"pda.su1", [⟨"name", .string, true, none, .identity, none, none⟩, ⟨"area", .string, false, some ["m7"], .identity, none, none⟩, ⟨"obligation", .string, false, some ["SU-1"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "missing_method", "our_limit", "missing_premise", "vacuous", "not_observed", "no_case", "representation", "not_evaluated"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"pda.premr_part", [⟨"doc", .string, true, some ["server"], .identity, none, none⟩, ⟨"area", .string, false, some ["premises"], .identity, none, none⟩, ⟨"check", .string, false, some ["release_conflict"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "missing_method", "our_limit", "missing_premise", "vacuous", "not_observed", "no_case", "representation", "not_evaluated"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"pda.b67p_m7", [⟨"b67p_at", .string, true, none, .identity, none, none⟩, ⟨"area", .string, false, some ["m7"], .identity, none, none⟩, ⟨"check", .string, false, some ["m7_prefix", "m7_name_empty", "m7_name_long", "m7_name_public", "m7_declname", "m7_roles_twice"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "missing_method", "our_limit", "missing_premise", "vacuous", "not_observed", "no_case", "representation", "not_evaluated"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"pda.b67p_m7_k2", [⟨"b67p_at", .string, true, some ["declaration"], .identity, none, none⟩, ⟨"area", .string, false, some ["m7"], .identity, none, none⟩, ⟨"check", .string, false, some ["m7_prefix", "m7_name_empty", "m7_name_long", "m7_name_public", "m7_declname", "m7_roles_twice"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "missing_method", "our_limit", "missing_premise", "vacuous", "not_observed", "no_case", "representation", "not_evaluated"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"pda.fold_part", [⟨"for", .string, false, some ["SU-1"], .identity, none, none⟩, ⟨"part", .string, false, some ["su1", "premr", "b67p_m7", "b67p_m7_k2"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "missing_method", "our_limit", "missing_premise", "vacuous", "not_observed", "no_case", "representation", "not_evaluated"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"pda.obligation", [⟨"obligation", .string, false, some ["PRIV-1", "PRIV-2", "PRIV-3", "PRIV-4", "PRIV-5", "PRIV-6", "GRANT-OPTION-POLICY", "HBA-1", "HBA-2", "HBA-3", "HBA-4", "HBA-5", "HBA-6", "TLS-1", "TLS-2", "TLS-3", "TLS-4", "TLS-5", "REP-1", "REP-2", "REP-3", "REP-3-CONFIG", "RLS-1", "RLS-2", "RLS-3", "RLS-4", "SD-1", "SD-2", "SD-3", "SD-4", "SU-1", "SU-2", "SU-3", "SU-4", "LR-1", "LR-1-SCOPE", "LR-2", "LR-2-APPLY", "LR-3", "LR-4"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "missing_method", "our_limit", "missing_premise", "vacuous", "not_observed", "no_case", "representation", "not_evaluated"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩]

/-- The member lookups the two kinds files declare. -/
def members : List Member :=
  [
    ⟨"pd.role", ["name"], "is_admin", "pd.decl_admin", [(.operand "name", "name")], "listed", "unlisted", .at "admins_declared" "declared"⟩,
    ⟨"pd.role", ["name"], "is_app", "pd.decl_app", [(.operand "name", "name")], "listed", "unlisted", .at "apps_declared" "declared"⟩,
    ⟨"pd.b67p_m7_role", ["b67p_at"], "b67p_pinned", "pd.b67p_m7_roster", [(.operand "b67p_at", "name")], "pinned", "not_pinned", .always⟩,
    ⟨"pd.b67p_m7_dname", ["b67p_at"], "b67p_dname_role", "pd.role", [(.operand "b67p_name", "name")], "role", "not_role", .at "b67p_roles_read" "complete"⟩]

/-- Every lookup the two kinds files declare: a membership, a copy or a count. -/
def lookups : List Lookup :=
  [
    .member ⟨"pd.role", ["name"], "is_admin", "pd.decl_admin", [(.operand "name", "name")], "listed", "unlisted", .at "admins_declared" "declared"⟩,
    .member ⟨"pd.role", ["name"], "is_app", "pd.decl_app", [(.operand "name", "name")], "listed", "unlisted", .at "apps_declared" "declared"⟩,
    .member ⟨"pd.b67p_m7_role", ["b67p_at"], "b67p_pinned", "pd.b67p_m7_roster", [(.operand "b67p_at", "name")], "pinned", "not_pinned", .always⟩,
    .member ⟨"pd.b67p_m7_dname", ["b67p_at"], "b67p_dname_role", "pd.role", [(.operand "b67p_name", "name")], "role", "not_role", .at "b67p_roles_read" "complete"⟩]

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

end Assure.PgDeclaredSuperuserRules
