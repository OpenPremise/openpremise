import profiles.RuleSetLookups
import profiles.RuleSetGaps
import grammar.OpsFold

/-! A profile group's rule set of the fourteenth operator as a term in the operator model's own types: the
print of tools/profile_rules_lean.py over the group's four files RULES.json, KINDS.maker.json,
KINDS.answers.json and WORDS.json, whose sha256 `source` holds. No line of this file is written by hand, and
it holds no theorem. What the term carries of the four files and what it leaves out is the program's own
text. -/

namespace Assure.PgDeclaredLogicalReplicationRules

open Assure.Vocab Assure.Ops Assure.RuleSet

/-- The four files this term is the print of, each with the sha256 of its bytes. -/
def source : List (String × String) :=
  [
    ("RULES.json", "e9bfe31df3258f93c15a80e0064b1278da504a6aaab2e8118942a79b2d41b764"),
    ("KINDS.maker.json", "a8c0e60c2d706297ff66b4cdf46e68f7893b941a2676c82263134235bbad3745"),
    ("KINDS.answers.json", "a05ce4f29f9729215c864cae723b2e8f063dbc3bb7d5317ece39d40c858eee1e"),
    ("WORDS.json", "017cb3c737b7ca0f5e30911613dead461509e88de46057a2d0669e916b65b0e8")]

/-- RULES.json, row 0. -/
def rule0 : EachRule where
  row :=
    { rule_id := "lr.lr-1", profile := "pg-declared", schema_version := 1, phase := .parseBinding, priority := 0,
      source_order := 0, input_kind := ["pd.lr_doc"], bindings := ["over"], selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.obligation", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pd.lr_doc", "pd.lr_doc"]
  relation := "pd.lr_doc"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.member, ⟨"lr_major"⟩, "", ["outside", "not_a_major", "not_integer", "absent", "unread"], none⟩], .selection, some "no_case"⟩,
    ⟨2, [⟨.member, ⟨"sources"⟩, "", ["roles_not_shown", "publications_not_shown", "publication_rels_not_shown", "publication_namespaces_not_shown", "subscriptions_not_shown", "objects_not_shown", "memberships_not_shown"], none⟩], .selection, some "missing_premise"⟩,
    ⟨3, [⟨.literal, ⟨"access_handed"⟩, "false", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨4, [⟨.member, ⟨"roles_read"⟩, "", ["unread", "row_no_name", "name_twice", "no_role"], none⟩], .selection, some "not_observed"⟩,
    ⟨5, [⟨.literal, ⟨"lr_decl"⟩, "not_of_type", [], none⟩], .selection, some "not_observed"⟩,
    ⟨6, [⟨.member, ⟨"pubs_read"⟩, "", ["unread", "not_of_type", "row_not_object"], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.member, ⟨"subs_read"⟩, "", ["unread", "not_of_type", "row_not_object", "withheld"], none⟩], .selection, some "not_observed"⟩,
    ⟨8, [⟨.cmp, ⟨"pub_rows"⟩, "0", [], some .le⟩, ⟨.cmp, ⟨"sub_rows"⟩, "0", [], some .le⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.cmp, ⟨"sub_rows"⟩, "1", [], some .ge⟩], .selection, some "our_limit"⟩,
    ⟨10, [⟨.member, ⟨"rels_read"⟩, "", ["unread", "not_of_type", "row_not_read"], none⟩], .selection, some "not_observed"⟩,
    ⟨11, [⟨.member, ⟨"objects_read"⟩, "", ["unread", "not_of_type", "row_not_read", "name_twice"], none⟩], .selection, some "not_observed"⟩,
    ⟨12, [⟨.literal, ⟨"owners_read"⟩, "not_read", [], none⟩], .selection, some "not_observed"⟩,
    ⟨13, [⟨.cmp, ⟨"tables_named"⟩, "4", [], some .ge⟩], .selection, some "our_limit"⟩,
    ⟨14, [⟨.cmp, ⟨"roles_named"⟩, "5", [], some .ge⟩], .selection, some "our_limit"⟩,
    ⟨15, [⟨.cmp, ⟨"tables_absent"⟩, "1", [], some .ge⟩], .selection, some "representation"⟩,
    ⟨16, [⟨.literal, ⟨"reader"⟩, "absent", [], none⟩], .selection, some "vacuous"⟩,
    ⟨17, [⟨.cmp, ⟨"ns_rows"⟩, "1", [], some .ge⟩], .selection, some "not_observed"⟩,
    ⟨18, [⟨.literal, ⟨"all_tables"⟩, "not_shown", [], none⟩], .selection, some "not_observed"⟩,
    ⟨19, [⟨.literal, ⟨"all_tables"⟩, "some_true", [], none⟩], .selection, some "our_limit"⟩,
    ⟨20, [⟨.cmp, ⟨"rel_tables"⟩, "0", [], some .le⟩], .selection, some "vacuous"⟩,
    ⟨21, [⟨.member, ⟨"lr_major"⟩, "", ["14", "15"], none⟩], .selection, some "missing_premise"⟩,
    ⟨22, [⟨.literal, ⟨"hba_read"⟩, "not_read", [], none⟩], .selection, some "our_limit"⟩,
    ⟨23, [⟨.cmp, ⟨"others_connect"⟩, "1", [], some .ge⟩], .selection, some "fails"⟩,
    ⟨24, [⟨.cmp, ⟨"others_connect"⟩, "0", [], some .le⟩], .selection, some "holds"⟩,
    ⟨25, [], .selection, some "not_observed"⟩]⟩
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "LR-1"⟩]⟩
  expects := []
  cap := 4096

/-- RULES.json, row 1. -/
def rule1 : EachRule where
  row :=
    { rule_id := "lr.lr-1-scope", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 0, source_order := 1, input_kind := ["pd.lr_doc"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.obligation", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pd.lr_doc", "pd.lr_doc"]
  relation := "pd.lr_doc"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.member, ⟨"lr_major"⟩, "", ["outside", "not_a_major", "not_integer", "absent", "unread"], none⟩], .selection, some "no_case"⟩,
    ⟨2, [⟨.member, ⟨"sources"⟩, "", ["roles_not_shown", "publications_not_shown", "publication_rels_not_shown", "publication_namespaces_not_shown", "subscriptions_not_shown", "objects_not_shown", "memberships_not_shown"], none⟩], .selection, some "missing_premise"⟩,
    ⟨3, [⟨.literal, ⟨"access_handed"⟩, "false", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨4, [⟨.member, ⟨"roles_read"⟩, "", ["unread", "row_no_name", "name_twice", "no_role"], none⟩], .selection, some "not_observed"⟩,
    ⟨5, [⟨.literal, ⟨"lr_decl"⟩, "not_of_type", [], none⟩], .selection, some "not_observed"⟩,
    ⟨6, [⟨.member, ⟨"pubs_read"⟩, "", ["unread", "not_of_type", "row_not_object"], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.member, ⟨"subs_read"⟩, "", ["unread", "not_of_type", "row_not_object", "withheld"], none⟩], .selection, some "not_observed"⟩,
    ⟨8, [⟨.cmp, ⟨"pub_rows"⟩, "0", [], some .le⟩, ⟨.cmp, ⟨"sub_rows"⟩, "0", [], some .le⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.cmp, ⟨"sub_rows"⟩, "1", [], some .ge⟩], .selection, some "our_limit"⟩,
    ⟨10, [⟨.member, ⟨"rels_read"⟩, "", ["unread", "not_of_type", "row_not_read"], none⟩], .selection, some "not_observed"⟩,
    ⟨11, [⟨.member, ⟨"objects_read"⟩, "", ["unread", "not_of_type", "row_not_read", "name_twice"], none⟩], .selection, some "not_observed"⟩,
    ⟨12, [⟨.literal, ⟨"owners_read"⟩, "not_read", [], none⟩], .selection, some "not_observed"⟩,
    ⟨13, [⟨.cmp, ⟨"tables_named"⟩, "4", [], some .ge⟩], .selection, some "our_limit"⟩,
    ⟨14, [⟨.cmp, ⟨"roles_named"⟩, "5", [], some .ge⟩], .selection, some "our_limit"⟩,
    ⟨15, [⟨.cmp, ⟨"tables_absent"⟩, "1", [], some .ge⟩], .selection, some "representation"⟩,
    ⟨16, [⟨.cmp, ⟨"ns_rows"⟩, "1", [], some .ge⟩], .selection, some "not_observed"⟩,
    ⟨17, [⟨.literal, ⟨"all_tables"⟩, "not_shown", [], none⟩], .selection, some "not_observed"⟩,
    ⟨18, [⟨.literal, ⟨"all_tables"⟩, "some_true", [], none⟩], .selection, some "our_limit"⟩,
    ⟨19, [⟨.cmp, ⟨"rel_tables"⟩, "0", [], some .le⟩], .selection, some "vacuous"⟩,
    ⟨20, [⟨.member, ⟨"intended_declared"⟩, "", ["absent", "not_of_type", "item_over_length"], none⟩], .selection, some "not_observed"⟩,
    ⟨21, [⟨.cmp, ⟨"outside_intended"⟩, "1", [], some .ge⟩], .selection, some "fails"⟩,
    ⟨22, [⟨.cmp, ⟨"outside_intended"⟩, "0", [], some .le⟩], .selection, some "holds"⟩,
    ⟨23, [], .selection, some "not_observed"⟩]⟩
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "LR-1-SCOPE"⟩]⟩
  expects := []
  cap := 4096

/-- RULES.json, row 2. -/
def rule2 : EachRule where
  row :=
    { rule_id := "lr.lr-2", profile := "pg-declared", schema_version := 1, phase := .parseBinding, priority := 0,
      source_order := 2, input_kind := ["pd.lr_doc"], bindings := ["over"], selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.obligation", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pd.lr_doc", "pd.lr_doc"]
  relation := "pd.lr_doc"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.member, ⟨"lr_major"⟩, "", ["outside", "not_a_major", "not_integer", "absent", "unread"], none⟩], .selection, some "no_case"⟩,
    ⟨2, [⟨.member, ⟨"sources"⟩, "", ["roles_not_shown", "publications_not_shown", "publication_rels_not_shown", "publication_namespaces_not_shown", "subscriptions_not_shown", "objects_not_shown", "memberships_not_shown"], none⟩], .selection, some "missing_premise"⟩,
    ⟨3, [⟨.literal, ⟨"access_handed"⟩, "false", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨4, [⟨.member, ⟨"roles_read"⟩, "", ["unread", "row_no_name", "name_twice", "no_role"], none⟩], .selection, some "not_observed"⟩,
    ⟨5, [⟨.literal, ⟨"lr_decl"⟩, "not_of_type", [], none⟩], .selection, some "not_observed"⟩,
    ⟨6, [⟨.member, ⟨"pubs_read"⟩, "", ["unread", "not_of_type", "row_not_object"], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.member, ⟨"subs_read"⟩, "", ["unread", "not_of_type", "row_not_object", "withheld"], none⟩], .selection, some "not_observed"⟩,
    ⟨8, [⟨.cmp, ⟨"pub_rows"⟩, "0", [], some .le⟩, ⟨.cmp, ⟨"sub_rows"⟩, "0", [], some .le⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.cmp, ⟨"sub_rows"⟩, "1", [], some .ge⟩], .selection, some "our_limit"⟩,
    ⟨10, [⟨.member, ⟨"rels_read"⟩, "", ["unread", "not_of_type", "row_not_read"], none⟩], .selection, some "not_observed"⟩,
    ⟨11, [⟨.member, ⟨"objects_read"⟩, "", ["unread", "not_of_type", "row_not_read", "name_twice"], none⟩], .selection, some "not_observed"⟩,
    ⟨12, [⟨.literal, ⟨"owners_read"⟩, "not_read", [], none⟩], .selection, some "not_observed"⟩,
    ⟨13, [⟨.cmp, ⟨"tables_named"⟩, "4", [], some .ge⟩], .selection, some "our_limit"⟩,
    ⟨14, [⟨.cmp, ⟨"roles_named"⟩, "5", [], some .ge⟩], .selection, some "our_limit"⟩,
    ⟨15, [⟨.cmp, ⟨"tables_absent"⟩, "1", [], some .ge⟩], .selection, some "representation"⟩,
    ⟨16, [⟨.cmp, ⟨"sub_rows"⟩, "0", [], some .le⟩], .selection, some "vacuous"⟩,
    ⟨17, [], .selection, some "our_limit"⟩]⟩
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "LR-2"⟩]⟩
  expects := []
  cap := 4096

/-- RULES.json, row 3. -/
def rule3 : EachRule where
  row :=
    { rule_id := "lr.lr-2-apply", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 0, source_order := 3, input_kind := ["pd.lr_doc"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.obligation", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pd.lr_doc", "pd.lr_doc"]
  relation := "pd.lr_doc"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.member, ⟨"lr_major"⟩, "", ["outside", "not_a_major", "not_integer", "absent", "unread"], none⟩], .selection, some "no_case"⟩,
    ⟨2, [⟨.member, ⟨"sources"⟩, "", ["roles_not_shown", "publications_not_shown", "publication_rels_not_shown", "publication_namespaces_not_shown", "subscriptions_not_shown", "objects_not_shown", "memberships_not_shown"], none⟩], .selection, some "missing_premise"⟩,
    ⟨3, [⟨.literal, ⟨"access_handed"⟩, "false", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨4, [⟨.member, ⟨"roles_read"⟩, "", ["unread", "row_no_name", "name_twice", "no_role"], none⟩], .selection, some "not_observed"⟩,
    ⟨5, [⟨.literal, ⟨"lr_decl"⟩, "not_of_type", [], none⟩], .selection, some "not_observed"⟩,
    ⟨6, [⟨.member, ⟨"pubs_read"⟩, "", ["unread", "not_of_type", "row_not_object"], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.member, ⟨"subs_read"⟩, "", ["unread", "not_of_type", "row_not_object", "withheld"], none⟩], .selection, some "not_observed"⟩,
    ⟨8, [⟨.cmp, ⟨"pub_rows"⟩, "0", [], some .le⟩, ⟨.cmp, ⟨"sub_rows"⟩, "0", [], some .le⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.cmp, ⟨"sub_rows"⟩, "1", [], some .ge⟩], .selection, some "our_limit"⟩,
    ⟨10, [⟨.member, ⟨"rels_read"⟩, "", ["unread", "not_of_type", "row_not_read"], none⟩], .selection, some "not_observed"⟩,
    ⟨11, [⟨.member, ⟨"objects_read"⟩, "", ["unread", "not_of_type", "row_not_read", "name_twice"], none⟩], .selection, some "not_observed"⟩,
    ⟨12, [⟨.literal, ⟨"owners_read"⟩, "not_read", [], none⟩], .selection, some "not_observed"⟩,
    ⟨13, [⟨.cmp, ⟨"tables_named"⟩, "4", [], some .ge⟩], .selection, some "our_limit"⟩,
    ⟨14, [⟨.cmp, ⟨"roles_named"⟩, "5", [], some .ge⟩], .selection, some "our_limit"⟩,
    ⟨15, [⟨.cmp, ⟨"tables_absent"⟩, "1", [], some .ge⟩], .selection, some "representation"⟩,
    ⟨16, [⟨.cmp, ⟨"sub_rows"⟩, "0", [], some .le⟩], .selection, some "vacuous"⟩,
    ⟨17, [], .selection, some "our_limit"⟩]⟩
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "LR-2-APPLY"⟩]⟩
  expects := []
  cap := 4096

/-- RULES.json, row 4. -/
def rule4 : EachRule where
  row :=
    { rule_id := "lr.lr-3", profile := "pg-declared", schema_version := 1, phase := .parseBinding, priority := 0,
      source_order := 4, input_kind := ["pd.lr_doc"], bindings := ["over"], selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.obligation", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pd.lr_doc", "pd.lr_doc"]
  relation := "pd.lr_doc"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.member, ⟨"lr_major"⟩, "", ["outside", "not_a_major", "not_integer", "absent", "unread"], none⟩], .selection, some "no_case"⟩,
    ⟨2, [⟨.member, ⟨"sources"⟩, "", ["roles_not_shown", "publications_not_shown", "publication_rels_not_shown", "publication_namespaces_not_shown", "subscriptions_not_shown", "objects_not_shown", "memberships_not_shown"], none⟩], .selection, some "missing_premise"⟩,
    ⟨3, [⟨.literal, ⟨"access_handed"⟩, "false", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨4, [⟨.member, ⟨"roles_read"⟩, "", ["unread", "row_no_name", "name_twice", "no_role"], none⟩], .selection, some "not_observed"⟩,
    ⟨5, [⟨.literal, ⟨"lr_decl"⟩, "not_of_type", [], none⟩], .selection, some "not_observed"⟩,
    ⟨6, [⟨.member, ⟨"pubs_read"⟩, "", ["unread", "not_of_type", "row_not_object"], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.member, ⟨"subs_read"⟩, "", ["unread", "not_of_type", "row_not_object", "withheld"], none⟩], .selection, some "not_observed"⟩,
    ⟨8, [⟨.cmp, ⟨"pub_rows"⟩, "0", [], some .le⟩, ⟨.cmp, ⟨"sub_rows"⟩, "0", [], some .le⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.cmp, ⟨"sub_rows"⟩, "1", [], some .ge⟩], .selection, some "our_limit"⟩,
    ⟨10, [⟨.member, ⟨"rels_read"⟩, "", ["unread", "not_of_type", "row_not_read"], none⟩], .selection, some "not_observed"⟩,
    ⟨11, [⟨.member, ⟨"objects_read"⟩, "", ["unread", "not_of_type", "row_not_read", "name_twice"], none⟩], .selection, some "not_observed"⟩,
    ⟨12, [⟨.literal, ⟨"owners_read"⟩, "not_read", [], none⟩], .selection, some "not_observed"⟩,
    ⟨13, [⟨.cmp, ⟨"tables_named"⟩, "4", [], some .ge⟩], .selection, some "our_limit"⟩,
    ⟨14, [⟨.cmp, ⟨"roles_named"⟩, "5", [], some .ge⟩], .selection, some "our_limit"⟩,
    ⟨15, [⟨.cmp, ⟨"tables_absent"⟩, "1", [], some .ge⟩], .selection, some "representation"⟩,
    ⟨16, [⟨.member, ⟨"lr_major"⟩, "", ["14", "15"], none⟩], .selection, some "missing_premise"⟩,
    ⟨17, [], .selection, some "not_observed"⟩]⟩
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "LR-3"⟩]⟩
  expects := []
  cap := 4096

/-- RULES.json, row 5. -/
def rule5 : EachRule where
  row :=
    { rule_id := "lr.lr-4", profile := "pg-declared", schema_version := 1, phase := .parseBinding, priority := 0,
      source_order := 5, input_kind := ["pd.lr_doc"], bindings := ["over"], selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.obligation", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pd.lr_doc", "pd.lr_doc"]
  relation := "pd.lr_doc"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.member, ⟨"lr_major"⟩, "", ["outside", "not_a_major", "not_integer", "absent", "unread"], none⟩], .selection, some "no_case"⟩,
    ⟨2, [⟨.member, ⟨"sources"⟩, "", ["roles_not_shown", "publications_not_shown", "publication_rels_not_shown", "publication_namespaces_not_shown", "subscriptions_not_shown", "objects_not_shown", "memberships_not_shown"], none⟩], .selection, some "missing_premise"⟩,
    ⟨3, [⟨.literal, ⟨"access_handed"⟩, "false", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨4, [⟨.member, ⟨"roles_read"⟩, "", ["unread", "row_no_name", "name_twice", "no_role"], none⟩], .selection, some "not_observed"⟩,
    ⟨5, [⟨.literal, ⟨"lr_decl"⟩, "not_of_type", [], none⟩], .selection, some "not_observed"⟩,
    ⟨6, [⟨.member, ⟨"pubs_read"⟩, "", ["unread", "not_of_type", "row_not_object"], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.member, ⟨"subs_read"⟩, "", ["unread", "not_of_type", "row_not_object", "withheld"], none⟩], .selection, some "not_observed"⟩,
    ⟨8, [⟨.cmp, ⟨"pub_rows"⟩, "0", [], some .le⟩, ⟨.cmp, ⟨"sub_rows"⟩, "0", [], some .le⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.cmp, ⟨"sub_rows"⟩, "1", [], some .ge⟩], .selection, some "our_limit"⟩,
    ⟨10, [⟨.member, ⟨"rels_read"⟩, "", ["unread", "not_of_type", "row_not_read"], none⟩], .selection, some "not_observed"⟩,
    ⟨11, [⟨.member, ⟨"objects_read"⟩, "", ["unread", "not_of_type", "row_not_read", "name_twice"], none⟩], .selection, some "not_observed"⟩,
    ⟨12, [⟨.literal, ⟨"owners_read"⟩, "not_read", [], none⟩], .selection, some "not_observed"⟩,
    ⟨13, [⟨.cmp, ⟨"tables_named"⟩, "4", [], some .ge⟩], .selection, some "our_limit"⟩,
    ⟨14, [⟨.cmp, ⟨"roles_named"⟩, "5", [], some .ge⟩], .selection, some "our_limit"⟩,
    ⟨15, [⟨.cmp, ⟨"tables_absent"⟩, "1", [], some .ge⟩], .selection, some "representation"⟩,
    ⟨16, [⟨.member, ⟨"reader"⟩, "", ["absent", "unlisted", "not_read", "not_of_type"], none⟩], .selection, some "not_observed"⟩,
    ⟨17, [⟨.member, ⟨"allow_super"⟩, "", ["not_of_type"], none⟩], .selection, some "not_observed"⟩,
    ⟨18, [⟨.member, ⟨"allow_bypass"⟩, "", ["not_of_type"], none⟩], .selection, some "not_observed"⟩,
    ⟨19, [⟨.literal, ⟨"reader_super"⟩, "true", [], none⟩, ⟨.literal, ⟨"allow_super"⟩, "not_allowed", [], none⟩], .selection, some "fails"⟩,
    ⟨20, [⟨.literal, ⟨"reader_bypass"⟩, "true", [], none⟩, ⟨.literal, ⟨"allow_bypass"⟩, "not_allowed", [], none⟩], .selection, some "fails"⟩,
    ⟨21, [⟨.literal, ⟨"reader_super"⟩, "false", [], none⟩, ⟨.literal, ⟨"reader_bypass"⟩, "false", [], none⟩], .selection, some "holds"⟩,
    ⟨22, [⟨.literal, ⟨"reader_super"⟩, "false", [], none⟩, ⟨.literal, ⟨"reader_bypass"⟩, "true", [], none⟩, ⟨.literal, ⟨"allow_bypass"⟩, "allowed", [], none⟩], .selection, some "holds"⟩,
    ⟨23, [⟨.literal, ⟨"reader_super"⟩, "true", [], none⟩, ⟨.literal, ⟨"allow_super"⟩, "allowed", [], none⟩, ⟨.literal, ⟨"reader_bypass"⟩, "false", [], none⟩], .selection, some "holds"⟩,
    ⟨24, [⟨.literal, ⟨"reader_super"⟩, "true", [], none⟩, ⟨.literal, ⟨"allow_super"⟩, "allowed", [], none⟩, ⟨.literal, ⟨"reader_bypass"⟩, "true", [], none⟩, ⟨.literal, ⟨"allow_bypass"⟩, "allowed", [], none⟩], .selection, some "holds"⟩,
    ⟨25, [], .selection, some "not_observed"⟩]⟩
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "LR-4"⟩]⟩
  expects := []
  cap := 4096

/-- RULES.json: the rows in the file's order. -/
def rules : List EachRule :=
  [rule0, rule1, rule2, rule3, rule4, rule5]

/-- KINDS.maker.json's kinds. -/
def makerKinds : List KindDecl :=
  [
    ⟨"pd.lr_doc", [⟨"doc", .string, false, some ["replication"], .identity, none, none⟩, ⟨"lr_major", .string, false, some ["14", "15", "16", "17", "18", "outside", "not_a_major", "not_integer", "absent", "unread"], .value, none, none⟩, ⟨"roles_read", .string, false, some ["complete", "unread", "row_no_name", "name_twice", "no_role"], .value, none, none⟩, ⟨"sources", .string, false, some ["all_shown", "roles_not_shown", "publications_not_shown", "publication_rels_not_shown", "publication_namespaces_not_shown", "subscriptions_not_shown", "objects_not_shown", "memberships_not_shown"], .value, none, none⟩, ⟨"access_handed", .boolean, false, none, .value, none, none⟩, ⟨"pubs_read", .string, false, some ["complete", "unread", "not_of_type", "row_not_object"], .value, none, none⟩, ⟨"pub_rows", .integer, true, none, .value, none, none⟩, ⟨"subs_read", .string, false, some ["complete", "unread", "not_of_type", "row_not_object", "withheld"], .value, none, none⟩, ⟨"sub_rows", .integer, true, none, .value, none, none⟩, ⟨"lr_decl", .string, false, some ["as_typed", "not_of_type"], .value, none, none⟩, ⟨"rels_read", .string, false, some ["complete", "unread", "not_of_type", "row_not_read"], .value, none, none⟩, ⟨"objects_read", .string, false, some ["complete", "unread", "not_of_type", "row_not_read", "name_twice"], .value, none, none⟩, ⟨"ns_rows", .integer, true, none, .value, none, none⟩, ⟨"all_tables", .string, false, some ["all_false", "some_true", "not_shown"], .value, none, none⟩, ⟨"intended_declared", .string, false, some ["declared", "absent", "not_of_type", "item_over_length"], .value, none, none⟩, ⟨"rel_tables", .integer, true, none, .value, none, none⟩, ⟨"outside_intended", .integer, true, none, .value, none, none⟩, ⟨"tables_absent", .integer, true, none, .value, none, none⟩, ⟨"tables_named", .integer, true, none, .value, none, none⟩, ⟨"roles_named", .integer, true, none, .value, none, none⟩, ⟨"reader", .string, false, some ["absent", "listed", "unlisted", "not_read", "not_of_type"], .value, none, none⟩, ⟨"reader_super", .boolean, true, none, .value, none, none⟩, ⟨"reader_bypass", .boolean, true, none, .value, none, none⟩, ⟨"allow_super", .string, false, some ["allowed", "not_allowed", "not_of_type"], .value, none, none⟩, ⟨"allow_bypass", .string, false, some ["allowed", "not_allowed", "not_of_type"], .value, none, none⟩, ⟨"owners_read", .string, false, some ["read", "not_read"], .value, none, none⟩, ⟨"hba_read", .string, false, some ["read", "not_read", "not_handed"], .value, none, none⟩, ⟨"others_connect", .integer, true, none, .value, none, none⟩], none⟩]

/-- KINDS.answers.json's kinds. -/
def answerKinds : List KindDecl :=
  [
    ⟨"pda.obligation", [⟨"obligation", .string, false, some ["PRIV-1", "PRIV-2", "PRIV-3", "PRIV-4", "PRIV-5", "PRIV-6", "GRANT-OPTION-POLICY", "HBA-1", "HBA-2", "HBA-3", "HBA-4", "HBA-5", "HBA-6", "TLS-1", "TLS-2", "TLS-3", "TLS-4", "TLS-5", "REP-1", "REP-2", "REP-3", "REP-3-CONFIG", "RLS-1", "RLS-2", "RLS-3", "RLS-4", "SD-1", "SD-2", "SD-3", "SD-4", "SU-1", "SU-2", "SU-3", "SU-4", "LR-1", "LR-1-SCOPE", "LR-2", "LR-2-APPLY", "LR-3", "LR-4"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "missing_method", "our_limit", "missing_premise", "vacuous", "not_observed", "no_case", "representation", "not_evaluated"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩]

/-- The member lookups the two kinds files declare. -/
def members : List Member :=
  []

/-- Every lookup the two kinds files declare: a membership, a copy or a count. -/
def lookups : List Lookup :=
  []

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

end Assure.PgDeclaredLogicalReplicationRules
