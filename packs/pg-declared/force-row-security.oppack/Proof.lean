import profiles.RuleSetLookups
import profiles.RuleSetGaps
import grammar.OpsFold

/-! A profile group's rule set of the fourteenth operator as a term in the operator model's own types: the
print of tools/profile_rules_lean.py over the group's four files RULES.json, KINDS.maker.json,
KINDS.answers.json and WORDS.json, whose sha256 `source` holds. No line of this file is written by hand, and
it holds no theorem. What the term carries of the four files and what it leaves out is the program's own
text. -/

namespace Assure.PgDeclaredForceRowSecurityRules

open Assure.Vocab Assure.Ops Assure.RuleSet

/-- The four files this term is the print of, each with the sha256 of its bytes. -/
def source : List (String × String) :=
  [
    ("RULES.json", "9ae6a8204f0674a8dcc4e40db60449f9c59de622a0e1b3ac4ab91e08ce75ca8d"),
    ("KINDS.maker.json", "93a3d576de3d6f3090cfeebf35ac59d9d766cf4314473b971c411c755f4dfd50"),
    ("KINDS.answers.json", "a021123d2660cc70439d04c43b89d3aa6ad2fde9abbb1ac39e661f3df30c580e"),
    ("WORDS.json", "638a1a239bb624ffc61fa08be226a42ff8c7dba4107186be2633fef88721e0e9")]

/-- RULES.json, row 0. -/
def rule0 : EachRule where
  row :=
    { rule_id := "force_row_scope", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 0, source_order := 20100, input_kind := ["pd.rlsp_doc"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.force_row_part", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["pd.rlsp_doc", "pd.rlsp_doc"]
  relation := "pd.rlsp_doc"
  order := .source
  keys := [⟨⟨"id"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"rlsp_prot_shape"⟩, "list", [], none⟩, ⟨.cmp, ⟨"rlsp_prot_count"⟩, "1", [], some .eq⟩, ⟨.literal, ⟨"rlsp_t_rows"⟩, "once", [], none⟩], .selection, some "no_case"⟩,
    ⟨2, [], .selection, some "representation"⟩]⟩
  stamp := ⟨[⟨⟨"for"⟩, none, some "PG-FORCE-ROW-SECURITY"⟩, ⟨⟨"part"⟩, none, some "scope"⟩]⟩
  expects := []
  cap := 4

/-- RULES.json, row 1. -/
def rule1 : EachRule where
  row :=
    { rule_id := "force_row_switches", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 0, source_order := 20101, input_kind := ["pd.rls_doc"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.force_row_part", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["pd.rls_doc", "pd.rls_doc"]
  relation := "pd.rls_doc"
  order := .source
  keys := [⟨⟨"id"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"protected"⟩, "true", [], none⟩, ⟨.literal, ⟨"enabled"⟩, "true", [], none⟩, ⟨.literal, ⟨"force"⟩, "true", [], none⟩], .selection, some "holds"⟩,
    ⟨2, [⟨.literal, ⟨"protected"⟩, "true", [], none⟩, ⟨.literal, ⟨"enabled"⟩, "true", [], none⟩, ⟨.literal, ⟨"force"⟩, "false", [], none⟩], .selection, some "fails"⟩,
    ⟨3, [⟨.literal, ⟨"protected"⟩, "true", [], none⟩, ⟨.literal, ⟨"enabled"⟩, "false", [], none⟩, ⟨.literal, ⟨"force"⟩, "true", [], none⟩], .selection, some "fails"⟩,
    ⟨4, [⟨.literal, ⟨"protected"⟩, "true", [], none⟩, ⟨.literal, ⟨"enabled"⟩, "false", [], none⟩, ⟨.literal, ⟨"force"⟩, "false", [], none⟩], .selection, some "fails"⟩,
    ⟨5, [], .selection, some "representation"⟩]⟩
  stamp := ⟨[⟨⟨"for"⟩, none, some "PG-FORCE-ROW-SECURITY"⟩, ⟨⟨"part"⟩, none, some "switches"⟩]⟩
  expects := []
  cap := 4

/-- RULES.json, row 2. -/
def rule2 : EachRule where
  row :=
    { rule_id := "force_row_release", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 0, source_order := 20102, input_kind := ["pd.server_release"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.force_row_part", evidence := [], order := [], literal_refs := [],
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
  stamp := ⟨[⟨⟨"for"⟩, none, some "PG-FORCE-ROW-SECURITY"⟩, ⟨⟨"part"⟩, none, some "release"⟩]⟩
  expects := []
  cap := 4

/-- RULES.json, row 3. -/
def rule3 : EachRule where
  row :=
    { rule_id := "force_row_answer", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 2, source_order := 20103, input_kind := ["pda.force_row_part"], bindings := ["over"],
      selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.force_row_answer", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["pda.force_row_part", "pda.force_row_part"]
  relation := "pda.force_row_part"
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
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "PG-FORCE-ROW-SECURITY"⟩]⟩
  expects := [
    ⟨"force_row_scope", [("for", "PG-FORCE-ROW-SECURITY"), ("part", "scope")]⟩,
    ⟨"force_row_switches", [("for", "PG-FORCE-ROW-SECURITY"), ("part", "switches")]⟩,
    ⟨"force_row_release", [("for", "PG-FORCE-ROW-SECURITY"), ("part", "release")]⟩]
  cap := 4

/-- RULES.json: the rows in the file's order. -/
def rules : List EachRule :=
  [rule0, rule1, rule2, rule3]

/-- KINDS.maker.json's kinds. -/
def makerKinds : List KindDecl :=
  [
    ⟨"pd.rls_doc", [⟨"section", .string, false, some ["rls_table"], .identity, none, none⟩, ⟨"protected", .boolean, false, none, .value, none, none⟩, ⟨"enabled", .boolean, true, none, .value, none, none⟩, ⟨"force", .boolean, true, none, .value, none, none⟩, ⟨"paths_complete", .boolean, true, none, .value, none, none⟩, ⟨"input_form", .string, true, some ["normalized_declaration", "other"], .value, none, none⟩, ⟨"grammar", .string, true, some ["finite_tenant", "outside_finite_tenant"], .value, none, none⟩, ⟨"declared_predicate", .string, true, some ["tenant_eq", "true", "false", "null"], .value, none, none⟩, ⟨"letters_pinned", .string, false, some ["pinned", "unpinned"], .value, none, none⟩, ⟨"cmd_pinned", .string, false, some ["pinned", "unpinned"], .value, none, none⟩, ⟨"doc_paths_read", .string, false, some ["complete", "unread", "capped", "name_withheld"], .value, none, none⟩, ⟨"doc_policies_read", .string, false, some ["complete", "unread", "row_no_name", "name_twice", "row_not_of_type", "name_withheld"], .value, none, none⟩, ⟨"doc_required_read", .string, false, some ["complete", "none_declared", "not_of_type"], .value, none, none⟩, ⟨"doc_pairs_read", .string, false, some ["complete", "paths_not_whole", "policies_not_whole", "name_withheld"], .value, none, none⟩], none⟩,
    ⟨"pd.rlsp_doc", [⟨"name", .string, false, some ["rls_table"], .identity, none, none⟩, ⟨"rlsp_major", .string, true, some ["14", "15", "16", "17", "18"], .value, none, none⟩, ⟨"rlsp_prot_shape", .string, false, some ["list", "none_named", "not_of_type"], .value, none, none⟩, ⟨"rlsp_prot_count", .integer, true, none, .value, none, none⟩, ⟨"rlsp_t_rows", .string, false, some ["once", "no_row", "many_rows", "unread", "no_name"], .value, none, none⟩], none⟩,
    ⟨"pd.server_release", [⟨"doc", .string, false, some ["server"], .identity, none, none⟩, ⟨"major", .string, false, some ["14", "15", "16", "17", "18", "outside", "not_a_major", "not_integer", "absent", "unread"], .value, none, none⟩, ⟨"side_major", .integer, true, none, .value, none, none⟩, ⟨"release_int", .integer, true, none, .value, none, none⟩, ⟨"snap_release_int", .integer, true, none, .value, none, none⟩, ⟨"release_held", .boolean, false, none, .value, none, none⟩, ⟨"side_major_held", .boolean, false, none, .value, none, none⟩, ⟨"snap_release_held", .boolean, false, none, .value, none, none⟩, ⟨"release_state", .string, false, some ["held", "unreadable", "absent"], .value, none, none⟩, ⟨"side_major_state", .string, false, some ["held", "unreadable", "absent"], .value, none, none⟩, ⟨"snap_release_state", .string, false, some ["held", "unreadable", "absent", "snapshot_not_read"], .value, none, none⟩, ⟨"release_pair", .string, false, some ["same", "differ", "one_held", "none_held", "snapshot_not_read"], .value, none, none⟩], none⟩]

/-- KINDS.answers.json's kinds. -/
def answerKinds : List KindDecl :=
  [
    ⟨"pda.force_row_part", [⟨"for", .string, false, some ["PG-FORCE-ROW-SECURITY"], .identity, none, none⟩, ⟨"part", .string, false, some ["scope", "switches", "release"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "missing_method", "our_limit", "missing_premise", "vacuous", "not_observed", "no_case", "representation", "not_evaluated"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"pda.force_row_answer", [⟨"obligation", .string, false, some ["PG-FORCE-ROW-SECURITY"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "missing_method", "our_limit", "missing_premise", "vacuous", "not_observed", "no_case", "representation", "not_evaluated"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩]

/-- The member lookups the two kinds files declare. -/
def members : List Member :=
  []

/-- Every lookup the two kinds files declare: a membership, a copy or a count. -/
def lookups : List Lookup :=
  [.count ⟨"pd.rlsp_doc", "rlsp_prot_count", "pd.rlsp_protected", []⟩]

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
    ("pda.force_row_part", [("for", ["PG-FORCE-ROW-SECURITY"]), ("part", ["scope", "switches", "release"])]),
    ("pda.force_row_answer", [("obligation", ["PG-FORCE-ROW-SECURITY"])])]

end Assure.PgDeclaredForceRowSecurityRules
