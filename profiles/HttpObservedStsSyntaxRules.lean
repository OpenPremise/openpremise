import profiles.RuleSetLookups
import profiles.RuleSetGaps
import grammar.OpsFold

/-! A profile group's rule set of the fourteenth operator as a term in the operator model's own types: the
print of tools/profile_rules_lean.py over the group's four files RULES.json, KINDS.maker.json,
KINDS.answers.json and WORDS.json, whose sha256 `source` holds. No line of this file is written by hand, and
it holds no theorem. What the term carries of the four files and what it leaves out is the program's own
text. -/

namespace Assure.HttpObservedStsSyntaxRules

open Assure.Vocab Assure.Ops Assure.RuleSet

/-- The four files this term is the print of, each with the sha256 of its bytes. -/
def source : List (String × String) :=
  [
    ("RULES.json", "beab7e28c00aa4621aabc664502ce7f97af6863e4fd758fc7d7739ff8eb52919"),
    ("KINDS.maker.json", "3e907eb27bb73ec8c5279b0bb8ccdfe61b27a70114e5c2c31a91fce0233c89a9"),
    ("KINDS.answers.json", "df4384488bd69f01cfe502087992ed09f1c889a4242bc6c824e204ec7cae0f11"),
    ("WORDS.json", "ef2844b630ff96b05e1cd2b53734451cc3ed61a0dea7f1c0443964ab1c6869f4")]

/-- RULES.json, row 0. -/
def rule0 : EachRule where
  row :=
    { rule_id := "sts_grammar", profile := "http-observed", schema_version := 1, phase := .parseBinding,
      priority := 0, source_order := 2, input_kind := ["ho.sts_syntax"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 16, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "hoa.sts_grammar", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["ho.sts_syntax", "ho.sts_syntax"]
  relation := "ho.sts_syntax"
  order := .source
  keys := [⟨⟨"endpoint"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.member, ⟨"records_read"⟩, "", ["unread", "item_unreadable", "id_twice", "not_selected"], none⟩], .selection, some "not_observed"⟩,
    ⟨2, [⟨.literal, ⟨"record"⟩, "endpoints_not_read", [], none⟩], .selection, some "not_observed"⟩,
    ⟨3, [⟨.literal, ⟨"capture"⟩, "endpoints_not_read", [], none⟩], .selection, some "not_observed"⟩,
    ⟨4, [⟨.literal, ⟨"record"⟩, "absent", [], none⟩], .selection, some "not_observed"⟩,
    ⟨5, [⟨.literal, ⟨"capture"⟩, "no_record", [], none⟩], .selection, some "not_observed"⟩,
    ⟨6, [⟨.member, ⟨"capture"⟩, "", ["not_observed", "other"], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.member, ⟨"head_word"⟩, "", ["not_complete", "unread"], none⟩], .selection, some "not_observed"⟩,
    ⟨8, [⟨.member, ⟨"status_class"⟩, "", ["405", "501", "error", "unread"], none⟩], .selection, some "not_observed"⟩,
    ⟨9, [⟨.member, ⟨"policy_status"⟩, "", ["not_observed", "unread"], none⟩], .selection, some "not_observed"⟩,
    ⟨10, [⟨.literal, ⟨"scheme"⟩, "unread", [], none⟩], .selection, some "not_observed"⟩,
    ⟨11, [⟨.literal, ⟨"records_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"record"⟩, "present", [], none⟩, ⟨.literal, ⟨"capture"⟩, "observed", [], none⟩, ⟨.literal, ⟨"head_word"⟩, "complete", [], none⟩, ⟨.literal, ⟨"status_class"⟩, "other", [], none⟩, ⟨.literal, ⟨"policy_status"⟩, "observed", [], none⟩, ⟨.literal, ⟨"scheme"⟩, "https", [], none⟩, ⟨.literal, ⟨"observed_invalid"⟩, "some", [], none⟩, ⟨.member, ⟨"collector_generation"⟩, "", ["2"], none⟩], .selection, some "fails"⟩,
    ⟨12, [⟨.literal, ⟨"records_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"record"⟩, "present", [], none⟩, ⟨.literal, ⟨"capture"⟩, "observed", [], none⟩, ⟨.literal, ⟨"head_word"⟩, "complete", [], none⟩, ⟨.literal, ⟨"status_class"⟩, "other", [], none⟩, ⟨.literal, ⟨"policy_status"⟩, "observed", [], none⟩, ⟨.literal, ⟨"scheme"⟩, "https", [], none⟩, ⟨.literal, ⟨"observed_invalid"⟩, "some", [], none⟩, ⟨.literal, ⟨"collector_generation"⟩, "1", [], none⟩], .selection, some "collector_cannot_tell_cause"⟩,
    ⟨13, [⟨.literal, ⟨"records_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"record"⟩, "present", [], none⟩, ⟨.literal, ⟨"capture"⟩, "observed", [], none⟩, ⟨.literal, ⟨"head_word"⟩, "complete", [], none⟩, ⟨.literal, ⟨"status_class"⟩, "other", [], none⟩, ⟨.literal, ⟨"policy_status"⟩, "observed", [], none⟩, ⟨.literal, ⟨"scheme"⟩, "https", [], none⟩, ⟨.literal, ⟨"observed_invalid"⟩, "some", [], none⟩], .selection, some "not_observed"⟩,
    ⟨14, [⟨.member, ⟨"header_coverage"⟩, "", ["unknown", "unread"], none⟩], .selection, some "not_observed"⟩,
    ⟨15, [⟨.member, ⟨"field_identity"⟩, "", ["unknown", "unread"], none⟩], .selection, some "not_observed"⟩,
    ⟨16, [⟨.member, ⟨"withheld_read"⟩, "", ["unread", "row_unreadable", "row_twice"], none⟩], .selection, some "not_observed"⟩,
    ⟨17, [⟨.literal, ⟨"any_unknown"⟩, "found_unknown", [], none⟩], .selection, some "not_observed"⟩,
    ⟨18, [⟨.literal, ⟨"records_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"record"⟩, "present", [], none⟩, ⟨.literal, ⟨"capture"⟩, "observed", [], none⟩, ⟨.literal, ⟨"head_word"⟩, "complete", [], none⟩, ⟨.literal, ⟨"status_class"⟩, "other", [], none⟩, ⟨.literal, ⟨"policy_status"⟩, "observed", [], none⟩, ⟨.literal, ⟨"header_coverage"⟩, "complete", [], none⟩, ⟨.literal, ⟨"field_identity"⟩, "complete", [], none⟩, ⟨.literal, ⟨"withheld_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"any_unknown"⟩, "none_unknown", [], none⟩, ⟨.literal, ⟨"scheme"⟩, "http", [], none⟩], .selection, some "vacuous"⟩,
    ⟨19, [⟨.member, ⟨"sts_read"⟩, "", ["unread", "item_unreadable"], none⟩], .selection, some "not_observed"⟩,
    ⟨20, [⟨.literal, ⟨"sts_fields"⟩, "unread", [], none⟩], .selection, some "not_observed"⟩,
    ⟨21, [⟨.literal, ⟨"sts_held"⟩, "withheld", [], none⟩], .selection, some "not_observed"⟩,
    ⟨22, [⟨.literal, ⟨"sts_fields"⟩, "one_unlisted", [], none⟩], .selection, some "not_observed"⟩,
    ⟨23, [⟨.literal, ⟨"records_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"record"⟩, "present", [], none⟩, ⟨.literal, ⟨"capture"⟩, "observed", [], none⟩, ⟨.literal, ⟨"head_word"⟩, "complete", [], none⟩, ⟨.literal, ⟨"status_class"⟩, "other", [], none⟩, ⟨.literal, ⟨"policy_status"⟩, "observed", [], none⟩, ⟨.literal, ⟨"header_coverage"⟩, "complete", [], none⟩, ⟨.literal, ⟨"field_identity"⟩, "complete", [], none⟩, ⟨.literal, ⟨"withheld_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"any_unknown"⟩, "none_unknown", [], none⟩, ⟨.literal, ⟨"scheme"⟩, "https", [], none⟩, ⟨.literal, ⟨"sts_read"⟩, "listed", [], none⟩, ⟨.literal, ⟨"sts_held"⟩, "none_withheld", [], none⟩, ⟨.literal, ⟨"count"⟩, "none", [], none⟩, ⟨.literal, ⟨"sts_fields"⟩, "none_named", [], none⟩], .selection, some "vacuous"⟩,
    ⟨24, [⟨.literal, ⟨"representation"⟩, "some", [], none⟩], .selection, some "representation"⟩,
    ⟨25, [⟨.literal, ⟨"not_observed"⟩, "some", [], none⟩], .selection, some "not_observed"⟩,
    ⟨26, [⟨.literal, ⟨"syntax_unread"⟩, "some", [], none⟩], .selection, some "not_observed"⟩,
    ⟨27, [⟨.literal, ⟨"unknown"⟩, "some", [], none⟩], .selection, some "not_observed"⟩,
    ⟨28, [⟨.literal, ⟨"records_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"record"⟩, "present", [], none⟩, ⟨.literal, ⟨"capture"⟩, "observed", [], none⟩, ⟨.literal, ⟨"head_word"⟩, "complete", [], none⟩, ⟨.literal, ⟨"status_class"⟩, "other", [], none⟩, ⟨.literal, ⟨"policy_status"⟩, "observed", [], none⟩, ⟨.literal, ⟨"header_coverage"⟩, "complete", [], none⟩, ⟨.literal, ⟨"field_identity"⟩, "complete", [], none⟩, ⟨.literal, ⟨"withheld_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"any_unknown"⟩, "none_unknown", [], none⟩, ⟨.literal, ⟨"scheme"⟩, "https", [], none⟩, ⟨.literal, ⟨"sts_read"⟩, "listed", [], none⟩, ⟨.literal, ⟨"sts_held"⟩, "none_withheld", [], none⟩, ⟨.literal, ⟨"representation"⟩, "none", [], none⟩, ⟨.literal, ⟨"not_observed"⟩, "none", [], none⟩, ⟨.literal, ⟨"sts_fields"⟩, "each_listed", [], none⟩, ⟨.member, ⟨"count"⟩, "", ["one", "several"], none⟩, ⟨.literal, ⟨"invalid"⟩, "some", [], none⟩, ⟨.member, ⟨"collector_generation"⟩, "", ["2"], none⟩], .selection, some "fails"⟩,
    ⟨29, [⟨.literal, ⟨"records_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"record"⟩, "present", [], none⟩, ⟨.literal, ⟨"capture"⟩, "observed", [], none⟩, ⟨.literal, ⟨"head_word"⟩, "complete", [], none⟩, ⟨.literal, ⟨"status_class"⟩, "other", [], none⟩, ⟨.literal, ⟨"policy_status"⟩, "observed", [], none⟩, ⟨.literal, ⟨"header_coverage"⟩, "complete", [], none⟩, ⟨.literal, ⟨"field_identity"⟩, "complete", [], none⟩, ⟨.literal, ⟨"withheld_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"any_unknown"⟩, "none_unknown", [], none⟩, ⟨.literal, ⟨"scheme"⟩, "https", [], none⟩, ⟨.literal, ⟨"sts_read"⟩, "listed", [], none⟩, ⟨.literal, ⟨"sts_held"⟩, "none_withheld", [], none⟩, ⟨.literal, ⟨"representation"⟩, "none", [], none⟩, ⟨.literal, ⟨"not_observed"⟩, "none", [], none⟩, ⟨.literal, ⟨"sts_fields"⟩, "each_listed", [], none⟩, ⟨.member, ⟨"count"⟩, "", ["one", "several"], none⟩, ⟨.literal, ⟨"invalid"⟩, "some", [], none⟩, ⟨.literal, ⟨"collector_generation"⟩, "1", [], none⟩], .selection, some "collector_cannot_tell_cause"⟩,
    ⟨30, [⟨.literal, ⟨"records_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"record"⟩, "present", [], none⟩, ⟨.literal, ⟨"capture"⟩, "observed", [], none⟩, ⟨.literal, ⟨"head_word"⟩, "complete", [], none⟩, ⟨.literal, ⟨"status_class"⟩, "other", [], none⟩, ⟨.literal, ⟨"policy_status"⟩, "observed", [], none⟩, ⟨.literal, ⟨"header_coverage"⟩, "complete", [], none⟩, ⟨.literal, ⟨"field_identity"⟩, "complete", [], none⟩, ⟨.literal, ⟨"withheld_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"any_unknown"⟩, "none_unknown", [], none⟩, ⟨.literal, ⟨"scheme"⟩, "https", [], none⟩, ⟨.literal, ⟨"sts_read"⟩, "listed", [], none⟩, ⟨.literal, ⟨"sts_held"⟩, "none_withheld", [], none⟩, ⟨.literal, ⟨"representation"⟩, "none", [], none⟩, ⟨.literal, ⟨"not_observed"⟩, "none", [], none⟩, ⟨.literal, ⟨"sts_fields"⟩, "each_listed", [], none⟩, ⟨.member, ⟨"count"⟩, "", ["one", "several"], none⟩, ⟨.literal, ⟨"invalid"⟩, "some", [], none⟩], .selection, some "not_observed"⟩,
    ⟨31, [⟨.literal, ⟨"records_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"record"⟩, "present", [], none⟩, ⟨.literal, ⟨"capture"⟩, "observed", [], none⟩, ⟨.literal, ⟨"head_word"⟩, "complete", [], none⟩, ⟨.literal, ⟨"status_class"⟩, "other", [], none⟩, ⟨.literal, ⟨"policy_status"⟩, "observed", [], none⟩, ⟨.literal, ⟨"header_coverage"⟩, "complete", [], none⟩, ⟨.literal, ⟨"field_identity"⟩, "complete", [], none⟩, ⟨.literal, ⟨"withheld_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"any_unknown"⟩, "none_unknown", [], none⟩, ⟨.literal, ⟨"scheme"⟩, "https", [], none⟩, ⟨.literal, ⟨"sts_read"⟩, "listed", [], none⟩, ⟨.literal, ⟨"sts_held"⟩, "none_withheld", [], none⟩, ⟨.literal, ⟨"representation"⟩, "none", [], none⟩, ⟨.literal, ⟨"not_observed"⟩, "none", [], none⟩, ⟨.literal, ⟨"sts_fields"⟩, "each_listed", [], none⟩, ⟨.member, ⟨"count"⟩, "", ["one", "several"], none⟩, ⟨.literal, ⟨"invalid"⟩, "none", [], none⟩, ⟨.literal, ⟨"unknown"⟩, "none", [], none⟩, ⟨.literal, ⟨"syntax_unread"⟩, "none", [], none⟩], .selection, some "holds"⟩,
    ⟨32, [], .selection, some "not_observed"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "m4"⟩, ⟨⟨"obligation"⟩, none, some "HTTP-STS-GRAMMAR"⟩]⟩
  expects := []
  cap := 16

/-- RULES.json, row 1. -/
def rule1 : EachRule where
  row :=
    { rule_id := "sts_multiplicity", profile := "http-observed", schema_version := 1, phase := .parseBinding,
      priority := 0, source_order := 3, input_kind := ["ho.sts_syntax"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 16, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "hoa.sts_multiplicity", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["ho.sts_syntax", "ho.sts_syntax"]
  relation := "ho.sts_syntax"
  order := .source
  keys := [⟨⟨"endpoint"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.member, ⟨"records_read"⟩, "", ["unread", "item_unreadable", "id_twice", "not_selected"], none⟩], .selection, some "not_observed"⟩,
    ⟨2, [⟨.literal, ⟨"record"⟩, "endpoints_not_read", [], none⟩], .selection, some "not_observed"⟩,
    ⟨3, [⟨.literal, ⟨"capture"⟩, "endpoints_not_read", [], none⟩], .selection, some "not_observed"⟩,
    ⟨4, [⟨.literal, ⟨"record"⟩, "absent", [], none⟩], .selection, some "not_observed"⟩,
    ⟨5, [⟨.literal, ⟨"capture"⟩, "no_record", [], none⟩], .selection, some "not_observed"⟩,
    ⟨6, [⟨.member, ⟨"capture"⟩, "", ["not_observed", "other"], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.member, ⟨"head_word"⟩, "", ["not_complete", "unread"], none⟩], .selection, some "not_observed"⟩,
    ⟨8, [⟨.member, ⟨"status_class"⟩, "", ["405", "501", "error", "unread"], none⟩], .selection, some "not_observed"⟩,
    ⟨9, [⟨.member, ⟨"policy_status"⟩, "", ["not_observed", "unread"], none⟩], .selection, some "not_observed"⟩,
    ⟨10, [⟨.literal, ⟨"scheme"⟩, "unread", [], none⟩], .selection, some "not_observed"⟩,
    ⟨11, [⟨.literal, ⟨"records_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"record"⟩, "present", [], none⟩, ⟨.literal, ⟨"capture"⟩, "observed", [], none⟩, ⟨.literal, ⟨"head_word"⟩, "complete", [], none⟩, ⟨.literal, ⟨"status_class"⟩, "other", [], none⟩, ⟨.literal, ⟨"policy_status"⟩, "observed", [], none⟩, ⟨.literal, ⟨"scheme"⟩, "https", [], none⟩, ⟨.literal, ⟨"observed_count"⟩, "several", [], none⟩], .selection, some "fails"⟩,
    ⟨12, [⟨.member, ⟨"header_coverage"⟩, "", ["unknown", "unread"], none⟩], .selection, some "not_observed"⟩,
    ⟨13, [⟨.member, ⟨"field_identity"⟩, "", ["unknown", "unread"], none⟩], .selection, some "not_observed"⟩,
    ⟨14, [⟨.member, ⟨"withheld_read"⟩, "", ["unread", "row_unreadable", "row_twice"], none⟩], .selection, some "not_observed"⟩,
    ⟨15, [⟨.literal, ⟨"any_unknown"⟩, "found_unknown", [], none⟩], .selection, some "not_observed"⟩,
    ⟨16, [⟨.literal, ⟨"records_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"record"⟩, "present", [], none⟩, ⟨.literal, ⟨"capture"⟩, "observed", [], none⟩, ⟨.literal, ⟨"head_word"⟩, "complete", [], none⟩, ⟨.literal, ⟨"status_class"⟩, "other", [], none⟩, ⟨.literal, ⟨"policy_status"⟩, "observed", [], none⟩, ⟨.literal, ⟨"header_coverage"⟩, "complete", [], none⟩, ⟨.literal, ⟨"field_identity"⟩, "complete", [], none⟩, ⟨.literal, ⟨"withheld_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"any_unknown"⟩, "none_unknown", [], none⟩, ⟨.literal, ⟨"scheme"⟩, "http", [], none⟩], .selection, some "vacuous"⟩,
    ⟨17, [⟨.member, ⟨"sts_read"⟩, "", ["unread", "item_unreadable"], none⟩], .selection, some "not_observed"⟩,
    ⟨18, [⟨.literal, ⟨"sts_fields"⟩, "unread", [], none⟩], .selection, some "not_observed"⟩,
    ⟨19, [⟨.literal, ⟨"sts_held"⟩, "withheld", [], none⟩], .selection, some "not_observed"⟩,
    ⟨20, [⟨.literal, ⟨"sts_fields"⟩, "one_unlisted", [], none⟩], .selection, some "not_observed"⟩,
    ⟨21, [⟨.literal, ⟨"records_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"record"⟩, "present", [], none⟩, ⟨.literal, ⟨"capture"⟩, "observed", [], none⟩, ⟨.literal, ⟨"head_word"⟩, "complete", [], none⟩, ⟨.literal, ⟨"status_class"⟩, "other", [], none⟩, ⟨.literal, ⟨"policy_status"⟩, "observed", [], none⟩, ⟨.literal, ⟨"header_coverage"⟩, "complete", [], none⟩, ⟨.literal, ⟨"field_identity"⟩, "complete", [], none⟩, ⟨.literal, ⟨"withheld_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"any_unknown"⟩, "none_unknown", [], none⟩, ⟨.literal, ⟨"scheme"⟩, "https", [], none⟩, ⟨.literal, ⟨"sts_read"⟩, "listed", [], none⟩, ⟨.literal, ⟨"sts_held"⟩, "none_withheld", [], none⟩, ⟨.literal, ⟨"count"⟩, "none", [], none⟩, ⟨.literal, ⟨"sts_fields"⟩, "none_named", [], none⟩], .selection, some "vacuous"⟩,
    ⟨22, [⟨.literal, ⟨"representation"⟩, "some", [], none⟩], .selection, some "representation"⟩,
    ⟨23, [⟨.literal, ⟨"not_observed"⟩, "some", [], none⟩], .selection, some "not_observed"⟩,
    ⟨24, [⟨.literal, ⟨"records_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"record"⟩, "present", [], none⟩, ⟨.literal, ⟨"capture"⟩, "observed", [], none⟩, ⟨.literal, ⟨"head_word"⟩, "complete", [], none⟩, ⟨.literal, ⟨"status_class"⟩, "other", [], none⟩, ⟨.literal, ⟨"policy_status"⟩, "observed", [], none⟩, ⟨.literal, ⟨"header_coverage"⟩, "complete", [], none⟩, ⟨.literal, ⟨"field_identity"⟩, "complete", [], none⟩, ⟨.literal, ⟨"withheld_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"any_unknown"⟩, "none_unknown", [], none⟩, ⟨.literal, ⟨"scheme"⟩, "https", [], none⟩, ⟨.literal, ⟨"sts_read"⟩, "listed", [], none⟩, ⟨.literal, ⟨"sts_held"⟩, "none_withheld", [], none⟩, ⟨.literal, ⟨"representation"⟩, "none", [], none⟩, ⟨.literal, ⟨"not_observed"⟩, "none", [], none⟩, ⟨.literal, ⟨"sts_fields"⟩, "each_listed", [], none⟩, ⟨.literal, ⟨"count"⟩, "several", [], none⟩], .selection, some "fails"⟩,
    ⟨25, [⟨.literal, ⟨"records_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"record"⟩, "present", [], none⟩, ⟨.literal, ⟨"capture"⟩, "observed", [], none⟩, ⟨.literal, ⟨"head_word"⟩, "complete", [], none⟩, ⟨.literal, ⟨"status_class"⟩, "other", [], none⟩, ⟨.literal, ⟨"policy_status"⟩, "observed", [], none⟩, ⟨.literal, ⟨"header_coverage"⟩, "complete", [], none⟩, ⟨.literal, ⟨"field_identity"⟩, "complete", [], none⟩, ⟨.literal, ⟨"withheld_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"any_unknown"⟩, "none_unknown", [], none⟩, ⟨.literal, ⟨"scheme"⟩, "https", [], none⟩, ⟨.literal, ⟨"sts_read"⟩, "listed", [], none⟩, ⟨.literal, ⟨"sts_held"⟩, "none_withheld", [], none⟩, ⟨.literal, ⟨"representation"⟩, "none", [], none⟩, ⟨.literal, ⟨"not_observed"⟩, "none", [], none⟩, ⟨.literal, ⟨"sts_fields"⟩, "each_listed", [], none⟩, ⟨.literal, ⟨"count"⟩, "one", [], none⟩], .selection, some "holds"⟩,
    ⟨26, [], .selection, some "not_observed"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "m4"⟩, ⟨⟨"obligation"⟩, none, some "HTTP-STS-MULTIPLICITY"⟩]⟩
  expects := []
  cap := 16

/-- RULES.json, row 2. -/
def rule2 : EachRule where
  row :=
    { rule_id := "fold.http-sts-grammar.admission", profile := "http-observed", schema_version := 1,
      phase := .parseBinding, priority := 1, source_order := 4, input_kind := ["hoa.admission_part"],
      bindings := ["over"], selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "hoa.fold_part_httpstsgrammar", evidence := [], order := [], literal_refs := [],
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

/-- RULES.json, row 3. -/
def rule3 : EachRule where
  row :=
    { rule_id := "fold.http-sts-grammar.doc", profile := "http-observed", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 5, input_kind := ["hoa.doc_part"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "hoa.fold_part_httpstsgrammar", evidence := [], order := [], literal_refs := [],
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

/-- RULES.json, row 4. -/
def rule4 : EachRule where
  row :=
    { rule_id := "fold.http-sts-grammar.line", profile := "http-observed", schema_version := 1,
      phase := .parseBinding, priority := 1, source_order := 6, input_kind := ["hoa.sts_grammar"],
      bindings := ["over"], selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "hoa.fold_part_httpstsgrammar", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["hoa.sts_grammar", "hoa.sts_grammar"]
  relation := "hoa.sts_grammar"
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
  expects := [⟨"sts_grammar", [("area", "m4"), ("obligation", "HTTP-STS-GRAMMAR")]⟩]
  cap := 64

/-- RULES.json, row 5. -/
def rule5 : EachRule where
  row :=
    { rule_id := "fold.http-sts-multiplicity.admission", profile := "http-observed", schema_version := 1,
      phase := .parseBinding, priority := 1, source_order := 7, input_kind := ["hoa.admission_part"],
      bindings := ["over"], selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "hoa.fold_part_httpstsmultiplicity", evidence := [], order := [], literal_refs := [],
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

/-- RULES.json, row 6. -/
def rule6 : EachRule where
  row :=
    { rule_id := "fold.http-sts-multiplicity.doc", profile := "http-observed", schema_version := 1,
      phase := .parseBinding, priority := 1, source_order := 8, input_kind := ["hoa.doc_part"], bindings := ["over"],
      selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "hoa.fold_part_httpstsmultiplicity", evidence := [], order := [], literal_refs := [],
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

/-- RULES.json, row 7. -/
def rule7 : EachRule where
  row :=
    { rule_id := "fold.http-sts-multiplicity.line", profile := "http-observed", schema_version := 1,
      phase := .parseBinding, priority := 1, source_order := 9, input_kind := ["hoa.sts_multiplicity"],
      bindings := ["over"], selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "hoa.fold_part_httpstsmultiplicity", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["hoa.sts_multiplicity", "hoa.sts_multiplicity"]
  relation := "hoa.sts_multiplicity"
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
  expects := [⟨"sts_multiplicity", [("area", "m4"), ("obligation", "HTTP-STS-MULTIPLICITY")]⟩]
  cap := 64

/-- RULES.json, row 8. -/
def rule8 : EachRule where
  row :=
    { rule_id := "fold.http-sts-grammar", profile := "http-observed", schema_version := 1, phase := .parseBinding,
      priority := 2, source_order := 10, input_kind := ["hoa.fold_part_httpstsgrammar"], bindings := ["over"],
      selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "hoa.obligation", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["hoa.fold_part_httpstsgrammar", "hoa.fold_part_httpstsgrammar"]
  relation := "hoa.fold_part_httpstsgrammar"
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
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "HTTP-STS-GRAMMAR"⟩]⟩
  expects := [
    ⟨"fold.http-sts-grammar.admission", [("part", "admission")]⟩,
    ⟨"fold.http-sts-grammar.doc", [("part", "doc")]⟩,
    ⟨"fold.http-sts-grammar.line", [("part", "line")]⟩]
  cap := 64

/-- RULES.json, row 9. -/
def rule9 : EachRule where
  row :=
    { rule_id := "fold.http-sts-multiplicity", profile := "http-observed", schema_version := 1,
      phase := .parseBinding, priority := 2, source_order := 11, input_kind := ["hoa.fold_part_httpstsmultiplicity"],
      bindings := ["over"], selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "hoa.obligation", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["hoa.fold_part_httpstsmultiplicity", "hoa.fold_part_httpstsmultiplicity"]
  relation := "hoa.fold_part_httpstsmultiplicity"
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
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "HTTP-STS-MULTIPLICITY"⟩]⟩
  expects := [
    ⟨"fold.http-sts-multiplicity.admission", [("part", "admission")]⟩,
    ⟨"fold.http-sts-multiplicity.doc", [("part", "doc")]⟩,
    ⟨"fold.http-sts-multiplicity.line", [("part", "line")]⟩]
  cap := 64

/-- RULES.json: the rows in the file's order. -/
def rules : List EachRule :=
  [rule0, rule1, rule2, rule3, rule4, rule5, rule6, rule7, rule8, rule9]

/-- KINDS.maker.json's kinds. -/
def makerKinds : List KindDecl :=
  [
    ⟨"ho.withheld", [⟨"endpoint", .string, false, none, .identity, none, none⟩, ⟨"line", .integer, false, none, .identity, none, none⟩, ⟨"name", .string, false, some ["unknown", "known_not_allowlisted", "allowlisted.content-length", "allowlisted.transfer-encoding", "allowlisted.location", "allowlisted.strict-transport-security", "allowlisted.content-security-policy", "allowlisted.content-security-policy-report-only", "allowlisted.x-content-type-options", "allowlisted.referrer-policy", "allowlisted.set-cookie", "allowlisted.cache-control"], .value, none, none⟩, ⟨"how", .string, false, some ["read_value_withheld", "not_read"], .value, none, none⟩], none⟩,
    ⟨"ho.sts_syntax", [⟨"endpoint", .string, false, none, .identity, none, none⟩, ⟨"records_read", .string, false, some ["complete", "unread", "item_unreadable", "id_twice", "not_selected"], .value, none, none⟩, ⟨"record", .string, false, some ["present", "absent", "endpoints_not_read"], .value, none, none⟩, ⟨"capture", .string, false, some ["observed", "not_observed", "other", "no_record", "endpoints_not_read"], .value, none, none⟩, ⟨"head_word", .string, false, some ["complete", "not_complete", "unread"], .value, none, none⟩, ⟨"header_coverage", .string, false, some ["complete", "unknown", "unread"], .value, none, none⟩, ⟨"withheld_read", .string, false, some ["complete", "unread", "row_unreadable", "row_twice"], .value, none, none⟩, ⟨"field_identity", .string, false, some ["complete", "unknown", "unread"], .value, none, none⟩, ⟨"status_class", .string, false, some ["405", "501", "error", "other", "unread"], .value, none, none⟩, ⟨"policy_status", .string, false, some ["observed", "not_observed", "unread"], .value, none, none⟩, ⟨"scheme", .string, false, some ["https", "http", "unread"], .value, none, none⟩, ⟨"sts_read", .string, false, some ["listed", "unread", "item_unreadable"], .value, none, none⟩, ⟨"count", .string, false, some ["none", "one", "several", "unread"], .value, none, none⟩, ⟨"observed_count", .string, false, some ["none", "one", "several", "unread"], .value, none, none⟩, ⟨"representation", .string, false, some ["some", "none", "unread"], .value, none, none⟩, ⟨"not_observed", .string, false, some ["some", "none", "unread"], .value, none, none⟩, ⟨"invalid", .string, false, some ["some", "none", "unread"], .value, none, none⟩, ⟨"unknown", .string, false, some ["some", "none", "unread"], .value, none, none⟩, ⟨"syntax_unread", .string, false, some ["some", "none", "unread"], .value, none, none⟩, ⟨"observed_invalid", .string, false, some ["some", "none", "unread"], .value, none, none⟩, ⟨"sts_fields", .string, false, some ["none_named", "each_listed", "one_unlisted", "unread"], .value, none, none⟩, ⟨"collector_generation", .string, false, none, .value, none, none⟩], none⟩]

/-- KINDS.answers.json's kinds. -/
def answerKinds : List KindDecl :=
  [
    ⟨"hoa.admission_part", [⟨"file", .string, true, some ["http_facts", "collection_sidecar"], .identity, none, none⟩, ⟨"area", .string, false, some ["m4"], .identity, none, none⟩, ⟨"check", .string, false, some ["admission"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "deviates", "representation", "not_observed", "collector_cannot_tell_cause", "missing_baseline", "needs_intent", "vacuous", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"hoa.doc_part", [⟨"doc", .string, true, some ["bundle"], .identity, none, none⟩, ⟨"area", .string, false, some ["m4"], .identity, none, none⟩, ⟨"check", .string, false, some ["coverage"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "deviates", "representation", "not_observed", "collector_cannot_tell_cause", "missing_baseline", "needs_intent", "vacuous", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"hoa.sts_grammar", [⟨"endpoint", .string, true, none, .identity, none, none⟩, ⟨"area", .string, false, some ["m4"], .identity, none, none⟩, ⟨"obligation", .string, false, some ["HTTP-STS-GRAMMAR"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "deviates", "representation", "not_observed", "collector_cannot_tell_cause", "missing_baseline", "needs_intent", "vacuous", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"hoa.sts_multiplicity", [⟨"endpoint", .string, true, none, .identity, none, none⟩, ⟨"area", .string, false, some ["m4"], .identity, none, none⟩, ⟨"obligation", .string, false, some ["HTTP-STS-MULTIPLICITY"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "deviates", "representation", "not_observed", "collector_cannot_tell_cause", "missing_baseline", "needs_intent", "vacuous", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"hoa.fold_part_httpstsgrammar", [⟨"part", .string, false, some ["admission", "doc", "line"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "deviates", "representation", "not_observed", "collector_cannot_tell_cause", "missing_baseline", "needs_intent", "vacuous", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"hoa.fold_part_httpstsmultiplicity", [⟨"part", .string, false, some ["admission", "doc", "line"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "deviates", "representation", "not_observed", "collector_cannot_tell_cause", "missing_baseline", "needs_intent", "vacuous", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"hoa.obligation", [⟨"obligation", .string, false, some ["HTTP-NOSNIFF-PRESENT", "HTTP-CACHE-NO-STORE", "HTTP-STS-PRESENT", "HTTP-FRAMING-CL-TE", "HTTP-FRAMING-TE-STATUS", "HTTP-FRAMING-CL-STATUS", "HTTP-NO-SET-COOKIE", "HTTP-STS-GRAMMAR", "HTTP-STS-MULTIPLICITY"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "deviates", "representation", "not_observed", "collector_cannot_tell_cause", "missing_baseline", "needs_intent", "vacuous", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩]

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

end Assure.HttpObservedStsSyntaxRules
