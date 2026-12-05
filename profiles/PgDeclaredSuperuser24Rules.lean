import profiles.RuleSetLookups
import profiles.RuleSetGaps
import grammar.OpsFold

/-! A profile group's rule set of the fourteenth operator as a term in the operator model's own types: the
print of tools/profile_rules_lean.py over the group's four files RULES.json, KINDS.maker.json,
KINDS.answers.json and WORDS.json, whose sha256 `source` holds. No line of this file is written by hand, and
it holds no theorem. What the term carries of the four files and what it leaves out is the program's own
text. -/

namespace Assure.PgDeclaredSuperuser24Rules

open Assure.Vocab Assure.Ops Assure.RuleSet

/-- The four files this term is the print of, each with the sha256 of its bytes. -/
def source : List (String × String) :=
  [
    ("RULES.json", "ea6bc313c87917ceb8c15b2d1fb7389909615b185e5372cf7634f3fcc13e2741"),
    ("KINDS.maker.json", "ee7948c31a5c4a9d4e919f1dc073bfbf57d8ae2a5f3502e64d27836e54407982"),
    ("KINDS.answers.json", "55d5f6d35d3773178e1fc897f5e2fecf1328dc1991ade05a0211ffa467ff7c3b"),
    ("WORDS.json", "017cb3c737b7ca0f5e30911613dead461509e88de46057a2d0669e916b65b0e8")]

/-- RULES.json, row 0. -/
def rule0 : EachRule where
  row :=
    { rule_id := "su2", profile := "pg-declared", schema_version := 1, phase := .parseBinding, priority := 0,
      source_order := 0, input_kind := ["pd.su_case"], bindings := ["over"], selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 16384, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.su2", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pd.su_case", "pd.su_case"]
  relation := "pd.su_case"
  order := .source
  keys := [⟨⟨"role"⟩, .string⟩, ⟨⟨"target"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.member, ⟨"target_class"⟩, "", ["all_data", "database_owner", "other"], none⟩], .selection, some "no_case"⟩,
    ⟨2, [⟨.literal, ⟨"target_listed"⟩, "false", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨4, [⟨.literal, ⟨"edges_read"⟩, "dbo_end", [], none⟩, ⟨.literal, ⟨"major"⟩, "18", [], none⟩], .selection, some "representation"⟩,
    ⟨5, [⟨.literal, ⟨"edges_read"⟩, "dbo_end", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨6, [⟨.member, ⟨"edges_read"⟩, "", ["unread", "row_unreadable", "end_no_role", "cycle", "over_bound"], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"collection_read"⟩, "not_complete", [], none⟩], .selection, some "not_observed"⟩,
    ⟨8, [⟨.literal, ⟨"permitted"⟩, "not_of_type", [], none⟩], .selection, some "not_evaluated"⟩,
    ⟨9, [⟨.literal, ⟨"reach"⟩, "not_member", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"reach"⟩, "member", [], none⟩, ⟨.literal, ⟨"stock"⟩, "true", [], none⟩], .selection, some "holds"⟩,
    ⟨11, [⟨.literal, ⟨"reach"⟩, "member", [], none⟩, ⟨.literal, ⟨"collected"⟩, "true", [], none⟩], .selection, some "holds"⟩,
    ⟨12, [⟨.literal, ⟨"reach"⟩, "member", [], none⟩, ⟨.literal, ⟨"permitted"⟩, "listed", [], none⟩], .selection, some "holds"⟩,
    ⟨13, [⟨.literal, ⟨"reach"⟩, "member", [], none⟩, ⟨.literal, ⟨"permitted"⟩, "unlisted", [], none⟩, ⟨.literal, ⟨"stock_pinned"⟩, "false", [], none⟩, ⟨.literal, ⟨"role_on_roster"⟩, "true", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨14, [⟨.literal, ⟨"reach"⟩, "member", [], none⟩, ⟨.literal, ⟨"permitted"⟩, "unlisted", [], none⟩], .selection, some "fails"⟩,
    ⟨15, [], .selection, some "not_observed"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "m7"⟩, ⟨⟨"obligation"⟩, none, some "SU-2"⟩]⟩
  expects := []
  cap := 16384

/-- RULES.json, row 1. -/
def rule1 : EachRule where
  row :=
    { rule_id := "su3", profile := "pg-declared", schema_version := 1, phase := .parseBinding, priority := 0,
      source_order := 1, input_kind := ["pd.su_case"], bindings := ["over"], selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 16384, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.su3", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pd.su_case", "pd.su_case"]
  relation := "pd.su_case"
  order := .source
  keys := [⟨⟨"role"⟩, .string⟩, ⟨⟨"target"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.member, ⟨"target_class"⟩, "", ["server_files", "database_owner", "other"], none⟩], .selection, some "no_case"⟩,
    ⟨2, [⟨.literal, ⟨"target_listed"⟩, "false", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨4, [⟨.literal, ⟨"edges_read"⟩, "dbo_end", [], none⟩, ⟨.literal, ⟨"major"⟩, "18", [], none⟩], .selection, some "representation"⟩,
    ⟨5, [⟨.literal, ⟨"edges_read"⟩, "dbo_end", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨6, [⟨.member, ⟨"edges_read"⟩, "", ["unread", "row_unreadable", "end_no_role", "cycle", "over_bound"], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"collection_read"⟩, "not_complete", [], none⟩], .selection, some "not_observed"⟩,
    ⟨8, [⟨.literal, ⟨"permitted"⟩, "not_of_type", [], none⟩], .selection, some "not_evaluated"⟩,
    ⟨9, [⟨.literal, ⟨"reach"⟩, "not_member", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"reach"⟩, "member", [], none⟩, ⟨.literal, ⟨"stock"⟩, "true", [], none⟩], .selection, some "holds"⟩,
    ⟨11, [⟨.literal, ⟨"reach"⟩, "member", [], none⟩, ⟨.literal, ⟨"collected"⟩, "true", [], none⟩], .selection, some "holds"⟩,
    ⟨12, [⟨.literal, ⟨"reach"⟩, "member", [], none⟩, ⟨.literal, ⟨"permitted"⟩, "listed", [], none⟩], .selection, some "holds"⟩,
    ⟨13, [⟨.literal, ⟨"reach"⟩, "member", [], none⟩, ⟨.literal, ⟨"permitted"⟩, "unlisted", [], none⟩, ⟨.literal, ⟨"stock_pinned"⟩, "false", [], none⟩, ⟨.literal, ⟨"role_on_roster"⟩, "true", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨14, [⟨.literal, ⟨"reach"⟩, "member", [], none⟩, ⟨.literal, ⟨"permitted"⟩, "unlisted", [], none⟩], .selection, some "fails"⟩,
    ⟨15, [], .selection, some "not_observed"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "m7"⟩, ⟨⟨"obligation"⟩, none, some "SU-3"⟩]⟩
  expects := []
  cap := 16384

/-- RULES.json, row 2. -/
def rule2 : EachRule where
  row :=
    { rule_id := "su4", profile := "pg-declared", schema_version := 1, phase := .parseBinding, priority := 0,
      source_order := 2, input_kind := ["pd.su_case"], bindings := ["over"], selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 16384, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.su4", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pd.su_case", "pd.su_case"]
  relation := "pd.su_case"
  order := .source
  keys := [⟨⟨"role"⟩, .string⟩, ⟨⟨"target"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.member, ⟨"target_class"⟩, "", ["server_files", "all_data", "database_owner"], none⟩], .selection, some "no_case"⟩,
    ⟨2, [⟨.literal, ⟨"target_listed"⟩, "false", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨3, [⟨.member, ⟨"owner_state"⟩, "", ["absent", "not_text", "not_role"], none⟩], .selection, some "not_evaluated"⟩,
    ⟨4, [⟨.literal, ⟨"edges_read"⟩, "dbo_end", [], none⟩, ⟨.literal, ⟨"major"⟩, "18", [], none⟩], .selection, some "representation"⟩,
    ⟨5, [⟨.literal, ⟨"edges_read"⟩, "dbo_end", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨6, [⟨.member, ⟨"edges_read"⟩, "", ["unread", "row_unreadable", "end_no_role", "cycle", "over_bound"], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"collection_read"⟩, "not_complete", [], none⟩], .selection, some "not_observed"⟩,
    ⟨8, [⟨.literal, ⟨"permitted"⟩, "not_of_type", [], none⟩], .selection, some "not_evaluated"⟩,
    ⟨9, [⟨.literal, ⟨"reach"⟩, "not_member", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"reach"⟩, "member", [], none⟩, ⟨.literal, ⟨"stock"⟩, "true", [], none⟩], .selection, some "holds"⟩,
    ⟨11, [⟨.literal, ⟨"reach"⟩, "member", [], none⟩, ⟨.literal, ⟨"collected"⟩, "true", [], none⟩], .selection, some "holds"⟩,
    ⟨12, [⟨.literal, ⟨"reach"⟩, "member", [], none⟩, ⟨.literal, ⟨"permitted"⟩, "listed", [], none⟩], .selection, some "holds"⟩,
    ⟨13, [⟨.literal, ⟨"reach"⟩, "member", [], none⟩, ⟨.literal, ⟨"permitted"⟩, "unlisted", [], none⟩, ⟨.literal, ⟨"stock_pinned"⟩, "false", [], none⟩, ⟨.literal, ⟨"role_on_roster"⟩, "true", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨14, [⟨.literal, ⟨"reach"⟩, "member", [], none⟩, ⟨.literal, ⟨"permitted"⟩, "unlisted", [], none⟩], .selection, some "fails"⟩,
    ⟨15, [], .selection, some "not_observed"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "m7"⟩, ⟨⟨"obligation"⟩, none, some "SU-4"⟩]⟩
  expects := []
  cap := 16384

/-- RULES.json, row 3. -/
def rule3 : EachRule where
  row :=
    { rule_id := "su4o", profile := "pg-declared", schema_version := 1, phase := .parseBinding, priority := 0,
      source_order := 3, input_kind := ["pd.su_case"], bindings := ["over"], selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 16384, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.su4_owner", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pd.su_case", "pd.su_case"]
  relation := "pd.su_case"
  order := .source
  keys := [⟨⟨"role"⟩, .string⟩, ⟨⟨"target"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.member, ⟨"target_class"⟩, "", ["server_files", "all_data", "other"], none⟩], .selection, some "no_case"⟩,
    ⟨2, [⟨.literal, ⟨"target_listed"⟩, "false", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨3, [⟨.member, ⟨"owner_state"⟩, "", ["absent", "not_text", "not_role"], none⟩], .selection, some "not_evaluated"⟩,
    ⟨4, [⟨.literal, ⟨"edges_read"⟩, "dbo_end", [], none⟩, ⟨.literal, ⟨"major"⟩, "18", [], none⟩], .selection, some "representation"⟩,
    ⟨5, [⟨.literal, ⟨"edges_read"⟩, "dbo_end", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨6, [⟨.member, ⟨"edges_read"⟩, "", ["unread", "row_unreadable", "end_no_role", "cycle", "over_bound"], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"collection_read"⟩, "not_complete", [], none⟩], .selection, some "not_observed"⟩,
    ⟨8, [⟨.literal, ⟨"permitted"⟩, "not_of_type", [], none⟩], .selection, some "not_evaluated"⟩,
    ⟨9, [⟨.literal, ⟨"owner_current"⟩, "differs", [], none⟩], .selection, some "representation"⟩,
    ⟨10, [⟨.member, ⟨"owner_current"⟩, "", ["not_shown", "not_known"], none⟩], .selection, some "not_observed"⟩,
    ⟨11, [⟨.literal, ⟨"owner_reach"⟩, "is_owner", [], none⟩], .selection, some "holds"⟩,
    ⟨12, [⟨.literal, ⟨"owner_reach"⟩, "not_reaches", [], none⟩], .selection, some "holds"⟩,
    ⟨13, [⟨.literal, ⟨"owner_reach"⟩, "reaches", [], none⟩, ⟨.literal, ⟨"permitted"⟩, "listed", [], none⟩], .selection, some "holds"⟩,
    ⟨14, [⟨.literal, ⟨"owner_reach"⟩, "reaches", [], none⟩, ⟨.literal, ⟨"permitted"⟩, "unlisted", [], none⟩], .selection, some "fails"⟩,
    ⟨15, [], .selection, some "not_observed"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "m7"⟩, ⟨⟨"obligation"⟩, none, some "SU-4"⟩]⟩
  expects := []
  cap := 16384

/-- RULES.json, row 4. -/
def rule4 : EachRule where
  row :=
    { rule_id := "fold.su-2.su2", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 4, input_kind := ["pda.su2"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.fold_part_su2", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["pda.su2", "pda.su2"]
  relation := "pda.su2"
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
  stamp := ⟨[⟨⟨"for"⟩, none, some "SU-2"⟩, ⟨⟨"part"⟩, none, some "su2"⟩]⟩
  expects := [⟨"su2", [("area", "m7"), ("obligation", "SU-2")]⟩]
  cap := 64

/-- RULES.json, row 5. -/
def rule5 : EachRule where
  row :=
    { rule_id := "fold.su-2.premr", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 5, input_kind := ["pda.premr_part"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.fold_part_su2", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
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
  stamp := ⟨[⟨⟨"for"⟩, none, some "SU-2"⟩, ⟨⟨"part"⟩, none, some "premr"⟩]⟩
  expects := [⟨"premrelease", [("area", "premises"), ("check", "release_conflict")]⟩]
  cap := 64

/-- RULES.json, row 6. -/
def rule6 : EachRule where
  row :=
    { rule_id := "fold.su-2.b67p_m7", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 6, input_kind := ["pda.b67p_m7"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.fold_part_su2", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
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
  stamp := ⟨[⟨⟨"for"⟩, none, some "SU-2"⟩, ⟨⟨"part"⟩, none, some "b67p_m7"⟩]⟩
  expects := [
    ⟨"b67p_m7_prefix", [("area", "m7"), ("check", "m7_prefix")]⟩,
    ⟨"b67p_m7_name_empty", [("area", "m7"), ("check", "m7_name_empty")]⟩,
    ⟨"b67p_m7_name_long", [("area", "m7"), ("check", "m7_name_long")]⟩,
    ⟨"b67p_m7_name_public", [("area", "m7"), ("check", "m7_name_public")]⟩,
    ⟨"b67p_m7_declname", [("area", "m7"), ("check", "m7_declname")]⟩]
  cap := 64

/-- RULES.json, row 7. -/
def rule7 : EachRule where
  row :=
    { rule_id := "fold.su-2.b67p_m7_k2", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 7, input_kind := ["pda.b67p_m7_k2"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.fold_part_su2", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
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
  stamp := ⟨[⟨⟨"for"⟩, none, some "SU-2"⟩, ⟨⟨"part"⟩, none, some "b67p_m7_k2"⟩]⟩
  expects := [⟨"b67p_m7_roles_twice", [("area", "m7"), ("check", "m7_roles_twice")]⟩]
  cap := 64

/-- RULES.json, row 8. -/
def rule8 : EachRule where
  row :=
    { rule_id := "fold.su-2", profile := "pg-declared", schema_version := 1, phase := .parseBinding, priority := 2,
      source_order := 8, input_kind := ["pda.fold_part_su2"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.obligation", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pda.fold_part_su2", "pda.fold_part_su2"]
  relation := "pda.fold_part_su2"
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
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "SU-2"⟩]⟩
  expects := [
    ⟨"fold.su-2.su2", [("for", "SU-2"), ("part", "su2")]⟩,
    ⟨"fold.su-2.premr", [("for", "SU-2"), ("part", "premr")]⟩,
    ⟨"fold.su-2.b67p_m7", [("for", "SU-2"), ("part", "b67p_m7")]⟩,
    ⟨"fold.su-2.b67p_m7_k2", [("for", "SU-2"), ("part", "b67p_m7_k2")]⟩]
  cap := 64

/-- RULES.json, row 9. -/
def rule9 : EachRule where
  row :=
    { rule_id := "fold.su-3.su3", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 9, input_kind := ["pda.su3"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.fold_part_su3", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["pda.su3", "pda.su3"]
  relation := "pda.su3"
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
  stamp := ⟨[⟨⟨"for"⟩, none, some "SU-3"⟩, ⟨⟨"part"⟩, none, some "su3"⟩]⟩
  expects := [⟨"su3", [("area", "m7"), ("obligation", "SU-3")]⟩]
  cap := 64

/-- RULES.json, row 10. -/
def rule10 : EachRule where
  row :=
    { rule_id := "fold.su-3.premr", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 10, input_kind := ["pda.premr_part"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.fold_part_su3", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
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
  stamp := ⟨[⟨⟨"for"⟩, none, some "SU-3"⟩, ⟨⟨"part"⟩, none, some "premr"⟩]⟩
  expects := [⟨"premrelease", [("area", "premises"), ("check", "release_conflict")]⟩]
  cap := 64

/-- RULES.json, row 11. -/
def rule11 : EachRule where
  row :=
    { rule_id := "fold.su-3.b67p_m7", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 11, input_kind := ["pda.b67p_m7"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.fold_part_su3", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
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
  stamp := ⟨[⟨⟨"for"⟩, none, some "SU-3"⟩, ⟨⟨"part"⟩, none, some "b67p_m7"⟩]⟩
  expects := [
    ⟨"b67p_m7_prefix", [("area", "m7"), ("check", "m7_prefix")]⟩,
    ⟨"b67p_m7_name_empty", [("area", "m7"), ("check", "m7_name_empty")]⟩,
    ⟨"b67p_m7_name_long", [("area", "m7"), ("check", "m7_name_long")]⟩,
    ⟨"b67p_m7_name_public", [("area", "m7"), ("check", "m7_name_public")]⟩,
    ⟨"b67p_m7_declname", [("area", "m7"), ("check", "m7_declname")]⟩]
  cap := 64

/-- RULES.json, row 12. -/
def rule12 : EachRule where
  row :=
    { rule_id := "fold.su-3.b67p_m7_k2", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 12, input_kind := ["pda.b67p_m7_k2"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.fold_part_su3", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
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
  stamp := ⟨[⟨⟨"for"⟩, none, some "SU-3"⟩, ⟨⟨"part"⟩, none, some "b67p_m7_k2"⟩]⟩
  expects := [⟨"b67p_m7_roles_twice", [("area", "m7"), ("check", "m7_roles_twice")]⟩]
  cap := 64

/-- RULES.json, row 13. -/
def rule13 : EachRule where
  row :=
    { rule_id := "fold.su-3", profile := "pg-declared", schema_version := 1, phase := .parseBinding, priority := 2,
      source_order := 13, input_kind := ["pda.fold_part_su3"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.obligation", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pda.fold_part_su3", "pda.fold_part_su3"]
  relation := "pda.fold_part_su3"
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
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "SU-3"⟩]⟩
  expects := [
    ⟨"fold.su-3.su3", [("for", "SU-3"), ("part", "su3")]⟩,
    ⟨"fold.su-3.premr", [("for", "SU-3"), ("part", "premr")]⟩,
    ⟨"fold.su-3.b67p_m7", [("for", "SU-3"), ("part", "b67p_m7")]⟩,
    ⟨"fold.su-3.b67p_m7_k2", [("for", "SU-3"), ("part", "b67p_m7_k2")]⟩]
  cap := 64

/-- RULES.json, row 14. -/
def rule14 : EachRule where
  row :=
    { rule_id := "fold.su-4.su4", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 14, input_kind := ["pda.su4"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.fold_part_su4", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["pda.su4", "pda.su4"]
  relation := "pda.su4"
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
  stamp := ⟨[⟨⟨"for"⟩, none, some "SU-4"⟩, ⟨⟨"part"⟩, none, some "su4"⟩]⟩
  expects := [⟨"su4", [("area", "m7"), ("obligation", "SU-4")]⟩]
  cap := 64

/-- RULES.json, row 15. -/
def rule15 : EachRule where
  row :=
    { rule_id := "fold.su-4.su4_owner", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 15, input_kind := ["pda.su4_owner"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.fold_part_su4", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["pda.su4_owner", "pda.su4_owner"]
  relation := "pda.su4_owner"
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
  stamp := ⟨[⟨⟨"for"⟩, none, some "SU-4"⟩, ⟨⟨"part"⟩, none, some "su4_owner"⟩]⟩
  expects := [⟨"su4o", [("area", "m7"), ("obligation", "SU-4")]⟩]
  cap := 64

/-- RULES.json, row 16. -/
def rule16 : EachRule where
  row :=
    { rule_id := "fold.su-4.premr", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 16, input_kind := ["pda.premr_part"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.fold_part_su4", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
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
  stamp := ⟨[⟨⟨"for"⟩, none, some "SU-4"⟩, ⟨⟨"part"⟩, none, some "premr"⟩]⟩
  expects := [⟨"premrelease", [("area", "premises"), ("check", "release_conflict")]⟩]
  cap := 64

/-- RULES.json, row 17. -/
def rule17 : EachRule where
  row :=
    { rule_id := "fold.su-4.b67p_m7", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 17, input_kind := ["pda.b67p_m7"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.fold_part_su4", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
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
  stamp := ⟨[⟨⟨"for"⟩, none, some "SU-4"⟩, ⟨⟨"part"⟩, none, some "b67p_m7"⟩]⟩
  expects := [
    ⟨"b67p_m7_prefix", [("area", "m7"), ("check", "m7_prefix")]⟩,
    ⟨"b67p_m7_name_empty", [("area", "m7"), ("check", "m7_name_empty")]⟩,
    ⟨"b67p_m7_name_long", [("area", "m7"), ("check", "m7_name_long")]⟩,
    ⟨"b67p_m7_name_public", [("area", "m7"), ("check", "m7_name_public")]⟩,
    ⟨"b67p_m7_declname", [("area", "m7"), ("check", "m7_declname")]⟩]
  cap := 64

/-- RULES.json, row 18. -/
def rule18 : EachRule where
  row :=
    { rule_id := "fold.su-4.b67p_m7_k2", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 18, input_kind := ["pda.b67p_m7_k2"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.fold_part_su4", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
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
  stamp := ⟨[⟨⟨"for"⟩, none, some "SU-4"⟩, ⟨⟨"part"⟩, none, some "b67p_m7_k2"⟩]⟩
  expects := [⟨"b67p_m7_roles_twice", [("area", "m7"), ("check", "m7_roles_twice")]⟩]
  cap := 64

/-- RULES.json, row 19. -/
def rule19 : EachRule where
  row :=
    { rule_id := "fold.su-4", profile := "pg-declared", schema_version := 1, phase := .parseBinding, priority := 2,
      source_order := 19, input_kind := ["pda.fold_part_su4"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.obligation", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pda.fold_part_su4", "pda.fold_part_su4"]
  relation := "pda.fold_part_su4"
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
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "SU-4"⟩]⟩
  expects := [
    ⟨"fold.su-4.su4", [("for", "SU-4"), ("part", "su4")]⟩,
    ⟨"fold.su-4.su4_owner", [("for", "SU-4"), ("part", "su4_owner")]⟩,
    ⟨"fold.su-4.premr", [("for", "SU-4"), ("part", "premr")]⟩,
    ⟨"fold.su-4.b67p_m7", [("for", "SU-4"), ("part", "b67p_m7")]⟩,
    ⟨"fold.su-4.b67p_m7_k2", [("for", "SU-4"), ("part", "b67p_m7_k2")]⟩]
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
    ⟨"pd.su_case", [⟨"role", .string, false, none, .identity, none, none⟩, ⟨"target", .string, false, none, .identity, none, none⟩, ⟨"target_class", .string, false, some ["server_files", "all_data", "database_owner", "other"], .value, none, none⟩, ⟨"major", .string, false, some ["14", "15", "16", "17", "18"], .value, none, none⟩, ⟨"edges_read", .string, false, some ["complete", "unread", "row_unreadable", "end_no_role", "dbo_end", "cycle", "over_bound"], .value, none, none⟩, ⟨"reach", .string, false, some ["member", "not_member", "not_known"], .value, none, none⟩, ⟨"permitted", .string, false, some ["listed", "unlisted", "no_key", "not_of_type"], .value, none, none⟩, ⟨"stock", .boolean, false, none, .value, none, none⟩, ⟨"collection_read", .string, false, some ["complete", "absent", "not_complete"], .value, none, none⟩, ⟨"collected", .boolean, false, none, .value, none, none⟩, ⟨"owner_state", .string, false, some ["role", "not_role", "absent", "not_text"], .value, none, none⟩, ⟨"owner_reach", .string, false, some ["is_owner", "reaches", "not_reaches", "not_known"], .value, none, none⟩, ⟨"roles_read", .string, false, some ["complete"], .value, none, none⟩, ⟨"target_listed", .boolean, false, none, .value, none, none⟩, ⟨"stock_pinned", .boolean, false, none, .value, none, none⟩, ⟨"role_on_roster", .boolean, false, none, .value, none, none⟩, ⟨"owner_current", .string, false, some ["same", "differs", "not_shown", "not_known"], .value, none, none⟩], none⟩]

/-- KINDS.answers.json's kinds. -/
def answerKinds : List KindDecl :=
  [
    ⟨"pda.premr_part", [⟨"doc", .string, true, some ["server"], .identity, none, none⟩, ⟨"area", .string, false, some ["premises"], .identity, none, none⟩, ⟨"check", .string, false, some ["release_conflict"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "missing_method", "our_limit", "missing_premise", "vacuous", "not_observed", "no_case", "representation", "not_evaluated"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"pda.b67p_m7", [⟨"b67p_at", .string, true, none, .identity, none, none⟩, ⟨"area", .string, false, some ["m7"], .identity, none, none⟩, ⟨"check", .string, false, some ["m7_prefix", "m7_name_empty", "m7_name_long", "m7_name_public", "m7_declname", "m7_roles_twice"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "missing_method", "our_limit", "missing_premise", "vacuous", "not_observed", "no_case", "representation", "not_evaluated"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"pda.b67p_m7_k2", [⟨"b67p_at", .string, true, some ["declaration"], .identity, none, none⟩, ⟨"area", .string, false, some ["m7"], .identity, none, none⟩, ⟨"check", .string, false, some ["m7_prefix", "m7_name_empty", "m7_name_long", "m7_name_public", "m7_declname", "m7_roles_twice"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "missing_method", "our_limit", "missing_premise", "vacuous", "not_observed", "no_case", "representation", "not_evaluated"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"pda.su2", [⟨"role", .string, true, none, .identity, none, none⟩, ⟨"target", .string, true, none, .identity, none, none⟩, ⟨"area", .string, false, some ["m7"], .identity, none, none⟩, ⟨"obligation", .string, false, some ["SU-2"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "missing_method", "our_limit", "missing_premise", "vacuous", "not_observed", "no_case", "representation", "not_evaluated"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"pda.su3", [⟨"role", .string, true, none, .identity, none, none⟩, ⟨"target", .string, true, none, .identity, none, none⟩, ⟨"area", .string, false, some ["m7"], .identity, none, none⟩, ⟨"obligation", .string, false, some ["SU-3"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "missing_method", "our_limit", "missing_premise", "vacuous", "not_observed", "no_case", "representation", "not_evaluated"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"pda.su4", [⟨"role", .string, true, none, .identity, none, none⟩, ⟨"target", .string, true, none, .identity, none, none⟩, ⟨"area", .string, false, some ["m7"], .identity, none, none⟩, ⟨"obligation", .string, false, some ["SU-4"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "missing_method", "our_limit", "missing_premise", "vacuous", "not_observed", "no_case", "representation", "not_evaluated"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"pda.su4_owner", [⟨"role", .string, true, none, .identity, none, none⟩, ⟨"target", .string, true, none, .identity, none, none⟩, ⟨"area", .string, false, some ["m7"], .identity, none, none⟩, ⟨"obligation", .string, false, some ["SU-4"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "missing_method", "our_limit", "missing_premise", "vacuous", "not_observed", "no_case", "representation", "not_evaluated"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"pda.fold_part_su2", [⟨"for", .string, false, some ["SU-2"], .identity, none, none⟩, ⟨"part", .string, false, some ["su2", "premr", "b67p_m7", "b67p_m7_k2"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "missing_method", "our_limit", "missing_premise", "vacuous", "not_observed", "no_case", "representation", "not_evaluated"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"pda.fold_part_su3", [⟨"for", .string, false, some ["SU-3"], .identity, none, none⟩, ⟨"part", .string, false, some ["su3", "premr", "b67p_m7", "b67p_m7_k2"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "missing_method", "our_limit", "missing_premise", "vacuous", "not_observed", "no_case", "representation", "not_evaluated"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"pda.fold_part_su4", [⟨"for", .string, false, some ["SU-4"], .identity, none, none⟩, ⟨"part", .string, false, some ["su4", "su4_owner", "premr", "b67p_m7", "b67p_m7_k2"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "missing_method", "our_limit", "missing_premise", "vacuous", "not_observed", "no_case", "representation", "not_evaluated"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩]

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

end Assure.PgDeclaredSuperuser24Rules
