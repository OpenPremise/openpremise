import profiles.RuleSetLookups
import profiles.RuleSetGaps
import grammar.OpsFold
import profiles.RuleSetEmpty

/-! A profile group's rule set of the fourteenth operator as a term in the operator model's own types: the
print of tools/profile_rules_lean.py over the group's four files RULES.json, KINDS.maker.json,
KINDS.answers.json and WORDS.json, whose sha256 `source` holds. No line of this file is written by hand, and
it holds no theorem. What the term carries of the four files and what it leaves out is the program's own
text. -/

namespace Assure.PgDeclaredTlsRules

open Assure.Vocab Assure.Ops Assure.RuleSet

/-- The four files this term is the print of, each with the sha256 of its bytes. -/
def source : List (String × String) :=
  [
    ("RULES.json", "78a782cf4fb1171b3b252b4e3d17dc6d806ad55ca6043d4a0abd11c0183b8078"),
    ("KINDS.maker.json", "efb82c680793034f658cdee8d13957025431f0b103712a84c4ea841ef1a158cd"),
    ("KINDS.answers.json", "0d72f7f25099541bce12c29b88f0929582c3c6d7142d83a09fec823f5753766e"),
    ("WORDS.json", "017cb3c737b7ca0f5e30911613dead461509e88de46057a2d0669e916b65b0e8")]

/-- RULES.json, row 0. -/
def rule0 : EachRule where
  row :=
    { rule_id := "tls1", profile := "pg-declared", schema_version := 1, phase := .parseBinding, priority := 0,
      source_order := 100, input_kind := ["pd.tls_channel"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.tls_1", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pd.tls_channel", "pd.tls_channel"]
  relation := "pd.tls_channel"
  order := .source
  keys := [⟨⟨"channel"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.member, ⟨"tls_cmform"⟩, "", ["not_integer", "absent"], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"sslmode"⟩, "other", [], none⟩], .selection, some "representation"⟩,
    ⟨3, [⟨.literal, ⟨"gssencmode"⟩, "other", [], none⟩], .selection, some "representation"⟩,
    ⟨4, [⟨.literal, ⟨"gss_available"⟩, "other", [], none⟩], .selection, some "representation"⟩,
    ⟨5, [⟨.cmp, ⟨"tls_cmajor"⟩, "13", [], some .le⟩], .selection, some "missing_premise"⟩,
    ⟨6, [⟨.cmp, ⟨"tls_cmajor"⟩, "19", [], some .ge⟩], .selection, some "missing_premise"⟩,
    ⟨7, [⟨.cmp, ⟨"tls_cmajor"⟩, "15", [], some .le⟩, ⟨.literal, ⟨"root"⟩, "system", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨8, [⟨.literal, ⟨"sslmode"⟩, "unset", [], none⟩], .selection, some "not_observed"⟩,
    ⟨9, [⟨.literal, ⟨"root"⟩, "system", [], none⟩, ⟨.member, ⟨"sslmode"⟩, "", ["disable", "allow", "prefer", "require", "verify-ca"], none⟩], .selection, some "fails"⟩,
    ⟨10, [⟨.literal, ⟨"gssencmode"⟩, "disable", [], none⟩, ⟨.member, ⟨"root"⟩, "", ["file", "system"], none⟩, ⟨.literal, ⟨"sslmode"⟩, "verify-full", [], none⟩], .selection, some "holds"⟩,
    ⟨11, [⟨.literal, ⟨"gss_available"⟩, "false", [], none⟩, ⟨.member, ⟨"root"⟩, "", ["file", "system"], none⟩, ⟨.literal, ⟨"sslmode"⟩, "verify-full", [], none⟩], .selection, some "holds"⟩,
    ⟨12, [⟨.literal, ⟨"gssencmode"⟩, "disable", [], none⟩, ⟨.literal, ⟨"root"⟩, "none", [], none⟩], .selection, some "fails"⟩,
    ⟨13, [⟨.literal, ⟨"gss_available"⟩, "false", [], none⟩, ⟨.literal, ⟨"root"⟩, "none", [], none⟩], .selection, some "fails"⟩,
    ⟨14, [⟨.literal, ⟨"gssencmode"⟩, "disable", [], none⟩, ⟨.member, ⟨"sslmode"⟩, "", ["disable", "allow", "prefer", "require"], none⟩], .selection, some "fails"⟩,
    ⟨15, [⟨.literal, ⟨"gss_available"⟩, "false", [], none⟩, ⟨.member, ⟨"sslmode"⟩, "", ["disable", "allow", "prefer", "require"], none⟩], .selection, some "fails"⟩,
    ⟨16, [⟨.literal, ⟨"gssencmode"⟩, "disable", [], none⟩, ⟨.literal, ⟨"root"⟩, "file", [], none⟩, ⟨.literal, ⟨"sslmode"⟩, "verify-ca", [], none⟩, ⟨.literal, ⟨"tls_ca_near"⟩, "near", [], none⟩], .selection, some "not_observed"⟩,
    ⟨17, [⟨.literal, ⟨"gss_available"⟩, "false", [], none⟩, ⟨.literal, ⟨"root"⟩, "file", [], none⟩, ⟨.literal, ⟨"sslmode"⟩, "verify-ca", [], none⟩, ⟨.literal, ⟨"tls_ca_near"⟩, "near", [], none⟩], .selection, some "not_observed"⟩,
    ⟨18, [⟨.literal, ⟨"gssencmode"⟩, "disable", [], none⟩, ⟨.literal, ⟨"root"⟩, "file", [], none⟩, ⟨.literal, ⟨"sslmode"⟩, "verify-ca", [], none⟩, ⟨.literal, ⟨"tls_ca_single"⟩, "single", [], none⟩], .selection, some "holds"⟩,
    ⟨19, [⟨.literal, ⟨"gss_available"⟩, "false", [], none⟩, ⟨.literal, ⟨"root"⟩, "file", [], none⟩, ⟨.literal, ⟨"sslmode"⟩, "verify-ca", [], none⟩, ⟨.literal, ⟨"tls_ca_single"⟩, "single", [], none⟩], .selection, some "holds"⟩,
    ⟨20, [⟨.literal, ⟨"gssencmode"⟩, "disable", [], none⟩, ⟨.literal, ⟨"root"⟩, "file", [], none⟩, ⟨.literal, ⟨"sslmode"⟩, "verify-ca", [], none⟩, ⟨.literal, ⟨"tls_ca_single"⟩, "not_single", [], none⟩, ⟨.literal, ⟨"bindings_declared"⟩, "declared", [], none⟩], .selection, some "fails"⟩,
    ⟨21, [⟨.literal, ⟨"gss_available"⟩, "false", [], none⟩, ⟨.literal, ⟨"root"⟩, "file", [], none⟩, ⟨.literal, ⟨"sslmode"⟩, "verify-ca", [], none⟩, ⟨.literal, ⟨"tls_ca_single"⟩, "not_single", [], none⟩, ⟨.literal, ⟨"bindings_declared"⟩, "declared", [], none⟩], .selection, some "fails"⟩,
    ⟨22, [⟨.literal, ⟨"gss_available"⟩, "true", [], none⟩, ⟨.member, ⟨"gssencmode"⟩, "", ["prefer", "require", "unset"], none⟩, ⟨.cmp, ⟨"tls_cmajor"⟩, "15", [], some .le⟩, ⟨.literal, ⟨"tls_any_sysroot"⟩, "some_sysroot", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨23, [⟨.literal, ⟨"gss_available"⟩, "true", [], none⟩, ⟨.member, ⟨"gssencmode"⟩, "", ["prefer", "require", "unset"], none⟩], .selection, some "missing_method"⟩,
    ⟨24, [], .selection, some "not_observed"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "m3"⟩, ⟨⟨"obligation"⟩, none, some "TLS-1"⟩]⟩
  expects := []
  cap := 64

/-- RULES.json, row 1. -/
def rule1 : EachRule where
  row :=
    { rule_id := "tls1doc", profile := "pg-declared", schema_version := 1, phase := .parseBinding, priority := 0,
      source_order := 101, input_kind := ["pd.tls_decl"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.tls_1_doc", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pd.tls_decl", "pd.tls_decl"]
  relation := "pd.tls_decl"
  order := .source
  keys := [⟨⟨"section"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"tls_snap"⟩, "snapshot_not_read", [], none⟩], .selection, some "not_evaluated"⟩,
    ⟨2, [⟨.member, ⟨"tls_roles"⟩, "", ["unread", "no_role"], none⟩], .selection, some "not_evaluated"⟩,
    ⟨3, [⟨.literal, ⟨"channels_declared"⟩, "none_declared", [], none⟩], .selection, some "vacuous"⟩,
    ⟨4, [⟨.literal, ⟨"channels_declared"⟩, "declared", [], none⟩], .selection, some "no_case"⟩,
    ⟨5, [], .selection, some "not_observed"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "m3"⟩, ⟨⟨"obligation"⟩, none, some "TLS-1"⟩]⟩
  expects := []
  cap := 4

/-- RULES.json, row 2. -/
def rule2 : EachRule where
  row :=
    { rule_id := "tls2", profile := "pg-declared", schema_version := 1, phase := .parseBinding, priority := 0,
      source_order := 102, input_kind := ["pd.tls_case_sens"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.tls_2", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pd.tls_case_sens", "pd.tls_case_sens"]
  relation := "pd.tls_case_sens"
  order := .source
  keys := [⟨⟨"record"⟩, .string⟩, ⟨⟨"role"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.member, ⟨"tls_kmform"⟩, "", ["not_integer", "absent"], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.cmp, ⟨"tls_kmajor"⟩, "17", [], some .le⟩], .selection, some "missing_premise"⟩,
    ⟨3, [⟨.cmp, ⟨"tls_kmajor"⟩, "19", [], some .ge⟩], .selection, some "missing_premise"⟩,
    ⟨4, [⟨.literal, ⟨"tls_s_ssl"⟩, "absent", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨5, [⟨.literal, ⟨"tls_s_cert"⟩, "absent", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨6, [⟨.literal, ⟨"tls_s_key"⟩, "absent", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨7, [⟨.literal, ⟨"tls_s_ca"⟩, "absent", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨8, [⟨.literal, ⟨"tls_s_minp"⟩, "absent", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨9, [⟨.literal, ⟨"tls_f_other"⟩, "unavailable", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨10, [⟨.literal, ⟨"tls_f_conf_none"⟩, "unavailable", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨11, [⟨.literal, ⟨"settings_read"⟩, "not_handed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨12, [⟨.member, ⟨"settings_read"⟩, "", ["unread", "not_handed"], none⟩], .selection, some "not_observed"⟩,
    ⟨13, [⟨.literal, ⟨"tls_rtype"⟩, "local", [], none⟩], .selection, some "no_case"⟩,
    ⟨14, [⟨.literal, ⟨"tls_rmethod"⟩, "reject", [], none⟩], .selection, some "no_case"⟩,
    ⟨15, [⟨.literal, ⟨"tls_group"⟩, "group_yes", [], none⟩, ⟨.literal, ⟨"tls_named"⟩, "named_no", [], none⟩, ⟨.literal, ⟨"tls_all"⟩, "all_no", [], none⟩, ⟨.literal, ⟨"tls_rtype"⟩, "hostssl", [], none⟩, ⟨.literal, ⟨"tls_ssl"⟩, "on", [], none⟩, ⟨.literal, ⟨"tls_ssl_eff"⟩, "agree", [], none⟩, ⟨.literal, ⟨"settings_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"records_read"⟩, "complete", [], none⟩], .selection, some "no_case"⟩,
    ⟨16, [⟨.literal, ⟨"tls_group"⟩, "group_yes", [], none⟩, ⟨.literal, ⟨"tls_named"⟩, "named_no", [], none⟩, ⟨.literal, ⟨"tls_all"⟩, "all_no", [], none⟩], .selection, some "not_observed"⟩,
    ⟨17, [⟨.literal, ⟨"tls_named"⟩, "named_no", [], none⟩, ⟨.literal, ⟨"tls_all"⟩, "all_no", [], none⟩, ⟨.literal, ⟨"records_read"⟩, "complete", [], none⟩], .selection, some "no_case"⟩,
    ⟨18, [⟨.literal, ⟨"tls_named"⟩, "named_yes", [], none⟩, ⟨.member, ⟨"tls_rtype"⟩, "", ["host", "hostnossl", "hostgssenc", "hostnogssenc"], none⟩], .selection, some "fails"⟩,
    ⟨19, [⟨.literal, ⟨"tls_all"⟩, "all_yes", [], none⟩, ⟨.member, ⟨"tls_rtype"⟩, "", ["host", "hostnossl", "hostgssenc", "hostnogssenc"], none⟩], .selection, some "fails"⟩,
    ⟨20, [⟨.literal, ⟨"tls_ssl"⟩, "unset", [], none⟩], .selection, some "not_observed"⟩,
    ⟨21, [⟨.literal, ⟨"tls_ssl_eff"⟩, "differ", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨22, [⟨.literal, ⟨"tls_ssl_eff"⟩, "not_sent", [], none⟩], .selection, some "not_observed"⟩,
    ⟨23, [⟨.literal, ⟨"tls_named"⟩, "named_yes", [], none⟩, ⟨.literal, ⟨"tls_rtype"⟩, "hostssl", [], none⟩, ⟨.literal, ⟨"tls_ssl"⟩, "off", [], none⟩, ⟨.literal, ⟨"tls_ssl_eff"⟩, "agree", [], none⟩], .selection, some "fails"⟩,
    ⟨24, [⟨.literal, ⟨"tls_all"⟩, "all_yes", [], none⟩, ⟨.literal, ⟨"tls_rtype"⟩, "hostssl", [], none⟩, ⟨.literal, ⟨"tls_ssl"⟩, "off", [], none⟩, ⟨.literal, ⟨"tls_ssl_eff"⟩, "agree", [], none⟩], .selection, some "fails"⟩,
    ⟨25, [⟨.literal, ⟨"tls_named"⟩, "named_yes", [], none⟩, ⟨.literal, ⟨"tls_rtype"⟩, "hostssl", [], none⟩, ⟨.literal, ⟨"tls_ssl"⟩, "on", [], none⟩, ⟨.literal, ⟨"tls_ssl_eff"⟩, "agree", [], none⟩, ⟨.literal, ⟨"settings_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"records_read"⟩, "complete", [], none⟩], .selection, some "holds"⟩,
    ⟨26, [⟨.literal, ⟨"tls_all"⟩, "all_yes", [], none⟩, ⟨.literal, ⟨"tls_rtype"⟩, "hostssl", [], none⟩, ⟨.literal, ⟨"tls_ssl"⟩, "on", [], none⟩, ⟨.literal, ⟨"tls_ssl_eff"⟩, "agree", [], none⟩, ⟨.literal, ⟨"settings_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"records_read"⟩, "complete", [], none⟩], .selection, some "holds"⟩,
    ⟨27, [], .selection, some "not_observed"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "m3"⟩, ⟨⟨"obligation"⟩, none, some "TLS-2"⟩]⟩
  expects := []
  cap := 4096

/-- RULES.json, row 3. -/
def rule3 : EachRule where
  row :=
    { rule_id := "tls2doc", profile := "pg-declared", schema_version := 1, phase := .parseBinding, priority := 0,
      source_order := 103, input_kind := ["pd.tls_server"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.tls_2_doc", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pd.tls_server", "pd.tls_server"]
  relation := "pd.tls_server"
  order := .source
  keys := [⟨⟨"section"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"tls_snap"⟩, "snapshot_not_read", [], none⟩], .selection, some "not_evaluated"⟩,
    ⟨2, [⟨.member, ⟨"tls_roles"⟩, "", ["unread", "no_role"], none⟩], .selection, some "not_evaluated"⟩,
    ⟨3, [⟨.member, ⟨"tls_mform"⟩, "", ["not_integer", "absent"], none⟩], .selection, some "representation"⟩,
    ⟨4, [⟨.cmp, ⟨"tls_major"⟩, "17", [], some .le⟩], .selection, some "missing_premise"⟩,
    ⟨5, [⟨.cmp, ⟨"tls_major"⟩, "19", [], some .ge⟩], .selection, some "missing_premise"⟩,
    ⟨6, [⟨.literal, ⟨"tls_s_ssl"⟩, "absent", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨7, [⟨.literal, ⟨"tls_s_cert"⟩, "absent", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨8, [⟨.literal, ⟨"tls_s_key"⟩, "absent", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨9, [⟨.literal, ⟨"tls_s_ca"⟩, "absent", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨10, [⟨.literal, ⟨"tls_s_minp"⟩, "absent", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨11, [⟨.literal, ⟨"tls_f_other"⟩, "unavailable", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨12, [⟨.literal, ⟨"tls_f_conf_none"⟩, "unavailable", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨13, [⟨.literal, ⟨"settings_read"⟩, "not_handed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨14, [⟨.member, ⟨"settings_read"⟩, "", ["unread", "not_handed"], none⟩], .selection, some "not_observed"⟩,
    ⟨15, [⟨.literal, ⟨"records_read"⟩, "unread", [], none⟩], .selection, some "not_observed"⟩,
    ⟨16, [⟨.member, ⟨"tls_sens"⟩, "", ["not_of_type", "item_over_length"], none⟩], .selection, some "not_observed"⟩,
    ⟨17, [⟨.literal, ⟨"tls_sens"⟩, "none_declared", [], none⟩, ⟨.literal, ⟨"records_read"⟩, "complete", [], none⟩], .selection, some "vacuous"⟩,
    ⟨18, [⟨.literal, ⟨"tls_sens"⟩, "declared", [], none⟩, ⟨.literal, ⟨"records_read"⟩, "complete", [], none⟩], .selection, some "no_case"⟩,
    ⟨19, [], .selection, some "not_observed"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "m3"⟩, ⟨⟨"obligation"⟩, none, some "TLS-2"⟩]⟩
  expects := []
  cap := 4

/-- RULES.json, row 4. -/
def rule4 : EachRule where
  row :=
    { rule_id := "tls3", profile := "pg-declared", schema_version := 1, phase := .parseBinding, priority := 0,
      source_order := 104, input_kind := ["pd.tls_case_cert"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.tls_3", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pd.tls_case_cert", "pd.tls_case_cert"]
  relation := "pd.tls_case_cert"
  order := .source
  keys := [⟨⟨"record"⟩, .string⟩, ⟨⟨"role"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.member, ⟨"tls_kmform"⟩, "", ["not_integer", "absent"], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.cmp, ⟨"tls_kmajor"⟩, "15", [], some .le⟩], .selection, some "missing_premise"⟩,
    ⟨3, [⟨.cmp, ⟨"tls_kmajor"⟩, "19", [], some .ge⟩], .selection, some "missing_premise"⟩,
    ⟨4, [⟨.literal, ⟨"tls_s_ssl"⟩, "absent", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨5, [⟨.literal, ⟨"tls_s_cert"⟩, "absent", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨6, [⟨.literal, ⟨"tls_s_key"⟩, "absent", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨7, [⟨.literal, ⟨"tls_s_ca"⟩, "absent", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨8, [⟨.literal, ⟨"tls_s_minp"⟩, "absent", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨9, [⟨.literal, ⟨"tls_f_other"⟩, "unavailable", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨10, [⟨.literal, ⟨"tls_f_conf_none"⟩, "unavailable", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨11, [⟨.literal, ⟨"settings_read"⟩, "not_handed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨12, [⟨.member, ⟨"settings_read"⟩, "", ["unread", "not_handed"], none⟩], .selection, some "not_observed"⟩,
    ⟨13, [⟨.literal, ⟨"tls_rtype"⟩, "local", [], none⟩], .selection, some "no_case"⟩,
    ⟨14, [⟨.literal, ⟨"tls_rmethod"⟩, "reject", [], none⟩], .selection, some "no_case"⟩,
    ⟨15, [⟨.literal, ⟨"tls_group"⟩, "group_yes", [], none⟩, ⟨.literal, ⟨"tls_named"⟩, "named_no", [], none⟩, ⟨.literal, ⟨"tls_all"⟩, "all_no", [], none⟩, ⟨.literal, ⟨"tls_rtype"⟩, "hostssl", [], none⟩, ⟨.literal, ⟨"tls_rmethod"⟩, "cert", [], none⟩, ⟨.literal, ⟨"tls_ca"⟩, "named", [], none⟩, ⟨.literal, ⟨"tls_ca_eff"⟩, "agree", [], none⟩, ⟨.literal, ⟨"settings_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"records_read"⟩, "complete", [], none⟩], .selection, some "no_case"⟩,
    ⟨16, [⟨.literal, ⟨"tls_group"⟩, "group_yes", [], none⟩, ⟨.literal, ⟨"tls_named"⟩, "named_no", [], none⟩, ⟨.literal, ⟨"tls_all"⟩, "all_no", [], none⟩, ⟨.literal, ⟨"tls_rtype"⟩, "hostssl", [], none⟩, ⟨.literal, ⟨"tls_rcert"⟩, "verify-full", [], none⟩, ⟨.literal, ⟨"tls_ca"⟩, "named", [], none⟩, ⟨.literal, ⟨"tls_ca_eff"⟩, "agree", [], none⟩, ⟨.literal, ⟨"settings_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"records_read"⟩, "complete", [], none⟩], .selection, some "no_case"⟩,
    ⟨17, [⟨.literal, ⟨"tls_group"⟩, "group_yes", [], none⟩, ⟨.literal, ⟨"tls_named"⟩, "named_no", [], none⟩, ⟨.literal, ⟨"tls_all"⟩, "all_no", [], none⟩], .selection, some "not_observed"⟩,
    ⟨18, [⟨.literal, ⟨"tls_named"⟩, "named_no", [], none⟩, ⟨.literal, ⟨"tls_all"⟩, "all_no", [], none⟩, ⟨.literal, ⟨"records_read"⟩, "complete", [], none⟩], .selection, some "no_case"⟩,
    ⟨19, [⟨.literal, ⟨"tls_named"⟩, "named_yes", [], none⟩, ⟨.member, ⟨"tls_rtype"⟩, "", ["host", "hostnossl", "hostgssenc", "hostnogssenc"], none⟩], .selection, some "fails"⟩,
    ⟨20, [⟨.literal, ⟨"tls_all"⟩, "all_yes", [], none⟩, ⟨.member, ⟨"tls_rtype"⟩, "", ["host", "hostnossl", "hostgssenc", "hostnogssenc"], none⟩], .selection, some "fails"⟩,
    ⟨21, [⟨.literal, ⟨"tls_ca"⟩, "unset", [], none⟩], .selection, some "not_observed"⟩,
    ⟨22, [⟨.literal, ⟨"tls_ca_eff"⟩, "differ", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨23, [⟨.literal, ⟨"tls_ca_eff"⟩, "not_sent", [], none⟩], .selection, some "not_observed"⟩,
    ⟨24, [⟨.literal, ⟨"tls_rtype"⟩, "hostssl", [], none⟩, ⟨.literal, ⟨"tls_ssl"⟩, "off", [], none⟩, ⟨.literal, ⟨"tls_ssl_eff"⟩, "agree", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨25, [⟨.literal, ⟨"tls_named"⟩, "named_yes", [], none⟩, ⟨.member, ⟨"tls_ca"⟩, "", ["empty", "none_word"], none⟩, ⟨.literal, ⟨"tls_ca_eff"⟩, "agree", [], none⟩], .selection, some "fails"⟩,
    ⟨26, [⟨.literal, ⟨"tls_all"⟩, "all_yes", [], none⟩, ⟨.member, ⟨"tls_ca"⟩, "", ["empty", "none_word"], none⟩, ⟨.literal, ⟨"tls_ca_eff"⟩, "agree", [], none⟩], .selection, some "fails"⟩,
    ⟨27, [⟨.literal, ⟨"tls_named"⟩, "named_yes", [], none⟩, ⟨.literal, ⟨"tls_rtype"⟩, "hostssl", [], none⟩, ⟨.literal, ⟨"tls_rmethod"⟩, "cert", [], none⟩, ⟨.literal, ⟨"tls_ca"⟩, "named", [], none⟩, ⟨.literal, ⟨"tls_ca_eff"⟩, "agree", [], none⟩, ⟨.literal, ⟨"tls_ssl"⟩, "on", [], none⟩, ⟨.literal, ⟨"tls_ssl_eff"⟩, "agree", [], none⟩, ⟨.literal, ⟨"settings_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"records_read"⟩, "complete", [], none⟩], .selection, some "holds"⟩,
    ⟨28, [⟨.literal, ⟨"tls_all"⟩, "all_yes", [], none⟩, ⟨.literal, ⟨"tls_rtype"⟩, "hostssl", [], none⟩, ⟨.literal, ⟨"tls_rmethod"⟩, "cert", [], none⟩, ⟨.literal, ⟨"tls_ca"⟩, "named", [], none⟩, ⟨.literal, ⟨"tls_ca_eff"⟩, "agree", [], none⟩, ⟨.literal, ⟨"tls_ssl"⟩, "on", [], none⟩, ⟨.literal, ⟨"tls_ssl_eff"⟩, "agree", [], none⟩, ⟨.literal, ⟨"settings_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"records_read"⟩, "complete", [], none⟩], .selection, some "holds"⟩,
    ⟨29, [⟨.literal, ⟨"tls_named"⟩, "named_yes", [], none⟩, ⟨.literal, ⟨"tls_rtype"⟩, "hostssl", [], none⟩, ⟨.literal, ⟨"tls_rcert"⟩, "verify-full", [], none⟩, ⟨.literal, ⟨"tls_ca"⟩, "named", [], none⟩, ⟨.literal, ⟨"tls_ca_eff"⟩, "agree", [], none⟩, ⟨.literal, ⟨"tls_ssl"⟩, "on", [], none⟩, ⟨.literal, ⟨"tls_ssl_eff"⟩, "agree", [], none⟩, ⟨.literal, ⟨"settings_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"records_read"⟩, "complete", [], none⟩], .selection, some "holds"⟩,
    ⟨30, [⟨.literal, ⟨"tls_all"⟩, "all_yes", [], none⟩, ⟨.literal, ⟨"tls_rtype"⟩, "hostssl", [], none⟩, ⟨.literal, ⟨"tls_rcert"⟩, "verify-full", [], none⟩, ⟨.literal, ⟨"tls_ca"⟩, "named", [], none⟩, ⟨.literal, ⟨"tls_ca_eff"⟩, "agree", [], none⟩, ⟨.literal, ⟨"tls_ssl"⟩, "on", [], none⟩, ⟨.literal, ⟨"tls_ssl_eff"⟩, "agree", [], none⟩, ⟨.literal, ⟨"settings_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"records_read"⟩, "complete", [], none⟩], .selection, some "holds"⟩,
    ⟨31, [⟨.literal, ⟨"tls_rcert"⟩, "unset", [], none⟩], .selection, some "not_observed"⟩,
    ⟨32, [⟨.literal, ⟨"tls_named"⟩, "named_yes", [], none⟩, ⟨.literal, ⟨"tls_rtype"⟩, "hostssl", [], none⟩, ⟨.member, ⟨"tls_rmethod"⟩, "", ["scram-sha-256", "md5", "password", "trust"], none⟩, ⟨.member, ⟨"tls_rcert"⟩, "", ["none", "verify-ca"], none⟩, ⟨.literal, ⟨"tls_ca"⟩, "named", [], none⟩, ⟨.literal, ⟨"tls_ca_eff"⟩, "agree", [], none⟩, ⟨.literal, ⟨"records_read"⟩, "complete", [], none⟩], .selection, some "fails"⟩,
    ⟨33, [⟨.literal, ⟨"tls_all"⟩, "all_yes", [], none⟩, ⟨.literal, ⟨"tls_rtype"⟩, "hostssl", [], none⟩, ⟨.member, ⟨"tls_rmethod"⟩, "", ["scram-sha-256", "md5", "password", "trust"], none⟩, ⟨.member, ⟨"tls_rcert"⟩, "", ["none", "verify-ca"], none⟩, ⟨.literal, ⟨"tls_ca"⟩, "named", [], none⟩, ⟨.literal, ⟨"tls_ca_eff"⟩, "agree", [], none⟩, ⟨.literal, ⟨"records_read"⟩, "complete", [], none⟩], .selection, some "fails"⟩,
    ⟨34, [], .selection, some "not_observed"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "m3"⟩, ⟨⟨"obligation"⟩, none, some "TLS-3"⟩]⟩
  expects := []
  cap := 4096

/-- RULES.json, row 5. -/
def rule5 : EachRule where
  row :=
    { rule_id := "tls3doc", profile := "pg-declared", schema_version := 1, phase := .parseBinding, priority := 0,
      source_order := 105, input_kind := ["pd.tls_server"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.tls_3_doc", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pd.tls_server", "pd.tls_server"]
  relation := "pd.tls_server"
  order := .source
  keys := [⟨⟨"section"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"tls_snap"⟩, "snapshot_not_read", [], none⟩], .selection, some "not_evaluated"⟩,
    ⟨2, [⟨.member, ⟨"tls_roles"⟩, "", ["unread", "no_role"], none⟩], .selection, some "not_evaluated"⟩,
    ⟨3, [⟨.member, ⟨"tls_mform"⟩, "", ["not_integer", "absent"], none⟩], .selection, some "representation"⟩,
    ⟨4, [⟨.cmp, ⟨"tls_major"⟩, "15", [], some .le⟩], .selection, some "missing_premise"⟩,
    ⟨5, [⟨.cmp, ⟨"tls_major"⟩, "19", [], some .ge⟩], .selection, some "missing_premise"⟩,
    ⟨6, [⟨.literal, ⟨"tls_s_ssl"⟩, "absent", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨7, [⟨.literal, ⟨"tls_s_cert"⟩, "absent", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨8, [⟨.literal, ⟨"tls_s_key"⟩, "absent", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨9, [⟨.literal, ⟨"tls_s_ca"⟩, "absent", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨10, [⟨.literal, ⟨"tls_s_minp"⟩, "absent", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨11, [⟨.literal, ⟨"tls_f_other"⟩, "unavailable", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨12, [⟨.literal, ⟨"tls_f_conf_none"⟩, "unavailable", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨13, [⟨.literal, ⟨"settings_read"⟩, "not_handed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨14, [⟨.member, ⟨"settings_read"⟩, "", ["unread", "not_handed"], none⟩], .selection, some "not_observed"⟩,
    ⟨15, [⟨.literal, ⟨"records_read"⟩, "unread", [], none⟩], .selection, some "not_observed"⟩,
    ⟨16, [⟨.member, ⟨"tls_certr"⟩, "", ["not_of_type", "item_over_length"], none⟩], .selection, some "not_observed"⟩,
    ⟨17, [⟨.literal, ⟨"tls_certr"⟩, "none_declared", [], none⟩, ⟨.literal, ⟨"records_read"⟩, "complete", [], none⟩], .selection, some "vacuous"⟩,
    ⟨18, [⟨.literal, ⟨"tls_certr"⟩, "declared", [], none⟩, ⟨.literal, ⟨"records_read"⟩, "complete", [], none⟩], .selection, some "no_case"⟩,
    ⟨19, [], .selection, some "not_observed"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "m3"⟩, ⟨⟨"obligation"⟩, none, some "TLS-3"⟩]⟩
  expects := []
  cap := 4

/-- RULES.json, row 6. -/
def rule6 : EachRule where
  row :=
    { rule_id := "tls4", profile := "pg-declared", schema_version := 1, phase := .parseBinding, priority := 0,
      source_order := 106, input_kind := ["pd.tls_server"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.tls_4", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pd.tls_server", "pd.tls_server"]
  relation := "pd.tls_server"
  order := .source
  keys := [⟨⟨"section"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"tls_snap"⟩, "snapshot_not_read", [], none⟩], .selection, some "not_evaluated"⟩,
    ⟨2, [⟨.member, ⟨"tls_roles"⟩, "", ["unread", "no_role"], none⟩], .selection, some "not_evaluated"⟩,
    ⟨3, [⟨.member, ⟨"tls_mform"⟩, "", ["not_integer", "absent"], none⟩], .selection, some "representation"⟩,
    ⟨4, [⟨.cmp, ⟨"tls_major"⟩, "17", [], some .le⟩], .selection, some "missing_premise"⟩,
    ⟨5, [⟨.cmp, ⟨"tls_major"⟩, "19", [], some .ge⟩], .selection, some "missing_premise"⟩,
    ⟨6, [⟨.literal, ⟨"tls_s_ssl"⟩, "absent", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨7, [⟨.literal, ⟨"tls_s_cert"⟩, "absent", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨8, [⟨.literal, ⟨"tls_s_key"⟩, "absent", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨9, [⟨.literal, ⟨"tls_s_ca"⟩, "absent", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨10, [⟨.literal, ⟨"tls_s_minp"⟩, "absent", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨11, [⟨.literal, ⟨"tls_f_other"⟩, "unavailable", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨12, [⟨.literal, ⟨"tls_f_conf_none"⟩, "unavailable", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨13, [⟨.literal, ⟨"settings_read"⟩, "not_handed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨14, [⟨.member, ⟨"settings_read"⟩, "", ["unread", "not_handed"], none⟩], .selection, some "not_observed"⟩,
    ⟨15, [⟨.literal, ⟨"min_protocol"⟩, "unset", [], none⟩], .selection, some "not_observed"⟩,
    ⟨16, [⟨.literal, ⟨"tls_floor"⟩, "unset", [], none⟩], .selection, some "not_observed"⟩,
    ⟨17, [⟨.literal, ⟨"minp_in_effect"⟩, "differ", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨18, [⟨.literal, ⟨"minp_in_effect"⟩, "not_sent", [], none⟩], .selection, some "not_observed"⟩,
    ⟨19, [⟨.literal, ⟨"tls_floor"⟩, "TLSv1", [], none⟩, ⟨.member, ⟨"min_protocol"⟩, "", ["TLSv1", "TLSv1.1", "TLSv1.2", "TLSv1.3"], none⟩, ⟨.literal, ⟨"minp_in_effect"⟩, "agree", [], none⟩, ⟨.literal, ⟨"settings_read"⟩, "complete", [], none⟩], .selection, some "holds"⟩,
    ⟨20, [⟨.literal, ⟨"tls_floor"⟩, "TLSv1.1", [], none⟩, ⟨.literal, ⟨"min_protocol"⟩, "TLSv1", [], none⟩, ⟨.literal, ⟨"minp_in_effect"⟩, "agree", [], none⟩], .selection, some "fails"⟩,
    ⟨21, [⟨.literal, ⟨"tls_floor"⟩, "TLSv1.1", [], none⟩, ⟨.member, ⟨"min_protocol"⟩, "", ["TLSv1.1", "TLSv1.2", "TLSv1.3"], none⟩, ⟨.literal, ⟨"minp_in_effect"⟩, "agree", [], none⟩, ⟨.literal, ⟨"settings_read"⟩, "complete", [], none⟩], .selection, some "holds"⟩,
    ⟨22, [⟨.literal, ⟨"tls_floor"⟩, "TLSv1.2", [], none⟩, ⟨.member, ⟨"min_protocol"⟩, "", ["TLSv1", "TLSv1.1"], none⟩, ⟨.literal, ⟨"minp_in_effect"⟩, "agree", [], none⟩], .selection, some "fails"⟩,
    ⟨23, [⟨.literal, ⟨"tls_floor"⟩, "TLSv1.2", [], none⟩, ⟨.member, ⟨"min_protocol"⟩, "", ["TLSv1.2", "TLSv1.3"], none⟩, ⟨.literal, ⟨"minp_in_effect"⟩, "agree", [], none⟩, ⟨.literal, ⟨"settings_read"⟩, "complete", [], none⟩], .selection, some "holds"⟩,
    ⟨24, [⟨.literal, ⟨"tls_floor"⟩, "TLSv1.3", [], none⟩, ⟨.member, ⟨"min_protocol"⟩, "", ["TLSv1", "TLSv1.1", "TLSv1.2"], none⟩, ⟨.literal, ⟨"minp_in_effect"⟩, "agree", [], none⟩], .selection, some "fails"⟩,
    ⟨25, [⟨.literal, ⟨"tls_floor"⟩, "TLSv1.3", [], none⟩, ⟨.literal, ⟨"min_protocol"⟩, "TLSv1.3", [], none⟩, ⟨.literal, ⟨"minp_in_effect"⟩, "agree", [], none⟩, ⟨.literal, ⟨"settings_read"⟩, "complete", [], none⟩], .selection, some "holds"⟩,
    ⟨26, [], .selection, some "not_observed"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "m3"⟩, ⟨⟨"obligation"⟩, none, some "TLS-4"⟩]⟩
  expects := []
  cap := 4

/-- RULES.json, row 7. -/
def rule7 : EachRule where
  row :=
    { rule_id := "tls5", profile := "pg-declared", schema_version := 1, phase := .parseBinding, priority := 0,
      source_order := 107, input_kind := ["pd.tls_decl"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.tls_5", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pd.tls_decl", "pd.tls_decl"]
  relation := "pd.tls_decl"
  order := .source
  keys := [⟨⟨"section"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"tls_snap"⟩, "snapshot_not_read", [], none⟩], .selection, some "not_evaluated"⟩,
    ⟨2, [⟨.member, ⟨"tls_roles"⟩, "", ["unread", "no_role"], none⟩], .selection, some "not_evaluated"⟩,
    ⟨3, [⟨.member, ⟨"major_form"⟩, "", ["not_integer", "absent"], none⟩], .selection, some "representation"⟩,
    ⟨4, [⟨.cmp, ⟨"major"⟩, "17", [], some .le⟩], .selection, some "missing_premise"⟩,
    ⟨5, [⟨.cmp, ⟨"major"⟩, "19", [], some .ge⟩], .selection, some "missing_premise"⟩,
    ⟨6, [⟨.literal, ⟨"key_mode"⟩, "unset", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.member, ⟨"key_mode"⟩, "", ["0600", "0400"], none⟩], .selection, some "holds"⟩,
    ⟨8, [⟨.literal, ⟨"key_mode"⟩, "0640", [], none⟩, ⟨.member, ⟨"key_owner"⟩, "", ["unset", "outside"], none⟩], .selection, some "not_observed"⟩,
    ⟨9, [⟨.literal, ⟨"key_mode"⟩, "0640", [], none⟩, ⟨.literal, ⟨"key_owner"⟩, "root", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"key_mode"⟩, "0640", [], none⟩, ⟨.member, ⟨"key_owner"⟩, "", ["postgres", "other"], none⟩], .selection, some "fails"⟩,
    ⟨11, [⟨.member, ⟨"key_mode"⟩, "", ["0644", "0660", "0777"], none⟩], .selection, some "fails"⟩,
    ⟨12, [], .selection, some "not_observed"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "m3"⟩, ⟨⟨"obligation"⟩, none, some "TLS-5"⟩]⟩
  expects := []
  cap := 4

/-- RULES.json, row 8. -/
def rule8 : EachRule where
  row :=
    { rule_id := "tlsp_uentry", profile := "pg-declared", schema_version := 1, phase := .parseBinding, priority := 0,
      source_order := 108, input_kind := ["pd.tlsp_user_entry"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.tlsp_m3_23", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pd.tlsp_user_entry", "pd.tlsp_user_entry"]
  relation := "pd.tlsp_user_entry"
  order := .source
  keys := [⟨⟨"thing"⟩, .string⟩, ⟨⟨"item"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.member, ⟨"tlsp_ue_type"⟩, "", ["host", "hostssl", "hostnossl", "hostgssenc", "hostnogssenc"], none⟩, ⟨.literal, ⟨"plain"⟩, "false", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.member, ⟨"tlsp_ue_type"⟩, "", ["host", "hostssl", "hostnossl", "hostgssenc", "hostnogssenc"], none⟩, ⟨.literal, ⟨"quoted"⟩, "true", [], none⟩, ⟨.literal, ⟨"item"⟩, "all", [], none⟩], .selection, some "representation"⟩,
    ⟨3, [], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "m3"⟩, ⟨⟨"check"⟩, none, some "tlsp_uentry"⟩]⟩
  expects := []
  cap := 4096

/-- RULES.json, row 9. -/
def rule9 : EachRule where
  row :=
    { rule_id := "tlsp_uentry_len", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 0, source_order := 109, input_kind := ["pd.tlsp_user_entry"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.tlsp_m3_23", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pd.tlsp_user_entry", "pd.tlsp_user_entry"]
  relation := "pd.tlsp_user_entry"
  order := .source
  keys := [⟨⟨"thing"⟩, .string⟩, ⟨⟨"item"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.member, ⟨"tlsp_ue_type"⟩, "", ["host", "hostssl", "hostnossl", "hostgssenc", "hostnogssenc"], none⟩, ⟨.cmp, ⟨"len"⟩, "65", [], some .ge⟩], .selection, some "representation"⟩,
    ⟨2, [], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "m3"⟩, ⟨⟨"check"⟩, none, some "tlsp_uentry_len"⟩]⟩
  expects := []
  cap := 4096

/-- RULES.json, row 10. -/
def rule10 : EachRule where
  row :=
    { rule_id := "tlsp_ext", profile := "pg-declared", schema_version := 1, phase := .parseBinding, priority := 0,
      source_order := 110, input_kind := ["pd.tlsp_record"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.tlsp_m3_23r", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["pd.tlsp_record", "pd.tlsp_record"]
  relation := "pd.tlsp_record"
  order := .source
  keys := [⟨⟨"thing"⟩, .string⟩, ⟨⟨"item"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.member, ⟨"tlsp_r_type"⟩, "", ["host", "hostssl", "hostnossl", "hostgssenc", "hostnogssenc"], none⟩, ⟨.member, ⟨"method"⟩, "", ["oauth", "ldap", "radius", "pam", "gss", "sspi", "ident"], none⟩], .selection, some "missing_method"⟩,
    ⟨2, [], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "m3"⟩, ⟨⟨"check"⟩, none, some "tlsp_ext"⟩]⟩
  expects := []
  cap := 4096

/-- RULES.json, row 11. -/
def rule11 : EachRule where
  row :=
    { rule_id := "tlsp_minp", profile := "pg-declared", schema_version := 1, phase := .parseBinding, priority := 0,
      source_order := 111, input_kind := ["pd.tlsp_server"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.tlsp_m3_4", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pd.tlsp_server", "pd.tlsp_server"]
  relation := "pd.tlsp_server"
  order := .source
  keys := [⟨⟨"thing"⟩, .string⟩, ⟨⟨"item"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"tlsp_sv_read"⟩, "not_handed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨2, [⟨.literal, ⟨"tlsp_sv_read"⟩, "unread", [], none⟩], .selection, some "not_observed"⟩,
    ⟨3, [⟨.literal, ⟨"tlsp_sv_minp"⟩, "other", [], none⟩], .selection, some "representation"⟩,
    ⟨4, [], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "m3"⟩, ⟨⟨"check"⟩, none, some "tlsp_minp"⟩]⟩
  expects := []
  cap := 4

/-- RULES.json, row 12. -/
def rule12 : EachRule where
  row :=
    { rule_id := "tlsp_floor", profile := "pg-declared", schema_version := 1, phase := .parseBinding, priority := 0,
      source_order := 112, input_kind := ["pd.tlsp_decl"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.tlsp_m3_4d", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pd.tlsp_decl", "pd.tlsp_decl"]
  relation := "pd.tlsp_decl"
  order := .source
  keys := [⟨⟨"thing"⟩, .string⟩, ⟨⟨"item"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.member, ⟨"floor"⟩, "", ["unset", "other"], none⟩], .selection, some "representation"⟩,
    ⟨2, [], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "m3"⟩, ⟨⟨"check"⟩, none, some "tlsp_floor"⟩]⟩
  expects := []
  cap := 4

/-- RULES.json, row 13. -/
def rule13 : EachRule where
  row :=
    { rule_id := "tlsp_kmode", profile := "pg-declared", schema_version := 1, phase := .parseBinding, priority := 0,
      source_order := 113, input_kind := ["pd.tlsp_decl"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.tlsp_m3_5", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pd.tlsp_decl", "pd.tlsp_decl"]
  relation := "pd.tlsp_decl"
  order := .source
  keys := [⟨⟨"thing"⟩, .string⟩, ⟨⟨"item"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.member, ⟨"key_mode"⟩, "", ["unset", "other"], none⟩], .selection, some "representation"⟩,
    ⟨2, [], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "m3"⟩, ⟨⟨"check"⟩, none, some "tlsp_kmode"⟩]⟩
  expects := []
  cap := 4

/-- RULES.json, row 14. -/
def rule14 : EachRule where
  row :=
    { rule_id := "tlsp_kowner", profile := "pg-declared", schema_version := 1, phase := .parseBinding, priority := 0,
      source_order := 114, input_kind := ["pd.tlsp_decl"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.tlsp_m3_5", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pd.tlsp_decl", "pd.tlsp_decl"]
  relation := "pd.tlsp_decl"
  order := .source
  keys := [⟨⟨"thing"⟩, .string⟩, ⟨⟨"item"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.member, ⟨"key_owner"⟩, "", ["unset", "outside"], none⟩], .selection, some "representation"⟩,
    ⟨2, [], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "m3"⟩, ⟨⟨"check"⟩, none, some "tlsp_kowner"⟩]⟩
  expects := []
  cap := 4

/-- RULES.json, row 15. -/
def rule15 : EachRule where
  row :=
    { rule_id := "tlsp_sslfiles", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 0, source_order := 115, input_kind := ["pd.tlsp_server"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.tlsp_m3_2", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pd.tlsp_server", "pd.tlsp_server"]
  relation := "pd.tlsp_server"
  order := .source
  keys := [⟨⟨"thing"⟩, .string⟩, ⟨⟨"item"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"tlsp_sv_read"⟩, "not_handed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨2, [⟨.literal, ⟨"tlsp_sv_read"⟩, "unread", [], none⟩], .selection, some "not_observed"⟩,
    ⟨3, [⟨.literal, ⟨"tlsp_sv_ssl"⟩, "on", [], none⟩, ⟨.literal, ⟨"cert_file"⟩, "none_word", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨4, [⟨.literal, ⟨"tlsp_sv_ssl"⟩, "on", [], none⟩, ⟨.literal, ⟨"key_file"⟩, "none_word", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨5, [], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "m3"⟩, ⟨⟨"check"⟩, none, some "tlsp_sslfiles"⟩]⟩
  expects := []
  cap := 4

/-- RULES.json, row 16. -/
def rule16 : EachRule where
  row :=
    { rule_id := "tlsp_method", profile := "pg-declared", schema_version := 1, phase := .parseBinding, priority := 0,
      source_order := 116, input_kind := ["pd.tlsp_record"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.tlsp_m3_23r", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["pd.tlsp_record", "pd.tlsp_record"]
  relation := "pd.tlsp_record"
  order := .source
  keys := [⟨⟨"thing"⟩, .string⟩, ⟨⟨"item"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.member, ⟨"tlsp_r_type"⟩, "", ["host", "hostssl", "hostnossl", "hostgssenc", "hostnogssenc"], none⟩, ⟨.literal, ⟨"method"⟩, "other", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "m3"⟩, ⟨⟨"check"⟩, none, some "tlsp_method"⟩]⟩
  expects := []
  cap := 4096

/-- RULES.json, row 17. -/
def rule17 : EachRule where
  row :=
    { rule_id := "tlsp_ccert", profile := "pg-declared", schema_version := 1, phase := .parseBinding, priority := 0,
      source_order := 117, input_kind := ["pd.tlsp_record"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.tlsp_m3_3", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pd.tlsp_record", "pd.tlsp_record"]
  relation := "pd.tlsp_record"
  order := .source
  keys := [⟨⟨"thing"⟩, .string⟩, ⟨⟨"item"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.member, ⟨"tlsp_r_type"⟩, "", ["host", "hostssl", "hostnossl", "hostgssenc", "hostnogssenc"], none⟩, ⟨.literal, ⟨"tlsp_r_cert"⟩, "other", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "m3"⟩, ⟨⟨"check"⟩, none, some "tlsp_ccert"⟩]⟩
  expects := []
  cap := 4096

/-- RULES.json, row 18. -/
def rule18 : EachRule where
  row :=
    { rule_id := "tlsp_ccert_nossl", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 0, source_order := 118, input_kind := ["pd.tlsp_record"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.tlsp_m3_3", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pd.tlsp_record", "pd.tlsp_record"]
  relation := "pd.tlsp_record"
  order := .source
  keys := [⟨⟨"thing"⟩, .string⟩, ⟨⟨"item"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.member, ⟨"tlsp_r_type"⟩, "", ["host", "hostnossl", "hostgssenc", "hostnogssenc"], none⟩, ⟨.member, ⟨"tlsp_r_cert"⟩, "", ["verify-ca", "verify-full"], none⟩], .selection, some "representation"⟩,
    ⟨2, [], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "m3"⟩, ⟨⟨"check"⟩, none, some "tlsp_ccert_nossl"⟩]⟩
  expects := []
  cap := 4096

/-- RULES.json, row 19. -/
def rule19 : EachRule where
  row :=
    { rule_id := "tlsp_cert_nossl", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 0, source_order := 119, input_kind := ["pd.tlsp_record"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.tlsp_m3_3", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pd.tlsp_record", "pd.tlsp_record"]
  relation := "pd.tlsp_record"
  order := .source
  keys := [⟨⟨"thing"⟩, .string⟩, ⟨⟨"item"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.member, ⟨"tlsp_r_type"⟩, "", ["host", "hostnossl", "hostgssenc", "hostnogssenc"], none⟩, ⟨.literal, ⟨"method"⟩, "cert", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "m3"⟩, ⟨⟨"check"⟩, none, some "tlsp_cert_nossl"⟩]⟩
  expects := []
  cap := 4096

/-- RULES.json, row 20. -/
def rule20 : EachRule where
  row :=
    { rule_id := "tlsp_applying", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 0, source_order := 120, input_kind := ["pd.tlsp_applying"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.tlsp_m3_g03", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["pd.tlsp_applying", "pd.tlsp_applying"]
  relation := "pd.tlsp_applying"
  order := .source
  keys := [⟨⟨"thing"⟩, .string⟩, ⟨⟨"item"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"applying"⟩, "some", [], none⟩], .selection, some "missing_method"⟩,
    ⟨2, [⟨.literal, ⟨"applying"⟩, "unread", [], none⟩], .selection, some "not_observed"⟩,
    ⟨3, [], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "m3"⟩, ⟨⟨"check"⟩, none, some "tlsp_applying"⟩]⟩
  expects := []
  cap := 4

/-- RULES.json, row 21. -/
def rule21 : EachRule where
  row :=
    { rule_id := "tlsp_channel", profile := "pg-declared", schema_version := 1, phase := .parseBinding, priority := 0,
      source_order := 121, input_kind := ["pd.tlsp_channel"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.tlsp_m3_ch", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pd.tlsp_channel", "pd.tlsp_channel"]
  relation := "pd.tlsp_channel"
  order := .source
  keys := [⟨⟨"thing"⟩, .string⟩, ⟨⟨"item"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.member, ⟨"chan_kind"⟩, "", ["other", "unset"], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.member, ⟨"chan_role"⟩, "", ["other", "unset"], none⟩], .selection, some "representation"⟩,
    ⟨3, [], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "m3"⟩, ⟨⟨"check"⟩, none, some "tlsp_channel"⟩]⟩
  expects := []
  cap := 64

/-- RULES.json, row 22. -/
def rule22 : EachRule where
  row :=
    { rule_id := "fold.tls-1.tls_1", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 122, input_kind := ["pda.tls_1"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.tls_fold_1", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pda.tls_1", "pda.tls_1"]
  relation := "pda.tls_1"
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
  stamp := ⟨[⟨⟨"for"⟩, none, some "TLS-1"⟩, ⟨⟨"part"⟩, none, some "tls_1"⟩]⟩
  expects := [⟨"tls1", [("area", "m3"), ("obligation", "TLS-1")]⟩]
  cap := 64

/-- RULES.json, row 23. -/
def rule23 : EachRule where
  row :=
    { rule_id := "fold.tls-1.tls_1_doc", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 123, input_kind := ["pda.tls_1_doc"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.tls_fold_1", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pda.tls_1_doc", "pda.tls_1_doc"]
  relation := "pda.tls_1_doc"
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
  stamp := ⟨[⟨⟨"for"⟩, none, some "TLS-1"⟩, ⟨⟨"part"⟩, none, some "tls_1_doc"⟩]⟩
  expects := [⟨"tls1doc", [("area", "m3"), ("obligation", "TLS-1")]⟩]
  cap := 64

/-- RULES.json, row 24. -/
def rule24 : EachRule where
  row :=
    { rule_id := "fold.tls-1.tlsp_m3_g03", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 124, input_kind := ["pda.tlsp_m3_g03"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.tls_fold_1", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pda.tlsp_m3_g03", "pda.tlsp_m3_g03"]
  relation := "pda.tlsp_m3_g03"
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
  stamp := ⟨[⟨⟨"for"⟩, none, some "TLS-1"⟩, ⟨⟨"part"⟩, none, some "tlsp_m3_g03"⟩]⟩
  expects := [⟨"tlsp_applying", [("area", "m3"), ("check", "tlsp_applying")]⟩]
  cap := 64

/-- RULES.json, row 25. -/
def rule25 : EachRule where
  row :=
    { rule_id := "fold.tls-1.tlsp_m3_ch", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 125, input_kind := ["pda.tlsp_m3_ch"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.tls_fold_1", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pda.tlsp_m3_ch", "pda.tlsp_m3_ch"]
  relation := "pda.tlsp_m3_ch"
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
  stamp := ⟨[⟨⟨"for"⟩, none, some "TLS-1"⟩, ⟨⟨"part"⟩, none, some "tlsp_m3_ch"⟩]⟩
  expects := [⟨"tlsp_channel", [("area", "m3"), ("check", "tlsp_channel")]⟩]
  cap := 64

/-- RULES.json, row 26. -/
def rule26 : EachRule where
  row :=
    { rule_id := "fold.tls-1.tlsp_m3_23", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 126, input_kind := ["pda.tlsp_m3_23"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.tls_fold_1", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pda.tlsp_m3_23", "pda.tlsp_m3_23"]
  relation := "pda.tlsp_m3_23"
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
  stamp := ⟨[⟨⟨"for"⟩, none, some "TLS-1"⟩, ⟨⟨"part"⟩, none, some "tlsp_m3_23"⟩]⟩
  expects := [
    ⟨"tlsp_uentry", [("area", "m3"), ("check", "tlsp_uentry")]⟩,
    ⟨"tlsp_uentry_len", [("area", "m3"), ("check", "tlsp_uentry_len")]⟩]
  cap := 64

/-- RULES.json, row 27. -/
def rule27 : EachRule where
  row :=
    { rule_id := "fold.tls-1.tlsp_m3_23r", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 127, input_kind := ["pda.tlsp_m3_23r"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.tls_fold_1", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pda.tlsp_m3_23r", "pda.tlsp_m3_23r"]
  relation := "pda.tlsp_m3_23r"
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
  stamp := ⟨[⟨⟨"for"⟩, none, some "TLS-1"⟩, ⟨⟨"part"⟩, none, some "tlsp_m3_23r"⟩]⟩
  expects := [
    ⟨"tlsp_ext", [("area", "m3"), ("check", "tlsp_ext")]⟩,
    ⟨"tlsp_method", [("area", "m3"), ("check", "tlsp_method")]⟩]
  cap := 64

/-- RULES.json, row 28. -/
def rule28 : EachRule where
  row :=
    { rule_id := "fold.tls-1.tlsp_m3_2", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 128, input_kind := ["pda.tlsp_m3_2"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.tls_fold_1", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pda.tlsp_m3_2", "pda.tlsp_m3_2"]
  relation := "pda.tlsp_m3_2"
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
  stamp := ⟨[⟨⟨"for"⟩, none, some "TLS-1"⟩, ⟨⟨"part"⟩, none, some "tlsp_m3_2"⟩]⟩
  expects := [⟨"tlsp_sslfiles", [("area", "m3"), ("check", "tlsp_sslfiles")]⟩]
  cap := 64

/-- RULES.json, row 29. -/
def rule29 : EachRule where
  row :=
    { rule_id := "fold.tls-1.tlsp_m3_3", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 129, input_kind := ["pda.tlsp_m3_3"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.tls_fold_1", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pda.tlsp_m3_3", "pda.tlsp_m3_3"]
  relation := "pda.tlsp_m3_3"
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
  stamp := ⟨[⟨⟨"for"⟩, none, some "TLS-1"⟩, ⟨⟨"part"⟩, none, some "tlsp_m3_3"⟩]⟩
  expects := [
    ⟨"tlsp_ccert", [("area", "m3"), ("check", "tlsp_ccert")]⟩,
    ⟨"tlsp_ccert_nossl", [("area", "m3"), ("check", "tlsp_ccert_nossl")]⟩,
    ⟨"tlsp_cert_nossl", [("area", "m3"), ("check", "tlsp_cert_nossl")]⟩]
  cap := 64

/-- RULES.json, row 30. -/
def rule30 : EachRule where
  row :=
    { rule_id := "fold.tls-1.tlsp_m3_4", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 130, input_kind := ["pda.tlsp_m3_4"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.tls_fold_1", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pda.tlsp_m3_4", "pda.tlsp_m3_4"]
  relation := "pda.tlsp_m3_4"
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
  stamp := ⟨[⟨⟨"for"⟩, none, some "TLS-1"⟩, ⟨⟨"part"⟩, none, some "tlsp_m3_4"⟩]⟩
  expects := [⟨"tlsp_minp", [("area", "m3"), ("check", "tlsp_minp")]⟩]
  cap := 64

/-- RULES.json, row 31. -/
def rule31 : EachRule where
  row :=
    { rule_id := "fold.tls-1.tlsp_m3_4d", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 131, input_kind := ["pda.tlsp_m3_4d"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.tls_fold_1", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pda.tlsp_m3_4d", "pda.tlsp_m3_4d"]
  relation := "pda.tlsp_m3_4d"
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
  stamp := ⟨[⟨⟨"for"⟩, none, some "TLS-1"⟩, ⟨⟨"part"⟩, none, some "tlsp_m3_4d"⟩]⟩
  expects := [⟨"tlsp_floor", [("area", "m3"), ("check", "tlsp_floor")]⟩]
  cap := 64

/-- RULES.json, row 32. -/
def rule32 : EachRule where
  row :=
    { rule_id := "fold.tls-1.tlsp_m3_5", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 132, input_kind := ["pda.tlsp_m3_5"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.tls_fold_1", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pda.tlsp_m3_5", "pda.tlsp_m3_5"]
  relation := "pda.tlsp_m3_5"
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
  stamp := ⟨[⟨⟨"for"⟩, none, some "TLS-1"⟩, ⟨⟨"part"⟩, none, some "tlsp_m3_5"⟩]⟩
  expects := [
    ⟨"tlsp_kmode", [("area", "m3"), ("check", "tlsp_kmode")]⟩,
    ⟨"tlsp_kowner", [("area", "m3"), ("check", "tlsp_kowner")]⟩]
  cap := 64

/-- RULES.json, row 33. -/
def rule33 : EachRule where
  row :=
    { rule_id := "fold.tls-1", profile := "pg-declared", schema_version := 1, phase := .parseBinding, priority := 2,
      source_order := 133, input_kind := ["pda.tls_fold_1"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.obligation", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pda.tls_fold_1", "pda.tls_fold_1"]
  relation := "pda.tls_fold_1"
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
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "TLS-1"⟩]⟩
  expects := [
    ⟨"fold.tls-1.tls_1", [("for", "TLS-1"), ("part", "tls_1")]⟩,
    ⟨"fold.tls-1.tls_1_doc", [("for", "TLS-1"), ("part", "tls_1_doc")]⟩,
    ⟨"fold.tls-1.tlsp_m3_g03", [("for", "TLS-1"), ("part", "tlsp_m3_g03")]⟩,
    ⟨"fold.tls-1.tlsp_m3_ch", [("for", "TLS-1"), ("part", "tlsp_m3_ch")]⟩,
    ⟨"fold.tls-1.tlsp_m3_23", [("for", "TLS-1"), ("part", "tlsp_m3_23")]⟩,
    ⟨"fold.tls-1.tlsp_m3_23r", [("for", "TLS-1"), ("part", "tlsp_m3_23r")]⟩,
    ⟨"fold.tls-1.tlsp_m3_2", [("for", "TLS-1"), ("part", "tlsp_m3_2")]⟩,
    ⟨"fold.tls-1.tlsp_m3_3", [("for", "TLS-1"), ("part", "tlsp_m3_3")]⟩,
    ⟨"fold.tls-1.tlsp_m3_4", [("for", "TLS-1"), ("part", "tlsp_m3_4")]⟩,
    ⟨"fold.tls-1.tlsp_m3_4d", [("for", "TLS-1"), ("part", "tlsp_m3_4d")]⟩,
    ⟨"fold.tls-1.tlsp_m3_5", [("for", "TLS-1"), ("part", "tlsp_m3_5")]⟩]
  cap := 64

/-- RULES.json, row 34. -/
def rule34 : EachRule where
  row :=
    { rule_id := "fold.tls-2.tls_2", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 134, input_kind := ["pda.tls_2"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.tls_fold_2", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pda.tls_2", "pda.tls_2"]
  relation := "pda.tls_2"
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
  stamp := ⟨[⟨⟨"for"⟩, none, some "TLS-2"⟩, ⟨⟨"part"⟩, none, some "tls_2"⟩]⟩
  expects := [⟨"tls2", [("area", "m3"), ("obligation", "TLS-2")]⟩]
  cap := 64

/-- RULES.json, row 35. -/
def rule35 : EachRule where
  row :=
    { rule_id := "fold.tls-2.tls_2_doc", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 135, input_kind := ["pda.tls_2_doc"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.tls_fold_2", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pda.tls_2_doc", "pda.tls_2_doc"]
  relation := "pda.tls_2_doc"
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
  stamp := ⟨[⟨⟨"for"⟩, none, some "TLS-2"⟩, ⟨⟨"part"⟩, none, some "tls_2_doc"⟩]⟩
  expects := [⟨"tls2doc", [("area", "m3"), ("obligation", "TLS-2")]⟩]
  cap := 64

/-- RULES.json, row 36. -/
def rule36 : EachRule where
  row :=
    { rule_id := "fold.tls-2.tlsp_m3_g03", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 136, input_kind := ["pda.tlsp_m3_g03"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.tls_fold_2", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pda.tlsp_m3_g03", "pda.tlsp_m3_g03"]
  relation := "pda.tlsp_m3_g03"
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
  stamp := ⟨[⟨⟨"for"⟩, none, some "TLS-2"⟩, ⟨⟨"part"⟩, none, some "tlsp_m3_g03"⟩]⟩
  expects := [⟨"tlsp_applying", [("area", "m3"), ("check", "tlsp_applying")]⟩]
  cap := 64

/-- RULES.json, row 37. -/
def rule37 : EachRule where
  row :=
    { rule_id := "fold.tls-2.tlsp_m3_ch", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 137, input_kind := ["pda.tlsp_m3_ch"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.tls_fold_2", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pda.tlsp_m3_ch", "pda.tlsp_m3_ch"]
  relation := "pda.tlsp_m3_ch"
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
  stamp := ⟨[⟨⟨"for"⟩, none, some "TLS-2"⟩, ⟨⟨"part"⟩, none, some "tlsp_m3_ch"⟩]⟩
  expects := [⟨"tlsp_channel", [("area", "m3"), ("check", "tlsp_channel")]⟩]
  cap := 64

/-- RULES.json, row 38. -/
def rule38 : EachRule where
  row :=
    { rule_id := "fold.tls-2.tlsp_m3_23", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 138, input_kind := ["pda.tlsp_m3_23"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.tls_fold_2", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pda.tlsp_m3_23", "pda.tlsp_m3_23"]
  relation := "pda.tlsp_m3_23"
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
  stamp := ⟨[⟨⟨"for"⟩, none, some "TLS-2"⟩, ⟨⟨"part"⟩, none, some "tlsp_m3_23"⟩]⟩
  expects := [
    ⟨"tlsp_uentry", [("area", "m3"), ("check", "tlsp_uentry")]⟩,
    ⟨"tlsp_uentry_len", [("area", "m3"), ("check", "tlsp_uentry_len")]⟩]
  cap := 64

/-- RULES.json, row 39. -/
def rule39 : EachRule where
  row :=
    { rule_id := "fold.tls-2.tlsp_m3_23r", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 139, input_kind := ["pda.tlsp_m3_23r"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.tls_fold_2", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pda.tlsp_m3_23r", "pda.tlsp_m3_23r"]
  relation := "pda.tlsp_m3_23r"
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
  stamp := ⟨[⟨⟨"for"⟩, none, some "TLS-2"⟩, ⟨⟨"part"⟩, none, some "tlsp_m3_23r"⟩]⟩
  expects := [
    ⟨"tlsp_ext", [("area", "m3"), ("check", "tlsp_ext")]⟩,
    ⟨"tlsp_method", [("area", "m3"), ("check", "tlsp_method")]⟩]
  cap := 64

/-- RULES.json, row 40. -/
def rule40 : EachRule where
  row :=
    { rule_id := "fold.tls-2.tlsp_m3_2", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 140, input_kind := ["pda.tlsp_m3_2"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.tls_fold_2", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pda.tlsp_m3_2", "pda.tlsp_m3_2"]
  relation := "pda.tlsp_m3_2"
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
  stamp := ⟨[⟨⟨"for"⟩, none, some "TLS-2"⟩, ⟨⟨"part"⟩, none, some "tlsp_m3_2"⟩]⟩
  expects := [⟨"tlsp_sslfiles", [("area", "m3"), ("check", "tlsp_sslfiles")]⟩]
  cap := 64

/-- RULES.json, row 41. -/
def rule41 : EachRule where
  row :=
    { rule_id := "fold.tls-2.tlsp_m3_3", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 141, input_kind := ["pda.tlsp_m3_3"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.tls_fold_2", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pda.tlsp_m3_3", "pda.tlsp_m3_3"]
  relation := "pda.tlsp_m3_3"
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
  stamp := ⟨[⟨⟨"for"⟩, none, some "TLS-2"⟩, ⟨⟨"part"⟩, none, some "tlsp_m3_3"⟩]⟩
  expects := [
    ⟨"tlsp_ccert", [("area", "m3"), ("check", "tlsp_ccert")]⟩,
    ⟨"tlsp_ccert_nossl", [("area", "m3"), ("check", "tlsp_ccert_nossl")]⟩,
    ⟨"tlsp_cert_nossl", [("area", "m3"), ("check", "tlsp_cert_nossl")]⟩]
  cap := 64

/-- RULES.json, row 42. -/
def rule42 : EachRule where
  row :=
    { rule_id := "fold.tls-2.tlsp_m3_4", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 142, input_kind := ["pda.tlsp_m3_4"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.tls_fold_2", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pda.tlsp_m3_4", "pda.tlsp_m3_4"]
  relation := "pda.tlsp_m3_4"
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
  stamp := ⟨[⟨⟨"for"⟩, none, some "TLS-2"⟩, ⟨⟨"part"⟩, none, some "tlsp_m3_4"⟩]⟩
  expects := [⟨"tlsp_minp", [("area", "m3"), ("check", "tlsp_minp")]⟩]
  cap := 64

/-- RULES.json, row 43. -/
def rule43 : EachRule where
  row :=
    { rule_id := "fold.tls-2.tlsp_m3_4d", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 143, input_kind := ["pda.tlsp_m3_4d"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.tls_fold_2", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pda.tlsp_m3_4d", "pda.tlsp_m3_4d"]
  relation := "pda.tlsp_m3_4d"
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
  stamp := ⟨[⟨⟨"for"⟩, none, some "TLS-2"⟩, ⟨⟨"part"⟩, none, some "tlsp_m3_4d"⟩]⟩
  expects := [⟨"tlsp_floor", [("area", "m3"), ("check", "tlsp_floor")]⟩]
  cap := 64

/-- RULES.json, row 44. -/
def rule44 : EachRule where
  row :=
    { rule_id := "fold.tls-2.tlsp_m3_5", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 144, input_kind := ["pda.tlsp_m3_5"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.tls_fold_2", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pda.tlsp_m3_5", "pda.tlsp_m3_5"]
  relation := "pda.tlsp_m3_5"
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
  stamp := ⟨[⟨⟨"for"⟩, none, some "TLS-2"⟩, ⟨⟨"part"⟩, none, some "tlsp_m3_5"⟩]⟩
  expects := [
    ⟨"tlsp_kmode", [("area", "m3"), ("check", "tlsp_kmode")]⟩,
    ⟨"tlsp_kowner", [("area", "m3"), ("check", "tlsp_kowner")]⟩]
  cap := 64

/-- RULES.json, row 45. -/
def rule45 : EachRule where
  row :=
    { rule_id := "fold.tls-2", profile := "pg-declared", schema_version := 1, phase := .parseBinding, priority := 2,
      source_order := 145, input_kind := ["pda.tls_fold_2"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.obligation", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pda.tls_fold_2", "pda.tls_fold_2"]
  relation := "pda.tls_fold_2"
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
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "TLS-2"⟩]⟩
  expects := [
    ⟨"fold.tls-2.tls_2", [("for", "TLS-2"), ("part", "tls_2")]⟩,
    ⟨"fold.tls-2.tls_2_doc", [("for", "TLS-2"), ("part", "tls_2_doc")]⟩,
    ⟨"fold.tls-2.tlsp_m3_g03", [("for", "TLS-2"), ("part", "tlsp_m3_g03")]⟩,
    ⟨"fold.tls-2.tlsp_m3_ch", [("for", "TLS-2"), ("part", "tlsp_m3_ch")]⟩,
    ⟨"fold.tls-2.tlsp_m3_23", [("for", "TLS-2"), ("part", "tlsp_m3_23")]⟩,
    ⟨"fold.tls-2.tlsp_m3_23r", [("for", "TLS-2"), ("part", "tlsp_m3_23r")]⟩,
    ⟨"fold.tls-2.tlsp_m3_2", [("for", "TLS-2"), ("part", "tlsp_m3_2")]⟩,
    ⟨"fold.tls-2.tlsp_m3_3", [("for", "TLS-2"), ("part", "tlsp_m3_3")]⟩,
    ⟨"fold.tls-2.tlsp_m3_4", [("for", "TLS-2"), ("part", "tlsp_m3_4")]⟩,
    ⟨"fold.tls-2.tlsp_m3_4d", [("for", "TLS-2"), ("part", "tlsp_m3_4d")]⟩,
    ⟨"fold.tls-2.tlsp_m3_5", [("for", "TLS-2"), ("part", "tlsp_m3_5")]⟩]
  cap := 64

/-- RULES.json, row 46. -/
def rule46 : EachRule where
  row :=
    { rule_id := "fold.tls-3.tls_3", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 146, input_kind := ["pda.tls_3"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.tls_fold_3", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pda.tls_3", "pda.tls_3"]
  relation := "pda.tls_3"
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
  stamp := ⟨[⟨⟨"for"⟩, none, some "TLS-3"⟩, ⟨⟨"part"⟩, none, some "tls_3"⟩]⟩
  expects := [⟨"tls3", [("area", "m3"), ("obligation", "TLS-3")]⟩]
  cap := 64

/-- RULES.json, row 47. -/
def rule47 : EachRule where
  row :=
    { rule_id := "fold.tls-3.tls_3_doc", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 147, input_kind := ["pda.tls_3_doc"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.tls_fold_3", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pda.tls_3_doc", "pda.tls_3_doc"]
  relation := "pda.tls_3_doc"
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
  stamp := ⟨[⟨⟨"for"⟩, none, some "TLS-3"⟩, ⟨⟨"part"⟩, none, some "tls_3_doc"⟩]⟩
  expects := [⟨"tls3doc", [("area", "m3"), ("obligation", "TLS-3")]⟩]
  cap := 64

/-- RULES.json, row 48. -/
def rule48 : EachRule where
  row :=
    { rule_id := "fold.tls-3.tlsp_m3_g03", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 148, input_kind := ["pda.tlsp_m3_g03"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.tls_fold_3", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pda.tlsp_m3_g03", "pda.tlsp_m3_g03"]
  relation := "pda.tlsp_m3_g03"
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
  stamp := ⟨[⟨⟨"for"⟩, none, some "TLS-3"⟩, ⟨⟨"part"⟩, none, some "tlsp_m3_g03"⟩]⟩
  expects := [⟨"tlsp_applying", [("area", "m3"), ("check", "tlsp_applying")]⟩]
  cap := 64

/-- RULES.json, row 49. -/
def rule49 : EachRule where
  row :=
    { rule_id := "fold.tls-3.tlsp_m3_ch", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 149, input_kind := ["pda.tlsp_m3_ch"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.tls_fold_3", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pda.tlsp_m3_ch", "pda.tlsp_m3_ch"]
  relation := "pda.tlsp_m3_ch"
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
  stamp := ⟨[⟨⟨"for"⟩, none, some "TLS-3"⟩, ⟨⟨"part"⟩, none, some "tlsp_m3_ch"⟩]⟩
  expects := [⟨"tlsp_channel", [("area", "m3"), ("check", "tlsp_channel")]⟩]
  cap := 64

/-- RULES.json, row 50. -/
def rule50 : EachRule where
  row :=
    { rule_id := "fold.tls-3.tlsp_m3_23", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 150, input_kind := ["pda.tlsp_m3_23"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.tls_fold_3", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pda.tlsp_m3_23", "pda.tlsp_m3_23"]
  relation := "pda.tlsp_m3_23"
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
  stamp := ⟨[⟨⟨"for"⟩, none, some "TLS-3"⟩, ⟨⟨"part"⟩, none, some "tlsp_m3_23"⟩]⟩
  expects := [
    ⟨"tlsp_uentry", [("area", "m3"), ("check", "tlsp_uentry")]⟩,
    ⟨"tlsp_uentry_len", [("area", "m3"), ("check", "tlsp_uentry_len")]⟩]
  cap := 64

/-- RULES.json, row 51. -/
def rule51 : EachRule where
  row :=
    { rule_id := "fold.tls-3.tlsp_m3_23r", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 151, input_kind := ["pda.tlsp_m3_23r"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.tls_fold_3", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pda.tlsp_m3_23r", "pda.tlsp_m3_23r"]
  relation := "pda.tlsp_m3_23r"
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
  stamp := ⟨[⟨⟨"for"⟩, none, some "TLS-3"⟩, ⟨⟨"part"⟩, none, some "tlsp_m3_23r"⟩]⟩
  expects := [
    ⟨"tlsp_ext", [("area", "m3"), ("check", "tlsp_ext")]⟩,
    ⟨"tlsp_method", [("area", "m3"), ("check", "tlsp_method")]⟩]
  cap := 64

/-- RULES.json, row 52. -/
def rule52 : EachRule where
  row :=
    { rule_id := "fold.tls-3.tlsp_m3_2", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 152, input_kind := ["pda.tlsp_m3_2"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.tls_fold_3", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pda.tlsp_m3_2", "pda.tlsp_m3_2"]
  relation := "pda.tlsp_m3_2"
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
  stamp := ⟨[⟨⟨"for"⟩, none, some "TLS-3"⟩, ⟨⟨"part"⟩, none, some "tlsp_m3_2"⟩]⟩
  expects := [⟨"tlsp_sslfiles", [("area", "m3"), ("check", "tlsp_sslfiles")]⟩]
  cap := 64

/-- RULES.json, row 53. -/
def rule53 : EachRule where
  row :=
    { rule_id := "fold.tls-3.tlsp_m3_3", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 153, input_kind := ["pda.tlsp_m3_3"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.tls_fold_3", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pda.tlsp_m3_3", "pda.tlsp_m3_3"]
  relation := "pda.tlsp_m3_3"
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
  stamp := ⟨[⟨⟨"for"⟩, none, some "TLS-3"⟩, ⟨⟨"part"⟩, none, some "tlsp_m3_3"⟩]⟩
  expects := [
    ⟨"tlsp_ccert", [("area", "m3"), ("check", "tlsp_ccert")]⟩,
    ⟨"tlsp_ccert_nossl", [("area", "m3"), ("check", "tlsp_ccert_nossl")]⟩,
    ⟨"tlsp_cert_nossl", [("area", "m3"), ("check", "tlsp_cert_nossl")]⟩]
  cap := 64

/-- RULES.json, row 54. -/
def rule54 : EachRule where
  row :=
    { rule_id := "fold.tls-3.tlsp_m3_4", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 154, input_kind := ["pda.tlsp_m3_4"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.tls_fold_3", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pda.tlsp_m3_4", "pda.tlsp_m3_4"]
  relation := "pda.tlsp_m3_4"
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
  stamp := ⟨[⟨⟨"for"⟩, none, some "TLS-3"⟩, ⟨⟨"part"⟩, none, some "tlsp_m3_4"⟩]⟩
  expects := [⟨"tlsp_minp", [("area", "m3"), ("check", "tlsp_minp")]⟩]
  cap := 64

/-- RULES.json, row 55. -/
def rule55 : EachRule where
  row :=
    { rule_id := "fold.tls-3.tlsp_m3_4d", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 155, input_kind := ["pda.tlsp_m3_4d"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.tls_fold_3", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pda.tlsp_m3_4d", "pda.tlsp_m3_4d"]
  relation := "pda.tlsp_m3_4d"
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
  stamp := ⟨[⟨⟨"for"⟩, none, some "TLS-3"⟩, ⟨⟨"part"⟩, none, some "tlsp_m3_4d"⟩]⟩
  expects := [⟨"tlsp_floor", [("area", "m3"), ("check", "tlsp_floor")]⟩]
  cap := 64

/-- RULES.json, row 56. -/
def rule56 : EachRule where
  row :=
    { rule_id := "fold.tls-3.tlsp_m3_5", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 156, input_kind := ["pda.tlsp_m3_5"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.tls_fold_3", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pda.tlsp_m3_5", "pda.tlsp_m3_5"]
  relation := "pda.tlsp_m3_5"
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
  stamp := ⟨[⟨⟨"for"⟩, none, some "TLS-3"⟩, ⟨⟨"part"⟩, none, some "tlsp_m3_5"⟩]⟩
  expects := [
    ⟨"tlsp_kmode", [("area", "m3"), ("check", "tlsp_kmode")]⟩,
    ⟨"tlsp_kowner", [("area", "m3"), ("check", "tlsp_kowner")]⟩]
  cap := 64

/-- RULES.json, row 57. -/
def rule57 : EachRule where
  row :=
    { rule_id := "fold.tls-3", profile := "pg-declared", schema_version := 1, phase := .parseBinding, priority := 2,
      source_order := 157, input_kind := ["pda.tls_fold_3"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.obligation", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pda.tls_fold_3", "pda.tls_fold_3"]
  relation := "pda.tls_fold_3"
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
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "TLS-3"⟩]⟩
  expects := [
    ⟨"fold.tls-3.tls_3", [("for", "TLS-3"), ("part", "tls_3")]⟩,
    ⟨"fold.tls-3.tls_3_doc", [("for", "TLS-3"), ("part", "tls_3_doc")]⟩,
    ⟨"fold.tls-3.tlsp_m3_g03", [("for", "TLS-3"), ("part", "tlsp_m3_g03")]⟩,
    ⟨"fold.tls-3.tlsp_m3_ch", [("for", "TLS-3"), ("part", "tlsp_m3_ch")]⟩,
    ⟨"fold.tls-3.tlsp_m3_23", [("for", "TLS-3"), ("part", "tlsp_m3_23")]⟩,
    ⟨"fold.tls-3.tlsp_m3_23r", [("for", "TLS-3"), ("part", "tlsp_m3_23r")]⟩,
    ⟨"fold.tls-3.tlsp_m3_2", [("for", "TLS-3"), ("part", "tlsp_m3_2")]⟩,
    ⟨"fold.tls-3.tlsp_m3_3", [("for", "TLS-3"), ("part", "tlsp_m3_3")]⟩,
    ⟨"fold.tls-3.tlsp_m3_4", [("for", "TLS-3"), ("part", "tlsp_m3_4")]⟩,
    ⟨"fold.tls-3.tlsp_m3_4d", [("for", "TLS-3"), ("part", "tlsp_m3_4d")]⟩,
    ⟨"fold.tls-3.tlsp_m3_5", [("for", "TLS-3"), ("part", "tlsp_m3_5")]⟩]
  cap := 64

/-- RULES.json, row 58. -/
def rule58 : EachRule where
  row :=
    { rule_id := "fold.tls-4.tls_4", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 158, input_kind := ["pda.tls_4"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.tls_fold_4", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pda.tls_4", "pda.tls_4"]
  relation := "pda.tls_4"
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
  stamp := ⟨[⟨⟨"for"⟩, none, some "TLS-4"⟩, ⟨⟨"part"⟩, none, some "tls_4"⟩]⟩
  expects := [⟨"tls4", [("area", "m3"), ("obligation", "TLS-4")]⟩]
  cap := 64

/-- RULES.json, row 59. -/
def rule59 : EachRule where
  row :=
    { rule_id := "fold.tls-4.tlsp_m3_g03", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 159, input_kind := ["pda.tlsp_m3_g03"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.tls_fold_4", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pda.tlsp_m3_g03", "pda.tlsp_m3_g03"]
  relation := "pda.tlsp_m3_g03"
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
  stamp := ⟨[⟨⟨"for"⟩, none, some "TLS-4"⟩, ⟨⟨"part"⟩, none, some "tlsp_m3_g03"⟩]⟩
  expects := [⟨"tlsp_applying", [("area", "m3"), ("check", "tlsp_applying")]⟩]
  cap := 64

/-- RULES.json, row 60. -/
def rule60 : EachRule where
  row :=
    { rule_id := "fold.tls-4.tlsp_m3_ch", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 160, input_kind := ["pda.tlsp_m3_ch"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.tls_fold_4", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pda.tlsp_m3_ch", "pda.tlsp_m3_ch"]
  relation := "pda.tlsp_m3_ch"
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
  stamp := ⟨[⟨⟨"for"⟩, none, some "TLS-4"⟩, ⟨⟨"part"⟩, none, some "tlsp_m3_ch"⟩]⟩
  expects := [⟨"tlsp_channel", [("area", "m3"), ("check", "tlsp_channel")]⟩]
  cap := 64

/-- RULES.json, row 61. -/
def rule61 : EachRule where
  row :=
    { rule_id := "fold.tls-4.tlsp_m3_23", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 161, input_kind := ["pda.tlsp_m3_23"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.tls_fold_4", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pda.tlsp_m3_23", "pda.tlsp_m3_23"]
  relation := "pda.tlsp_m3_23"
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
  stamp := ⟨[⟨⟨"for"⟩, none, some "TLS-4"⟩, ⟨⟨"part"⟩, none, some "tlsp_m3_23"⟩]⟩
  expects := [
    ⟨"tlsp_uentry", [("area", "m3"), ("check", "tlsp_uentry")]⟩,
    ⟨"tlsp_uentry_len", [("area", "m3"), ("check", "tlsp_uentry_len")]⟩]
  cap := 64

/-- RULES.json, row 62. -/
def rule62 : EachRule where
  row :=
    { rule_id := "fold.tls-4.tlsp_m3_23r", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 162, input_kind := ["pda.tlsp_m3_23r"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.tls_fold_4", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pda.tlsp_m3_23r", "pda.tlsp_m3_23r"]
  relation := "pda.tlsp_m3_23r"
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
  stamp := ⟨[⟨⟨"for"⟩, none, some "TLS-4"⟩, ⟨⟨"part"⟩, none, some "tlsp_m3_23r"⟩]⟩
  expects := [
    ⟨"tlsp_ext", [("area", "m3"), ("check", "tlsp_ext")]⟩,
    ⟨"tlsp_method", [("area", "m3"), ("check", "tlsp_method")]⟩]
  cap := 64

/-- RULES.json, row 63. -/
def rule63 : EachRule where
  row :=
    { rule_id := "fold.tls-4.tlsp_m3_2", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 163, input_kind := ["pda.tlsp_m3_2"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.tls_fold_4", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pda.tlsp_m3_2", "pda.tlsp_m3_2"]
  relation := "pda.tlsp_m3_2"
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
  stamp := ⟨[⟨⟨"for"⟩, none, some "TLS-4"⟩, ⟨⟨"part"⟩, none, some "tlsp_m3_2"⟩]⟩
  expects := [⟨"tlsp_sslfiles", [("area", "m3"), ("check", "tlsp_sslfiles")]⟩]
  cap := 64

/-- RULES.json, row 64. -/
def rule64 : EachRule where
  row :=
    { rule_id := "fold.tls-4.tlsp_m3_3", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 164, input_kind := ["pda.tlsp_m3_3"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.tls_fold_4", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pda.tlsp_m3_3", "pda.tlsp_m3_3"]
  relation := "pda.tlsp_m3_3"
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
  stamp := ⟨[⟨⟨"for"⟩, none, some "TLS-4"⟩, ⟨⟨"part"⟩, none, some "tlsp_m3_3"⟩]⟩
  expects := [
    ⟨"tlsp_ccert", [("area", "m3"), ("check", "tlsp_ccert")]⟩,
    ⟨"tlsp_ccert_nossl", [("area", "m3"), ("check", "tlsp_ccert_nossl")]⟩,
    ⟨"tlsp_cert_nossl", [("area", "m3"), ("check", "tlsp_cert_nossl")]⟩]
  cap := 64

/-- RULES.json, row 65. -/
def rule65 : EachRule where
  row :=
    { rule_id := "fold.tls-4.tlsp_m3_4", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 165, input_kind := ["pda.tlsp_m3_4"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.tls_fold_4", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pda.tlsp_m3_4", "pda.tlsp_m3_4"]
  relation := "pda.tlsp_m3_4"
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
  stamp := ⟨[⟨⟨"for"⟩, none, some "TLS-4"⟩, ⟨⟨"part"⟩, none, some "tlsp_m3_4"⟩]⟩
  expects := [⟨"tlsp_minp", [("area", "m3"), ("check", "tlsp_minp")]⟩]
  cap := 64

/-- RULES.json, row 66. -/
def rule66 : EachRule where
  row :=
    { rule_id := "fold.tls-4.tlsp_m3_4d", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 166, input_kind := ["pda.tlsp_m3_4d"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.tls_fold_4", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pda.tlsp_m3_4d", "pda.tlsp_m3_4d"]
  relation := "pda.tlsp_m3_4d"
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
  stamp := ⟨[⟨⟨"for"⟩, none, some "TLS-4"⟩, ⟨⟨"part"⟩, none, some "tlsp_m3_4d"⟩]⟩
  expects := [⟨"tlsp_floor", [("area", "m3"), ("check", "tlsp_floor")]⟩]
  cap := 64

/-- RULES.json, row 67. -/
def rule67 : EachRule where
  row :=
    { rule_id := "fold.tls-4.tlsp_m3_5", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 167, input_kind := ["pda.tlsp_m3_5"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.tls_fold_4", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pda.tlsp_m3_5", "pda.tlsp_m3_5"]
  relation := "pda.tlsp_m3_5"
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
  stamp := ⟨[⟨⟨"for"⟩, none, some "TLS-4"⟩, ⟨⟨"part"⟩, none, some "tlsp_m3_5"⟩]⟩
  expects := [
    ⟨"tlsp_kmode", [("area", "m3"), ("check", "tlsp_kmode")]⟩,
    ⟨"tlsp_kowner", [("area", "m3"), ("check", "tlsp_kowner")]⟩]
  cap := 64

/-- RULES.json, row 68. -/
def rule68 : EachRule where
  row :=
    { rule_id := "fold.tls-4", profile := "pg-declared", schema_version := 1, phase := .parseBinding, priority := 2,
      source_order := 168, input_kind := ["pda.tls_fold_4"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.obligation", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pda.tls_fold_4", "pda.tls_fold_4"]
  relation := "pda.tls_fold_4"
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
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "TLS-4"⟩]⟩
  expects := [
    ⟨"fold.tls-4.tls_4", [("for", "TLS-4"), ("part", "tls_4")]⟩,
    ⟨"fold.tls-4.tlsp_m3_g03", [("for", "TLS-4"), ("part", "tlsp_m3_g03")]⟩,
    ⟨"fold.tls-4.tlsp_m3_ch", [("for", "TLS-4"), ("part", "tlsp_m3_ch")]⟩,
    ⟨"fold.tls-4.tlsp_m3_23", [("for", "TLS-4"), ("part", "tlsp_m3_23")]⟩,
    ⟨"fold.tls-4.tlsp_m3_23r", [("for", "TLS-4"), ("part", "tlsp_m3_23r")]⟩,
    ⟨"fold.tls-4.tlsp_m3_2", [("for", "TLS-4"), ("part", "tlsp_m3_2")]⟩,
    ⟨"fold.tls-4.tlsp_m3_3", [("for", "TLS-4"), ("part", "tlsp_m3_3")]⟩,
    ⟨"fold.tls-4.tlsp_m3_4", [("for", "TLS-4"), ("part", "tlsp_m3_4")]⟩,
    ⟨"fold.tls-4.tlsp_m3_4d", [("for", "TLS-4"), ("part", "tlsp_m3_4d")]⟩,
    ⟨"fold.tls-4.tlsp_m3_5", [("for", "TLS-4"), ("part", "tlsp_m3_5")]⟩]
  cap := 64

/-- RULES.json, row 69. -/
def rule69 : EachRule where
  row :=
    { rule_id := "fold.tls-5.tls_5", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 169, input_kind := ["pda.tls_5"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.tls_fold_5", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pda.tls_5", "pda.tls_5"]
  relation := "pda.tls_5"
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
  stamp := ⟨[⟨⟨"for"⟩, none, some "TLS-5"⟩, ⟨⟨"part"⟩, none, some "tls_5"⟩]⟩
  expects := [⟨"tls5", [("area", "m3"), ("obligation", "TLS-5")]⟩]
  cap := 64

/-- RULES.json, row 70. -/
def rule70 : EachRule where
  row :=
    { rule_id := "fold.tls-5.tlsp_m3_g03", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 170, input_kind := ["pda.tlsp_m3_g03"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.tls_fold_5", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pda.tlsp_m3_g03", "pda.tlsp_m3_g03"]
  relation := "pda.tlsp_m3_g03"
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
  stamp := ⟨[⟨⟨"for"⟩, none, some "TLS-5"⟩, ⟨⟨"part"⟩, none, some "tlsp_m3_g03"⟩]⟩
  expects := [⟨"tlsp_applying", [("area", "m3"), ("check", "tlsp_applying")]⟩]
  cap := 64

/-- RULES.json, row 71. -/
def rule71 : EachRule where
  row :=
    { rule_id := "fold.tls-5.tlsp_m3_ch", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 171, input_kind := ["pda.tlsp_m3_ch"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.tls_fold_5", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pda.tlsp_m3_ch", "pda.tlsp_m3_ch"]
  relation := "pda.tlsp_m3_ch"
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
  stamp := ⟨[⟨⟨"for"⟩, none, some "TLS-5"⟩, ⟨⟨"part"⟩, none, some "tlsp_m3_ch"⟩]⟩
  expects := [⟨"tlsp_channel", [("area", "m3"), ("check", "tlsp_channel")]⟩]
  cap := 64

/-- RULES.json, row 72. -/
def rule72 : EachRule where
  row :=
    { rule_id := "fold.tls-5.tlsp_m3_23", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 172, input_kind := ["pda.tlsp_m3_23"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.tls_fold_5", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pda.tlsp_m3_23", "pda.tlsp_m3_23"]
  relation := "pda.tlsp_m3_23"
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
  stamp := ⟨[⟨⟨"for"⟩, none, some "TLS-5"⟩, ⟨⟨"part"⟩, none, some "tlsp_m3_23"⟩]⟩
  expects := [
    ⟨"tlsp_uentry", [("area", "m3"), ("check", "tlsp_uentry")]⟩,
    ⟨"tlsp_uentry_len", [("area", "m3"), ("check", "tlsp_uentry_len")]⟩]
  cap := 64

/-- RULES.json, row 73. -/
def rule73 : EachRule where
  row :=
    { rule_id := "fold.tls-5.tlsp_m3_23r", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 173, input_kind := ["pda.tlsp_m3_23r"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.tls_fold_5", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pda.tlsp_m3_23r", "pda.tlsp_m3_23r"]
  relation := "pda.tlsp_m3_23r"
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
  stamp := ⟨[⟨⟨"for"⟩, none, some "TLS-5"⟩, ⟨⟨"part"⟩, none, some "tlsp_m3_23r"⟩]⟩
  expects := [
    ⟨"tlsp_ext", [("area", "m3"), ("check", "tlsp_ext")]⟩,
    ⟨"tlsp_method", [("area", "m3"), ("check", "tlsp_method")]⟩]
  cap := 64

/-- RULES.json, row 74. -/
def rule74 : EachRule where
  row :=
    { rule_id := "fold.tls-5.tlsp_m3_2", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 174, input_kind := ["pda.tlsp_m3_2"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.tls_fold_5", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pda.tlsp_m3_2", "pda.tlsp_m3_2"]
  relation := "pda.tlsp_m3_2"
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
  stamp := ⟨[⟨⟨"for"⟩, none, some "TLS-5"⟩, ⟨⟨"part"⟩, none, some "tlsp_m3_2"⟩]⟩
  expects := [⟨"tlsp_sslfiles", [("area", "m3"), ("check", "tlsp_sslfiles")]⟩]
  cap := 64

/-- RULES.json, row 75. -/
def rule75 : EachRule where
  row :=
    { rule_id := "fold.tls-5.tlsp_m3_3", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 175, input_kind := ["pda.tlsp_m3_3"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.tls_fold_5", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pda.tlsp_m3_3", "pda.tlsp_m3_3"]
  relation := "pda.tlsp_m3_3"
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
  stamp := ⟨[⟨⟨"for"⟩, none, some "TLS-5"⟩, ⟨⟨"part"⟩, none, some "tlsp_m3_3"⟩]⟩
  expects := [
    ⟨"tlsp_ccert", [("area", "m3"), ("check", "tlsp_ccert")]⟩,
    ⟨"tlsp_ccert_nossl", [("area", "m3"), ("check", "tlsp_ccert_nossl")]⟩,
    ⟨"tlsp_cert_nossl", [("area", "m3"), ("check", "tlsp_cert_nossl")]⟩]
  cap := 64

/-- RULES.json, row 76. -/
def rule76 : EachRule where
  row :=
    { rule_id := "fold.tls-5.tlsp_m3_4", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 176, input_kind := ["pda.tlsp_m3_4"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.tls_fold_5", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pda.tlsp_m3_4", "pda.tlsp_m3_4"]
  relation := "pda.tlsp_m3_4"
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
  stamp := ⟨[⟨⟨"for"⟩, none, some "TLS-5"⟩, ⟨⟨"part"⟩, none, some "tlsp_m3_4"⟩]⟩
  expects := [⟨"tlsp_minp", [("area", "m3"), ("check", "tlsp_minp")]⟩]
  cap := 64

/-- RULES.json, row 77. -/
def rule77 : EachRule where
  row :=
    { rule_id := "fold.tls-5.tlsp_m3_4d", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 177, input_kind := ["pda.tlsp_m3_4d"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.tls_fold_5", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pda.tlsp_m3_4d", "pda.tlsp_m3_4d"]
  relation := "pda.tlsp_m3_4d"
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
  stamp := ⟨[⟨⟨"for"⟩, none, some "TLS-5"⟩, ⟨⟨"part"⟩, none, some "tlsp_m3_4d"⟩]⟩
  expects := [⟨"tlsp_floor", [("area", "m3"), ("check", "tlsp_floor")]⟩]
  cap := 64

/-- RULES.json, row 78. -/
def rule78 : EachRule where
  row :=
    { rule_id := "fold.tls-5.tlsp_m3_5", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 178, input_kind := ["pda.tlsp_m3_5"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.tls_fold_5", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pda.tlsp_m3_5", "pda.tlsp_m3_5"]
  relation := "pda.tlsp_m3_5"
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
  stamp := ⟨[⟨⟨"for"⟩, none, some "TLS-5"⟩, ⟨⟨"part"⟩, none, some "tlsp_m3_5"⟩]⟩
  expects := [
    ⟨"tlsp_kmode", [("area", "m3"), ("check", "tlsp_kmode")]⟩,
    ⟨"tlsp_kowner", [("area", "m3"), ("check", "tlsp_kowner")]⟩]
  cap := 64

/-- RULES.json, row 79. -/
def rule79 : EachRule where
  row :=
    { rule_id := "fold.tls-5", profile := "pg-declared", schema_version := 1, phase := .parseBinding, priority := 2,
      source_order := 179, input_kind := ["pda.tls_fold_5"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.obligation", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pda.tls_fold_5", "pda.tls_fold_5"]
  relation := "pda.tls_fold_5"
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
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "TLS-5"⟩]⟩
  expects := [
    ⟨"fold.tls-5.tls_5", [("for", "TLS-5"), ("part", "tls_5")]⟩,
    ⟨"fold.tls-5.tlsp_m3_g03", [("for", "TLS-5"), ("part", "tlsp_m3_g03")]⟩,
    ⟨"fold.tls-5.tlsp_m3_ch", [("for", "TLS-5"), ("part", "tlsp_m3_ch")]⟩,
    ⟨"fold.tls-5.tlsp_m3_23", [("for", "TLS-5"), ("part", "tlsp_m3_23")]⟩,
    ⟨"fold.tls-5.tlsp_m3_23r", [("for", "TLS-5"), ("part", "tlsp_m3_23r")]⟩,
    ⟨"fold.tls-5.tlsp_m3_2", [("for", "TLS-5"), ("part", "tlsp_m3_2")]⟩,
    ⟨"fold.tls-5.tlsp_m3_3", [("for", "TLS-5"), ("part", "tlsp_m3_3")]⟩,
    ⟨"fold.tls-5.tlsp_m3_4", [("for", "TLS-5"), ("part", "tlsp_m3_4")]⟩,
    ⟨"fold.tls-5.tlsp_m3_4d", [("for", "TLS-5"), ("part", "tlsp_m3_4d")]⟩,
    ⟨"fold.tls-5.tlsp_m3_5", [("for", "TLS-5"), ("part", "tlsp_m3_5")]⟩]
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
    rule79]

/-- KINDS.maker.json's kinds. -/
def makerKinds : List KindDecl :=
  [
    ⟨"pd.tls_decl", [⟨"section", .string, false, some ["declaration"], .identity, none, none⟩, ⟨"major", .integer, true, none, .value, none, none⟩, ⟨"floor", .string, true, some ["TLSv1", "TLSv1.1", "TLSv1.2", "TLSv1.3", "unset", "other"], .value, none, none⟩, ⟨"key_mode", .string, true, some ["0600", "0640", "0644", "0400", "0660", "0777", "unset", "other"], .value, none, none⟩, ⟨"key_owner", .string, true, some ["postgres", "root", "other", "unset", "outside"], .value, none, none⟩, ⟨"channels_declared", .string, false, some ["declared", "none_declared", "not_of_type", "row_no_name", "item_over_length", "name_twice"], .value, none, none⟩, ⟨"sens_declared", .string, false, some ["declared", "none_declared", "not_of_type", "item_over_length"], .value, none, none⟩, ⟨"cert_declared", .string, false, some ["declared", "none_declared", "not_of_type", "item_over_length"], .value, none, none⟩, ⟨"major_form", .string, false, some ["integer", "not_integer", "absent"], .value, none, none⟩], none⟩,
    ⟨"pd.tls_server", [⟨"section", .string, false, some ["server"], .identity, none, none⟩, ⟨"ssl", .string, true, some ["on", "off", "unset", "other"], .value, none, none⟩, ⟨"ca_file", .string, true, some ["named", "empty", "none_word", "unset"], .value, none, none⟩, ⟨"min_protocol", .string, true, some ["TLSv1", "TLSv1.1", "TLSv1.2", "TLSv1.3", "unset", "other"], .value, none, none⟩, ⟨"settings_read", .string, false, some ["complete", "unread", "not_handed"], .value, none, none⟩, ⟨"records_read", .string, false, some ["complete", "unread"], .value, none, none⟩, ⟨"ssl_in_effect", .string, true, some ["agree", "differ", "not_sent"], .value, none, none⟩, ⟨"ca_in_effect", .string, true, some ["agree", "differ", "not_sent"], .value, none, none⟩, ⟨"minp_in_effect", .string, true, some ["agree", "differ", "not_sent"], .value, none, none⟩], none⟩,
    ⟨"pd.tls_setting", [⟨"row", .integer, false, none, .identity, none, none⟩, ⟨"name", .string, true, some ["ssl", "ssl_cert_file", "ssl_key_file", "ssl_ca_file", "ssl_min_protocol_version"], .value, none, none⟩, ⟨"source", .string, true, some ["configuration_file", "command_line", "default", "other"], .value, none, none⟩, ⟨"sourcefile", .string, true, some ["postgresql.conf", "postgresql.auto.conf", "none", "other"], .value, none, none⟩], none⟩,
    ⟨"pd.tls_channel", [⟨"channel", .string, false, none, .identity, none, none⟩, ⟨"sslmode", .string, true, some ["disable", "allow", "prefer", "require", "verify-ca", "verify-full", "unset", "other"], .value, none, none⟩, ⟨"root", .string, true, some ["none", "file", "system", "unset"], .value, none, none⟩, ⟨"gssencmode", .string, true, some ["disable", "prefer", "require", "unset", "other"], .value, none, none⟩, ⟨"gss_available", .string, false, some ["true", "false", "unset", "other"], .value, none, none⟩, ⟨"channels_declared", .string, false, some ["declared", "none_declared", "not_of_type", "row_no_name", "item_over_length", "name_twice"], .value, none, none⟩, ⟨"bindings_declared", .string, false, some ["declared", "absent", "not_of_type", "capped"], .value, none, none⟩], none⟩,
    ⟨"pd.tls_ca_binding", [⟨"index", .integer, false, none, .identity, none, none⟩, ⟨"channel", .string, true, none, .value, none, none⟩, ⟨"ca", .string, true, none, .value, none, none⟩, ⟨"server", .string, true, none, .value, none, none⟩], none⟩,
    ⟨"pd.tls_ca_single", [⟨"channel", .string, false, none, .identity, none, none⟩, ⟨"reading", .string, false, some ["single", "near"], .value, none, none⟩], none⟩,
    ⟨"pd.tls_hba_record", [⟨"record", .string, false, none, .identity, none, none⟩, ⟨"type", .string, true, some ["local", "host", "hostssl", "hostnossl", "hostgssenc", "hostnogssenc"], .value, none, none⟩, ⟨"method", .string, true, some ["scram-sha-256", "md5", "password", "trust", "cert", "reject", "other"], .value, none, none⟩, ⟨"clientcert", .string, true, some ["none", "verify-ca", "verify-full", "unset", "other"], .value, none, none⟩], none⟩,
    ⟨"pd.tls_record_role", [⟨"record", .string, false, none, .identity, none, none⟩, ⟨"index", .integer, false, none, .identity, none, none⟩, ⟨"role", .string, true, none, .value, none, none⟩, ⟨"group", .boolean, true, none, .value, none, none⟩], none⟩,
    ⟨"pd.tls_case_sens", [⟨"record", .string, false, none, .identity, none, none⟩, ⟨"role", .string, false, none, .identity, none, none⟩, ⟨"records_read", .string, false, some ["complete", "unread"], .value, none, none⟩, ⟨"settings_read", .string, false, some ["complete", "unread", "not_handed"], .value, none, none⟩], none⟩,
    ⟨"pd.tls_case_cert", [⟨"record", .string, false, none, .identity, none, none⟩, ⟨"role", .string, false, none, .identity, none, none⟩, ⟨"records_read", .string, false, some ["complete", "unread"], .value, none, none⟩, ⟨"settings_read", .string, false, some ["complete", "unread", "not_handed"], .value, none, none⟩], none⟩,
    ⟨"pd.tlsp_server", [⟨"thing", .string, false, some ["server"], .identity, none, none⟩, ⟨"item", .string, false, some ["self"], .identity, none, none⟩, ⟨"cert_file", .string, true, some ["named", "empty", "none_word", "unset"], .value, none, none⟩, ⟨"key_file", .string, true, some ["named", "empty", "none_word", "unset"], .value, none, none⟩], none⟩,
    ⟨"pd.tlsp_decl", [⟨"thing", .string, false, some ["declaration"], .identity, none, none⟩, ⟨"item", .string, false, some ["self"], .identity, none, none⟩, ⟨"floor", .string, true, some ["TLSv1", "TLSv1.1", "TLSv1.2", "TLSv1.3", "unset", "other"], .value, none, none⟩, ⟨"key_mode", .string, true, some ["0600", "0640", "0644", "0400", "0660", "0777", "unset", "other"], .value, none, none⟩, ⟨"key_owner", .string, true, some ["postgres", "root", "other", "unset", "outside"], .value, none, none⟩], none⟩,
    ⟨"pd.tlsp_record", [⟨"thing", .string, false, none, .identity, none, none⟩, ⟨"item", .string, false, some ["self"], .identity, none, none⟩, ⟨"method", .string, true, some ["scram-sha-256", "md5", "password", "trust", "cert", "reject", "oauth", "ldap", "radius", "pam", "gss", "sspi", "ident", "other"], .value, none, none⟩], none⟩,
    ⟨"pd.tlsp_user_entry", [⟨"thing", .string, false, none, .identity, none, none⟩, ⟨"item", .string, false, none, .identity, none, none⟩, ⟨"quoted", .boolean, false, none, .value, none, none⟩, ⟨"plain", .boolean, false, none, .value, none, none⟩, ⟨"len", .integer, false, none, .value, none, none⟩], none⟩,
    ⟨"pd.tlsp_applying", [⟨"thing", .string, false, some ["server"], .identity, none, none⟩, ⟨"item", .string, false, some ["self"], .identity, none, none⟩, ⟨"applying", .string, false, some ["none", "some", "unread"], .value, none, none⟩], none⟩,
    ⟨"pd.tlsp_channel", [⟨"thing", .string, false, none, .identity, none, none⟩, ⟨"item", .string, false, some ["self"], .identity, none, none⟩, ⟨"chan_kind", .string, false, some ["application", "primary_conninfo", "subscription", "other", "unset"], .value, none, none⟩, ⟨"chan_role", .string, false, some ["identifier", "other", "unset"], .value, none, none⟩, ⟨"channels_declared", .string, false, some ["declared", "none_declared", "not_of_type", "row_no_name", "item_over_length", "name_twice"], .value, none, none⟩], none⟩]

/-- KINDS.answers.json's kinds. -/
def answerKinds : List KindDecl :=
  [
    ⟨"pda.tls_1", [⟨"channel", .string, true, none, .identity, none, none⟩, ⟨"area", .string, false, some ["m3"], .identity, none, none⟩, ⟨"obligation", .string, false, some ["TLS-1"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "missing_method", "our_limit", "missing_premise", "vacuous", "not_observed", "no_case", "representation", "not_evaluated"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"pda.tls_1_doc", [⟨"section", .string, true, some ["declaration"], .identity, none, none⟩, ⟨"area", .string, false, some ["m3"], .identity, none, none⟩, ⟨"obligation", .string, false, some ["TLS-1"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "missing_method", "our_limit", "missing_premise", "vacuous", "not_observed", "no_case", "representation", "not_evaluated"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"pda.tls_2", [⟨"record", .string, true, none, .identity, none, none⟩, ⟨"role", .string, true, none, .identity, none, none⟩, ⟨"area", .string, false, some ["m3"], .identity, none, none⟩, ⟨"obligation", .string, false, some ["TLS-2"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "missing_method", "our_limit", "missing_premise", "vacuous", "not_observed", "no_case", "representation", "not_evaluated"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"pda.tls_2_doc", [⟨"section", .string, true, some ["server"], .identity, none, none⟩, ⟨"area", .string, false, some ["m3"], .identity, none, none⟩, ⟨"obligation", .string, false, some ["TLS-2"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "missing_method", "our_limit", "missing_premise", "vacuous", "not_observed", "no_case", "representation", "not_evaluated"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"pda.tls_3", [⟨"record", .string, true, none, .identity, none, none⟩, ⟨"role", .string, true, none, .identity, none, none⟩, ⟨"area", .string, false, some ["m3"], .identity, none, none⟩, ⟨"obligation", .string, false, some ["TLS-3"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "missing_method", "our_limit", "missing_premise", "vacuous", "not_observed", "no_case", "representation", "not_evaluated"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"pda.tls_3_doc", [⟨"section", .string, true, some ["server"], .identity, none, none⟩, ⟨"area", .string, false, some ["m3"], .identity, none, none⟩, ⟨"obligation", .string, false, some ["TLS-3"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "missing_method", "our_limit", "missing_premise", "vacuous", "not_observed", "no_case", "representation", "not_evaluated"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"pda.tls_4", [⟨"section", .string, true, some ["server"], .identity, none, none⟩, ⟨"area", .string, false, some ["m3"], .identity, none, none⟩, ⟨"obligation", .string, false, some ["TLS-4"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "missing_method", "our_limit", "missing_premise", "vacuous", "not_observed", "no_case", "representation", "not_evaluated"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"pda.tls_5", [⟨"section", .string, true, some ["declaration"], .identity, none, none⟩, ⟨"area", .string, false, some ["m3"], .identity, none, none⟩, ⟨"obligation", .string, false, some ["TLS-5"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "missing_method", "our_limit", "missing_premise", "vacuous", "not_observed", "no_case", "representation", "not_evaluated"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"pda.tlsp_m3_23", [⟨"thing", .string, true, none, .identity, none, none⟩, ⟨"item", .string, true, none, .identity, none, none⟩, ⟨"area", .string, false, some ["m3"], .identity, none, none⟩, ⟨"check", .string, false, some ["tlsp_uentry", "tlsp_uentry_len", "tlsp_ext", "tlsp_method"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "missing_method", "our_limit", "missing_premise", "vacuous", "not_observed", "no_case", "representation", "not_evaluated"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"pda.tlsp_m3_23r", [⟨"thing", .string, true, none, .identity, none, none⟩, ⟨"item", .string, true, some ["self"], .identity, none, none⟩, ⟨"area", .string, false, some ["m3"], .identity, none, none⟩, ⟨"check", .string, false, some ["tlsp_uentry", "tlsp_uentry_len", "tlsp_ext", "tlsp_method"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "missing_method", "our_limit", "missing_premise", "vacuous", "not_observed", "no_case", "representation", "not_evaluated"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"pda.tlsp_m3_2", [⟨"thing", .string, true, some ["server"], .identity, none, none⟩, ⟨"item", .string, true, some ["self"], .identity, none, none⟩, ⟨"area", .string, false, some ["m3"], .identity, none, none⟩, ⟨"check", .string, false, some ["tlsp_sslfiles"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "missing_method", "our_limit", "missing_premise", "vacuous", "not_observed", "no_case", "representation", "not_evaluated"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"pda.tlsp_m3_3", [⟨"thing", .string, true, none, .identity, none, none⟩, ⟨"item", .string, true, some ["self"], .identity, none, none⟩, ⟨"area", .string, false, some ["m3"], .identity, none, none⟩, ⟨"check", .string, false, some ["tlsp_ccert", "tlsp_ccert_nossl", "tlsp_cert_nossl"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "missing_method", "our_limit", "missing_premise", "vacuous", "not_observed", "no_case", "representation", "not_evaluated"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"pda.tlsp_m3_4", [⟨"thing", .string, true, some ["server"], .identity, none, none⟩, ⟨"item", .string, true, some ["self"], .identity, none, none⟩, ⟨"area", .string, false, some ["m3"], .identity, none, none⟩, ⟨"check", .string, false, some ["tlsp_minp", "tlsp_floor"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "missing_method", "our_limit", "missing_premise", "vacuous", "not_observed", "no_case", "representation", "not_evaluated"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"pda.tlsp_m3_4d", [⟨"thing", .string, true, some ["declaration"], .identity, none, none⟩, ⟨"item", .string, true, some ["self"], .identity, none, none⟩, ⟨"area", .string, false, some ["m3"], .identity, none, none⟩, ⟨"check", .string, false, some ["tlsp_minp", "tlsp_floor"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "missing_method", "our_limit", "missing_premise", "vacuous", "not_observed", "no_case", "representation", "not_evaluated"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"pda.tlsp_m3_5", [⟨"thing", .string, true, some ["declaration"], .identity, none, none⟩, ⟨"item", .string, true, some ["self"], .identity, none, none⟩, ⟨"area", .string, false, some ["m3"], .identity, none, none⟩, ⟨"check", .string, false, some ["tlsp_kmode", "tlsp_kowner"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "missing_method", "our_limit", "missing_premise", "vacuous", "not_observed", "no_case", "representation", "not_evaluated"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"pda.tlsp_m3_g03", [⟨"thing", .string, true, some ["server"], .identity, none, none⟩, ⟨"item", .string, true, some ["self"], .identity, none, none⟩, ⟨"area", .string, false, some ["m3"], .identity, none, none⟩, ⟨"check", .string, false, some ["tlsp_applying"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "missing_method", "our_limit", "missing_premise", "vacuous", "not_observed", "no_case", "representation", "not_evaluated"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"pda.tlsp_m3_ch", [⟨"thing", .string, true, none, .identity, none, none⟩, ⟨"item", .string, true, some ["self"], .identity, none, none⟩, ⟨"area", .string, false, some ["m3"], .identity, none, none⟩, ⟨"check", .string, false, some ["tlsp_channel"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "missing_method", "our_limit", "missing_premise", "vacuous", "not_observed", "no_case", "representation", "not_evaluated"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"pda.tls_fold_1", [⟨"for", .string, false, some ["TLS-1"], .identity, none, none⟩, ⟨"part", .string, false, some ["tls_1", "tls_1_doc", "tlsp_m3_g03", "tlsp_m3_ch", "tlsp_m3_23", "tlsp_m3_23r", "tlsp_m3_2", "tlsp_m3_3", "tlsp_m3_4", "tlsp_m3_4d", "tlsp_m3_5"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "missing_method", "our_limit", "missing_premise", "vacuous", "not_observed", "no_case", "representation", "not_evaluated"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"pda.tls_fold_2", [⟨"for", .string, false, some ["TLS-2"], .identity, none, none⟩, ⟨"part", .string, false, some ["tls_2", "tls_2_doc", "tlsp_m3_g03", "tlsp_m3_ch", "tlsp_m3_23", "tlsp_m3_23r", "tlsp_m3_2", "tlsp_m3_3", "tlsp_m3_4", "tlsp_m3_4d", "tlsp_m3_5"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "missing_method", "our_limit", "missing_premise", "vacuous", "not_observed", "no_case", "representation", "not_evaluated"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"pda.tls_fold_3", [⟨"for", .string, false, some ["TLS-3"], .identity, none, none⟩, ⟨"part", .string, false, some ["tls_3", "tls_3_doc", "tlsp_m3_g03", "tlsp_m3_ch", "tlsp_m3_23", "tlsp_m3_23r", "tlsp_m3_2", "tlsp_m3_3", "tlsp_m3_4", "tlsp_m3_4d", "tlsp_m3_5"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "missing_method", "our_limit", "missing_premise", "vacuous", "not_observed", "no_case", "representation", "not_evaluated"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"pda.tls_fold_4", [⟨"for", .string, false, some ["TLS-4"], .identity, none, none⟩, ⟨"part", .string, false, some ["tls_4", "tlsp_m3_g03", "tlsp_m3_ch", "tlsp_m3_23", "tlsp_m3_23r", "tlsp_m3_2", "tlsp_m3_3", "tlsp_m3_4", "tlsp_m3_4d", "tlsp_m3_5"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "missing_method", "our_limit", "missing_premise", "vacuous", "not_observed", "no_case", "representation", "not_evaluated"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"pda.tls_fold_5", [⟨"for", .string, false, some ["TLS-5"], .identity, none, none⟩, ⟨"part", .string, false, some ["tls_5", "tlsp_m3_g03", "tlsp_m3_ch", "tlsp_m3_23", "tlsp_m3_23r", "tlsp_m3_2", "tlsp_m3_3", "tlsp_m3_4", "tlsp_m3_4d", "tlsp_m3_5"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "missing_method", "our_limit", "missing_premise", "vacuous", "not_observed", "no_case", "representation", "not_evaluated"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"pda.obligation", [⟨"obligation", .string, false, some ["PRIV-1", "PRIV-2", "PRIV-3", "PRIV-4", "PRIV-5", "PRIV-6", "GRANT-OPTION-POLICY", "HBA-1", "HBA-2", "HBA-3", "HBA-4", "HBA-5", "HBA-6", "TLS-1", "TLS-2", "TLS-3", "TLS-4", "TLS-5", "REP-1", "REP-2", "REP-3", "REP-3-CONFIG", "RLS-1", "RLS-2", "RLS-3", "RLS-4", "SD-1", "SD-2", "SD-3", "SD-4", "SU-1", "SU-2", "SU-3", "SU-4", "LR-1", "LR-1-SCOPE", "LR-2", "LR-2-APPLY", "LR-3", "LR-4"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "missing_method", "our_limit", "missing_premise", "vacuous", "not_observed", "no_case", "representation", "not_evaluated"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩]

/-- The member lookups the two kinds files declare. -/
def members : List Member :=
  [
    ⟨"pd.tls_server", ["section"], "tls_s_ssl", "pd.tls_setting", [(.literal (.str "ssl"), "name")], "present", "absent", .at "settings_read" "complete"⟩,
    ⟨"pd.tls_server", ["section"], "tls_s_cert", "pd.tls_setting", [(.literal (.str "ssl_cert_file"), "name")], "present", "absent", .at "settings_read" "complete"⟩,
    ⟨"pd.tls_server", ["section"], "tls_s_key", "pd.tls_setting", [(.literal (.str "ssl_key_file"), "name")], "present", "absent", .at "settings_read" "complete"⟩,
    ⟨"pd.tls_server", ["section"], "tls_s_ca", "pd.tls_setting", [(.literal (.str "ssl_ca_file"), "name")], "present", "absent", .at "settings_read" "complete"⟩,
    ⟨"pd.tls_server", ["section"], "tls_s_minp", "pd.tls_setting", [(.literal (.str "ssl_min_protocol_version"), "name")], "present", "absent", .at "settings_read" "complete"⟩,
    ⟨"pd.tls_server", ["section"], "tls_f_other", "pd.tls_setting", [(.literal (.str "other"), "sourcefile")], "unavailable", "clear", .at "settings_read" "complete"⟩,
    ⟨"pd.tls_server", ["section"], "tls_f_conf_none", "pd.tls_setting", [(.literal (.str "none"), "sourcefile"), (.literal (.str "configuration_file"), "source")], "unavailable", "clear", .at "settings_read" "complete"⟩,
    ⟨"pd.tls_channel", ["channel"], "tls_ca_single", "pd.tls_ca_single", [(.operand "channel", "channel"), (.literal (.str "single"), "reading")], "single", "not_single", .at "bindings_declared" "declared"⟩,
    ⟨"pd.tls_channel", ["channel"], "tls_ca_near", "pd.tls_ca_single", [(.operand "channel", "channel"), (.literal (.str "near"), "reading")], "near", "no_near", .at "bindings_declared" "declared"⟩,
    ⟨"pd.tls_channel", ["channel"], "tls_any_sysroot", "pd.tls_channel", [(.literal (.str "system"), "root")], "some_sysroot", "no_sysroot", .at "channels_declared" "declared"⟩,
    ⟨"pd.tls_case_sens", ["record", "role"], "tls_named", "pd.tls_record_role", [(.operand "record", "record"), (.operand "role", "role"), (.literal (.bool false), "group")], "named_yes", "named_no", .at "records_read" "complete"⟩,
    ⟨"pd.tls_case_sens", ["record", "role"], "tls_all", "pd.tls_record_role", [(.operand "record", "record"), (.literal (.str "all"), "role"), (.literal (.bool false), "group")], "all_yes", "all_no", .at "records_read" "complete"⟩,
    ⟨"pd.tls_case_sens", ["record", "role"], "tls_group", "pd.tls_record_role", [(.operand "record", "record"), (.literal (.bool true), "group")], "group_yes", "group_no", .at "records_read" "complete"⟩,
    ⟨"pd.tls_case_sens", ["record", "role"], "tls_s_ssl", "pd.tls_setting", [(.literal (.str "ssl"), "name")], "present", "absent", .at "settings_read" "complete"⟩,
    ⟨"pd.tls_case_sens", ["record", "role"], "tls_s_cert", "pd.tls_setting", [(.literal (.str "ssl_cert_file"), "name")], "present", "absent", .at "settings_read" "complete"⟩,
    ⟨"pd.tls_case_sens", ["record", "role"], "tls_s_key", "pd.tls_setting", [(.literal (.str "ssl_key_file"), "name")], "present", "absent", .at "settings_read" "complete"⟩,
    ⟨"pd.tls_case_sens", ["record", "role"], "tls_s_ca", "pd.tls_setting", [(.literal (.str "ssl_ca_file"), "name")], "present", "absent", .at "settings_read" "complete"⟩,
    ⟨"pd.tls_case_sens", ["record", "role"], "tls_s_minp", "pd.tls_setting", [(.literal (.str "ssl_min_protocol_version"), "name")], "present", "absent", .at "settings_read" "complete"⟩,
    ⟨"pd.tls_case_sens", ["record", "role"], "tls_f_other", "pd.tls_setting", [(.literal (.str "other"), "sourcefile")], "unavailable", "clear", .at "settings_read" "complete"⟩,
    ⟨"pd.tls_case_sens", ["record", "role"], "tls_f_conf_none", "pd.tls_setting", [(.literal (.str "none"), "sourcefile"), (.literal (.str "configuration_file"), "source")], "unavailable", "clear", .at "settings_read" "complete"⟩,
    ⟨"pd.tls_case_cert", ["record", "role"], "tls_named", "pd.tls_record_role", [(.operand "record", "record"), (.operand "role", "role"), (.literal (.bool false), "group")], "named_yes", "named_no", .at "records_read" "complete"⟩,
    ⟨"pd.tls_case_cert", ["record", "role"], "tls_all", "pd.tls_record_role", [(.operand "record", "record"), (.literal (.str "all"), "role"), (.literal (.bool false), "group")], "all_yes", "all_no", .at "records_read" "complete"⟩,
    ⟨"pd.tls_case_cert", ["record", "role"], "tls_group", "pd.tls_record_role", [(.operand "record", "record"), (.literal (.bool true), "group")], "group_yes", "group_no", .at "records_read" "complete"⟩,
    ⟨"pd.tls_case_cert", ["record", "role"], "tls_s_ssl", "pd.tls_setting", [(.literal (.str "ssl"), "name")], "present", "absent", .at "settings_read" "complete"⟩,
    ⟨"pd.tls_case_cert", ["record", "role"], "tls_s_cert", "pd.tls_setting", [(.literal (.str "ssl_cert_file"), "name")], "present", "absent", .at "settings_read" "complete"⟩,
    ⟨"pd.tls_case_cert", ["record", "role"], "tls_s_key", "pd.tls_setting", [(.literal (.str "ssl_key_file"), "name")], "present", "absent", .at "settings_read" "complete"⟩,
    ⟨"pd.tls_case_cert", ["record", "role"], "tls_s_ca", "pd.tls_setting", [(.literal (.str "ssl_ca_file"), "name")], "present", "absent", .at "settings_read" "complete"⟩,
    ⟨"pd.tls_case_cert", ["record", "role"], "tls_s_minp", "pd.tls_setting", [(.literal (.str "ssl_min_protocol_version"), "name")], "present", "absent", .at "settings_read" "complete"⟩,
    ⟨"pd.tls_case_cert", ["record", "role"], "tls_f_other", "pd.tls_setting", [(.literal (.str "other"), "sourcefile")], "unavailable", "clear", .at "settings_read" "complete"⟩,
    ⟨"pd.tls_case_cert", ["record", "role"], "tls_f_conf_none", "pd.tls_setting", [(.literal (.str "none"), "sourcefile"), (.literal (.str "configuration_file"), "source")], "unavailable", "clear", .at "settings_read" "complete"⟩]

/-- Every lookup the two kinds files declare: a membership, a copy or a count. -/
def lookups : List Lookup :=
  [
    .copy ⟨"pd.tls_decl", "tls_snap", "pd.server_release", [(.literal (.str "server"), "doc")], "snap_release_state", none⟩,
    .copy ⟨"pd.tls_decl", "tls_roles", "pd.b67p_m7_decl", [(.literal (.str "declaration"), "b67p_at")], "b67p_roles_read", none⟩,
    .copy ⟨"pd.tls_server", "tls_major", "pd.tls_decl", [(.literal (.str "declaration"), "section")], "major", none⟩,
    .copy ⟨"pd.tls_server", "tls_mform", "pd.tls_decl", [(.literal (.str "declaration"), "section")], "major_form", none⟩,
    .copy ⟨"pd.tls_server", "tls_floor", "pd.tls_decl", [(.literal (.str "declaration"), "section")], "floor", none⟩,
    .copy ⟨"pd.tls_server", "tls_sens", "pd.tls_decl", [(.literal (.str "declaration"), "section")], "sens_declared", none⟩,
    .copy ⟨"pd.tls_server", "tls_certr", "pd.tls_decl", [(.literal (.str "declaration"), "section")], "cert_declared", none⟩,
    .member ⟨"pd.tls_server", ["section"], "tls_s_ssl", "pd.tls_setting", [(.literal (.str "ssl"), "name")], "present", "absent", .at "settings_read" "complete"⟩,
    .member ⟨"pd.tls_server", ["section"], "tls_s_cert", "pd.tls_setting", [(.literal (.str "ssl_cert_file"), "name")], "present", "absent", .at "settings_read" "complete"⟩,
    .member ⟨"pd.tls_server", ["section"], "tls_s_key", "pd.tls_setting", [(.literal (.str "ssl_key_file"), "name")], "present", "absent", .at "settings_read" "complete"⟩,
    .member ⟨"pd.tls_server", ["section"], "tls_s_ca", "pd.tls_setting", [(.literal (.str "ssl_ca_file"), "name")], "present", "absent", .at "settings_read" "complete"⟩,
    .member ⟨"pd.tls_server", ["section"], "tls_s_minp", "pd.tls_setting", [(.literal (.str "ssl_min_protocol_version"), "name")], "present", "absent", .at "settings_read" "complete"⟩,
    .member ⟨"pd.tls_server", ["section"], "tls_f_other", "pd.tls_setting", [(.literal (.str "other"), "sourcefile")], "unavailable", "clear", .at "settings_read" "complete"⟩,
    .member ⟨"pd.tls_server", ["section"], "tls_f_conf_none", "pd.tls_setting", [(.literal (.str "none"), "sourcefile"), (.literal (.str "configuration_file"), "source")], "unavailable", "clear", .at "settings_read" "complete"⟩,
    .copy ⟨"pd.tls_server", "tls_snap", "pd.server_release", [(.literal (.str "server"), "doc")], "snap_release_state", none⟩,
    .copy ⟨"pd.tls_server", "tls_roles", "pd.b67p_m7_decl", [(.literal (.str "declaration"), "b67p_at")], "b67p_roles_read", none⟩,
    .copy ⟨"pd.tls_channel", "tls_cmajor", "pd.tls_decl", [(.literal (.str "declaration"), "section")], "major", none⟩,
    .copy ⟨"pd.tls_channel", "tls_cmform", "pd.tls_decl", [(.literal (.str "declaration"), "section")], "major_form", none⟩,
    .member ⟨"pd.tls_channel", ["channel"], "tls_ca_single", "pd.tls_ca_single", [(.operand "channel", "channel"), (.literal (.str "single"), "reading")], "single", "not_single", .at "bindings_declared" "declared"⟩,
    .member ⟨"pd.tls_channel", ["channel"], "tls_ca_near", "pd.tls_ca_single", [(.operand "channel", "channel"), (.literal (.str "near"), "reading")], "near", "no_near", .at "bindings_declared" "declared"⟩,
    .member ⟨"pd.tls_channel", ["channel"], "tls_any_sysroot", "pd.tls_channel", [(.literal (.str "system"), "root")], "some_sysroot", "no_sysroot", .at "channels_declared" "declared"⟩,
    .copy ⟨"pd.tls_case_sens", "tls_rtype", "pd.tls_hba_record", [(.operand "record", "record")], "type", none⟩,
    .copy ⟨"pd.tls_case_sens", "tls_rmethod", "pd.tls_hba_record", [(.operand "record", "record")], "method", none⟩,
    .member ⟨"pd.tls_case_sens", ["record", "role"], "tls_named", "pd.tls_record_role", [(.operand "record", "record"), (.operand "role", "role"), (.literal (.bool false), "group")], "named_yes", "named_no", .at "records_read" "complete"⟩,
    .member ⟨"pd.tls_case_sens", ["record", "role"], "tls_all", "pd.tls_record_role", [(.operand "record", "record"), (.literal (.str "all"), "role"), (.literal (.bool false), "group")], "all_yes", "all_no", .at "records_read" "complete"⟩,
    .member ⟨"pd.tls_case_sens", ["record", "role"], "tls_group", "pd.tls_record_role", [(.operand "record", "record"), (.literal (.bool true), "group")], "group_yes", "group_no", .at "records_read" "complete"⟩,
    .copy ⟨"pd.tls_case_sens", "tls_kmajor", "pd.tls_decl", [(.literal (.str "declaration"), "section")], "major", none⟩,
    .copy ⟨"pd.tls_case_sens", "tls_kmform", "pd.tls_decl", [(.literal (.str "declaration"), "section")], "major_form", none⟩,
    .copy ⟨"pd.tls_case_sens", "tls_ssl", "pd.tls_server", [(.literal (.str "server"), "section")], "ssl", none⟩,
    .member ⟨"pd.tls_case_sens", ["record", "role"], "tls_s_ssl", "pd.tls_setting", [(.literal (.str "ssl"), "name")], "present", "absent", .at "settings_read" "complete"⟩,
    .member ⟨"pd.tls_case_sens", ["record", "role"], "tls_s_cert", "pd.tls_setting", [(.literal (.str "ssl_cert_file"), "name")], "present", "absent", .at "settings_read" "complete"⟩,
    .member ⟨"pd.tls_case_sens", ["record", "role"], "tls_s_key", "pd.tls_setting", [(.literal (.str "ssl_key_file"), "name")], "present", "absent", .at "settings_read" "complete"⟩,
    .member ⟨"pd.tls_case_sens", ["record", "role"], "tls_s_ca", "pd.tls_setting", [(.literal (.str "ssl_ca_file"), "name")], "present", "absent", .at "settings_read" "complete"⟩,
    .member ⟨"pd.tls_case_sens", ["record", "role"], "tls_s_minp", "pd.tls_setting", [(.literal (.str "ssl_min_protocol_version"), "name")], "present", "absent", .at "settings_read" "complete"⟩,
    .member ⟨"pd.tls_case_sens", ["record", "role"], "tls_f_other", "pd.tls_setting", [(.literal (.str "other"), "sourcefile")], "unavailable", "clear", .at "settings_read" "complete"⟩,
    .member ⟨"pd.tls_case_sens", ["record", "role"], "tls_f_conf_none", "pd.tls_setting", [(.literal (.str "none"), "sourcefile"), (.literal (.str "configuration_file"), "source")], "unavailable", "clear", .at "settings_read" "complete"⟩,
    .copy ⟨"pd.tls_case_sens", "tls_ssl_eff", "pd.tls_server", [(.literal (.str "server"), "section")], "ssl_in_effect", none⟩,
    .copy ⟨"pd.tls_case_cert", "tls_rtype", "pd.tls_hba_record", [(.operand "record", "record")], "type", none⟩,
    .copy ⟨"pd.tls_case_cert", "tls_rmethod", "pd.tls_hba_record", [(.operand "record", "record")], "method", none⟩,
    .copy ⟨"pd.tls_case_cert", "tls_rcert", "pd.tls_hba_record", [(.operand "record", "record")], "clientcert", none⟩,
    .member ⟨"pd.tls_case_cert", ["record", "role"], "tls_named", "pd.tls_record_role", [(.operand "record", "record"), (.operand "role", "role"), (.literal (.bool false), "group")], "named_yes", "named_no", .at "records_read" "complete"⟩,
    .member ⟨"pd.tls_case_cert", ["record", "role"], "tls_all", "pd.tls_record_role", [(.operand "record", "record"), (.literal (.str "all"), "role"), (.literal (.bool false), "group")], "all_yes", "all_no", .at "records_read" "complete"⟩,
    .member ⟨"pd.tls_case_cert", ["record", "role"], "tls_group", "pd.tls_record_role", [(.operand "record", "record"), (.literal (.bool true), "group")], "group_yes", "group_no", .at "records_read" "complete"⟩,
    .copy ⟨"pd.tls_case_cert", "tls_kmajor", "pd.tls_decl", [(.literal (.str "declaration"), "section")], "major", none⟩,
    .copy ⟨"pd.tls_case_cert", "tls_kmform", "pd.tls_decl", [(.literal (.str "declaration"), "section")], "major_form", none⟩,
    .copy ⟨"pd.tls_case_cert", "tls_ca", "pd.tls_server", [(.literal (.str "server"), "section")], "ca_file", none⟩,
    .copy ⟨"pd.tls_case_cert", "tls_ssl", "pd.tls_server", [(.literal (.str "server"), "section")], "ssl", none⟩,
    .member ⟨"pd.tls_case_cert", ["record", "role"], "tls_s_ssl", "pd.tls_setting", [(.literal (.str "ssl"), "name")], "present", "absent", .at "settings_read" "complete"⟩,
    .member ⟨"pd.tls_case_cert", ["record", "role"], "tls_s_cert", "pd.tls_setting", [(.literal (.str "ssl_cert_file"), "name")], "present", "absent", .at "settings_read" "complete"⟩,
    .member ⟨"pd.tls_case_cert", ["record", "role"], "tls_s_key", "pd.tls_setting", [(.literal (.str "ssl_key_file"), "name")], "present", "absent", .at "settings_read" "complete"⟩,
    .member ⟨"pd.tls_case_cert", ["record", "role"], "tls_s_ca", "pd.tls_setting", [(.literal (.str "ssl_ca_file"), "name")], "present", "absent", .at "settings_read" "complete"⟩,
    .member ⟨"pd.tls_case_cert", ["record", "role"], "tls_s_minp", "pd.tls_setting", [(.literal (.str "ssl_min_protocol_version"), "name")], "present", "absent", .at "settings_read" "complete"⟩,
    .member ⟨"pd.tls_case_cert", ["record", "role"], "tls_f_other", "pd.tls_setting", [(.literal (.str "other"), "sourcefile")], "unavailable", "clear", .at "settings_read" "complete"⟩,
    .member ⟨"pd.tls_case_cert", ["record", "role"], "tls_f_conf_none", "pd.tls_setting", [(.literal (.str "none"), "sourcefile"), (.literal (.str "configuration_file"), "source")], "unavailable", "clear", .at "settings_read" "complete"⟩,
    .copy ⟨"pd.tls_case_cert", "tls_ca_eff", "pd.tls_server", [(.literal (.str "server"), "section")], "ca_in_effect", none⟩,
    .copy ⟨"pd.tls_case_cert", "tls_ssl_eff", "pd.tls_server", [(.literal (.str "server"), "section")], "ssl_in_effect", none⟩,
    .copy ⟨"pd.tlsp_server", "tlsp_sv_minp", "pd.tls_server", [(.literal (.str "server"), "section")], "min_protocol", none⟩,
    .copy ⟨"pd.tlsp_server", "tlsp_sv_ssl", "pd.tls_server", [(.literal (.str "server"), "section")], "ssl", none⟩,
    .copy ⟨"pd.tlsp_server", "tlsp_sv_read", "pd.tls_server", [(.literal (.str "server"), "section")], "settings_read", none⟩,
    .copy ⟨"pd.tlsp_record", "tlsp_r_type", "pd.tls_hba_record", [(.operand "thing", "record")], "type", none⟩,
    .copy ⟨"pd.tlsp_record", "tlsp_r_cert", "pd.tls_hba_record", [(.operand "thing", "record")], "clientcert", none⟩,
    .copy ⟨"pd.tlsp_user_entry", "tlsp_ue_type", "pd.tls_hba_record", [(.operand "thing", "record")], "type", none⟩]

/-- The kinds that declare an `empty`. -/
def emptyKinds : List String :=
  [
    "pd.tls_channel",
    "pd.tls_case_sens",
    "pd.tls_case_cert",
    "pd.tlsp_record",
    "pd.tlsp_user_entry",
    "pd.tlsp_channel"]

/-- The empty declarations the two kinds files carry, in the files' order. -/
def empties : List EmptyDecl :=
  [
    ⟨"pd.tls_channel", .at "pd.tls_decl" "channels_declared" "none_declared"⟩,
    ⟨"pd.tls_case_sens", .at "pd.tls_decl" "sens_declared" "none_declared"⟩,
    ⟨"pd.tls_case_cert", .at "pd.tls_decl" "cert_declared" "none_declared"⟩,
    ⟨"pd.tlsp_record", .at "pd.tls_server" "records_read" "complete"⟩,
    ⟨"pd.tlsp_user_entry", .at "pd.tls_server" "records_read" "complete"⟩,
    ⟨"pd.tlsp_channel", .at "pd.tls_decl" "channels_declared" "none_declared"⟩]

/-- The non-gap maker kinds whose listing is `document` or `declared` (not `source`), in the file's order. -/
def listedKinds : List String :=
  [
    "pd.tls_decl",
    "pd.tls_server",
    "pd.tls_setting",
    "pd.tls_channel",
    "pd.tls_ca_binding",
    "pd.tls_ca_single",
    "pd.tls_hba_record",
    "pd.tls_record_role",
    "pd.tls_case_sens",
    "pd.tls_case_cert",
    "pd.tlsp_server",
    "pd.tlsp_decl",
    "pd.tlsp_record",
    "pd.tlsp_user_entry",
    "pd.tlsp_applying",
    "pd.tlsp_channel"]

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

end Assure.PgDeclaredTlsRules
