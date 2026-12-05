import profiles.RuleSetLookups
import profiles.RuleSetGaps
import grammar.OpsFold

/-! A profile group's rule set of the fourteenth operator as a term in the operator model's own types: the
print of tools/profile_rules_lean.py over the group's four files RULES.json, KINDS.maker.json,
KINDS.answers.json and WORDS.json, whose sha256 `source` holds. No line of this file is written by hand, and
it holds no theorem. What the term carries of the four files and what it leaves out is the program's own
text. -/

namespace Assure.HttpObservedStrictTransportSecurityRules

open Assure.Vocab Assure.Ops Assure.RuleSet

/-- The four files this term is the print of, each with the sha256 of its bytes. -/
def source : List (String × String) :=
  [
    ("RULES.json", "56386af4894f56a7b2a854fd0233f0ac13a49345952edbffbb5b44c32a8cf370"),
    ("KINDS.maker.json", "3a4e72b735f0038532434cae4e4a71f89817b47d9d6180cc0f925fc4dd6e3c84"),
    ("KINDS.answers.json", "b9e6d65530a43048b792c2634f95cb633b1f9434eb4a1116173bcce4890a5655"),
    ("WORDS.json", "9c2fb7cf7b467a986624601e7eb91903c5b42075c9224daa5f26e928e4490303")]

/-- RULES.json, row 0. -/
def rule0 : EachRule where
  row :=
    { rule_id := "hsts-admission", profile := "http-observed", schema_version := 1, phase := .parseBinding,
      priority := 0, source_order := 0, input_kind := ["ho.raw_file"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 2, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "hoa.hsts_admission", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["ho.raw_file", "ho.raw_file"]
  relation := "ho.raw_file"
  order := .source
  keys := [⟨⟨"file"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"file"⟩, "http_facts", [], none⟩, ⟨.literal, ⟨"state"⟩, "object", [], none⟩], .selection, some "no_case"⟩,
    ⟨2, [⟨.literal, ⟨"file"⟩, "collection_sidecar", [], none⟩, ⟨.literal, ⟨"state"⟩, "object", [], none⟩], .selection, some "no_case"⟩,
    ⟨3, [], .selection, some "representation"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "m4"⟩, ⟨⟨"check"⟩, none, some "admission"⟩]⟩
  expects := []
  cap := 2

/-- RULES.json, row 1. -/
def rule1 : EachRule where
  row :=
    { rule_id := "hsts-document", profile := "http-observed", schema_version := 1, phase := .parseBinding,
      priority := 0, source_order := 1, input_kind := ["ho.doc"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 1, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "hoa.hsts_document", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["ho.doc", "ho.doc"]
  relation := "ho.doc"
  order := .source
  keys := [⟨⟨"doc"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"selection_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"records_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"withheld_read"⟩, "complete", [], none⟩], .selection, some "no_case"⟩,
    ⟨2, [], .selection, some "not_observed"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "m4"⟩, ⟨⟨"check"⟩, none, some "coverage"⟩]⟩
  expects := []
  cap := 1

/-- RULES.json, row 2. -/
def rule2 : EachRule where
  row :=
    { rule_id := "hsts-presence", profile := "http-observed", schema_version := 1, phase := .parseBinding,
      priority := 0, source_order := 2, input_kind := ["ho.sts_syntax"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 16, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "hoa.hsts_endpoint", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["ho.sts_syntax", "ho.sts_syntax"]
  relation := "ho.sts_syntax"
  order := .source
  keys := [⟨⟨"endpoint"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"records_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"record"⟩, "present", [], none⟩, ⟨.literal, ⟨"capture"⟩, "observed", [], none⟩, ⟨.literal, ⟨"head_word"⟩, "complete", [], none⟩, ⟨.literal, ⟨"policy_status"⟩, "observed", [], none⟩, ⟨.literal, ⟨"header_coverage"⟩, "complete", [], none⟩, ⟨.literal, ⟨"field_identity"⟩, "complete", [], none⟩, ⟨.literal, ⟨"withheld_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"any_unknown"⟩, "none_unknown", [], none⟩, ⟨.literal, ⟨"sts_read"⟩, "listed", [], none⟩, ⟨.literal, ⟨"sts_held"⟩, "none_withheld", [], none⟩, ⟨.member, ⟨"scheme"⟩, "", ["https", "http"], none⟩, ⟨.member, ⟨"status_class"⟩, "", ["405", "501", "error", "other"], none⟩, ⟨.member, ⟨"count"⟩, "", ["one", "several"], none⟩, ⟨.member, ⟨"observed_count"⟩, "", ["one", "several"], none⟩, ⟨.literal, ⟨"representation"⟩, "none", [], none⟩, ⟨.literal, ⟨"not_observed"⟩, "none", [], none⟩, ⟨.literal, ⟨"unknown"⟩, "none", [], none⟩, ⟨.literal, ⟨"syntax_unread"⟩, "none", [], none⟩, ⟨.literal, ⟨"sts_fields"⟩, "each_listed", [], none⟩, ⟨.literal, ⟨"invalid"⟩, "none", [], none⟩, ⟨.literal, ⟨"collector_generation"⟩, "1", [], none⟩], .selection, some "holds"⟩,
    ⟨2, [⟨.literal, ⟨"records_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"record"⟩, "present", [], none⟩, ⟨.literal, ⟨"capture"⟩, "observed", [], none⟩, ⟨.literal, ⟨"head_word"⟩, "complete", [], none⟩, ⟨.literal, ⟨"policy_status"⟩, "observed", [], none⟩, ⟨.literal, ⟨"header_coverage"⟩, "complete", [], none⟩, ⟨.literal, ⟨"field_identity"⟩, "complete", [], none⟩, ⟨.literal, ⟨"withheld_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"any_unknown"⟩, "none_unknown", [], none⟩, ⟨.literal, ⟨"sts_read"⟩, "listed", [], none⟩, ⟨.literal, ⟨"sts_held"⟩, "none_withheld", [], none⟩, ⟨.member, ⟨"scheme"⟩, "", ["https", "http"], none⟩, ⟨.member, ⟨"status_class"⟩, "", ["405", "501", "error", "other"], none⟩, ⟨.literal, ⟨"count"⟩, "none", [], none⟩, ⟨.literal, ⟨"sts_fields"⟩, "none_named", [], none⟩, ⟨.literal, ⟨"collector_generation"⟩, "1", [], none⟩], .selection, some "fails"⟩,
    ⟨3, [], .selection, some "not_observed"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "m4"⟩, ⟨⟨"obligation"⟩, none, some "HTTP-HSTS-PRESENT"⟩]⟩
  expects := []
  cap := 16

/-- RULES.json, row 3. -/
def rule3 : EachRule where
  row :=
    { rule_id := "fold.http-hsts-present.admission", profile := "http-observed", schema_version := 1,
      phase := .parseBinding, priority := 1, source_order := 3, input_kind := ["hoa.hsts_admission"],
      bindings := ["over"], selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "hoa.hsts_fold_part", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["hoa.hsts_admission", "hoa.hsts_admission"]
  relation := "hoa.hsts_admission"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "collector_cannot_tell_cause", [], none⟩], .selection, some "collector_cannot_tell_cause"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"part"⟩, none, some "admission"⟩]⟩
  expects := [⟨"hsts-admission", [("area", "m4"), ("check", "admission")]⟩]
  cap := 64

/-- RULES.json, row 4. -/
def rule4 : EachRule where
  row :=
    { rule_id := "fold.http-hsts-present.doc", profile := "http-observed", schema_version := 1,
      phase := .parseBinding, priority := 1, source_order := 4, input_kind := ["hoa.hsts_document"],
      bindings := ["over"], selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "hoa.hsts_fold_part", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["hoa.hsts_document", "hoa.hsts_document"]
  relation := "hoa.hsts_document"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "collector_cannot_tell_cause", [], none⟩], .selection, some "collector_cannot_tell_cause"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"part"⟩, none, some "doc"⟩]⟩
  expects := [⟨"hsts-document", [("area", "m4"), ("check", "coverage")]⟩]
  cap := 64

/-- RULES.json, row 5. -/
def rule5 : EachRule where
  row :=
    { rule_id := "fold.http-hsts-present.line", profile := "http-observed", schema_version := 1,
      phase := .parseBinding, priority := 1, source_order := 5, input_kind := ["hoa.hsts_endpoint"],
      bindings := ["over"], selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "hoa.hsts_fold_part", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["hoa.hsts_endpoint", "hoa.hsts_endpoint"]
  relation := "hoa.hsts_endpoint"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "collector_cannot_tell_cause", [], none⟩], .selection, some "collector_cannot_tell_cause"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"part"⟩, none, some "line"⟩]⟩
  expects := [⟨"hsts-presence", [("area", "m4"), ("obligation", "HTTP-HSTS-PRESENT")]⟩]
  cap := 64

/-- RULES.json, row 6. -/
def rule6 : EachRule where
  row :=
    { rule_id := "fold.http-hsts-present", profile := "http-observed", schema_version := 1, phase := .parseBinding,
      priority := 2, source_order := 6, input_kind := ["hoa.hsts_fold_part"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "hoa.hsts_obligation", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["hoa.hsts_fold_part", "hoa.hsts_fold_part"]
  relation := "hoa.hsts_fold_part"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "deviates", [], none⟩], .selection, some "deviates"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "collector_cannot_tell_cause", [], none⟩], .selection, some "collector_cannot_tell_cause"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "missing_baseline", [], none⟩], .selection, some "missing_baseline"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "needs_intent", [], none⟩], .selection, some "needs_intent"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "HTTP-HSTS-PRESENT"⟩]⟩
  expects := [
    ⟨"fold.http-hsts-present.admission", [("part", "admission")]⟩,
    ⟨"fold.http-hsts-present.doc", [("part", "doc")]⟩,
    ⟨"fold.http-hsts-present.line", [("part", "line")]⟩]
  cap := 64

/-- RULES.json: the rows in the file's order. -/
def rules : List EachRule :=
  [rule0, rule1, rule2, rule3, rule4, rule5, rule6]

/-- KINDS.maker.json's kinds. -/
def makerKinds : List KindDecl :=
  [
    ⟨"ho.raw_file", [⟨"file", .string, false, some ["http_facts", "collection_sidecar"], .identity, none, none⟩, ⟨"state", .string, false, some ["object", "absent", "unreadable", "not_object"], .value, none, none⟩], none⟩,
    ⟨"ho.doc", [⟨"doc", .string, false, some ["bundle"], .identity, none, none⟩, ⟨"selection_read", .string, false, some ["complete", "unread", "empty", "id_unreadable"], .value, none, none⟩, ⟨"records_read", .string, false, some ["complete", "unread", "item_unreadable", "id_twice", "not_selected"], .value, none, none⟩, ⟨"withheld_read", .string, false, some ["complete", "unread", "row_unreadable", "row_twice"], .value, none, none⟩], none⟩,
    ⟨"ho.withheld", [⟨"endpoint", .string, false, none, .identity, none, none⟩, ⟨"line", .integer, false, none, .identity, none, none⟩, ⟨"name", .string, false, some ["unknown", "known_not_allowlisted", "allowlisted.content-length", "allowlisted.transfer-encoding", "allowlisted.location", "allowlisted.strict-transport-security", "allowlisted.content-security-policy", "allowlisted.content-security-policy-report-only", "allowlisted.x-content-type-options", "allowlisted.referrer-policy", "allowlisted.set-cookie", "allowlisted.cache-control"], .value, none, none⟩, ⟨"how", .string, false, some ["read_value_withheld", "not_read"], .value, none, none⟩], none⟩,
    ⟨"ho.sts_syntax", [⟨"endpoint", .string, false, none, .identity, none, none⟩, ⟨"records_read", .string, false, some ["complete", "unread", "item_unreadable", "id_twice", "not_selected"], .value, none, none⟩, ⟨"record", .string, false, some ["present", "absent", "endpoints_not_read"], .value, none, none⟩, ⟨"capture", .string, false, some ["observed", "not_observed", "other", "no_record", "endpoints_not_read"], .value, none, none⟩, ⟨"head_word", .string, false, some ["complete", "not_complete", "unread"], .value, none, none⟩, ⟨"header_coverage", .string, false, some ["complete", "unknown", "unread"], .value, none, none⟩, ⟨"withheld_read", .string, false, some ["complete", "unread", "row_unreadable", "row_twice"], .value, none, none⟩, ⟨"field_identity", .string, false, some ["complete", "unknown", "unread"], .value, none, none⟩, ⟨"status_class", .string, false, some ["405", "501", "error", "other", "unread"], .value, none, none⟩, ⟨"policy_status", .string, false, some ["observed", "not_observed", "unread"], .value, none, none⟩, ⟨"scheme", .string, false, some ["https", "http", "unread"], .value, none, none⟩, ⟨"sts_read", .string, false, some ["listed", "unread", "item_unreadable"], .value, none, none⟩, ⟨"count", .string, false, some ["none", "one", "several", "unread"], .value, none, none⟩, ⟨"observed_count", .string, false, some ["none", "one", "several", "unread"], .value, none, none⟩, ⟨"representation", .string, false, some ["some", "none", "unread"], .value, none, none⟩, ⟨"not_observed", .string, false, some ["some", "none", "unread"], .value, none, none⟩, ⟨"invalid", .string, false, some ["some", "none", "unread"], .value, none, none⟩, ⟨"unknown", .string, false, some ["some", "none", "unread"], .value, none, none⟩, ⟨"syntax_unread", .string, false, some ["some", "none", "unread"], .value, none, none⟩, ⟨"observed_invalid", .string, false, some ["some", "none", "unread"], .value, none, none⟩, ⟨"sts_fields", .string, false, some ["none_named", "each_listed", "one_unlisted", "unread"], .value, none, none⟩, ⟨"collector_generation", .string, false, none, .value, none, none⟩], none⟩]

/-- KINDS.answers.json's kinds. -/
def answerKinds : List KindDecl :=
  [
    ⟨"hoa.hsts_admission", [⟨"file", .string, true, some ["http_facts", "collection_sidecar"], .identity, none, none⟩, ⟨"area", .string, false, some ["m4"], .identity, none, none⟩, ⟨"check", .string, false, some ["admission"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "deviates", "representation", "not_observed", "collector_cannot_tell_cause", "missing_baseline", "needs_intent", "vacuous", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"hoa.hsts_document", [⟨"doc", .string, true, some ["bundle"], .identity, none, none⟩, ⟨"area", .string, false, some ["m4"], .identity, none, none⟩, ⟨"check", .string, false, some ["coverage"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "deviates", "representation", "not_observed", "collector_cannot_tell_cause", "missing_baseline", "needs_intent", "vacuous", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"hoa.hsts_endpoint", [⟨"endpoint", .string, true, none, .identity, none, none⟩, ⟨"area", .string, false, some ["m4"], .identity, none, none⟩, ⟨"obligation", .string, false, some ["HTTP-HSTS-PRESENT"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "deviates", "representation", "not_observed", "collector_cannot_tell_cause", "missing_baseline", "needs_intent", "vacuous", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"hoa.hsts_fold_part", [⟨"part", .string, false, some ["admission", "doc", "line"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "deviates", "representation", "not_observed", "collector_cannot_tell_cause", "missing_baseline", "needs_intent", "vacuous", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"hoa.hsts_obligation", [⟨"obligation", .string, false, some ["HTTP-HSTS-PRESENT"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "deviates", "representation", "not_observed", "collector_cannot_tell_cause", "missing_baseline", "needs_intent", "vacuous", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩]

/-- The member lookups the two kinds files declare. -/
def members : List Member :=
  [
    ⟨"ho.sts_syntax", ["endpoint"], "sts_held", "ho.withheld", [(.operand "endpoint", "endpoint"), (.literal (.str "allowlisted.strict-transport-security"), "name"), (.literal (.str "not_read"), "how")], "withheld", "none_withheld", .at "withheld_read" "complete"⟩,
    ⟨"ho.sts_syntax", ["endpoint"], "any_unknown", "ho.withheld", [(.operand "endpoint", "endpoint"), (.literal (.str "unknown"), "name")], "found_unknown", "none_unknown", .at "withheld_read" "complete"⟩]

/-- Every lookup the two kinds files declare: a membership, a copy or a count. -/
def lookups : List Lookup :=
  [
    .member ⟨"ho.sts_syntax", ["endpoint"], "sts_held", "ho.withheld", [(.operand "endpoint", "endpoint"), (.literal (.str "allowlisted.strict-transport-security"), "name"), (.literal (.str "not_read"), "how")], "withheld", "none_withheld", .at "withheld_read" "complete"⟩,
    .member ⟨"ho.sts_syntax", ["endpoint"], "any_unknown", "ho.withheld", [(.operand "endpoint", "endpoint"), (.literal (.str "unknown"), "name")], "found_unknown", "none_unknown", .at "withheld_read" "complete"⟩]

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
    ⟨"not_observed", some .notEstablished, none⟩,
    ⟨"collector_cannot_tell_cause", some .notEstablished, none⟩,
    ⟨"missing_baseline", some .notEstablished, none⟩,
    ⟨"needs_intent", some .notEstablished, none⟩,
    ⟨"vacuous", some .notEstablished, none⟩,
    ⟨"no_case", none, none⟩]
  order := ["fails", "deviates", "representation", "not_observed", "collector_cannot_tell_cause", "missing_baseline", "needs_intent", "vacuous", "holds", "no_case"]

/-- WORDS.json's answer kinds, each with its stamp fields and their literals. -/
def answerStamps : List (String × List (String × List String)) :=
  [
    ("hoa.hsts_admission", [("area", ["m4"]), ("check", ["admission"])]),
    ("hoa.hsts_document", [("area", ["m4"]), ("check", ["coverage"])]),
    ("hoa.hsts_obligation", [("obligation", ["HTTP-HSTS-PRESENT"])]),
    ("hoa.hsts_endpoint", [("area", ["m4"]), ("obligation", ["HTTP-HSTS-PRESENT"])]),
    ("hoa.hsts_fold_part", [("part", ["admission", "doc", "line"])])]

end Assure.HttpObservedStrictTransportSecurityRules
