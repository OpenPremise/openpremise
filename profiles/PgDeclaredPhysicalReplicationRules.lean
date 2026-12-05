import profiles.RuleSetLookups
import profiles.RuleSetGaps
import grammar.OpsFold

/-! A profile group's rule set of the fourteenth operator as a term in the operator model's own types: the
print of tools/profile_rules_lean.py over the group's four files RULES.json, KINDS.maker.json,
KINDS.answers.json and WORDS.json, whose sha256 `source` holds. No line of this file is written by hand, and
it holds no theorem. What the term carries of the four files and what it leaves out is the program's own
text. -/

namespace Assure.PgDeclaredPhysicalReplicationRules

open Assure.Vocab Assure.Ops Assure.RuleSet

/-- The four files this term is the print of, each with the sha256 of its bytes. -/
def source : List (String × String) :=
  [
    ("RULES.json", "9108dcfccedb3ceb0034dbf8ffe41df2843a8f334197a6580f3e78de01b4ccfa"),
    ("KINDS.maker.json", "0ff1fdc49fb2dcfc14b0cf48445cdec436f320542a87f4a5cc23754f1cfdd669"),
    ("KINDS.answers.json", "140b7eb60381e8e33a51d655c25d2de5ee8e942625a974c57ba55ab83d52ef9c"),
    ("WORDS.json", "017cb3c737b7ca0f5e30911613dead461509e88de46057a2d0669e916b65b0e8")]

/-- RULES.json, row 0. -/
def rule0 : EachRule where
  row :=
    { rule_id := "rep1", profile := "pg-declared", schema_version := 1, phase := .parseBinding, priority := 0,
      source_order := 0, input_kind := ["pd.rep_doc"], bindings := ["over"], selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.obligation", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pd.rep_doc", "pd.rep_doc"]
  relation := "pd.rep_doc"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.member, ⟨"major"⟩, "", ["outside", "not_a_major", "not_integer", "absent", "unread"], none⟩], .selection, some "no_case"⟩,
    ⟨2, [⟨.literal, ⟨"snapshot"⟩, "unread", [], none⟩], .selection, some "not_observed"⟩,
    ⟨3, [⟨.literal, ⟨"sources"⟩, "unread", [], none⟩], .selection, some "representation"⟩,
    ⟨4, [⟨.literal, ⟨"sources"⟩, "not_seen", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨5, [⟨.literal, ⟨"standbys"⟩, "not_of_type", [], none⟩], .selection, some "representation"⟩,
    ⟨6, [⟨.member, ⟨"recreation"⟩, "", ["true_without_actor", "not_of_type"], none⟩], .selection, some "representation"⟩,
    ⟨7, [⟨.member, ⟨"slots"⟩, "", ["unread", "row_unread"], none⟩], .selection, some "representation"⟩,
    ⟨8, [⟨.member, ⟨"roles"⟩, "", ["unread", "row_no_name", "name_twice", "no_role"], none⟩], .selection, some "not_observed"⟩,
    ⟨9, [⟨.literal, ⟨"standby_count"⟩, "none", [], none⟩, ⟨.literal, ⟨"physical"⟩, "none", [], none⟩, ⟨.literal, ⟨"no_loss"⟩, "true", [], none⟩], .selection, some "representation"⟩,
    ⟨10, [⟨.literal, ⟨"standby_count"⟩, "none", [], none⟩, ⟨.literal, ⟨"physical"⟩, "none", [], none⟩, ⟨.member, ⟨"no_loss"⟩, "", ["absent", "not_of_type"], none⟩], .selection, some "not_observed"⟩,
    ⟨11, [⟨.literal, ⟨"standby_count"⟩, "none", [], none⟩, ⟨.literal, ⟨"physical"⟩, "none", [], none⟩], .selection, some "vacuous"⟩,
    ⟨12, [⟨.literal, ⟨"standby_count"⟩, "none", [], none⟩], .selection, some "vacuous"⟩,
    ⟨13, [], .selection, some "missing_method"⟩]⟩
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "REP-1"⟩]⟩
  expects := []
  cap := 4096

/-- RULES.json, row 1. -/
def rule1 : EachRule where
  row :=
    { rule_id := "rep2", profile := "pg-declared", schema_version := 1, phase := .parseBinding, priority := 0,
      source_order := 1, input_kind := ["pd.rep_doc"], bindings := ["over"], selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.obligation", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pd.rep_doc", "pd.rep_doc"]
  relation := "pd.rep_doc"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.member, ⟨"major"⟩, "", ["outside", "not_a_major", "not_integer", "absent", "unread"], none⟩], .selection, some "no_case"⟩,
    ⟨2, [⟨.literal, ⟨"snapshot"⟩, "unread", [], none⟩], .selection, some "not_observed"⟩,
    ⟨3, [⟨.literal, ⟨"sources"⟩, "unread", [], none⟩], .selection, some "representation"⟩,
    ⟨4, [⟨.literal, ⟨"sources"⟩, "not_seen", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨5, [⟨.literal, ⟨"standbys"⟩, "not_of_type", [], none⟩], .selection, some "representation"⟩,
    ⟨6, [⟨.member, ⟨"recreation"⟩, "", ["true_without_actor", "not_of_type"], none⟩], .selection, some "representation"⟩,
    ⟨7, [⟨.member, ⟨"slots"⟩, "", ["unread", "row_unread"], none⟩], .selection, some "representation"⟩,
    ⟨8, [⟨.member, ⟨"roles"⟩, "", ["unread", "row_no_name", "name_twice", "no_role"], none⟩], .selection, some "not_observed"⟩,
    ⟨9, [⟨.literal, ⟨"standby_count"⟩, "none", [], none⟩, ⟨.literal, ⟨"physical"⟩, "none", [], none⟩, ⟨.literal, ⟨"no_loss"⟩, "true", [], none⟩], .selection, some "representation"⟩,
    ⟨10, [⟨.literal, ⟨"standby_count"⟩, "none", [], none⟩, ⟨.literal, ⟨"physical"⟩, "none", [], none⟩, ⟨.member, ⟨"no_loss"⟩, "", ["absent", "not_of_type"], none⟩], .selection, some "not_observed"⟩,
    ⟨11, [⟨.literal, ⟨"standby_count"⟩, "none", [], none⟩, ⟨.literal, ⟨"physical"⟩, "none", [], none⟩], .selection, some "vacuous"⟩,
    ⟨12, [⟨.literal, ⟨"physical"⟩, "none", [], none⟩], .selection, some "vacuous"⟩,
    ⟨13, [⟨.literal, ⟨"standby_count"⟩, "several", [], none⟩], .selection, some "our_limit"⟩,
    ⟨14, [⟨.literal, ⟨"physical"⟩, "several", [], none⟩], .selection, some "our_limit"⟩,
    ⟨15, [⟨.literal, ⟨"consumer"⟩, "none", [], none⟩], .selection, some "fails"⟩,
    ⟨16, [⟨.literal, ⟨"consumer"⟩, "unread", [], none⟩], .selection, some "representation"⟩,
    ⟨17, [⟨.literal, ⟨"consumer_mode"⟩, "false", [], none⟩], .selection, some "fails"⟩,
    ⟨18, [⟨.member, ⟨"consumer_mode"⟩, "", ["absent", "not_of_type"], none⟩], .selection, some "not_observed"⟩,
    ⟨19, [⟨.literal, ⟨"keep"⟩, "unbounded", [], none⟩, ⟨.literal, ⟨"unbounded"⟩, "false", [], none⟩], .selection, some "fails"⟩,
    ⟨20, [⟨.literal, ⟨"keep"⟩, "unread", [], none⟩], .selection, some "not_observed"⟩,
    ⟨21, [⟨.literal, ⟨"keep"⟩, "unbounded", [], none⟩, ⟨.member, ⟨"unbounded"⟩, "", ["absent", "not_of_type"], none⟩], .selection, some "not_observed"⟩,
    ⟨22, [], .selection, some "missing_method"⟩]⟩
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "REP-2"⟩]⟩
  expects := []
  cap := 4096

/-- RULES.json, row 2. -/
def rule2 : EachRule where
  row :=
    { rule_id := "rep3config", profile := "pg-declared", schema_version := 1, phase := .parseBinding, priority := 0,
      source_order := 2, input_kind := ["pd.rep_doc"], bindings := ["over"], selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.obligation", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pd.rep_doc", "pd.rep_doc"]
  relation := "pd.rep_doc"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.member, ⟨"major"⟩, "", ["outside", "not_a_major", "not_integer", "absent", "unread"], none⟩], .selection, some "no_case"⟩,
    ⟨2, [⟨.literal, ⟨"snapshot"⟩, "unread", [], none⟩], .selection, some "not_observed"⟩,
    ⟨3, [⟨.literal, ⟨"sources"⟩, "unread", [], none⟩], .selection, some "representation"⟩,
    ⟨4, [⟨.literal, ⟨"sources"⟩, "not_seen", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨5, [⟨.literal, ⟨"standbys"⟩, "not_of_type", [], none⟩], .selection, some "representation"⟩,
    ⟨6, [⟨.member, ⟨"recreation"⟩, "", ["true_without_actor", "not_of_type"], none⟩], .selection, some "representation"⟩,
    ⟨7, [⟨.member, ⟨"slots"⟩, "", ["unread", "row_unread"], none⟩], .selection, some "representation"⟩,
    ⟨8, [⟨.member, ⟨"roles"⟩, "", ["unread", "row_no_name", "name_twice", "no_role"], none⟩], .selection, some "not_observed"⟩,
    ⟨9, [⟨.literal, ⟨"standby_count"⟩, "none", [], none⟩, ⟨.literal, ⟨"physical"⟩, "none", [], none⟩, ⟨.literal, ⟨"no_loss"⟩, "true", [], none⟩], .selection, some "representation"⟩,
    ⟨10, [⟨.literal, ⟨"standby_count"⟩, "none", [], none⟩, ⟨.literal, ⟨"physical"⟩, "none", [], none⟩, ⟨.member, ⟨"no_loss"⟩, "", ["absent", "not_of_type"], none⟩], .selection, some "not_observed"⟩,
    ⟨11, [⟨.literal, ⟨"standby_count"⟩, "none", [], none⟩, ⟨.literal, ⟨"physical"⟩, "none", [], none⟩], .selection, some "vacuous"⟩,
    ⟨12, [⟨.literal, ⟨"no_loss"⟩, "false", [], none⟩], .selection, some "vacuous"⟩,
    ⟨13, [⟨.member, ⟨"no_loss"⟩, "", ["absent", "not_of_type"], none⟩], .selection, some "not_observed"⟩,
    ⟨14, [⟨.literal, ⟨"standby_count"⟩, "several", [], none⟩], .selection, some "our_limit"⟩,
    ⟨15, [⟨.literal, ⟨"commit"⟩, "not_durable", [], none⟩], .selection, some "fails"⟩,
    ⟨16, [⟨.member, ⟨"commit"⟩, "", ["unread", "not_server"], none⟩], .selection, some "not_observed"⟩,
    ⟨17, [⟨.literal, ⟨"commit"⟩, "source_unknown", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨18, [⟨.literal, ⟨"standby_count"⟩, "none", [], none⟩], .selection, some "fails"⟩,
    ⟨19, [], .selection, some "missing_method"⟩]⟩
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "REP-3-CONFIG"⟩]⟩
  expects := []
  cap := 4096

/-- RULES.json, row 3. -/
def rule3 : EachRule where
  row :=
    { rule_id := "rep3", profile := "pg-declared", schema_version := 1, phase := .parseBinding, priority := 0,
      source_order := 3, input_kind := ["pd.rep_doc"], bindings := ["over"], selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.obligation", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pd.rep_doc", "pd.rep_doc"]
  relation := "pd.rep_doc"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.member, ⟨"major"⟩, "", ["outside", "not_a_major", "not_integer", "absent", "unread"], none⟩], .selection, some "no_case"⟩,
    ⟨2, [⟨.literal, ⟨"snapshot"⟩, "unread", [], none⟩], .selection, some "not_observed"⟩,
    ⟨3, [⟨.literal, ⟨"sources"⟩, "unread", [], none⟩], .selection, some "representation"⟩,
    ⟨4, [⟨.literal, ⟨"sources"⟩, "not_seen", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨5, [⟨.literal, ⟨"standbys"⟩, "not_of_type", [], none⟩], .selection, some "representation"⟩,
    ⟨6, [⟨.member, ⟨"recreation"⟩, "", ["true_without_actor", "not_of_type"], none⟩], .selection, some "representation"⟩,
    ⟨7, [⟨.member, ⟨"slots"⟩, "", ["unread", "row_unread"], none⟩], .selection, some "representation"⟩,
    ⟨8, [⟨.member, ⟨"roles"⟩, "", ["unread", "row_no_name", "name_twice", "no_role"], none⟩], .selection, some "not_observed"⟩,
    ⟨9, [⟨.literal, ⟨"standby_count"⟩, "none", [], none⟩, ⟨.literal, ⟨"physical"⟩, "none", [], none⟩, ⟨.literal, ⟨"no_loss"⟩, "true", [], none⟩], .selection, some "representation"⟩,
    ⟨10, [⟨.literal, ⟨"standby_count"⟩, "none", [], none⟩, ⟨.literal, ⟨"physical"⟩, "none", [], none⟩, ⟨.member, ⟨"no_loss"⟩, "", ["absent", "not_of_type"], none⟩], .selection, some "not_observed"⟩,
    ⟨11, [⟨.literal, ⟨"standby_count"⟩, "none", [], none⟩, ⟨.literal, ⟨"physical"⟩, "none", [], none⟩], .selection, some "vacuous"⟩,
    ⟨12, [⟨.literal, ⟨"no_loss"⟩, "false", [], none⟩], .selection, some "vacuous"⟩,
    ⟨13, [⟨.member, ⟨"no_loss"⟩, "", ["absent", "not_of_type"], none⟩], .selection, some "not_observed"⟩,
    ⟨14, [], .selection, some "missing_premise"⟩]⟩
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "REP-3"⟩]⟩
  expects := []
  cap := 4096

/-- RULES.json: the rows in the file's order. -/
def rules : List EachRule :=
  [rule0, rule1, rule2, rule3]

/-- KINDS.maker.json's kinds. -/
def makerKinds : List KindDecl :=
  [
    ⟨"pd.rep_doc", [⟨"doc", .string, false, some ["server"], .identity, none, none⟩, ⟨"major", .string, false, some ["14", "15", "16", "17", "18", "outside", "not_a_major", "not_integer", "absent", "unread"], .value, none, none⟩, ⟨"snapshot", .string, false, some ["read", "unread"], .value, none, none⟩, ⟨"sources", .string, false, some ["seen", "not_seen", "unread"], .value, none, none⟩, ⟨"standbys", .string, false, some ["declared", "not_of_type"], .value, none, none⟩, ⟨"standby_count", .string, false, some ["none", "one", "several", "unread"], .value, none, none⟩, ⟨"recreation", .string, false, some ["absent", "false", "true_with_actor", "true_without_actor", "not_of_type"], .value, none, none⟩, ⟨"roles", .string, false, some ["complete", "unread", "row_no_name", "name_twice", "no_role"], .value, none, none⟩, ⟨"slots", .string, false, some ["complete", "unread", "row_unread"], .value, none, none⟩, ⟨"physical", .string, false, some ["none", "one", "several", "unread"], .value, none, none⟩, ⟨"consumer", .string, false, some ["named", "none", "unread", "no_slot"], .value, none, none⟩, ⟨"consumer_mode", .string, false, some ["true", "false", "absent", "not_of_type", "no_consumer"], .value, none, none⟩, ⟨"keep", .string, false, some ["bounded", "unbounded", "unread"], .value, none, none⟩, ⟨"unbounded", .string, false, some ["true", "false", "absent", "not_of_type"], .value, none, none⟩, ⟨"no_loss", .string, false, some ["true", "false", "absent", "not_of_type"], .value, none, none⟩, ⟨"commit", .string, false, some ["durable", "not_durable", "unread", "not_server", "source_unknown"], .value, none, none⟩], none⟩]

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

end Assure.PgDeclaredPhysicalReplicationRules
