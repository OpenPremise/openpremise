import profiles.RuleSetLookups
import profiles.RuleSetGaps
import grammar.OpsFold

/-! A profile group's rule set of the fourteenth operator as a term in the operator model's own types: the
print of tools/profile_rules_lean.py over the group's four files RULES.json, KINDS.maker.json,
KINDS.answers.json and WORDS.json, whose sha256 `source` holds. No line of this file is written by hand, and
it holds no theorem. What the term carries of the four files and what it leaves out is the program's own
text. -/

namespace Assure.HttpObservedFramingCookieRules

open Assure.Vocab Assure.Ops Assure.RuleSet

/-- The four files this term is the print of, each with the sha256 of its bytes. -/
def source : List (String × String) :=
  [
    ("RULES.json", "57c6c2fbd87ce569e8cf5e454d8deae584028871962a31f1570aed9b53054022"),
    ("KINDS.maker.json", "8423478b8bd12425934c286c9298db5104a627e5427dab593c13ff60d9b60c7c"),
    ("KINDS.answers.json", "dbc8a05ffcbaed3e84f80aaf7446a95a8f2cf78212da38b59acecbfb02bfccad"),
    ("WORDS.json", "ef2844b630ff96b05e1cd2b53734451cc3ed61a0dea7f1c0443964ab1c6869f4")]

/-- RULES.json, row 0. -/
def rule0 : EachRule where
  row :=
    { rule_id := "framing_cl_te", profile := "http-observed", schema_version := 1, phase := .parseBinding,
      priority := 0, source_order := 2, input_kind := ["ho.framing"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 16, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "hoa.framing_cl_te", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["ho.framing", "ho.framing"]
  relation := "ho.framing"
  order := .source
  keys := [⟨⟨"endpoint"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.member, ⟨"records_read"⟩, "", ["unread", "item_unreadable", "id_twice", "not_selected"], none⟩], .selection, some "not_observed"⟩,
    ⟨2, [⟨.literal, ⟨"record"⟩, "endpoints_not_read", [], none⟩], .selection, some "not_observed"⟩,
    ⟨3, [⟨.literal, ⟨"capture"⟩, "endpoints_not_read", [], none⟩], .selection, some "not_observed"⟩,
    ⟨4, [⟨.literal, ⟨"record"⟩, "absent", [], none⟩], .selection, some "not_observed"⟩,
    ⟨5, [⟨.literal, ⟨"capture"⟩, "no_record", [], none⟩], .selection, some "not_observed"⟩,
    ⟨6, [⟨.literal, ⟨"cl_observed"⟩, "some", [], none⟩, ⟨.literal, ⟨"te_observed"⟩, "some", [], none⟩], .selection, some "fails"⟩,
    ⟨7, [⟨.literal, ⟨"cl_te"⟩, "true", [], none⟩, ⟨.literal, ⟨"capture"⟩, "observed", [], none⟩, ⟨.literal, ⟨"head_word"⟩, "complete", [], none⟩, ⟨.literal, ⟨"header_coverage"⟩, "complete", [], none⟩, ⟨.literal, ⟨"field_identity"⟩, "complete", [], none⟩, ⟨.literal, ⟨"withheld_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"any_unknown"⟩, "none_unknown", [], none⟩], .selection, some "fails"⟩,
    ⟨8, [⟨.member, ⟨"capture"⟩, "", ["not_observed", "other"], none⟩], .selection, some "not_observed"⟩,
    ⟨9, [⟨.member, ⟨"head_word"⟩, "", ["not_complete", "unread"], none⟩], .selection, some "not_observed"⟩,
    ⟨10, [⟨.member, ⟨"header_coverage"⟩, "", ["unknown", "unread"], none⟩], .selection, some "not_observed"⟩,
    ⟨11, [⟨.member, ⟨"field_identity"⟩, "", ["unknown", "unread"], none⟩], .selection, some "not_observed"⟩,
    ⟨12, [⟨.member, ⟨"withheld_read"⟩, "", ["unread", "row_unreadable", "row_twice"], none⟩], .selection, some "not_observed"⟩,
    ⟨13, [⟨.literal, ⟨"any_unknown"⟩, "found_unknown", [], none⟩], .selection, some "not_observed"⟩,
    ⟨14, [⟨.literal, ⟨"status_word"⟩, "unread", [], none⟩], .selection, some "not_observed"⟩,
    ⟨15, [⟨.member, ⟨"cl_read"⟩, "", ["unread", "item_unreadable"], none⟩], .selection, some "not_observed"⟩,
    ⟨16, [⟨.literal, ⟨"cl_fields"⟩, "unread", [], none⟩], .selection, some "not_observed"⟩,
    ⟨17, [⟨.member, ⟨"te_read"⟩, "", ["unread", "item_unreadable"], none⟩], .selection, some "not_observed"⟩,
    ⟨18, [⟨.literal, ⟨"te_fields"⟩, "unread", [], none⟩], .selection, some "not_observed"⟩,
    ⟨19, [⟨.literal, ⟨"cl_held"⟩, "withheld", [], none⟩], .selection, some "not_observed"⟩,
    ⟨20, [⟨.literal, ⟨"te_held"⟩, "withheld", [], none⟩], .selection, some "not_observed"⟩,
    ⟨21, [⟨.literal, ⟨"cl_fields"⟩, "one_unlisted", [], none⟩], .selection, some "not_observed"⟩,
    ⟨22, [⟨.literal, ⟨"te_fields"⟩, "one_unlisted", [], none⟩], .selection, some "not_observed"⟩,
    ⟨23, [⟨.literal, ⟨"cl_representation"⟩, "some", [], none⟩], .selection, some "representation"⟩,
    ⟨24, [⟨.literal, ⟨"te_representation"⟩, "some", [], none⟩], .selection, some "representation"⟩,
    ⟨25, [⟨.literal, ⟨"cl_not_observed"⟩, "some", [], none⟩], .selection, some "not_observed"⟩,
    ⟨26, [⟨.literal, ⟨"te_not_observed"⟩, "some", [], none⟩], .selection, some "not_observed"⟩,
    ⟨27, [⟨.literal, ⟨"records_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"record"⟩, "present", [], none⟩, ⟨.literal, ⟨"capture"⟩, "observed", [], none⟩, ⟨.literal, ⟨"head_word"⟩, "complete", [], none⟩, ⟨.literal, ⟨"header_coverage"⟩, "complete", [], none⟩, ⟨.literal, ⟨"field_identity"⟩, "complete", [], none⟩, ⟨.literal, ⟨"withheld_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"any_unknown"⟩, "none_unknown", [], none⟩, ⟨.member, ⟨"status_word"⟩, "", ["informational", "no_content", "other"], none⟩, ⟨.literal, ⟨"cl_read"⟩, "listed", [], none⟩, ⟨.member, ⟨"cl_fields"⟩, "", ["none_named", "each_listed"], none⟩, ⟨.literal, ⟨"cl_held"⟩, "none_withheld", [], none⟩, ⟨.literal, ⟨"cl_representation"⟩, "none", [], none⟩, ⟨.literal, ⟨"cl_not_observed"⟩, "none", [], none⟩, ⟨.literal, ⟨"te_read"⟩, "listed", [], none⟩, ⟨.member, ⟨"te_fields"⟩, "", ["none_named", "each_listed"], none⟩, ⟨.literal, ⟨"te_held"⟩, "none_withheld", [], none⟩, ⟨.literal, ⟨"te_representation"⟩, "none", [], none⟩, ⟨.literal, ⟨"te_not_observed"⟩, "none", [], none⟩, ⟨.literal, ⟨"cl_te"⟩, "false", [], none⟩, ⟨.literal, ⟨"cl_observed"⟩, "none", [], none⟩], .selection, some "holds"⟩,
    ⟨28, [⟨.literal, ⟨"records_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"record"⟩, "present", [], none⟩, ⟨.literal, ⟨"capture"⟩, "observed", [], none⟩, ⟨.literal, ⟨"head_word"⟩, "complete", [], none⟩, ⟨.literal, ⟨"header_coverage"⟩, "complete", [], none⟩, ⟨.literal, ⟨"field_identity"⟩, "complete", [], none⟩, ⟨.literal, ⟨"withheld_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"any_unknown"⟩, "none_unknown", [], none⟩, ⟨.member, ⟨"status_word"⟩, "", ["informational", "no_content", "other"], none⟩, ⟨.literal, ⟨"cl_read"⟩, "listed", [], none⟩, ⟨.member, ⟨"cl_fields"⟩, "", ["none_named", "each_listed"], none⟩, ⟨.literal, ⟨"cl_held"⟩, "none_withheld", [], none⟩, ⟨.literal, ⟨"cl_representation"⟩, "none", [], none⟩, ⟨.literal, ⟨"cl_not_observed"⟩, "none", [], none⟩, ⟨.literal, ⟨"te_read"⟩, "listed", [], none⟩, ⟨.member, ⟨"te_fields"⟩, "", ["none_named", "each_listed"], none⟩, ⟨.literal, ⟨"te_held"⟩, "none_withheld", [], none⟩, ⟨.literal, ⟨"te_representation"⟩, "none", [], none⟩, ⟨.literal, ⟨"te_not_observed"⟩, "none", [], none⟩, ⟨.literal, ⟨"cl_te"⟩, "false", [], none⟩, ⟨.literal, ⟨"te_observed"⟩, "none", [], none⟩], .selection, some "holds"⟩,
    ⟨29, [], .selection, some "not_observed"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "m1"⟩, ⟨⟨"obligation"⟩, none, some "HTTP-FRAMING-CL-TE"⟩]⟩
  expects := []
  cap := 16

/-- RULES.json, row 1. -/
def rule1 : EachRule where
  row :=
    { rule_id := "framing_te_status", profile := "http-observed", schema_version := 1, phase := .parseBinding,
      priority := 0, source_order := 3, input_kind := ["ho.framing"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 16, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "hoa.framing_te_status", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["ho.framing", "ho.framing"]
  relation := "ho.framing"
  order := .source
  keys := [⟨⟨"endpoint"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.member, ⟨"records_read"⟩, "", ["unread", "item_unreadable", "id_twice", "not_selected"], none⟩], .selection, some "not_observed"⟩,
    ⟨2, [⟨.literal, ⟨"record"⟩, "endpoints_not_read", [], none⟩], .selection, some "not_observed"⟩,
    ⟨3, [⟨.literal, ⟨"capture"⟩, "endpoints_not_read", [], none⟩], .selection, some "not_observed"⟩,
    ⟨4, [⟨.literal, ⟨"record"⟩, "absent", [], none⟩], .selection, some "not_observed"⟩,
    ⟨5, [⟨.literal, ⟨"capture"⟩, "no_record", [], none⟩], .selection, some "not_observed"⟩,
    ⟨6, [⟨.literal, ⟨"te_observed"⟩, "some", [], none⟩, ⟨.member, ⟨"status_word"⟩, "", ["informational", "no_content"], none⟩], .selection, some "fails"⟩,
    ⟨7, [⟨.member, ⟨"capture"⟩, "", ["not_observed", "other"], none⟩], .selection, some "not_observed"⟩,
    ⟨8, [⟨.member, ⟨"head_word"⟩, "", ["not_complete", "unread"], none⟩], .selection, some "not_observed"⟩,
    ⟨9, [⟨.member, ⟨"header_coverage"⟩, "", ["unknown", "unread"], none⟩], .selection, some "not_observed"⟩,
    ⟨10, [⟨.member, ⟨"field_identity"⟩, "", ["unknown", "unread"], none⟩], .selection, some "not_observed"⟩,
    ⟨11, [⟨.member, ⟨"withheld_read"⟩, "", ["unread", "row_unreadable", "row_twice"], none⟩], .selection, some "not_observed"⟩,
    ⟨12, [⟨.literal, ⟨"any_unknown"⟩, "found_unknown", [], none⟩], .selection, some "not_observed"⟩,
    ⟨13, [⟨.literal, ⟨"status_word"⟩, "unread", [], none⟩], .selection, some "not_observed"⟩,
    ⟨14, [⟨.member, ⟨"cl_read"⟩, "", ["unread", "item_unreadable"], none⟩], .selection, some "not_observed"⟩,
    ⟨15, [⟨.literal, ⟨"cl_fields"⟩, "unread", [], none⟩], .selection, some "not_observed"⟩,
    ⟨16, [⟨.member, ⟨"te_read"⟩, "", ["unread", "item_unreadable"], none⟩], .selection, some "not_observed"⟩,
    ⟨17, [⟨.literal, ⟨"te_fields"⟩, "unread", [], none⟩], .selection, some "not_observed"⟩,
    ⟨18, [⟨.literal, ⟨"cl_held"⟩, "withheld", [], none⟩], .selection, some "not_observed"⟩,
    ⟨19, [⟨.literal, ⟨"te_held"⟩, "withheld", [], none⟩], .selection, some "not_observed"⟩,
    ⟨20, [⟨.literal, ⟨"cl_fields"⟩, "one_unlisted", [], none⟩], .selection, some "not_observed"⟩,
    ⟨21, [⟨.literal, ⟨"te_fields"⟩, "one_unlisted", [], none⟩], .selection, some "not_observed"⟩,
    ⟨22, [⟨.literal, ⟨"cl_representation"⟩, "some", [], none⟩], .selection, some "representation"⟩,
    ⟨23, [⟨.literal, ⟨"te_representation"⟩, "some", [], none⟩], .selection, some "representation"⟩,
    ⟨24, [⟨.literal, ⟨"cl_not_observed"⟩, "some", [], none⟩], .selection, some "not_observed"⟩,
    ⟨25, [⟨.literal, ⟨"te_not_observed"⟩, "some", [], none⟩], .selection, some "not_observed"⟩,
    ⟨26, [⟨.literal, ⟨"records_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"record"⟩, "present", [], none⟩, ⟨.literal, ⟨"capture"⟩, "observed", [], none⟩, ⟨.literal, ⟨"head_word"⟩, "complete", [], none⟩, ⟨.literal, ⟨"header_coverage"⟩, "complete", [], none⟩, ⟨.literal, ⟨"field_identity"⟩, "complete", [], none⟩, ⟨.literal, ⟨"withheld_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"any_unknown"⟩, "none_unknown", [], none⟩, ⟨.member, ⟨"status_word"⟩, "", ["informational", "no_content", "other"], none⟩, ⟨.literal, ⟨"cl_read"⟩, "listed", [], none⟩, ⟨.member, ⟨"cl_fields"⟩, "", ["none_named", "each_listed"], none⟩, ⟨.literal, ⟨"cl_held"⟩, "none_withheld", [], none⟩, ⟨.literal, ⟨"cl_representation"⟩, "none", [], none⟩, ⟨.literal, ⟨"cl_not_observed"⟩, "none", [], none⟩, ⟨.literal, ⟨"te_read"⟩, "listed", [], none⟩, ⟨.member, ⟨"te_fields"⟩, "", ["none_named", "each_listed"], none⟩, ⟨.literal, ⟨"te_held"⟩, "none_withheld", [], none⟩, ⟨.literal, ⟨"te_representation"⟩, "none", [], none⟩, ⟨.literal, ⟨"te_not_observed"⟩, "none", [], none⟩, ⟨.literal, ⟨"te_observed"⟩, "none", [], none⟩], .selection, some "holds"⟩,
    ⟨27, [⟨.literal, ⟨"records_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"record"⟩, "present", [], none⟩, ⟨.literal, ⟨"capture"⟩, "observed", [], none⟩, ⟨.literal, ⟨"head_word"⟩, "complete", [], none⟩, ⟨.literal, ⟨"header_coverage"⟩, "complete", [], none⟩, ⟨.literal, ⟨"field_identity"⟩, "complete", [], none⟩, ⟨.literal, ⟨"withheld_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"any_unknown"⟩, "none_unknown", [], none⟩, ⟨.member, ⟨"status_word"⟩, "", ["informational", "no_content", "other"], none⟩, ⟨.literal, ⟨"cl_read"⟩, "listed", [], none⟩, ⟨.member, ⟨"cl_fields"⟩, "", ["none_named", "each_listed"], none⟩, ⟨.literal, ⟨"cl_held"⟩, "none_withheld", [], none⟩, ⟨.literal, ⟨"cl_representation"⟩, "none", [], none⟩, ⟨.literal, ⟨"cl_not_observed"⟩, "none", [], none⟩, ⟨.literal, ⟨"te_read"⟩, "listed", [], none⟩, ⟨.member, ⟨"te_fields"⟩, "", ["none_named", "each_listed"], none⟩, ⟨.literal, ⟨"te_held"⟩, "none_withheld", [], none⟩, ⟨.literal, ⟨"te_representation"⟩, "none", [], none⟩, ⟨.literal, ⟨"te_not_observed"⟩, "none", [], none⟩, ⟨.literal, ⟨"status_word"⟩, "other", [], none⟩], .selection, some "holds"⟩,
    ⟨28, [], .selection, some "not_observed"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "m1"⟩, ⟨⟨"obligation"⟩, none, some "HTTP-FRAMING-TE-STATUS"⟩]⟩
  expects := []
  cap := 16

/-- RULES.json, row 2. -/
def rule2 : EachRule where
  row :=
    { rule_id := "framing_cl_status", profile := "http-observed", schema_version := 1, phase := .parseBinding,
      priority := 0, source_order := 4, input_kind := ["ho.framing"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 16, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "hoa.framing_cl_status", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["ho.framing", "ho.framing"]
  relation := "ho.framing"
  order := .source
  keys := [⟨⟨"endpoint"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.member, ⟨"records_read"⟩, "", ["unread", "item_unreadable", "id_twice", "not_selected"], none⟩], .selection, some "not_observed"⟩,
    ⟨2, [⟨.literal, ⟨"record"⟩, "endpoints_not_read", [], none⟩], .selection, some "not_observed"⟩,
    ⟨3, [⟨.literal, ⟨"capture"⟩, "endpoints_not_read", [], none⟩], .selection, some "not_observed"⟩,
    ⟨4, [⟨.literal, ⟨"record"⟩, "absent", [], none⟩], .selection, some "not_observed"⟩,
    ⟨5, [⟨.literal, ⟨"capture"⟩, "no_record", [], none⟩], .selection, some "not_observed"⟩,
    ⟨6, [⟨.literal, ⟨"cl_observed"⟩, "some", [], none⟩, ⟨.member, ⟨"status_word"⟩, "", ["informational", "no_content"], none⟩], .selection, some "fails"⟩,
    ⟨7, [⟨.member, ⟨"capture"⟩, "", ["not_observed", "other"], none⟩], .selection, some "not_observed"⟩,
    ⟨8, [⟨.member, ⟨"head_word"⟩, "", ["not_complete", "unread"], none⟩], .selection, some "not_observed"⟩,
    ⟨9, [⟨.member, ⟨"header_coverage"⟩, "", ["unknown", "unread"], none⟩], .selection, some "not_observed"⟩,
    ⟨10, [⟨.member, ⟨"field_identity"⟩, "", ["unknown", "unread"], none⟩], .selection, some "not_observed"⟩,
    ⟨11, [⟨.member, ⟨"withheld_read"⟩, "", ["unread", "row_unreadable", "row_twice"], none⟩], .selection, some "not_observed"⟩,
    ⟨12, [⟨.literal, ⟨"any_unknown"⟩, "found_unknown", [], none⟩], .selection, some "not_observed"⟩,
    ⟨13, [⟨.literal, ⟨"status_word"⟩, "unread", [], none⟩], .selection, some "not_observed"⟩,
    ⟨14, [⟨.member, ⟨"cl_read"⟩, "", ["unread", "item_unreadable"], none⟩], .selection, some "not_observed"⟩,
    ⟨15, [⟨.literal, ⟨"cl_fields"⟩, "unread", [], none⟩], .selection, some "not_observed"⟩,
    ⟨16, [⟨.member, ⟨"te_read"⟩, "", ["unread", "item_unreadable"], none⟩], .selection, some "not_observed"⟩,
    ⟨17, [⟨.literal, ⟨"te_fields"⟩, "unread", [], none⟩], .selection, some "not_observed"⟩,
    ⟨18, [⟨.literal, ⟨"cl_held"⟩, "withheld", [], none⟩], .selection, some "not_observed"⟩,
    ⟨19, [⟨.literal, ⟨"te_held"⟩, "withheld", [], none⟩], .selection, some "not_observed"⟩,
    ⟨20, [⟨.literal, ⟨"cl_fields"⟩, "one_unlisted", [], none⟩], .selection, some "not_observed"⟩,
    ⟨21, [⟨.literal, ⟨"te_fields"⟩, "one_unlisted", [], none⟩], .selection, some "not_observed"⟩,
    ⟨22, [⟨.literal, ⟨"cl_representation"⟩, "some", [], none⟩], .selection, some "representation"⟩,
    ⟨23, [⟨.literal, ⟨"te_representation"⟩, "some", [], none⟩], .selection, some "representation"⟩,
    ⟨24, [⟨.literal, ⟨"cl_not_observed"⟩, "some", [], none⟩], .selection, some "not_observed"⟩,
    ⟨25, [⟨.literal, ⟨"te_not_observed"⟩, "some", [], none⟩], .selection, some "not_observed"⟩,
    ⟨26, [⟨.literal, ⟨"records_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"record"⟩, "present", [], none⟩, ⟨.literal, ⟨"capture"⟩, "observed", [], none⟩, ⟨.literal, ⟨"head_word"⟩, "complete", [], none⟩, ⟨.literal, ⟨"header_coverage"⟩, "complete", [], none⟩, ⟨.literal, ⟨"field_identity"⟩, "complete", [], none⟩, ⟨.literal, ⟨"withheld_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"any_unknown"⟩, "none_unknown", [], none⟩, ⟨.member, ⟨"status_word"⟩, "", ["informational", "no_content", "other"], none⟩, ⟨.literal, ⟨"cl_read"⟩, "listed", [], none⟩, ⟨.member, ⟨"cl_fields"⟩, "", ["none_named", "each_listed"], none⟩, ⟨.literal, ⟨"cl_held"⟩, "none_withheld", [], none⟩, ⟨.literal, ⟨"cl_representation"⟩, "none", [], none⟩, ⟨.literal, ⟨"cl_not_observed"⟩, "none", [], none⟩, ⟨.literal, ⟨"te_read"⟩, "listed", [], none⟩, ⟨.member, ⟨"te_fields"⟩, "", ["none_named", "each_listed"], none⟩, ⟨.literal, ⟨"te_held"⟩, "none_withheld", [], none⟩, ⟨.literal, ⟨"te_representation"⟩, "none", [], none⟩, ⟨.literal, ⟨"te_not_observed"⟩, "none", [], none⟩, ⟨.literal, ⟨"cl_observed"⟩, "none", [], none⟩], .selection, some "holds"⟩,
    ⟨27, [⟨.literal, ⟨"records_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"record"⟩, "present", [], none⟩, ⟨.literal, ⟨"capture"⟩, "observed", [], none⟩, ⟨.literal, ⟨"head_word"⟩, "complete", [], none⟩, ⟨.literal, ⟨"header_coverage"⟩, "complete", [], none⟩, ⟨.literal, ⟨"field_identity"⟩, "complete", [], none⟩, ⟨.literal, ⟨"withheld_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"any_unknown"⟩, "none_unknown", [], none⟩, ⟨.member, ⟨"status_word"⟩, "", ["informational", "no_content", "other"], none⟩, ⟨.literal, ⟨"cl_read"⟩, "listed", [], none⟩, ⟨.member, ⟨"cl_fields"⟩, "", ["none_named", "each_listed"], none⟩, ⟨.literal, ⟨"cl_held"⟩, "none_withheld", [], none⟩, ⟨.literal, ⟨"cl_representation"⟩, "none", [], none⟩, ⟨.literal, ⟨"cl_not_observed"⟩, "none", [], none⟩, ⟨.literal, ⟨"te_read"⟩, "listed", [], none⟩, ⟨.member, ⟨"te_fields"⟩, "", ["none_named", "each_listed"], none⟩, ⟨.literal, ⟨"te_held"⟩, "none_withheld", [], none⟩, ⟨.literal, ⟨"te_representation"⟩, "none", [], none⟩, ⟨.literal, ⟨"te_not_observed"⟩, "none", [], none⟩, ⟨.literal, ⟨"status_word"⟩, "other", [], none⟩], .selection, some "holds"⟩,
    ⟨28, [], .selection, some "not_observed"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "m1"⟩, ⟨⟨"obligation"⟩, none, some "HTTP-FRAMING-CL-STATUS"⟩]⟩
  expects := []
  cap := 16

/-- RULES.json, row 3. -/
def rule3 : EachRule where
  row :=
    { rule_id := "no_set_cookie", profile := "http-observed", schema_version := 1, phase := .parseBinding,
      priority := 0, source_order := 5, input_kind := ["ho.cookie_doc"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 16, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "hoa.no_set_cookie", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["ho.cookie_doc", "ho.cookie_doc"]
  relation := "ho.cookie_doc"
  order := .source
  keys := [⟨⟨"endpoint"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.member, ⟨"records_read"⟩, "", ["unread", "item_unreadable", "id_twice", "not_selected"], none⟩], .selection, some "not_observed"⟩,
    ⟨2, [⟨.literal, ⟨"record"⟩, "endpoints_not_read", [], none⟩], .selection, some "not_observed"⟩,
    ⟨3, [⟨.literal, ⟨"capture"⟩, "endpoints_not_read", [], none⟩], .selection, some "not_observed"⟩,
    ⟨4, [⟨.literal, ⟨"record"⟩, "absent", [], none⟩], .selection, some "not_observed"⟩,
    ⟨5, [⟨.literal, ⟨"capture"⟩, "no_record", [], none⟩], .selection, some "not_observed"⟩,
    ⟨6, [⟨.member, ⟨"status_code"⟩, "", ["405", "501", "unread"], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.member, ⟨"policy_status"⟩, "", ["not_observed", "unread"], none⟩], .selection, some "not_observed"⟩,
    ⟨8, [⟨.member, ⟨"capture"⟩, "", ["not_observed", "other"], none⟩], .selection, some "not_observed"⟩,
    ⟨9, [⟨.member, ⟨"head_word"⟩, "", ["not_complete", "unread"], none⟩], .selection, some "not_observed"⟩,
    ⟨10, [⟨.member, ⟨"header_coverage"⟩, "", ["unknown", "unread"], none⟩], .selection, some "not_observed"⟩,
    ⟨11, [⟨.member, ⟨"field_identity"⟩, "", ["unknown", "unread"], none⟩], .selection, some "not_observed"⟩,
    ⟨12, [⟨.member, ⟨"withheld_read"⟩, "", ["unread", "row_unreadable", "row_twice"], none⟩], .selection, some "not_observed"⟩,
    ⟨13, [⟨.literal, ⟨"any_unknown"⟩, "found_unknown", [], none⟩], .selection, some "not_observed"⟩,
    ⟨14, [⟨.member, ⟨"cookie_coverage"⟩, "", ["unknown", "unread"], none⟩], .selection, some "not_observed"⟩,
    ⟨15, [⟨.member, ⟨"cookies_read"⟩, "", ["unread", "item_unreadable"], none⟩], .selection, some "not_observed"⟩,
    ⟨16, [⟨.literal, ⟨"ck_fields"⟩, "unread", [], none⟩], .selection, some "not_observed"⟩,
    ⟨17, [⟨.literal, ⟨"cookie_count"⟩, "unread", [], none⟩], .selection, some "not_observed"⟩,
    ⟨18, [⟨.literal, ⟨"records_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"record"⟩, "present", [], none⟩, ⟨.literal, ⟨"capture"⟩, "observed", [], none⟩, ⟨.literal, ⟨"head_word"⟩, "complete", [], none⟩, ⟨.literal, ⟨"header_coverage"⟩, "complete", [], none⟩, ⟨.literal, ⟨"field_identity"⟩, "complete", [], none⟩, ⟨.literal, ⟨"withheld_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"any_unknown"⟩, "none_unknown", [], none⟩, ⟨.literal, ⟨"status_code"⟩, "other", [], none⟩, ⟨.literal, ⟨"policy_status"⟩, "observed", [], none⟩, ⟨.literal, ⟨"cookie_coverage"⟩, "complete", [], none⟩, ⟨.literal, ⟨"cookies_read"⟩, "listed", [], none⟩, ⟨.literal, ⟨"cookie_count"⟩, "some", [], none⟩], .selection, some "deviates"⟩,
    ⟨19, [⟨.literal, ⟨"sc_held"⟩, "withheld", [], none⟩], .selection, some "not_observed"⟩,
    ⟨20, [⟨.literal, ⟨"ck_fields"⟩, "one_unlisted", [], none⟩], .selection, some "not_observed"⟩,
    ⟨21, [⟨.literal, ⟨"records_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"record"⟩, "present", [], none⟩, ⟨.literal, ⟨"capture"⟩, "observed", [], none⟩, ⟨.literal, ⟨"head_word"⟩, "complete", [], none⟩, ⟨.literal, ⟨"header_coverage"⟩, "complete", [], none⟩, ⟨.literal, ⟨"field_identity"⟩, "complete", [], none⟩, ⟨.literal, ⟨"withheld_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"any_unknown"⟩, "none_unknown", [], none⟩, ⟨.literal, ⟨"status_code"⟩, "other", [], none⟩, ⟨.literal, ⟨"policy_status"⟩, "observed", [], none⟩, ⟨.literal, ⟨"cookie_coverage"⟩, "complete", [], none⟩, ⟨.literal, ⟨"cookies_read"⟩, "listed", [], none⟩, ⟨.literal, ⟨"cookie_count"⟩, "none", [], none⟩, ⟨.literal, ⟨"ck_fields"⟩, "none_named", [], none⟩, ⟨.literal, ⟨"sc_held"⟩, "none_withheld", [], none⟩], .selection, some "holds"⟩,
    ⟨22, [], .selection, some "not_observed"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "m5"⟩, ⟨⟨"obligation"⟩, none, some "HTTP-NO-SET-COOKIE"⟩]⟩
  expects := []
  cap := 16

/-- RULES.json, row 4. -/
def rule4 : EachRule where
  row :=
    { rule_id := "fold.http-framing-cl-te.admission", profile := "http-observed", schema_version := 1,
      phase := .parseBinding, priority := 1, source_order := 6, input_kind := ["hoa.admission_part"],
      bindings := ["over"], selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "hoa.fold_part_httpframingclte", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["hoa.admission_part", "hoa.admission_part"]
  relation := "hoa.admission_part"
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
  expects := [⟨"admission", [("area", "m4"), ("check", "admission")]⟩]
  cap := 64

/-- RULES.json, row 5. -/
def rule5 : EachRule where
  row :=
    { rule_id := "fold.http-framing-cl-te.doc", profile := "http-observed", schema_version := 1,
      phase := .parseBinding, priority := 1, source_order := 7, input_kind := ["hoa.doc_part"], bindings := ["over"],
      selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "hoa.fold_part_httpframingclte", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["hoa.doc_part", "hoa.doc_part"]
  relation := "hoa.doc_part"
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
  expects := [⟨"doc_coverage", [("area", "m4"), ("check", "coverage")]⟩]
  cap := 64

/-- RULES.json, row 6. -/
def rule6 : EachRule where
  row :=
    { rule_id := "fold.http-framing-cl-te.line", profile := "http-observed", schema_version := 1,
      phase := .parseBinding, priority := 1, source_order := 8, input_kind := ["hoa.framing_cl_te"],
      bindings := ["over"], selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "hoa.fold_part_httpframingclte", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["hoa.framing_cl_te", "hoa.framing_cl_te"]
  relation := "hoa.framing_cl_te"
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
  expects := [⟨"framing_cl_te", [("area", "m1"), ("obligation", "HTTP-FRAMING-CL-TE")]⟩]
  cap := 64

/-- RULES.json, row 7. -/
def rule7 : EachRule where
  row :=
    { rule_id := "fold.http-framing-te-status.admission", profile := "http-observed", schema_version := 1,
      phase := .parseBinding, priority := 1, source_order := 9, input_kind := ["hoa.admission_part"],
      bindings := ["over"], selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "hoa.fold_part_httpframingtestatus", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["hoa.admission_part", "hoa.admission_part"]
  relation := "hoa.admission_part"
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
  expects := [⟨"admission", [("area", "m4"), ("check", "admission")]⟩]
  cap := 64

/-- RULES.json, row 8. -/
def rule8 : EachRule where
  row :=
    { rule_id := "fold.http-framing-te-status.doc", profile := "http-observed", schema_version := 1,
      phase := .parseBinding, priority := 1, source_order := 10, input_kind := ["hoa.doc_part"], bindings := ["over"],
      selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "hoa.fold_part_httpframingtestatus", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["hoa.doc_part", "hoa.doc_part"]
  relation := "hoa.doc_part"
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
  expects := [⟨"doc_coverage", [("area", "m4"), ("check", "coverage")]⟩]
  cap := 64

/-- RULES.json, row 9. -/
def rule9 : EachRule where
  row :=
    { rule_id := "fold.http-framing-te-status.line", profile := "http-observed", schema_version := 1,
      phase := .parseBinding, priority := 1, source_order := 11, input_kind := ["hoa.framing_te_status"],
      bindings := ["over"], selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "hoa.fold_part_httpframingtestatus", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["hoa.framing_te_status", "hoa.framing_te_status"]
  relation := "hoa.framing_te_status"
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
  expects := [⟨"framing_te_status", [("area", "m1"), ("obligation", "HTTP-FRAMING-TE-STATUS")]⟩]
  cap := 64

/-- RULES.json, row 10. -/
def rule10 : EachRule where
  row :=
    { rule_id := "fold.http-framing-cl-status.admission", profile := "http-observed", schema_version := 1,
      phase := .parseBinding, priority := 1, source_order := 12, input_kind := ["hoa.admission_part"],
      bindings := ["over"], selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "hoa.fold_part_httpframingclstatus", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["hoa.admission_part", "hoa.admission_part"]
  relation := "hoa.admission_part"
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
  expects := [⟨"admission", [("area", "m4"), ("check", "admission")]⟩]
  cap := 64

/-- RULES.json, row 11. -/
def rule11 : EachRule where
  row :=
    { rule_id := "fold.http-framing-cl-status.doc", profile := "http-observed", schema_version := 1,
      phase := .parseBinding, priority := 1, source_order := 13, input_kind := ["hoa.doc_part"], bindings := ["over"],
      selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "hoa.fold_part_httpframingclstatus", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["hoa.doc_part", "hoa.doc_part"]
  relation := "hoa.doc_part"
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
  expects := [⟨"doc_coverage", [("area", "m4"), ("check", "coverage")]⟩]
  cap := 64

/-- RULES.json, row 12. -/
def rule12 : EachRule where
  row :=
    { rule_id := "fold.http-framing-cl-status.line", profile := "http-observed", schema_version := 1,
      phase := .parseBinding, priority := 1, source_order := 14, input_kind := ["hoa.framing_cl_status"],
      bindings := ["over"], selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "hoa.fold_part_httpframingclstatus", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["hoa.framing_cl_status", "hoa.framing_cl_status"]
  relation := "hoa.framing_cl_status"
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
  expects := [⟨"framing_cl_status", [("area", "m1"), ("obligation", "HTTP-FRAMING-CL-STATUS")]⟩]
  cap := 64

/-- RULES.json, row 13. -/
def rule13 : EachRule where
  row :=
    { rule_id := "fold.http-no-set-cookie.admission", profile := "http-observed", schema_version := 1,
      phase := .parseBinding, priority := 1, source_order := 15, input_kind := ["hoa.admission_part"],
      bindings := ["over"], selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "hoa.fold_part_httpnosetcookie", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["hoa.admission_part", "hoa.admission_part"]
  relation := "hoa.admission_part"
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
  expects := [⟨"admission", [("area", "m4"), ("check", "admission")]⟩]
  cap := 64

/-- RULES.json, row 14. -/
def rule14 : EachRule where
  row :=
    { rule_id := "fold.http-no-set-cookie.doc", profile := "http-observed", schema_version := 1,
      phase := .parseBinding, priority := 1, source_order := 16, input_kind := ["hoa.doc_part"], bindings := ["over"],
      selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "hoa.fold_part_httpnosetcookie", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["hoa.doc_part", "hoa.doc_part"]
  relation := "hoa.doc_part"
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
  expects := [⟨"doc_coverage", [("area", "m4"), ("check", "coverage")]⟩]
  cap := 64

/-- RULES.json, row 15. -/
def rule15 : EachRule where
  row :=
    { rule_id := "fold.http-no-set-cookie.line", profile := "http-observed", schema_version := 1,
      phase := .parseBinding, priority := 1, source_order := 17, input_kind := ["hoa.no_set_cookie"],
      bindings := ["over"], selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "hoa.fold_part_httpnosetcookie", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["hoa.no_set_cookie", "hoa.no_set_cookie"]
  relation := "hoa.no_set_cookie"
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
  expects := [⟨"no_set_cookie", [("area", "m5"), ("obligation", "HTTP-NO-SET-COOKIE")]⟩]
  cap := 64

/-- RULES.json, row 16. -/
def rule16 : EachRule where
  row :=
    { rule_id := "fold.http-framing-cl-te", profile := "http-observed", schema_version := 1, phase := .parseBinding,
      priority := 2, source_order := 18, input_kind := ["hoa.fold_part_httpframingclte"], bindings := ["over"],
      selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "hoa.obligation", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["hoa.fold_part_httpframingclte", "hoa.fold_part_httpframingclte"]
  relation := "hoa.fold_part_httpframingclte"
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
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "HTTP-FRAMING-CL-TE"⟩]⟩
  expects := [
    ⟨"fold.http-framing-cl-te.admission", [("part", "admission")]⟩,
    ⟨"fold.http-framing-cl-te.doc", [("part", "doc")]⟩,
    ⟨"fold.http-framing-cl-te.line", [("part", "line")]⟩]
  cap := 64

/-- RULES.json, row 17. -/
def rule17 : EachRule where
  row :=
    { rule_id := "fold.http-framing-te-status", profile := "http-observed", schema_version := 1,
      phase := .parseBinding, priority := 2, source_order := 19, input_kind := ["hoa.fold_part_httpframingtestatus"],
      bindings := ["over"], selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "hoa.obligation", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["hoa.fold_part_httpframingtestatus", "hoa.fold_part_httpframingtestatus"]
  relation := "hoa.fold_part_httpframingtestatus"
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
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "HTTP-FRAMING-TE-STATUS"⟩]⟩
  expects := [
    ⟨"fold.http-framing-te-status.admission", [("part", "admission")]⟩,
    ⟨"fold.http-framing-te-status.doc", [("part", "doc")]⟩,
    ⟨"fold.http-framing-te-status.line", [("part", "line")]⟩]
  cap := 64

/-- RULES.json, row 18. -/
def rule18 : EachRule where
  row :=
    { rule_id := "fold.http-framing-cl-status", profile := "http-observed", schema_version := 1,
      phase := .parseBinding, priority := 2, source_order := 20, input_kind := ["hoa.fold_part_httpframingclstatus"],
      bindings := ["over"], selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "hoa.obligation", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["hoa.fold_part_httpframingclstatus", "hoa.fold_part_httpframingclstatus"]
  relation := "hoa.fold_part_httpframingclstatus"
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
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "HTTP-FRAMING-CL-STATUS"⟩]⟩
  expects := [
    ⟨"fold.http-framing-cl-status.admission", [("part", "admission")]⟩,
    ⟨"fold.http-framing-cl-status.doc", [("part", "doc")]⟩,
    ⟨"fold.http-framing-cl-status.line", [("part", "line")]⟩]
  cap := 64

/-- RULES.json, row 19. -/
def rule19 : EachRule where
  row :=
    { rule_id := "fold.http-no-set-cookie", profile := "http-observed", schema_version := 1, phase := .parseBinding,
      priority := 2, source_order := 21, input_kind := ["hoa.fold_part_httpnosetcookie"], bindings := ["over"],
      selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "hoa.obligation", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["hoa.fold_part_httpnosetcookie", "hoa.fold_part_httpnosetcookie"]
  relation := "hoa.fold_part_httpnosetcookie"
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
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "HTTP-NO-SET-COOKIE"⟩]⟩
  expects := [
    ⟨"fold.http-no-set-cookie.admission", [("part", "admission")]⟩,
    ⟨"fold.http-no-set-cookie.doc", [("part", "doc")]⟩,
    ⟨"fold.http-no-set-cookie.line", [("part", "line")]⟩]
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
    rule19]

/-- KINDS.maker.json's kinds. -/
def makerKinds : List KindDecl :=
  [
    ⟨"ho.withheld", [⟨"endpoint", .string, false, none, .identity, none, none⟩, ⟨"line", .integer, false, none, .identity, none, none⟩, ⟨"name", .string, false, some ["unknown", "known_not_allowlisted", "allowlisted.content-length", "allowlisted.transfer-encoding", "allowlisted.location", "allowlisted.strict-transport-security", "allowlisted.content-security-policy", "allowlisted.content-security-policy-report-only", "allowlisted.x-content-type-options", "allowlisted.referrer-policy", "allowlisted.set-cookie", "allowlisted.cache-control"], .value, none, none⟩, ⟨"how", .string, false, some ["read_value_withheld", "not_read"], .value, none, none⟩], none⟩,
    ⟨"ho.framing", [⟨"endpoint", .string, false, none, .identity, none, none⟩, ⟨"records_read", .string, false, some ["complete", "unread", "item_unreadable", "id_twice", "not_selected"], .value, none, none⟩, ⟨"record", .string, false, some ["present", "absent", "endpoints_not_read"], .value, none, none⟩, ⟨"capture", .string, false, some ["observed", "not_observed", "other", "no_record", "endpoints_not_read"], .value, none, none⟩, ⟨"head_word", .string, false, some ["complete", "not_complete", "unread"], .value, none, none⟩, ⟨"header_coverage", .string, false, some ["complete", "unknown", "unread"], .value, none, none⟩, ⟨"withheld_read", .string, false, some ["complete", "unread", "row_unreadable", "row_twice"], .value, none, none⟩, ⟨"field_identity", .string, false, some ["complete", "unknown", "unread"], .value, none, none⟩, ⟨"status_word", .string, false, some ["informational", "no_content", "other", "unread"], .value, none, none⟩, ⟨"cl_te", .string, false, some ["true", "false", "null", "unread"], .value, none, none⟩, ⟨"cl_read", .string, false, some ["listed", "unread", "item_unreadable"], .value, none, none⟩, ⟨"cl_observed", .string, false, some ["some", "none", "unread"], .value, none, none⟩, ⟨"cl_representation", .string, false, some ["some", "none", "unread"], .value, none, none⟩, ⟨"cl_not_observed", .string, false, some ["some", "none", "unread"], .value, none, none⟩, ⟨"cl_fields", .string, false, some ["none_named", "each_listed", "one_unlisted", "unread"], .value, none, none⟩, ⟨"te_read", .string, false, some ["listed", "unread", "item_unreadable"], .value, none, none⟩, ⟨"te_observed", .string, false, some ["some", "none", "unread"], .value, none, none⟩, ⟨"te_representation", .string, false, some ["some", "none", "unread"], .value, none, none⟩, ⟨"te_not_observed", .string, false, some ["some", "none", "unread"], .value, none, none⟩, ⟨"te_fields", .string, false, some ["none_named", "each_listed", "one_unlisted", "unread"], .value, none, none⟩], none⟩,
    ⟨"ho.cookie_doc", [⟨"endpoint", .string, false, none, .identity, none, none⟩, ⟨"records_read", .string, false, some ["complete", "unread", "item_unreadable", "id_twice", "not_selected"], .value, none, none⟩, ⟨"record", .string, false, some ["present", "absent", "endpoints_not_read"], .value, none, none⟩, ⟨"capture", .string, false, some ["observed", "not_observed", "other", "no_record", "endpoints_not_read"], .value, none, none⟩, ⟨"head_word", .string, false, some ["complete", "not_complete", "unread"], .value, none, none⟩, ⟨"header_coverage", .string, false, some ["complete", "unknown", "unread"], .value, none, none⟩, ⟨"withheld_read", .string, false, some ["complete", "unread", "row_unreadable", "row_twice"], .value, none, none⟩, ⟨"field_identity", .string, false, some ["complete", "unknown", "unread"], .value, none, none⟩, ⟨"status_code", .string, false, some ["405", "501", "other", "unread"], .value, none, none⟩, ⟨"policy_status", .string, false, some ["observed", "not_observed", "unread"], .value, none, none⟩, ⟨"cookie_coverage", .string, false, some ["complete", "unknown", "unread"], .value, none, none⟩, ⟨"cookies_read", .string, false, some ["listed", "unread", "item_unreadable"], .value, none, none⟩, ⟨"cookie_count", .string, false, some ["none", "some", "unread"], .value, none, none⟩, ⟨"ck_observed", .string, false, some ["some", "none", "unread"], .value, none, none⟩, ⟨"ck_not_observed", .string, false, some ["some", "none", "unread"], .value, none, none⟩, ⟨"ck_pair_invalid", .string, false, some ["some", "none", "unread"], .value, none, none⟩, ⟨"ck_pair_unknown", .string, false, some ["some", "none", "unread"], .value, none, none⟩, ⟨"ck_pair_syntax", .string, false, some ["some", "none", "unread"], .value, none, none⟩, ⟨"ck_attribute_syntax", .string, false, some ["some", "none", "unread"], .value, none, none⟩, ⟨"ck_attribute_duplicate", .string, false, some ["some", "none", "unread"], .value, none, none⟩, ⟨"ck_fields", .string, false, some ["none_named", "each_listed", "one_unlisted", "unread"], .value, none, none⟩], none⟩]

/-- KINDS.answers.json's kinds. -/
def answerKinds : List KindDecl :=
  [
    ⟨"hoa.admission_part", [⟨"file", .string, true, some ["http_facts", "collection_sidecar"], .identity, none, none⟩, ⟨"area", .string, false, some ["m4"], .identity, none, none⟩, ⟨"check", .string, false, some ["admission"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "deviates", "representation", "not_observed", "collector_cannot_tell_cause", "missing_baseline", "needs_intent", "vacuous", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"hoa.doc_part", [⟨"doc", .string, true, some ["bundle"], .identity, none, none⟩, ⟨"area", .string, false, some ["m4"], .identity, none, none⟩, ⟨"check", .string, false, some ["coverage"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "deviates", "representation", "not_observed", "collector_cannot_tell_cause", "missing_baseline", "needs_intent", "vacuous", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"hoa.framing_cl_te", [⟨"endpoint", .string, true, none, .identity, none, none⟩, ⟨"area", .string, false, some ["m1"], .identity, none, none⟩, ⟨"obligation", .string, false, some ["HTTP-FRAMING-CL-TE"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "deviates", "representation", "not_observed", "collector_cannot_tell_cause", "missing_baseline", "needs_intent", "vacuous", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"hoa.framing_te_status", [⟨"endpoint", .string, true, none, .identity, none, none⟩, ⟨"area", .string, false, some ["m1"], .identity, none, none⟩, ⟨"obligation", .string, false, some ["HTTP-FRAMING-TE-STATUS"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "deviates", "representation", "not_observed", "collector_cannot_tell_cause", "missing_baseline", "needs_intent", "vacuous", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"hoa.framing_cl_status", [⟨"endpoint", .string, true, none, .identity, none, none⟩, ⟨"area", .string, false, some ["m1"], .identity, none, none⟩, ⟨"obligation", .string, false, some ["HTTP-FRAMING-CL-STATUS"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "deviates", "representation", "not_observed", "collector_cannot_tell_cause", "missing_baseline", "needs_intent", "vacuous", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"hoa.no_set_cookie", [⟨"endpoint", .string, true, none, .identity, none, none⟩, ⟨"area", .string, false, some ["m5"], .identity, none, none⟩, ⟨"obligation", .string, false, some ["HTTP-NO-SET-COOKIE"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "deviates", "representation", "not_observed", "collector_cannot_tell_cause", "missing_baseline", "needs_intent", "vacuous", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"hoa.fold_part_httpframingclte", [⟨"part", .string, false, some ["admission", "doc", "line"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "deviates", "representation", "not_observed", "collector_cannot_tell_cause", "missing_baseline", "needs_intent", "vacuous", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"hoa.fold_part_httpframingtestatus", [⟨"part", .string, false, some ["admission", "doc", "line"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "deviates", "representation", "not_observed", "collector_cannot_tell_cause", "missing_baseline", "needs_intent", "vacuous", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"hoa.fold_part_httpframingclstatus", [⟨"part", .string, false, some ["admission", "doc", "line"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "deviates", "representation", "not_observed", "collector_cannot_tell_cause", "missing_baseline", "needs_intent", "vacuous", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"hoa.fold_part_httpnosetcookie", [⟨"part", .string, false, some ["admission", "doc", "line"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "deviates", "representation", "not_observed", "collector_cannot_tell_cause", "missing_baseline", "needs_intent", "vacuous", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"hoa.obligation", [⟨"obligation", .string, false, some ["HTTP-NOSNIFF-PRESENT", "HTTP-CACHE-NO-STORE", "HTTP-STS-PRESENT", "HTTP-FRAMING-CL-TE", "HTTP-FRAMING-TE-STATUS", "HTTP-FRAMING-CL-STATUS", "HTTP-NO-SET-COOKIE", "HTTP-STS-GRAMMAR", "HTTP-STS-MULTIPLICITY"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "deviates", "representation", "not_observed", "collector_cannot_tell_cause", "missing_baseline", "needs_intent", "vacuous", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩]

/-- The member lookups the two kinds files declare. -/
def members : List Member :=
  [
    ⟨"ho.framing", ["endpoint"], "cl_held", "ho.withheld", [(.operand "endpoint", "endpoint"), (.literal (.str "allowlisted.content-length"), "name"), (.literal (.str "not_read"), "how")], "withheld", "none_withheld", .at "withheld_read" "complete"⟩,
    ⟨"ho.framing", ["endpoint"], "te_held", "ho.withheld", [(.operand "endpoint", "endpoint"), (.literal (.str "allowlisted.transfer-encoding"), "name"), (.literal (.str "not_read"), "how")], "withheld", "none_withheld", .at "withheld_read" "complete"⟩,
    ⟨"ho.framing", ["endpoint"], "any_unknown", "ho.withheld", [(.operand "endpoint", "endpoint"), (.literal (.str "unknown"), "name")], "found_unknown", "none_unknown", .at "withheld_read" "complete"⟩,
    ⟨"ho.cookie_doc", ["endpoint"], "sc_held", "ho.withheld", [(.operand "endpoint", "endpoint"), (.literal (.str "allowlisted.set-cookie"), "name"), (.literal (.str "not_read"), "how")], "withheld", "none_withheld", .at "withheld_read" "complete"⟩,
    ⟨"ho.cookie_doc", ["endpoint"], "any_unknown", "ho.withheld", [(.operand "endpoint", "endpoint"), (.literal (.str "unknown"), "name")], "found_unknown", "none_unknown", .at "withheld_read" "complete"⟩]

/-- Every lookup the two kinds files declare: a membership, a copy or a count. -/
def lookups : List Lookup :=
  [
    .member ⟨"ho.framing", ["endpoint"], "cl_held", "ho.withheld", [(.operand "endpoint", "endpoint"), (.literal (.str "allowlisted.content-length"), "name"), (.literal (.str "not_read"), "how")], "withheld", "none_withheld", .at "withheld_read" "complete"⟩,
    .member ⟨"ho.framing", ["endpoint"], "te_held", "ho.withheld", [(.operand "endpoint", "endpoint"), (.literal (.str "allowlisted.transfer-encoding"), "name"), (.literal (.str "not_read"), "how")], "withheld", "none_withheld", .at "withheld_read" "complete"⟩,
    .member ⟨"ho.framing", ["endpoint"], "any_unknown", "ho.withheld", [(.operand "endpoint", "endpoint"), (.literal (.str "unknown"), "name")], "found_unknown", "none_unknown", .at "withheld_read" "complete"⟩,
    .member ⟨"ho.cookie_doc", ["endpoint"], "sc_held", "ho.withheld", [(.operand "endpoint", "endpoint"), (.literal (.str "allowlisted.set-cookie"), "name"), (.literal (.str "not_read"), "how")], "withheld", "none_withheld", .at "withheld_read" "complete"⟩,
    .member ⟨"ho.cookie_doc", ["endpoint"], "any_unknown", "ho.withheld", [(.operand "endpoint", "endpoint"), (.literal (.str "unknown"), "name")], "found_unknown", "none_unknown", .at "withheld_read" "complete"⟩]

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
    ("hoa.admission_part", [("area", ["m4"]), ("check", ["admission"])]),
    ("hoa.doc_part", [("area", ["m4"]), ("check", ["coverage"])]),
    ("hoa.nosniff", [("area", ["m4"]), ("obligation", ["HTTP-NOSNIFF-PRESENT"])]),
    ("hoa.fold_part", [("for", ["HTTP-NOSNIFF-PRESENT"]), ("part", ["admission", "doc", "nosniff"])]),
    ("hoa.obligation", [("obligation", ["HTTP-NOSNIFF-PRESENT", "HTTP-CACHE-NO-STORE", "HTTP-STS-PRESENT", "HTTP-FRAMING-CL-TE", "HTTP-FRAMING-TE-STATUS", "HTTP-FRAMING-CL-STATUS", "HTTP-NO-SET-COOKIE", "HTTP-STS-GRAMMAR", "HTTP-STS-MULTIPLICITY"])]),
    ("hoa.cache_no_store", [("area", ["m4"]), ("obligation", ["HTTP-CACHE-NO-STORE"])]),
    ("hoa.sts_present", [("area", ["m4"]), ("obligation", ["HTTP-STS-PRESENT"])]),
    ("hoa.sts_scope", [("area", ["m4"]), ("obligation", ["HTTP-STS-PRESENT"])]),
    ("hoa.fold_part_httpcachenostore", [("part", ["admission", "doc", "cache_no_store"])]),
    ("hoa.fold_part_httpstspresent", [("part", ["admission", "doc", "sts_scope", "sts_present"])]),
    ("hoa.framing_cl_te", [("area", ["m1"]), ("obligation", ["HTTP-FRAMING-CL-TE"])]),
    ("hoa.fold_part_httpframingclte", [("part", ["admission", "doc", "line"])]),
    ("hoa.framing_te_status", [("area", ["m1"]), ("obligation", ["HTTP-FRAMING-TE-STATUS"])]),
    ("hoa.fold_part_httpframingtestatus", [("part", ["admission", "doc", "line"])]),
    ("hoa.framing_cl_status", [("area", ["m1"]), ("obligation", ["HTTP-FRAMING-CL-STATUS"])]),
    ("hoa.fold_part_httpframingclstatus", [("part", ["admission", "doc", "line"])]),
    ("hoa.no_set_cookie", [("area", ["m5"]), ("obligation", ["HTTP-NO-SET-COOKIE"])]),
    ("hoa.fold_part_httpnosetcookie", [("part", ["admission", "doc", "line"])]),
    ("hoa.sts_grammar", [("area", ["m4"]), ("obligation", ["HTTP-STS-GRAMMAR"])]),
    ("hoa.sts_multiplicity", [("area", ["m4"]), ("obligation", ["HTTP-STS-MULTIPLICITY"])]),
    ("hoa.fold_part_httpstsgrammar", [("part", ["admission", "doc", "line"])]),
    ("hoa.fold_part_httpstsmultiplicity", [("part", ["admission", "doc", "line"])])]

end Assure.HttpObservedFramingCookieRules
