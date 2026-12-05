import profiles.RuleSetLookups
import profiles.RuleSetGaps
import grammar.OpsFold

/-! A profile group's rule set of the fourteenth operator as a term in the operator model's own types: the
print of tools/profile_rules_lean.py over the group's four files RULES.json, KINDS.maker.json,
KINDS.answers.json and WORDS.json, whose sha256 `source` holds. No line of this file is written by hand, and
it holds no theorem. What the term carries of the four files and what it leaves out is the program's own
text. -/

namespace Assure.HttpObservedNosniffRules

open Assure.Vocab Assure.Ops Assure.RuleSet

/-- The four files this term is the print of, each with the sha256 of its bytes. -/
def source : List (String × String) :=
  [
    ("RULES.json", "2588b14296453e374412a92cb8d08b4e5167bc371676945d0be1b68301b2fcf1"),
    ("KINDS.maker.json", "392c45ede22e3989d4399fa102af9472373c409d840949801c85bced8578c4c5"),
    ("KINDS.answers.json", "9be84b0a4aee320abe542967ab89250c00e03f3b2f1d878a70451e4edb1d17db"),
    ("WORDS.json", "ef2844b630ff96b05e1cd2b53734451cc3ed61a0dea7f1c0443964ab1c6869f4")]

/-- RULES.json, row 0. -/
def rule0 : EachRule where
  row :=
    { rule_id := "admission", profile := "http-observed", schema_version := 1, phase := .parseBinding, priority := 0,
      source_order := 0, input_kind := ["ho.raw_file"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 2, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "hoa.admission_part", evidence := [], order := [], literal_refs := [],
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
    { rule_id := "doc_coverage", profile := "http-observed", schema_version := 1, phase := .parseBinding,
      priority := 0, source_order := 1, input_kind := ["ho.doc"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 1, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "hoa.doc_part", evidence := [], order := [], literal_refs := [], policy_refs := [] }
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
    { rule_id := "nosniff", profile := "http-observed", schema_version := 1, phase := .parseBinding, priority := 0,
      source_order := 2, input_kind := ["ho.endpoint"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 16, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "hoa.nosniff", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["ho.endpoint", "ho.endpoint"]
  relation := "ho.endpoint"
  order := .source
  keys := [⟨⟨"endpoint"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.member, ⟨"records_read"⟩, "", ["unread", "item_unreadable", "id_twice", "not_selected"], none⟩], .selection, some "not_observed"⟩,
    ⟨2, [⟨.literal, ⟨"record"⟩, "endpoints_not_read", [], none⟩], .selection, some "not_observed"⟩,
    ⟨3, [⟨.literal, ⟨"capture"⟩, "endpoints_not_read", [], none⟩], .selection, some "not_observed"⟩,
    ⟨4, [⟨.literal, ⟨"record"⟩, "absent", [], none⟩], .selection, some "not_observed"⟩,
    ⟨5, [⟨.member, ⟨"capture"⟩, "", ["not_observed", "other", "no_record"], none⟩], .selection, some "not_observed"⟩,
    ⟨6, [⟨.member, ⟨"head_word"⟩, "", ["not_complete", "unread"], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.member, ⟨"header_coverage"⟩, "", ["unknown", "unread"], none⟩], .selection, some "not_observed"⟩,
    ⟨8, [⟨.member, ⟨"status_code"⟩, "", ["405", "501", "unread"], none⟩], .selection, some "not_observed"⟩,
    ⟨9, [⟨.member, ⟨"policy_status"⟩, "", ["not_observed", "unread"], none⟩], .selection, some "not_observed"⟩,
    ⟨10, [⟨.member, ⟨"withheld_read"⟩, "", ["unread", "row_unreadable", "row_twice"], none⟩], .selection, some "not_observed"⟩,
    ⟨11, [⟨.literal, ⟨"any_unknown"⟩, "found_unknown", [], none⟩], .selection, some "not_observed"⟩,
    ⟨12, [⟨.member, ⟨"entries_read"⟩, "", ["unread", "item_unreadable"], none⟩], .selection, some "not_observed"⟩,
    ⟨13, [⟨.literal, ⟨"name_fields"⟩, "unread", [], none⟩], .selection, some "not_observed"⟩,
    ⟨14, [⟨.literal, ⟨"ns_rep"⟩, "found", [], none⟩, ⟨.literal, ⟨"entries_read"⟩, "listed", [], none⟩], .selection, some "representation"⟩,
    ⟨15, [⟨.literal, ⟨"ns_obs"⟩, "found", [], none⟩, ⟨.literal, ⟨"entries_read"⟩, "listed", [], none⟩, ⟨.member, ⟨"name_fields"⟩, "", ["each_listed", "one_unlisted"], none⟩, ⟨.literal, ⟨"records_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"record"⟩, "present", [], none⟩, ⟨.literal, ⟨"capture"⟩, "observed", [], none⟩, ⟨.literal, ⟨"head_word"⟩, "complete", [], none⟩, ⟨.literal, ⟨"header_coverage"⟩, "complete", [], none⟩, ⟨.literal, ⟨"status_code"⟩, "other", [], none⟩, ⟨.literal, ⟨"policy_status"⟩, "observed", [], none⟩, ⟨.literal, ⟨"withheld_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"any_unknown"⟩, "none_unknown", [], none⟩], .selection, some "holds"⟩,
    ⟨16, [⟨.literal, ⟨"ns_held"⟩, "withheld", [], none⟩], .selection, some "not_observed"⟩,
    ⟨17, [⟨.literal, ⟨"name_fields"⟩, "one_unlisted", [], none⟩], .selection, some "not_observed"⟩,
    ⟨18, [⟨.literal, ⟨"ns_obs"⟩, "none_found", [], none⟩, ⟨.literal, ⟨"entries_read"⟩, "listed", [], none⟩, ⟨.literal, ⟨"name_fields"⟩, "each_listed", [], none⟩, ⟨.literal, ⟨"ns_held"⟩, "none_withheld", [], none⟩, ⟨.literal, ⟨"records_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"record"⟩, "present", [], none⟩, ⟨.literal, ⟨"capture"⟩, "observed", [], none⟩, ⟨.literal, ⟨"head_word"⟩, "complete", [], none⟩, ⟨.literal, ⟨"header_coverage"⟩, "complete", [], none⟩, ⟨.literal, ⟨"status_code"⟩, "other", [], none⟩, ⟨.literal, ⟨"policy_status"⟩, "observed", [], none⟩, ⟨.literal, ⟨"withheld_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"any_unknown"⟩, "none_unknown", [], none⟩], .selection, some "deviates"⟩,
    ⟨19, [⟨.literal, ⟨"entries_read"⟩, "empty", [], none⟩, ⟨.literal, ⟨"name_fields"⟩, "none_named", [], none⟩, ⟨.literal, ⟨"ns_held"⟩, "none_withheld", [], none⟩, ⟨.literal, ⟨"records_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"record"⟩, "present", [], none⟩, ⟨.literal, ⟨"capture"⟩, "observed", [], none⟩, ⟨.literal, ⟨"head_word"⟩, "complete", [], none⟩, ⟨.literal, ⟨"header_coverage"⟩, "complete", [], none⟩, ⟨.literal, ⟨"status_code"⟩, "other", [], none⟩, ⟨.literal, ⟨"policy_status"⟩, "observed", [], none⟩, ⟨.literal, ⟨"withheld_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"any_unknown"⟩, "none_unknown", [], none⟩], .selection, some "deviates"⟩,
    ⟨20, [], .selection, some "not_observed"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "m4"⟩, ⟨⟨"obligation"⟩, none, some "HTTP-NOSNIFF-PRESENT"⟩]⟩
  expects := []
  cap := 16

/-- RULES.json, row 3. -/
def rule3 : EachRule where
  row :=
    { rule_id := "fold.http-nosniff-present.admission", profile := "http-observed", schema_version := 1,
      phase := .parseBinding, priority := 1, source_order := 3, input_kind := ["hoa.admission_part"],
      bindings := ["over"], selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "hoa.fold_part", evidence := [], order := [], literal_refs := [], policy_refs := [] }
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
  stamp := ⟨[⟨⟨"for"⟩, none, some "HTTP-NOSNIFF-PRESENT"⟩, ⟨⟨"part"⟩, none, some "admission"⟩]⟩
  expects := [⟨"admission", [("area", "m4"), ("check", "admission")]⟩]
  cap := 64

/-- RULES.json, row 4. -/
def rule4 : EachRule where
  row :=
    { rule_id := "fold.http-nosniff-present.doc", profile := "http-observed", schema_version := 1,
      phase := .parseBinding, priority := 1, source_order := 4, input_kind := ["hoa.doc_part"], bindings := ["over"],
      selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "hoa.fold_part", evidence := [], order := [], literal_refs := [], policy_refs := [] }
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
  stamp := ⟨[⟨⟨"for"⟩, none, some "HTTP-NOSNIFF-PRESENT"⟩, ⟨⟨"part"⟩, none, some "doc"⟩]⟩
  expects := [⟨"doc_coverage", [("area", "m4"), ("check", "coverage")]⟩]
  cap := 64

/-- RULES.json, row 5. -/
def rule5 : EachRule where
  row :=
    { rule_id := "fold.http-nosniff-present.nosniff", profile := "http-observed", schema_version := 1,
      phase := .parseBinding, priority := 1, source_order := 5, input_kind := ["hoa.nosniff"], bindings := ["over"],
      selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "hoa.fold_part", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["hoa.nosniff", "hoa.nosniff"]
  relation := "hoa.nosniff"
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
  stamp := ⟨[⟨⟨"for"⟩, none, some "HTTP-NOSNIFF-PRESENT"⟩, ⟨⟨"part"⟩, none, some "nosniff"⟩]⟩
  expects := [⟨"nosniff", [("area", "m4"), ("obligation", "HTTP-NOSNIFF-PRESENT")]⟩]
  cap := 64

/-- RULES.json, row 6. -/
def rule6 : EachRule where
  row :=
    { rule_id := "fold.http-nosniff-present", profile := "http-observed", schema_version := 1, phase := .parseBinding,
      priority := 2, source_order := 6, input_kind := ["hoa.fold_part"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "hoa.obligation", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["hoa.fold_part", "hoa.fold_part"]
  relation := "hoa.fold_part"
  order := .source
  keys := [⟨⟨"for"⟩, .string⟩]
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
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "HTTP-NOSNIFF-PRESENT"⟩]⟩
  expects := [
    ⟨"fold.http-nosniff-present.admission", [("for", "HTTP-NOSNIFF-PRESENT"), ("part", "admission")]⟩,
    ⟨"fold.http-nosniff-present.doc", [("for", "HTTP-NOSNIFF-PRESENT"), ("part", "doc")]⟩,
    ⟨"fold.http-nosniff-present.nosniff", [("for", "HTTP-NOSNIFF-PRESENT"), ("part", "nosniff")]⟩]
  cap := 64

/-- RULES.json: the rows in the file's order. -/
def rules : List EachRule :=
  [rule0, rule1, rule2, rule3, rule4, rule5, rule6]

/-- KINDS.maker.json's kinds. -/
def makerKinds : List KindDecl :=
  [
    ⟨"ho.raw_file", [⟨"file", .string, false, some ["http_facts", "collection_sidecar"], .identity, none, none⟩, ⟨"state", .string, false, some ["object", "absent", "unreadable", "not_object"], .value, none, none⟩], none⟩,
    ⟨"ho.doc", [⟨"doc", .string, false, some ["bundle"], .identity, none, none⟩, ⟨"selection_read", .string, false, some ["complete", "unread", "empty", "id_unreadable"], .value, none, none⟩, ⟨"records_read", .string, false, some ["complete", "unread", "item_unreadable", "id_twice", "not_selected"], .value, none, none⟩, ⟨"withheld_read", .string, false, some ["complete", "unread", "row_unreadable", "row_twice"], .value, none, none⟩], none⟩,
    ⟨"ho.nosniff_entry", [⟨"endpoint", .string, false, none, .identity, none, none⟩, ⟨"index", .integer, false, none, .identity, none, none⟩, ⟨"entry_status", .string, false, some ["observed", "representation"], .value, none, none⟩], none⟩,
    ⟨"ho.withheld", [⟨"endpoint", .string, false, none, .identity, none, none⟩, ⟨"line", .integer, false, none, .identity, none, none⟩, ⟨"name", .string, false, some ["unknown", "known_not_allowlisted", "allowlisted.content-length", "allowlisted.transfer-encoding", "allowlisted.location", "allowlisted.strict-transport-security", "allowlisted.content-security-policy", "allowlisted.content-security-policy-report-only", "allowlisted.x-content-type-options", "allowlisted.referrer-policy", "allowlisted.set-cookie", "allowlisted.cache-control"], .value, none, none⟩, ⟨"how", .string, false, some ["read_value_withheld", "not_read"], .value, none, none⟩], none⟩,
    ⟨"ho.endpoint", [⟨"endpoint", .string, false, none, .identity, none, none⟩, ⟨"records_read", .string, false, some ["complete", "unread", "item_unreadable", "id_twice", "not_selected"], .value, none, none⟩, ⟨"record", .string, false, some ["present", "absent", "endpoints_not_read"], .value, none, none⟩, ⟨"capture", .string, false, some ["observed", "not_observed", "other", "no_record", "endpoints_not_read"], .value, none, none⟩, ⟨"head_word", .string, false, some ["complete", "not_complete", "unread"], .value, none, none⟩, ⟨"header_coverage", .string, false, some ["complete", "unknown", "unread"], .value, none, none⟩, ⟨"status_code", .string, false, some ["405", "501", "other", "unread"], .value, none, none⟩, ⟨"policy_status", .string, false, some ["observed", "not_observed", "unread"], .value, none, none⟩, ⟨"entries_read", .string, false, some ["listed", "empty", "unread", "item_unreadable"], .value, none, none⟩, ⟨"withheld_read", .string, false, some ["complete", "unread", "row_unreadable", "row_twice"], .value, none, none⟩, ⟨"name_fields", .string, false, some ["none_named", "each_listed", "one_unlisted", "unread"], .value, none, none⟩], none⟩,
    ⟨"ho.intake", [⟨"doc", .string, false, some ["bundle"], .identity, none, none⟩, ⟨"word", .string, false, some ["accepts"], .value, none, none⟩, ⟨"intake_sha256", .string, false, none, .value, none, none⟩, ⟨"helper_sha256", .string, false, none, .value, none, none⟩], none⟩]

/-- KINDS.answers.json's kinds. -/
def answerKinds : List KindDecl :=
  [
    ⟨"hoa.admission_part", [⟨"file", .string, true, some ["http_facts", "collection_sidecar"], .identity, none, none⟩, ⟨"area", .string, false, some ["m4"], .identity, none, none⟩, ⟨"check", .string, false, some ["admission"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "deviates", "representation", "not_observed", "collector_cannot_tell_cause", "missing_baseline", "needs_intent", "vacuous", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"hoa.doc_part", [⟨"doc", .string, true, some ["bundle"], .identity, none, none⟩, ⟨"area", .string, false, some ["m4"], .identity, none, none⟩, ⟨"check", .string, false, some ["coverage"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "deviates", "representation", "not_observed", "collector_cannot_tell_cause", "missing_baseline", "needs_intent", "vacuous", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"hoa.nosniff", [⟨"endpoint", .string, true, none, .identity, none, none⟩, ⟨"area", .string, false, some ["m4"], .identity, none, none⟩, ⟨"obligation", .string, false, some ["HTTP-NOSNIFF-PRESENT"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "deviates", "representation", "not_observed", "collector_cannot_tell_cause", "missing_baseline", "needs_intent", "vacuous", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"hoa.fold_part", [⟨"for", .string, false, some ["HTTP-NOSNIFF-PRESENT"], .identity, none, none⟩, ⟨"part", .string, false, some ["admission", "doc", "nosniff"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "deviates", "representation", "not_observed", "collector_cannot_tell_cause", "missing_baseline", "needs_intent", "vacuous", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"hoa.obligation", [⟨"obligation", .string, false, some ["HTTP-NOSNIFF-PRESENT", "HTTP-CACHE-NO-STORE", "HTTP-STS-PRESENT", "HTTP-FRAMING-CL-TE", "HTTP-FRAMING-TE-STATUS", "HTTP-FRAMING-CL-STATUS", "HTTP-NO-SET-COOKIE", "HTTP-STS-GRAMMAR", "HTTP-STS-MULTIPLICITY"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "deviates", "representation", "not_observed", "collector_cannot_tell_cause", "missing_baseline", "needs_intent", "vacuous", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩]

/-- The member lookups the two kinds files declare. -/
def members : List Member :=
  [
    ⟨"ho.endpoint", ["endpoint"], "ns_obs", "ho.nosniff_entry", [(.operand "endpoint", "endpoint"), (.literal (.str "observed"), "entry_status")], "found", "none_found", .at "entries_read" "listed"⟩,
    ⟨"ho.endpoint", ["endpoint"], "ns_rep", "ho.nosniff_entry", [(.operand "endpoint", "endpoint"), (.literal (.str "representation"), "entry_status")], "found", "none_found", .at "entries_read" "listed"⟩,
    ⟨"ho.endpoint", ["endpoint"], "ns_held", "ho.withheld", [(.operand "endpoint", "endpoint"), (.literal (.str "allowlisted.x-content-type-options"), "name"), (.literal (.str "not_read"), "how")], "withheld", "none_withheld", .at "withheld_read" "complete"⟩,
    ⟨"ho.endpoint", ["endpoint"], "any_unknown", "ho.withheld", [(.operand "endpoint", "endpoint"), (.literal (.str "unknown"), "name")], "found_unknown", "none_unknown", .at "withheld_read" "complete"⟩]

/-- Every lookup the two kinds files declare: a membership, a copy or a count. -/
def lookups : List Lookup :=
  [
    .member ⟨"ho.endpoint", ["endpoint"], "ns_obs", "ho.nosniff_entry", [(.operand "endpoint", "endpoint"), (.literal (.str "observed"), "entry_status")], "found", "none_found", .at "entries_read" "listed"⟩,
    .member ⟨"ho.endpoint", ["endpoint"], "ns_rep", "ho.nosniff_entry", [(.operand "endpoint", "endpoint"), (.literal (.str "representation"), "entry_status")], "found", "none_found", .at "entries_read" "listed"⟩,
    .member ⟨"ho.endpoint", ["endpoint"], "ns_held", "ho.withheld", [(.operand "endpoint", "endpoint"), (.literal (.str "allowlisted.x-content-type-options"), "name"), (.literal (.str "not_read"), "how")], "withheld", "none_withheld", .at "withheld_read" "complete"⟩,
    .member ⟨"ho.endpoint", ["endpoint"], "any_unknown", "ho.withheld", [(.operand "endpoint", "endpoint"), (.literal (.str "unknown"), "name")], "found_unknown", "none_unknown", .at "withheld_read" "complete"⟩]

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

end Assure.HttpObservedNosniffRules
