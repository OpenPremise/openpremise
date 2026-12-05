import profiles.RuleSetLookups
import profiles.RuleSetGaps
import grammar.OpsFold

/-! A profile group's rule set of the fourteenth operator as a term in the operator model's own types: the
print of tools/profile_rules_lean.py over the group's four files RULES.json, KINDS.maker.json,
KINDS.answers.json and WORDS.json, whose sha256 `source` holds. No line of this file is written by hand, and
it holds no theorem. What the term carries of the four files and what it leaves out is the program's own
text. -/

namespace Assure.MysqlDeclaredConnRules

open Assure.Vocab Assure.Ops Assure.RuleSet

/-- The four files this term is the print of, each with the sha256 of its bytes. -/
def source : List (String × String) :=
  [
    ("RULES.json", "5cf8b24ffb162c179a88dcc90f85262c7746954a65f92c3b2cf7b7b7e8857e54"),
    ("KINDS.maker.json", "8913acb6749ab57ab6c388f88979fdc0a3698f42a8374c5c9011ce037f880cb6"),
    ("KINDS.answers.json", "08d60a22173ad9994eabc11940d826e3f4f9f65e18ca3216ea58f67d02c9724a"),
    ("WORDS.json", "b36fddcac00c3f3bfe544fc22c95ab8c953b55c29eb7b70901c1462e5c410ba2")]

/-- RULES.json, row 0. -/
def rule0 : EachRule where
  row :=
    { rule_id := "admission", profile := "mysql-declared", schema_version := 1, phase := .parseBinding, priority := 0,
      source_order := 0, input_kind := ["my.intake"], bindings := ["over"], selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "mya.admission_part", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["my.intake", "my.intake"]
  relation := "my.intake"
  order := .source
  keys := [⟨⟨"doc"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"admission"⟩, "unread", [], none⟩], .selection, some "not_evaluated"⟩,
    ⟨2, [⟨.literal, ⟨"admission"⟩, "filter", [], none⟩], .selection, some "not_evaluated"⟩,
    ⟨3, [⟨.literal, ⟨"admission"⟩, "depth", [], none⟩], .selection, some "our_limit"⟩,
    ⟨4, [⟨.literal, ⟨"admission"⟩, "nodes", [], none⟩], .selection, some "our_limit"⟩,
    ⟨5, [⟨.literal, ⟨"admission"⟩, "text", [], none⟩], .selection, some "our_limit"⟩,
    ⟨6, [⟨.literal, ⟨"admission"⟩, "number", [], none⟩], .selection, some "our_limit"⟩,
    ⟨7, [⟨.literal, ⟨"admission"⟩, "lone_half", [], none⟩], .selection, some "not_evaluated"⟩,
    ⟨8, [⟨.literal, ⟨"admission"⟩, "admitted", [], none⟩], .selection, some "no_case"⟩,
    ⟨9, [], .selection, some "not_evaluated"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "all"⟩, ⟨⟨"check"⟩, none, some "admission"⟩]⟩
  expects := []
  cap := 4

/-- RULES.json, row 1. -/
def rule1 : EachRule where
  row :=
    { rule_id := "scope", profile := "mysql-declared", schema_version := 1, phase := .parseBinding, priority := 0,
      source_order := 1, input_kind := ["my.scope"], bindings := ["over"], selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "mya.scope_part", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["my.scope", "my.scope"]
  relation := "my.scope"
  order := .source
  keys := [⟨⟨"doc"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.member, ⟨"material"⟩, "", ["other_text", "other_type", "not_sent"], none⟩], .selection, some "not_evaluated"⟩,
    ⟨2, [⟨.literal, ⟨"series"⟩, "800", [], none⟩, ⟨.member, ⟨"exact_series"⟩, "", ["840", "970", "none", "other_type", "not_sent"], none⟩], .selection, some "representation"⟩,
    ⟨3, [⟨.literal, ⟨"series"⟩, "840", [], none⟩, ⟨.member, ⟨"exact_series"⟩, "", ["800", "970", "none", "other_type", "not_sent"], none⟩], .selection, some "representation"⟩,
    ⟨4, [⟨.literal, ⟨"series"⟩, "970", [], none⟩, ⟨.member, ⟨"exact_series"⟩, "", ["800", "840", "none", "other_type", "not_sent"], none⟩], .selection, some "representation"⟩,
    ⟨5, [⟨.member, ⟨"series"⟩, "", ["no_series", "other_type", "not_sent"], none⟩], .selection, some "representation"⟩,
    ⟨6, [⟨.literal, ⟨"series"⟩, "other_series", [], none⟩], .selection, some "our_limit"⟩,
    ⟨7, [⟨.literal, ⟨"material"⟩, "mysql", [], none⟩, ⟨.member, ⟨"series"⟩, "", ["800", "840", "970"], none⟩], .selection, some "no_case"⟩,
    ⟨8, [], .selection, some "not_evaluated"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "all"⟩, ⟨⟨"check"⟩, none, some "scope"⟩]⟩
  expects := []
  cap := 4

/-- RULES.json, row 2. -/
def rule2 : EachRule where
  row :=
    { rule_id := "m2p_rows", profile := "mysql-declared", schema_version := 1, phase := .parseBinding, priority := 0,
      source_order := 2, input_kind := ["my.m2_doc"], bindings := ["over"], selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "mya.m2_part_doc", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["my.m2_doc", "my.m2_doc"]
  relation := "my.m2_doc"
  order := .source
  keys := [⟨⟨"doc"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"mysql_user_read"⟩, "not_sent", [], none⟩, ⟨.literal, ⟨"user_rows_read"⟩, "not_sent", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"mysql_user_read"⟩, "other_type", [], none⟩, ⟨.member, ⟨"user_rows_read"⟩, "", ["not_sent", "other_type", "no_row"], none⟩], .selection, some "representation"⟩,
    ⟨3, [⟨.member, ⟨"mysql_user_read"⟩, "", ["not_sent", "no_row"], none⟩, ⟨.literal, ⟨"user_rows_read"⟩, "other_type", [], none⟩], .selection, some "representation"⟩,
    ⟨4, [⟨.literal, ⟨"mysql_user_read"⟩, "other_type", [], none⟩, ⟨.literal, ⟨"user_rows_read"⟩, "complete", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨5, [⟨.literal, ⟨"mysql_user_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"user_rows_read"⟩, "other_type", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨6, [⟨.literal, ⟨"mysql_user_read"⟩, "no_row", [], none⟩, ⟨.member, ⟨"user_rows_read"⟩, "", ["no_row", "not_sent"], none⟩], .selection, some "vacuous"⟩,
    ⟨7, [⟨.literal, ⟨"mysql_user_read"⟩, "not_sent", [], none⟩, ⟨.literal, ⟨"user_rows_read"⟩, "no_row", [], none⟩], .selection, some "vacuous"⟩,
    ⟨8, [⟨.member, ⟨"mysql_user_read"⟩, "", ["complete", "not_sent", "no_row"], none⟩, ⟨.member, ⟨"user_rows_read"⟩, "", ["complete", "not_sent", "no_row"], none⟩], .selection, some "no_case"⟩,
    ⟨9, [], .selection, some "not_observed"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "m2"⟩, ⟨⟨"check"⟩, none, some "rows_absent"⟩]⟩
  expects := []
  cap := 4

/-- RULES.json, row 3. -/
def rule3 : EachRule where
  row :=
    { rule_id := "m2p_entry_form", profile := "mysql-declared", schema_version := 1, phase := .parseBinding,
      priority := 0, source_order := 3, input_kind := ["my.m2_entry"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "mya.m2_part_e", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["my.m2_entry", "my.m2_entry"]
  relation := "my.m2_entry"
  order := .source
  keys := [⟨⟨"index"⟩, .int⟩]
  table := ⟨[
    ⟨1, [⟨.member, ⟨"m2e_entry_sent"⟩, "", ["string", "number", "boolean", "list", "null"], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.cmp, ⟨"m2e_other_keys"⟩, "1", [], some .ge⟩], .selection, some "representation"⟩,
    ⟨3, [⟨.member, ⟨"user_sent"⟩, "", ["integer", "number", "boolean", "object", "list", "null", "not_sent"], none⟩], .selection, some "representation"⟩,
    ⟨4, [⟨.member, ⟨"host_sent"⟩, "", ["integer", "number", "boolean", "object", "list", "null", "not_sent"], none⟩], .selection, some "representation"⟩,
    ⟨5, [⟨.member, ⟨"m2e_locked_sent"⟩, "", ["number", "boolean", "object", "list"], none⟩], .selection, some "representation"⟩,
    ⟨6, [⟨.member, ⟨"m2e_plugin_sent"⟩, "", ["number", "boolean", "object", "list"], none⟩], .selection, some "representation"⟩,
    ⟨7, [⟨.member, ⟨"fla_sent"⟩, "", ["string", "number", "boolean", "object", "list"], none⟩], .selection, some "representation"⟩,
    ⟨8, [⟨.member, ⟨"plt_sent"⟩, "", ["string", "number", "boolean", "object", "list"], none⟩], .selection, some "representation"⟩,
    ⟨9, [⟨.member, ⟨"pl_sent"⟩, "", ["string", "number", "boolean", "object", "list"], none⟩], .selection, some "representation"⟩,
    ⟨10, [⟨.member, ⟨"m2e_hs_sent"⟩, "", ["string", "number", "object", "list"], none⟩], .selection, some "representation"⟩,
    ⟨11, [⟨.literal, ⟨"m2e_entry_sent"⟩, "object", [], none⟩, ⟨.literal, ⟨"m2e_other_keys"⟩, "0", [], none⟩, ⟨.literal, ⟨"user_sent"⟩, "string", [], none⟩, ⟨.literal, ⟨"host_sent"⟩, "string", [], none⟩], .selection, some "no_case"⟩,
    ⟨12, [], .selection, some "not_observed"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "m2"⟩, ⟨⟨"check"⟩, none, some "entry_form"⟩]⟩
  expects := []
  cap := 4096

/-- RULES.json, row 4. -/
def rule4 : EachRule where
  row :=
    { rule_id := "m2p_urow_form", profile := "mysql-declared", schema_version := 1, phase := .parseBinding,
      priority := 0, source_order := 4, input_kind := ["my.m2_urow"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "mya.m2_part_u", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["my.m2_urow", "my.m2_urow"]
  relation := "my.m2_urow"
  order := .source
  keys := [⟨⟨"index"⟩, .int⟩]
  table := ⟨[
    ⟨1, [⟨.member, ⟨"m2u_entry_sent"⟩, "", ["string", "number", "boolean", "list", "null"], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.member, ⟨"user_sent"⟩, "", ["integer", "number", "boolean", "object", "list", "null", "not_sent"], none⟩], .selection, some "representation"⟩,
    ⟨3, [⟨.member, ⟨"host_sent"⟩, "", ["integer", "number", "boolean", "object", "list", "null", "not_sent"], none⟩], .selection, some "representation"⟩,
    ⟨4, [⟨.member, ⟨"m2u_locked_sent"⟩, "", ["number", "boolean", "object", "list"], none⟩], .selection, some "representation"⟩,
    ⟨5, [⟨.member, ⟨"m2u_plugin_sent"⟩, "", ["number", "boolean", "object", "list"], none⟩], .selection, some "representation"⟩,
    ⟨6, [⟨.member, ⟨"fla_sent"⟩, "", ["string", "number", "boolean", "object", "list"], none⟩], .selection, some "representation"⟩,
    ⟨7, [⟨.member, ⟨"plt_sent"⟩, "", ["string", "number", "boolean", "object", "list"], none⟩], .selection, some "representation"⟩,
    ⟨8, [⟨.member, ⟨"pl_sent"⟩, "", ["string", "number", "boolean", "object", "list"], none⟩], .selection, some "representation"⟩,
    ⟨9, [⟨.member, ⟨"m2u_hs_sent"⟩, "", ["string", "number", "object", "list"], none⟩], .selection, some "representation"⟩,
    ⟨10, [⟨.literal, ⟨"m2u_entry_sent"⟩, "object", [], none⟩, ⟨.literal, ⟨"user_sent"⟩, "string", [], none⟩, ⟨.literal, ⟨"host_sent"⟩, "string", [], none⟩], .selection, some "no_case"⟩,
    ⟨11, [], .selection, some "not_observed"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "m2"⟩, ⟨⟨"check"⟩, none, some "urow_form"⟩]⟩
  expects := []
  cap := 4096

/-- RULES.json, row 5. -/
def rule5 : EachRule where
  row :=
    { rule_id := "m2p_roster", profile := "mysql-declared", schema_version := 1, phase := .parseBinding,
      priority := 0, source_order := 5, input_kind := ["my.m2_doc"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "mya.m2_part_doc", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["my.m2_doc", "my.m2_doc"]
  relation := "my.m2_doc"
  order := .source
  keys := [⟨⟨"doc"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"user_source"⟩, "supplied", [], none⟩], .selection, some "no_case"⟩,
    ⟨2, [], .selection, some "missing_premise"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "m2"⟩, ⟨⟨"check"⟩, none, some "roster"⟩]⟩
  expects := []
  cap := 4

/-- RULES.json, row 6. -/
def rule6 : EachRule where
  row :=
    { rule_id := "m2p_policy_c2", profile := "mysql-declared", schema_version := 1, phase := .parseBinding,
      priority := 0, source_order := 6, input_kind := ["my.m2_doc"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "mya.m2_pol_c2", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["my.m2_doc", "my.m2_doc"]
  relation := "my.m2_doc"
  order := .source
  keys := [⟨⟨"doc"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.member, ⟨"m2d_policy_sent"⟩, "", ["string", "number", "boolean", "list", "null"], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.member, ⟨"anon_sent"⟩, "", ["string", "integer", "number", "object", "list", "null"], none⟩], .selection, some "representation"⟩,
    ⟨3, [⟨.member, ⟨"m2d_policy_sent"⟩, "", ["object", "not_sent"], none⟩], .selection, some "no_case"⟩,
    ⟨4, [], .selection, some "not_observed"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "m2"⟩, ⟨⟨"check"⟩, none, some "policy"⟩]⟩
  expects := []
  cap := 4

/-- RULES.json, row 7. -/
def rule7 : EachRule where
  row :=
    { rule_id := "conn2_e", profile := "mysql-declared", schema_version := 1, phase := .parseBinding, priority := 0,
      source_order := 7, input_kind := ["my.m2_entry"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "mya.m2_conn2_e", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["my.m2_entry", "my.m2_entry"]
  relation := "my.m2_entry"
  order := .source
  keys := [⟨⟨"index"⟩, .int⟩]
  table := ⟨[
    ⟨1, [⟨.member, ⟨"user_sent"⟩, "", ["integer", "number", "boolean", "object", "list", "null", "not_sent"], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.cmp, ⟨"user_len"⟩, "1", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨3, [⟨.literal, ⟨"user_len"⟩, "0", [], none⟩, ⟨.member, ⟨"m2e_anon_sent"⟩, "", ["string", "integer", "number", "object", "list", "null"], none⟩], .selection, some "representation"⟩,
    ⟨4, [⟨.literal, ⟨"user_len"⟩, "0", [], none⟩, ⟨.literal, ⟨"m2e_anon_sent"⟩, "not_sent", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"user_len"⟩, "0", [], none⟩, ⟨.literal, ⟨"m2e_anon"⟩, "true", [], none⟩], .selection, some "holds"⟩,
    ⟨6, [⟨.literal, ⟨"user_len"⟩, "0", [], none⟩, ⟨.literal, ⟨"m2e_anon"⟩, "false", [], none⟩], .selection, some "fails"⟩,
    ⟨7, [], .selection, some "not_observed"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "m2"⟩, ⟨⟨"obligation"⟩, none, some "CONN-2"⟩]⟩
  expects := []
  cap := 4096

/-- RULES.json, row 8. -/
def rule8 : EachRule where
  row :=
    { rule_id := "conn2_u", profile := "mysql-declared", schema_version := 1, phase := .parseBinding, priority := 0,
      source_order := 8, input_kind := ["my.m2_urow"], bindings := ["over"], selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "mya.m2_conn2_u", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["my.m2_urow", "my.m2_urow"]
  relation := "my.m2_urow"
  order := .source
  keys := [⟨⟨"index"⟩, .int⟩]
  table := ⟨[
    ⟨1, [⟨.member, ⟨"user_sent"⟩, "", ["integer", "number", "boolean", "object", "list", "null", "not_sent"], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.cmp, ⟨"user_len"⟩, "1", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨3, [⟨.literal, ⟨"user_len"⟩, "0", [], none⟩, ⟨.member, ⟨"m2u_anon_sent"⟩, "", ["string", "integer", "number", "object", "list", "null"], none⟩], .selection, some "representation"⟩,
    ⟨4, [⟨.literal, ⟨"user_len"⟩, "0", [], none⟩, ⟨.literal, ⟨"m2u_anon_sent"⟩, "not_sent", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"user_len"⟩, "0", [], none⟩, ⟨.literal, ⟨"m2u_anon"⟩, "true", [], none⟩], .selection, some "holds"⟩,
    ⟨6, [⟨.literal, ⟨"user_len"⟩, "0", [], none⟩, ⟨.literal, ⟨"m2u_anon"⟩, "false", [], none⟩], .selection, some "fails"⟩,
    ⟨7, [], .selection, some "not_observed"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "m2"⟩, ⟨⟨"obligation"⟩, none, some "CONN-2"⟩]⟩
  expects := []
  cap := 4096

/-- RULES.json, row 9. -/
def rule9 : EachRule where
  row :=
    { rule_id := "m2p_policy_c4", profile := "mysql-declared", schema_version := 1, phase := .parseBinding,
      priority := 0, source_order := 9, input_kind := ["my.m2_doc"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "mya.m2_pol_c4", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["my.m2_doc", "my.m2_doc"]
  relation := "my.m2_doc"
  order := .source
  keys := [⟨⟨"doc"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.member, ⟨"m2d_policy_sent"⟩, "", ["string", "number", "boolean", "list", "null"], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.member, ⟨"wild_sent"⟩, "", ["string", "integer", "number", "object", "list", "null"], none⟩], .selection, some "representation"⟩,
    ⟨3, [⟨.member, ⟨"wildlist_sent"⟩, "", ["string", "integer", "number", "boolean", "object", "null"], none⟩], .selection, some "representation"⟩,
    ⟨4, [⟨.member, ⟨"m2d_policy_sent"⟩, "", ["object", "not_sent"], none⟩], .selection, some "no_case"⟩,
    ⟨5, [], .selection, some "not_observed"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "m2"⟩, ⟨⟨"check"⟩, none, some "policy"⟩]⟩
  expects := []
  cap := 4

/-- RULES.json, row 10. -/
def rule10 : EachRule where
  row :=
    { rule_id := "conn4_e", profile := "mysql-declared", schema_version := 1, phase := .parseBinding, priority := 0,
      source_order := 10, input_kind := ["my.m2_entry"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "mya.m2_conn4_e", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["my.m2_entry", "my.m2_entry"]
  relation := "my.m2_entry"
  order := .source
  keys := [⟨⟨"index"⟩, .int⟩]
  table := ⟨[
    ⟨1, [⟨.member, ⟨"host_sent"⟩, "", ["integer", "number", "boolean", "object", "list", "null", "not_sent"], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"host_wild"⟩, "form_not_read", [], none⟩], .selection, some "host_form_not_read"⟩,
    ⟨3, [⟨.literal, ⟨"host_wild"⟩, "plain", [], none⟩], .selection, some "holds"⟩,
    ⟨4, [⟨.member, ⟨"m2e_wild_sent"⟩, "", ["string", "integer", "number", "object", "list", "null"], none⟩], .selection, some "representation"⟩,
    ⟨5, [⟨.literal, ⟨"m2e_wild_sent"⟩, "not_sent", [], none⟩, ⟨.literal, ⟨"host_wild"⟩, "wild_after_backslash", [], none⟩], .selection, some "missing_method"⟩,
    ⟨6, [⟨.literal, ⟨"m2e_wild_sent"⟩, "not_sent", [], none⟩, ⟨.literal, ⟨"host_wild"⟩, "wild", [], none⟩, ⟨.literal, ⟨"m2e_wildlist"⟩, "other_type", [], none⟩], .selection, some "representation"⟩,
    ⟨7, [⟨.literal, ⟨"m2e_wild_sent"⟩, "not_sent", [], none⟩, ⟨.literal, ⟨"host_wild"⟩, "wild", [], none⟩, ⟨.member, ⟨"m2e_wildlist"⟩, "", ["no_row", "not_sent"], none⟩], .selection, some "fails"⟩,
    ⟨8, [⟨.literal, ⟨"m2e_wild_sent"⟩, "not_sent", [], none⟩, ⟨.literal, ⟨"host_wild"⟩, "wild", [], none⟩, ⟨.literal, ⟨"m2e_wildlist"⟩, "some", [], none⟩], .selection, some "missing_method"⟩,
    ⟨9, [⟨.literal, ⟨"m2e_wild"⟩, "true", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"m2e_wild"⟩, "false", [], none⟩, ⟨.literal, ⟨"host_wild"⟩, "wild_after_backslash", [], none⟩], .selection, some "missing_method"⟩,
    ⟨11, [⟨.literal, ⟨"m2e_wild"⟩, "false", [], none⟩, ⟨.literal, ⟨"host_wild"⟩, "wild", [], none⟩, ⟨.literal, ⟨"m2e_wildlist"⟩, "other_type", [], none⟩], .selection, some "representation"⟩,
    ⟨12, [⟨.literal, ⟨"m2e_wild"⟩, "false", [], none⟩, ⟨.literal, ⟨"host_wild"⟩, "wild", [], none⟩, ⟨.member, ⟨"m2e_wildlist"⟩, "", ["no_row", "not_sent"], none⟩], .selection, some "fails"⟩,
    ⟨13, [⟨.literal, ⟨"m2e_wild"⟩, "false", [], none⟩, ⟨.literal, ⟨"host_wild"⟩, "wild", [], none⟩, ⟨.literal, ⟨"m2e_wildlist"⟩, "some", [], none⟩], .selection, some "missing_method"⟩,
    ⟨14, [], .selection, some "not_observed"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "m2"⟩, ⟨⟨"obligation"⟩, none, some "CONN-4"⟩]⟩
  expects := []
  cap := 4096

/-- RULES.json, row 11. -/
def rule11 : EachRule where
  row :=
    { rule_id := "conn4_u", profile := "mysql-declared", schema_version := 1, phase := .parseBinding, priority := 0,
      source_order := 11, input_kind := ["my.m2_urow"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "mya.m2_conn4_u", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["my.m2_urow", "my.m2_urow"]
  relation := "my.m2_urow"
  order := .source
  keys := [⟨⟨"index"⟩, .int⟩]
  table := ⟨[
    ⟨1, [⟨.member, ⟨"host_sent"⟩, "", ["integer", "number", "boolean", "object", "list", "null", "not_sent"], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"host_wild"⟩, "form_not_read", [], none⟩], .selection, some "host_form_not_read"⟩,
    ⟨3, [⟨.literal, ⟨"host_wild"⟩, "plain", [], none⟩], .selection, some "holds"⟩,
    ⟨4, [⟨.member, ⟨"m2u_wild_sent"⟩, "", ["string", "integer", "number", "object", "list", "null"], none⟩], .selection, some "representation"⟩,
    ⟨5, [⟨.literal, ⟨"m2u_wild_sent"⟩, "not_sent", [], none⟩, ⟨.literal, ⟨"host_wild"⟩, "wild_after_backslash", [], none⟩], .selection, some "missing_method"⟩,
    ⟨6, [⟨.literal, ⟨"m2u_wild_sent"⟩, "not_sent", [], none⟩, ⟨.literal, ⟨"host_wild"⟩, "wild", [], none⟩, ⟨.literal, ⟨"m2u_wildlist"⟩, "other_type", [], none⟩], .selection, some "representation"⟩,
    ⟨7, [⟨.literal, ⟨"m2u_wild_sent"⟩, "not_sent", [], none⟩, ⟨.literal, ⟨"host_wild"⟩, "wild", [], none⟩, ⟨.member, ⟨"m2u_wildlist"⟩, "", ["no_row", "not_sent"], none⟩], .selection, some "fails"⟩,
    ⟨8, [⟨.literal, ⟨"m2u_wild_sent"⟩, "not_sent", [], none⟩, ⟨.literal, ⟨"host_wild"⟩, "wild", [], none⟩, ⟨.literal, ⟨"m2u_wildlist"⟩, "some", [], none⟩], .selection, some "missing_method"⟩,
    ⟨9, [⟨.literal, ⟨"m2u_wild"⟩, "true", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"m2u_wild"⟩, "false", [], none⟩, ⟨.literal, ⟨"host_wild"⟩, "wild_after_backslash", [], none⟩], .selection, some "missing_method"⟩,
    ⟨11, [⟨.literal, ⟨"m2u_wild"⟩, "false", [], none⟩, ⟨.literal, ⟨"host_wild"⟩, "wild", [], none⟩, ⟨.literal, ⟨"m2u_wildlist"⟩, "other_type", [], none⟩], .selection, some "representation"⟩,
    ⟨12, [⟨.literal, ⟨"m2u_wild"⟩, "false", [], none⟩, ⟨.literal, ⟨"host_wild"⟩, "wild", [], none⟩, ⟨.member, ⟨"m2u_wildlist"⟩, "", ["no_row", "not_sent"], none⟩], .selection, some "fails"⟩,
    ⟨13, [⟨.literal, ⟨"m2u_wild"⟩, "false", [], none⟩, ⟨.literal, ⟨"host_wild"⟩, "wild", [], none⟩, ⟨.literal, ⟨"m2u_wildlist"⟩, "some", [], none⟩], .selection, some "missing_method"⟩,
    ⟨14, [], .selection, some "not_observed"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "m2"⟩, ⟨⟨"obligation"⟩, none, some "CONN-4"⟩]⟩
  expects := []
  cap := 4096

/-- RULES.json, row 12. -/
def rule12 : EachRule where
  row :=
    { rule_id := "m2p_policy_c10", profile := "mysql-declared", schema_version := 1, phase := .parseBinding,
      priority := 0, source_order := 12, input_kind := ["my.m2_doc"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "mya.m2_pol_c10", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["my.m2_doc", "my.m2_doc"]
  relation := "my.m2_doc"
  order := .source
  keys := [⟨⟨"doc"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.member, ⟨"m2d_policy_sent"⟩, "", ["string", "number", "boolean", "list", "null"], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.member, ⟨"dual_sent"⟩, "", ["string", "integer", "number", "boolean", "object", "null"], none⟩], .selection, some "representation"⟩,
    ⟨3, [⟨.member, ⟨"m2d_policy_sent"⟩, "", ["object", "not_sent"], none⟩], .selection, some "no_case"⟩,
    ⟨4, [], .selection, some "not_observed"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "m2"⟩, ⟨⟨"check"⟩, none, some "policy"⟩]⟩
  expects := []
  cap := 4

/-- RULES.json, row 13. -/
def rule13 : EachRule where
  row :=
    { rule_id := "conn10_e", profile := "mysql-declared", schema_version := 1, phase := .parseBinding, priority := 0,
      source_order := 13, input_kind := ["my.m2_entry"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "mya.m2_conn10_e", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["my.m2_entry", "my.m2_entry"]
  relation := "my.m2_entry"
  order := .source
  keys := [⟨⟨"index"⟩, .int⟩]
  table := ⟨[
    ⟨1, [⟨.member, ⟨"m2e_hs_sent"⟩, "", ["string", "number", "object", "list"], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"m2e_hs_sent"⟩, "not_sent", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨3, [⟨.literal, ⟨"m2e_hs_sent"⟩, "null", [], none⟩], .selection, some "representation"⟩,
    ⟨4, [⟨.literal, ⟨"m2e_hs"⟩, "false", [], none⟩], .selection, some "holds"⟩,
    ⟨5, [⟨.literal, ⟨"m2e_hs"⟩, "true", [], none⟩, ⟨.member, ⟨"m2e_duallist"⟩, "", ["no_row", "not_sent"], none⟩], .selection, some "fails"⟩,
    ⟨6, [⟨.literal, ⟨"m2e_hs"⟩, "true", [], none⟩, ⟨.literal, ⟨"m2e_duallist"⟩, "other_type", [], none⟩], .selection, some "representation"⟩,
    ⟨7, [⟨.literal, ⟨"m2e_hs"⟩, "true", [], none⟩, ⟨.literal, ⟨"m2e_duallist"⟩, "some", [], none⟩], .selection, some "missing_method"⟩,
    ⟨8, [], .selection, some "not_observed"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "m2"⟩, ⟨⟨"obligation"⟩, none, some "CONN-10"⟩]⟩
  expects := []
  cap := 4096

/-- RULES.json, row 14. -/
def rule14 : EachRule where
  row :=
    { rule_id := "conn10_u", profile := "mysql-declared", schema_version := 1, phase := .parseBinding, priority := 0,
      source_order := 14, input_kind := ["my.m2_urow"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "mya.m2_conn10_u", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["my.m2_urow", "my.m2_urow"]
  relation := "my.m2_urow"
  order := .source
  keys := [⟨⟨"index"⟩, .int⟩]
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"mysql_user_read"⟩, "other_type", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨2, [⟨.member, ⟨"user_sent"⟩, "", ["integer", "number", "boolean", "object", "list", "null", "not_sent"], none⟩], .selection, some "representation"⟩,
    ⟨3, [⟨.member, ⟨"host_sent"⟩, "", ["integer", "number", "boolean", "object", "list", "null", "not_sent"], none⟩], .selection, some "representation"⟩,
    ⟨4, [⟨.member, ⟨"m2u_hs_sent"⟩, "", ["string", "number", "object", "list"], none⟩], .selection, some "representation"⟩,
    ⟨5, [⟨.literal, ⟨"m2u_entry_keys"⟩, "user_list_not_read", [], none⟩], .selection, some "representation"⟩,
    ⟨6, [⟨.literal, ⟨"m2u_entry_keys"⟩, "one_not_text", [], none⟩], .selection, some "representation"⟩,
    ⟨7, [⟨.literal, ⟨"m2u_entry"⟩, "found", [], none⟩, ⟨.literal, ⟨"m2u_lock_keys"⟩, "0", [], none⟩, ⟨.literal, ⟨"mysql_user_read"⟩, "complete", [], none⟩], .selection, some "no_case"⟩,
    ⟨8, [⟨.literal, ⟨"m2u_entry"⟩, "found", [], none⟩, ⟨.cmp, ⟨"m2u_lock_keys"⟩, "1", [], some .ge⟩, ⟨.literal, ⟨"mysql_user_read"⟩, "complete", [], none⟩], .selection, some "missing_method"⟩,
    ⟨9, [⟨.literal, ⟨"m2u_hs_sent"⟩, "not_sent", [], none⟩, ⟨.literal, ⟨"m2u_entry"⟩, "none_found", [], none⟩, ⟨.literal, ⟨"mysql_user_read"⟩, "complete", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨10, [⟨.literal, ⟨"m2u_hs_sent"⟩, "not_sent", [], none⟩, ⟨.member, ⟨"mysql_user_read"⟩, "", ["not_sent", "no_row"], none⟩], .selection, some "missing_premise"⟩,
    ⟨11, [⟨.literal, ⟨"m2u_hs_sent"⟩, "null", [], none⟩, ⟨.literal, ⟨"m2u_entry"⟩, "none_found", [], none⟩, ⟨.literal, ⟨"mysql_user_read"⟩, "complete", [], none⟩], .selection, some "representation"⟩,
    ⟨12, [⟨.literal, ⟨"m2u_hs_sent"⟩, "null", [], none⟩, ⟨.member, ⟨"mysql_user_read"⟩, "", ["not_sent", "no_row"], none⟩], .selection, some "representation"⟩,
    ⟨13, [⟨.literal, ⟨"m2u_hs"⟩, "false", [], none⟩, ⟨.literal, ⟨"m2u_entry"⟩, "none_found", [], none⟩, ⟨.literal, ⟨"mysql_user_read"⟩, "complete", [], none⟩], .selection, some "holds"⟩,
    ⟨14, [⟨.literal, ⟨"m2u_hs"⟩, "false", [], none⟩, ⟨.literal, ⟨"mysql_user_read"⟩, "not_sent", [], none⟩], .selection, some "holds"⟩,
    ⟨15, [⟨.literal, ⟨"m2u_hs"⟩, "false", [], none⟩, ⟨.literal, ⟨"mysql_user_read"⟩, "no_row", [], none⟩], .selection, some "holds"⟩,
    ⟨16, [⟨.literal, ⟨"m2u_hs"⟩, "true", [], none⟩, ⟨.member, ⟨"m2u_duallist"⟩, "", ["no_row", "not_sent"], none⟩, ⟨.literal, ⟨"m2u_entry"⟩, "none_found", [], none⟩, ⟨.literal, ⟨"mysql_user_read"⟩, "complete", [], none⟩], .selection, some "fails"⟩,
    ⟨17, [⟨.literal, ⟨"m2u_hs"⟩, "true", [], none⟩, ⟨.member, ⟨"m2u_duallist"⟩, "", ["no_row", "not_sent"], none⟩, ⟨.literal, ⟨"mysql_user_read"⟩, "not_sent", [], none⟩], .selection, some "fails"⟩,
    ⟨18, [⟨.literal, ⟨"m2u_hs"⟩, "true", [], none⟩, ⟨.member, ⟨"m2u_duallist"⟩, "", ["no_row", "not_sent"], none⟩, ⟨.literal, ⟨"mysql_user_read"⟩, "no_row", [], none⟩], .selection, some "fails"⟩,
    ⟨19, [⟨.literal, ⟨"m2u_hs"⟩, "true", [], none⟩, ⟨.literal, ⟨"m2u_duallist"⟩, "other_type", [], none⟩], .selection, some "representation"⟩,
    ⟨20, [⟨.literal, ⟨"m2u_hs"⟩, "true", [], none⟩, ⟨.literal, ⟨"m2u_duallist"⟩, "some", [], none⟩], .selection, some "missing_method"⟩,
    ⟨21, [], .selection, some "not_observed"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "m2"⟩, ⟨⟨"obligation"⟩, none, some "CONN-10"⟩]⟩
  expects := []
  cap := 4096

/-- RULES.json, row 15. -/
def rule15 : EachRule where
  row :=
    { rule_id := "fold.conn-2.m2_conn2_e", profile := "mysql-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 15, input_kind := ["mya.m2_conn2_e"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "mya.fold_part_conn2", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["mya.m2_conn2_e", "mya.m2_conn2_e"]
  relation := "mya.m2_conn2_e"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "not_evaluated", [], none⟩], .selection, some "not_evaluated"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "our_limit", [], none⟩], .selection, some "our_limit"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "missing_premise", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "host_form_not_read", [], none⟩], .selection, some "host_form_not_read"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨11, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"part"⟩, none, some "m2_conn2_e"⟩]⟩
  expects := [⟨"conn2_e", [("area", "m2"), ("obligation", "CONN-2")]⟩]
  cap := 64

/-- RULES.json, row 16. -/
def rule16 : EachRule where
  row :=
    { rule_id := "fold.conn-2.m2_conn2_u", profile := "mysql-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 16, input_kind := ["mya.m2_conn2_u"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "mya.fold_part_conn2", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["mya.m2_conn2_u", "mya.m2_conn2_u"]
  relation := "mya.m2_conn2_u"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "not_evaluated", [], none⟩], .selection, some "not_evaluated"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "our_limit", [], none⟩], .selection, some "our_limit"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "missing_premise", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "host_form_not_read", [], none⟩], .selection, some "host_form_not_read"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨11, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"part"⟩, none, some "m2_conn2_u"⟩]⟩
  expects := [⟨"conn2_u", [("area", "m2"), ("obligation", "CONN-2")]⟩]
  cap := 64

/-- RULES.json, row 17. -/
def rule17 : EachRule where
  row :=
    { rule_id := "fold.conn-2.admission", profile := "mysql-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 17, input_kind := ["mya.admission_part"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "mya.fold_part_conn2", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["mya.admission_part", "mya.admission_part"]
  relation := "mya.admission_part"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "not_evaluated", [], none⟩], .selection, some "not_evaluated"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "our_limit", [], none⟩], .selection, some "our_limit"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "missing_premise", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "host_form_not_read", [], none⟩], .selection, some "host_form_not_read"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨11, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"part"⟩, none, some "admission"⟩]⟩
  expects := [⟨"admission", [("area", "all"), ("check", "admission")]⟩]
  cap := 64

/-- RULES.json, row 18. -/
def rule18 : EachRule where
  row :=
    { rule_id := "fold.conn-2.scope", profile := "mysql-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 18, input_kind := ["mya.scope_part"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "mya.fold_part_conn2", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["mya.scope_part", "mya.scope_part"]
  relation := "mya.scope_part"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "not_evaluated", [], none⟩], .selection, some "not_evaluated"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "our_limit", [], none⟩], .selection, some "our_limit"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "missing_premise", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "host_form_not_read", [], none⟩], .selection, some "host_form_not_read"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨11, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"part"⟩, none, some "scope"⟩]⟩
  expects := [⟨"scope", [("area", "all"), ("check", "scope")]⟩]
  cap := 64

/-- RULES.json, row 19. -/
def rule19 : EachRule where
  row :=
    { rule_id := "fold.conn-2.m2_doc", profile := "mysql-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 19, input_kind := ["mya.m2_part_doc"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "mya.fold_part_conn2", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["mya.m2_part_doc", "mya.m2_part_doc"]
  relation := "mya.m2_part_doc"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "not_evaluated", [], none⟩], .selection, some "not_evaluated"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "our_limit", [], none⟩], .selection, some "our_limit"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "missing_premise", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "host_form_not_read", [], none⟩], .selection, some "host_form_not_read"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨11, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"part"⟩, none, some "m2_doc"⟩]⟩
  expects := [
    ⟨"m2p_rows", [("area", "m2"), ("check", "rows_absent")]⟩,
    ⟨"m2p_roster", [("area", "m2"), ("check", "roster")]⟩]
  cap := 64

/-- RULES.json, row 20. -/
def rule20 : EachRule where
  row :=
    { rule_id := "fold.conn-2.m2_e", profile := "mysql-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 20, input_kind := ["mya.m2_part_e"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "mya.fold_part_conn2", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["mya.m2_part_e", "mya.m2_part_e"]
  relation := "mya.m2_part_e"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "not_evaluated", [], none⟩], .selection, some "not_evaluated"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "our_limit", [], none⟩], .selection, some "our_limit"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "missing_premise", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "host_form_not_read", [], none⟩], .selection, some "host_form_not_read"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨11, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"part"⟩, none, some "m2_e"⟩]⟩
  expects := [⟨"m2p_entry_form", [("area", "m2"), ("check", "entry_form")]⟩]
  cap := 64

/-- RULES.json, row 21. -/
def rule21 : EachRule where
  row :=
    { rule_id := "fold.conn-2.m2_u", profile := "mysql-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 21, input_kind := ["mya.m2_part_u"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "mya.fold_part_conn2", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["mya.m2_part_u", "mya.m2_part_u"]
  relation := "mya.m2_part_u"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "not_evaluated", [], none⟩], .selection, some "not_evaluated"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "our_limit", [], none⟩], .selection, some "our_limit"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "missing_premise", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "host_form_not_read", [], none⟩], .selection, some "host_form_not_read"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨11, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"part"⟩, none, some "m2_u"⟩]⟩
  expects := [⟨"m2p_urow_form", [("area", "m2"), ("check", "urow_form")]⟩]
  cap := 64

/-- RULES.json, row 22. -/
def rule22 : EachRule where
  row :=
    { rule_id := "fold.conn-2.m2_pol_c2", profile := "mysql-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 22, input_kind := ["mya.m2_pol_c2"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "mya.fold_part_conn2", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["mya.m2_pol_c2", "mya.m2_pol_c2"]
  relation := "mya.m2_pol_c2"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "not_evaluated", [], none⟩], .selection, some "not_evaluated"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "our_limit", [], none⟩], .selection, some "our_limit"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "missing_premise", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "host_form_not_read", [], none⟩], .selection, some "host_form_not_read"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨11, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"part"⟩, none, some "m2_pol_c2"⟩]⟩
  expects := [⟨"m2p_policy_c2", [("area", "m2"), ("check", "policy")]⟩]
  cap := 64

/-- RULES.json, row 23. -/
def rule23 : EachRule where
  row :=
    { rule_id := "fold.conn-4.m2_conn4_e", profile := "mysql-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 23, input_kind := ["mya.m2_conn4_e"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "mya.fold_part_conn4", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["mya.m2_conn4_e", "mya.m2_conn4_e"]
  relation := "mya.m2_conn4_e"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "not_evaluated", [], none⟩], .selection, some "not_evaluated"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "our_limit", [], none⟩], .selection, some "our_limit"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "missing_premise", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "host_form_not_read", [], none⟩], .selection, some "host_form_not_read"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨11, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"part"⟩, none, some "m2_conn4_e"⟩]⟩
  expects := [⟨"conn4_e", [("area", "m2"), ("obligation", "CONN-4")]⟩]
  cap := 64

/-- RULES.json, row 24. -/
def rule24 : EachRule where
  row :=
    { rule_id := "fold.conn-4.m2_conn4_u", profile := "mysql-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 24, input_kind := ["mya.m2_conn4_u"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "mya.fold_part_conn4", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["mya.m2_conn4_u", "mya.m2_conn4_u"]
  relation := "mya.m2_conn4_u"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "not_evaluated", [], none⟩], .selection, some "not_evaluated"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "our_limit", [], none⟩], .selection, some "our_limit"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "missing_premise", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "host_form_not_read", [], none⟩], .selection, some "host_form_not_read"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨11, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"part"⟩, none, some "m2_conn4_u"⟩]⟩
  expects := [⟨"conn4_u", [("area", "m2"), ("obligation", "CONN-4")]⟩]
  cap := 64

/-- RULES.json, row 25. -/
def rule25 : EachRule where
  row :=
    { rule_id := "fold.conn-4.admission", profile := "mysql-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 25, input_kind := ["mya.admission_part"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "mya.fold_part_conn4", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["mya.admission_part", "mya.admission_part"]
  relation := "mya.admission_part"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "not_evaluated", [], none⟩], .selection, some "not_evaluated"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "our_limit", [], none⟩], .selection, some "our_limit"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "missing_premise", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "host_form_not_read", [], none⟩], .selection, some "host_form_not_read"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨11, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"part"⟩, none, some "admission"⟩]⟩
  expects := [⟨"admission", [("area", "all"), ("check", "admission")]⟩]
  cap := 64

/-- RULES.json, row 26. -/
def rule26 : EachRule where
  row :=
    { rule_id := "fold.conn-4.scope", profile := "mysql-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 26, input_kind := ["mya.scope_part"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "mya.fold_part_conn4", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["mya.scope_part", "mya.scope_part"]
  relation := "mya.scope_part"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "not_evaluated", [], none⟩], .selection, some "not_evaluated"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "our_limit", [], none⟩], .selection, some "our_limit"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "missing_premise", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "host_form_not_read", [], none⟩], .selection, some "host_form_not_read"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨11, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"part"⟩, none, some "scope"⟩]⟩
  expects := [⟨"scope", [("area", "all"), ("check", "scope")]⟩]
  cap := 64

/-- RULES.json, row 27. -/
def rule27 : EachRule where
  row :=
    { rule_id := "fold.conn-4.m2_doc", profile := "mysql-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 27, input_kind := ["mya.m2_part_doc"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "mya.fold_part_conn4", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["mya.m2_part_doc", "mya.m2_part_doc"]
  relation := "mya.m2_part_doc"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "not_evaluated", [], none⟩], .selection, some "not_evaluated"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "our_limit", [], none⟩], .selection, some "our_limit"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "missing_premise", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "host_form_not_read", [], none⟩], .selection, some "host_form_not_read"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨11, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"part"⟩, none, some "m2_doc"⟩]⟩
  expects := [
    ⟨"m2p_rows", [("area", "m2"), ("check", "rows_absent")]⟩,
    ⟨"m2p_roster", [("area", "m2"), ("check", "roster")]⟩]
  cap := 64

/-- RULES.json, row 28. -/
def rule28 : EachRule where
  row :=
    { rule_id := "fold.conn-4.m2_e", profile := "mysql-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 28, input_kind := ["mya.m2_part_e"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "mya.fold_part_conn4", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["mya.m2_part_e", "mya.m2_part_e"]
  relation := "mya.m2_part_e"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "not_evaluated", [], none⟩], .selection, some "not_evaluated"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "our_limit", [], none⟩], .selection, some "our_limit"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "missing_premise", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "host_form_not_read", [], none⟩], .selection, some "host_form_not_read"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨11, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"part"⟩, none, some "m2_e"⟩]⟩
  expects := [⟨"m2p_entry_form", [("area", "m2"), ("check", "entry_form")]⟩]
  cap := 64

/-- RULES.json, row 29. -/
def rule29 : EachRule where
  row :=
    { rule_id := "fold.conn-4.m2_u", profile := "mysql-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 29, input_kind := ["mya.m2_part_u"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "mya.fold_part_conn4", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["mya.m2_part_u", "mya.m2_part_u"]
  relation := "mya.m2_part_u"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "not_evaluated", [], none⟩], .selection, some "not_evaluated"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "our_limit", [], none⟩], .selection, some "our_limit"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "missing_premise", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "host_form_not_read", [], none⟩], .selection, some "host_form_not_read"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨11, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"part"⟩, none, some "m2_u"⟩]⟩
  expects := [⟨"m2p_urow_form", [("area", "m2"), ("check", "urow_form")]⟩]
  cap := 64

/-- RULES.json, row 30. -/
def rule30 : EachRule where
  row :=
    { rule_id := "fold.conn-4.m2_pol_c4", profile := "mysql-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 30, input_kind := ["mya.m2_pol_c4"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "mya.fold_part_conn4", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["mya.m2_pol_c4", "mya.m2_pol_c4"]
  relation := "mya.m2_pol_c4"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "not_evaluated", [], none⟩], .selection, some "not_evaluated"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "our_limit", [], none⟩], .selection, some "our_limit"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "missing_premise", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "host_form_not_read", [], none⟩], .selection, some "host_form_not_read"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨11, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"part"⟩, none, some "m2_pol_c4"⟩]⟩
  expects := [⟨"m2p_policy_c4", [("area", "m2"), ("check", "policy")]⟩]
  cap := 64

/-- RULES.json, row 31. -/
def rule31 : EachRule where
  row :=
    { rule_id := "fold.conn-10.m2_conn10_e", profile := "mysql-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 31, input_kind := ["mya.m2_conn10_e"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "mya.fold_part_conn10", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["mya.m2_conn10_e", "mya.m2_conn10_e"]
  relation := "mya.m2_conn10_e"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "not_evaluated", [], none⟩], .selection, some "not_evaluated"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "our_limit", [], none⟩], .selection, some "our_limit"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "missing_premise", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "host_form_not_read", [], none⟩], .selection, some "host_form_not_read"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨11, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"part"⟩, none, some "m2_conn10_e"⟩]⟩
  expects := [⟨"conn10_e", [("area", "m2"), ("obligation", "CONN-10")]⟩]
  cap := 64

/-- RULES.json, row 32. -/
def rule32 : EachRule where
  row :=
    { rule_id := "fold.conn-10.m2_conn10_u", profile := "mysql-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 32, input_kind := ["mya.m2_conn10_u"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "mya.fold_part_conn10", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["mya.m2_conn10_u", "mya.m2_conn10_u"]
  relation := "mya.m2_conn10_u"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "not_evaluated", [], none⟩], .selection, some "not_evaluated"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "our_limit", [], none⟩], .selection, some "our_limit"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "missing_premise", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "host_form_not_read", [], none⟩], .selection, some "host_form_not_read"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨11, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"part"⟩, none, some "m2_conn10_u"⟩]⟩
  expects := [⟨"conn10_u", [("area", "m2"), ("obligation", "CONN-10")]⟩]
  cap := 64

/-- RULES.json, row 33. -/
def rule33 : EachRule where
  row :=
    { rule_id := "fold.conn-10.admission", profile := "mysql-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 33, input_kind := ["mya.admission_part"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "mya.fold_part_conn10", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["mya.admission_part", "mya.admission_part"]
  relation := "mya.admission_part"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "not_evaluated", [], none⟩], .selection, some "not_evaluated"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "our_limit", [], none⟩], .selection, some "our_limit"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "missing_premise", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "host_form_not_read", [], none⟩], .selection, some "host_form_not_read"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨11, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"part"⟩, none, some "admission"⟩]⟩
  expects := [⟨"admission", [("area", "all"), ("check", "admission")]⟩]
  cap := 64

/-- RULES.json, row 34. -/
def rule34 : EachRule where
  row :=
    { rule_id := "fold.conn-10.scope", profile := "mysql-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 34, input_kind := ["mya.scope_part"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "mya.fold_part_conn10", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["mya.scope_part", "mya.scope_part"]
  relation := "mya.scope_part"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "not_evaluated", [], none⟩], .selection, some "not_evaluated"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "our_limit", [], none⟩], .selection, some "our_limit"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "missing_premise", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "host_form_not_read", [], none⟩], .selection, some "host_form_not_read"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨11, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"part"⟩, none, some "scope"⟩]⟩
  expects := [⟨"scope", [("area", "all"), ("check", "scope")]⟩]
  cap := 64

/-- RULES.json, row 35. -/
def rule35 : EachRule where
  row :=
    { rule_id := "fold.conn-10.m2_doc", profile := "mysql-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 35, input_kind := ["mya.m2_part_doc"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "mya.fold_part_conn10", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["mya.m2_part_doc", "mya.m2_part_doc"]
  relation := "mya.m2_part_doc"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "not_evaluated", [], none⟩], .selection, some "not_evaluated"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "our_limit", [], none⟩], .selection, some "our_limit"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "missing_premise", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "host_form_not_read", [], none⟩], .selection, some "host_form_not_read"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨11, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"part"⟩, none, some "m2_doc"⟩]⟩
  expects := [
    ⟨"m2p_rows", [("area", "m2"), ("check", "rows_absent")]⟩,
    ⟨"m2p_roster", [("area", "m2"), ("check", "roster")]⟩]
  cap := 64

/-- RULES.json, row 36. -/
def rule36 : EachRule where
  row :=
    { rule_id := "fold.conn-10.m2_e", profile := "mysql-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 36, input_kind := ["mya.m2_part_e"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "mya.fold_part_conn10", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["mya.m2_part_e", "mya.m2_part_e"]
  relation := "mya.m2_part_e"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "not_evaluated", [], none⟩], .selection, some "not_evaluated"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "our_limit", [], none⟩], .selection, some "our_limit"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "missing_premise", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "host_form_not_read", [], none⟩], .selection, some "host_form_not_read"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨11, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"part"⟩, none, some "m2_e"⟩]⟩
  expects := [⟨"m2p_entry_form", [("area", "m2"), ("check", "entry_form")]⟩]
  cap := 64

/-- RULES.json, row 37. -/
def rule37 : EachRule where
  row :=
    { rule_id := "fold.conn-10.m2_u", profile := "mysql-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 37, input_kind := ["mya.m2_part_u"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "mya.fold_part_conn10", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["mya.m2_part_u", "mya.m2_part_u"]
  relation := "mya.m2_part_u"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "not_evaluated", [], none⟩], .selection, some "not_evaluated"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "our_limit", [], none⟩], .selection, some "our_limit"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "missing_premise", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "host_form_not_read", [], none⟩], .selection, some "host_form_not_read"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨11, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"part"⟩, none, some "m2_u"⟩]⟩
  expects := [⟨"m2p_urow_form", [("area", "m2"), ("check", "urow_form")]⟩]
  cap := 64

/-- RULES.json, row 38. -/
def rule38 : EachRule where
  row :=
    { rule_id := "fold.conn-10.m2_pol_c10", profile := "mysql-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 38, input_kind := ["mya.m2_pol_c10"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "mya.fold_part_conn10", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["mya.m2_pol_c10", "mya.m2_pol_c10"]
  relation := "mya.m2_pol_c10"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "not_evaluated", [], none⟩], .selection, some "not_evaluated"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "our_limit", [], none⟩], .selection, some "our_limit"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "missing_premise", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "host_form_not_read", [], none⟩], .selection, some "host_form_not_read"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨11, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"part"⟩, none, some "m2_pol_c10"⟩]⟩
  expects := [⟨"m2p_policy_c10", [("area", "m2"), ("check", "policy")]⟩]
  cap := 64

/-- RULES.json, row 39. -/
def rule39 : EachRule where
  row :=
    { rule_id := "fold.conn-2", profile := "mysql-declared", schema_version := 1, phase := .parseBinding,
      priority := 2, source_order := 39, input_kind := ["mya.fold_part_conn2"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "mya.obligation", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["mya.fold_part_conn2", "mya.fold_part_conn2"]
  relation := "mya.fold_part_conn2"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "not_evaluated", [], none⟩], .selection, some "not_evaluated"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "our_limit", [], none⟩], .selection, some "our_limit"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "missing_premise", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "host_form_not_read", [], none⟩], .selection, some "host_form_not_read"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨11, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "CONN-2"⟩]⟩
  expects := [
    ⟨"fold.conn-2.m2_conn2_e", [("part", "m2_conn2_e")]⟩,
    ⟨"fold.conn-2.m2_conn2_u", [("part", "m2_conn2_u")]⟩,
    ⟨"fold.conn-2.admission", [("part", "admission")]⟩,
    ⟨"fold.conn-2.scope", [("part", "scope")]⟩,
    ⟨"fold.conn-2.m2_doc", [("part", "m2_doc")]⟩,
    ⟨"fold.conn-2.m2_e", [("part", "m2_e")]⟩,
    ⟨"fold.conn-2.m2_u", [("part", "m2_u")]⟩,
    ⟨"fold.conn-2.m2_pol_c2", [("part", "m2_pol_c2")]⟩]
  cap := 64

/-- RULES.json, row 40. -/
def rule40 : EachRule where
  row :=
    { rule_id := "fold.conn-4", profile := "mysql-declared", schema_version := 1, phase := .parseBinding,
      priority := 2, source_order := 40, input_kind := ["mya.fold_part_conn4"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "mya.obligation", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["mya.fold_part_conn4", "mya.fold_part_conn4"]
  relation := "mya.fold_part_conn4"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "not_evaluated", [], none⟩], .selection, some "not_evaluated"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "our_limit", [], none⟩], .selection, some "our_limit"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "missing_premise", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "host_form_not_read", [], none⟩], .selection, some "host_form_not_read"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨11, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "CONN-4"⟩]⟩
  expects := [
    ⟨"fold.conn-4.m2_conn4_e", [("part", "m2_conn4_e")]⟩,
    ⟨"fold.conn-4.m2_conn4_u", [("part", "m2_conn4_u")]⟩,
    ⟨"fold.conn-4.admission", [("part", "admission")]⟩,
    ⟨"fold.conn-4.scope", [("part", "scope")]⟩,
    ⟨"fold.conn-4.m2_doc", [("part", "m2_doc")]⟩,
    ⟨"fold.conn-4.m2_e", [("part", "m2_e")]⟩,
    ⟨"fold.conn-4.m2_u", [("part", "m2_u")]⟩,
    ⟨"fold.conn-4.m2_pol_c4", [("part", "m2_pol_c4")]⟩]
  cap := 64

/-- RULES.json, row 41. -/
def rule41 : EachRule where
  row :=
    { rule_id := "fold.conn-10", profile := "mysql-declared", schema_version := 1, phase := .parseBinding,
      priority := 2, source_order := 41, input_kind := ["mya.fold_part_conn10"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "mya.obligation", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["mya.fold_part_conn10", "mya.fold_part_conn10"]
  relation := "mya.fold_part_conn10"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "not_evaluated", [], none⟩], .selection, some "not_evaluated"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "our_limit", [], none⟩], .selection, some "our_limit"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "missing_premise", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "host_form_not_read", [], none⟩], .selection, some "host_form_not_read"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨11, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "CONN-10"⟩]⟩
  expects := [
    ⟨"fold.conn-10.m2_conn10_e", [("part", "m2_conn10_e")]⟩,
    ⟨"fold.conn-10.m2_conn10_u", [("part", "m2_conn10_u")]⟩,
    ⟨"fold.conn-10.admission", [("part", "admission")]⟩,
    ⟨"fold.conn-10.scope", [("part", "scope")]⟩,
    ⟨"fold.conn-10.m2_doc", [("part", "m2_doc")]⟩,
    ⟨"fold.conn-10.m2_e", [("part", "m2_e")]⟩,
    ⟨"fold.conn-10.m2_u", [("part", "m2_u")]⟩,
    ⟨"fold.conn-10.m2_pol_c10", [("part", "m2_pol_c10")]⟩]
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
    rule41]

/-- KINDS.maker.json's kinds. -/
def makerKinds : List KindDecl :=
  [
    ⟨"my.intake", [⟨"doc", .string, false, some ["submission"], .identity, none, none⟩, ⟨"admission", .string, false, some ["admitted", "unread", "filter", "depth", "nodes", "text", "number", "lone_half"], .value, none, none⟩, ⟨"filter_sha256", .string, false, none, .value, none, none⟩, ⟨"filter_revision", .string, false, none, .value, none, none⟩], none⟩,
    ⟨"my.scope", [⟨"doc", .string, false, some ["submission"], .identity, none, none⟩, ⟨"material", .string, false, some ["mysql", "other_text", "other_type", "not_sent"], .value, none, none⟩, ⟨"series", .string, false, some ["800", "840", "970", "other_series", "no_series", "other_type", "not_sent"], .value, none, none⟩, ⟨"exact_series", .string, false, some ["800", "840", "970", "none", "other_type", "not_sent"], .value, none, none⟩], none⟩,
    ⟨"my.m2_doc", [⟨"doc", .string, false, some ["submission"], .identity, none, none⟩, ⟨"anon_sent", .string, false, some ["string", "integer", "number", "boolean", "object", "list", "null", "not_sent"], .value, none, none⟩, ⟨"m2d_policy_sent", .string, false, some ["object", "list", "string", "number", "boolean", "null", "not_sent"], .value, none, none⟩, ⟨"mysql_user_read", .string, false, some ["complete", "not_sent", "other_type", "no_row"], .value, none, none⟩, ⟨"user_rows_read", .string, false, some ["complete", "not_sent", "other_type", "no_row"], .value, none, none⟩, ⟨"user_source", .string, false, some ["supplied", "unreadable", "absent", "not_collected", "other", "not_listed", "twice", "sources_not_a_list"], .value, none, none⟩, ⟨"wild_sent", .string, false, some ["string", "integer", "number", "boolean", "object", "list", "null", "not_sent"], .value, none, none⟩, ⟨"wildlist_sent", .string, false, some ["string", "integer", "number", "boolean", "object", "list", "null", "not_sent"], .value, none, none⟩, ⟨"dual_sent", .string, false, some ["string", "integer", "number", "boolean", "object", "list", "null", "not_sent"], .value, none, none⟩], none⟩,
    ⟨"my.m2_entry", [⟨"index", .integer, false, none, .identity, none, none⟩, ⟨"user", .string, true, none, .value, none, none⟩, ⟨"user_sent", .string, false, some ["string", "integer", "number", "boolean", "object", "list", "null", "not_sent"], .value, none, none⟩, ⟨"host_sent", .string, false, some ["string", "integer", "number", "boolean", "object", "list", "null", "not_sent"], .value, none, none⟩, ⟨"fla_sent", .string, false, some ["string", "integer", "number", "boolean", "object", "list", "null", "not_sent"], .value, none, none⟩, ⟨"plt_sent", .string, false, some ["string", "integer", "number", "boolean", "object", "list", "null", "not_sent"], .value, none, none⟩, ⟨"pl_sent", .string, false, some ["string", "integer", "number", "boolean", "object", "list", "null", "not_sent"], .value, none, none⟩, ⟨"m2e_entry_sent", .string, false, some ["object", "list", "string", "number", "boolean", "null"], .value, none, none⟩, ⟨"m2e_other_keys", .integer, true, none, .value, none, none⟩, ⟨"m2e_locked_sent", .string, false, some ["object", "list", "string", "number", "boolean", "null", "not_sent"], .value, none, none⟩, ⟨"m2e_plugin_sent", .string, false, some ["object", "list", "string", "number", "boolean", "null", "not_sent"], .value, none, none⟩, ⟨"m2e_hs_sent", .string, false, some ["object", "list", "string", "number", "boolean", "null", "not_sent"], .value, none, none⟩, ⟨"m2e_anon", .boolean, true, none, .value, none, none⟩, ⟨"m2e_anon_sent", .string, false, some ["string", "integer", "number", "boolean", "object", "list", "null", "not_sent"], .value, none, none⟩, ⟨"user_len", .integer, true, none, .value, none, none⟩, ⟨"host", .string, true, none, .value, none, none⟩, ⟨"host_wild", .string, true, some ["wild", "plain", "wild_after_backslash", "form_not_read"], .value, none, none⟩, ⟨"m2e_wild", .boolean, true, none, .value, none, none⟩, ⟨"m2e_wild_sent", .string, false, some ["string", "integer", "number", "boolean", "object", "list", "null", "not_sent"], .value, none, none⟩, ⟨"m2e_wildlist", .string, false, some ["not_sent", "other_type", "no_row", "some"], .value, none, none⟩, ⟨"m2e_hs", .boolean, true, none, .value, none, none⟩, ⟨"m2e_duallist", .string, false, some ["not_sent", "other_type", "no_row", "some"], .value, none, none⟩], none⟩,
    ⟨"my.m2_urow", [⟨"index", .integer, false, none, .identity, none, none⟩, ⟨"user", .string, true, none, .value, none, none⟩, ⟨"user_sent", .string, false, some ["string", "integer", "number", "boolean", "object", "list", "null", "not_sent"], .value, none, none⟩, ⟨"host_sent", .string, false, some ["string", "integer", "number", "boolean", "object", "list", "null", "not_sent"], .value, none, none⟩, ⟨"fla_sent", .string, false, some ["string", "integer", "number", "boolean", "object", "list", "null", "not_sent"], .value, none, none⟩, ⟨"plt_sent", .string, false, some ["string", "integer", "number", "boolean", "object", "list", "null", "not_sent"], .value, none, none⟩, ⟨"pl_sent", .string, false, some ["string", "integer", "number", "boolean", "object", "list", "null", "not_sent"], .value, none, none⟩, ⟨"m2u_entry_sent", .string, false, some ["object", "list", "string", "number", "boolean", "null"], .value, none, none⟩, ⟨"m2u_locked_sent", .string, false, some ["object", "list", "string", "number", "boolean", "null", "not_sent"], .value, none, none⟩, ⟨"m2u_plugin_sent", .string, false, some ["object", "list", "string", "number", "boolean", "null", "not_sent"], .value, none, none⟩, ⟨"m2u_hs_sent", .string, false, some ["object", "list", "string", "number", "boolean", "null", "not_sent"], .value, none, none⟩, ⟨"m2u_anon", .boolean, true, none, .value, none, none⟩, ⟨"m2u_anon_sent", .string, false, some ["string", "integer", "number", "boolean", "object", "list", "null", "not_sent"], .value, none, none⟩, ⟨"user_len", .integer, true, none, .value, none, none⟩, ⟨"host", .string, true, none, .value, none, none⟩, ⟨"host_wild", .string, true, some ["wild", "plain", "wild_after_backslash", "form_not_read"], .value, none, none⟩, ⟨"m2u_wild", .boolean, true, none, .value, none, none⟩, ⟨"m2u_wild_sent", .string, false, some ["string", "integer", "number", "boolean", "object", "list", "null", "not_sent"], .value, none, none⟩, ⟨"m2u_wildlist", .string, false, some ["not_sent", "other_type", "no_row", "some"], .value, none, none⟩, ⟨"m2u_hs", .boolean, true, none, .value, none, none⟩, ⟨"m2u_duallist", .string, false, some ["not_sent", "other_type", "no_row", "some"], .value, none, none⟩, ⟨"mysql_user_read", .string, false, some ["complete", "not_sent", "other_type", "no_row"], .value, none, none⟩, ⟨"m2u_lock_keys", .integer, true, none, .value, none, none⟩, ⟨"m2u_entry_keys", .string, false, some ["each_text", "one_not_text", "user_list_not_read"], .value, none, none⟩], none⟩,
    ⟨"my.release", [⟨"doc", .string, false, some ["submission"], .identity, none, none⟩, ⟨"exact", .string, true, none, .value, none, none⟩, ⟨"exact_sent", .string, false, some ["object", "list", "string", "number", "boolean", "null", "not_sent"], .value, none, none⟩], none⟩]

/-- KINDS.answers.json's kinds. -/
def answerKinds : List KindDecl :=
  [
    ⟨"mya.admission_part", [⟨"doc", .string, true, some ["submission"], .identity, none, none⟩, ⟨"area", .string, false, some ["all"], .identity, none, none⟩, ⟨"check", .string, false, some ["admission"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "vacuous", "representation", "missing_method", "our_limit", "missing_premise", "not_evaluated", "not_observed", "host_form_not_read", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"mya.scope_part", [⟨"doc", .string, true, some ["submission"], .identity, none, none⟩, ⟨"area", .string, false, some ["all"], .identity, none, none⟩, ⟨"check", .string, false, some ["scope"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "vacuous", "representation", "missing_method", "our_limit", "missing_premise", "not_evaluated", "not_observed", "host_form_not_read", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"mya.m2_part_doc", [⟨"doc", .string, true, some ["submission"], .identity, none, none⟩, ⟨"area", .string, false, some ["m2"], .identity, none, none⟩, ⟨"check", .string, false, some ["rows_absent", "roster"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "vacuous", "representation", "missing_method", "our_limit", "missing_premise", "not_evaluated", "not_observed", "host_form_not_read", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"mya.m2_part_e", [⟨"index", .integer, true, none, .identity, none, none⟩, ⟨"area", .string, false, some ["m2"], .identity, none, none⟩, ⟨"check", .string, false, some ["entry_form"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "vacuous", "representation", "missing_method", "our_limit", "missing_premise", "not_evaluated", "not_observed", "host_form_not_read", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"mya.m2_part_u", [⟨"index", .integer, true, none, .identity, none, none⟩, ⟨"area", .string, false, some ["m2"], .identity, none, none⟩, ⟨"check", .string, false, some ["urow_form"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "vacuous", "representation", "missing_method", "our_limit", "missing_premise", "not_evaluated", "not_observed", "host_form_not_read", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"mya.m2_pol_c2", [⟨"doc", .string, true, some ["submission"], .identity, none, none⟩, ⟨"area", .string, false, some ["m2"], .identity, none, none⟩, ⟨"check", .string, false, some ["policy"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "vacuous", "representation", "missing_method", "our_limit", "missing_premise", "not_evaluated", "not_observed", "host_form_not_read", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"mya.m2_conn2_e", [⟨"index", .integer, true, none, .identity, none, none⟩, ⟨"area", .string, false, some ["m2"], .identity, none, none⟩, ⟨"obligation", .string, false, some ["CONN-2"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "vacuous", "representation", "missing_method", "our_limit", "missing_premise", "not_evaluated", "not_observed", "host_form_not_read", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"mya.m2_conn2_u", [⟨"index", .integer, true, none, .identity, none, none⟩, ⟨"area", .string, false, some ["m2"], .identity, none, none⟩, ⟨"obligation", .string, false, some ["CONN-2"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "vacuous", "representation", "missing_method", "our_limit", "missing_premise", "not_evaluated", "not_observed", "host_form_not_read", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"mya.m2_pol_c4", [⟨"doc", .string, true, some ["submission"], .identity, none, none⟩, ⟨"area", .string, false, some ["m2"], .identity, none, none⟩, ⟨"check", .string, false, some ["policy"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "vacuous", "representation", "missing_method", "our_limit", "missing_premise", "not_evaluated", "not_observed", "host_form_not_read", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"mya.m2_conn4_e", [⟨"index", .integer, true, none, .identity, none, none⟩, ⟨"area", .string, false, some ["m2"], .identity, none, none⟩, ⟨"obligation", .string, false, some ["CONN-4"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "vacuous", "representation", "missing_method", "our_limit", "missing_premise", "not_evaluated", "not_observed", "host_form_not_read", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"mya.m2_conn4_u", [⟨"index", .integer, true, none, .identity, none, none⟩, ⟨"area", .string, false, some ["m2"], .identity, none, none⟩, ⟨"obligation", .string, false, some ["CONN-4"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "vacuous", "representation", "missing_method", "our_limit", "missing_premise", "not_evaluated", "not_observed", "host_form_not_read", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"mya.m2_pol_c10", [⟨"doc", .string, true, some ["submission"], .identity, none, none⟩, ⟨"area", .string, false, some ["m2"], .identity, none, none⟩, ⟨"check", .string, false, some ["policy"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "vacuous", "representation", "missing_method", "our_limit", "missing_premise", "not_evaluated", "not_observed", "host_form_not_read", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"mya.m2_conn10_e", [⟨"index", .integer, true, none, .identity, none, none⟩, ⟨"area", .string, false, some ["m2"], .identity, none, none⟩, ⟨"obligation", .string, false, some ["CONN-10"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "vacuous", "representation", "missing_method", "our_limit", "missing_premise", "not_evaluated", "not_observed", "host_form_not_read", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"mya.m2_conn10_u", [⟨"index", .integer, true, none, .identity, none, none⟩, ⟨"area", .string, false, some ["m2"], .identity, none, none⟩, ⟨"obligation", .string, false, some ["CONN-10"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "vacuous", "representation", "missing_method", "our_limit", "missing_premise", "not_evaluated", "not_observed", "host_form_not_read", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"mya.fold_part_conn2", [⟨"part", .string, false, some ["m2_conn2_e", "m2_conn2_u", "admission", "scope", "m2_doc", "m2_e", "m2_u", "m2_pol_c2"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "vacuous", "representation", "missing_method", "our_limit", "missing_premise", "not_evaluated", "not_observed", "host_form_not_read", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"mya.fold_part_conn4", [⟨"part", .string, false, some ["m2_conn4_e", "m2_conn4_u", "admission", "scope", "m2_doc", "m2_e", "m2_u", "m2_pol_c4"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "vacuous", "representation", "missing_method", "our_limit", "missing_premise", "not_evaluated", "not_observed", "host_form_not_read", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"mya.fold_part_conn10", [⟨"part", .string, false, some ["m2_conn10_e", "m2_conn10_u", "admission", "scope", "m2_doc", "m2_e", "m2_u", "m2_pol_c10"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "vacuous", "representation", "missing_method", "our_limit", "missing_premise", "not_evaluated", "not_observed", "host_form_not_read", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"mya.obligation", [⟨"obligation", .string, false, some ["CONN-2", "CONN-4", "CONN-10"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "vacuous", "representation", "missing_method", "our_limit", "missing_premise", "not_evaluated", "not_observed", "host_form_not_read", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩]

/-- The member lookups the two kinds files declare. -/
def members : List Member :=
  [
    ⟨"my.m2_urow", ["index"], "m2u_entry", "my.m2_entry", [(.operand "user", "user"), (.operand "host", "host")], "found", "none_found", .at "mysql_user_read" "complete"⟩]

/-- Every lookup the two kinds files declare: a membership, a copy or a count. -/
def lookups : List Lookup :=
  [
    .member ⟨"my.m2_urow", ["index"], "m2u_entry", "my.m2_entry", [(.operand "user", "user"), (.operand "host", "host")], "found", "none_found", .at "mysql_user_read" "complete"⟩]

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
    ⟨"vacuous", some .notEstablished, none⟩,
    ⟨"representation", some .notEstablished, none⟩,
    ⟨"missing_method", some .notEstablished, none⟩,
    ⟨"our_limit", some .notEstablished, none⟩,
    ⟨"missing_premise", some .notEstablished, none⟩,
    ⟨"not_evaluated", some .notEstablished, none⟩,
    ⟨"not_observed", some .notEstablished, none⟩,
    ⟨"host_form_not_read", some .notEstablished, none⟩,
    ⟨"no_case", none, none⟩]
  order := ["not_evaluated", "representation", "missing_method", "our_limit", "missing_premise", "fails", "host_form_not_read", "not_observed", "vacuous", "holds", "no_case"]

/-- WORDS.json's answer kinds, each with its stamp fields and their literals. -/
def answerStamps : List (String × List (String × List String)) :=
  [
    ("mya.admission_part", [("area", ["all"]), ("check", ["admission"])]),
    ("mya.scope_part", [("area", ["all"]), ("check", ["scope"])]),
    ("mya.m2_part_doc", [("area", ["m2"]), ("check", ["rows_absent", "roster"])]),
    ("mya.m2_part_e", [("area", ["m2"]), ("check", ["entry_form"])]),
    ("mya.m2_part_u", [("area", ["m2"]), ("check", ["urow_form"])]),
    ("mya.m2_pol_c2", [("area", ["m2"]), ("check", ["policy"])]),
    ("mya.m2_conn2_e", [("area", ["m2"]), ("obligation", ["CONN-2"])]),
    ("mya.m2_conn2_u", [("area", ["m2"]), ("obligation", ["CONN-2"])]),
    ("mya.m2_pol_c4", [("area", ["m2"]), ("check", ["policy"])]),
    ("mya.m2_conn4_e", [("area", ["m2"]), ("obligation", ["CONN-4"])]),
    ("mya.m2_conn4_u", [("area", ["m2"]), ("obligation", ["CONN-4"])]),
    ("mya.m2_pol_c10", [("area", ["m2"]), ("check", ["policy"])]),
    ("mya.m2_conn10_e", [("area", ["m2"]), ("obligation", ["CONN-10"])]),
    ("mya.m2_conn10_u", [("area", ["m2"]), ("obligation", ["CONN-10"])]),
    ("mya.fold_part_conn2", [("part", ["m2_conn2_e", "m2_conn2_u", "admission", "scope", "m2_doc", "m2_e", "m2_u", "m2_pol_c2"])]),
    ("mya.fold_part_conn4", [("part", ["m2_conn4_e", "m2_conn4_u", "admission", "scope", "m2_doc", "m2_e", "m2_u", "m2_pol_c4"])]),
    ("mya.fold_part_conn10", [("part", ["m2_conn10_e", "m2_conn10_u", "admission", "scope", "m2_doc", "m2_e", "m2_u", "m2_pol_c10"])]),
    ("mya.obligation", [("obligation", ["CONN-2", "CONN-4", "CONN-10"])])]

end Assure.MysqlDeclaredConnRules
