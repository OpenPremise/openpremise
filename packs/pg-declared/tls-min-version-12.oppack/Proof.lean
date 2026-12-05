import profiles.RuleSetLookups
import profiles.RuleSetGaps
import grammar.OpsFold

/-! A profile group's rule set of the fourteenth operator as a term in the operator model's own types: the
print of tools/profile_rules_lean.py over the group's four files RULES.json, KINDS.maker.json,
KINDS.answers.json and WORDS.json, whose sha256 `source` holds. No line of this file is written by hand, and
it holds no theorem. What the term carries of the four files and what it leaves out is the program's own
text. -/

namespace Assure.PgDeclaredTlsMinVersion12Rules

open Assure.Vocab Assure.Ops Assure.RuleSet

/-- The four files this term is the print of, each with the sha256 of its bytes. -/
def source : List (String × String) :=
  [
    ("RULES.json", "b6094d4583e739fe5c10951aac5799ae0ca3ffd30257cfafa331613ce385db71"),
    ("KINDS.maker.json", "4f819132a4e460c895f8b20ccf1b94d9b86ebe394714fd843e3a1739e126c696"),
    ("KINDS.answers.json", "0b0ad7f9860b4fdce8d80f3e4e591ca88492a69cead1ef52f91aaad3bdcac601"),
    ("WORDS.json", "55a8703eca7ec03f18dcd5c61f233d5d36e341f43fd406440389a0c90fee39a2")]

/-- RULES.json, row 0. -/
def rule0 : EachRule where
  row :=
    { rule_id := "tls_min12_protocol", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 0, source_order := 20200, input_kind := ["pd.tls_server"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.tls_min12_part", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["pd.tls_server", "pd.tls_server"]
  relation := "pd.tls_server"
  order := .source
  keys := [⟨⟨"id"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"settings_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"ssl"⟩, "on", [], none⟩, ⟨.literal, ⟨"ssl_in_effect"⟩, "agree", [], none⟩, ⟨.literal, ⟨"minp_in_effect"⟩, "agree", [], none⟩, ⟨.member, ⟨"min_protocol"⟩, "", ["TLSv1.2", "TLSv1.3"], none⟩], .selection, some "holds"⟩,
    ⟨2, [⟨.literal, ⟨"settings_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"ssl"⟩, "on", [], none⟩, ⟨.literal, ⟨"ssl_in_effect"⟩, "agree", [], none⟩, ⟨.literal, ⟨"minp_in_effect"⟩, "agree", [], none⟩, ⟨.member, ⟨"min_protocol"⟩, "", ["TLSv1", "TLSv1.1"], none⟩], .selection, some "fails"⟩,
    ⟨3, [⟨.literal, ⟨"settings_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"ssl"⟩, "off", [], none⟩, ⟨.literal, ⟨"ssl_in_effect"⟩, "agree", [], none⟩], .selection, some "fails"⟩,
    ⟨4, [], .selection, some "not_observed"⟩]⟩
  stamp := ⟨[⟨⟨"for"⟩, none, some "PG-TLS-MINIMUM-VERSION"⟩, ⟨⟨"part"⟩, none, some "protocol"⟩]⟩
  expects := []
  cap := 4

/-- RULES.json, row 1. -/
def rule1 : EachRule where
  row :=
    { rule_id := "tls_min12_release", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 0, source_order := 20201, input_kind := ["pd.server_release"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.tls_min12_part", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["pd.server_release", "pd.server_release"]
  relation := "pd.server_release"
  order := .source
  keys := [⟨⟨"id"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"major"⟩, "18", [], none⟩, ⟨.literal, ⟨"release_state"⟩, "held", [], none⟩, ⟨.cmp, ⟨"release_int"⟩, "180007", [], some .eq⟩, ⟨.literal, ⟨"release_pair"⟩, "same", [], none⟩, ⟨.literal, ⟨"snap_release_state"⟩, "held", [], none⟩, ⟨.literal, ⟨"side_major_state"⟩, "held", [], none⟩, ⟨.cmp, ⟨"side_major"⟩, "18", [], some .eq⟩], .selection, some "no_case"⟩,
    ⟨2, [⟨.literal, ⟨"major"⟩, "18", [], none⟩, ⟨.literal, ⟨"release_state"⟩, "held", [], none⟩, ⟨.cmp, ⟨"release_int"⟩, "180007", [], some .eq⟩, ⟨.literal, ⟨"release_pair"⟩, "same", [], none⟩, ⟨.literal, ⟨"snap_release_state"⟩, "held", [], none⟩, ⟨.literal, ⟨"side_major_state"⟩, "absent", [], none⟩], .selection, some "no_case"⟩,
    ⟨3, [⟨.literal, ⟨"major"⟩, "18", [], none⟩, ⟨.literal, ⟨"release_state"⟩, "held", [], none⟩, ⟨.cmp, ⟨"release_int"⟩, "180007", [], some .eq⟩, ⟨.literal, ⟨"release_pair"⟩, "one_held", [], none⟩, ⟨.literal, ⟨"snap_release_state"⟩, "absent", [], none⟩, ⟨.literal, ⟨"side_major_state"⟩, "held", [], none⟩, ⟨.cmp, ⟨"side_major"⟩, "18", [], some .eq⟩], .selection, some "no_case"⟩,
    ⟨4, [⟨.literal, ⟨"major"⟩, "18", [], none⟩, ⟨.literal, ⟨"release_state"⟩, "held", [], none⟩, ⟨.cmp, ⟨"release_int"⟩, "180007", [], some .eq⟩, ⟨.literal, ⟨"release_pair"⟩, "one_held", [], none⟩, ⟨.literal, ⟨"snap_release_state"⟩, "absent", [], none⟩, ⟨.literal, ⟨"side_major_state"⟩, "absent", [], none⟩], .selection, some "no_case"⟩,
    ⟨5, [], .selection, some "missing_premise"⟩]⟩
  stamp := ⟨[⟨⟨"for"⟩, none, some "PG-TLS-MINIMUM-VERSION"⟩, ⟨⟨"part"⟩, none, some "release"⟩]⟩
  expects := []
  cap := 4

/-- RULES.json, row 2. -/
def rule2 : EachRule where
  row :=
    { rule_id := "tls_min12_answer", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 2, source_order := 20202, input_kind := ["pda.tls_min12_part"], bindings := ["over"],
      selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.tls_min12_answer", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["pda.tls_min12_part", "pda.tls_min12_part"]
  relation := "pda.tls_min12_part"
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
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "PG-TLS-MINIMUM-VERSION"⟩]⟩
  expects := [
    ⟨"tls_min12_protocol", [("for", "PG-TLS-MINIMUM-VERSION"), ("part", "protocol")]⟩,
    ⟨"tls_min12_release", [("for", "PG-TLS-MINIMUM-VERSION"), ("part", "release")]⟩]
  cap := 4

/-- RULES.json: the rows in the file's order. -/
def rules : List EachRule :=
  [rule0, rule1, rule2]

/-- KINDS.maker.json's kinds. -/
def makerKinds : List KindDecl :=
  [
    ⟨"pd.server_release", [⟨"doc", .string, false, some ["server"], .identity, none, none⟩, ⟨"major", .string, false, some ["14", "15", "16", "17", "18", "outside", "not_a_major", "not_integer", "absent", "unread"], .value, none, none⟩, ⟨"side_major", .integer, true, none, .value, none, none⟩, ⟨"release_int", .integer, true, none, .value, none, none⟩, ⟨"snap_release_int", .integer, true, none, .value, none, none⟩, ⟨"release_held", .boolean, false, none, .value, none, none⟩, ⟨"side_major_held", .boolean, false, none, .value, none, none⟩, ⟨"snap_release_held", .boolean, false, none, .value, none, none⟩, ⟨"release_state", .string, false, some ["held", "unreadable", "absent"], .value, none, none⟩, ⟨"side_major_state", .string, false, some ["held", "unreadable", "absent"], .value, none, none⟩, ⟨"snap_release_state", .string, false, some ["held", "unreadable", "absent", "snapshot_not_read"], .value, none, none⟩, ⟨"release_pair", .string, false, some ["same", "differ", "one_held", "none_held", "snapshot_not_read"], .value, none, none⟩], none⟩,
    ⟨"pd.tls_server", [⟨"section", .string, false, some ["server"], .identity, none, none⟩, ⟨"ssl", .string, true, some ["on", "off", "unset", "other"], .value, none, none⟩, ⟨"ca_file", .string, true, some ["named", "empty", "none_word", "unset"], .value, none, none⟩, ⟨"min_protocol", .string, true, some ["TLSv1", "TLSv1.1", "TLSv1.2", "TLSv1.3", "unset", "other"], .value, none, none⟩, ⟨"settings_read", .string, false, some ["complete", "unread", "not_handed"], .value, none, none⟩, ⟨"records_read", .string, false, some ["complete", "unread"], .value, none, none⟩, ⟨"ssl_in_effect", .string, true, some ["agree", "differ", "not_sent"], .value, none, none⟩, ⟨"ca_in_effect", .string, true, some ["agree", "differ", "not_sent"], .value, none, none⟩, ⟨"minp_in_effect", .string, true, some ["agree", "differ", "not_sent"], .value, none, none⟩], none⟩]

/-- KINDS.answers.json's kinds. -/
def answerKinds : List KindDecl :=
  [
    ⟨"pda.tls_min12_part", [⟨"for", .string, false, some ["PG-TLS-MINIMUM-VERSION"], .identity, none, none⟩, ⟨"part", .string, false, some ["protocol", "release"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "missing_method", "our_limit", "missing_premise", "vacuous", "not_observed", "no_case", "representation", "not_evaluated"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"pda.tls_min12_answer", [⟨"obligation", .string, false, some ["PG-TLS-MINIMUM-VERSION"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "missing_method", "our_limit", "missing_premise", "vacuous", "not_observed", "no_case", "representation", "not_evaluated"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩]

/-- The member lookups the two kinds files declare. -/
def members : List Member :=
  [
    ⟨"pd.tls_server", ["section"], "tls_s_ssl", "pd.tls_setting", [(.literal (.str "ssl"), "name")], "present", "absent", .at "settings_read" "complete"⟩,
    ⟨"pd.tls_server", ["section"], "tls_s_cert", "pd.tls_setting", [(.literal (.str "ssl_cert_file"), "name")], "present", "absent", .at "settings_read" "complete"⟩,
    ⟨"pd.tls_server", ["section"], "tls_s_key", "pd.tls_setting", [(.literal (.str "ssl_key_file"), "name")], "present", "absent", .at "settings_read" "complete"⟩,
    ⟨"pd.tls_server", ["section"], "tls_s_ca", "pd.tls_setting", [(.literal (.str "ssl_ca_file"), "name")], "present", "absent", .at "settings_read" "complete"⟩,
    ⟨"pd.tls_server", ["section"], "tls_s_minp", "pd.tls_setting", [(.literal (.str "ssl_min_protocol_version"), "name")], "present", "absent", .at "settings_read" "complete"⟩,
    ⟨"pd.tls_server", ["section"], "tls_f_other", "pd.tls_setting", [(.literal (.str "other"), "sourcefile")], "unavailable", "clear", .at "settings_read" "complete"⟩,
    ⟨"pd.tls_server", ["section"], "tls_f_conf_none", "pd.tls_setting", [(.literal (.str "none"), "sourcefile"), (.literal (.str "configuration_file"), "source")], "unavailable", "clear", .at "settings_read" "complete"⟩]

/-- Every lookup the two kinds files declare: a membership, a copy or a count. -/
def lookups : List Lookup :=
  [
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
    .copy ⟨"pd.tls_server", "tls_roles", "pd.b67p_m7_decl", [(.literal (.str "declaration"), "b67p_at")], "b67p_roles_read", none⟩]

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
    ("pda.tls_min12_part", [("for", ["PG-TLS-MINIMUM-VERSION"]), ("part", ["protocol", "release"])]),
    ("pda.tls_min12_answer", [("obligation", ["PG-TLS-MINIMUM-VERSION"])])]

end Assure.PgDeclaredTlsMinVersion12Rules
