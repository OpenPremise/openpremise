import profiles.RuleSetLookups
import profiles.RuleSetGaps
import grammar.OpsFold

/-! A profile group's rule set of the fourteenth operator as a term in the operator model's own types: the
print of tools/profile_rules_lean.py over the group's four files RULES.json, KINDS.maker.json,
KINDS.answers.json and WORDS.json, whose sha256 `source` holds. No line of this file is written by hand, and
it holds no theorem. What the term carries of the four files and what it leaves out is the program's own
text. -/

namespace Assure.PgObservedBaselineRules

open Assure.Vocab Assure.Ops Assure.RuleSet

/-- The four files this term is the print of, each with the sha256 of its bytes. -/
def source : List (String × String) :=
  [
    ("RULES.json", "7fc5421e80c5e0b3e23d7ad77d32fdc481a40912d76991f050e99de5317cebce"),
    ("KINDS.maker.json", "405f53807b3f774775a66aaad07e58afa76a8e1b87b5558e4a6b7d67249163a0"),
    ("KINDS.answers.json", "9a2e9cb5aa98a543aee3238803f70b1d0e8c0cdf08c064be7842bf4a334066c1"),
    ("WORDS.json", "00b1b91af97b14a2b506a1749f5b3ba42f76128e635c63ff8c5b7528649c963e")]

/-- RULES.json, row 0. -/
def rule0 : EachRule where
  row :=
    { rule_id := "admission", profile := "pg-observed", schema_version := 1, phase := .parseBinding, priority := 0,
      source_order := 0, input_kind := ["po.raw_file"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 16, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.admission_part", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["po.raw_file", "po.raw_file"]
  relation := "po.raw_file"
  order := .source
  keys := [⟨⟨"file"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"file"⟩, "catalog_snapshot", [], none⟩, ⟨.literal, ⟨"state"⟩, "object", [], none⟩], .selection, some "no_case"⟩,
    ⟨2, [⟨.literal, ⟨"file"⟩, "catalog_snapshot", [], none⟩], .selection, some "representation"⟩,
    ⟨3, [], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "all"⟩, ⟨⟨"check"⟩, none, some "admission"⟩]⟩
  expects := []
  cap := 16

/-- RULES.json, row 1. -/
def rule1 : EachRule where
  row :=
    { rule_id := "sd4p_schemas", profile := "pg-observed", schema_version := 1, phase := .parseBinding, priority := 0,
      source_order := 1, input_kind := ["po.sd4_doc"], bindings := ["over"], selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.sd4_part_doc", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["po.sd4_doc", "po.sd4_doc"]
  relation := "po.sd4_doc"
  order := .source
  keys := [⟨⟨"doc"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.member, ⟨"schemas_word"⟩, "", ["views_unknown", "view_unreadable"], none⟩], .selection, some "not_observed"⟩,
    ⟨2, [], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "m6"⟩, ⟨⟨"check"⟩, none, some "schemas_word"⟩]⟩
  expects := []
  cap := 4

/-- RULES.json, row 2. -/
def rule2 : EachRule where
  row :=
    { rule_id := "sd4p_pubacl", profile := "pg-observed", schema_version := 1, phase := .parseBinding, priority := 0,
      source_order := 2, input_kind := ["po.sd4_doc"], bindings := ["over"], selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.sd4_part_doc", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["po.sd4_doc", "po.sd4_doc"]
  relation := "po.sd4_doc"
  order := .source
  keys := [⟨⟨"doc"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.member, ⟨"schemas_read"⟩, "", ["unread", "row_unreadable", "name_twice", "no_row", "no_catalog_row"], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"pubacl_state"⟩, "schemas_not_read", [], none⟩], .selection, some "representation"⟩,
    ⟨3, [⟨.member, ⟨"pubacl_state"⟩, "", ["unreadable", "twice", "absent"], none⟩], .selection, some "representation"⟩,
    ⟨4, [⟨.literal, ⟨"pubacl_state"⟩, "null", [], none⟩], .selection, some "holds"⟩,
    ⟨5, [⟨.literal, ⟨"pubacl_state"⟩, "empty", [], none⟩], .selection, some "holds"⟩,
    ⟨6, [⟨.literal, ⟨"pubacl_state"⟩, "no_schema", [], none⟩], .selection, some "vacuous"⟩,
    ⟨7, [⟨.literal, ⟨"schemas_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"pubacl_state"⟩, "listed", [], none⟩], .selection, some "no_case"⟩,
    ⟨8, [], .selection, some "not_observed"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "m6"⟩, ⟨⟨"check"⟩, none, some "pubacl"⟩]⟩
  expects := []
  cap := 4

/-- RULES.json, row 3. -/
def rule3 : EachRule where
  row :=
    { rule_id := "sd4", profile := "pg-observed", schema_version := 1, phase := .parseBinding, priority := 0,
      source_order := 3, input_kind := ["po.schema_acl_item"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.sd4", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["po.schema_acl_item", "po.schema_acl_item"]
  relation := "po.schema_acl_item"
  order := .source
  keys := [⟨⟨"schema"⟩, .string⟩, ⟨⟨"index"⟩, .int⟩]
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"schema"⟩, "public", [], none⟩, ⟨.literal, ⟨"to_all"⟩, "true", [], none⟩, ⟨.literal, ⟨"create"⟩, "true", [], none⟩], .selection, some "deviates"⟩,
    ⟨2, [⟨.literal, ⟨"schema"⟩, "public", [], none⟩, ⟨.member, ⟨"schemas_word"⟩, "", ["views_unknown", "view_unreadable"], none⟩], .selection, some "not_observed"⟩,
    ⟨3, [⟨.literal, ⟨"schema"⟩, "public", [], none⟩], .selection, some "holds"⟩,
    ⟨4, [], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "m6"⟩, ⟨⟨"obligation"⟩, none, some "SD-4-OB"⟩]⟩
  expects := []
  cap := 4096

/-- RULES.json, row 4. -/
def rule4 : EachRule where
  row :=
    { rule_id := "cve_major", profile := "pg-observed", schema_version := 1, phase := .parseBinding, priority := 0,
      source_order := 4, input_kind := ["po.major_doc"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.cve_major_part", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["po.major_doc", "po.major_doc"]
  relation := "po.major_doc"
  order := .source
  keys := [⟨⟨"doc"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"major_word"⟩, "observed", [], none⟩], .selection, some "no_case"⟩,
    ⟨2, [⟨.literal, ⟨"major_word"⟩, "out_of_range", [], none⟩], .selection, some "no_case"⟩,
    ⟨3, [⟨.literal, ⟨"major_word"⟩, "disagreeing", [], none⟩], .selection, some "representation"⟩,
    ⟨4, [], .selection, some "not_observed"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "cve"⟩, ⟨⟨"check"⟩, none, some "major"⟩]⟩
  expects := []
  cap := 4

/-- RULES.json, row 5. -/
def rule5 : EachRule where
  row :=
    { rule_id := "cve_2018_1058", profile := "pg-observed", schema_version := 1, phase := .parseBinding,
      priority := 0, source_order := 5, input_kind := ["po.release_num"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.cve_2018_1058", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["po.release_num", "po.release_num"]
  relation := "po.release_num"
  order := .source
  keys := [⟨⟨"doc"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.member, ⟨"num_form"⟩, "", ["not_digits", "not_text", "not_sent", "side_file_not_read"], none⟩], .selection, some "not_observed"⟩,
    ⟨2, [⟨.cmp, ⟨"num"⟩, "190000", [], some .ge⟩], .selection, some "missing_baseline"⟩,
    ⟨3, [⟨.cmp, ⟨"num"⟩, "180000", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨4, [⟨.cmp, ⟨"num"⟩, "170000", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨5, [⟨.cmp, ⟨"num"⟩, "160000", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨6, [⟨.cmp, ⟨"num"⟩, "150000", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨7, [⟨.cmp, ⟨"num"⟩, "140000", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨8, [], .selection, some "missing_baseline"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "cve"⟩, ⟨⟨"obligation"⟩, none, some "CVE-2018-1058"⟩]⟩
  expects := []
  cap := 4

/-- RULES.json, row 6. -/
def rule6 : EachRule where
  row :=
    { rule_id := "cve_2024_7348", profile := "pg-observed", schema_version := 1, phase := .parseBinding,
      priority := 0, source_order := 6, input_kind := ["po.release_num"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.cve_2024_7348", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["po.release_num", "po.release_num"]
  relation := "po.release_num"
  order := .source
  keys := [⟨⟨"doc"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.member, ⟨"num_form"⟩, "", ["not_digits", "not_text", "not_sent", "side_file_not_read"], none⟩], .selection, some "not_observed"⟩,
    ⟨2, [⟨.cmp, ⟨"num"⟩, "190000", [], some .ge⟩], .selection, some "missing_baseline"⟩,
    ⟨3, [⟨.cmp, ⟨"num"⟩, "180000", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨4, [⟨.cmp, ⟨"num"⟩, "170000", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨5, [⟨.cmp, ⟨"num"⟩, "160004", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨6, [⟨.cmp, ⟨"num"⟩, "160000", [], some .ge⟩], .selection, some "missing_method"⟩,
    ⟨7, [⟨.cmp, ⟨"num"⟩, "150008", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨8, [⟨.cmp, ⟨"num"⟩, "150000", [], some .ge⟩], .selection, some "missing_method"⟩,
    ⟨9, [⟨.cmp, ⟨"num"⟩, "140013", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.cmp, ⟨"num"⟩, "140000", [], some .ge⟩], .selection, some "missing_method"⟩,
    ⟨11, [], .selection, some "missing_baseline"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "cve"⟩, ⟨⟨"obligation"⟩, none, some "CVE-2024-7348"⟩]⟩
  expects := []
  cap := 4

/-- RULES.json, row 7. -/
def rule7 : EachRule where
  row :=
    { rule_id := "cve_2023_2454", profile := "pg-observed", schema_version := 1, phase := .parseBinding,
      priority := 0, source_order := 7, input_kind := ["po.release_num"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.cve_2023_2454", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["po.release_num", "po.release_num"]
  relation := "po.release_num"
  order := .source
  keys := [⟨⟨"doc"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.member, ⟨"num_form"⟩, "", ["not_digits", "not_text", "not_sent", "side_file_not_read"], none⟩], .selection, some "not_observed"⟩,
    ⟨2, [⟨.cmp, ⟨"num"⟩, "190000", [], some .ge⟩], .selection, some "missing_baseline"⟩,
    ⟨3, [⟨.cmp, ⟨"num"⟩, "180000", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨4, [⟨.cmp, ⟨"num"⟩, "170000", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨5, [⟨.cmp, ⟨"num"⟩, "160000", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨6, [⟨.cmp, ⟨"num"⟩, "150003", [], some .ge⟩], .selection, some "missing_baseline"⟩,
    ⟨7, [⟨.cmp, ⟨"num"⟩, "150000", [], some .ge⟩], .selection, some "missing_method"⟩,
    ⟨8, [⟨.cmp, ⟨"num"⟩, "140008", [], some .ge⟩], .selection, some "missing_baseline"⟩,
    ⟨9, [⟨.cmp, ⟨"num"⟩, "140000", [], some .ge⟩], .selection, some "missing_method"⟩,
    ⟨10, [], .selection, some "missing_baseline"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "cve"⟩, ⟨⟨"obligation"⟩, none, some "CVE-2023-2454"⟩]⟩
  expects := []
  cap := 4

/-- RULES.json, row 8. -/
def rule8 : EachRule where
  row :=
    { rule_id := "cve_2023_39418", profile := "pg-observed", schema_version := 1, phase := .parseBinding,
      priority := 0, source_order := 8, input_kind := ["po.release_num"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.cve_2023_39418", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["po.release_num", "po.release_num"]
  relation := "po.release_num"
  order := .source
  keys := [⟨⟨"doc"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.member, ⟨"num_form"⟩, "", ["not_digits", "not_text", "not_sent", "side_file_not_read"], none⟩], .selection, some "not_observed"⟩,
    ⟨2, [⟨.cmp, ⟨"num"⟩, "190000", [], some .ge⟩], .selection, some "missing_baseline"⟩,
    ⟨3, [⟨.cmp, ⟨"num"⟩, "180000", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨4, [⟨.cmp, ⟨"num"⟩, "170000", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨5, [⟨.cmp, ⟨"num"⟩, "160000", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨6, [⟨.cmp, ⟨"num"⟩, "150004", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨7, [⟨.cmp, ⟨"num"⟩, "150000", [], some .ge⟩], .selection, some "missing_method"⟩,
    ⟨8, [⟨.cmp, ⟨"num"⟩, "140000", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨9, [], .selection, some "missing_baseline"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "cve"⟩, ⟨⟨"obligation"⟩, none, some "CVE-2023-39418"⟩]⟩
  expects := []
  cap := 4

/-- RULES.json, row 9. -/
def rule9 : EachRule where
  row :=
    { rule_id := "cve_2023_5870", profile := "pg-observed", schema_version := 1, phase := .parseBinding,
      priority := 0, source_order := 9, input_kind := ["po.release_num"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.cve_2023_5870", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["po.release_num", "po.release_num"]
  relation := "po.release_num"
  order := .source
  keys := [⟨⟨"doc"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.member, ⟨"num_form"⟩, "", ["not_digits", "not_text", "not_sent", "side_file_not_read"], none⟩], .selection, some "not_observed"⟩,
    ⟨2, [⟨.cmp, ⟨"num"⟩, "190000", [], some .ge⟩], .selection, some "missing_baseline"⟩,
    ⟨3, [⟨.cmp, ⟨"num"⟩, "180000", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨4, [⟨.cmp, ⟨"num"⟩, "170000", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨5, [⟨.cmp, ⟨"num"⟩, "160001", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨6, [⟨.cmp, ⟨"num"⟩, "160000", [], some .ge⟩], .selection, some "missing_method"⟩,
    ⟨7, [⟨.cmp, ⟨"num"⟩, "150005", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨8, [⟨.cmp, ⟨"num"⟩, "150000", [], some .ge⟩], .selection, some "missing_method"⟩,
    ⟨9, [⟨.cmp, ⟨"num"⟩, "140010", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.cmp, ⟨"num"⟩, "140000", [], some .ge⟩], .selection, some "missing_method"⟩,
    ⟨11, [], .selection, some "missing_baseline"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "cve"⟩, ⟨⟨"obligation"⟩, none, some "CVE-2023-5870"⟩]⟩
  expects := []
  cap := 4

/-- RULES.json, row 10. -/
def rule10 : EachRule where
  row :=
    { rule_id := "cve_2024_0985", profile := "pg-observed", schema_version := 1, phase := .parseBinding,
      priority := 0, source_order := 10, input_kind := ["po.release_num"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.cve_2024_0985", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["po.release_num", "po.release_num"]
  relation := "po.release_num"
  order := .source
  keys := [⟨⟨"doc"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.member, ⟨"num_form"⟩, "", ["not_digits", "not_text", "not_sent", "side_file_not_read"], none⟩], .selection, some "not_observed"⟩,
    ⟨2, [⟨.cmp, ⟨"num"⟩, "190000", [], some .ge⟩], .selection, some "missing_baseline"⟩,
    ⟨3, [⟨.cmp, ⟨"num"⟩, "180000", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨4, [⟨.cmp, ⟨"num"⟩, "170000", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨5, [⟨.cmp, ⟨"num"⟩, "160002", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨6, [⟨.cmp, ⟨"num"⟩, "160000", [], some .ge⟩], .selection, some "missing_method"⟩,
    ⟨7, [⟨.cmp, ⟨"num"⟩, "150006", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨8, [⟨.cmp, ⟨"num"⟩, "150000", [], some .ge⟩], .selection, some "missing_method"⟩,
    ⟨9, [⟨.cmp, ⟨"num"⟩, "140011", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.cmp, ⟨"num"⟩, "140000", [], some .ge⟩], .selection, some "missing_method"⟩,
    ⟨11, [], .selection, some "missing_baseline"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "cve"⟩, ⟨⟨"obligation"⟩, none, some "CVE-2024-0985"⟩]⟩
  expects := []
  cap := 4

/-- RULES.json, row 11. -/
def rule11 : EachRule where
  row :=
    { rule_id := "cve_2024_10976", profile := "pg-observed", schema_version := 1, phase := .parseBinding,
      priority := 0, source_order := 11, input_kind := ["po.release_num"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.cve_2024_10976", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["po.release_num", "po.release_num"]
  relation := "po.release_num"
  order := .source
  keys := [⟨⟨"doc"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.member, ⟨"num_form"⟩, "", ["not_digits", "not_text", "not_sent", "side_file_not_read"], none⟩], .selection, some "not_observed"⟩,
    ⟨2, [⟨.cmp, ⟨"num"⟩, "190000", [], some .ge⟩], .selection, some "missing_baseline"⟩,
    ⟨3, [⟨.cmp, ⟨"num"⟩, "180000", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨4, [⟨.cmp, ⟨"num"⟩, "170001", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨5, [⟨.cmp, ⟨"num"⟩, "170000", [], some .ge⟩], .selection, some "missing_method"⟩,
    ⟨6, [⟨.cmp, ⟨"num"⟩, "160005", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨7, [⟨.cmp, ⟨"num"⟩, "160000", [], some .ge⟩], .selection, some "missing_method"⟩,
    ⟨8, [⟨.cmp, ⟨"num"⟩, "150009", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨9, [⟨.cmp, ⟨"num"⟩, "150000", [], some .ge⟩], .selection, some "missing_method"⟩,
    ⟨10, [⟨.cmp, ⟨"num"⟩, "140014", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨11, [⟨.cmp, ⟨"num"⟩, "140000", [], some .ge⟩], .selection, some "missing_method"⟩,
    ⟨12, [], .selection, some "missing_baseline"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "cve"⟩, ⟨⟨"obligation"⟩, none, some "CVE-2024-10976"⟩]⟩
  expects := []
  cap := 4

/-- RULES.json, row 12. -/
def rule12 : EachRule where
  row :=
    { rule_id := "cve_2025_8713", profile := "pg-observed", schema_version := 1, phase := .parseBinding,
      priority := 0, source_order := 12, input_kind := ["po.release_num"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.cve_2025_8713", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["po.release_num", "po.release_num"]
  relation := "po.release_num"
  order := .source
  keys := [⟨⟨"doc"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.member, ⟨"num_form"⟩, "", ["not_digits", "not_text", "not_sent", "side_file_not_read"], none⟩], .selection, some "not_observed"⟩,
    ⟨2, [⟨.cmp, ⟨"num"⟩, "190000", [], some .ge⟩], .selection, some "missing_baseline"⟩,
    ⟨3, [⟨.cmp, ⟨"num"⟩, "180000", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨4, [⟨.cmp, ⟨"num"⟩, "170006", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨5, [⟨.cmp, ⟨"num"⟩, "170000", [], some .ge⟩], .selection, some "missing_method"⟩,
    ⟨6, [⟨.cmp, ⟨"num"⟩, "160010", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨7, [⟨.cmp, ⟨"num"⟩, "160000", [], some .ge⟩], .selection, some "missing_method"⟩,
    ⟨8, [⟨.cmp, ⟨"num"⟩, "150014", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨9, [⟨.cmp, ⟨"num"⟩, "150000", [], some .ge⟩], .selection, some "missing_method"⟩,
    ⟨10, [⟨.cmp, ⟨"num"⟩, "140019", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨11, [⟨.cmp, ⟨"num"⟩, "140000", [], some .ge⟩], .selection, some "missing_method"⟩,
    ⟨12, [], .selection, some "missing_baseline"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "cve"⟩, ⟨⟨"obligation"⟩, none, some "CVE-2025-8713"⟩]⟩
  expects := []
  cap := 4

/-- RULES.json, row 13. -/
def rule13 : EachRule where
  row :=
    { rule_id := "cve_2026_14666", profile := "pg-observed", schema_version := 1, phase := .parseBinding,
      priority := 0, source_order := 13, input_kind := ["po.release_num"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.cve_2026_14666", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["po.release_num", "po.release_num"]
  relation := "po.release_num"
  order := .source
  keys := [⟨⟨"doc"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.member, ⟨"num_form"⟩, "", ["not_digits", "not_text", "not_sent", "side_file_not_read"], none⟩], .selection, some "not_observed"⟩,
    ⟨2, [⟨.cmp, ⟨"num"⟩, "190000", [], some .ge⟩], .selection, some "missing_baseline"⟩,
    ⟨3, [⟨.cmp, ⟨"num"⟩, "180006", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨4, [⟨.cmp, ⟨"num"⟩, "180000", [], some .ge⟩], .selection, some "missing_method"⟩,
    ⟨5, [⟨.cmp, ⟨"num"⟩, "170011", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨6, [⟨.cmp, ⟨"num"⟩, "170000", [], some .ge⟩], .selection, some "missing_method"⟩,
    ⟨7, [⟨.cmp, ⟨"num"⟩, "160015", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨8, [⟨.cmp, ⟨"num"⟩, "160000", [], some .ge⟩], .selection, some "missing_method"⟩,
    ⟨9, [⟨.cmp, ⟨"num"⟩, "150019", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.cmp, ⟨"num"⟩, "150000", [], some .ge⟩], .selection, some "missing_method"⟩,
    ⟨11, [⟨.cmp, ⟨"num"⟩, "140024", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨12, [⟨.cmp, ⟨"num"⟩, "140000", [], some .ge⟩], .selection, some "missing_method"⟩,
    ⟨13, [], .selection, some "missing_baseline"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "cve"⟩, ⟨⟨"obligation"⟩, none, some "CVE-2026-14666"⟩]⟩
  expects := []
  cap := 4

/-- RULES.json, row 14. -/
def rule14 : EachRule where
  row :=
    { rule_id := "cve_2026_14672", profile := "pg-observed", schema_version := 1, phase := .parseBinding,
      priority := 0, source_order := 14, input_kind := ["po.release_num"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.cve_2026_14672", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["po.release_num", "po.release_num"]
  relation := "po.release_num"
  order := .source
  keys := [⟨⟨"doc"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.member, ⟨"num_form"⟩, "", ["not_digits", "not_text", "not_sent", "side_file_not_read"], none⟩], .selection, some "not_observed"⟩,
    ⟨2, [⟨.cmp, ⟨"num"⟩, "190000", [], some .ge⟩], .selection, some "missing_baseline"⟩,
    ⟨3, [⟨.cmp, ⟨"num"⟩, "180006", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨4, [⟨.cmp, ⟨"num"⟩, "180000", [], some .ge⟩], .selection, some "missing_method"⟩,
    ⟨5, [⟨.cmp, ⟨"num"⟩, "170011", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨6, [⟨.cmp, ⟨"num"⟩, "170000", [], some .ge⟩], .selection, some "missing_method"⟩,
    ⟨7, [⟨.cmp, ⟨"num"⟩, "160015", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨8, [⟨.cmp, ⟨"num"⟩, "160000", [], some .ge⟩], .selection, some "missing_method"⟩,
    ⟨9, [⟨.cmp, ⟨"num"⟩, "150019", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.cmp, ⟨"num"⟩, "150000", [], some .ge⟩], .selection, some "missing_method"⟩,
    ⟨11, [⟨.cmp, ⟨"num"⟩, "140024", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨12, [⟨.cmp, ⟨"num"⟩, "140000", [], some .ge⟩], .selection, some "missing_method"⟩,
    ⟨13, [], .selection, some "missing_baseline"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "cve"⟩, ⟨⟨"obligation"⟩, none, some "CVE-2026-14672"⟩]⟩
  expects := []
  cap := 4

/-- RULES.json, row 15. -/
def rule15 : EachRule where
  row :=
    { rule_id := "cve_2026_14673", profile := "pg-observed", schema_version := 1, phase := .parseBinding,
      priority := 0, source_order := 15, input_kind := ["po.release_num"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.cve_2026_14673", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["po.release_num", "po.release_num"]
  relation := "po.release_num"
  order := .source
  keys := [⟨⟨"doc"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.member, ⟨"num_form"⟩, "", ["not_digits", "not_text", "not_sent", "side_file_not_read"], none⟩], .selection, some "not_observed"⟩,
    ⟨2, [⟨.cmp, ⟨"num"⟩, "190000", [], some .ge⟩], .selection, some "missing_baseline"⟩,
    ⟨3, [⟨.cmp, ⟨"num"⟩, "180006", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨4, [⟨.cmp, ⟨"num"⟩, "180000", [], some .ge⟩], .selection, some "missing_method"⟩,
    ⟨5, [⟨.cmp, ⟨"num"⟩, "170000", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨6, [⟨.cmp, ⟨"num"⟩, "160015", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨7, [⟨.cmp, ⟨"num"⟩, "160000", [], some .ge⟩], .selection, some "missing_method"⟩,
    ⟨8, [⟨.cmp, ⟨"num"⟩, "150019", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨9, [⟨.cmp, ⟨"num"⟩, "150000", [], some .ge⟩], .selection, some "missing_method"⟩,
    ⟨10, [⟨.cmp, ⟨"num"⟩, "140024", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨11, [⟨.cmp, ⟨"num"⟩, "140000", [], some .ge⟩], .selection, some "missing_method"⟩,
    ⟨12, [], .selection, some "missing_baseline"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "cve"⟩, ⟨⟨"obligation"⟩, none, some "CVE-2026-14673"⟩]⟩
  expects := []
  cap := 4

/-- RULES.json, row 16. -/
def rule16 : EachRule where
  row :=
    { rule_id := "cve_2026_14681", profile := "pg-observed", schema_version := 1, phase := .parseBinding,
      priority := 0, source_order := 16, input_kind := ["po.release_num"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.cve_2026_14681", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["po.release_num", "po.release_num"]
  relation := "po.release_num"
  order := .source
  keys := [⟨⟨"doc"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.member, ⟨"num_form"⟩, "", ["not_digits", "not_text", "not_sent", "side_file_not_read"], none⟩], .selection, some "not_observed"⟩,
    ⟨2, [⟨.cmp, ⟨"num"⟩, "190000", [], some .ge⟩], .selection, some "missing_baseline"⟩,
    ⟨3, [⟨.cmp, ⟨"num"⟩, "180006", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨4, [⟨.cmp, ⟨"num"⟩, "180000", [], some .ge⟩], .selection, some "missing_method"⟩,
    ⟨5, [⟨.cmp, ⟨"num"⟩, "170011", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨6, [⟨.cmp, ⟨"num"⟩, "170000", [], some .ge⟩], .selection, some "missing_method"⟩,
    ⟨7, [⟨.cmp, ⟨"num"⟩, "160000", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨8, [⟨.cmp, ⟨"num"⟩, "150000", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨9, [⟨.cmp, ⟨"num"⟩, "140000", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨10, [], .selection, some "missing_baseline"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "cve"⟩, ⟨⟨"obligation"⟩, none, some "CVE-2026-14681"⟩]⟩
  expects := []
  cap := 4

/-- RULES.json, row 17. -/
def rule17 : EachRule where
  row :=
    { rule_id := "cve_2026_6471", profile := "pg-observed", schema_version := 1, phase := .parseBinding,
      priority := 0, source_order := 17, input_kind := ["po.release_num"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.cve_2026_6471", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["po.release_num", "po.release_num"]
  relation := "po.release_num"
  order := .source
  keys := [⟨⟨"doc"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.member, ⟨"num_form"⟩, "", ["not_digits", "not_text", "not_sent", "side_file_not_read"], none⟩], .selection, some "not_observed"⟩,
    ⟨2, [⟨.cmp, ⟨"num"⟩, "190000", [], some .ge⟩], .selection, some "missing_baseline"⟩,
    ⟨3, [⟨.cmp, ⟨"num"⟩, "180006", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨4, [⟨.cmp, ⟨"num"⟩, "180000", [], some .ge⟩], .selection, some "missing_method"⟩,
    ⟨5, [⟨.cmp, ⟨"num"⟩, "170011", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨6, [⟨.cmp, ⟨"num"⟩, "170000", [], some .ge⟩], .selection, some "missing_method"⟩,
    ⟨7, [⟨.cmp, ⟨"num"⟩, "160015", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨8, [⟨.cmp, ⟨"num"⟩, "160000", [], some .ge⟩], .selection, some "missing_method"⟩,
    ⟨9, [⟨.cmp, ⟨"num"⟩, "150019", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.cmp, ⟨"num"⟩, "150000", [], some .ge⟩], .selection, some "missing_method"⟩,
    ⟨11, [⟨.cmp, ⟨"num"⟩, "140024", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨12, [⟨.cmp, ⟨"num"⟩, "140000", [], some .ge⟩], .selection, some "missing_method"⟩,
    ⟨13, [], .selection, some "missing_baseline"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "cve"⟩, ⟨⟨"obligation"⟩, none, some "CVE-2026-6471"⟩]⟩
  expects := []
  cap := 4

/-- RULES.json, row 18. -/
def rule18 : EachRule where
  row :=
    { rule_id := "cve_2026_14676", profile := "pg-observed", schema_version := 1, phase := .parseBinding,
      priority := 0, source_order := 18, input_kind := ["po.release_num"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.cve_2026_14676", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["po.release_num", "po.release_num"]
  relation := "po.release_num"
  order := .source
  keys := [⟨⟨"doc"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.member, ⟨"num_form"⟩, "", ["not_digits", "not_text", "not_sent", "side_file_not_read"], none⟩], .selection, some "not_observed"⟩,
    ⟨2, [⟨.cmp, ⟨"num"⟩, "190000", [], some .ge⟩], .selection, some "missing_baseline"⟩,
    ⟨3, [⟨.cmp, ⟨"num"⟩, "180006", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨4, [⟨.cmp, ⟨"num"⟩, "180000", [], some .ge⟩], .selection, some "missing_method"⟩,
    ⟨5, [⟨.cmp, ⟨"num"⟩, "170000", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨6, [⟨.cmp, ⟨"num"⟩, "160000", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨7, [⟨.cmp, ⟨"num"⟩, "150000", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨8, [⟨.cmp, ⟨"num"⟩, "140000", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨9, [], .selection, some "missing_baseline"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "cve"⟩, ⟨⟨"obligation"⟩, none, some "CVE-2026-14676"⟩]⟩
  expects := []
  cap := 4

/-- RULES.json, row 19. -/
def rule19 : EachRule where
  row :=
    { rule_id := "cve_2021_23214", profile := "pg-observed", schema_version := 1, phase := .parseBinding,
      priority := 0, source_order := 19, input_kind := ["po.release_num"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.cve_2021_23214", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["po.release_num", "po.release_num"]
  relation := "po.release_num"
  order := .source
  keys := [⟨⟨"doc"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.member, ⟨"num_form"⟩, "", ["not_digits", "not_text", "not_sent", "side_file_not_read"], none⟩], .selection, some "not_observed"⟩,
    ⟨2, [⟨.cmp, ⟨"num"⟩, "190000", [], some .ge⟩], .selection, some "missing_baseline"⟩,
    ⟨3, [⟨.cmp, ⟨"num"⟩, "180000", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨4, [⟨.cmp, ⟨"num"⟩, "170000", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨5, [⟨.cmp, ⟨"num"⟩, "160000", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨6, [⟨.cmp, ⟨"num"⟩, "150000", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨7, [⟨.cmp, ⟨"num"⟩, "140001", [], some .ge⟩], .selection, some "missing_baseline"⟩,
    ⟨8, [⟨.cmp, ⟨"num"⟩, "140000", [], some .ge⟩], .selection, some "missing_method"⟩,
    ⟨9, [], .selection, some "missing_baseline"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "cve"⟩, ⟨⟨"obligation"⟩, none, some "CVE-2021-23214"⟩]⟩
  expects := []
  cap := 4

/-- RULES.json, row 20. -/
def rule20 : EachRule where
  row :=
    { rule_id := "cve_2026_2006", profile := "pg-observed", schema_version := 1, phase := .parseBinding,
      priority := 0, source_order := 20, input_kind := ["po.release_num"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.cve_2026_2006", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["po.release_num", "po.release_num"]
  relation := "po.release_num"
  order := .source
  keys := [⟨⟨"doc"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.member, ⟨"num_form"⟩, "", ["not_digits", "not_text", "not_sent", "side_file_not_read"], none⟩], .selection, some "not_observed"⟩,
    ⟨2, [⟨.cmp, ⟨"num"⟩, "190000", [], some .ge⟩], .selection, some "missing_baseline"⟩,
    ⟨3, [⟨.cmp, ⟨"num"⟩, "180002", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨4, [⟨.cmp, ⟨"num"⟩, "180000", [], some .ge⟩, ⟨.literal, ⟨"pre_2026_2006"⟩, "present", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.cmp, ⟨"num"⟩, "180000", [], some .ge⟩, ⟨.literal, ⟨"pre_2026_2006"⟩, "absent", [], none⟩], .selection, some "holds"⟩,
    ⟨6, [⟨.cmp, ⟨"num"⟩, "180000", [], some .ge⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.cmp, ⟨"num"⟩, "170008", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨8, [⟨.cmp, ⟨"num"⟩, "170000", [], some .ge⟩, ⟨.literal, ⟨"pre_2026_2006"⟩, "present", [], none⟩], .selection, some "fails"⟩,
    ⟨9, [⟨.cmp, ⟨"num"⟩, "170000", [], some .ge⟩, ⟨.literal, ⟨"pre_2026_2006"⟩, "absent", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.cmp, ⟨"num"⟩, "170000", [], some .ge⟩], .selection, some "not_observed"⟩,
    ⟨11, [⟨.cmp, ⟨"num"⟩, "160012", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨12, [⟨.cmp, ⟨"num"⟩, "160000", [], some .ge⟩, ⟨.literal, ⟨"pre_2026_2006"⟩, "present", [], none⟩], .selection, some "fails"⟩,
    ⟨13, [⟨.cmp, ⟨"num"⟩, "160000", [], some .ge⟩, ⟨.literal, ⟨"pre_2026_2006"⟩, "absent", [], none⟩], .selection, some "holds"⟩,
    ⟨14, [⟨.cmp, ⟨"num"⟩, "160000", [], some .ge⟩], .selection, some "not_observed"⟩,
    ⟨15, [⟨.cmp, ⟨"num"⟩, "150016", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨16, [⟨.cmp, ⟨"num"⟩, "150000", [], some .ge⟩, ⟨.literal, ⟨"pre_2026_2006"⟩, "present", [], none⟩], .selection, some "fails"⟩,
    ⟨17, [⟨.cmp, ⟨"num"⟩, "150000", [], some .ge⟩, ⟨.literal, ⟨"pre_2026_2006"⟩, "absent", [], none⟩], .selection, some "holds"⟩,
    ⟨18, [⟨.cmp, ⟨"num"⟩, "150000", [], some .ge⟩], .selection, some "not_observed"⟩,
    ⟨19, [⟨.cmp, ⟨"num"⟩, "140021", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨20, [⟨.cmp, ⟨"num"⟩, "140000", [], some .ge⟩, ⟨.literal, ⟨"pre_2026_2006"⟩, "present", [], none⟩], .selection, some "fails"⟩,
    ⟨21, [⟨.cmp, ⟨"num"⟩, "140000", [], some .ge⟩, ⟨.literal, ⟨"pre_2026_2006"⟩, "absent", [], none⟩], .selection, some "holds"⟩,
    ⟨22, [⟨.cmp, ⟨"num"⟩, "140000", [], some .ge⟩], .selection, some "not_observed"⟩,
    ⟨23, [], .selection, some "missing_baseline"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "cve"⟩, ⟨⟨"obligation"⟩, none, some "CVE-2026-2006"⟩]⟩
  expects := []
  cap := 4

/-- RULES.json, row 21. -/
def rule21 : EachRule where
  row :=
    { rule_id := "cve_2026_2003", profile := "pg-observed", schema_version := 1, phase := .parseBinding,
      priority := 0, source_order := 21, input_kind := ["po.release_num"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.cve_2026_2003", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["po.release_num", "po.release_num"]
  relation := "po.release_num"
  order := .source
  keys := [⟨⟨"doc"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.member, ⟨"num_form"⟩, "", ["not_digits", "not_text", "not_sent", "side_file_not_read"], none⟩], .selection, some "not_observed"⟩,
    ⟨2, [⟨.cmp, ⟨"num"⟩, "190000", [], some .ge⟩], .selection, some "missing_baseline"⟩,
    ⟨3, [⟨.cmp, ⟨"num"⟩, "180002", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨4, [⟨.cmp, ⟨"num"⟩, "180000", [], some .ge⟩, ⟨.literal, ⟨"pre_2026_2003"⟩, "present", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.cmp, ⟨"num"⟩, "180000", [], some .ge⟩, ⟨.literal, ⟨"pre_2026_2003"⟩, "absent", [], none⟩], .selection, some "holds"⟩,
    ⟨6, [⟨.cmp, ⟨"num"⟩, "180000", [], some .ge⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.cmp, ⟨"num"⟩, "170008", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨8, [⟨.cmp, ⟨"num"⟩, "170000", [], some .ge⟩, ⟨.literal, ⟨"pre_2026_2003"⟩, "present", [], none⟩], .selection, some "fails"⟩,
    ⟨9, [⟨.cmp, ⟨"num"⟩, "170000", [], some .ge⟩, ⟨.literal, ⟨"pre_2026_2003"⟩, "absent", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.cmp, ⟨"num"⟩, "170000", [], some .ge⟩], .selection, some "not_observed"⟩,
    ⟨11, [⟨.cmp, ⟨"num"⟩, "160012", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨12, [⟨.cmp, ⟨"num"⟩, "160000", [], some .ge⟩, ⟨.literal, ⟨"pre_2026_2003"⟩, "present", [], none⟩], .selection, some "fails"⟩,
    ⟨13, [⟨.cmp, ⟨"num"⟩, "160000", [], some .ge⟩, ⟨.literal, ⟨"pre_2026_2003"⟩, "absent", [], none⟩], .selection, some "holds"⟩,
    ⟨14, [⟨.cmp, ⟨"num"⟩, "160000", [], some .ge⟩], .selection, some "not_observed"⟩,
    ⟨15, [⟨.cmp, ⟨"num"⟩, "150016", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨16, [⟨.cmp, ⟨"num"⟩, "150000", [], some .ge⟩, ⟨.literal, ⟨"pre_2026_2003"⟩, "present", [], none⟩], .selection, some "fails"⟩,
    ⟨17, [⟨.cmp, ⟨"num"⟩, "150000", [], some .ge⟩, ⟨.literal, ⟨"pre_2026_2003"⟩, "absent", [], none⟩], .selection, some "holds"⟩,
    ⟨18, [⟨.cmp, ⟨"num"⟩, "150000", [], some .ge⟩], .selection, some "not_observed"⟩,
    ⟨19, [⟨.cmp, ⟨"num"⟩, "140021", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨20, [⟨.cmp, ⟨"num"⟩, "140000", [], some .ge⟩, ⟨.literal, ⟨"pre_2026_2003"⟩, "present", [], none⟩], .selection, some "fails"⟩,
    ⟨21, [⟨.cmp, ⟨"num"⟩, "140000", [], some .ge⟩, ⟨.literal, ⟨"pre_2026_2003"⟩, "absent", [], none⟩], .selection, some "holds"⟩,
    ⟨22, [⟨.cmp, ⟨"num"⟩, "140000", [], some .ge⟩], .selection, some "not_observed"⟩,
    ⟨23, [], .selection, some "missing_baseline"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "cve"⟩, ⟨⟨"obligation"⟩, none, some "CVE-2026-2003"⟩]⟩
  expects := []
  cap := 4

/-- RULES.json, row 22. -/
def rule22 : EachRule where
  row :=
    { rule_id := "cve_2025_4207", profile := "pg-observed", schema_version := 1, phase := .parseBinding,
      priority := 0, source_order := 22, input_kind := ["po.release_num"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.cve_2025_4207", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["po.release_num", "po.release_num"]
  relation := "po.release_num"
  order := .source
  keys := [⟨⟨"doc"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.member, ⟨"num_form"⟩, "", ["not_digits", "not_text", "not_sent", "side_file_not_read"], none⟩], .selection, some "not_observed"⟩,
    ⟨2, [⟨.cmp, ⟨"num"⟩, "190000", [], some .ge⟩], .selection, some "missing_baseline"⟩,
    ⟨3, [⟨.cmp, ⟨"num"⟩, "180000", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨4, [⟨.cmp, ⟨"num"⟩, "170005", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨5, [⟨.cmp, ⟨"num"⟩, "170000", [], some .ge⟩], .selection, some "missing_method"⟩,
    ⟨6, [⟨.cmp, ⟨"num"⟩, "160009", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨7, [⟨.cmp, ⟨"num"⟩, "160000", [], some .ge⟩], .selection, some "missing_method"⟩,
    ⟨8, [⟨.cmp, ⟨"num"⟩, "150013", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨9, [⟨.cmp, ⟨"num"⟩, "150000", [], some .ge⟩], .selection, some "missing_method"⟩,
    ⟨10, [⟨.cmp, ⟨"num"⟩, "140018", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨11, [⟨.cmp, ⟨"num"⟩, "140000", [], some .ge⟩], .selection, some "missing_method"⟩,
    ⟨12, [], .selection, some "missing_baseline"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "cve"⟩, ⟨⟨"obligation"⟩, none, some "CVE-2025-4207"⟩]⟩
  expects := []
  cap := 4

/-- RULES.json, row 23. -/
def rule23 : EachRule where
  row :=
    { rule_id := "cve_2023_5869", profile := "pg-observed", schema_version := 1, phase := .parseBinding,
      priority := 0, source_order := 23, input_kind := ["po.release_num"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.cve_2023_5869", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["po.release_num", "po.release_num"]
  relation := "po.release_num"
  order := .source
  keys := [⟨⟨"doc"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.member, ⟨"num_form"⟩, "", ["not_digits", "not_text", "not_sent", "side_file_not_read"], none⟩], .selection, some "not_observed"⟩,
    ⟨2, [⟨.cmp, ⟨"num"⟩, "190000", [], some .ge⟩], .selection, some "missing_baseline"⟩,
    ⟨3, [⟨.cmp, ⟨"num"⟩, "180000", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨4, [⟨.cmp, ⟨"num"⟩, "170000", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨5, [⟨.cmp, ⟨"num"⟩, "160001", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨6, [⟨.cmp, ⟨"num"⟩, "160000", [], some .ge⟩, ⟨.literal, ⟨"pre_2023_5869"⟩, "present", [], none⟩], .selection, some "fails"⟩,
    ⟨7, [⟨.cmp, ⟨"num"⟩, "160000", [], some .ge⟩, ⟨.literal, ⟨"pre_2023_5869"⟩, "absent", [], none⟩], .selection, some "holds"⟩,
    ⟨8, [⟨.cmp, ⟨"num"⟩, "160000", [], some .ge⟩], .selection, some "not_observed"⟩,
    ⟨9, [⟨.cmp, ⟨"num"⟩, "150005", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.cmp, ⟨"num"⟩, "150000", [], some .ge⟩, ⟨.literal, ⟨"pre_2023_5869"⟩, "present", [], none⟩], .selection, some "fails"⟩,
    ⟨11, [⟨.cmp, ⟨"num"⟩, "150000", [], some .ge⟩, ⟨.literal, ⟨"pre_2023_5869"⟩, "absent", [], none⟩], .selection, some "holds"⟩,
    ⟨12, [⟨.cmp, ⟨"num"⟩, "150000", [], some .ge⟩], .selection, some "not_observed"⟩,
    ⟨13, [⟨.cmp, ⟨"num"⟩, "140010", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨14, [⟨.cmp, ⟨"num"⟩, "140000", [], some .ge⟩, ⟨.literal, ⟨"pre_2023_5869"⟩, "present", [], none⟩], .selection, some "fails"⟩,
    ⟨15, [⟨.cmp, ⟨"num"⟩, "140000", [], some .ge⟩, ⟨.literal, ⟨"pre_2023_5869"⟩, "absent", [], none⟩], .selection, some "holds"⟩,
    ⟨16, [⟨.cmp, ⟨"num"⟩, "140000", [], some .ge⟩], .selection, some "not_observed"⟩,
    ⟨17, [], .selection, some "missing_baseline"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "cve"⟩, ⟨⟨"obligation"⟩, none, some "CVE-2023-5869"⟩]⟩
  expects := []
  cap := 4

/-- RULES.json, row 24. -/
def rule24 : EachRule where
  row :=
    { rule_id := "cve_2023_5868", profile := "pg-observed", schema_version := 1, phase := .parseBinding,
      priority := 0, source_order := 24, input_kind := ["po.release_num"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.cve_2023_5868", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["po.release_num", "po.release_num"]
  relation := "po.release_num"
  order := .source
  keys := [⟨⟨"doc"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.member, ⟨"num_form"⟩, "", ["not_digits", "not_text", "not_sent", "side_file_not_read"], none⟩], .selection, some "not_observed"⟩,
    ⟨2, [⟨.cmp, ⟨"num"⟩, "190000", [], some .ge⟩], .selection, some "missing_baseline"⟩,
    ⟨3, [⟨.cmp, ⟨"num"⟩, "180000", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨4, [⟨.cmp, ⟨"num"⟩, "170000", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨5, [⟨.cmp, ⟨"num"⟩, "160001", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨6, [⟨.cmp, ⟨"num"⟩, "160000", [], some .ge⟩, ⟨.literal, ⟨"pre_2023_5868"⟩, "present", [], none⟩], .selection, some "fails"⟩,
    ⟨7, [⟨.cmp, ⟨"num"⟩, "160000", [], some .ge⟩, ⟨.literal, ⟨"pre_2023_5868"⟩, "absent", [], none⟩], .selection, some "holds"⟩,
    ⟨8, [⟨.cmp, ⟨"num"⟩, "160000", [], some .ge⟩], .selection, some "not_observed"⟩,
    ⟨9, [⟨.cmp, ⟨"num"⟩, "150005", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.cmp, ⟨"num"⟩, "150000", [], some .ge⟩, ⟨.literal, ⟨"pre_2023_5868"⟩, "present", [], none⟩], .selection, some "fails"⟩,
    ⟨11, [⟨.cmp, ⟨"num"⟩, "150000", [], some .ge⟩, ⟨.literal, ⟨"pre_2023_5868"⟩, "absent", [], none⟩], .selection, some "holds"⟩,
    ⟨12, [⟨.cmp, ⟨"num"⟩, "150000", [], some .ge⟩], .selection, some "not_observed"⟩,
    ⟨13, [⟨.cmp, ⟨"num"⟩, "140010", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨14, [⟨.cmp, ⟨"num"⟩, "140000", [], some .ge⟩, ⟨.literal, ⟨"pre_2023_5868"⟩, "present", [], none⟩], .selection, some "fails"⟩,
    ⟨15, [⟨.cmp, ⟨"num"⟩, "140000", [], some .ge⟩, ⟨.literal, ⟨"pre_2023_5868"⟩, "absent", [], none⟩], .selection, some "holds"⟩,
    ⟨16, [⟨.cmp, ⟨"num"⟩, "140000", [], some .ge⟩], .selection, some "not_observed"⟩,
    ⟨17, [], .selection, some "missing_baseline"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "cve"⟩, ⟨⟨"obligation"⟩, none, some "CVE-2023-5868"⟩]⟩
  expects := []
  cap := 4

/-- RULES.json, row 25. -/
def rule25 : EachRule where
  row :=
    { rule_id := "cve_2026_2007", profile := "pg-observed", schema_version := 1, phase := .parseBinding,
      priority := 0, source_order := 25, input_kind := ["po.release_num"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.cve_2026_2007", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["po.release_num", "po.release_num"]
  relation := "po.release_num"
  order := .source
  keys := [⟨⟨"doc"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.member, ⟨"num_form"⟩, "", ["not_digits", "not_text", "not_sent", "side_file_not_read"], none⟩], .selection, some "not_observed"⟩,
    ⟨2, [⟨.cmp, ⟨"num"⟩, "190000", [], some .ge⟩], .selection, some "missing_baseline"⟩,
    ⟨3, [⟨.cmp, ⟨"num"⟩, "180002", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨4, [⟨.cmp, ⟨"num"⟩, "180000", [], some .ge⟩], .selection, some "missing_method"⟩,
    ⟨5, [⟨.cmp, ⟨"num"⟩, "170000", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨6, [⟨.cmp, ⟨"num"⟩, "160000", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨7, [⟨.cmp, ⟨"num"⟩, "150000", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨8, [⟨.cmp, ⟨"num"⟩, "140000", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨9, [], .selection, some "missing_baseline"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "cve"⟩, ⟨⟨"obligation"⟩, none, some "CVE-2026-2007"⟩]⟩
  expects := []
  cap := 4

/-- RULES.json, row 26. -/
def rule26 : EachRule where
  row :=
    { rule_id := "cve_2026_2004", profile := "pg-observed", schema_version := 1, phase := .parseBinding,
      priority := 0, source_order := 26, input_kind := ["po.release_num"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.cve_2026_2004", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["po.release_num", "po.release_num"]
  relation := "po.release_num"
  order := .source
  keys := [⟨⟨"doc"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.member, ⟨"num_form"⟩, "", ["not_digits", "not_text", "not_sent", "side_file_not_read"], none⟩], .selection, some "not_observed"⟩,
    ⟨2, [⟨.cmp, ⟨"num"⟩, "190000", [], some .ge⟩], .selection, some "missing_baseline"⟩,
    ⟨3, [⟨.cmp, ⟨"num"⟩, "180002", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨4, [⟨.cmp, ⟨"num"⟩, "180000", [], some .ge⟩], .selection, some "missing_method"⟩,
    ⟨5, [⟨.cmp, ⟨"num"⟩, "170008", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨6, [⟨.cmp, ⟨"num"⟩, "170000", [], some .ge⟩], .selection, some "missing_method"⟩,
    ⟨7, [⟨.cmp, ⟨"num"⟩, "160012", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨8, [⟨.cmp, ⟨"num"⟩, "160000", [], some .ge⟩], .selection, some "missing_method"⟩,
    ⟨9, [⟨.cmp, ⟨"num"⟩, "150016", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.cmp, ⟨"num"⟩, "150000", [], some .ge⟩], .selection, some "missing_method"⟩,
    ⟨11, [⟨.cmp, ⟨"num"⟩, "140021", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨12, [⟨.cmp, ⟨"num"⟩, "140000", [], some .ge⟩], .selection, some "missing_method"⟩,
    ⟨13, [], .selection, some "missing_baseline"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "cve"⟩, ⟨⟨"obligation"⟩, none, some "CVE-2026-2004"⟩]⟩
  expects := []
  cap := 4

/-- RULES.json, row 27. -/
def rule27 : EachRule where
  row :=
    { rule_id := "cve_2025_12817", profile := "pg-observed", schema_version := 1, phase := .parseBinding,
      priority := 0, source_order := 27, input_kind := ["po.release_num"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.cve_2025_12817", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["po.release_num", "po.release_num"]
  relation := "po.release_num"
  order := .source
  keys := [⟨⟨"doc"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.member, ⟨"num_form"⟩, "", ["not_digits", "not_text", "not_sent", "side_file_not_read"], none⟩], .selection, some "not_observed"⟩,
    ⟨2, [⟨.cmp, ⟨"num"⟩, "190000", [], some .ge⟩], .selection, some "missing_baseline"⟩,
    ⟨3, [⟨.cmp, ⟨"num"⟩, "180001", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨4, [⟨.cmp, ⟨"num"⟩, "180000", [], some .ge⟩], .selection, some "missing_method"⟩,
    ⟨5, [⟨.cmp, ⟨"num"⟩, "170007", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨6, [⟨.cmp, ⟨"num"⟩, "170000", [], some .ge⟩], .selection, some "missing_method"⟩,
    ⟨7, [⟨.cmp, ⟨"num"⟩, "160011", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨8, [⟨.cmp, ⟨"num"⟩, "160000", [], some .ge⟩], .selection, some "missing_method"⟩,
    ⟨9, [⟨.cmp, ⟨"num"⟩, "150015", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.cmp, ⟨"num"⟩, "150000", [], some .ge⟩], .selection, some "missing_method"⟩,
    ⟨11, [⟨.cmp, ⟨"num"⟩, "140020", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨12, [⟨.cmp, ⟨"num"⟩, "140000", [], some .ge⟩], .selection, some "missing_method"⟩,
    ⟨13, [], .selection, some "missing_baseline"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "cve"⟩, ⟨⟨"obligation"⟩, none, some "CVE-2025-12817"⟩]⟩
  expects := []
  cap := 4

/-- RULES.json, row 28. -/
def rule28 : EachRule where
  row :=
    { rule_id := "cve_2023_39417", profile := "pg-observed", schema_version := 1, phase := .parseBinding,
      priority := 0, source_order := 28, input_kind := ["po.release_num"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.cve_2023_39417", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["po.release_num", "po.release_num"]
  relation := "po.release_num"
  order := .source
  keys := [⟨⟨"doc"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.member, ⟨"num_form"⟩, "", ["not_digits", "not_text", "not_sent", "side_file_not_read"], none⟩], .selection, some "not_observed"⟩,
    ⟨2, [⟨.cmp, ⟨"num"⟩, "190000", [], some .ge⟩], .selection, some "missing_baseline"⟩,
    ⟨3, [⟨.cmp, ⟨"num"⟩, "180000", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨4, [⟨.cmp, ⟨"num"⟩, "170000", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨5, [⟨.cmp, ⟨"num"⟩, "160000", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨6, [⟨.cmp, ⟨"num"⟩, "150004", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨7, [⟨.cmp, ⟨"num"⟩, "150000", [], some .ge⟩], .selection, some "missing_method"⟩,
    ⟨8, [⟨.cmp, ⟨"num"⟩, "140009", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨9, [⟨.cmp, ⟨"num"⟩, "140000", [], some .ge⟩], .selection, some "missing_method"⟩,
    ⟨10, [], .selection, some "missing_baseline"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "cve"⟩, ⟨⟨"obligation"⟩, none, some "CVE-2023-39417"⟩]⟩
  expects := []
  cap := 4

/-- RULES.json, row 29. -/
def rule29 : EachRule where
  row :=
    { rule_id := "cve_2024_10979", profile := "pg-observed", schema_version := 1, phase := .parseBinding,
      priority := 0, source_order := 29, input_kind := ["po.release_num"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.cve_2024_10979", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["po.release_num", "po.release_num"]
  relation := "po.release_num"
  order := .source
  keys := [⟨⟨"doc"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.member, ⟨"num_form"⟩, "", ["not_digits", "not_text", "not_sent", "side_file_not_read"], none⟩], .selection, some "not_observed"⟩,
    ⟨2, [⟨.cmp, ⟨"num"⟩, "190000", [], some .ge⟩], .selection, some "missing_baseline"⟩,
    ⟨3, [⟨.cmp, ⟨"num"⟩, "180000", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨4, [⟨.cmp, ⟨"num"⟩, "170001", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨5, [⟨.cmp, ⟨"num"⟩, "170000", [], some .ge⟩], .selection, some "missing_method"⟩,
    ⟨6, [⟨.cmp, ⟨"num"⟩, "160005", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨7, [⟨.cmp, ⟨"num"⟩, "160000", [], some .ge⟩], .selection, some "missing_method"⟩,
    ⟨8, [⟨.cmp, ⟨"num"⟩, "150009", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨9, [⟨.cmp, ⟨"num"⟩, "150000", [], some .ge⟩], .selection, some "missing_method"⟩,
    ⟨10, [⟨.cmp, ⟨"num"⟩, "140014", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨11, [⟨.cmp, ⟨"num"⟩, "140000", [], some .ge⟩], .selection, some "missing_method"⟩,
    ⟨12, [], .selection, some "missing_baseline"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "cve"⟩, ⟨⟨"obligation"⟩, none, some "CVE-2024-10979"⟩]⟩
  expects := []
  cap := 4

/-- RULES.json, row 30. -/
def rule30 : EachRule where
  row :=
    { rule_id := "cve_2026_14670", profile := "pg-observed", schema_version := 1, phase := .parseBinding,
      priority := 0, source_order := 30, input_kind := ["po.release_num"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.cve_2026_14670", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["po.release_num", "po.release_num"]
  relation := "po.release_num"
  order := .source
  keys := [⟨⟨"doc"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.member, ⟨"num_form"⟩, "", ["not_digits", "not_text", "not_sent", "side_file_not_read"], none⟩], .selection, some "not_observed"⟩,
    ⟨2, [⟨.cmp, ⟨"num"⟩, "190000", [], some .ge⟩], .selection, some "missing_baseline"⟩,
    ⟨3, [⟨.cmp, ⟨"num"⟩, "180006", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨4, [⟨.cmp, ⟨"num"⟩, "180000", [], some .ge⟩], .selection, some "missing_method"⟩,
    ⟨5, [⟨.cmp, ⟨"num"⟩, "170011", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨6, [⟨.cmp, ⟨"num"⟩, "170000", [], some .ge⟩], .selection, some "missing_method"⟩,
    ⟨7, [⟨.cmp, ⟨"num"⟩, "160015", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨8, [⟨.cmp, ⟨"num"⟩, "160000", [], some .ge⟩], .selection, some "missing_method"⟩,
    ⟨9, [⟨.cmp, ⟨"num"⟩, "150019", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.cmp, ⟨"num"⟩, "150000", [], some .ge⟩], .selection, some "missing_method"⟩,
    ⟨11, [⟨.cmp, ⟨"num"⟩, "140024", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨12, [⟨.cmp, ⟨"num"⟩, "140000", [], some .ge⟩], .selection, some "missing_method"⟩,
    ⟨13, [], .selection, some "missing_baseline"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "cve"⟩, ⟨⟨"obligation"⟩, none, some "CVE-2026-14670"⟩]⟩
  expects := []
  cap := 4

/-- RULES.json, row 31. -/
def rule31 : EachRule where
  row :=
    { rule_id := "cve_2024_4317", profile := "pg-observed", schema_version := 1, phase := .parseBinding,
      priority := 0, source_order := 31, input_kind := ["po.release_num"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.cve_2024_4317", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["po.release_num", "po.release_num"]
  relation := "po.release_num"
  order := .source
  keys := [⟨⟨"doc"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.member, ⟨"num_form"⟩, "", ["not_digits", "not_text", "not_sent", "side_file_not_read"], none⟩], .selection, some "not_observed"⟩,
    ⟨2, [⟨.cmp, ⟨"num"⟩, "190000", [], some .ge⟩], .selection, some "missing_baseline"⟩,
    ⟨3, [⟨.cmp, ⟨"num"⟩, "180000", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨4, [⟨.cmp, ⟨"num"⟩, "170000", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨5, [⟨.cmp, ⟨"num"⟩, "160000", [], some .ge⟩], .selection, some "missing_method"⟩,
    ⟨6, [⟨.cmp, ⟨"num"⟩, "150000", [], some .ge⟩], .selection, some "missing_method"⟩,
    ⟨7, [⟨.cmp, ⟨"num"⟩, "140000", [], some .ge⟩], .selection, some "missing_method"⟩,
    ⟨8, [], .selection, some "missing_baseline"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "cve"⟩, ⟨⟨"obligation"⟩, none, some "CVE-2024-4317"⟩]⟩
  expects := []
  cap := 4

/-- RULES.json, row 32. -/
def rule32 : EachRule where
  row :=
    { rule_id := "cve_2026_6469", profile := "pg-observed", schema_version := 1, phase := .parseBinding,
      priority := 0, source_order := 32, input_kind := ["po.release_num"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.cve_2026_6469", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["po.release_num", "po.release_num"]
  relation := "po.release_num"
  order := .source
  keys := [⟨⟨"doc"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.member, ⟨"num_form"⟩, "", ["not_digits", "not_text", "not_sent", "side_file_not_read"], none⟩], .selection, some "not_observed"⟩,
    ⟨2, [⟨.cmp, ⟨"num"⟩, "190000", [], some .ge⟩], .selection, some "missing_baseline"⟩,
    ⟨3, [⟨.cmp, ⟨"num"⟩, "180006", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨4, [⟨.cmp, ⟨"num"⟩, "180000", [], some .ge⟩], .selection, some "missing_method"⟩,
    ⟨5, [⟨.cmp, ⟨"num"⟩, "170011", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨6, [⟨.cmp, ⟨"num"⟩, "170000", [], some .ge⟩], .selection, some "missing_method"⟩,
    ⟨7, [⟨.cmp, ⟨"num"⟩, "160015", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨8, [⟨.cmp, ⟨"num"⟩, "160000", [], some .ge⟩], .selection, some "missing_method"⟩,
    ⟨9, [⟨.cmp, ⟨"num"⟩, "150019", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.cmp, ⟨"num"⟩, "150000", [], some .ge⟩], .selection, some "missing_method"⟩,
    ⟨11, [⟨.cmp, ⟨"num"⟩, "140024", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨12, [⟨.cmp, ⟨"num"⟩, "140000", [], some .ge⟩], .selection, some "missing_method"⟩,
    ⟨13, [], .selection, some "missing_baseline"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "cve"⟩, ⟨⟨"obligation"⟩, none, some "CVE-2026-6469"⟩]⟩
  expects := []
  cap := 4

/-- RULES.json, row 33. -/
def rule33 : EachRule where
  row :=
    { rule_id := "cve_2026_14677", profile := "pg-observed", schema_version := 1, phase := .parseBinding,
      priority := 0, source_order := 33, input_kind := ["po.release_num"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.cve_2026_14677", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["po.release_num", "po.release_num"]
  relation := "po.release_num"
  order := .source
  keys := [⟨⟨"doc"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.member, ⟨"num_form"⟩, "", ["not_digits", "not_text", "not_sent", "side_file_not_read"], none⟩], .selection, some "not_observed"⟩,
    ⟨2, [⟨.cmp, ⟨"num"⟩, "190000", [], some .ge⟩], .selection, some "missing_baseline"⟩,
    ⟨3, [⟨.cmp, ⟨"num"⟩, "180006", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨4, [⟨.cmp, ⟨"num"⟩, "180000", [], some .ge⟩], .selection, some "missing_method"⟩,
    ⟨5, [⟨.cmp, ⟨"num"⟩, "170011", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨6, [⟨.cmp, ⟨"num"⟩, "170000", [], some .ge⟩], .selection, some "missing_method"⟩,
    ⟨7, [⟨.cmp, ⟨"num"⟩, "160015", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨8, [⟨.cmp, ⟨"num"⟩, "160000", [], some .ge⟩], .selection, some "missing_method"⟩,
    ⟨9, [⟨.cmp, ⟨"num"⟩, "150019", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.cmp, ⟨"num"⟩, "150000", [], some .ge⟩], .selection, some "missing_method"⟩,
    ⟨11, [⟨.cmp, ⟨"num"⟩, "140024", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨12, [⟨.cmp, ⟨"num"⟩, "140000", [], some .ge⟩], .selection, some "missing_method"⟩,
    ⟨13, [], .selection, some "missing_baseline"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "cve"⟩, ⟨⟨"obligation"⟩, none, some "CVE-2026-14677"⟩]⟩
  expects := []
  cap := 4

/-- RULES.json, row 34. -/
def rule34 : EachRule where
  row :=
    { rule_id := "cve_2026_6470", profile := "pg-observed", schema_version := 1, phase := .parseBinding,
      priority := 0, source_order := 34, input_kind := ["po.release_num"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.cve_2026_6470", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["po.release_num", "po.release_num"]
  relation := "po.release_num"
  order := .source
  keys := [⟨⟨"doc"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.member, ⟨"num_form"⟩, "", ["not_digits", "not_text", "not_sent", "side_file_not_read"], none⟩], .selection, some "not_observed"⟩,
    ⟨2, [⟨.cmp, ⟨"num"⟩, "190000", [], some .ge⟩], .selection, some "missing_baseline"⟩,
    ⟨3, [⟨.cmp, ⟨"num"⟩, "180006", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨4, [⟨.cmp, ⟨"num"⟩, "180000", [], some .ge⟩], .selection, some "missing_method"⟩,
    ⟨5, [⟨.cmp, ⟨"num"⟩, "170011", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨6, [⟨.cmp, ⟨"num"⟩, "170000", [], some .ge⟩], .selection, some "missing_method"⟩,
    ⟨7, [⟨.cmp, ⟨"num"⟩, "160015", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨8, [⟨.cmp, ⟨"num"⟩, "160000", [], some .ge⟩], .selection, some "missing_method"⟩,
    ⟨9, [⟨.cmp, ⟨"num"⟩, "150019", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.cmp, ⟨"num"⟩, "150000", [], some .ge⟩], .selection, some "missing_method"⟩,
    ⟨11, [⟨.cmp, ⟨"num"⟩, "140024", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨12, [⟨.cmp, ⟨"num"⟩, "140000", [], some .ge⟩], .selection, some "missing_method"⟩,
    ⟨13, [], .selection, some "missing_baseline"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "cve"⟩, ⟨⟨"obligation"⟩, none, some "CVE-2026-6470"⟩]⟩
  expects := []
  cap := 4

/-- RULES.json, row 35. -/
def rule35 : EachRule where
  row :=
    { rule_id := "cve_2025_8715", profile := "pg-observed", schema_version := 1, phase := .parseBinding,
      priority := 0, source_order := 35, input_kind := ["po.release_num"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.cve_2025_8715", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["po.release_num", "po.release_num"]
  relation := "po.release_num"
  order := .source
  keys := [⟨⟨"doc"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.member, ⟨"num_form"⟩, "", ["not_digits", "not_text", "not_sent", "side_file_not_read"], none⟩], .selection, some "not_observed"⟩,
    ⟨2, [⟨.cmp, ⟨"num"⟩, "190000", [], some .ge⟩], .selection, some "missing_baseline"⟩,
    ⟨3, [⟨.cmp, ⟨"num"⟩, "180000", [], some .ge⟩], .selection, some "missing_method"⟩,
    ⟨4, [⟨.cmp, ⟨"num"⟩, "170000", [], some .ge⟩], .selection, some "missing_method"⟩,
    ⟨5, [⟨.cmp, ⟨"num"⟩, "160000", [], some .ge⟩], .selection, some "missing_method"⟩,
    ⟨6, [⟨.cmp, ⟨"num"⟩, "150000", [], some .ge⟩], .selection, some "missing_method"⟩,
    ⟨7, [⟨.cmp, ⟨"num"⟩, "140000", [], some .ge⟩], .selection, some "missing_method"⟩,
    ⟨8, [], .selection, some "missing_baseline"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "cve"⟩, ⟨⟨"obligation"⟩, none, some "CVE-2025-8715"⟩]⟩
  expects := []
  cap := 4

/-- RULES.json, row 36. -/
def rule36 : EachRule where
  row :=
    { rule_id := "su4p_doc", profile := "pg-observed", schema_version := 1, phase := .parseBinding, priority := 0,
      source_order := 36, input_kind := ["po.su4_doc"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.su4_part_doc", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["po.su4_doc", "po.su4_doc"]
  relation := "po.su4_doc"
  order := .source
  keys := [⟨⟨"doc"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.member, ⟨"memberships_read"⟩, "", ["unread", "row_unreadable"], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"domain"⟩, "side_file_not_read", [], none⟩], .selection, some "not_observed"⟩,
    ⟨3, [⟨.literal, ⟨"domain"⟩, "name_withheld", [], none⟩], .selection, some "not_observed"⟩,
    ⟨4, [⟨.literal, ⟨"domain"⟩, "none", [], none⟩], .selection, some "vacuous"⟩,
    ⟨5, [], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "m7"⟩, ⟨⟨"check"⟩, none, some "memberships"⟩]⟩
  expects := []
  cap := 4

/-- RULES.json, row 37. -/
def rule37 : EachRule where
  row :=
    { rule_id := "su4", profile := "pg-observed", schema_version := 1, phase := .parseBinding, priority := 0,
      source_order := 37, input_kind := ["po.membership_row"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.su4", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["po.membership_row", "po.membership_row"]
  relation := "po.membership_row"
  order := .source
  keys := [⟨⟨"index"⟩, .int⟩]
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"role_word"⟩, "database_owner", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"member_word"⟩, "database_owner", [], none⟩], .selection, some "representation"⟩,
    ⟨3, [⟨.literal, ⟨"role_word"⟩, "withheld", [], none⟩], .selection, some "not_observed"⟩,
    ⟨4, [⟨.member, ⟨"role_word"⟩, "", ["danger", "data", "other"], none⟩], .selection, some "no_case"⟩,
    ⟨5, [⟨.literal, ⟨"member_word"⟩, "withheld", [], none⟩], .selection, some "not_observed"⟩,
    ⟨6, [⟨.literal, ⟨"member_word"⟩, "side_file_not_read", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"member_word"⟩, "collection", [], none⟩, ⟨.literal, ⟨"collection_word"⟩, "named_no_members", [], none⟩], .selection, some "no_case"⟩,
    ⟨8, [⟨.literal, ⟨"member_word"⟩, "collection", [], none⟩, ⟨.literal, ⟨"collection_word"⟩, "members_unknown", [], none⟩], .selection, some "not_observed"⟩,
    ⟨9, [⟨.literal, ⟨"role_word"⟩, "monitor_three", [], none⟩, ⟨.literal, ⟨"member_word"⟩, "monitor", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"collection_word"⟩, "withheld", [], none⟩], .selection, some "not_observed"⟩,
    ⟨11, [], .selection, some "needs_intent"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "m7"⟩, ⟨⟨"obligation"⟩, none, some "SU-4-OB"⟩]⟩
  expects := []
  cap := 4096

/-- RULES.json, row 38. -/
def rule38 : EachRule where
  row :=
    { rule_id := "rep2", profile := "pg-observed", schema_version := 1, phase := .parseBinding, priority := 0,
      source_order := 38, input_kind := ["po.repl_doc"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 16, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.rep2", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["po.repl_doc", "po.repl_doc"]
  relation := "po.repl_doc"
  order := .source
  keys := [⟨⟨"doc"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"privilege"⟩, "not_read", [], none⟩], .selection, some "not_observed"⟩,
    ⟨2, [⟨.literal, ⟨"privilege"⟩, "elevated", [], none⟩], .selection, some "not_observed"⟩,
    ⟨3, [⟨.literal, ⟨"privilege"⟩, "least_privilege", [], none⟩, ⟨.literal, ⟨"physical_slots"⟩, "empty", [], none⟩], .selection, some "vacuous"⟩,
    ⟨4, [], .selection, some "not_observed"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "repl"⟩, ⟨⟨"obligation"⟩, none, some "REP-2-OB"⟩]⟩
  expects := []
  cap := 16

/-- RULES.json, row 39. -/
def rule39 : EachRule where
  row :=
    { rule_id := "lr2", profile := "pg-observed", schema_version := 1, phase := .parseBinding, priority := 0,
      source_order := 39, input_kind := ["po.repl_doc"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 16, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.lr2", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["po.repl_doc", "po.repl_doc"]
  relation := "po.repl_doc"
  order := .source
  keys := [⟨⟨"doc"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"privilege"⟩, "not_read", [], none⟩], .selection, some "not_observed"⟩,
    ⟨2, [⟨.literal, ⟨"privilege"⟩, "elevated", [], none⟩], .selection, some "not_observed"⟩,
    ⟨3, [⟨.literal, ⟨"privilege"⟩, "least_privilege", [], none⟩, ⟨.literal, ⟨"subscription_rels"⟩, "empty", [], none⟩], .selection, some "vacuous"⟩,
    ⟨4, [], .selection, some "not_observed"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "repl"⟩, ⟨⟨"obligation"⟩, none, some "LR-2-OB"⟩]⟩
  expects := []
  cap := 16

/-- RULES.json, row 40. -/
def rule40 : EachRule where
  row :=
    { rule_id := "lr2_apply", profile := "pg-observed", schema_version := 1, phase := .parseBinding, priority := 0,
      source_order := 40, input_kind := ["po.repl_doc"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 16, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.lr2_apply", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["po.repl_doc", "po.repl_doc"]
  relation := "po.repl_doc"
  order := .source
  keys := [⟨⟨"doc"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"privilege"⟩, "not_read", [], none⟩], .selection, some "not_observed"⟩,
    ⟨2, [⟨.literal, ⟨"privilege"⟩, "elevated", [], none⟩], .selection, some "not_observed"⟩,
    ⟨3, [⟨.literal, ⟨"privilege"⟩, "least_privilege", [], none⟩, ⟨.literal, ⟨"subscription_rels"⟩, "empty", [], none⟩], .selection, some "vacuous"⟩,
    ⟨4, [], .selection, some "not_observed"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "repl"⟩, ⟨⟨"obligation"⟩, none, some "LR-2-APPLY-OB"⟩]⟩
  expects := []
  cap := 16

/-- RULES.json, row 41. -/
def rule41 : EachRule where
  row :=
    { rule_id := "lr3", profile := "pg-observed", schema_version := 1, phase := .parseBinding, priority := 0,
      source_order := 41, input_kind := ["po.repl_doc"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 16, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.lr3", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["po.repl_doc", "po.repl_doc"]
  relation := "po.repl_doc"
  order := .source
  keys := [⟨⟨"doc"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"subscriptions"⟩, "empty", [], none⟩], .selection, some "vacuous"⟩,
    ⟨2, [], .selection, some "not_observed"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "repl"⟩, ⟨⟨"obligation"⟩, none, some "LR-3-OB"⟩]⟩
  expects := []
  cap := 16

/-- RULES.json, row 42. -/
def rule42 : EachRule where
  row :=
    { rule_id := "lr4", profile := "pg-observed", schema_version := 1, phase := .parseBinding, priority := 0,
      source_order := 42, input_kind := ["po.repl_doc"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 16, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.lr4", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["po.repl_doc", "po.repl_doc"]
  relation := "po.repl_doc"
  order := .source
  keys := [⟨⟨"doc"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"privilege"⟩, "not_read", [], none⟩], .selection, some "not_observed"⟩,
    ⟨2, [⟨.literal, ⟨"privilege"⟩, "elevated", [], none⟩], .selection, some "not_observed"⟩,
    ⟨3, [⟨.literal, ⟨"privilege"⟩, "least_privilege", [], none⟩, ⟨.literal, ⟨"publications"⟩, "empty", [], none⟩], .selection, some "vacuous"⟩,
    ⟨4, [], .selection, some "not_observed"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "repl"⟩, ⟨⟨"obligation"⟩, none, some "LR-4-OB"⟩]⟩
  expects := []
  cap := 16

/-- RULES.json, row 43. -/
def rule43 : EachRule where
  row :=
    { rule_id := "tls1", profile := "pg-observed", schema_version := 1, phase := .parseBinding, priority := 0,
      source_order := 43, input_kind := ["po.repl_doc"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 16, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.tls1", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["po.repl_doc", "po.repl_doc"]
  relation := "po.repl_doc"
  order := .source
  keys := [⟨⟨"doc"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"server_channels"⟩, "empty", [], none⟩], .selection, some "vacuous"⟩,
    ⟨2, [], .selection, some "not_observed"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "repl"⟩, ⟨⟨"obligation"⟩, none, some "TLS-1-OB"⟩]⟩
  expects := []
  cap := 16

/-- RULES.json, row 44. -/
def rule44 : EachRule where
  row :=
    { rule_id := "priv1", profile := "pg-observed", schema_version := 1, phase := .parseBinding, priority := 0,
      source_order := 44, input_kind := ["po.priv_doc"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 16, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.priv1", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["po.priv_doc", "po.priv_doc"]
  relation := "po.priv_doc"
  order := .source
  keys := [⟨⟨"doc"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"answer"⟩, "not_held", [], none⟩], .selection, some "fails"⟩,
    ⟨2, [⟨.literal, ⟨"answer"⟩, "held", [], none⟩], .selection, some "holds"⟩,
    ⟨3, [⟨.literal, ⟨"answer"⟩, "no_usable_declaration", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨4, [], .selection, some "not_observed"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "m1"⟩, ⟨⟨"obligation"⟩, none, some "PRIV-1"⟩]⟩
  expects := []
  cap := 16

/-- RULES.json, row 45. -/
def rule45 : EachRule where
  row :=
    { rule_id := "fold.sd-4-ob.sd4", profile := "pg-observed", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 45, input_kind := ["poa.sd4"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.fold_part_sd4ob", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["poa.sd4", "poa.sd4"]
  relation := "poa.sd4"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"part"⟩, none, some "sd4"⟩]⟩
  expects := [⟨"sd4", [("area", "m6"), ("obligation", "SD-4-OB")]⟩]
  cap := 64

/-- RULES.json, row 46. -/
def rule46 : EachRule where
  row :=
    { rule_id := "fold.sd-4-ob.admission", profile := "pg-observed", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 46, input_kind := ["poa.admission_part"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.fold_part_sd4ob", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["poa.admission_part", "poa.admission_part"]
  relation := "poa.admission_part"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"part"⟩, none, some "admission"⟩]⟩
  expects := [⟨"admission", [("area", "all"), ("check", "admission")]⟩]
  cap := 64

/-- RULES.json, row 47. -/
def rule47 : EachRule where
  row :=
    { rule_id := "fold.sd-4-ob.sd4_doc", profile := "pg-observed", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 47, input_kind := ["poa.sd4_part_doc"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.fold_part_sd4ob", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["poa.sd4_part_doc", "poa.sd4_part_doc"]
  relation := "poa.sd4_part_doc"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"part"⟩, none, some "sd4_doc"⟩]⟩
  expects := [
    ⟨"sd4p_schemas", [("area", "m6"), ("check", "schemas_word")]⟩,
    ⟨"sd4p_pubacl", [("area", "m6"), ("check", "pubacl")]⟩]
  cap := 64

/-- RULES.json, row 48. -/
def rule48 : EachRule where
  row :=
    { rule_id := "fold.cve-2018-1058.cve_2018_1058", profile := "pg-observed", schema_version := 1,
      phase := .parseBinding, priority := 1, source_order := 48, input_kind := ["poa.cve_2018_1058"],
      bindings := ["over"], selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.fold_part_cve20181058", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["poa.cve_2018_1058", "poa.cve_2018_1058"]
  relation := "poa.cve_2018_1058"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"part"⟩, none, some "cve_2018_1058"⟩]⟩
  expects := [⟨"cve_2018_1058", [("area", "cve"), ("obligation", "CVE-2018-1058")]⟩]
  cap := 64

/-- RULES.json, row 49. -/
def rule49 : EachRule where
  row :=
    { rule_id := "fold.cve-2018-1058.cve_major", profile := "pg-observed", schema_version := 1,
      phase := .parseBinding, priority := 1, source_order := 49, input_kind := ["poa.cve_major_part"],
      bindings := ["over"], selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.fold_part_cve20181058", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["poa.cve_major_part", "poa.cve_major_part"]
  relation := "poa.cve_major_part"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"part"⟩, none, some "cve_major"⟩]⟩
  expects := [⟨"cve_major", [("area", "cve"), ("check", "major")]⟩]
  cap := 64

/-- RULES.json, row 50. -/
def rule50 : EachRule where
  row :=
    { rule_id := "fold.cve-2024-7348.cve_2024_7348", profile := "pg-observed", schema_version := 1,
      phase := .parseBinding, priority := 1, source_order := 50, input_kind := ["poa.cve_2024_7348"],
      bindings := ["over"], selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.fold_part_cve20247348", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["poa.cve_2024_7348", "poa.cve_2024_7348"]
  relation := "poa.cve_2024_7348"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"part"⟩, none, some "cve_2024_7348"⟩]⟩
  expects := [⟨"cve_2024_7348", [("area", "cve"), ("obligation", "CVE-2024-7348")]⟩]
  cap := 64

/-- RULES.json, row 51. -/
def rule51 : EachRule where
  row :=
    { rule_id := "fold.cve-2024-7348.cve_major", profile := "pg-observed", schema_version := 1,
      phase := .parseBinding, priority := 1, source_order := 51, input_kind := ["poa.cve_major_part"],
      bindings := ["over"], selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.fold_part_cve20247348", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["poa.cve_major_part", "poa.cve_major_part"]
  relation := "poa.cve_major_part"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"part"⟩, none, some "cve_major"⟩]⟩
  expects := [⟨"cve_major", [("area", "cve"), ("check", "major")]⟩]
  cap := 64

/-- RULES.json, row 52. -/
def rule52 : EachRule where
  row :=
    { rule_id := "fold.cve-2023-2454.cve_2023_2454", profile := "pg-observed", schema_version := 1,
      phase := .parseBinding, priority := 1, source_order := 52, input_kind := ["poa.cve_2023_2454"],
      bindings := ["over"], selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.fold_part_cve20232454", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["poa.cve_2023_2454", "poa.cve_2023_2454"]
  relation := "poa.cve_2023_2454"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"part"⟩, none, some "cve_2023_2454"⟩]⟩
  expects := [⟨"cve_2023_2454", [("area", "cve"), ("obligation", "CVE-2023-2454")]⟩]
  cap := 64

/-- RULES.json, row 53. -/
def rule53 : EachRule where
  row :=
    { rule_id := "fold.cve-2023-2454.cve_major", profile := "pg-observed", schema_version := 1,
      phase := .parseBinding, priority := 1, source_order := 53, input_kind := ["poa.cve_major_part"],
      bindings := ["over"], selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.fold_part_cve20232454", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["poa.cve_major_part", "poa.cve_major_part"]
  relation := "poa.cve_major_part"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"part"⟩, none, some "cve_major"⟩]⟩
  expects := [⟨"cve_major", [("area", "cve"), ("check", "major")]⟩]
  cap := 64

/-- RULES.json, row 54. -/
def rule54 : EachRule where
  row :=
    { rule_id := "fold.cve-2023-39418.cve_2023_39418", profile := "pg-observed", schema_version := 1,
      phase := .parseBinding, priority := 1, source_order := 54, input_kind := ["poa.cve_2023_39418"],
      bindings := ["over"], selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.fold_part_cve202339418", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["poa.cve_2023_39418", "poa.cve_2023_39418"]
  relation := "poa.cve_2023_39418"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"part"⟩, none, some "cve_2023_39418"⟩]⟩
  expects := [⟨"cve_2023_39418", [("area", "cve"), ("obligation", "CVE-2023-39418")]⟩]
  cap := 64

/-- RULES.json, row 55. -/
def rule55 : EachRule where
  row :=
    { rule_id := "fold.cve-2023-39418.cve_major", profile := "pg-observed", schema_version := 1,
      phase := .parseBinding, priority := 1, source_order := 55, input_kind := ["poa.cve_major_part"],
      bindings := ["over"], selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.fold_part_cve202339418", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["poa.cve_major_part", "poa.cve_major_part"]
  relation := "poa.cve_major_part"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"part"⟩, none, some "cve_major"⟩]⟩
  expects := [⟨"cve_major", [("area", "cve"), ("check", "major")]⟩]
  cap := 64

/-- RULES.json, row 56. -/
def rule56 : EachRule where
  row :=
    { rule_id := "fold.cve-2023-5870.cve_2023_5870", profile := "pg-observed", schema_version := 1,
      phase := .parseBinding, priority := 1, source_order := 56, input_kind := ["poa.cve_2023_5870"],
      bindings := ["over"], selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.fold_part_cve20235870", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["poa.cve_2023_5870", "poa.cve_2023_5870"]
  relation := "poa.cve_2023_5870"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"part"⟩, none, some "cve_2023_5870"⟩]⟩
  expects := [⟨"cve_2023_5870", [("area", "cve"), ("obligation", "CVE-2023-5870")]⟩]
  cap := 64

/-- RULES.json, row 57. -/
def rule57 : EachRule where
  row :=
    { rule_id := "fold.cve-2023-5870.cve_major", profile := "pg-observed", schema_version := 1,
      phase := .parseBinding, priority := 1, source_order := 57, input_kind := ["poa.cve_major_part"],
      bindings := ["over"], selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.fold_part_cve20235870", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["poa.cve_major_part", "poa.cve_major_part"]
  relation := "poa.cve_major_part"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"part"⟩, none, some "cve_major"⟩]⟩
  expects := [⟨"cve_major", [("area", "cve"), ("check", "major")]⟩]
  cap := 64

/-- RULES.json, row 58. -/
def rule58 : EachRule where
  row :=
    { rule_id := "fold.cve-2024-0985.cve_2024_0985", profile := "pg-observed", schema_version := 1,
      phase := .parseBinding, priority := 1, source_order := 58, input_kind := ["poa.cve_2024_0985"],
      bindings := ["over"], selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.fold_part_cve20240985", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["poa.cve_2024_0985", "poa.cve_2024_0985"]
  relation := "poa.cve_2024_0985"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"part"⟩, none, some "cve_2024_0985"⟩]⟩
  expects := [⟨"cve_2024_0985", [("area", "cve"), ("obligation", "CVE-2024-0985")]⟩]
  cap := 64

/-- RULES.json, row 59. -/
def rule59 : EachRule where
  row :=
    { rule_id := "fold.cve-2024-0985.cve_major", profile := "pg-observed", schema_version := 1,
      phase := .parseBinding, priority := 1, source_order := 59, input_kind := ["poa.cve_major_part"],
      bindings := ["over"], selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.fold_part_cve20240985", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["poa.cve_major_part", "poa.cve_major_part"]
  relation := "poa.cve_major_part"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"part"⟩, none, some "cve_major"⟩]⟩
  expects := [⟨"cve_major", [("area", "cve"), ("check", "major")]⟩]
  cap := 64

/-- RULES.json, row 60. -/
def rule60 : EachRule where
  row :=
    { rule_id := "fold.cve-2024-10976.cve_2024_10976", profile := "pg-observed", schema_version := 1,
      phase := .parseBinding, priority := 1, source_order := 60, input_kind := ["poa.cve_2024_10976"],
      bindings := ["over"], selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.fold_part_cve202410976", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["poa.cve_2024_10976", "poa.cve_2024_10976"]
  relation := "poa.cve_2024_10976"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"part"⟩, none, some "cve_2024_10976"⟩]⟩
  expects := [⟨"cve_2024_10976", [("area", "cve"), ("obligation", "CVE-2024-10976")]⟩]
  cap := 64

/-- RULES.json, row 61. -/
def rule61 : EachRule where
  row :=
    { rule_id := "fold.cve-2024-10976.cve_major", profile := "pg-observed", schema_version := 1,
      phase := .parseBinding, priority := 1, source_order := 61, input_kind := ["poa.cve_major_part"],
      bindings := ["over"], selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.fold_part_cve202410976", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["poa.cve_major_part", "poa.cve_major_part"]
  relation := "poa.cve_major_part"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"part"⟩, none, some "cve_major"⟩]⟩
  expects := [⟨"cve_major", [("area", "cve"), ("check", "major")]⟩]
  cap := 64

/-- RULES.json, row 62. -/
def rule62 : EachRule where
  row :=
    { rule_id := "fold.cve-2025-8713.cve_2025_8713", profile := "pg-observed", schema_version := 1,
      phase := .parseBinding, priority := 1, source_order := 62, input_kind := ["poa.cve_2025_8713"],
      bindings := ["over"], selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.fold_part_cve20258713", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["poa.cve_2025_8713", "poa.cve_2025_8713"]
  relation := "poa.cve_2025_8713"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"part"⟩, none, some "cve_2025_8713"⟩]⟩
  expects := [⟨"cve_2025_8713", [("area", "cve"), ("obligation", "CVE-2025-8713")]⟩]
  cap := 64

/-- RULES.json, row 63. -/
def rule63 : EachRule where
  row :=
    { rule_id := "fold.cve-2025-8713.cve_major", profile := "pg-observed", schema_version := 1,
      phase := .parseBinding, priority := 1, source_order := 63, input_kind := ["poa.cve_major_part"],
      bindings := ["over"], selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.fold_part_cve20258713", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["poa.cve_major_part", "poa.cve_major_part"]
  relation := "poa.cve_major_part"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"part"⟩, none, some "cve_major"⟩]⟩
  expects := [⟨"cve_major", [("area", "cve"), ("check", "major")]⟩]
  cap := 64

/-- RULES.json, row 64. -/
def rule64 : EachRule where
  row :=
    { rule_id := "fold.cve-2026-14666.cve_2026_14666", profile := "pg-observed", schema_version := 1,
      phase := .parseBinding, priority := 1, source_order := 64, input_kind := ["poa.cve_2026_14666"],
      bindings := ["over"], selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.fold_part_cve202614666", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["poa.cve_2026_14666", "poa.cve_2026_14666"]
  relation := "poa.cve_2026_14666"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"part"⟩, none, some "cve_2026_14666"⟩]⟩
  expects := [⟨"cve_2026_14666", [("area", "cve"), ("obligation", "CVE-2026-14666")]⟩]
  cap := 64

/-- RULES.json, row 65. -/
def rule65 : EachRule where
  row :=
    { rule_id := "fold.cve-2026-14666.cve_major", profile := "pg-observed", schema_version := 1,
      phase := .parseBinding, priority := 1, source_order := 65, input_kind := ["poa.cve_major_part"],
      bindings := ["over"], selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.fold_part_cve202614666", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["poa.cve_major_part", "poa.cve_major_part"]
  relation := "poa.cve_major_part"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"part"⟩, none, some "cve_major"⟩]⟩
  expects := [⟨"cve_major", [("area", "cve"), ("check", "major")]⟩]
  cap := 64

/-- RULES.json, row 66. -/
def rule66 : EachRule where
  row :=
    { rule_id := "fold.cve-2026-14672.cve_2026_14672", profile := "pg-observed", schema_version := 1,
      phase := .parseBinding, priority := 1, source_order := 66, input_kind := ["poa.cve_2026_14672"],
      bindings := ["over"], selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.fold_part_cve202614672", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["poa.cve_2026_14672", "poa.cve_2026_14672"]
  relation := "poa.cve_2026_14672"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"part"⟩, none, some "cve_2026_14672"⟩]⟩
  expects := [⟨"cve_2026_14672", [("area", "cve"), ("obligation", "CVE-2026-14672")]⟩]
  cap := 64

/-- RULES.json, row 67. -/
def rule67 : EachRule where
  row :=
    { rule_id := "fold.cve-2026-14672.cve_major", profile := "pg-observed", schema_version := 1,
      phase := .parseBinding, priority := 1, source_order := 67, input_kind := ["poa.cve_major_part"],
      bindings := ["over"], selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.fold_part_cve202614672", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["poa.cve_major_part", "poa.cve_major_part"]
  relation := "poa.cve_major_part"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"part"⟩, none, some "cve_major"⟩]⟩
  expects := [⟨"cve_major", [("area", "cve"), ("check", "major")]⟩]
  cap := 64

/-- RULES.json, row 68. -/
def rule68 : EachRule where
  row :=
    { rule_id := "fold.cve-2026-14673.cve_2026_14673", profile := "pg-observed", schema_version := 1,
      phase := .parseBinding, priority := 1, source_order := 68, input_kind := ["poa.cve_2026_14673"],
      bindings := ["over"], selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.fold_part_cve202614673", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["poa.cve_2026_14673", "poa.cve_2026_14673"]
  relation := "poa.cve_2026_14673"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"part"⟩, none, some "cve_2026_14673"⟩]⟩
  expects := [⟨"cve_2026_14673", [("area", "cve"), ("obligation", "CVE-2026-14673")]⟩]
  cap := 64

/-- RULES.json, row 69. -/
def rule69 : EachRule where
  row :=
    { rule_id := "fold.cve-2026-14673.cve_major", profile := "pg-observed", schema_version := 1,
      phase := .parseBinding, priority := 1, source_order := 69, input_kind := ["poa.cve_major_part"],
      bindings := ["over"], selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.fold_part_cve202614673", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["poa.cve_major_part", "poa.cve_major_part"]
  relation := "poa.cve_major_part"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"part"⟩, none, some "cve_major"⟩]⟩
  expects := [⟨"cve_major", [("area", "cve"), ("check", "major")]⟩]
  cap := 64

/-- RULES.json, row 70. -/
def rule70 : EachRule where
  row :=
    { rule_id := "fold.cve-2026-14681.cve_2026_14681", profile := "pg-observed", schema_version := 1,
      phase := .parseBinding, priority := 1, source_order := 70, input_kind := ["poa.cve_2026_14681"],
      bindings := ["over"], selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.fold_part_cve202614681", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["poa.cve_2026_14681", "poa.cve_2026_14681"]
  relation := "poa.cve_2026_14681"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"part"⟩, none, some "cve_2026_14681"⟩]⟩
  expects := [⟨"cve_2026_14681", [("area", "cve"), ("obligation", "CVE-2026-14681")]⟩]
  cap := 64

/-- RULES.json, row 71. -/
def rule71 : EachRule where
  row :=
    { rule_id := "fold.cve-2026-14681.cve_major", profile := "pg-observed", schema_version := 1,
      phase := .parseBinding, priority := 1, source_order := 71, input_kind := ["poa.cve_major_part"],
      bindings := ["over"], selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.fold_part_cve202614681", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["poa.cve_major_part", "poa.cve_major_part"]
  relation := "poa.cve_major_part"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"part"⟩, none, some "cve_major"⟩]⟩
  expects := [⟨"cve_major", [("area", "cve"), ("check", "major")]⟩]
  cap := 64

/-- RULES.json, row 72. -/
def rule72 : EachRule where
  row :=
    { rule_id := "fold.cve-2026-6471.cve_2026_6471", profile := "pg-observed", schema_version := 1,
      phase := .parseBinding, priority := 1, source_order := 72, input_kind := ["poa.cve_2026_6471"],
      bindings := ["over"], selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.fold_part_cve20266471", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["poa.cve_2026_6471", "poa.cve_2026_6471"]
  relation := "poa.cve_2026_6471"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"part"⟩, none, some "cve_2026_6471"⟩]⟩
  expects := [⟨"cve_2026_6471", [("area", "cve"), ("obligation", "CVE-2026-6471")]⟩]
  cap := 64

/-- RULES.json, row 73. -/
def rule73 : EachRule where
  row :=
    { rule_id := "fold.cve-2026-6471.cve_major", profile := "pg-observed", schema_version := 1,
      phase := .parseBinding, priority := 1, source_order := 73, input_kind := ["poa.cve_major_part"],
      bindings := ["over"], selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.fold_part_cve20266471", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["poa.cve_major_part", "poa.cve_major_part"]
  relation := "poa.cve_major_part"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"part"⟩, none, some "cve_major"⟩]⟩
  expects := [⟨"cve_major", [("area", "cve"), ("check", "major")]⟩]
  cap := 64

/-- RULES.json, row 74. -/
def rule74 : EachRule where
  row :=
    { rule_id := "fold.cve-2026-14676.cve_2026_14676", profile := "pg-observed", schema_version := 1,
      phase := .parseBinding, priority := 1, source_order := 74, input_kind := ["poa.cve_2026_14676"],
      bindings := ["over"], selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.fold_part_cve202614676", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["poa.cve_2026_14676", "poa.cve_2026_14676"]
  relation := "poa.cve_2026_14676"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"part"⟩, none, some "cve_2026_14676"⟩]⟩
  expects := [⟨"cve_2026_14676", [("area", "cve"), ("obligation", "CVE-2026-14676")]⟩]
  cap := 64

/-- RULES.json, row 75. -/
def rule75 : EachRule where
  row :=
    { rule_id := "fold.cve-2026-14676.cve_major", profile := "pg-observed", schema_version := 1,
      phase := .parseBinding, priority := 1, source_order := 75, input_kind := ["poa.cve_major_part"],
      bindings := ["over"], selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.fold_part_cve202614676", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["poa.cve_major_part", "poa.cve_major_part"]
  relation := "poa.cve_major_part"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"part"⟩, none, some "cve_major"⟩]⟩
  expects := [⟨"cve_major", [("area", "cve"), ("check", "major")]⟩]
  cap := 64

/-- RULES.json, row 76. -/
def rule76 : EachRule where
  row :=
    { rule_id := "fold.cve-2021-23214.cve_2021_23214", profile := "pg-observed", schema_version := 1,
      phase := .parseBinding, priority := 1, source_order := 76, input_kind := ["poa.cve_2021_23214"],
      bindings := ["over"], selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.fold_part_cve202123214", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["poa.cve_2021_23214", "poa.cve_2021_23214"]
  relation := "poa.cve_2021_23214"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"part"⟩, none, some "cve_2021_23214"⟩]⟩
  expects := [⟨"cve_2021_23214", [("area", "cve"), ("obligation", "CVE-2021-23214")]⟩]
  cap := 64

/-- RULES.json, row 77. -/
def rule77 : EachRule where
  row :=
    { rule_id := "fold.cve-2021-23214.cve_major", profile := "pg-observed", schema_version := 1,
      phase := .parseBinding, priority := 1, source_order := 77, input_kind := ["poa.cve_major_part"],
      bindings := ["over"], selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.fold_part_cve202123214", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["poa.cve_major_part", "poa.cve_major_part"]
  relation := "poa.cve_major_part"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"part"⟩, none, some "cve_major"⟩]⟩
  expects := [⟨"cve_major", [("area", "cve"), ("check", "major")]⟩]
  cap := 64

/-- RULES.json, row 78. -/
def rule78 : EachRule where
  row :=
    { rule_id := "fold.cve-2026-2006.cve_2026_2006", profile := "pg-observed", schema_version := 1,
      phase := .parseBinding, priority := 1, source_order := 78, input_kind := ["poa.cve_2026_2006"],
      bindings := ["over"], selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.fold_part_cve20262006", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["poa.cve_2026_2006", "poa.cve_2026_2006"]
  relation := "poa.cve_2026_2006"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"part"⟩, none, some "cve_2026_2006"⟩]⟩
  expects := [⟨"cve_2026_2006", [("area", "cve"), ("obligation", "CVE-2026-2006")]⟩]
  cap := 64

/-- RULES.json, row 79. -/
def rule79 : EachRule where
  row :=
    { rule_id := "fold.cve-2026-2006.cve_major", profile := "pg-observed", schema_version := 1,
      phase := .parseBinding, priority := 1, source_order := 79, input_kind := ["poa.cve_major_part"],
      bindings := ["over"], selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.fold_part_cve20262006", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["poa.cve_major_part", "poa.cve_major_part"]
  relation := "poa.cve_major_part"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"part"⟩, none, some "cve_major"⟩]⟩
  expects := [⟨"cve_major", [("area", "cve"), ("check", "major")]⟩]
  cap := 64

/-- RULES.json, row 80. -/
def rule80 : EachRule where
  row :=
    { rule_id := "fold.cve-2026-2003.cve_2026_2003", profile := "pg-observed", schema_version := 1,
      phase := .parseBinding, priority := 1, source_order := 80, input_kind := ["poa.cve_2026_2003"],
      bindings := ["over"], selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.fold_part_cve20262003", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["poa.cve_2026_2003", "poa.cve_2026_2003"]
  relation := "poa.cve_2026_2003"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"part"⟩, none, some "cve_2026_2003"⟩]⟩
  expects := [⟨"cve_2026_2003", [("area", "cve"), ("obligation", "CVE-2026-2003")]⟩]
  cap := 64

/-- RULES.json, row 81. -/
def rule81 : EachRule where
  row :=
    { rule_id := "fold.cve-2026-2003.cve_major", profile := "pg-observed", schema_version := 1,
      phase := .parseBinding, priority := 1, source_order := 81, input_kind := ["poa.cve_major_part"],
      bindings := ["over"], selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.fold_part_cve20262003", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["poa.cve_major_part", "poa.cve_major_part"]
  relation := "poa.cve_major_part"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"part"⟩, none, some "cve_major"⟩]⟩
  expects := [⟨"cve_major", [("area", "cve"), ("check", "major")]⟩]
  cap := 64

/-- RULES.json, row 82. -/
def rule82 : EachRule where
  row :=
    { rule_id := "fold.cve-2025-4207.cve_2025_4207", profile := "pg-observed", schema_version := 1,
      phase := .parseBinding, priority := 1, source_order := 82, input_kind := ["poa.cve_2025_4207"],
      bindings := ["over"], selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.fold_part_cve20254207", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["poa.cve_2025_4207", "poa.cve_2025_4207"]
  relation := "poa.cve_2025_4207"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"part"⟩, none, some "cve_2025_4207"⟩]⟩
  expects := [⟨"cve_2025_4207", [("area", "cve"), ("obligation", "CVE-2025-4207")]⟩]
  cap := 64

/-- RULES.json, row 83. -/
def rule83 : EachRule where
  row :=
    { rule_id := "fold.cve-2025-4207.cve_major", profile := "pg-observed", schema_version := 1,
      phase := .parseBinding, priority := 1, source_order := 83, input_kind := ["poa.cve_major_part"],
      bindings := ["over"], selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.fold_part_cve20254207", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["poa.cve_major_part", "poa.cve_major_part"]
  relation := "poa.cve_major_part"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"part"⟩, none, some "cve_major"⟩]⟩
  expects := [⟨"cve_major", [("area", "cve"), ("check", "major")]⟩]
  cap := 64

/-- RULES.json, row 84. -/
def rule84 : EachRule where
  row :=
    { rule_id := "fold.cve-2023-5869.cve_2023_5869", profile := "pg-observed", schema_version := 1,
      phase := .parseBinding, priority := 1, source_order := 84, input_kind := ["poa.cve_2023_5869"],
      bindings := ["over"], selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.fold_part_cve20235869", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["poa.cve_2023_5869", "poa.cve_2023_5869"]
  relation := "poa.cve_2023_5869"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"part"⟩, none, some "cve_2023_5869"⟩]⟩
  expects := [⟨"cve_2023_5869", [("area", "cve"), ("obligation", "CVE-2023-5869")]⟩]
  cap := 64

/-- RULES.json, row 85. -/
def rule85 : EachRule where
  row :=
    { rule_id := "fold.cve-2023-5869.cve_major", profile := "pg-observed", schema_version := 1,
      phase := .parseBinding, priority := 1, source_order := 85, input_kind := ["poa.cve_major_part"],
      bindings := ["over"], selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.fold_part_cve20235869", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["poa.cve_major_part", "poa.cve_major_part"]
  relation := "poa.cve_major_part"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"part"⟩, none, some "cve_major"⟩]⟩
  expects := [⟨"cve_major", [("area", "cve"), ("check", "major")]⟩]
  cap := 64

/-- RULES.json, row 86. -/
def rule86 : EachRule where
  row :=
    { rule_id := "fold.cve-2023-5868.cve_2023_5868", profile := "pg-observed", schema_version := 1,
      phase := .parseBinding, priority := 1, source_order := 86, input_kind := ["poa.cve_2023_5868"],
      bindings := ["over"], selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.fold_part_cve20235868", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["poa.cve_2023_5868", "poa.cve_2023_5868"]
  relation := "poa.cve_2023_5868"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"part"⟩, none, some "cve_2023_5868"⟩]⟩
  expects := [⟨"cve_2023_5868", [("area", "cve"), ("obligation", "CVE-2023-5868")]⟩]
  cap := 64

/-- RULES.json, row 87. -/
def rule87 : EachRule where
  row :=
    { rule_id := "fold.cve-2023-5868.cve_major", profile := "pg-observed", schema_version := 1,
      phase := .parseBinding, priority := 1, source_order := 87, input_kind := ["poa.cve_major_part"],
      bindings := ["over"], selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.fold_part_cve20235868", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["poa.cve_major_part", "poa.cve_major_part"]
  relation := "poa.cve_major_part"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"part"⟩, none, some "cve_major"⟩]⟩
  expects := [⟨"cve_major", [("area", "cve"), ("check", "major")]⟩]
  cap := 64

/-- RULES.json, row 88. -/
def rule88 : EachRule where
  row :=
    { rule_id := "fold.cve-2026-2007.cve_2026_2007", profile := "pg-observed", schema_version := 1,
      phase := .parseBinding, priority := 1, source_order := 88, input_kind := ["poa.cve_2026_2007"],
      bindings := ["over"], selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.fold_part_cve20262007", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["poa.cve_2026_2007", "poa.cve_2026_2007"]
  relation := "poa.cve_2026_2007"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"part"⟩, none, some "cve_2026_2007"⟩]⟩
  expects := [⟨"cve_2026_2007", [("area", "cve"), ("obligation", "CVE-2026-2007")]⟩]
  cap := 64

/-- RULES.json, row 89. -/
def rule89 : EachRule where
  row :=
    { rule_id := "fold.cve-2026-2007.cve_major", profile := "pg-observed", schema_version := 1,
      phase := .parseBinding, priority := 1, source_order := 89, input_kind := ["poa.cve_major_part"],
      bindings := ["over"], selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.fold_part_cve20262007", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["poa.cve_major_part", "poa.cve_major_part"]
  relation := "poa.cve_major_part"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"part"⟩, none, some "cve_major"⟩]⟩
  expects := [⟨"cve_major", [("area", "cve"), ("check", "major")]⟩]
  cap := 64

/-- RULES.json, row 90. -/
def rule90 : EachRule where
  row :=
    { rule_id := "fold.cve-2026-2004.cve_2026_2004", profile := "pg-observed", schema_version := 1,
      phase := .parseBinding, priority := 1, source_order := 90, input_kind := ["poa.cve_2026_2004"],
      bindings := ["over"], selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.fold_part_cve20262004", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["poa.cve_2026_2004", "poa.cve_2026_2004"]
  relation := "poa.cve_2026_2004"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"part"⟩, none, some "cve_2026_2004"⟩]⟩
  expects := [⟨"cve_2026_2004", [("area", "cve"), ("obligation", "CVE-2026-2004")]⟩]
  cap := 64

/-- RULES.json, row 91. -/
def rule91 : EachRule where
  row :=
    { rule_id := "fold.cve-2026-2004.cve_major", profile := "pg-observed", schema_version := 1,
      phase := .parseBinding, priority := 1, source_order := 91, input_kind := ["poa.cve_major_part"],
      bindings := ["over"], selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.fold_part_cve20262004", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["poa.cve_major_part", "poa.cve_major_part"]
  relation := "poa.cve_major_part"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"part"⟩, none, some "cve_major"⟩]⟩
  expects := [⟨"cve_major", [("area", "cve"), ("check", "major")]⟩]
  cap := 64

/-- RULES.json, row 92. -/
def rule92 : EachRule where
  row :=
    { rule_id := "fold.cve-2025-12817.cve_2025_12817", profile := "pg-observed", schema_version := 1,
      phase := .parseBinding, priority := 1, source_order := 92, input_kind := ["poa.cve_2025_12817"],
      bindings := ["over"], selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.fold_part_cve202512817", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["poa.cve_2025_12817", "poa.cve_2025_12817"]
  relation := "poa.cve_2025_12817"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"part"⟩, none, some "cve_2025_12817"⟩]⟩
  expects := [⟨"cve_2025_12817", [("area", "cve"), ("obligation", "CVE-2025-12817")]⟩]
  cap := 64

/-- RULES.json, row 93. -/
def rule93 : EachRule where
  row :=
    { rule_id := "fold.cve-2025-12817.cve_major", profile := "pg-observed", schema_version := 1,
      phase := .parseBinding, priority := 1, source_order := 93, input_kind := ["poa.cve_major_part"],
      bindings := ["over"], selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.fold_part_cve202512817", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["poa.cve_major_part", "poa.cve_major_part"]
  relation := "poa.cve_major_part"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"part"⟩, none, some "cve_major"⟩]⟩
  expects := [⟨"cve_major", [("area", "cve"), ("check", "major")]⟩]
  cap := 64

/-- RULES.json, row 94. -/
def rule94 : EachRule where
  row :=
    { rule_id := "fold.cve-2023-39417.cve_2023_39417", profile := "pg-observed", schema_version := 1,
      phase := .parseBinding, priority := 1, source_order := 94, input_kind := ["poa.cve_2023_39417"],
      bindings := ["over"], selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.fold_part_cve202339417", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["poa.cve_2023_39417", "poa.cve_2023_39417"]
  relation := "poa.cve_2023_39417"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"part"⟩, none, some "cve_2023_39417"⟩]⟩
  expects := [⟨"cve_2023_39417", [("area", "cve"), ("obligation", "CVE-2023-39417")]⟩]
  cap := 64

/-- RULES.json, row 95. -/
def rule95 : EachRule where
  row :=
    { rule_id := "fold.cve-2023-39417.cve_major", profile := "pg-observed", schema_version := 1,
      phase := .parseBinding, priority := 1, source_order := 95, input_kind := ["poa.cve_major_part"],
      bindings := ["over"], selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.fold_part_cve202339417", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["poa.cve_major_part", "poa.cve_major_part"]
  relation := "poa.cve_major_part"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"part"⟩, none, some "cve_major"⟩]⟩
  expects := [⟨"cve_major", [("area", "cve"), ("check", "major")]⟩]
  cap := 64

/-- RULES.json, row 96. -/
def rule96 : EachRule where
  row :=
    { rule_id := "fold.cve-2024-10979.cve_2024_10979", profile := "pg-observed", schema_version := 1,
      phase := .parseBinding, priority := 1, source_order := 96, input_kind := ["poa.cve_2024_10979"],
      bindings := ["over"], selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.fold_part_cve202410979", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["poa.cve_2024_10979", "poa.cve_2024_10979"]
  relation := "poa.cve_2024_10979"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"part"⟩, none, some "cve_2024_10979"⟩]⟩
  expects := [⟨"cve_2024_10979", [("area", "cve"), ("obligation", "CVE-2024-10979")]⟩]
  cap := 64

/-- RULES.json, row 97. -/
def rule97 : EachRule where
  row :=
    { rule_id := "fold.cve-2024-10979.cve_major", profile := "pg-observed", schema_version := 1,
      phase := .parseBinding, priority := 1, source_order := 97, input_kind := ["poa.cve_major_part"],
      bindings := ["over"], selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.fold_part_cve202410979", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["poa.cve_major_part", "poa.cve_major_part"]
  relation := "poa.cve_major_part"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"part"⟩, none, some "cve_major"⟩]⟩
  expects := [⟨"cve_major", [("area", "cve"), ("check", "major")]⟩]
  cap := 64

/-- RULES.json, row 98. -/
def rule98 : EachRule where
  row :=
    { rule_id := "fold.cve-2026-14670.cve_2026_14670", profile := "pg-observed", schema_version := 1,
      phase := .parseBinding, priority := 1, source_order := 98, input_kind := ["poa.cve_2026_14670"],
      bindings := ["over"], selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.fold_part_cve202614670", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["poa.cve_2026_14670", "poa.cve_2026_14670"]
  relation := "poa.cve_2026_14670"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"part"⟩, none, some "cve_2026_14670"⟩]⟩
  expects := [⟨"cve_2026_14670", [("area", "cve"), ("obligation", "CVE-2026-14670")]⟩]
  cap := 64

/-- RULES.json, row 99. -/
def rule99 : EachRule where
  row :=
    { rule_id := "fold.cve-2026-14670.cve_major", profile := "pg-observed", schema_version := 1,
      phase := .parseBinding, priority := 1, source_order := 99, input_kind := ["poa.cve_major_part"],
      bindings := ["over"], selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.fold_part_cve202614670", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["poa.cve_major_part", "poa.cve_major_part"]
  relation := "poa.cve_major_part"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"part"⟩, none, some "cve_major"⟩]⟩
  expects := [⟨"cve_major", [("area", "cve"), ("check", "major")]⟩]
  cap := 64

/-- RULES.json, row 100. -/
def rule100 : EachRule where
  row :=
    { rule_id := "fold.cve-2024-4317.cve_2024_4317", profile := "pg-observed", schema_version := 1,
      phase := .parseBinding, priority := 1, source_order := 100, input_kind := ["poa.cve_2024_4317"],
      bindings := ["over"], selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.fold_part_cve20244317", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["poa.cve_2024_4317", "poa.cve_2024_4317"]
  relation := "poa.cve_2024_4317"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"part"⟩, none, some "cve_2024_4317"⟩]⟩
  expects := [⟨"cve_2024_4317", [("area", "cve"), ("obligation", "CVE-2024-4317")]⟩]
  cap := 64

/-- RULES.json, row 101. -/
def rule101 : EachRule where
  row :=
    { rule_id := "fold.cve-2024-4317.cve_major", profile := "pg-observed", schema_version := 1,
      phase := .parseBinding, priority := 1, source_order := 101, input_kind := ["poa.cve_major_part"],
      bindings := ["over"], selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.fold_part_cve20244317", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["poa.cve_major_part", "poa.cve_major_part"]
  relation := "poa.cve_major_part"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"part"⟩, none, some "cve_major"⟩]⟩
  expects := [⟨"cve_major", [("area", "cve"), ("check", "major")]⟩]
  cap := 64

/-- RULES.json, row 102. -/
def rule102 : EachRule where
  row :=
    { rule_id := "fold.cve-2026-6469.cve_2026_6469", profile := "pg-observed", schema_version := 1,
      phase := .parseBinding, priority := 1, source_order := 102, input_kind := ["poa.cve_2026_6469"],
      bindings := ["over"], selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.fold_part_cve20266469", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["poa.cve_2026_6469", "poa.cve_2026_6469"]
  relation := "poa.cve_2026_6469"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"part"⟩, none, some "cve_2026_6469"⟩]⟩
  expects := [⟨"cve_2026_6469", [("area", "cve"), ("obligation", "CVE-2026-6469")]⟩]
  cap := 64

/-- RULES.json, row 103. -/
def rule103 : EachRule where
  row :=
    { rule_id := "fold.cve-2026-6469.cve_major", profile := "pg-observed", schema_version := 1,
      phase := .parseBinding, priority := 1, source_order := 103, input_kind := ["poa.cve_major_part"],
      bindings := ["over"], selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.fold_part_cve20266469", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["poa.cve_major_part", "poa.cve_major_part"]
  relation := "poa.cve_major_part"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"part"⟩, none, some "cve_major"⟩]⟩
  expects := [⟨"cve_major", [("area", "cve"), ("check", "major")]⟩]
  cap := 64

/-- RULES.json, row 104. -/
def rule104 : EachRule where
  row :=
    { rule_id := "fold.cve-2026-14677.cve_2026_14677", profile := "pg-observed", schema_version := 1,
      phase := .parseBinding, priority := 1, source_order := 104, input_kind := ["poa.cve_2026_14677"],
      bindings := ["over"], selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.fold_part_cve202614677", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["poa.cve_2026_14677", "poa.cve_2026_14677"]
  relation := "poa.cve_2026_14677"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"part"⟩, none, some "cve_2026_14677"⟩]⟩
  expects := [⟨"cve_2026_14677", [("area", "cve"), ("obligation", "CVE-2026-14677")]⟩]
  cap := 64

/-- RULES.json, row 105. -/
def rule105 : EachRule where
  row :=
    { rule_id := "fold.cve-2026-14677.cve_major", profile := "pg-observed", schema_version := 1,
      phase := .parseBinding, priority := 1, source_order := 105, input_kind := ["poa.cve_major_part"],
      bindings := ["over"], selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.fold_part_cve202614677", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["poa.cve_major_part", "poa.cve_major_part"]
  relation := "poa.cve_major_part"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"part"⟩, none, some "cve_major"⟩]⟩
  expects := [⟨"cve_major", [("area", "cve"), ("check", "major")]⟩]
  cap := 64

/-- RULES.json, row 106. -/
def rule106 : EachRule where
  row :=
    { rule_id := "fold.cve-2026-6470.cve_2026_6470", profile := "pg-observed", schema_version := 1,
      phase := .parseBinding, priority := 1, source_order := 106, input_kind := ["poa.cve_2026_6470"],
      bindings := ["over"], selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.fold_part_cve20266470", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["poa.cve_2026_6470", "poa.cve_2026_6470"]
  relation := "poa.cve_2026_6470"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"part"⟩, none, some "cve_2026_6470"⟩]⟩
  expects := [⟨"cve_2026_6470", [("area", "cve"), ("obligation", "CVE-2026-6470")]⟩]
  cap := 64

/-- RULES.json, row 107. -/
def rule107 : EachRule where
  row :=
    { rule_id := "fold.cve-2026-6470.cve_major", profile := "pg-observed", schema_version := 1,
      phase := .parseBinding, priority := 1, source_order := 107, input_kind := ["poa.cve_major_part"],
      bindings := ["over"], selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.fold_part_cve20266470", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["poa.cve_major_part", "poa.cve_major_part"]
  relation := "poa.cve_major_part"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"part"⟩, none, some "cve_major"⟩]⟩
  expects := [⟨"cve_major", [("area", "cve"), ("check", "major")]⟩]
  cap := 64

/-- RULES.json, row 108. -/
def rule108 : EachRule where
  row :=
    { rule_id := "fold.cve-2025-8715.cve_2025_8715", profile := "pg-observed", schema_version := 1,
      phase := .parseBinding, priority := 1, source_order := 108, input_kind := ["poa.cve_2025_8715"],
      bindings := ["over"], selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.fold_part_cve20258715", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["poa.cve_2025_8715", "poa.cve_2025_8715"]
  relation := "poa.cve_2025_8715"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"part"⟩, none, some "cve_2025_8715"⟩]⟩
  expects := [⟨"cve_2025_8715", [("area", "cve"), ("obligation", "CVE-2025-8715")]⟩]
  cap := 64

/-- RULES.json, row 109. -/
def rule109 : EachRule where
  row :=
    { rule_id := "fold.cve-2025-8715.cve_major", profile := "pg-observed", schema_version := 1,
      phase := .parseBinding, priority := 1, source_order := 109, input_kind := ["poa.cve_major_part"],
      bindings := ["over"], selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.fold_part_cve20258715", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["poa.cve_major_part", "poa.cve_major_part"]
  relation := "poa.cve_major_part"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"part"⟩, none, some "cve_major"⟩]⟩
  expects := [⟨"cve_major", [("area", "cve"), ("check", "major")]⟩]
  cap := 64

/-- RULES.json, row 110. -/
def rule110 : EachRule where
  row :=
    { rule_id := "fold.su-4-ob.su4", profile := "pg-observed", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 110, input_kind := ["poa.su4"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.fold_part_su4ob", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["poa.su4", "poa.su4"]
  relation := "poa.su4"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"part"⟩, none, some "su4"⟩]⟩
  expects := [⟨"su4", [("area", "m7"), ("obligation", "SU-4-OB")]⟩]
  cap := 64

/-- RULES.json, row 111. -/
def rule111 : EachRule where
  row :=
    { rule_id := "fold.su-4-ob.su4_doc", profile := "pg-observed", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 111, input_kind := ["poa.su4_part_doc"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.fold_part_su4ob", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["poa.su4_part_doc", "poa.su4_part_doc"]
  relation := "poa.su4_part_doc"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"part"⟩, none, some "su4_doc"⟩]⟩
  expects := [⟨"su4p_doc", [("area", "m7"), ("check", "memberships")]⟩]
  cap := 64

/-- RULES.json, row 112. -/
def rule112 : EachRule where
  row :=
    { rule_id := "fold.rep-2-ob.rep2", profile := "pg-observed", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 112, input_kind := ["poa.rep2"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.fold_part_rep2ob", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["poa.rep2", "poa.rep2"]
  relation := "poa.rep2"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"part"⟩, none, some "rep2"⟩]⟩
  expects := [⟨"rep2", [("area", "repl"), ("obligation", "REP-2-OB")]⟩]
  cap := 64

/-- RULES.json, row 113. -/
def rule113 : EachRule where
  row :=
    { rule_id := "fold.rep-2-ob.admission", profile := "pg-observed", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 113, input_kind := ["poa.admission_part"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.fold_part_rep2ob", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["poa.admission_part", "poa.admission_part"]
  relation := "poa.admission_part"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"part"⟩, none, some "admission"⟩]⟩
  expects := [⟨"admission", [("area", "all"), ("check", "admission")]⟩]
  cap := 64

/-- RULES.json, row 114. -/
def rule114 : EachRule where
  row :=
    { rule_id := "fold.rep-2-ob.cve_major", profile := "pg-observed", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 114, input_kind := ["poa.cve_major_part"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.fold_part_rep2ob", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["poa.cve_major_part", "poa.cve_major_part"]
  relation := "poa.cve_major_part"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"part"⟩, none, some "cve_major"⟩]⟩
  expects := [⟨"cve_major", [("area", "cve"), ("check", "major")]⟩]
  cap := 64

/-- RULES.json, row 115. -/
def rule115 : EachRule where
  row :=
    { rule_id := "fold.lr-2-ob.lr2", profile := "pg-observed", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 115, input_kind := ["poa.lr2"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.fold_part_lr2ob", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["poa.lr2", "poa.lr2"]
  relation := "poa.lr2"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"part"⟩, none, some "lr2"⟩]⟩
  expects := [⟨"lr2", [("area", "repl"), ("obligation", "LR-2-OB")]⟩]
  cap := 64

/-- RULES.json, row 116. -/
def rule116 : EachRule where
  row :=
    { rule_id := "fold.lr-2-ob.admission", profile := "pg-observed", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 116, input_kind := ["poa.admission_part"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.fold_part_lr2ob", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["poa.admission_part", "poa.admission_part"]
  relation := "poa.admission_part"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"part"⟩, none, some "admission"⟩]⟩
  expects := [⟨"admission", [("area", "all"), ("check", "admission")]⟩]
  cap := 64

/-- RULES.json, row 117. -/
def rule117 : EachRule where
  row :=
    { rule_id := "fold.lr-2-ob.cve_major", profile := "pg-observed", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 117, input_kind := ["poa.cve_major_part"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.fold_part_lr2ob", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["poa.cve_major_part", "poa.cve_major_part"]
  relation := "poa.cve_major_part"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"part"⟩, none, some "cve_major"⟩]⟩
  expects := [⟨"cve_major", [("area", "cve"), ("check", "major")]⟩]
  cap := 64

/-- RULES.json, row 118. -/
def rule118 : EachRule where
  row :=
    { rule_id := "fold.lr-2-apply-ob.lr2_apply", profile := "pg-observed", schema_version := 1,
      phase := .parseBinding, priority := 1, source_order := 118, input_kind := ["poa.lr2_apply"],
      bindings := ["over"], selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.fold_part_lr2applyob", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["poa.lr2_apply", "poa.lr2_apply"]
  relation := "poa.lr2_apply"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"part"⟩, none, some "lr2_apply"⟩]⟩
  expects := [⟨"lr2_apply", [("area", "repl"), ("obligation", "LR-2-APPLY-OB")]⟩]
  cap := 64

/-- RULES.json, row 119. -/
def rule119 : EachRule where
  row :=
    { rule_id := "fold.lr-2-apply-ob.admission", profile := "pg-observed", schema_version := 1,
      phase := .parseBinding, priority := 1, source_order := 119, input_kind := ["poa.admission_part"],
      bindings := ["over"], selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.fold_part_lr2applyob", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["poa.admission_part", "poa.admission_part"]
  relation := "poa.admission_part"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"part"⟩, none, some "admission"⟩]⟩
  expects := [⟨"admission", [("area", "all"), ("check", "admission")]⟩]
  cap := 64

/-- RULES.json, row 120. -/
def rule120 : EachRule where
  row :=
    { rule_id := "fold.lr-2-apply-ob.cve_major", profile := "pg-observed", schema_version := 1,
      phase := .parseBinding, priority := 1, source_order := 120, input_kind := ["poa.cve_major_part"],
      bindings := ["over"], selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.fold_part_lr2applyob", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["poa.cve_major_part", "poa.cve_major_part"]
  relation := "poa.cve_major_part"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"part"⟩, none, some "cve_major"⟩]⟩
  expects := [⟨"cve_major", [("area", "cve"), ("check", "major")]⟩]
  cap := 64

/-- RULES.json, row 121. -/
def rule121 : EachRule where
  row :=
    { rule_id := "fold.lr-3-ob.lr3", profile := "pg-observed", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 121, input_kind := ["poa.lr3"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.fold_part_lr3ob", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["poa.lr3", "poa.lr3"]
  relation := "poa.lr3"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"part"⟩, none, some "lr3"⟩]⟩
  expects := [⟨"lr3", [("area", "repl"), ("obligation", "LR-3-OB")]⟩]
  cap := 64

/-- RULES.json, row 122. -/
def rule122 : EachRule where
  row :=
    { rule_id := "fold.lr-3-ob.admission", profile := "pg-observed", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 122, input_kind := ["poa.admission_part"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.fold_part_lr3ob", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["poa.admission_part", "poa.admission_part"]
  relation := "poa.admission_part"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"part"⟩, none, some "admission"⟩]⟩
  expects := [⟨"admission", [("area", "all"), ("check", "admission")]⟩]
  cap := 64

/-- RULES.json, row 123. -/
def rule123 : EachRule where
  row :=
    { rule_id := "fold.lr-3-ob.cve_major", profile := "pg-observed", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 123, input_kind := ["poa.cve_major_part"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.fold_part_lr3ob", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["poa.cve_major_part", "poa.cve_major_part"]
  relation := "poa.cve_major_part"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"part"⟩, none, some "cve_major"⟩]⟩
  expects := [⟨"cve_major", [("area", "cve"), ("check", "major")]⟩]
  cap := 64

/-- RULES.json, row 124. -/
def rule124 : EachRule where
  row :=
    { rule_id := "fold.lr-4-ob.lr4", profile := "pg-observed", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 124, input_kind := ["poa.lr4"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.fold_part_lr4ob", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["poa.lr4", "poa.lr4"]
  relation := "poa.lr4"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"part"⟩, none, some "lr4"⟩]⟩
  expects := [⟨"lr4", [("area", "repl"), ("obligation", "LR-4-OB")]⟩]
  cap := 64

/-- RULES.json, row 125. -/
def rule125 : EachRule where
  row :=
    { rule_id := "fold.lr-4-ob.admission", profile := "pg-observed", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 125, input_kind := ["poa.admission_part"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.fold_part_lr4ob", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["poa.admission_part", "poa.admission_part"]
  relation := "poa.admission_part"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"part"⟩, none, some "admission"⟩]⟩
  expects := [⟨"admission", [("area", "all"), ("check", "admission")]⟩]
  cap := 64

/-- RULES.json, row 126. -/
def rule126 : EachRule where
  row :=
    { rule_id := "fold.lr-4-ob.cve_major", profile := "pg-observed", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 126, input_kind := ["poa.cve_major_part"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.fold_part_lr4ob", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["poa.cve_major_part", "poa.cve_major_part"]
  relation := "poa.cve_major_part"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"part"⟩, none, some "cve_major"⟩]⟩
  expects := [⟨"cve_major", [("area", "cve"), ("check", "major")]⟩]
  cap := 64

/-- RULES.json, row 127. -/
def rule127 : EachRule where
  row :=
    { rule_id := "fold.tls-1-ob.tls1", profile := "pg-observed", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 127, input_kind := ["poa.tls1"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.fold_part_tls1ob", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["poa.tls1", "poa.tls1"]
  relation := "poa.tls1"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"part"⟩, none, some "tls1"⟩]⟩
  expects := [⟨"tls1", [("area", "repl"), ("obligation", "TLS-1-OB")]⟩]
  cap := 64

/-- RULES.json, row 128. -/
def rule128 : EachRule where
  row :=
    { rule_id := "fold.tls-1-ob.admission", profile := "pg-observed", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 128, input_kind := ["poa.admission_part"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.fold_part_tls1ob", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["poa.admission_part", "poa.admission_part"]
  relation := "poa.admission_part"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"part"⟩, none, some "admission"⟩]⟩
  expects := [⟨"admission", [("area", "all"), ("check", "admission")]⟩]
  cap := 64

/-- RULES.json, row 129. -/
def rule129 : EachRule where
  row :=
    { rule_id := "fold.tls-1-ob.cve_major", profile := "pg-observed", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 129, input_kind := ["poa.cve_major_part"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.fold_part_tls1ob", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["poa.cve_major_part", "poa.cve_major_part"]
  relation := "poa.cve_major_part"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"part"⟩, none, some "cve_major"⟩]⟩
  expects := [⟨"cve_major", [("area", "cve"), ("check", "major")]⟩]
  cap := 64

/-- RULES.json, row 130. -/
def rule130 : EachRule where
  row :=
    { rule_id := "fold.priv-1.priv1", profile := "pg-observed", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 130, input_kind := ["poa.priv1"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.fold_part_priv1", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["poa.priv1", "poa.priv1"]
  relation := "poa.priv1"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"part"⟩, none, some "priv1"⟩]⟩
  expects := [⟨"priv1", [("area", "m1"), ("obligation", "PRIV-1")]⟩]
  cap := 64

/-- RULES.json, row 131. -/
def rule131 : EachRule where
  row :=
    { rule_id := "fold.priv-1.admission", profile := "pg-observed", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 131, input_kind := ["poa.admission_part"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.fold_part_priv1", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["poa.admission_part", "poa.admission_part"]
  relation := "poa.admission_part"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"part"⟩, none, some "admission"⟩]⟩
  expects := [⟨"admission", [("area", "all"), ("check", "admission")]⟩]
  cap := 64

/-- RULES.json, row 132. -/
def rule132 : EachRule where
  row :=
    { rule_id := "fold.priv-1.cve_major", profile := "pg-observed", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 132, input_kind := ["poa.cve_major_part"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.fold_part_priv1", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["poa.cve_major_part", "poa.cve_major_part"]
  relation := "poa.cve_major_part"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"part"⟩, none, some "cve_major"⟩]⟩
  expects := [⟨"cve_major", [("area", "cve"), ("check", "major")]⟩]
  cap := 64

/-- RULES.json, row 133. -/
def rule133 : EachRule where
  row :=
    { rule_id := "fold.sd-4-ob", profile := "pg-observed", schema_version := 1, phase := .parseBinding, priority := 2,
      source_order := 133, input_kind := ["poa.fold_part_sd4ob"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.obligation", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["poa.fold_part_sd4ob", "poa.fold_part_sd4ob"]
  relation := "poa.fold_part_sd4ob"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "SD-4-OB"⟩]⟩
  expects := [
    ⟨"fold.sd-4-ob.sd4", [("part", "sd4")]⟩,
    ⟨"fold.sd-4-ob.admission", [("part", "admission")]⟩,
    ⟨"fold.sd-4-ob.sd4_doc", [("part", "sd4_doc")]⟩]
  cap := 64

/-- RULES.json, row 134. -/
def rule134 : EachRule where
  row :=
    { rule_id := "fold.cve-2018-1058", profile := "pg-observed", schema_version := 1, phase := .parseBinding,
      priority := 2, source_order := 134, input_kind := ["poa.fold_part_cve20181058"], bindings := ["over"],
      selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.obligation", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["poa.fold_part_cve20181058", "poa.fold_part_cve20181058"]
  relation := "poa.fold_part_cve20181058"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "CVE-2018-1058"⟩]⟩
  expects := [
    ⟨"fold.cve-2018-1058.cve_2018_1058", [("part", "cve_2018_1058")]⟩,
    ⟨"fold.cve-2018-1058.cve_major", [("part", "cve_major")]⟩]
  cap := 64

/-- RULES.json, row 135. -/
def rule135 : EachRule where
  row :=
    { rule_id := "fold.cve-2024-7348", profile := "pg-observed", schema_version := 1, phase := .parseBinding,
      priority := 2, source_order := 135, input_kind := ["poa.fold_part_cve20247348"], bindings := ["over"],
      selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.obligation", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["poa.fold_part_cve20247348", "poa.fold_part_cve20247348"]
  relation := "poa.fold_part_cve20247348"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "CVE-2024-7348"⟩]⟩
  expects := [
    ⟨"fold.cve-2024-7348.cve_2024_7348", [("part", "cve_2024_7348")]⟩,
    ⟨"fold.cve-2024-7348.cve_major", [("part", "cve_major")]⟩]
  cap := 64

/-- RULES.json, row 136. -/
def rule136 : EachRule where
  row :=
    { rule_id := "fold.cve-2023-2454", profile := "pg-observed", schema_version := 1, phase := .parseBinding,
      priority := 2, source_order := 136, input_kind := ["poa.fold_part_cve20232454"], bindings := ["over"],
      selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.obligation", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["poa.fold_part_cve20232454", "poa.fold_part_cve20232454"]
  relation := "poa.fold_part_cve20232454"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "CVE-2023-2454"⟩]⟩
  expects := [
    ⟨"fold.cve-2023-2454.cve_2023_2454", [("part", "cve_2023_2454")]⟩,
    ⟨"fold.cve-2023-2454.cve_major", [("part", "cve_major")]⟩]
  cap := 64

/-- RULES.json, row 137. -/
def rule137 : EachRule where
  row :=
    { rule_id := "fold.cve-2023-39418", profile := "pg-observed", schema_version := 1, phase := .parseBinding,
      priority := 2, source_order := 137, input_kind := ["poa.fold_part_cve202339418"], bindings := ["over"],
      selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.obligation", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["poa.fold_part_cve202339418", "poa.fold_part_cve202339418"]
  relation := "poa.fold_part_cve202339418"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "CVE-2023-39418"⟩]⟩
  expects := [
    ⟨"fold.cve-2023-39418.cve_2023_39418", [("part", "cve_2023_39418")]⟩,
    ⟨"fold.cve-2023-39418.cve_major", [("part", "cve_major")]⟩]
  cap := 64

/-- RULES.json, row 138. -/
def rule138 : EachRule where
  row :=
    { rule_id := "fold.cve-2023-5870", profile := "pg-observed", schema_version := 1, phase := .parseBinding,
      priority := 2, source_order := 138, input_kind := ["poa.fold_part_cve20235870"], bindings := ["over"],
      selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.obligation", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["poa.fold_part_cve20235870", "poa.fold_part_cve20235870"]
  relation := "poa.fold_part_cve20235870"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "CVE-2023-5870"⟩]⟩
  expects := [
    ⟨"fold.cve-2023-5870.cve_2023_5870", [("part", "cve_2023_5870")]⟩,
    ⟨"fold.cve-2023-5870.cve_major", [("part", "cve_major")]⟩]
  cap := 64

/-- RULES.json, row 139. -/
def rule139 : EachRule where
  row :=
    { rule_id := "fold.cve-2024-0985", profile := "pg-observed", schema_version := 1, phase := .parseBinding,
      priority := 2, source_order := 139, input_kind := ["poa.fold_part_cve20240985"], bindings := ["over"],
      selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.obligation", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["poa.fold_part_cve20240985", "poa.fold_part_cve20240985"]
  relation := "poa.fold_part_cve20240985"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "CVE-2024-0985"⟩]⟩
  expects := [
    ⟨"fold.cve-2024-0985.cve_2024_0985", [("part", "cve_2024_0985")]⟩,
    ⟨"fold.cve-2024-0985.cve_major", [("part", "cve_major")]⟩]
  cap := 64

/-- RULES.json, row 140. -/
def rule140 : EachRule where
  row :=
    { rule_id := "fold.cve-2024-10976", profile := "pg-observed", schema_version := 1, phase := .parseBinding,
      priority := 2, source_order := 140, input_kind := ["poa.fold_part_cve202410976"], bindings := ["over"],
      selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.obligation", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["poa.fold_part_cve202410976", "poa.fold_part_cve202410976"]
  relation := "poa.fold_part_cve202410976"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "CVE-2024-10976"⟩]⟩
  expects := [
    ⟨"fold.cve-2024-10976.cve_2024_10976", [("part", "cve_2024_10976")]⟩,
    ⟨"fold.cve-2024-10976.cve_major", [("part", "cve_major")]⟩]
  cap := 64

/-- RULES.json, row 141. -/
def rule141 : EachRule where
  row :=
    { rule_id := "fold.cve-2025-8713", profile := "pg-observed", schema_version := 1, phase := .parseBinding,
      priority := 2, source_order := 141, input_kind := ["poa.fold_part_cve20258713"], bindings := ["over"],
      selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.obligation", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["poa.fold_part_cve20258713", "poa.fold_part_cve20258713"]
  relation := "poa.fold_part_cve20258713"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "CVE-2025-8713"⟩]⟩
  expects := [
    ⟨"fold.cve-2025-8713.cve_2025_8713", [("part", "cve_2025_8713")]⟩,
    ⟨"fold.cve-2025-8713.cve_major", [("part", "cve_major")]⟩]
  cap := 64

/-- RULES.json, row 142. -/
def rule142 : EachRule where
  row :=
    { rule_id := "fold.cve-2026-14666", profile := "pg-observed", schema_version := 1, phase := .parseBinding,
      priority := 2, source_order := 142, input_kind := ["poa.fold_part_cve202614666"], bindings := ["over"],
      selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.obligation", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["poa.fold_part_cve202614666", "poa.fold_part_cve202614666"]
  relation := "poa.fold_part_cve202614666"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "CVE-2026-14666"⟩]⟩
  expects := [
    ⟨"fold.cve-2026-14666.cve_2026_14666", [("part", "cve_2026_14666")]⟩,
    ⟨"fold.cve-2026-14666.cve_major", [("part", "cve_major")]⟩]
  cap := 64

/-- RULES.json, row 143. -/
def rule143 : EachRule where
  row :=
    { rule_id := "fold.cve-2026-14672", profile := "pg-observed", schema_version := 1, phase := .parseBinding,
      priority := 2, source_order := 143, input_kind := ["poa.fold_part_cve202614672"], bindings := ["over"],
      selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.obligation", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["poa.fold_part_cve202614672", "poa.fold_part_cve202614672"]
  relation := "poa.fold_part_cve202614672"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "CVE-2026-14672"⟩]⟩
  expects := [
    ⟨"fold.cve-2026-14672.cve_2026_14672", [("part", "cve_2026_14672")]⟩,
    ⟨"fold.cve-2026-14672.cve_major", [("part", "cve_major")]⟩]
  cap := 64

/-- RULES.json, row 144. -/
def rule144 : EachRule where
  row :=
    { rule_id := "fold.cve-2026-14673", profile := "pg-observed", schema_version := 1, phase := .parseBinding,
      priority := 2, source_order := 144, input_kind := ["poa.fold_part_cve202614673"], bindings := ["over"],
      selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.obligation", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["poa.fold_part_cve202614673", "poa.fold_part_cve202614673"]
  relation := "poa.fold_part_cve202614673"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "CVE-2026-14673"⟩]⟩
  expects := [
    ⟨"fold.cve-2026-14673.cve_2026_14673", [("part", "cve_2026_14673")]⟩,
    ⟨"fold.cve-2026-14673.cve_major", [("part", "cve_major")]⟩]
  cap := 64

/-- RULES.json, row 145. -/
def rule145 : EachRule where
  row :=
    { rule_id := "fold.cve-2026-14681", profile := "pg-observed", schema_version := 1, phase := .parseBinding,
      priority := 2, source_order := 145, input_kind := ["poa.fold_part_cve202614681"], bindings := ["over"],
      selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.obligation", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["poa.fold_part_cve202614681", "poa.fold_part_cve202614681"]
  relation := "poa.fold_part_cve202614681"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "CVE-2026-14681"⟩]⟩
  expects := [
    ⟨"fold.cve-2026-14681.cve_2026_14681", [("part", "cve_2026_14681")]⟩,
    ⟨"fold.cve-2026-14681.cve_major", [("part", "cve_major")]⟩]
  cap := 64

/-- RULES.json, row 146. -/
def rule146 : EachRule where
  row :=
    { rule_id := "fold.cve-2026-6471", profile := "pg-observed", schema_version := 1, phase := .parseBinding,
      priority := 2, source_order := 146, input_kind := ["poa.fold_part_cve20266471"], bindings := ["over"],
      selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.obligation", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["poa.fold_part_cve20266471", "poa.fold_part_cve20266471"]
  relation := "poa.fold_part_cve20266471"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "CVE-2026-6471"⟩]⟩
  expects := [
    ⟨"fold.cve-2026-6471.cve_2026_6471", [("part", "cve_2026_6471")]⟩,
    ⟨"fold.cve-2026-6471.cve_major", [("part", "cve_major")]⟩]
  cap := 64

/-- RULES.json, row 147. -/
def rule147 : EachRule where
  row :=
    { rule_id := "fold.cve-2026-14676", profile := "pg-observed", schema_version := 1, phase := .parseBinding,
      priority := 2, source_order := 147, input_kind := ["poa.fold_part_cve202614676"], bindings := ["over"],
      selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.obligation", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["poa.fold_part_cve202614676", "poa.fold_part_cve202614676"]
  relation := "poa.fold_part_cve202614676"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "CVE-2026-14676"⟩]⟩
  expects := [
    ⟨"fold.cve-2026-14676.cve_2026_14676", [("part", "cve_2026_14676")]⟩,
    ⟨"fold.cve-2026-14676.cve_major", [("part", "cve_major")]⟩]
  cap := 64

/-- RULES.json, row 148. -/
def rule148 : EachRule where
  row :=
    { rule_id := "fold.cve-2021-23214", profile := "pg-observed", schema_version := 1, phase := .parseBinding,
      priority := 2, source_order := 148, input_kind := ["poa.fold_part_cve202123214"], bindings := ["over"],
      selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.obligation", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["poa.fold_part_cve202123214", "poa.fold_part_cve202123214"]
  relation := "poa.fold_part_cve202123214"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "CVE-2021-23214"⟩]⟩
  expects := [
    ⟨"fold.cve-2021-23214.cve_2021_23214", [("part", "cve_2021_23214")]⟩,
    ⟨"fold.cve-2021-23214.cve_major", [("part", "cve_major")]⟩]
  cap := 64

/-- RULES.json, row 149. -/
def rule149 : EachRule where
  row :=
    { rule_id := "fold.cve-2026-2006", profile := "pg-observed", schema_version := 1, phase := .parseBinding,
      priority := 2, source_order := 149, input_kind := ["poa.fold_part_cve20262006"], bindings := ["over"],
      selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.obligation", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["poa.fold_part_cve20262006", "poa.fold_part_cve20262006"]
  relation := "poa.fold_part_cve20262006"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "CVE-2026-2006"⟩]⟩
  expects := [
    ⟨"fold.cve-2026-2006.cve_2026_2006", [("part", "cve_2026_2006")]⟩,
    ⟨"fold.cve-2026-2006.cve_major", [("part", "cve_major")]⟩]
  cap := 64

/-- RULES.json, row 150. -/
def rule150 : EachRule where
  row :=
    { rule_id := "fold.cve-2026-2003", profile := "pg-observed", schema_version := 1, phase := .parseBinding,
      priority := 2, source_order := 150, input_kind := ["poa.fold_part_cve20262003"], bindings := ["over"],
      selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.obligation", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["poa.fold_part_cve20262003", "poa.fold_part_cve20262003"]
  relation := "poa.fold_part_cve20262003"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "CVE-2026-2003"⟩]⟩
  expects := [
    ⟨"fold.cve-2026-2003.cve_2026_2003", [("part", "cve_2026_2003")]⟩,
    ⟨"fold.cve-2026-2003.cve_major", [("part", "cve_major")]⟩]
  cap := 64

/-- RULES.json, row 151. -/
def rule151 : EachRule where
  row :=
    { rule_id := "fold.cve-2025-4207", profile := "pg-observed", schema_version := 1, phase := .parseBinding,
      priority := 2, source_order := 151, input_kind := ["poa.fold_part_cve20254207"], bindings := ["over"],
      selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.obligation", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["poa.fold_part_cve20254207", "poa.fold_part_cve20254207"]
  relation := "poa.fold_part_cve20254207"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "CVE-2025-4207"⟩]⟩
  expects := [
    ⟨"fold.cve-2025-4207.cve_2025_4207", [("part", "cve_2025_4207")]⟩,
    ⟨"fold.cve-2025-4207.cve_major", [("part", "cve_major")]⟩]
  cap := 64

/-- RULES.json, row 152. -/
def rule152 : EachRule where
  row :=
    { rule_id := "fold.cve-2023-5869", profile := "pg-observed", schema_version := 1, phase := .parseBinding,
      priority := 2, source_order := 152, input_kind := ["poa.fold_part_cve20235869"], bindings := ["over"],
      selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.obligation", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["poa.fold_part_cve20235869", "poa.fold_part_cve20235869"]
  relation := "poa.fold_part_cve20235869"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "CVE-2023-5869"⟩]⟩
  expects := [
    ⟨"fold.cve-2023-5869.cve_2023_5869", [("part", "cve_2023_5869")]⟩,
    ⟨"fold.cve-2023-5869.cve_major", [("part", "cve_major")]⟩]
  cap := 64

/-- RULES.json, row 153. -/
def rule153 : EachRule where
  row :=
    { rule_id := "fold.cve-2023-5868", profile := "pg-observed", schema_version := 1, phase := .parseBinding,
      priority := 2, source_order := 153, input_kind := ["poa.fold_part_cve20235868"], bindings := ["over"],
      selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.obligation", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["poa.fold_part_cve20235868", "poa.fold_part_cve20235868"]
  relation := "poa.fold_part_cve20235868"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "CVE-2023-5868"⟩]⟩
  expects := [
    ⟨"fold.cve-2023-5868.cve_2023_5868", [("part", "cve_2023_5868")]⟩,
    ⟨"fold.cve-2023-5868.cve_major", [("part", "cve_major")]⟩]
  cap := 64

/-- RULES.json, row 154. -/
def rule154 : EachRule where
  row :=
    { rule_id := "fold.cve-2026-2007", profile := "pg-observed", schema_version := 1, phase := .parseBinding,
      priority := 2, source_order := 154, input_kind := ["poa.fold_part_cve20262007"], bindings := ["over"],
      selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.obligation", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["poa.fold_part_cve20262007", "poa.fold_part_cve20262007"]
  relation := "poa.fold_part_cve20262007"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "CVE-2026-2007"⟩]⟩
  expects := [
    ⟨"fold.cve-2026-2007.cve_2026_2007", [("part", "cve_2026_2007")]⟩,
    ⟨"fold.cve-2026-2007.cve_major", [("part", "cve_major")]⟩]
  cap := 64

/-- RULES.json, row 155. -/
def rule155 : EachRule where
  row :=
    { rule_id := "fold.cve-2026-2004", profile := "pg-observed", schema_version := 1, phase := .parseBinding,
      priority := 2, source_order := 155, input_kind := ["poa.fold_part_cve20262004"], bindings := ["over"],
      selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.obligation", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["poa.fold_part_cve20262004", "poa.fold_part_cve20262004"]
  relation := "poa.fold_part_cve20262004"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "CVE-2026-2004"⟩]⟩
  expects := [
    ⟨"fold.cve-2026-2004.cve_2026_2004", [("part", "cve_2026_2004")]⟩,
    ⟨"fold.cve-2026-2004.cve_major", [("part", "cve_major")]⟩]
  cap := 64

/-- RULES.json, row 156. -/
def rule156 : EachRule where
  row :=
    { rule_id := "fold.cve-2025-12817", profile := "pg-observed", schema_version := 1, phase := .parseBinding,
      priority := 2, source_order := 156, input_kind := ["poa.fold_part_cve202512817"], bindings := ["over"],
      selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.obligation", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["poa.fold_part_cve202512817", "poa.fold_part_cve202512817"]
  relation := "poa.fold_part_cve202512817"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "CVE-2025-12817"⟩]⟩
  expects := [
    ⟨"fold.cve-2025-12817.cve_2025_12817", [("part", "cve_2025_12817")]⟩,
    ⟨"fold.cve-2025-12817.cve_major", [("part", "cve_major")]⟩]
  cap := 64

/-- RULES.json, row 157. -/
def rule157 : EachRule where
  row :=
    { rule_id := "fold.cve-2023-39417", profile := "pg-observed", schema_version := 1, phase := .parseBinding,
      priority := 2, source_order := 157, input_kind := ["poa.fold_part_cve202339417"], bindings := ["over"],
      selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.obligation", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["poa.fold_part_cve202339417", "poa.fold_part_cve202339417"]
  relation := "poa.fold_part_cve202339417"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "CVE-2023-39417"⟩]⟩
  expects := [
    ⟨"fold.cve-2023-39417.cve_2023_39417", [("part", "cve_2023_39417")]⟩,
    ⟨"fold.cve-2023-39417.cve_major", [("part", "cve_major")]⟩]
  cap := 64

/-- RULES.json, row 158. -/
def rule158 : EachRule where
  row :=
    { rule_id := "fold.cve-2024-10979", profile := "pg-observed", schema_version := 1, phase := .parseBinding,
      priority := 2, source_order := 158, input_kind := ["poa.fold_part_cve202410979"], bindings := ["over"],
      selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.obligation", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["poa.fold_part_cve202410979", "poa.fold_part_cve202410979"]
  relation := "poa.fold_part_cve202410979"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "CVE-2024-10979"⟩]⟩
  expects := [
    ⟨"fold.cve-2024-10979.cve_2024_10979", [("part", "cve_2024_10979")]⟩,
    ⟨"fold.cve-2024-10979.cve_major", [("part", "cve_major")]⟩]
  cap := 64

/-- RULES.json, row 159. -/
def rule159 : EachRule where
  row :=
    { rule_id := "fold.cve-2026-14670", profile := "pg-observed", schema_version := 1, phase := .parseBinding,
      priority := 2, source_order := 159, input_kind := ["poa.fold_part_cve202614670"], bindings := ["over"],
      selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.obligation", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["poa.fold_part_cve202614670", "poa.fold_part_cve202614670"]
  relation := "poa.fold_part_cve202614670"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "CVE-2026-14670"⟩]⟩
  expects := [
    ⟨"fold.cve-2026-14670.cve_2026_14670", [("part", "cve_2026_14670")]⟩,
    ⟨"fold.cve-2026-14670.cve_major", [("part", "cve_major")]⟩]
  cap := 64

/-- RULES.json, row 160. -/
def rule160 : EachRule where
  row :=
    { rule_id := "fold.cve-2024-4317", profile := "pg-observed", schema_version := 1, phase := .parseBinding,
      priority := 2, source_order := 160, input_kind := ["poa.fold_part_cve20244317"], bindings := ["over"],
      selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.obligation", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["poa.fold_part_cve20244317", "poa.fold_part_cve20244317"]
  relation := "poa.fold_part_cve20244317"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "CVE-2024-4317"⟩]⟩
  expects := [
    ⟨"fold.cve-2024-4317.cve_2024_4317", [("part", "cve_2024_4317")]⟩,
    ⟨"fold.cve-2024-4317.cve_major", [("part", "cve_major")]⟩]
  cap := 64

/-- RULES.json, row 161. -/
def rule161 : EachRule where
  row :=
    { rule_id := "fold.cve-2026-6469", profile := "pg-observed", schema_version := 1, phase := .parseBinding,
      priority := 2, source_order := 161, input_kind := ["poa.fold_part_cve20266469"], bindings := ["over"],
      selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.obligation", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["poa.fold_part_cve20266469", "poa.fold_part_cve20266469"]
  relation := "poa.fold_part_cve20266469"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "CVE-2026-6469"⟩]⟩
  expects := [
    ⟨"fold.cve-2026-6469.cve_2026_6469", [("part", "cve_2026_6469")]⟩,
    ⟨"fold.cve-2026-6469.cve_major", [("part", "cve_major")]⟩]
  cap := 64

/-- RULES.json, row 162. -/
def rule162 : EachRule where
  row :=
    { rule_id := "fold.cve-2026-14677", profile := "pg-observed", schema_version := 1, phase := .parseBinding,
      priority := 2, source_order := 162, input_kind := ["poa.fold_part_cve202614677"], bindings := ["over"],
      selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.obligation", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["poa.fold_part_cve202614677", "poa.fold_part_cve202614677"]
  relation := "poa.fold_part_cve202614677"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "CVE-2026-14677"⟩]⟩
  expects := [
    ⟨"fold.cve-2026-14677.cve_2026_14677", [("part", "cve_2026_14677")]⟩,
    ⟨"fold.cve-2026-14677.cve_major", [("part", "cve_major")]⟩]
  cap := 64

/-- RULES.json, row 163. -/
def rule163 : EachRule where
  row :=
    { rule_id := "fold.cve-2026-6470", profile := "pg-observed", schema_version := 1, phase := .parseBinding,
      priority := 2, source_order := 163, input_kind := ["poa.fold_part_cve20266470"], bindings := ["over"],
      selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.obligation", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["poa.fold_part_cve20266470", "poa.fold_part_cve20266470"]
  relation := "poa.fold_part_cve20266470"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "CVE-2026-6470"⟩]⟩
  expects := [
    ⟨"fold.cve-2026-6470.cve_2026_6470", [("part", "cve_2026_6470")]⟩,
    ⟨"fold.cve-2026-6470.cve_major", [("part", "cve_major")]⟩]
  cap := 64

/-- RULES.json, row 164. -/
def rule164 : EachRule where
  row :=
    { rule_id := "fold.cve-2025-8715", profile := "pg-observed", schema_version := 1, phase := .parseBinding,
      priority := 2, source_order := 164, input_kind := ["poa.fold_part_cve20258715"], bindings := ["over"],
      selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.obligation", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["poa.fold_part_cve20258715", "poa.fold_part_cve20258715"]
  relation := "poa.fold_part_cve20258715"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "CVE-2025-8715"⟩]⟩
  expects := [
    ⟨"fold.cve-2025-8715.cve_2025_8715", [("part", "cve_2025_8715")]⟩,
    ⟨"fold.cve-2025-8715.cve_major", [("part", "cve_major")]⟩]
  cap := 64

/-- RULES.json, row 165. -/
def rule165 : EachRule where
  row :=
    { rule_id := "fold.su-4-ob", profile := "pg-observed", schema_version := 1, phase := .parseBinding, priority := 2,
      source_order := 165, input_kind := ["poa.fold_part_su4ob"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.obligation", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["poa.fold_part_su4ob", "poa.fold_part_su4ob"]
  relation := "poa.fold_part_su4ob"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "SU-4-OB"⟩]⟩
  expects := [⟨"fold.su-4-ob.su4", [("part", "su4")]⟩, ⟨"fold.su-4-ob.su4_doc", [("part", "su4_doc")]⟩]
  cap := 64

/-- RULES.json, row 166. -/
def rule166 : EachRule where
  row :=
    { rule_id := "fold.rep-2-ob", profile := "pg-observed", schema_version := 1, phase := .parseBinding,
      priority := 2, source_order := 166, input_kind := ["poa.fold_part_rep2ob"], bindings := ["over"],
      selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.obligation", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["poa.fold_part_rep2ob", "poa.fold_part_rep2ob"]
  relation := "poa.fold_part_rep2ob"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "REP-2-OB"⟩]⟩
  expects := [
    ⟨"fold.rep-2-ob.rep2", [("part", "rep2")]⟩,
    ⟨"fold.rep-2-ob.admission", [("part", "admission")]⟩,
    ⟨"fold.rep-2-ob.cve_major", [("part", "cve_major")]⟩]
  cap := 64

/-- RULES.json, row 167. -/
def rule167 : EachRule where
  row :=
    { rule_id := "fold.lr-2-ob", profile := "pg-observed", schema_version := 1, phase := .parseBinding, priority := 2,
      source_order := 167, input_kind := ["poa.fold_part_lr2ob"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.obligation", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["poa.fold_part_lr2ob", "poa.fold_part_lr2ob"]
  relation := "poa.fold_part_lr2ob"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "LR-2-OB"⟩]⟩
  expects := [
    ⟨"fold.lr-2-ob.lr2", [("part", "lr2")]⟩,
    ⟨"fold.lr-2-ob.admission", [("part", "admission")]⟩,
    ⟨"fold.lr-2-ob.cve_major", [("part", "cve_major")]⟩]
  cap := 64

/-- RULES.json, row 168. -/
def rule168 : EachRule where
  row :=
    { rule_id := "fold.lr-2-apply-ob", profile := "pg-observed", schema_version := 1, phase := .parseBinding,
      priority := 2, source_order := 168, input_kind := ["poa.fold_part_lr2applyob"], bindings := ["over"],
      selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.obligation", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["poa.fold_part_lr2applyob", "poa.fold_part_lr2applyob"]
  relation := "poa.fold_part_lr2applyob"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "LR-2-APPLY-OB"⟩]⟩
  expects := [
    ⟨"fold.lr-2-apply-ob.lr2_apply", [("part", "lr2_apply")]⟩,
    ⟨"fold.lr-2-apply-ob.admission", [("part", "admission")]⟩,
    ⟨"fold.lr-2-apply-ob.cve_major", [("part", "cve_major")]⟩]
  cap := 64

/-- RULES.json, row 169. -/
def rule169 : EachRule where
  row :=
    { rule_id := "fold.lr-3-ob", profile := "pg-observed", schema_version := 1, phase := .parseBinding, priority := 2,
      source_order := 169, input_kind := ["poa.fold_part_lr3ob"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.obligation", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["poa.fold_part_lr3ob", "poa.fold_part_lr3ob"]
  relation := "poa.fold_part_lr3ob"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "LR-3-OB"⟩]⟩
  expects := [
    ⟨"fold.lr-3-ob.lr3", [("part", "lr3")]⟩,
    ⟨"fold.lr-3-ob.admission", [("part", "admission")]⟩,
    ⟨"fold.lr-3-ob.cve_major", [("part", "cve_major")]⟩]
  cap := 64

/-- RULES.json, row 170. -/
def rule170 : EachRule where
  row :=
    { rule_id := "fold.lr-4-ob", profile := "pg-observed", schema_version := 1, phase := .parseBinding, priority := 2,
      source_order := 170, input_kind := ["poa.fold_part_lr4ob"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.obligation", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["poa.fold_part_lr4ob", "poa.fold_part_lr4ob"]
  relation := "poa.fold_part_lr4ob"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "LR-4-OB"⟩]⟩
  expects := [
    ⟨"fold.lr-4-ob.lr4", [("part", "lr4")]⟩,
    ⟨"fold.lr-4-ob.admission", [("part", "admission")]⟩,
    ⟨"fold.lr-4-ob.cve_major", [("part", "cve_major")]⟩]
  cap := 64

/-- RULES.json, row 171. -/
def rule171 : EachRule where
  row :=
    { rule_id := "fold.tls-1-ob", profile := "pg-observed", schema_version := 1, phase := .parseBinding,
      priority := 2, source_order := 171, input_kind := ["poa.fold_part_tls1ob"], bindings := ["over"],
      selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.obligation", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["poa.fold_part_tls1ob", "poa.fold_part_tls1ob"]
  relation := "poa.fold_part_tls1ob"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "TLS-1-OB"⟩]⟩
  expects := [
    ⟨"fold.tls-1-ob.tls1", [("part", "tls1")]⟩,
    ⟨"fold.tls-1-ob.admission", [("part", "admission")]⟩,
    ⟨"fold.tls-1-ob.cve_major", [("part", "cve_major")]⟩]
  cap := 64

/-- RULES.json, row 172. -/
def rule172 : EachRule where
  row :=
    { rule_id := "fold.priv-1", profile := "pg-observed", schema_version := 1, phase := .parseBinding, priority := 2,
      source_order := 172, input_kind := ["poa.fold_part_priv1"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "poa.obligation", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["poa.fold_part_priv1", "poa.fold_part_priv1"]
  relation := "poa.fold_part_priv1"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "PRIV-1"⟩]⟩
  expects := [
    ⟨"fold.priv-1.priv1", [("part", "priv1")]⟩,
    ⟨"fold.priv-1.admission", [("part", "admission")]⟩,
    ⟨"fold.priv-1.cve_major", [("part", "cve_major")]⟩]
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
    rule35,
    rule36,
    rule37,
    rule38,
    rule39,
    rule40,
    rule41,
    rule42,
    rule43,
    rule44,
    rule45,
    rule46,
    rule47,
    rule48,
    rule49,
    rule50,
    rule51,
    rule52,
    rule53,
    rule54,
    rule55,
    rule56,
    rule57,
    rule58,
    rule59,
    rule60,
    rule61,
    rule62,
    rule63,
    rule64,
    rule65,
    rule66,
    rule67,
    rule68,
    rule69,
    rule70,
    rule71,
    rule72,
    rule73,
    rule74,
    rule75,
    rule76,
    rule77,
    rule78,
    rule79,
    rule80,
    rule81,
    rule82,
    rule83,
    rule84,
    rule85,
    rule86,
    rule87,
    rule88,
    rule89,
    rule90,
    rule91,
    rule92,
    rule93,
    rule94,
    rule95,
    rule96,
    rule97,
    rule98,
    rule99,
    rule100,
    rule101,
    rule102,
    rule103,
    rule104,
    rule105,
    rule106,
    rule107,
    rule108,
    rule109,
    rule110,
    rule111,
    rule112,
    rule113,
    rule114,
    rule115,
    rule116,
    rule117,
    rule118,
    rule119,
    rule120,
    rule121,
    rule122,
    rule123,
    rule124,
    rule125,
    rule126,
    rule127,
    rule128,
    rule129,
    rule130,
    rule131,
    rule132,
    rule133,
    rule134,
    rule135,
    rule136,
    rule137,
    rule138,
    rule139,
    rule140,
    rule141,
    rule142,
    rule143,
    rule144,
    rule145,
    rule146,
    rule147,
    rule148,
    rule149,
    rule150,
    rule151,
    rule152,
    rule153,
    rule154,
    rule155,
    rule156,
    rule157,
    rule158,
    rule159,
    rule160,
    rule161,
    rule162,
    rule163,
    rule164,
    rule165,
    rule166,
    rule167,
    rule168,
    rule169,
    rule170,
    rule171,
    rule172]

/-- KINDS.maker.json's kinds. -/
def makerKinds : List KindDecl :=
  [
    ⟨"po.raw_file", [⟨"file", .string, false, some ["catalog_snapshot", "collection_sidecar", "timing", "command_line", "declaration", "clients", "pg_hba_conf", "postgresql_conf", "postgresql_auto_conf"], .identity, none, none⟩, ⟨"state", .string, false, some ["object", "text", "absent", "unreadable", "not_object"], .value, none, none⟩], none⟩,
    ⟨"po.sd4_doc", [⟨"doc", .string, false, some ["snapshot"], .identity, none, none⟩, ⟨"schemas_word", .string, false, some ["observed", "observed_empty", "declared_absent", "unreadable", "missing", "unsupported", "other", "not_listed", "twice", "entries_unread", "views_unknown", "view_unreadable", "empty_beside_rows", "observed_beside_none", "rows_absent", "rows_differ"], .value, none, none⟩, ⟨"schemas_read", .string, false, some ["complete", "unread", "row_unreadable", "name_twice", "no_row", "no_catalog_row"], .value, none, none⟩, ⟨"pubacl_state", .string, false, some ["listed", "null", "unreadable", "no_schema", "empty", "twice", "absent", "schemas_not_read"], .value, none, none⟩], none⟩,
    ⟨"po.schema_acl_item", [⟨"schema", .string, false, none, .identity, none, none⟩, ⟨"index", .integer, false, none, .identity, none, none⟩, ⟨"create", .boolean, false, none, .value, none, none⟩, ⟨"to_all", .boolean, false, none, .value, none, none⟩, ⟨"schemas_word", .string, false, some ["observed", "observed_empty", "declared_absent", "unreadable", "missing", "unsupported", "other", "not_listed", "twice", "entries_unread", "views_unknown", "view_unreadable", "empty_beside_rows", "observed_beside_none", "rows_absent", "rows_differ"], .value, none, none⟩], none⟩,
    ⟨"po.release", [⟨"doc", .string, false, some ["sidecar"], .identity, none, none⟩, ⟨"exact", .string, true, none, .value, none, none⟩, ⟨"exact_sent", .string, false, some ["object", "list", "string", "number", "boolean", "null", "not_sent", "side_file_not_read"], .value, none, none⟩], none⟩,
    ⟨"po.release_num", [⟨"doc", .string, false, some ["sidecar"], .identity, none, none⟩, ⟨"num", .integer, true, none, .value, none, none⟩, ⟨"num_form", .string, false, some ["digits", "not_digits", "not_text", "not_sent", "side_file_not_read"], .value, none, none⟩], none⟩,
    ⟨"po.major_doc", [⟨"doc", .string, false, some ["snapshot"], .identity, none, none⟩, ⟨"major_word", .string, false, some ["observed", "disagreeing", "not_observed", "out_of_range"], .value, none, none⟩], none⟩,
    ⟨"po.su4_doc", [⟨"doc", .string, false, some ["snapshot"], .identity, none, none⟩, ⟨"memberships_read", .string, false, some ["complete", "unread", "row_unreadable"], .value, none, none⟩, ⟨"domain", .string, false, some ["some", "none", "unread", "side_file_not_read", "name_withheld"], .value, none, none⟩], none⟩,
    ⟨"po.membership_row", [⟨"index", .integer, false, none, .identity, none, none⟩, ⟨"role_word", .string, false, some ["monitor_three", "builtin_other", "danger", "data", "database_owner", "other", "withheld"], .value, none, none⟩, ⟨"member_word", .string, false, some ["database_owner", "collection", "monitor", "other", "side_file_not_read", "withheld"], .value, none, none⟩, ⟨"collection_word", .string, false, some ["named_no_members", "named_has_members", "not_named", "side_file_not_read", "withheld", "members_unknown"], .value, none, none⟩], none⟩,
    ⟨"po.major", [⟨"doc", .string, false, some ["snapshot"], .identity, none, none⟩, ⟨"text", .string, true, none, .value, none, none⟩], none⟩,
    ⟨"po.relation", [⟨"index", .integer, true, none, .identity, none, none⟩, ⟨"schema", .string, true, none, .value, none, none⟩, ⟨"relname", .string, true, none, .value, none, none⟩, ⟨"relkind_word", .string, false, some ["table", "partitioned_table", "foreign_table", "view", "materialized_view", "sequence", "unclassified", "absent", "not_text", "row_not_object", "no_row"], .value, none, none⟩, ⟨"owner", .string, true, none, .value, none, none⟩, ⟨"owner_word", .string, false, some ["text", "null", "absent", "not_text", "row_not_object", "no_row", "withheld"], .value, none, none⟩, ⟨"rowsecurity", .string, false, some ["true", "false", "null", "absent", "not_boolean", "row_not_object", "no_row"], .value, none, none⟩, ⟨"forcerowsecurity", .string, false, some ["true", "false", "null", "absent", "not_boolean", "row_not_object", "no_row"], .value, none, none⟩, ⟨"security_invoker", .string, false, some ["set", "not_set", "other_value", "options_null", "absent", "not_list", "item_not_text", "row_not_object", "no_row"], .value, none, none⟩, ⟨"security_barrier", .string, false, some ["set", "not_set", "other_value", "options_null", "absent", "not_list", "item_not_text", "row_not_object", "no_row"], .value, none, none⟩, ⟨"bases_word", .string, false, some ["listed", "empty", "null", "absent", "on_relation", "not_list", "item_not_text", "relations_not_read", "row_not_object", "no_row"], .value, none, none⟩, ⟨"acl_word", .string, false, some ["read_whole", "empty", "null", "absent", "not_list", "item_not_read", "name_not_text", "key_twice", "row_not_object", "no_row"], .value, none, none⟩, ⟨"kin_word", .string, false, some ["not_linked", "not_linked_not_whole", "parent", "child", "parent_and_child", "inherits_absent", "inherits_unread", "no_name", "row_not_object", "no_row"], .value, none, none⟩, ⟨"inherits_word", .string, false, some ["observed", "observed_empty", "declared_absent", "unreadable", "missing", "unsupported", "other", "not_listed", "twice", "entries_unread", "views_unknown", "view_unreadable", "list_unread", "crossed_empty", "crossed_rows", "rows_differ", "rows_absent"], .value, none, none⟩, ⟨"objects_word", .string, false, some ["observed", "observed_empty", "declared_absent", "unreadable", "missing", "unsupported", "other", "not_listed", "twice", "entries_unread", "views_unknown", "view_unreadable", "list_unread", "crossed_empty", "crossed_rows", "rows_differ", "rows_absent"], .value, none, none⟩, ⟨"section_word", .string, false, some ["complete", "empty", "snapshot_unread", "absent", "not_list", "row_not_object", "column_absent", "column_null", "name_not_text", "relkind_unclassified", "bases_on_relation", "not_unique", "name_withheld"], .value, none, none⟩], none⟩,
    ⟨"po.relation_acl_item", [⟨"relation", .integer, false, none, .identity, none, none⟩, ⟨"index", .integer, false, none, .identity, none, none⟩, ⟨"select", .boolean, false, none, .value, none, none⟩, ⟨"to_all", .boolean, false, none, .value, none, none⟩, ⟨"objects_word", .string, false, some ["observed", "observed_empty", "declared_absent", "unreadable", "missing", "unsupported", "other", "not_listed", "twice", "entries_unread", "views_unknown", "view_unreadable", "list_unread", "crossed_empty", "crossed_rows", "rows_differ", "rows_absent"], .value, none, none⟩], none⟩,
    ⟨"po.relation_base", [⟨"relation", .integer, false, none, .identity, none, none⟩, ⟨"index", .integer, false, none, .identity, none, none⟩, ⟨"schema", .string, true, none, .value, none, none⟩, ⟨"relname", .string, false, none, .value, none, none⟩, ⟨"from_word", .string, false, some ["base_relations", "base_tables", "withheld"], .value, none, none⟩, ⟨"objects_word", .string, false, some ["observed", "observed_empty", "declared_absent", "unreadable", "missing", "unsupported", "other", "not_listed", "twice", "entries_unread", "views_unknown", "view_unreadable", "list_unread", "crossed_empty", "crossed_rows", "rows_differ", "rows_absent"], .value, none, none⟩], none⟩,
    ⟨"po.schema_doc", [⟨"doc", .string, false, some ["snapshot"], .identity, none, none⟩, ⟨"schemas_read", .string, false, some ["snapshot_not_read", "views_unknown", "view_unreadable", "section_absent", "not_list", "row_not_object", "column_absent", "column_null", "name_not_text", "name_twice", "no_catalog_row", "side_file_not_read", "entries_unread", "not_listed", "twice", "declared_absent", "unreadable", "missing", "unsupported", "other_status", "observed_but_empty", "empty_but_rows", "rows_absent", "rows_not_count", "rows_differ", "complete"], .value, none, none⟩, ⟨"search_path_read", .string, false, some ["snapshot_not_read", "views_unknown", "view_unreadable", "section_not_read", "row_not_object", "settings_side_file_not_read", "settings_entries_unread", "settings_not_listed", "settings_twice", "settings_declared_absent", "settings_unreadable", "settings_missing", "settings_unsupported", "settings_other_status", "settings_observed_but_empty", "settings_empty_but_rows", "settings_rows_absent", "settings_rows_not_count", "settings_rows_differ", "no_row", "twice", "not_text", "setting_withheld", "roles_view_unreadable", "roles_not_read", "roles_row_not_object", "roles_name_not_text", "roles_name_twice", "roles_entries_unread", "roles_not_listed", "roles_rows_absent", "roles_rows_differ", "path_unsplit", "roles_name_withheld", "roles_views_unknown", "roles_listed_twice", "roles_status_not_observed", "roles_observed_beside_none", "collector_sum_not_stated", "collector_sum_not_named", "read"], .value, none, none⟩], none⟩,
    ⟨"po.schema_row", [⟨"schema", .string, false, none, .identity, none, none⟩, ⟨"system_word", .string, false, some ["pg_catalog", "information_schema", "pg_toast", "pg_prefix", "user"], .value, none, none⟩, ⟨"owner_word", .string, false, some ["database_owner", "withheld", "named", "not_text"], .value, none, none⟩, ⟨"owner", .string, true, none, .value, none, none⟩, ⟨"acl_state", .string, false, some ["null", "not_list", "empty", "item_unreadable", "items"], .value, none, none⟩, ⟨"search_path_word", .string, false, some ["path_not_read", "on_path", "user_path", "off_path"], .value, none, none⟩], none⟩,
    ⟨"po.schema_grant", [⟨"schema", .string, false, none, .identity, none, none⟩, ⟨"index", .integer, false, none, .identity, none, none⟩, ⟨"create", .boolean, false, none, .value, none, none⟩, ⟨"grantee_word", .string, false, some ["public", "database_owner", "named", "withheld"], .value, none, none⟩, ⟨"grantee", .string, true, none, .value, none, none⟩], none⟩,
    ⟨"po.database_doc", [⟨"doc", .string, false, some ["snapshot"], .identity, none, none⟩, ⟨"databases_read", .string, false, some ["snapshot_not_read", "views_unknown", "view_unreadable", "section_absent", "not_list", "row_not_object", "column_absent", "column_null", "name_not_text", "name_twice", "side_file_not_read", "entries_unread", "not_listed", "twice", "declared_absent", "unreadable", "missing", "unsupported", "other_status", "observed_but_empty", "empty_but_rows", "rows_absent", "rows_not_count", "rows_differ", "complete"], .value, none, none⟩, ⟨"current_word", .string, false, some ["databases_not_read", "not_boolean", "none", "many", "one"], .value, none, none⟩, ⟨"owner_word", .string, false, some ["databases_not_read", "no_current", "withheld", "named", "not_text"], .value, none, none⟩, ⟨"owner", .string, true, none, .value, none, none⟩, ⟨"datacl_state", .string, false, some ["databases_not_read", "no_current", "null", "not_list", "empty", "item_unreadable", "items"], .value, none, none⟩], none⟩,
    ⟨"po.database_row", [⟨"datname", .string, false, none, .identity, none, none⟩, ⟨"current_word", .string, false, some ["yes", "no", "not_boolean"], .value, none, none⟩, ⟨"allowconn_word", .string, false, some ["yes", "no", "not_boolean"], .value, none, none⟩, ⟨"owner_word", .string, false, some ["withheld", "named", "not_text"], .value, none, none⟩, ⟨"owner", .string, true, none, .value, none, none⟩, ⟨"datacl_state", .string, false, some ["null", "not_list", "empty", "item_unreadable", "items"], .value, none, none⟩], none⟩,
    ⟨"po.database_grant", [⟨"datname", .string, false, none, .identity, none, none⟩, ⟨"index", .integer, false, none, .identity, none, none⟩, ⟨"create", .boolean, false, none, .value, none, none⟩, ⟨"grantee_word", .string, false, some ["public", "database_owner", "named", "withheld"], .value, none, none⟩, ⟨"grantee", .string, true, none, .value, none, none⟩], none⟩,
    ⟨"po.setting", [⟨"name", .string, false, some ["ssl", "ssl_cert_file", "ssl_key_file", "ssl_ca_file", "ssl_min_protocol_version", "wal_level", "shared_preload_libraries", "scram_iterations", "listen_addresses"], .identity, none, none⟩, ⟨"value", .string, true, none, .value, none, none⟩, ⟨"source", .string, false, some ["pg_settings_row", "command_line", "conf_line", "not_read"], .value, none, none⟩, ⟨"not_read", .string, false, some ["read", "row_withheld", "value_not_text", "conf_withheld", "conf_not_read_whole", "command_line_not_read", "conf_not_handed", "no_value"], .value, none, none⟩, ⟨"section", .string, false, some ["snapshot_unread", "views_unknown", "view_unreadable", "absent", "not_list", "row_not_object", "column_absent", "name_twice", "entries_unread", "not_listed", "twice", "declared_absent", "unreadable", "missing", "unsupported", "other", "empty_beside_rows", "observed_beside_none", "rows_differ", "rows_absent", "complete"], .value, none, none⟩, ⟨"truth", .string, false, some ["on", "off", "not_read", "not_boolean"], .value, none, none⟩, ⟨"row_source", .string, false, some ["configuration_file", "command_line", "default", "other", "no_row"], .value, none, none⟩, ⟨"row_file", .string, false, some ["postgresql_conf", "postgresql_auto_conf", "not_applicable", "unavailable", "no_row"], .value, none, none⟩, ⟨"row_line", .integer, true, none, .value, none, none⟩, ⟨"pending_restart", .string, false, some ["true", "false", "not_boolean", "no_row"], .value, none, none⟩], none⟩,
    ⟨"po.tls_doc", [⟨"doc", .string, false, some ["snapshot"], .identity, none, none⟩, ⟨"presence", .string, false, some ["ssl_not_read", "ssl_off", "ssl_not_boolean", "started_not_reloaded", "reloaded_after_start", "time_no_offset", "times_not_read"], .value, none, none⟩, ⟨"role_setting", .string, false, some ["snapshot_unread", "views_unknown", "view_unreadable", "absent", "not_list", "row_not_object", "column_absent", "entries_unread", "not_listed", "twice", "declared_absent", "unreadable", "missing", "unsupported", "other", "empty_beside_rows", "observed_beside_none", "rows_differ", "rows_absent", "setconfig_not_list", "applying", "item_not_text", "empty", "none_applying"], .value, none, none⟩, ⟨"file_settings", .string, false, some ["snapshot_unread", "views_unknown", "view_unreadable", "absent", "not_list", "row_not_object", "column_absent", "entries_unread", "not_listed", "twice", "declared_absent", "unreadable", "missing", "unsupported", "other", "empty_beside_rows", "observed_beside_none", "rows_differ", "rows_absent", "error_row", "empty", "no_error_row"], .value, none, none⟩], none⟩,
    ⟨"po.extension", [⟨"extname", .string, false, some ["amcheck", "intarray", "pg_trgm", "plperl"], .identity, none, none⟩, ⟨"extensions_read", .string, false, some ["listed", "absent_from_list", "snapshot_not_read", "section_absent", "not_list", "view_unreadable", "row_not_object", "name_not_text", "views_not_list", "views_unknown", "entries_unread", "not_listed", "twice", "declared_absent", "unreadable", "missing", "unsupported", "other", "empty_beside_rows", "observed_beside_none", "rows_differ", "rows_absent"], .value, none, none⟩, ⟨"members_read", .string, false, some ["listed", "absent_from_list", "snapshot_not_read", "section_absent", "not_list", "row_not_object", "name_not_text", "entries_unread", "not_listed", "twice", "declared_absent", "unreadable", "missing", "unsupported", "other", "empty_beside_rows", "observed_beside_none", "rows_differ", "rows_absent"], .value, none, none⟩, ⟨"databases_read", .string, false, some ["one_connected", "snapshot_not_read", "section_absent", "not_list", "row_not_object", "name_not_text", "name_empty", "no_connected", "many_connected"], .value, none, none⟩, ⟨"others", .string, false, some ["none", "some", "databases_not_read"], .value, none, none⟩], none⟩,
    ⟨"po.function_doc", [⟨"doc", .string, false, some ["snapshot"], .identity, none, none⟩, ⟨"functions_read", .string, false, some ["complete", "snapshot_not_read", "views_unknown", "view_unreadable", "absent", "not_list", "row_not_object", "column_absent", "column_null", "key_twice", "entries_unread", "not_listed", "twice", "declared_absent", "unreadable", "missing", "unsupported", "other", "empty_beside_rows", "observed_beside_none", "rows_differ", "rows_absent"], .value, none, none⟩], none⟩,
    ⟨"po.function_item", [⟨"index", .integer, false, none, .identity, none, none⟩, ⟨"schema", .string, true, none, .value, none, none⟩, ⟨"schema_word", .string, false, some ["system", "user", "not_text", "withheld"], .value, none, none⟩, ⟨"proname", .string, true, none, .value, none, none⟩, ⟨"arguments", .string, true, none, .value, none, none⟩, ⟨"owner", .string, true, none, .value, none, none⟩, ⟨"names_word", .string, false, some ["texts", "not_text", "withheld"], .value, none, none⟩, ⟨"definer_word", .string, false, some ["definer", "invoker", "not_boolean"], .value, none, none⟩, ⟨"path_word", .string, false, some ["not_set", "set", "withheld", "unsplit", "config_not_list"], .value, none, none⟩, ⟨"path_last", .string, true, none, .value, none, none⟩, ⟨"acl_word", .string, false, some ["null", "listed", "empty", "item_unread", "not_list"], .value, none, none⟩], none⟩,
    ⟨"po.function_acl_item", [⟨"function", .integer, false, none, .identity, none, none⟩, ⟨"index", .integer, false, none, .identity, none, none⟩, ⟨"execute", .boolean, false, none, .value, none, none⟩, ⟨"to_all", .boolean, false, none, .value, none, none⟩], none⟩,
    ⟨"po.function_path_item", [⟨"function", .integer, false, none, .identity, none, none⟩, ⟨"index", .integer, false, none, .identity, none, none⟩, ⟨"name", .string, false, none, .value, none, none⟩], none⟩,
    ⟨"po.section_read", [⟨"section", .string, false, some ["collection", "databases", "replication_slots", "publications", "subscriptions", "subscription_rels", "pg_settings"], .identity, none, none⟩, ⟨"word", .string, false, some ["complete", "absent", "not_object", "not_list", "row_not_object", "column_absent", "column_null", "key_not_text", "key_not_unique", "views_unknown", "view_unreadable", "views_not_list", "role_not_name", "major_not_read", "entries_unread", "not_listed", "twice", "declared_absent", "unreadable", "missing", "unsupported", "other", "observed_no_rows", "empty_beside_rows", "rows_differ", "rows_absent", "keys_differ"], .value, none, none⟩, ⟨"rows", .string, false, some ["none", "some", "not_read"], .value, none, none⟩], none⟩,
    ⟨"po.repl_doc", [⟨"doc", .string, false, some ["snapshot"], .identity, none, none⟩, ⟨"physical_slots", .string, false, some ["empty", "some", "collection_not_read", "section_not_read", "database_not_read", "setting_not_read", "list_not_whole"], .value, none, none⟩, ⟨"publications", .string, false, some ["empty", "some", "collection_not_read", "section_not_read", "database_not_read", "setting_not_read", "list_not_whole"], .value, none, none⟩, ⟨"subscription_rels", .string, false, some ["empty", "some", "collection_not_read", "section_not_read", "database_not_read", "setting_not_read", "list_not_whole"], .value, none, none⟩, ⟨"subscriptions", .string, false, some ["empty", "some", "collection_not_read", "section_not_read", "database_not_read", "setting_not_read", "list_not_whole"], .value, none, none⟩, ⟨"server_channels", .string, false, some ["empty", "some", "collection_not_read", "section_not_read", "database_not_read", "setting_not_read", "list_not_whole"], .value, none, none⟩, ⟨"privilege_test", .string, false, some ["not_read"], .value, none, none⟩], none⟩,
    ⟨"po.repl_item", [⟨"list", .string, false, some ["replication_slots", "publications", "subscriptions", "subscription_rels"], .identity, none, none⟩, ⟨"index", .integer, false, none, .identity, none, none⟩, ⟨"name", .string, true, none, .value, none, none⟩, ⟨"schema", .string, true, none, .value, none, none⟩, ⟨"relname", .string, true, none, .value, none, none⟩, ⟨"word", .string, false, some ["logical", "not_logical", "listed", "conninfo_text", "conninfo_withheld", "conninfo_not_text", "withheld"], .value, none, none⟩], none⟩,
    ⟨"po.member_named", [⟨"index", .integer, false, none, .identity, none, none⟩, ⟨"member", .string, false, none, .identity, none, none⟩, ⟨"role", .string, false, none, .identity, none, none⟩, ⟨"admin", .string, false, some ["true", "false", "null", "absent", "not_boolean"], .value, none, none⟩, ⟨"inherit", .string, false, some ["true", "false", "null", "absent", "not_boolean", "not_in_major", "major_not_read"], .value, none, none⟩, ⟨"set", .string, false, some ["true", "false", "null", "absent", "not_boolean", "not_in_major", "major_not_read"], .value, none, none⟩, ⟨"grantor", .string, false, none, .value, none, none⟩, ⟨"grantor_word", .string, false, some ["text", "null", "absent", "not_text", "withheld"], .value, none, none⟩, ⟨"member_word", .string, false, some ["withheld", "role_withheld", "collection", "side_file_not_read", "other"], .value, none, none⟩], none⟩,
    ⟨"po.member_doc", [⟨"doc", .string, false, some ["snapshot"], .identity, none, none⟩, ⟨"memberships_read", .string, false, some ["complete", "unread", "row_unreadable"], .value, none, none⟩, ⟨"list_word", .string, false, some ["observed", "observed_empty", "declared_absent", "unreadable", "missing", "unsupported", "other", "not_listed", "twice", "entries_unread", "views_unknown", "view_unreadable", "empty_beside_rows", "observed_beside_none", "rows_differ", "rows_absent"], .value, none, none⟩, ⟨"collection_role", .string, false, none, .value, none, none⟩, ⟨"collection_word", .string, false, some ["named", "not_named", "side_file_not_read"], .value, none, none⟩, ⟨"signal_backend", .string, false, some ["present", "absent", "not_read"], .value, none, none⟩, ⟨"signal_not_read", .string, false, some ["none", "memberships_not_read", "row_unreadable", "side_file_not_read", "list_not_whole", "name_withheld", "roles_not_read", "rolsuper_not_read"], .value, none, none⟩, ⟨"signal_witness", .string, false, none, .value, none, none⟩], none⟩,
    ⟨"po.policy_item", [⟨"index", .integer, false, none, .identity, none, none⟩, ⟨"schema", .string, false, none, .identity, none, none⟩, ⟨"relation", .string, false, none, .identity, none, none⟩, ⟨"name", .string, false, none, .identity, none, none⟩, ⟨"command", .string, false, some ["select", "insert", "update", "delete", "all", "other"], .value, none, none⟩, ⟨"mode", .string, false, some ["permissive", "restrictive", "not_boolean"], .value, none, none⟩, ⟨"roles_word", .string, false, some ["listed", "empty", "unreadable", "withheld"], .value, none, none⟩], none⟩,
    ⟨"po.policy_role", [⟨"policy", .integer, false, none, .identity, none, none⟩, ⟨"place", .integer, false, none, .identity, none, none⟩, ⟨"role", .string, false, none, .value, none, none⟩], none⟩,
    ⟨"po.policy_doc", [⟨"doc", .string, false, some ["snapshot"], .identity, none, none⟩, ⟨"policies_read", .string, false, some ["complete", "unread", "row_unreadable", "name_withheld"], .value, none, none⟩, ⟨"list_word", .string, false, some ["observed", "observed_empty", "declared_absent", "unreadable", "missing", "unsupported", "other", "not_listed", "twice", "entries_unread", "views_unknown", "view_unreadable", "empty_beside_rows", "observed_beside_none", "rows_differ", "rows_absent"], .value, none, none⟩, ⟨"any_policy", .string, false, some ["present", "absent", "not_read"], .value, none, none⟩, ⟨"any_not_read", .string, false, some ["none", "policies_not_read", "row_unreadable", "side_file_not_read", "list_not_whole", "name_withheld"], .value, none, none⟩, ⟨"any_witness", .string, false, none, .value, none, none⟩], none⟩,
    ⟨"po.role_row", [⟨"index", .integer, false, none, .identity, none, none⟩, ⟨"can_login", .string, false, some ["true", "false", "not_read"], .value, none, none⟩, ⟨"superuser", .string, false, some ["true", "false", "not_read"], .value, none, none⟩, ⟨"member_word", .string, false, some ["collection", "side_file_not_read", "no_name", "withheld", "other"], .value, none, none⟩], none⟩,
    ⟨"po.cve_precondition", [⟨"cve", .string, false, some ["CVE-2026-2006", "CVE-2026-2003", "CVE-2023-5869", "CVE-2023-5868"], .identity, none, none⟩, ⟨"advisory", .string, false, some ["daeb2fc88a68e5fd02f4a27a1207978de4c707652105c469a8b123dd24394297", "c3c39540203c814c5decb8b6ed9779fa43d1d2e6a7412cfab629fc70be2a6044", "6d62a0a7bbb053437f58853566b4fff7350568d050090629cd3c3526491d1015", "32e78c6a7724b7fed95676a18e1dbf73f2890eac7c3c28f0c2f4b55345019718"], .value, none, none⟩, ⟨"word", .string, false, some ["present", "absent", "not_read"], .value, none, none⟩, ⟨"witness", .string, true, none, .value, none, none⟩, ⟨"unread", .string, false, some ["none", "roles_not_collected", "collection_role_unnamed", "role_row_unreadable", "role_name_withheld", "roles_views_unknown", "roles_view_unreadable", "roles_entries_unread", "roles_not_listed", "roles_listed_twice", "roles_status_not_observed", "roles_observed_beside_none", "roles_rows_absent", "roles_rows_differ", "collector_sum_not_stated", "collector_sum_not_named", "collection_role_row_absent", "least_privilege_not_read"], .value, none, none⟩], none⟩,
    ⟨"po.collector", [⟨"doc", .string, false, some ["sidecar"], .identity, none, none⟩, ⟨"tool", .string, true, none, .value, none, none⟩, ⟨"tool_word", .string, false, some ["read", "side_file_not_read", "collector_absent", "collector_not_object", "member_absent", "not_a_text", "empty_text"], .value, none, none⟩, ⟨"tool_sha256", .string, true, none, .value, none, none⟩, ⟨"tool_sha256_word", .string, false, some ["read", "side_file_not_read", "collector_absent", "collector_not_object", "member_absent", "not_a_text", "not_hex64"], .value, none, none⟩, ⟨"queries_sha256", .string, true, none, .value, none, none⟩, ⟨"queries_sha256_word", .string, false, some ["read", "side_file_not_read", "collector_absent", "collector_not_object", "member_absent", "not_a_text", "not_hex64"], .value, none, none⟩, ⟨"source_word", .string, false, some ["source_read", "collector_unread", "sum_not_stated"], .value, none, none⟩], none⟩,
    ⟨"po.collection_privilege", [⟨"doc", .string, false, some ["snapshot"], .identity, none, none⟩, ⟨"word", .string, false, some ["least_privilege", "elevated", "not_read"], .value, none, none⟩, ⟨"elevation", .string, false, some ["none", "admin_option", "owner", "default_privileges", "grant", "attribute", "membership"], .value, none, none⟩, ⟨"witness", .string, true, none, .value, none, none⟩, ⟨"unread", .string, false, some ["none", "absent", "not_object", "column_absent", "column_null", "views_not_list", "role_not_name", "views_unknown", "view_unreadable", "major_not_read", "not_list", "row_not_object", "key_not_text", "key_not_unique", "entries_unread", "not_listed", "twice", "declared_absent", "unreadable", "missing", "unsupported", "other", "observed_no_rows", "empty_beside_rows", "rows_differ", "rows_absent", "collection_role_unnamed", "role_row_absent", "column_not_text", "relkind_unclassified", "base_tables_on_table", "pg_catalog_absent", "role_named_absent", "member_not_role", "acl_not_list", "role_row_disagrees", "keys_differ", "acl_item_not_text", "acl_item_not_read", "role_named_public", "name_withheld"], .value, none, none⟩, ⟨"section", .string, false, some ["none", "collection", "roles", "memberships", "databases", "schemas", "functions", "objects", "publications", "policies", "pg_db_role_setting", "default_acl"], .value, none, none⟩], none⟩,
    ⟨"po.priv_query", [⟨"index", .integer, false, none, .identity, none, none⟩, ⟨"role", .string, true, none, .value, none, none⟩, ⟨"object", .string, true, none, .value, none, none⟩, ⟨"privilege", .string, true, none, .value, none, none⟩, ⟨"form", .string, false, some ["read", "row_not_object", "role_not_text", "object_not_text", "privilege_not_text"], .value, none, none⟩, ⟨"bind", .string, false, some ["bound", "form_not_read", "not_read", "role_not_a_role", "collection_role_set_aside", "object_not_a_relation", "object_name_shared", "object_owner_not_a_role", "privilege_not_a_table_privilege", "role_withheld", "object_owner_withheld"], .value, none, none⟩], none⟩,
    ⟨"po.priv_answer", [⟨"index", .integer, false, none, .identity, none, none⟩, ⟨"answer", .string, false, some ["held", "not_held", "not_read"], .value, none, none⟩, ⟨"how", .string, false, some ["direct", "inherited", "superuser", "after_set", "none"], .value, none, none⟩, ⟨"witness", .string, true, none, .value, none, none⟩, ⟨"unread", .string, false, some ["none", "acl_not_list", "acl_item_not_read", "acl_grantor_not_a_role", "acl_public_grant_option", "database_owner_grant", "broad_data_role", "acl_name_withheld"], .value, none, none⟩], none⟩,
    ⟨"po.priv_doc", [⟨"doc", .string, false, some ["declaration"], .identity, none, none⟩, ⟨"declaration", .string, false, some ["not_handed", "unreadable", "not_object", "key_absent", "not_list", "empty", "over_cap", "row_not_read", "lists_not_read", "row_not_bound", "usable"], .value, none, none⟩, ⟨"queries", .integer, false, none, .value, none, none⟩, ⟨"lists", .string, false, some ["none", "major_not_read", "objects_not_whole", "roles_not_whole", "memberships_not_whole", "explorer_cap"], .value, none, none⟩, ⟨"why", .string, false, some ["none", "not_observed", "disagreeing", "out_of_range", "views_unknown", "view_unreadable", "entries_unread", "not_listed", "twice", "other", "declared_absent", "unreadable", "missing", "unsupported", "list_unread", "crossed_empty", "crossed_rows", "rows_differ", "rows_absent", "snapshot_unread", "absent", "not_list", "row_not_object", "column_absent", "column_null", "name_not_text", "relkind_unclassified", "bases_on_relation", "not_unique", "roles_views_unknown", "roles_view_unreadable", "roles_entries_unread", "roles_not_listed", "roles_listed_twice", "roles_status_not_observed", "roles_rows_differ", "collector_sum_not_stated", "collector_sum_not_named", "role_row_unreadable", "row_unreadable", "membership_role_unknown", "option_not_read", "roles_over_cap", "memberships_over_cap", "role_named_public", "role_name_withheld", "name_withheld"], .value, none, none⟩, ⟨"answer", .string, false, some ["held", "not_held", "not_read", "no_usable_declaration"], .value, none, none⟩, ⟨"witness", .string, true, none, .value, none, none⟩, ⟨"unread", .string, false, some ["none", "acl_not_list", "acl_item_not_read", "acl_grantor_not_a_role", "acl_public_grant_option", "database_owner_grant", "broad_data_role", "acl_name_withheld"], .value, none, none⟩], none⟩]

/-- KINDS.answers.json's kinds. -/
def answerKinds : List KindDecl :=
  [
    ⟨"poa.admission_part", [⟨"file", .string, true, some ["catalog_snapshot", "collection_sidecar", "timing", "command_line", "declaration", "clients", "pg_hba_conf", "postgresql_conf", "postgresql_auto_conf"], .identity, none, none⟩, ⟨"area", .string, false, some ["all"], .identity, none, none⟩, ⟨"check", .string, false, some ["admission"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "deviates", "representation", "missing_method", "not_observed", "missing_baseline", "needs_intent", "vacuous", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"poa.sd4_part_doc", [⟨"doc", .string, true, some ["snapshot"], .identity, none, none⟩, ⟨"area", .string, false, some ["m6"], .identity, none, none⟩, ⟨"check", .string, false, some ["schemas_word", "pubacl"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "deviates", "representation", "missing_method", "not_observed", "missing_baseline", "needs_intent", "vacuous", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"poa.sd4", [⟨"schema", .string, true, none, .identity, none, none⟩, ⟨"index", .integer, true, none, .identity, none, none⟩, ⟨"area", .string, false, some ["m6"], .identity, none, none⟩, ⟨"obligation", .string, false, some ["SD-4-OB"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "deviates", "representation", "missing_method", "not_observed", "missing_baseline", "needs_intent", "vacuous", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"poa.cve_major_part", [⟨"doc", .string, true, some ["snapshot"], .identity, none, none⟩, ⟨"area", .string, false, some ["cve"], .identity, none, none⟩, ⟨"check", .string, false, some ["major"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "deviates", "representation", "missing_method", "not_observed", "missing_baseline", "needs_intent", "vacuous", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"poa.cve_2018_1058", [⟨"doc", .string, true, some ["sidecar"], .identity, none, none⟩, ⟨"area", .string, false, some ["cve"], .identity, none, none⟩, ⟨"obligation", .string, false, some ["CVE-2018-1058"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "deviates", "representation", "missing_method", "not_observed", "missing_baseline", "needs_intent", "vacuous", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"poa.cve_2024_7348", [⟨"doc", .string, true, some ["sidecar"], .identity, none, none⟩, ⟨"area", .string, false, some ["cve"], .identity, none, none⟩, ⟨"obligation", .string, false, some ["CVE-2024-7348"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "deviates", "representation", "missing_method", "not_observed", "missing_baseline", "needs_intent", "vacuous", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"poa.cve_2023_2454", [⟨"doc", .string, true, some ["sidecar"], .identity, none, none⟩, ⟨"area", .string, false, some ["cve"], .identity, none, none⟩, ⟨"obligation", .string, false, some ["CVE-2023-2454"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "deviates", "representation", "missing_method", "not_observed", "missing_baseline", "needs_intent", "vacuous", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"poa.cve_2023_39418", [⟨"doc", .string, true, some ["sidecar"], .identity, none, none⟩, ⟨"area", .string, false, some ["cve"], .identity, none, none⟩, ⟨"obligation", .string, false, some ["CVE-2023-39418"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "deviates", "representation", "missing_method", "not_observed", "missing_baseline", "needs_intent", "vacuous", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"poa.cve_2023_5870", [⟨"doc", .string, true, some ["sidecar"], .identity, none, none⟩, ⟨"area", .string, false, some ["cve"], .identity, none, none⟩, ⟨"obligation", .string, false, some ["CVE-2023-5870"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "deviates", "representation", "missing_method", "not_observed", "missing_baseline", "needs_intent", "vacuous", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"poa.cve_2024_0985", [⟨"doc", .string, true, some ["sidecar"], .identity, none, none⟩, ⟨"area", .string, false, some ["cve"], .identity, none, none⟩, ⟨"obligation", .string, false, some ["CVE-2024-0985"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "deviates", "representation", "missing_method", "not_observed", "missing_baseline", "needs_intent", "vacuous", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"poa.cve_2024_10976", [⟨"doc", .string, true, some ["sidecar"], .identity, none, none⟩, ⟨"area", .string, false, some ["cve"], .identity, none, none⟩, ⟨"obligation", .string, false, some ["CVE-2024-10976"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "deviates", "representation", "missing_method", "not_observed", "missing_baseline", "needs_intent", "vacuous", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"poa.cve_2025_8713", [⟨"doc", .string, true, some ["sidecar"], .identity, none, none⟩, ⟨"area", .string, false, some ["cve"], .identity, none, none⟩, ⟨"obligation", .string, false, some ["CVE-2025-8713"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "deviates", "representation", "missing_method", "not_observed", "missing_baseline", "needs_intent", "vacuous", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"poa.cve_2026_14666", [⟨"doc", .string, true, some ["sidecar"], .identity, none, none⟩, ⟨"area", .string, false, some ["cve"], .identity, none, none⟩, ⟨"obligation", .string, false, some ["CVE-2026-14666"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "deviates", "representation", "missing_method", "not_observed", "missing_baseline", "needs_intent", "vacuous", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"poa.cve_2026_14672", [⟨"doc", .string, true, some ["sidecar"], .identity, none, none⟩, ⟨"area", .string, false, some ["cve"], .identity, none, none⟩, ⟨"obligation", .string, false, some ["CVE-2026-14672"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "deviates", "representation", "missing_method", "not_observed", "missing_baseline", "needs_intent", "vacuous", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"poa.cve_2026_14673", [⟨"doc", .string, true, some ["sidecar"], .identity, none, none⟩, ⟨"area", .string, false, some ["cve"], .identity, none, none⟩, ⟨"obligation", .string, false, some ["CVE-2026-14673"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "deviates", "representation", "missing_method", "not_observed", "missing_baseline", "needs_intent", "vacuous", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"poa.cve_2026_14681", [⟨"doc", .string, true, some ["sidecar"], .identity, none, none⟩, ⟨"area", .string, false, some ["cve"], .identity, none, none⟩, ⟨"obligation", .string, false, some ["CVE-2026-14681"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "deviates", "representation", "missing_method", "not_observed", "missing_baseline", "needs_intent", "vacuous", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"poa.cve_2026_6471", [⟨"doc", .string, true, some ["sidecar"], .identity, none, none⟩, ⟨"area", .string, false, some ["cve"], .identity, none, none⟩, ⟨"obligation", .string, false, some ["CVE-2026-6471"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "deviates", "representation", "missing_method", "not_observed", "missing_baseline", "needs_intent", "vacuous", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"poa.cve_2026_14676", [⟨"doc", .string, true, some ["sidecar"], .identity, none, none⟩, ⟨"area", .string, false, some ["cve"], .identity, none, none⟩, ⟨"obligation", .string, false, some ["CVE-2026-14676"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "deviates", "representation", "missing_method", "not_observed", "missing_baseline", "needs_intent", "vacuous", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"poa.cve_2021_23214", [⟨"doc", .string, true, some ["sidecar"], .identity, none, none⟩, ⟨"area", .string, false, some ["cve"], .identity, none, none⟩, ⟨"obligation", .string, false, some ["CVE-2021-23214"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "deviates", "representation", "missing_method", "not_observed", "missing_baseline", "needs_intent", "vacuous", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"poa.cve_2026_2006", [⟨"doc", .string, true, some ["sidecar"], .identity, none, none⟩, ⟨"area", .string, false, some ["cve"], .identity, none, none⟩, ⟨"obligation", .string, false, some ["CVE-2026-2006"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "deviates", "representation", "missing_method", "not_observed", "missing_baseline", "needs_intent", "vacuous", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"poa.cve_2026_2003", [⟨"doc", .string, true, some ["sidecar"], .identity, none, none⟩, ⟨"area", .string, false, some ["cve"], .identity, none, none⟩, ⟨"obligation", .string, false, some ["CVE-2026-2003"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "deviates", "representation", "missing_method", "not_observed", "missing_baseline", "needs_intent", "vacuous", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"poa.cve_2025_4207", [⟨"doc", .string, true, some ["sidecar"], .identity, none, none⟩, ⟨"area", .string, false, some ["cve"], .identity, none, none⟩, ⟨"obligation", .string, false, some ["CVE-2025-4207"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "deviates", "representation", "missing_method", "not_observed", "missing_baseline", "needs_intent", "vacuous", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"poa.cve_2023_5869", [⟨"doc", .string, true, some ["sidecar"], .identity, none, none⟩, ⟨"area", .string, false, some ["cve"], .identity, none, none⟩, ⟨"obligation", .string, false, some ["CVE-2023-5869"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "deviates", "representation", "missing_method", "not_observed", "missing_baseline", "needs_intent", "vacuous", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"poa.cve_2023_5868", [⟨"doc", .string, true, some ["sidecar"], .identity, none, none⟩, ⟨"area", .string, false, some ["cve"], .identity, none, none⟩, ⟨"obligation", .string, false, some ["CVE-2023-5868"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "deviates", "representation", "missing_method", "not_observed", "missing_baseline", "needs_intent", "vacuous", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"poa.cve_2026_2007", [⟨"doc", .string, true, some ["sidecar"], .identity, none, none⟩, ⟨"area", .string, false, some ["cve"], .identity, none, none⟩, ⟨"obligation", .string, false, some ["CVE-2026-2007"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "deviates", "representation", "missing_method", "not_observed", "missing_baseline", "needs_intent", "vacuous", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"poa.cve_2026_2004", [⟨"doc", .string, true, some ["sidecar"], .identity, none, none⟩, ⟨"area", .string, false, some ["cve"], .identity, none, none⟩, ⟨"obligation", .string, false, some ["CVE-2026-2004"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "deviates", "representation", "missing_method", "not_observed", "missing_baseline", "needs_intent", "vacuous", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"poa.cve_2025_12817", [⟨"doc", .string, true, some ["sidecar"], .identity, none, none⟩, ⟨"area", .string, false, some ["cve"], .identity, none, none⟩, ⟨"obligation", .string, false, some ["CVE-2025-12817"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "deviates", "representation", "missing_method", "not_observed", "missing_baseline", "needs_intent", "vacuous", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"poa.cve_2023_39417", [⟨"doc", .string, true, some ["sidecar"], .identity, none, none⟩, ⟨"area", .string, false, some ["cve"], .identity, none, none⟩, ⟨"obligation", .string, false, some ["CVE-2023-39417"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "deviates", "representation", "missing_method", "not_observed", "missing_baseline", "needs_intent", "vacuous", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"poa.cve_2024_10979", [⟨"doc", .string, true, some ["sidecar"], .identity, none, none⟩, ⟨"area", .string, false, some ["cve"], .identity, none, none⟩, ⟨"obligation", .string, false, some ["CVE-2024-10979"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "deviates", "representation", "missing_method", "not_observed", "missing_baseline", "needs_intent", "vacuous", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"poa.cve_2026_14670", [⟨"doc", .string, true, some ["sidecar"], .identity, none, none⟩, ⟨"area", .string, false, some ["cve"], .identity, none, none⟩, ⟨"obligation", .string, false, some ["CVE-2026-14670"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "deviates", "representation", "missing_method", "not_observed", "missing_baseline", "needs_intent", "vacuous", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"poa.cve_2024_4317", [⟨"doc", .string, true, some ["sidecar"], .identity, none, none⟩, ⟨"area", .string, false, some ["cve"], .identity, none, none⟩, ⟨"obligation", .string, false, some ["CVE-2024-4317"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "deviates", "representation", "missing_method", "not_observed", "missing_baseline", "needs_intent", "vacuous", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"poa.cve_2026_6469", [⟨"doc", .string, true, some ["sidecar"], .identity, none, none⟩, ⟨"area", .string, false, some ["cve"], .identity, none, none⟩, ⟨"obligation", .string, false, some ["CVE-2026-6469"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "deviates", "representation", "missing_method", "not_observed", "missing_baseline", "needs_intent", "vacuous", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"poa.cve_2026_14677", [⟨"doc", .string, true, some ["sidecar"], .identity, none, none⟩, ⟨"area", .string, false, some ["cve"], .identity, none, none⟩, ⟨"obligation", .string, false, some ["CVE-2026-14677"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "deviates", "representation", "missing_method", "not_observed", "missing_baseline", "needs_intent", "vacuous", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"poa.cve_2026_6470", [⟨"doc", .string, true, some ["sidecar"], .identity, none, none⟩, ⟨"area", .string, false, some ["cve"], .identity, none, none⟩, ⟨"obligation", .string, false, some ["CVE-2026-6470"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "deviates", "representation", "missing_method", "not_observed", "missing_baseline", "needs_intent", "vacuous", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"poa.cve_2025_8715", [⟨"doc", .string, true, some ["sidecar"], .identity, none, none⟩, ⟨"area", .string, false, some ["cve"], .identity, none, none⟩, ⟨"obligation", .string, false, some ["CVE-2025-8715"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "deviates", "representation", "missing_method", "not_observed", "missing_baseline", "needs_intent", "vacuous", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"poa.su4_part_doc", [⟨"doc", .string, true, some ["snapshot"], .identity, none, none⟩, ⟨"area", .string, false, some ["m7"], .identity, none, none⟩, ⟨"check", .string, false, some ["memberships"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "deviates", "representation", "missing_method", "not_observed", "missing_baseline", "needs_intent", "vacuous", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"poa.su4", [⟨"index", .integer, true, none, .identity, none, none⟩, ⟨"area", .string, false, some ["m7"], .identity, none, none⟩, ⟨"obligation", .string, false, some ["SU-4-OB"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "deviates", "representation", "missing_method", "not_observed", "missing_baseline", "needs_intent", "vacuous", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"poa.rep2", [⟨"doc", .string, true, some ["snapshot"], .identity, none, none⟩, ⟨"area", .string, false, some ["repl"], .identity, none, none⟩, ⟨"obligation", .string, false, some ["REP-2-OB"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "deviates", "representation", "missing_method", "not_observed", "missing_baseline", "needs_intent", "vacuous", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"poa.lr2", [⟨"doc", .string, true, some ["snapshot"], .identity, none, none⟩, ⟨"area", .string, false, some ["repl"], .identity, none, none⟩, ⟨"obligation", .string, false, some ["LR-2-OB"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "deviates", "representation", "missing_method", "not_observed", "missing_baseline", "needs_intent", "vacuous", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"poa.lr2_apply", [⟨"doc", .string, true, some ["snapshot"], .identity, none, none⟩, ⟨"area", .string, false, some ["repl"], .identity, none, none⟩, ⟨"obligation", .string, false, some ["LR-2-APPLY-OB"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "deviates", "representation", "missing_method", "not_observed", "missing_baseline", "needs_intent", "vacuous", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"poa.lr3", [⟨"doc", .string, true, some ["snapshot"], .identity, none, none⟩, ⟨"area", .string, false, some ["repl"], .identity, none, none⟩, ⟨"obligation", .string, false, some ["LR-3-OB"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "deviates", "representation", "missing_method", "not_observed", "missing_baseline", "needs_intent", "vacuous", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"poa.lr4", [⟨"doc", .string, true, some ["snapshot"], .identity, none, none⟩, ⟨"area", .string, false, some ["repl"], .identity, none, none⟩, ⟨"obligation", .string, false, some ["LR-4-OB"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "deviates", "representation", "missing_method", "not_observed", "missing_baseline", "needs_intent", "vacuous", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"poa.tls1", [⟨"doc", .string, true, some ["snapshot"], .identity, none, none⟩, ⟨"area", .string, false, some ["repl"], .identity, none, none⟩, ⟨"obligation", .string, false, some ["TLS-1-OB"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "deviates", "representation", "missing_method", "not_observed", "missing_baseline", "needs_intent", "vacuous", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"poa.priv1", [⟨"doc", .string, true, some ["declaration"], .identity, none, none⟩, ⟨"area", .string, false, some ["m1"], .identity, none, none⟩, ⟨"obligation", .string, false, some ["PRIV-1"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "deviates", "representation", "missing_method", "not_observed", "missing_baseline", "needs_intent", "vacuous", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"poa.fold_part_sd4ob", [⟨"part", .string, false, some ["sd4", "admission", "sd4_doc"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "deviates", "representation", "missing_method", "not_observed", "missing_baseline", "needs_intent", "vacuous", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"poa.fold_part_cve20181058", [⟨"part", .string, false, some ["cve_2018_1058", "cve_major"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "deviates", "representation", "missing_method", "not_observed", "missing_baseline", "needs_intent", "vacuous", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"poa.fold_part_cve20247348", [⟨"part", .string, false, some ["cve_2024_7348", "cve_major"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "deviates", "representation", "missing_method", "not_observed", "missing_baseline", "needs_intent", "vacuous", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"poa.fold_part_cve20232454", [⟨"part", .string, false, some ["cve_2023_2454", "cve_major"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "deviates", "representation", "missing_method", "not_observed", "missing_baseline", "needs_intent", "vacuous", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"poa.fold_part_cve202339418", [⟨"part", .string, false, some ["cve_2023_39418", "cve_major"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "deviates", "representation", "missing_method", "not_observed", "missing_baseline", "needs_intent", "vacuous", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"poa.fold_part_cve20235870", [⟨"part", .string, false, some ["cve_2023_5870", "cve_major"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "deviates", "representation", "missing_method", "not_observed", "missing_baseline", "needs_intent", "vacuous", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"poa.fold_part_cve20240985", [⟨"part", .string, false, some ["cve_2024_0985", "cve_major"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "deviates", "representation", "missing_method", "not_observed", "missing_baseline", "needs_intent", "vacuous", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"poa.fold_part_cve202410976", [⟨"part", .string, false, some ["cve_2024_10976", "cve_major"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "deviates", "representation", "missing_method", "not_observed", "missing_baseline", "needs_intent", "vacuous", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"poa.fold_part_cve20258713", [⟨"part", .string, false, some ["cve_2025_8713", "cve_major"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "deviates", "representation", "missing_method", "not_observed", "missing_baseline", "needs_intent", "vacuous", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"poa.fold_part_cve202614666", [⟨"part", .string, false, some ["cve_2026_14666", "cve_major"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "deviates", "representation", "missing_method", "not_observed", "missing_baseline", "needs_intent", "vacuous", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"poa.fold_part_cve202614672", [⟨"part", .string, false, some ["cve_2026_14672", "cve_major"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "deviates", "representation", "missing_method", "not_observed", "missing_baseline", "needs_intent", "vacuous", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"poa.fold_part_cve202614673", [⟨"part", .string, false, some ["cve_2026_14673", "cve_major"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "deviates", "representation", "missing_method", "not_observed", "missing_baseline", "needs_intent", "vacuous", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"poa.fold_part_cve202614681", [⟨"part", .string, false, some ["cve_2026_14681", "cve_major"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "deviates", "representation", "missing_method", "not_observed", "missing_baseline", "needs_intent", "vacuous", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"poa.fold_part_cve20266471", [⟨"part", .string, false, some ["cve_2026_6471", "cve_major"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "deviates", "representation", "missing_method", "not_observed", "missing_baseline", "needs_intent", "vacuous", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"poa.fold_part_cve202614676", [⟨"part", .string, false, some ["cve_2026_14676", "cve_major"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "deviates", "representation", "missing_method", "not_observed", "missing_baseline", "needs_intent", "vacuous", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"poa.fold_part_cve202123214", [⟨"part", .string, false, some ["cve_2021_23214", "cve_major"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "deviates", "representation", "missing_method", "not_observed", "missing_baseline", "needs_intent", "vacuous", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"poa.fold_part_cve20262006", [⟨"part", .string, false, some ["cve_2026_2006", "cve_major"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "deviates", "representation", "missing_method", "not_observed", "missing_baseline", "needs_intent", "vacuous", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"poa.fold_part_cve20262003", [⟨"part", .string, false, some ["cve_2026_2003", "cve_major"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "deviates", "representation", "missing_method", "not_observed", "missing_baseline", "needs_intent", "vacuous", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"poa.fold_part_cve20254207", [⟨"part", .string, false, some ["cve_2025_4207", "cve_major"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "deviates", "representation", "missing_method", "not_observed", "missing_baseline", "needs_intent", "vacuous", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"poa.fold_part_cve20235869", [⟨"part", .string, false, some ["cve_2023_5869", "cve_major"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "deviates", "representation", "missing_method", "not_observed", "missing_baseline", "needs_intent", "vacuous", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"poa.fold_part_cve20235868", [⟨"part", .string, false, some ["cve_2023_5868", "cve_major"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "deviates", "representation", "missing_method", "not_observed", "missing_baseline", "needs_intent", "vacuous", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"poa.fold_part_cve20262007", [⟨"part", .string, false, some ["cve_2026_2007", "cve_major"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "deviates", "representation", "missing_method", "not_observed", "missing_baseline", "needs_intent", "vacuous", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"poa.fold_part_cve20262004", [⟨"part", .string, false, some ["cve_2026_2004", "cve_major"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "deviates", "representation", "missing_method", "not_observed", "missing_baseline", "needs_intent", "vacuous", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"poa.fold_part_cve202512817", [⟨"part", .string, false, some ["cve_2025_12817", "cve_major"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "deviates", "representation", "missing_method", "not_observed", "missing_baseline", "needs_intent", "vacuous", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"poa.fold_part_cve202339417", [⟨"part", .string, false, some ["cve_2023_39417", "cve_major"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "deviates", "representation", "missing_method", "not_observed", "missing_baseline", "needs_intent", "vacuous", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"poa.fold_part_cve202410979", [⟨"part", .string, false, some ["cve_2024_10979", "cve_major"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "deviates", "representation", "missing_method", "not_observed", "missing_baseline", "needs_intent", "vacuous", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"poa.fold_part_cve202614670", [⟨"part", .string, false, some ["cve_2026_14670", "cve_major"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "deviates", "representation", "missing_method", "not_observed", "missing_baseline", "needs_intent", "vacuous", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"poa.fold_part_cve20244317", [⟨"part", .string, false, some ["cve_2024_4317", "cve_major"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "deviates", "representation", "missing_method", "not_observed", "missing_baseline", "needs_intent", "vacuous", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"poa.fold_part_cve20266469", [⟨"part", .string, false, some ["cve_2026_6469", "cve_major"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "deviates", "representation", "missing_method", "not_observed", "missing_baseline", "needs_intent", "vacuous", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"poa.fold_part_cve202614677", [⟨"part", .string, false, some ["cve_2026_14677", "cve_major"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "deviates", "representation", "missing_method", "not_observed", "missing_baseline", "needs_intent", "vacuous", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"poa.fold_part_cve20266470", [⟨"part", .string, false, some ["cve_2026_6470", "cve_major"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "deviates", "representation", "missing_method", "not_observed", "missing_baseline", "needs_intent", "vacuous", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"poa.fold_part_cve20258715", [⟨"part", .string, false, some ["cve_2025_8715", "cve_major"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "deviates", "representation", "missing_method", "not_observed", "missing_baseline", "needs_intent", "vacuous", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"poa.fold_part_su4ob", [⟨"part", .string, false, some ["su4", "su4_doc"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "deviates", "representation", "missing_method", "not_observed", "missing_baseline", "needs_intent", "vacuous", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"poa.fold_part_rep2ob", [⟨"part", .string, false, some ["rep2", "admission", "cve_major"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "deviates", "representation", "missing_method", "not_observed", "missing_baseline", "needs_intent", "vacuous", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"poa.fold_part_lr2ob", [⟨"part", .string, false, some ["lr2", "admission", "cve_major"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "deviates", "representation", "missing_method", "not_observed", "missing_baseline", "needs_intent", "vacuous", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"poa.fold_part_lr2applyob", [⟨"part", .string, false, some ["lr2_apply", "admission", "cve_major"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "deviates", "representation", "missing_method", "not_observed", "missing_baseline", "needs_intent", "vacuous", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"poa.fold_part_lr3ob", [⟨"part", .string, false, some ["lr3", "admission", "cve_major"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "deviates", "representation", "missing_method", "not_observed", "missing_baseline", "needs_intent", "vacuous", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"poa.fold_part_lr4ob", [⟨"part", .string, false, some ["lr4", "admission", "cve_major"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "deviates", "representation", "missing_method", "not_observed", "missing_baseline", "needs_intent", "vacuous", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"poa.fold_part_tls1ob", [⟨"part", .string, false, some ["tls1", "admission", "cve_major"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "deviates", "representation", "missing_method", "not_observed", "missing_baseline", "needs_intent", "vacuous", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"poa.fold_part_priv1", [⟨"part", .string, false, some ["priv1", "admission", "cve_major"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "deviates", "representation", "missing_method", "not_observed", "missing_baseline", "needs_intent", "vacuous", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"poa.obligation", [⟨"obligation", .string, false, some ["SD-4-OB", "CVE-2018-1058", "CVE-2024-7348", "CVE-2023-2454", "CVE-2023-39418", "CVE-2023-5870", "CVE-2024-0985", "CVE-2024-10976", "CVE-2025-8713", "CVE-2026-14666", "CVE-2026-14672", "CVE-2026-14673", "CVE-2026-14681", "CVE-2026-6471", "CVE-2026-14676", "CVE-2021-23214", "CVE-2026-2006", "CVE-2026-2003", "CVE-2025-4207", "CVE-2023-5869", "CVE-2023-5868", "CVE-2026-2007", "CVE-2026-2004", "CVE-2025-12817", "CVE-2023-39417", "CVE-2024-10979", "CVE-2026-14670", "CVE-2024-4317", "CVE-2026-6469", "CVE-2026-14677", "CVE-2026-6470", "CVE-2025-8715", "SU-4-OB", "REP-2-OB", "LR-2-OB", "LR-2-APPLY-OB", "LR-3-OB", "LR-4-OB", "TLS-1-OB", "PRIV-1"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "deviates", "representation", "missing_method", "not_observed", "missing_baseline", "needs_intent", "vacuous", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩]

/-- The member lookups the two kinds files declare. -/
def members : List Member :=
  []

/-- Every lookup the two kinds files declare: a membership, a copy or a count. -/
def lookups : List Lookup :=
  [
    .copy ⟨"po.release_num", "pre_2026_2006", "po.cve_precondition", [(.literal (.str "CVE-2026-2006"), "cve")], "word", none⟩,
    .copy ⟨"po.release_num", "pre_2026_2003", "po.cve_precondition", [(.literal (.str "CVE-2026-2003"), "cve")], "word", none⟩,
    .copy ⟨"po.release_num", "pre_2023_5869", "po.cve_precondition", [(.literal (.str "CVE-2023-5869"), "cve")], "word", none⟩,
    .copy ⟨"po.release_num", "pre_2023_5868", "po.cve_precondition", [(.literal (.str "CVE-2023-5868"), "cve")], "word", none⟩,
    .copy ⟨"po.repl_doc", "privilege", "po.collection_privilege", [(.literal (.str "snapshot"), "doc")], "word", none⟩]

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
    ⟨"deviates", some .disproven, none⟩,
    ⟨"representation", some .notEstablished, none⟩,
    ⟨"missing_method", some .notEstablished, none⟩,
    ⟨"not_observed", some .notEstablished, none⟩,
    ⟨"missing_baseline", some .notEstablished, none⟩,
    ⟨"needs_intent", some .notEstablished, none⟩,
    ⟨"vacuous", some .notEstablished, none⟩,
    ⟨"no_case", none, none⟩]
  order := ["representation", "missing_method", "missing_baseline", "fails", "deviates", "not_observed", "needs_intent", "vacuous", "holds", "no_case"]

/-- WORDS.json's answer kinds, each with its stamp fields and their literals. -/
def answerStamps : List (String × List (String × List String)) :=
  [
    ("poa.admission_part", [("area", ["all"]), ("check", ["admission"])]),
    ("poa.sd4_part_doc", [("area", ["m6"]), ("check", ["schemas_word", "pubacl"])]),
    ("poa.sd4", [("area", ["m6"]), ("obligation", ["SD-4-OB"])]),
    ("poa.cve_major_part", [("area", ["cve"]), ("check", ["major"])]),
    ("poa.cve_2018_1058", [("area", ["cve"]), ("obligation", ["CVE-2018-1058"])]),
    ("poa.cve_2024_7348", [("area", ["cve"]), ("obligation", ["CVE-2024-7348"])]),
    ("poa.cve_2023_2454", [("area", ["cve"]), ("obligation", ["CVE-2023-2454"])]),
    ("poa.cve_2023_39418", [("area", ["cve"]), ("obligation", ["CVE-2023-39418"])]),
    ("poa.cve_2023_5870", [("area", ["cve"]), ("obligation", ["CVE-2023-5870"])]),
    ("poa.cve_2024_0985", [("area", ["cve"]), ("obligation", ["CVE-2024-0985"])]),
    ("poa.cve_2024_10976", [("area", ["cve"]), ("obligation", ["CVE-2024-10976"])]),
    ("poa.cve_2025_8713", [("area", ["cve"]), ("obligation", ["CVE-2025-8713"])]),
    ("poa.cve_2026_14666", [("area", ["cve"]), ("obligation", ["CVE-2026-14666"])]),
    ("poa.cve_2026_14672", [("area", ["cve"]), ("obligation", ["CVE-2026-14672"])]),
    ("poa.cve_2026_14673", [("area", ["cve"]), ("obligation", ["CVE-2026-14673"])]),
    ("poa.cve_2026_14681", [("area", ["cve"]), ("obligation", ["CVE-2026-14681"])]),
    ("poa.cve_2026_6471", [("area", ["cve"]), ("obligation", ["CVE-2026-6471"])]),
    ("poa.cve_2026_14676", [("area", ["cve"]), ("obligation", ["CVE-2026-14676"])]),
    ("poa.cve_2021_23214", [("area", ["cve"]), ("obligation", ["CVE-2021-23214"])]),
    ("poa.cve_2026_2006", [("area", ["cve"]), ("obligation", ["CVE-2026-2006"])]),
    ("poa.cve_2026_2003", [("area", ["cve"]), ("obligation", ["CVE-2026-2003"])]),
    ("poa.cve_2025_4207", [("area", ["cve"]), ("obligation", ["CVE-2025-4207"])]),
    ("poa.cve_2023_5869", [("area", ["cve"]), ("obligation", ["CVE-2023-5869"])]),
    ("poa.cve_2023_5868", [("area", ["cve"]), ("obligation", ["CVE-2023-5868"])]),
    ("poa.cve_2026_2007", [("area", ["cve"]), ("obligation", ["CVE-2026-2007"])]),
    ("poa.cve_2026_2004", [("area", ["cve"]), ("obligation", ["CVE-2026-2004"])]),
    ("poa.cve_2025_12817", [("area", ["cve"]), ("obligation", ["CVE-2025-12817"])]),
    ("poa.cve_2023_39417", [("area", ["cve"]), ("obligation", ["CVE-2023-39417"])]),
    ("poa.cve_2024_10979", [("area", ["cve"]), ("obligation", ["CVE-2024-10979"])]),
    ("poa.cve_2026_14670", [("area", ["cve"]), ("obligation", ["CVE-2026-14670"])]),
    ("poa.cve_2024_4317", [("area", ["cve"]), ("obligation", ["CVE-2024-4317"])]),
    ("poa.cve_2026_6469", [("area", ["cve"]), ("obligation", ["CVE-2026-6469"])]),
    ("poa.cve_2026_14677", [("area", ["cve"]), ("obligation", ["CVE-2026-14677"])]),
    ("poa.cve_2026_6470", [("area", ["cve"]), ("obligation", ["CVE-2026-6470"])]),
    ("poa.cve_2025_8715", [("area", ["cve"]), ("obligation", ["CVE-2025-8715"])]),
    ("poa.su4_part_doc", [("area", ["m7"]), ("check", ["memberships"])]),
    ("poa.su4", [("area", ["m7"]), ("obligation", ["SU-4-OB"])]),
    ("poa.rep2", [("area", ["repl"]), ("obligation", ["REP-2-OB"])]),
    ("poa.lr2", [("area", ["repl"]), ("obligation", ["LR-2-OB"])]),
    ("poa.lr2_apply", [("area", ["repl"]), ("obligation", ["LR-2-APPLY-OB"])]),
    ("poa.lr3", [("area", ["repl"]), ("obligation", ["LR-3-OB"])]),
    ("poa.lr4", [("area", ["repl"]), ("obligation", ["LR-4-OB"])]),
    ("poa.tls1", [("area", ["repl"]), ("obligation", ["TLS-1-OB"])]),
    ("poa.priv1", [("area", ["m1"]), ("obligation", ["PRIV-1"])]),
    ("poa.fold_part_sd4ob", [("part", ["sd4", "admission", "sd4_doc"])]),
    ("poa.fold_part_cve20181058", [("part", ["cve_2018_1058", "cve_major"])]),
    ("poa.fold_part_cve20247348", [("part", ["cve_2024_7348", "cve_major"])]),
    ("poa.fold_part_cve20232454", [("part", ["cve_2023_2454", "cve_major"])]),
    ("poa.fold_part_cve202339418", [("part", ["cve_2023_39418", "cve_major"])]),
    ("poa.fold_part_cve20235870", [("part", ["cve_2023_5870", "cve_major"])]),
    ("poa.fold_part_cve20240985", [("part", ["cve_2024_0985", "cve_major"])]),
    ("poa.fold_part_cve202410976", [("part", ["cve_2024_10976", "cve_major"])]),
    ("poa.fold_part_cve20258713", [("part", ["cve_2025_8713", "cve_major"])]),
    ("poa.fold_part_cve202614666", [("part", ["cve_2026_14666", "cve_major"])]),
    ("poa.fold_part_cve202614672", [("part", ["cve_2026_14672", "cve_major"])]),
    ("poa.fold_part_cve202614673", [("part", ["cve_2026_14673", "cve_major"])]),
    ("poa.fold_part_cve202614681", [("part", ["cve_2026_14681", "cve_major"])]),
    ("poa.fold_part_cve20266471", [("part", ["cve_2026_6471", "cve_major"])]),
    ("poa.fold_part_cve202614676", [("part", ["cve_2026_14676", "cve_major"])]),
    ("poa.fold_part_cve202123214", [("part", ["cve_2021_23214", "cve_major"])]),
    ("poa.fold_part_cve20262006", [("part", ["cve_2026_2006", "cve_major"])]),
    ("poa.fold_part_cve20262003", [("part", ["cve_2026_2003", "cve_major"])]),
    ("poa.fold_part_cve20254207", [("part", ["cve_2025_4207", "cve_major"])]),
    ("poa.fold_part_cve20235869", [("part", ["cve_2023_5869", "cve_major"])]),
    ("poa.fold_part_cve20235868", [("part", ["cve_2023_5868", "cve_major"])]),
    ("poa.fold_part_cve20262007", [("part", ["cve_2026_2007", "cve_major"])]),
    ("poa.fold_part_cve20262004", [("part", ["cve_2026_2004", "cve_major"])]),
    ("poa.fold_part_cve202512817", [("part", ["cve_2025_12817", "cve_major"])]),
    ("poa.fold_part_cve202339417", [("part", ["cve_2023_39417", "cve_major"])]),
    ("poa.fold_part_cve202410979", [("part", ["cve_2024_10979", "cve_major"])]),
    ("poa.fold_part_cve202614670", [("part", ["cve_2026_14670", "cve_major"])]),
    ("poa.fold_part_cve20244317", [("part", ["cve_2024_4317", "cve_major"])]),
    ("poa.fold_part_cve20266469", [("part", ["cve_2026_6469", "cve_major"])]),
    ("poa.fold_part_cve202614677", [("part", ["cve_2026_14677", "cve_major"])]),
    ("poa.fold_part_cve20266470", [("part", ["cve_2026_6470", "cve_major"])]),
    ("poa.fold_part_cve20258715", [("part", ["cve_2025_8715", "cve_major"])]),
    ("poa.fold_part_su4ob", [("part", ["su4", "su4_doc"])]),
    ("poa.fold_part_rep2ob", [("part", ["rep2", "admission", "cve_major"])]),
    ("poa.fold_part_lr2ob", [("part", ["lr2", "admission", "cve_major"])]),
    ("poa.fold_part_lr2applyob", [("part", ["lr2_apply", "admission", "cve_major"])]),
    ("poa.fold_part_lr3ob", [("part", ["lr3", "admission", "cve_major"])]),
    ("poa.fold_part_lr4ob", [("part", ["lr4", "admission", "cve_major"])]),
    ("poa.fold_part_tls1ob", [("part", ["tls1", "admission", "cve_major"])]),
    ("poa.fold_part_priv1", [("part", ["priv1", "admission", "cve_major"])]),
    ("poa.obligation", [("obligation", ["SD-4-OB", "CVE-2018-1058", "CVE-2024-7348", "CVE-2023-2454", "CVE-2023-39418", "CVE-2023-5870", "CVE-2024-0985", "CVE-2024-10976", "CVE-2025-8713", "CVE-2026-14666", "CVE-2026-14672", "CVE-2026-14673", "CVE-2026-14681", "CVE-2026-6471", "CVE-2026-14676", "CVE-2021-23214", "CVE-2026-2006", "CVE-2026-2003", "CVE-2025-4207", "CVE-2023-5869", "CVE-2023-5868", "CVE-2026-2007", "CVE-2026-2004", "CVE-2025-12817", "CVE-2023-39417", "CVE-2024-10979", "CVE-2026-14670", "CVE-2024-4317", "CVE-2026-6469", "CVE-2026-14677", "CVE-2026-6470", "CVE-2025-8715", "SU-4-OB", "REP-2-OB", "LR-2-OB", "LR-2-APPLY-OB", "LR-3-OB", "LR-4-OB", "TLS-1-OB", "PRIV-1"])])]

end Assure.PgObservedBaselineRules
