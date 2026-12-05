import profiles.RuleSetLookups
import profiles.RuleSetGaps
import grammar.OpsFold

/-! A profile group's rule set of the fourteenth operator as a term in the operator model's own types: the
print of tools/profile_rules_lean.py over the group's four files RULES.json, KINDS.maker.json,
KINDS.answers.json and WORDS.json, whose sha256 `source` holds. No line of this file is written by hand, and
it holds no theorem. What the term carries of the four files and what it leaves out is the program's own
text. -/

namespace Assure.PythonStdlibHttpIdentityRules

open Assure.Vocab Assure.Ops Assure.RuleSet

/-- The four files this term is the print of, each with the sha256 of its bytes. -/
def source : List (String × String) :=
  [
    ("RULES.json", "d27b7511083efcb4b1fa652e2c1dc1b8756ef1055b8423800d282b0a07831655"),
    ("KINDS.maker.json", "39e29f1b050366220db554f444176918accb035ad007611a962520baf8445eb2"),
    ("KINDS.answers.json", "44da63eb26185be8ff11cb27eceb10923a50ea23c3705869e9b9caedc9a82414"),
    ("WORDS.json", "1ebac30aade6499d109e590aa18b6923af709a1005f8cc8f232a097d80acf22d")]

/-- RULES.json, row 0. -/
def rule0 : EachRule where
  row :=
    { rule_id := "n2.b", profile := "stdlib-http", schema_version := 1, phase := .parseBinding, priority := 0,
      source_order := 0, input_kind := ["stdhttp.in_n2_b"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "stdhttpa.ident1_n2_b", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["stdhttp.in_n2_b", "stdhttp.in_n2_b"]
  relation := "stdhttp.in_n2_b"
  order := .source
  keys := [⟨⟨"member"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"part"⟩, "empty", [], none⟩], .selection, some "no_case"⟩,
    ⟨2, [⟨.literal, ⟨"isd"⟩, "none", [], none⟩], .selection, some "no_case"⟩,
    ⟨3, [⟨.literal, ⟨"pre_guard"⟩, "false", [], none⟩], .selection, some "no_case"⟩,
    ⟨4, [⟨.literal, ⟨"bef"⟩, "simple_statements_none_an_exit", [], none⟩], .selection, some "no_case"⟩,
    ⟨5, [⟨.literal, ⟨"bef"⟩, "simple_statements_last_a_return_or_raise", [], none⟩, ⟨.literal, ⟨"bentf"⟩, "another_shape", [], none⟩], .selection, some "branch_shape_without_entry"⟩,
    ⟨6, [⟨.literal, ⟨"bef"⟩, "simple_statements_last_a_return_or_raise", [], none⟩, ⟨.literal, ⟨"bentf"⟩, "shape_the_entry_speaks_of", [], none⟩, ⟨.literal, ⟨"bp"⟩, "none", [], none⟩, ⟨.literal, ⟨"tree_1"⟩, "tried", [], none⟩], .selection, some "holds"⟩,
    ⟨7, [⟨.literal, ⟨"bef"⟩, "simple_statements_last_a_return_or_raise", [], none⟩, ⟨.literal, ⟨"bentf"⟩, "shape_the_entry_speaks_of", [], none⟩, ⟨.literal, ⟨"bp"⟩, "none", [], none⟩], .selection, some "folder_not_a_tried_application"⟩,
    ⟨8, [⟨.literal, ⟨"bef"⟩, "simple_statements_last_a_return_or_raise", [], none⟩, ⟨.literal, ⟨"bp"⟩, "through_unread", [], none⟩], .selection, some "branch_end_unread"⟩,
    ⟨9, [⟨.literal, ⟨"bef"⟩, "simple_statements_last_a_return_or_raise", [], none⟩, ⟨.literal, ⟨"bentf"⟩, "shape_the_entry_speaks_of", [], none⟩, ⟨.literal, ⟨"bp"⟩, "clear", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"node"⟩, none, some "n2"⟩, ⟨⟨"part"⟩, none, some "branch"⟩]⟩
  expects := []
  cap := 64

/-- RULES.json, row 1. -/
def rule1 : EachRule where
  row :=
    { rule_id := "n2.s", profile := "stdlib-http", schema_version := 1, phase := .parseBinding, priority := 0,
      source_order := 1, input_kind := ["stdhttp.in_n2_s"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "stdhttpa.ident1_n2_s", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["stdhttp.in_n2_s", "stdhttp.in_n2_s"]
  relation := "stdhttp.in_n2_s"
  order := .source
  keys := [⟨⟨"member"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"part"⟩, "empty", [], none⟩], .selection, some "no_case"⟩,
    ⟨2, [⟨.literal, ⟨"isd"⟩, "none", [], none⟩], .selection, some "no_case"⟩,
    ⟨3, [⟨.literal, ⟨"das"⟩, "true", [], none⟩], .selection, some "definition_not_plain"⟩,
    ⟨4, [⟨.literal, ⟨"dgn"⟩, "true", [], none⟩], .selection, some "definition_not_plain"⟩,
    ⟨5, [⟨.literal, ⟨"at_d_level"⟩, "false", [], none⟩, ⟨.literal, ⟨"bbef"⟩, "simple_statements_last_a_return_or_raise", [], none⟩, ⟨.literal, ⟨"bbentf"⟩, "another_shape", [], none⟩], .selection, some "branch_shape_without_entry"⟩,
    ⟨6, [⟨.literal, ⟨"at_d_level"⟩, "false", [], none⟩, ⟨.literal, ⟨"bbef"⟩, "simple_statements_last_a_return_or_raise", [], none⟩, ⟨.literal, ⟨"bbentf"⟩, "shape_the_entry_speaks_of", [], none⟩, ⟨.literal, ⟨"bbp"⟩, "clear", [], none⟩], .selection, some "no_case"⟩,
    ⟨7, [⟨.literal, ⟨"at_d_level"⟩, "false", [], none⟩, ⟨.literal, ⟨"bbef"⟩, "simple_statements_last_a_return_or_raise", [], none⟩, ⟨.literal, ⟨"bbentf"⟩, "shape_the_entry_speaks_of", [], none⟩, ⟨.literal, ⟨"bbp"⟩, "none", [], none⟩], .selection, some "no_case"⟩,
    ⟨8, [⟨.literal, ⟨"at_d_level"⟩, "false", [], none⟩, ⟨.literal, ⟨"bbef"⟩, "simple_statements_none_an_exit", [], none⟩, ⟨.literal, ⟨"w"⟩, "some", [], none⟩], .selection, some "pre_guard_write_falls_through"⟩,
    ⟨9, [⟨.literal, ⟨"at_d_level"⟩, "false", [], none⟩, ⟨.literal, ⟨"bbef"⟩, "simple_statements_none_an_exit", [], none⟩, ⟨.literal, ⟨"xr"⟩, "some", [], none⟩, ⟨.literal, ⟨"xk"⟩, "return", [], none⟩], .selection, some "pre_guard_write_falls_through"⟩,
    ⟨10, [⟨.literal, ⟨"refusing_end"⟩, "true", [], none⟩, ⟨.literal, ⟨"das"⟩, "false", [], none⟩, ⟨.literal, ⟨"dgn"⟩, "false", [], none⟩, ⟨.literal, ⟨"tree_1"⟩, "tried", [], none⟩], .selection, some "holds"⟩,
    ⟨12, [⟨.literal, ⟨"refusing_end"⟩, "true", [], none⟩, ⟨.literal, ⟨"das"⟩, "false", [], none⟩, ⟨.literal, ⟨"dgn"⟩, "false", [], none⟩], .selection, some "folder_not_a_tried_application"⟩,
    ⟨13, [⟨.literal, ⟨"w"⟩, "some", [], none⟩, ⟨.literal, ⟨"wst"⟩, "false", [], none⟩], .selection, some "pre_guard_write_falls_through"⟩,
    ⟨14, [⟨.literal, ⟨"w"⟩, "some", [], none⟩], .selection, some "pre_guard_write_falls_through"⟩,
    ⟨15, [⟨.literal, ⟨"xr"⟩, "some", [], none⟩, ⟨.literal, ⟨"xk"⟩, "return", [], none⟩], .selection, some "pre_guard_write_falls_through"⟩,
    ⟨16, [⟨.literal, ⟨"hna"⟩, "some", [], none⟩], .selection, some "definition_not_plain"⟩,
    ⟨17, [⟨.literal, ⟨"hng"⟩, "some", [], none⟩], .selection, some "definition_not_plain"⟩,
    ⟨18, [⟨.literal, ⟨"w"⟩, "none", [], none⟩, ⟨.literal, ⟨"xr"⟩, "none", [], none⟩, ⟨.cmp, ⟨"cnt"⟩, "0", [], some .ge⟩, ⟨.literal, ⟨"pef"⟩, "another_shape", [], none⟩], .selection, some "passed_shape_without_entry"⟩,
    ⟨19, [⟨.literal, ⟨"w"⟩, "none", [], none⟩, ⟨.literal, ⟨"xr"⟩, "none", [], none⟩, ⟨.cmp, ⟨"cnt"⟩, "0", [], some .ge⟩, ⟨.member, ⟨"pef"⟩, "", ["shape_the_entry_speaks_of", "no_entry_asked"], none⟩, ⟨.literal, ⟨"das"⟩, "false", [], none⟩, ⟨.literal, ⟨"dgn"⟩, "false", [], none⟩, ⟨.literal, ⟨"tree_1"⟩, "tried", [], none⟩], .selection, some "holds"⟩,
    ⟨21, [⟨.literal, ⟨"w"⟩, "none", [], none⟩, ⟨.literal, ⟨"xr"⟩, "none", [], none⟩, ⟨.cmp, ⟨"cnt"⟩, "0", [], some .ge⟩, ⟨.member, ⟨"pef"⟩, "", ["shape_the_entry_speaks_of", "no_entry_asked"], none⟩, ⟨.literal, ⟨"das"⟩, "false", [], none⟩, ⟨.literal, ⟨"dgn"⟩, "false", [], none⟩], .selection, some "folder_not_a_tried_application"⟩]⟩
  stamp := ⟨[⟨⟨"node"⟩, none, some "n2"⟩, ⟨⟨"part"⟩, none, some "statement"⟩]⟩
  expects := []
  cap := 64

/-- RULES.json, row 2. -/
def rule2 : EachRule where
  row :=
    { rule_id := "n2.g", profile := "stdlib-http", schema_version := 1, phase := .parseBinding, priority := 0,
      source_order := 2, input_kind := ["stdhttp.in_n2_g"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "stdhttpa.ident1_n2_g", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["stdhttp.in_n2_g", "stdhttp.in_n2_g"]
  relation := "stdhttp.in_n2_g"
  order := .source
  keys := [⟨⟨"member"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"part"⟩, "empty", [], none⟩], .selection, some "no_guard_of_a_read_form"⟩,
    ⟨2, [⟨.literal, ⟨"isd"⟩, "some", [], none⟩, ⟨.cmp, ⟨"gc"⟩, "0", [], some .ge⟩, ⟨.cmp, ⟨"gc"⟩, "0", [], some .le⟩, ⟨.cmp, ⟨"ecr"⟩, "0", [], some .ge⟩, ⟨.cmp, ⟨"ecr"⟩, "0", [], some .le⟩, ⟨.cmp, ⟨"drc"⟩, "0", [], some .ge⟩, ⟨.cmp, ⟨"drc"⟩, "0", [], some .le⟩], .selection, some "no_guard_of_a_read_form"⟩,
    ⟨3, [⟨.literal, ⟨"isd"⟩, "some", [], none⟩, ⟨.cmp, ⟨"gc"⟩, "0", [], some .ge⟩, ⟨.cmp, ⟨"gc"⟩, "0", [], some .le⟩, ⟨.cmp, ⟨"ecr"⟩, "1", [], some .ge⟩, ⟨.cmp, ⟨"drc"⟩, "0", [], some .ge⟩], .selection, some "declared_definition_not_called"⟩,
    ⟨4, [⟨.literal, ⟨"isd"⟩, "some", [], none⟩, ⟨.cmp, ⟨"gc"⟩, "0", [], some .ge⟩, ⟨.cmp, ⟨"gc"⟩, "0", [], some .le⟩, ⟨.cmp, ⟨"drc"⟩, "1", [], some .ge⟩], .selection, some "declared_definition_not_called"⟩,
    ⟨5, [⟨.literal, ⟨"isg"⟩, "none", [], none⟩], .selection, some "no_case"⟩,
    ⟨6, [⟨.literal, ⟨"isd"⟩, "none", [], none⟩], .selection, some "no_case"⟩,
    ⟨7, [⟨.literal, ⟨"das"⟩, "true", [], none⟩], .selection, some "definition_not_plain"⟩,
    ⟨8, [⟨.literal, ⟨"dgn"⟩, "true", [], none⟩], .selection, some "definition_not_plain"⟩,
    ⟨9, [⟨.cmp, ⟨"gc"⟩, "2", [], some .ge⟩], .selection, some "declared_call_count"⟩,
    ⟨10, [⟨.literal, ⟨"rch"⟩, "conditional", [], none⟩], .selection, some "declared_call_conditional"⟩,
    ⟨11, [⟨.literal, ⟨"he"⟩, "other", [], none⟩], .selection, some "declared_call_exception_handled"⟩,
    ⟨12, [⟨.literal, ⟨"fe"⟩, "exits", [], none⟩], .selection, some "declared_call_finally_exits"⟩,
    ⟨13, [⟨.literal, ⟨"wm"⟩, "other", [], none⟩], .selection, some "declared_call_finally_exits"⟩,
    ⟨14, [⟨.cmp, ⟨"dbc"⟩, "2", [], some .ge⟩], .selection, some "dispatcher_binding_count"⟩,
    ⟨15, [⟨.cmp, ⟨"ddc"⟩, "1", [], some .ge⟩, ⟨.literal, ⟨"dct"⟩, "does_not", [], none⟩], .selection, some "dispatcher_decorated"⟩,
    ⟨16, [⟨.literal, ⟨"isd"⟩, "some", [], none⟩, ⟨.literal, ⟨"isg"⟩, "some", [], none⟩, ⟨.literal, ⟨"isc"⟩, "none", [], none⟩], .selection, some "guard_call_qualifier_not_handler_class"⟩,
    ⟨17, [⟨.literal, ⟨"isc"⟩, "some", [], none⟩, ⟨.literal, ⟨"rch"⟩, "passed", [], none⟩, ⟨.literal, ⟨"olef"⟩, "another_shape", [], none⟩, ⟨.cmp, ⟨"gc"⟩, "1", [], some .ge⟩, ⟨.cmp, ⟨"gc"⟩, "1", [], some .le⟩, ⟨.member, ⟨"he"⟩, "", ["none", "raise_or_refusal_every_path"], none⟩, ⟨.literal, ⟨"fe"⟩, "none", [], none⟩, ⟨.member, ⟨"wm"⟩, "", ["none", "in_ctxmgr"], none⟩, ⟨.cmp, ⟨"dbc"⟩, "1", [], some .ge⟩, ⟨.cmp, ⟨"dbc"⟩, "1", [], some .le⟩, ⟨.cmp, ⟨"ddc"⟩, "0", [], some .ge⟩, ⟨.literal, ⟨"das"⟩, "false", [], none⟩, ⟨.literal, ⟨"dgn"⟩, "false", [], none⟩], .selection, some "own_level_shape_without_entry"⟩,
    ⟨18, [⟨.literal, ⟨"isc"⟩, "some", [], none⟩, ⟨.literal, ⟨"rch"⟩, "passed", [], none⟩, ⟨.literal, ⟨"olef"⟩, "shape_the_entry_speaks_of", [], none⟩, ⟨.cmp, ⟨"gc"⟩, "1", [], some .ge⟩, ⟨.cmp, ⟨"gc"⟩, "1", [], some .le⟩, ⟨.member, ⟨"he"⟩, "", ["none", "raise_or_refusal_every_path"], none⟩, ⟨.literal, ⟨"fe"⟩, "none", [], none⟩, ⟨.member, ⟨"wm"⟩, "", ["none", "in_ctxmgr"], none⟩, ⟨.cmp, ⟨"dbc"⟩, "1", [], some .ge⟩, ⟨.cmp, ⟨"dbc"⟩, "1", [], some .le⟩, ⟨.cmp, ⟨"ddc"⟩, "0", [], some .ge⟩, ⟨.cmp, ⟨"ddc"⟩, "0", [], some .le⟩, ⟨.literal, ⟨"das"⟩, "false", [], none⟩, ⟨.literal, ⟨"dgn"⟩, "false", [], none⟩, ⟨.literal, ⟨"tree_1"⟩, "tried", [], none⟩], .selection, some "holds"⟩,
    ⟨20, [⟨.literal, ⟨"isc"⟩, "some", [], none⟩, ⟨.literal, ⟨"rch"⟩, "passed", [], none⟩, ⟨.literal, ⟨"olef"⟩, "shape_the_entry_speaks_of", [], none⟩, ⟨.cmp, ⟨"gc"⟩, "1", [], some .ge⟩, ⟨.cmp, ⟨"gc"⟩, "1", [], some .le⟩, ⟨.member, ⟨"he"⟩, "", ["none", "raise_or_refusal_every_path"], none⟩, ⟨.literal, ⟨"fe"⟩, "none", [], none⟩, ⟨.member, ⟨"wm"⟩, "", ["none", "in_ctxmgr"], none⟩, ⟨.cmp, ⟨"dbc"⟩, "1", [], some .ge⟩, ⟨.cmp, ⟨"dbc"⟩, "1", [], some .le⟩, ⟨.cmp, ⟨"ddc"⟩, "0", [], some .ge⟩, ⟨.cmp, ⟨"ddc"⟩, "0", [], some .le⟩, ⟨.literal, ⟨"das"⟩, "false", [], none⟩, ⟨.literal, ⟨"dgn"⟩, "false", [], none⟩], .selection, some "folder_not_a_tried_application"⟩,
    ⟨21, [⟨.literal, ⟨"isc"⟩, "some", [], none⟩, ⟨.literal, ⟨"rch"⟩, "passed", [], none⟩, ⟨.literal, ⟨"olef"⟩, "shape_the_entry_speaks_of", [], none⟩, ⟨.cmp, ⟨"gc"⟩, "1", [], some .ge⟩, ⟨.cmp, ⟨"gc"⟩, "1", [], some .le⟩, ⟨.member, ⟨"he"⟩, "", ["none", "raise_or_refusal_every_path"], none⟩, ⟨.literal, ⟨"fe"⟩, "none", [], none⟩, ⟨.member, ⟨"wm"⟩, "", ["none", "in_ctxmgr"], none⟩, ⟨.cmp, ⟨"dbc"⟩, "1", [], some .ge⟩, ⟨.cmp, ⟨"dbc"⟩, "1", [], some .le⟩, ⟨.cmp, ⟨"ddc"⟩, "1", [], some .ge⟩, ⟨.literal, ⟨"dct"⟩, "calls_through", [], none⟩, ⟨.literal, ⟨"das"⟩, "false", [], none⟩, ⟨.literal, ⟨"dgn"⟩, "false", [], none⟩, ⟨.literal, ⟨"tree_1"⟩, "tried", [], none⟩], .selection, some "holds"⟩,
    ⟨23, [⟨.literal, ⟨"isc"⟩, "some", [], none⟩, ⟨.literal, ⟨"rch"⟩, "passed", [], none⟩, ⟨.literal, ⟨"olef"⟩, "shape_the_entry_speaks_of", [], none⟩, ⟨.cmp, ⟨"gc"⟩, "1", [], some .ge⟩, ⟨.cmp, ⟨"gc"⟩, "1", [], some .le⟩, ⟨.member, ⟨"he"⟩, "", ["none", "raise_or_refusal_every_path"], none⟩, ⟨.literal, ⟨"fe"⟩, "none", [], none⟩, ⟨.member, ⟨"wm"⟩, "", ["none", "in_ctxmgr"], none⟩, ⟨.cmp, ⟨"dbc"⟩, "1", [], some .ge⟩, ⟨.cmp, ⟨"dbc"⟩, "1", [], some .le⟩, ⟨.cmp, ⟨"ddc"⟩, "1", [], some .ge⟩, ⟨.literal, ⟨"dct"⟩, "calls_through", [], none⟩, ⟨.literal, ⟨"das"⟩, "false", [], none⟩, ⟨.literal, ⟨"dgn"⟩, "false", [], none⟩], .selection, some "folder_not_a_tried_application"⟩]⟩
  stamp := ⟨[⟨⟨"node"⟩, none, some "n2"⟩, ⟨⟨"part"⟩, none, some "guard"⟩]⟩
  expects := []
  cap := 64

/-- RULES.json, row 3. -/
def rule3 : EachRule where
  row :=
    { rule_id := "n3.b", profile := "stdlib-http", schema_version := 1, phase := .parseBinding, priority := 0,
      source_order := 3, input_kind := ["stdhttp.in_n3_b"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "stdhttpa.ident1_n3_b", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["stdhttp.in_n3_b", "stdhttp.in_n3_b"]
  relation := "stdhttp.in_n3_b"
  order := .source
  keys := [⟨⟨"member"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"part"⟩, "empty", [], none⟩], .selection, some "no_case"⟩,
    ⟨2, [⟨.literal, ⟨"isd"⟩, "none", [], none⟩], .selection, some "no_case"⟩,
    ⟨3, [⟨.literal, ⟨"pre_guard"⟩, "false", [], none⟩], .selection, some "no_case"⟩,
    ⟨4, [⟨.literal, ⟨"bef"⟩, "simple_statements_last_a_return_or_raise", [], none⟩, ⟨.literal, ⟨"bentf"⟩, "another_shape", [], none⟩], .selection, some "branch_shape_without_entry"⟩,
    ⟨5, [⟨.literal, ⟨"bef"⟩, "simple_statements_last_a_return_or_raise", [], none⟩, ⟨.literal, ⟨"bentf"⟩, "shape_the_entry_speaks_of", [], none⟩, ⟨.literal, ⟨"bp"⟩, "none", [], none⟩], .selection, some "no_case"⟩,
    ⟨6, [⟨.literal, ⟨"bef"⟩, "simple_statements_none_an_exit", [], none⟩], .selection, some "no_case"⟩,
    ⟨7, [⟨.literal, ⟨"bef"⟩, "simple_statements_last_a_return_or_raise", [], none⟩, ⟨.literal, ⟨"bp"⟩, "through_unread", [], none⟩], .selection, some "branch_end_unread"⟩,
    ⟨8, [⟨.literal, ⟨"bef"⟩, "simple_statements_last_a_return_or_raise", [], none⟩, ⟨.literal, ⟨"bp"⟩, "clear", [], none⟩, ⟨.member, ⟨"test_form"⟩, "", ["prefix", "suffix", "other"], none⟩], .selection, some "branch_test_not_exact"⟩,
    ⟨9, [⟨.literal, ⟨"bef"⟩, "simple_statements_last_a_return_or_raise", [], none⟩, ⟨.literal, ⟨"bentf"⟩, "shape_the_entry_speaks_of", [], none⟩, ⟨.literal, ⟨"bp"⟩, "clear", [], none⟩, ⟨.member, ⟨"test_form"⟩, "", ["eq", "in_literal", "and_command", "or_of"], none⟩, ⟨.literal, ⟨"tree_1"⟩, "tried", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"bef"⟩, "simple_statements_last_a_return_or_raise", [], none⟩, ⟨.literal, ⟨"bentf"⟩, "shape_the_entry_speaks_of", [], none⟩, ⟨.literal, ⟨"bp"⟩, "clear", [], none⟩, ⟨.member, ⟨"test_form"⟩, "", ["eq", "in_literal", "and_command", "or_of"], none⟩], .selection, some "folder_not_a_tried_application"⟩]⟩
  stamp := ⟨[⟨⟨"node"⟩, none, some "n3"⟩, ⟨⟨"part"⟩, none, some "form"⟩]⟩
  expects := []
  cap := 64

/-- RULES.json, row 4. -/
def rule4 : EachRule where
  row :=
    { rule_id := "n3.p", profile := "stdlib-http", schema_version := 1, phase := .parseBinding, priority := 0,
      source_order := 4, input_kind := ["stdhttp.in_n3_p"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "stdhttpa.ident1_n3_p", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["stdhttp.in_n3_p", "stdhttp.in_n3_p"]
  relation := "stdhttp.in_n3_p"
  order := .source
  keys := [⟨⟨"member"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"part"⟩, "empty", [], none⟩], .selection, some "no_case"⟩,
    ⟨2, [⟨.literal, ⟨"bef"⟩, "simple_statements_last_a_return_or_raise", [], none⟩, ⟨.literal, ⟨"bentf"⟩, "another_shape", [], none⟩], .selection, some "branch_shape_without_entry"⟩,
    ⟨3, [⟨.literal, ⟨"bef"⟩, "simple_statements_last_a_return_or_raise", [], none⟩, ⟨.literal, ⟨"bentf"⟩, "shape_the_entry_speaks_of", [], none⟩, ⟨.literal, ⟨"bp"⟩, "none", [], none⟩], .selection, some "no_case"⟩,
    ⟨4, [⟨.literal, ⟨"bef"⟩, "simple_statements_none_an_exit", [], none⟩], .selection, some "no_case"⟩,
    ⟨5, [⟨.literal, ⟨"bef"⟩, "simple_statements_last_a_return_or_raise", [], none⟩, ⟨.literal, ⟨"bp"⟩, "through_unread", [], none⟩], .selection, some "branch_end_unread"⟩,
    ⟨6, [⟨.literal, ⟨"bef"⟩, "simple_statements_last_a_return_or_raise", [], none⟩, ⟨.literal, ⟨"bentf"⟩, "shape_the_entry_speaks_of", [], none⟩, ⟨.literal, ⟨"bp"⟩, "clear", [], none⟩, ⟨.literal, ⟨"pub"⟩, "some", [], none⟩, ⟨.literal, ⟨"public_sent"⟩, "sent", [], none⟩, ⟨.literal, ⟨"tree_1"⟩, "tried", [], none⟩], .selection, some "holds"⟩,
    ⟨8, [⟨.literal, ⟨"bef"⟩, "simple_statements_last_a_return_or_raise", [], none⟩, ⟨.literal, ⟨"bentf"⟩, "shape_the_entry_speaks_of", [], none⟩, ⟨.literal, ⟨"bp"⟩, "clear", [], none⟩, ⟨.literal, ⟨"pub"⟩, "some", [], none⟩, ⟨.literal, ⟨"public_sent"⟩, "sent", [], none⟩], .selection, some "folder_not_a_tried_application"⟩,
    ⟨9, [⟨.literal, ⟨"bef"⟩, "simple_statements_last_a_return_or_raise", [], none⟩, ⟨.literal, ⟨"bp"⟩, "clear", [], none⟩, ⟨.literal, ⟨"pub"⟩, "none", [], none⟩, ⟨.literal, ⟨"public_sent"⟩, "not_sent", [], none⟩], .selection, some "public_list_not_sent"⟩,
    ⟨10, [⟨.literal, ⟨"bef"⟩, "simple_statements_last_a_return_or_raise", [], none⟩, ⟨.literal, ⟨"bp"⟩, "clear", [], none⟩, ⟨.literal, ⟨"pub"⟩, "none", [], none⟩, ⟨.literal, ⟨"public_sent"⟩, "sent", [], none⟩, ⟨.cmp, ⟨"ne"⟩, "0", [], some .ge⟩, ⟨.literal, ⟨"pre_guard"⟩, "true", [], none⟩], .selection, some "disproven_witness_not_built"⟩]⟩
  stamp := ⟨[⟨⟨"node"⟩, none, some "n3"⟩, ⟨⟨"part"⟩, none, some "pairs"⟩]⟩
  expects := []
  cap := 64

/-- RULES.json, row 5. -/
def rule5 : EachRule where
  row :=
    { rule_id := "n1.m", profile := "stdlib-http", schema_version := 1, phase := .parseBinding, priority := 0,
      source_order := 5, input_kind := ["stdhttp.in_n1_m"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "stdhttpa.ident1_n1_m", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["stdhttp.in_n1_m", "stdhttp.in_n1_m"]
  relation := "stdhttp.in_n1_m"
  order := .source
  keys := [⟨⟨"member"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"part"⟩, "empty", [], none⟩], .selection, some "no_case"⟩,
    ⟨2, [⟨.literal, ⟨"isc"⟩, "none", [], none⟩], .selection, some "no_case"⟩,
    ⟨3, [⟨.member, ⟨"form"⟩, "", ["def", "alias"], none⟩, ⟨.literal, ⟨"mas"⟩, "true", [], none⟩], .selection, some "command_method_async"⟩,
    ⟨4, [⟨.member, ⟨"form"⟩, "", ["def", "alias"], none⟩, ⟨.literal, ⟨"mgn"⟩, "true", [], none⟩], .selection, some "command_method_form"⟩,
    ⟨5, [⟨.literal, ⟨"form"⟩, "async_def", [], none⟩], .selection, some "command_method_async"⟩,
    ⟨6, [⟨.literal, ⟨"form"⟩, "other", [], none⟩], .selection, some "command_method_form"⟩,
    ⟨7, [⟨.literal, ⟨"form"⟩, "release_inherited", [], none⟩, ⟨.literal, ⟨"ra"⟩, "refusing_end", [], none⟩], .selection, some "no_case"⟩,
    ⟨8, [⟨.literal, ⟨"form"⟩, "release_inherited", [], none⟩, ⟨.literal, ⟨"fsm"⟩, "none", [], none⟩], .selection, some "framework_route_scope_open"⟩,
    ⟨9, [⟨.literal, ⟨"form"⟩, "release_inherited", [], none⟩, ⟨.literal, ⟨"fsc"⟩, "out", [], none⟩], .selection, some "no_case"⟩,
    ⟨10, [⟨.literal, ⟨"form"⟩, "release_inherited", [], none⟩, ⟨.literal, ⟨"fsc"⟩, "in", [], none⟩, ⟨.literal, ⟨"ra"⟩, "not_refusing_end", [], none⟩], .selection, some "disproven_witness_not_built"⟩,
    ⟨11, [⟨.literal, ⟨"form"⟩, "def", [], none⟩, ⟨.cmp, ⟨"decorators"⟩, "1", [], some .ge⟩, ⟨.literal, ⟨"ct"⟩, "does_not", [], none⟩], .selection, some "command_method_form"⟩,
    ⟨12, [⟨.member, ⟨"form"⟩, "", ["def", "alias"], none⟩, ⟨.literal, ⟨"body_form"⟩, "other", [], none⟩], .selection, some "command_method_body_other"⟩,
    ⟨13, [⟨.member, ⟨"form"⟩, "", ["def", "alias"], none⟩, ⟨.literal, ⟨"body_form"⟩, "call_self_method", [], none⟩, ⟨.literal, ⟨"isd"⟩, "none", [], none⟩], .selection, some "command_method_body_other"⟩,
    ⟨14, [⟨.member, ⟨"form"⟩, "", ["def", "alias"], none⟩, ⟨.literal, ⟨"body_form"⟩, "call_self_method", [], none⟩, ⟨.literal, ⟨"isd"⟩, "some", [], none⟩, ⟨.cmp, ⟨"decorators"⟩, "0", [], some .ge⟩, ⟨.cmp, ⟨"decorators"⟩, "0", [], some .le⟩, ⟨.cmp, ⟨"nb"⟩, "0", [], some .ge⟩, ⟨.literal, ⟨"mas"⟩, "false", [], none⟩, ⟨.literal, ⟨"mgn"⟩, "false", [], none⟩, ⟨.literal, ⟨"tree_1"⟩, "tried", [], none⟩], .selection, some "holds"⟩,
    ⟨15, [⟨.member, ⟨"form"⟩, "", ["def", "alias"], none⟩, ⟨.literal, ⟨"body_form"⟩, "call_self_method", [], none⟩, ⟨.literal, ⟨"isd"⟩, "some", [], none⟩, ⟨.cmp, ⟨"decorators"⟩, "0", [], some .ge⟩, ⟨.cmp, ⟨"decorators"⟩, "0", [], some .le⟩, ⟨.cmp, ⟨"nb"⟩, "0", [], some .ge⟩, ⟨.literal, ⟨"mas"⟩, "false", [], none⟩, ⟨.literal, ⟨"mgn"⟩, "false", [], none⟩], .selection, some "folder_not_a_tried_application"⟩,
    ⟨16, [⟨.literal, ⟨"form"⟩, "def", [], none⟩, ⟨.literal, ⟨"body_form"⟩, "call_self_method", [], none⟩, ⟨.literal, ⟨"isd"⟩, "some", [], none⟩, ⟨.cmp, ⟨"decorators"⟩, "1", [], some .ge⟩, ⟨.literal, ⟨"ct"⟩, "calls_through", [], none⟩, ⟨.cmp, ⟨"nb"⟩, "0", [], some .ge⟩, ⟨.literal, ⟨"mas"⟩, "false", [], none⟩, ⟨.literal, ⟨"mgn"⟩, "false", [], none⟩, ⟨.literal, ⟨"tree_1"⟩, "tried", [], none⟩], .selection, some "holds"⟩,
    ⟨18, [⟨.literal, ⟨"form"⟩, "def", [], none⟩, ⟨.literal, ⟨"body_form"⟩, "call_self_method", [], none⟩, ⟨.literal, ⟨"isd"⟩, "some", [], none⟩, ⟨.cmp, ⟨"decorators"⟩, "1", [], some .ge⟩, ⟨.literal, ⟨"ct"⟩, "calls_through", [], none⟩, ⟨.cmp, ⟨"nb"⟩, "0", [], some .ge⟩, ⟨.literal, ⟨"mas"⟩, "false", [], none⟩, ⟨.literal, ⟨"mgn"⟩, "false", [], none⟩], .selection, some "folder_not_a_tried_application"⟩]⟩
  stamp := ⟨[⟨⟨"node"⟩, none, some "n1"⟩, ⟨⟨"part"⟩, none, some "methods"⟩]⟩
  expects := []
  cap := 64

/-- RULES.json, row 6. -/
def rule6 : EachRule where
  row :=
    { rule_id := "n1.h", profile := "stdlib-http", schema_version := 1, phase := .parseBinding, priority := 0,
      source_order := 6, input_kind := ["stdhttp.in_n1_h"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "stdhttpa.ident1_n1_h", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["stdhttp.in_n1_h", "stdhttp.in_n1_h"]
  relation := "stdhttp.in_n1_h"
  order := .source
  keys := [⟨⟨"member"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"part"⟩, "empty", [], none⟩], .selection, some "no_case"⟩,
    ⟨2, [⟨.literal, ⟨"has"⟩, "true", [], none⟩], .selection, some "definition_not_plain"⟩,
    ⟨3, [⟨.literal, ⟨"hgn"⟩, "true", [], none⟩], .selection, some "definition_not_plain"⟩,
    ⟨4, [⟨.literal, ⟨"sr"⟩, "false", [], none⟩], .selection, some "request_path_hook_overridden"⟩,
    ⟨5, [⟨.literal, ⟨"sr"⟩, "true", [], none⟩, ⟨.literal, ⟨"has"⟩, "false", [], none⟩, ⟨.literal, ⟨"hgn"⟩, "false", [], none⟩, ⟨.literal, ⟨"tree_1"⟩, "tried", [], none⟩], .selection, some "holds"⟩,
    ⟨7, [⟨.literal, ⟨"sr"⟩, "true", [], none⟩, ⟨.literal, ⟨"has"⟩, "false", [], none⟩, ⟨.literal, ⟨"hgn"⟩, "false", [], none⟩], .selection, some "folder_not_a_tried_application"⟩]⟩
  stamp := ⟨[⟨⟨"node"⟩, none, some "n1"⟩, ⟨⟨"part"⟩, none, some "hooks"⟩]⟩
  expects := []
  cap := 64

/-- RULES.json, row 7. -/
def rule7 : EachRule where
  row :=
    { rule_id := "n4", profile := "stdlib-http", schema_version := 1, phase := .parseBinding, priority := 0,
      source_order := 7, input_kind := ["stdhttp.in_n4"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "stdhttpa.ident1_n4", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["stdhttp.in_n4", "stdhttp.in_n4"]
  relation := "stdhttp.in_n4"
  order := .source
  keys := [⟨⟨"member"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"key_given"⟩, "true", [], none⟩, ⟨.literal, ⟨"das"⟩, "true", [], none⟩], .selection, some "definition_not_plain"⟩,
    ⟨2, [⟨.literal, ⟨"key_given"⟩, "true", [], none⟩, ⟨.literal, ⟨"dgn"⟩, "true", [], none⟩], .selection, some "definition_not_plain"⟩,
    ⟨3, [⟨.literal, ⟨"key_given"⟩, "true", [], none⟩, ⟨.literal, ⟨"gas"⟩, "true", [], none⟩], .selection, some "definition_not_plain"⟩,
    ⟨4, [⟨.literal, ⟨"key_given"⟩, "true", [], none⟩, ⟨.literal, ⟨"ggn"⟩, "true", [], none⟩], .selection, some "definition_not_plain"⟩,
    ⟨5, [⟨.literal, ⟨"key_given"⟩, "false", [], none⟩], .selection, some "declared_guard_key_absent"⟩,
    ⟨6, [⟨.literal, ⟨"fb"⟩, "true", [], none⟩], .selection, some "return_truth_unread"⟩,
    ⟨7, [⟨.literal, ⟨"cr"⟩, "not_found", [], none⟩], .selection, some "carrier_read_not_found"⟩,
    ⟨8, [⟨.literal, ⟨"dflt"⟩, "true", [], none⟩], .selection, some "header_read_default"⟩,
    ⟨9, [⟨.literal, ⟨"rcv"⟩, "other", [], none⟩], .selection, some "carrier_receiver_not_handler"⟩,
    ⟨10, [⟨.cmp, ⟨"gbc"⟩, "2", [], some .ge⟩], .selection, some "declared_definition_binding_count"⟩,
    ⟨11, [⟨.cmp, ⟨"gdc"⟩, "1", [], some .ge⟩, ⟨.literal, ⟨"gct"⟩, "does_not", [], none⟩], .selection, some "declared_definition_decorated"⟩,
    ⟨12, [⟨.literal, ⟨"bfr"⟩, "exit", [], none⟩], .selection, some "exit_before_carrier_read"⟩,
    ⟨13, [⟨.literal, ⟨"vu"⟩, "true", [], none⟩], .selection, some "absent_value_used_before_test"⟩,
    ⟨14, [⟨.literal, ⟨"ft"⟩, "other_test", [], none⟩], .selection, some "absence_test_unread"⟩,
    ⟨15, [⟨.member, ⟨"ft"⟩, "", ["absent_false", "none"], none⟩], .selection, some "read_without_absent_test"⟩,
    ⟨16, [⟨.literal, ⟨"ft"⟩, "absent_true", [], none⟩, ⟨.member, ⟨"btw"⟩, "", ["returns", "swallows", "rebinds"], none⟩], .selection, some "statement_between_read_and_test"⟩,
    ⟨17, [⟨.literal, ⟨"ft"⟩, "absent_true", [], none⟩, ⟨.member, ⟨"rl"⟩, "", ["handled_in_try", "finally_returns"], none⟩], .selection, some "raise_handled_in_guard"⟩,
    ⟨18, [⟨.literal, ⟨"ft"⟩, "absent_true", [], none⟩, ⟨.literal, ⟨"rl"⟩, "under_with", [], none⟩], .selection, some "raise_under_with"⟩,
    ⟨19, [⟨.literal, ⟨"ft"⟩, "absent_true", [], none⟩, ⟨.literal, ⟨"tbf"⟩, "simple_statements_last_not_a_raise", [], none⟩], .selection, some "read_without_absent_test"⟩,
    ⟨20, [⟨.literal, ⟨"ft"⟩, "absent_true", [], none⟩, ⟨.literal, ⟨"fte"⟩, "false", [], none⟩], .selection, some "guard_admits_empty_value"⟩,
    ⟨21, [⟨.literal, ⟨"key_given"⟩, "true", [], none⟩, ⟨.literal, ⟨"cr"⟩, "found", [], none⟩, ⟨.literal, ⟨"dflt"⟩, "false", [], none⟩, ⟨.member, ⟨"rcv"⟩, "", ["self", "handler_param_joined"], none⟩, ⟨.cmp, ⟨"gbc"⟩, "1", [], some .ge⟩, ⟨.cmp, ⟨"gbc"⟩, "1", [], some .le⟩, ⟨.cmp, ⟨"gdc"⟩, "0", [], some .ge⟩, ⟨.literal, ⟨"bfr"⟩, "falls_through_only", [], none⟩, ⟨.literal, ⟨"vu"⟩, "false", [], none⟩, ⟨.literal, ⟨"ft"⟩, "absent_true", [], none⟩, ⟨.literal, ⟨"fte"⟩, "true", [], none⟩, ⟨.literal, ⟨"tpf"⟩, "own_level_after_assignments", [], none⟩, ⟨.literal, ⟨"tbf"⟩, "simple_statements_last_a_raise", [], none⟩, ⟨.literal, ⟨"esf"⟩, "inside_the_lists_another_shape", [], none⟩, ⟨.literal, ⟨"rl"⟩, "leaves", [], none⟩, ⟨.literal, ⟨"btw"⟩, "nothing", [], none⟩, ⟨.literal, ⟨"fb"⟩, "false", [], none⟩, ⟨.cmp, ⟨"gn"⟩, "0", [], some .ge⟩, ⟨.literal, ⟨"gas"⟩, "false", [], none⟩, ⟨.literal, ⟨"ggn"⟩, "false", [], none⟩], .selection, some "guard_shape_without_entry"⟩,
    ⟨22, [⟨.literal, ⟨"key_given"⟩, "true", [], none⟩, ⟨.literal, ⟨"cr"⟩, "found", [], none⟩, ⟨.literal, ⟨"dflt"⟩, "false", [], none⟩, ⟨.member, ⟨"rcv"⟩, "", ["self", "handler_param_joined"], none⟩, ⟨.cmp, ⟨"gbc"⟩, "1", [], some .ge⟩, ⟨.cmp, ⟨"gbc"⟩, "1", [], some .le⟩, ⟨.cmp, ⟨"gdc"⟩, "0", [], some .ge⟩, ⟨.cmp, ⟨"gdc"⟩, "0", [], some .le⟩, ⟨.literal, ⟨"bfr"⟩, "falls_through_only", [], none⟩, ⟨.literal, ⟨"vu"⟩, "false", [], none⟩, ⟨.literal, ⟨"ft"⟩, "absent_true", [], none⟩, ⟨.literal, ⟨"fte"⟩, "true", [], none⟩, ⟨.literal, ⟨"tpf"⟩, "own_level_after_assignments", [], none⟩, ⟨.literal, ⟨"tbf"⟩, "simple_statements_last_a_raise", [], none⟩, ⟨.literal, ⟨"esf"⟩, "shape_the_entries_speak_of", [], none⟩, ⟨.literal, ⟨"rl"⟩, "leaves", [], none⟩, ⟨.literal, ⟨"btw"⟩, "nothing", [], none⟩, ⟨.literal, ⟨"fb"⟩, "false", [], none⟩, ⟨.cmp, ⟨"gn"⟩, "0", [], some .ge⟩, ⟨.literal, ⟨"gas"⟩, "false", [], none⟩, ⟨.literal, ⟨"ggn"⟩, "false", [], none⟩, ⟨.literal, ⟨"das"⟩, "false", [], none⟩, ⟨.literal, ⟨"dgn"⟩, "false", [], none⟩, ⟨.literal, ⟨"tree_1"⟩, "tried", [], none⟩], .selection, some "holds"⟩,
    ⟨24, [⟨.literal, ⟨"key_given"⟩, "true", [], none⟩, ⟨.literal, ⟨"cr"⟩, "found", [], none⟩, ⟨.literal, ⟨"dflt"⟩, "false", [], none⟩, ⟨.member, ⟨"rcv"⟩, "", ["self", "handler_param_joined"], none⟩, ⟨.cmp, ⟨"gbc"⟩, "1", [], some .ge⟩, ⟨.cmp, ⟨"gbc"⟩, "1", [], some .le⟩, ⟨.cmp, ⟨"gdc"⟩, "0", [], some .ge⟩, ⟨.cmp, ⟨"gdc"⟩, "0", [], some .le⟩, ⟨.literal, ⟨"bfr"⟩, "falls_through_only", [], none⟩, ⟨.literal, ⟨"vu"⟩, "false", [], none⟩, ⟨.literal, ⟨"ft"⟩, "absent_true", [], none⟩, ⟨.literal, ⟨"fte"⟩, "true", [], none⟩, ⟨.literal, ⟨"tpf"⟩, "own_level_after_assignments", [], none⟩, ⟨.literal, ⟨"tbf"⟩, "simple_statements_last_a_raise", [], none⟩, ⟨.literal, ⟨"esf"⟩, "shape_the_entries_speak_of", [], none⟩, ⟨.literal, ⟨"rl"⟩, "leaves", [], none⟩, ⟨.literal, ⟨"btw"⟩, "nothing", [], none⟩, ⟨.literal, ⟨"fb"⟩, "false", [], none⟩, ⟨.cmp, ⟨"gn"⟩, "0", [], some .ge⟩, ⟨.literal, ⟨"gas"⟩, "false", [], none⟩, ⟨.literal, ⟨"ggn"⟩, "false", [], none⟩, ⟨.literal, ⟨"das"⟩, "false", [], none⟩, ⟨.literal, ⟨"dgn"⟩, "false", [], none⟩], .selection, some "folder_not_a_tried_application"⟩,
    ⟨25, [⟨.literal, ⟨"key_given"⟩, "true", [], none⟩, ⟨.literal, ⟨"cr"⟩, "found", [], none⟩, ⟨.literal, ⟨"dflt"⟩, "false", [], none⟩, ⟨.member, ⟨"rcv"⟩, "", ["self", "handler_param_joined"], none⟩, ⟨.cmp, ⟨"gbc"⟩, "1", [], some .ge⟩, ⟨.cmp, ⟨"gbc"⟩, "1", [], some .le⟩, ⟨.cmp, ⟨"gdc"⟩, "1", [], some .ge⟩, ⟨.literal, ⟨"gct"⟩, "calls_through", [], none⟩, ⟨.literal, ⟨"bfr"⟩, "falls_through_only", [], none⟩, ⟨.literal, ⟨"vu"⟩, "false", [], none⟩, ⟨.literal, ⟨"ft"⟩, "absent_true", [], none⟩, ⟨.literal, ⟨"fte"⟩, "true", [], none⟩, ⟨.literal, ⟨"tpf"⟩, "own_level_after_assignments", [], none⟩, ⟨.literal, ⟨"tbf"⟩, "simple_statements_last_a_raise", [], none⟩, ⟨.literal, ⟨"esf"⟩, "shape_the_entries_speak_of", [], none⟩, ⟨.literal, ⟨"rl"⟩, "leaves", [], none⟩, ⟨.literal, ⟨"btw"⟩, "nothing", [], none⟩, ⟨.literal, ⟨"fb"⟩, "false", [], none⟩, ⟨.cmp, ⟨"gn"⟩, "0", [], some .ge⟩, ⟨.literal, ⟨"gas"⟩, "false", [], none⟩, ⟨.literal, ⟨"ggn"⟩, "false", [], none⟩, ⟨.literal, ⟨"das"⟩, "false", [], none⟩, ⟨.literal, ⟨"dgn"⟩, "false", [], none⟩, ⟨.literal, ⟨"tree_1"⟩, "tried", [], none⟩], .selection, some "holds"⟩,
    ⟨27, [⟨.literal, ⟨"key_given"⟩, "true", [], none⟩, ⟨.literal, ⟨"cr"⟩, "found", [], none⟩, ⟨.literal, ⟨"dflt"⟩, "false", [], none⟩, ⟨.member, ⟨"rcv"⟩, "", ["self", "handler_param_joined"], none⟩, ⟨.cmp, ⟨"gbc"⟩, "1", [], some .ge⟩, ⟨.cmp, ⟨"gbc"⟩, "1", [], some .le⟩, ⟨.cmp, ⟨"gdc"⟩, "1", [], some .ge⟩, ⟨.literal, ⟨"gct"⟩, "calls_through", [], none⟩, ⟨.literal, ⟨"bfr"⟩, "falls_through_only", [], none⟩, ⟨.literal, ⟨"vu"⟩, "false", [], none⟩, ⟨.literal, ⟨"ft"⟩, "absent_true", [], none⟩, ⟨.literal, ⟨"fte"⟩, "true", [], none⟩, ⟨.literal, ⟨"tpf"⟩, "own_level_after_assignments", [], none⟩, ⟨.literal, ⟨"tbf"⟩, "simple_statements_last_a_raise", [], none⟩, ⟨.literal, ⟨"esf"⟩, "shape_the_entries_speak_of", [], none⟩, ⟨.literal, ⟨"rl"⟩, "leaves", [], none⟩, ⟨.literal, ⟨"btw"⟩, "nothing", [], none⟩, ⟨.literal, ⟨"fb"⟩, "false", [], none⟩, ⟨.cmp, ⟨"gn"⟩, "0", [], some .ge⟩, ⟨.literal, ⟨"gas"⟩, "false", [], none⟩, ⟨.literal, ⟨"ggn"⟩, "false", [], none⟩, ⟨.literal, ⟨"das"⟩, "false", [], none⟩, ⟨.literal, ⟨"dgn"⟩, "false", [], none⟩], .selection, some "folder_not_a_tried_application"⟩]⟩
  stamp := ⟨[⟨⟨"node"⟩, none, some "n4"⟩]⟩
  expects := []
  cap := 64

/-- RULES.json, row 8. -/
def rule8 : EachRule where
  row :=
    { rule_id := "n0.f", profile := "stdlib-http", schema_version := 1, phase := .parseBinding, priority := 0,
      source_order := 8, input_kind := ["stdhttp.in_n0_f"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "stdhttpa.ident1_n0_f", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["stdhttp.in_n0_f", "stdhttp.in_n0_f"]
  relation := "stdhttp.in_n0_f"
  order := .source
  keys := [⟨⟨"member"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"isc"⟩, "none", [], none⟩], .selection, some "handler_class_not_declared"⟩,
    ⟨2, [⟨.literal, ⟨"isc"⟩, "some", [], none⟩, ⟨.cmp, ⟨"nf"⟩, "0", [], some .ge⟩, ⟨.literal, ⟨"tree_1"⟩, "tried", [], none⟩], .selection, some "holds"⟩,
    ⟨4, [⟨.literal, ⟨"isc"⟩, "some", [], none⟩, ⟨.cmp, ⟨"nf"⟩, "0", [], some .ge⟩], .selection, some "folder_not_a_tried_application"⟩]⟩
  stamp := ⟨[⟨⟨"node"⟩, none, some "n0"⟩, ⟨⟨"part"⟩, none, some "constructions"⟩]⟩
  expects := []
  cap := 64

/-- RULES.json, row 9. -/
def rule9 : EachRule where
  row :=
    { rule_id := "n0.s", profile := "stdlib-http", schema_version := 1, phase := .parseBinding, priority := 0,
      source_order := 9, input_kind := ["stdhttp.in_n0_s"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "stdhttpa.ident1_n0_s", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["stdhttp.in_n0_s", "stdhttp.in_n0_s"]
  relation := "stdhttp.in_n0_s"
  order := .source
  keys := [⟨⟨"member"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"part"⟩, "empty", [], none⟩], .selection, some "no_case"⟩,
    ⟨2, [⟨.literal, ⟨"owner"⟩, "server", [], none⟩], .selection, some "server_dispatch_overridden"⟩,
    ⟨3, [⟨.literal, ⟨"owner"⟩, "handler", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"node"⟩, none, some "n0"⟩, ⟨⟨"part"⟩, none, some "servers"⟩]⟩
  expects := []
  cap := 64

/-- RULES.json, row 10. -/
def rule10 : EachRule where
  row :=
    { rule_id := "n5", profile := "stdlib-http", schema_version := 1, phase := .parseBinding, priority := 0,
      source_order := 10, input_kind := ["stdhttp.in_n5"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "stdhttpa.ident1_n5", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["stdhttp.in_n5", "stdhttp.in_n5"]
  relation := "stdhttp.in_n5"
  order := .source
  keys := [⟨⟨"member"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"used"⟩, "some", [], none⟩, ⟨.member, ⟨"outcome"⟩, "", ["not_utf8", "byte_order_mark", "encoding_declared", "syntax_error", "value_error", "symbol_table_refused", "code_refused", "parse_recursion_limit", "parse_memory_limit", "symbol_table_recursion_limit", "symbol_table_memory_limit", "code_recursion_limit", "code_memory_limit", "code_time_limit", "node_form_constant_limit", "node_form_depth_limit", "over_size_cap", "not_read_input_cap", "path_form"], none⟩], .selection, some "file_outcome_not_accepted"⟩,
    ⟨2, [⟨.literal, ⟨"used"⟩, "some", [], none⟩, ⟨.literal, ⟨"tree_1"⟩, "tried", [], none⟩], .selection, some "holds"⟩,
    ⟨4, [⟨.literal, ⟨"used"⟩, "some", [], none⟩], .selection, some "folder_not_a_tried_application"⟩,
    ⟨5, [⟨.literal, ⟨"used"⟩, "none", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"node"⟩, none, some "n5"⟩]⟩
  expects := []
  cap := 64

/-- RULES.json, row 11. -/
def rule11 : EachRule where
  row :=
    { rule_id := "n2.d", profile := "stdlib-http", schema_version := 1, phase := .parseBinding, priority := 0,
      source_order := 11, input_kind := ["stdhttp.in_n2_g"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "stdhttpa.ident1_n2_d", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["stdhttp.in_n2_g", "stdhttp.in_n2_g"]
  relation := "stdhttp.in_n2_g"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"part"⟩, "member", [], none⟩, ⟨.literal, ⟨"isd"⟩, "some", [], none⟩, ⟨.cmp, ⟨"gc"⟩, "0", [], some .ge⟩, ⟨.cmp, ⟨"gc"⟩, "0", [], some .le⟩, ⟨.cmp, ⟨"ecr"⟩, "0", [], some .ge⟩, ⟨.cmp, ⟨"ecr"⟩, "0", [], some .le⟩, ⟨.cmp, ⟨"drc"⟩, "0", [], some .ge⟩, ⟨.cmp, ⟨"drc"⟩, "0", [], some .le⟩], .selection, some "no_case"⟩,
    ⟨2, [⟨.literal, ⟨"part"⟩, "member", [], none⟩, ⟨.literal, ⟨"isd"⟩, "some", [], none⟩, ⟨.cmp, ⟨"gc"⟩, "0", [], some .ge⟩, ⟨.cmp, ⟨"gc"⟩, "0", [], some .le⟩, ⟨.cmp, ⟨"ecr"⟩, "1", [], some .ge⟩, ⟨.cmp, ⟨"drc"⟩, "0", [], some .ge⟩], .selection, some "no_case"⟩,
    ⟨3, [⟨.literal, ⟨"part"⟩, "member", [], none⟩, ⟨.literal, ⟨"isd"⟩, "some", [], none⟩, ⟨.cmp, ⟨"gc"⟩, "0", [], some .ge⟩, ⟨.cmp, ⟨"gc"⟩, "0", [], some .le⟩, ⟨.cmp, ⟨"drc"⟩, "1", [], some .ge⟩], .selection, some "no_case"⟩,
    ⟨4, [⟨.literal, ⟨"part"⟩, "member", [], none⟩, ⟨.literal, ⟨"isg"⟩, "some", [], none⟩, ⟨.literal, ⟨"isd"⟩, "some", [], none⟩], .selection, some "no_case"⟩,
    ⟨5, [⟨.literal, ⟨"part"⟩, "member", [], none⟩], .selection, some "no_guard_of_a_read_form"⟩,
    ⟨6, [⟨.literal, ⟨"part"⟩, "empty", [], none⟩], .selection, some "no_guard_of_a_read_form"⟩]⟩
  stamp := ⟨[⟨⟨"node"⟩, none, some "n2"⟩, ⟨⟨"part"⟩, none, some "dispatcher"⟩]⟩
  expects := []
  cap := 64

/-- RULES.json, row 12. -/
def rule12 : EachRule where
  row :=
    { rule_id := "n0.t", profile := "stdlib-http", schema_version := 1, phase := .parseBinding, priority := 0,
      source_order := 12, input_kind := ["trunk.input_pair"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "stdhttpa.ident1_n0_t", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["trunk.input_pair", "trunk.input_pair"]
  relation := "trunk.input_pair"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"pair_sha256"⟩, "1b62c21ffba5301eac6d1ae327bed2e6d7bc43f5cae19b3c2f02625a429e6be3", [], none⟩], .selection, some "no_case"⟩,
    ⟨2, [], .selection, some "folder_not_a_tried_application"⟩]⟩
  stamp := ⟨[⟨⟨"node"⟩, none, some "n0"⟩, ⟨⟨"part"⟩, none, some "tree"⟩]⟩
  expects := []
  cap := 64

/-- RULES.json, row 13. -/
def rule13 : EachRule where
  row :=
    { rule_id := "fold.ident-1.ident1_n2_b", profile := "stdlib-http", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 13, input_kind := ["stdhttpa.ident1_n2_b"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "stdhttpa.fold_part", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["stdhttpa.ident1_n2_b", "stdhttpa.ident1_n2_b"]
  relation := "stdhttpa.ident1_n2_b"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "no_guard_of_a_read_form", [], none⟩], .selection, some "no_guard_of_a_read_form"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "definition_not_plain", [], none⟩], .selection, some "definition_not_plain"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "branch_shape_without_entry", [], none⟩], .selection, some "branch_shape_without_entry"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "branch_end_unread", [], none⟩], .selection, some "branch_end_unread"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "pre_guard_write_falls_through", [], none⟩], .selection, some "pre_guard_write_falls_through"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "passed_shape_without_entry", [], none⟩], .selection, some "passed_shape_without_entry"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "declared_definition_not_called", [], none⟩], .selection, some "declared_definition_not_called"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "declared_call_count", [], none⟩], .selection, some "declared_call_count"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "declared_call_conditional", [], none⟩], .selection, some "declared_call_conditional"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "declared_call_exception_handled", [], none⟩], .selection, some "declared_call_exception_handled"⟩,
    ⟨11, [⟨.literal, ⟨"word"⟩, "declared_call_finally_exits", [], none⟩], .selection, some "declared_call_finally_exits"⟩,
    ⟨12, [⟨.literal, ⟨"word"⟩, "dispatcher_binding_count", [], none⟩], .selection, some "dispatcher_binding_count"⟩,
    ⟨13, [⟨.literal, ⟨"word"⟩, "dispatcher_decorated", [], none⟩], .selection, some "dispatcher_decorated"⟩,
    ⟨14, [⟨.literal, ⟨"word"⟩, "guard_call_qualifier_not_handler_class", [], none⟩], .selection, some "guard_call_qualifier_not_handler_class"⟩,
    ⟨15, [⟨.literal, ⟨"word"⟩, "own_level_shape_without_entry", [], none⟩], .selection, some "own_level_shape_without_entry"⟩,
    ⟨16, [⟨.literal, ⟨"word"⟩, "branch_test_not_exact", [], none⟩], .selection, some "branch_test_not_exact"⟩,
    ⟨17, [⟨.literal, ⟨"word"⟩, "public_list_not_sent", [], none⟩], .selection, some "public_list_not_sent"⟩,
    ⟨18, [⟨.literal, ⟨"word"⟩, "disproven_witness_not_built", [], none⟩], .selection, some "disproven_witness_not_built"⟩,
    ⟨19, [⟨.literal, ⟨"word"⟩, "command_method_async", [], none⟩], .selection, some "command_method_async"⟩,
    ⟨20, [⟨.literal, ⟨"word"⟩, "command_method_form", [], none⟩], .selection, some "command_method_form"⟩,
    ⟨21, [⟨.literal, ⟨"word"⟩, "framework_route_scope_open", [], none⟩], .selection, some "framework_route_scope_open"⟩,
    ⟨22, [⟨.literal, ⟨"word"⟩, "command_method_body_other", [], none⟩], .selection, some "command_method_body_other"⟩,
    ⟨23, [⟨.literal, ⟨"word"⟩, "request_path_hook_overridden", [], none⟩], .selection, some "request_path_hook_overridden"⟩,
    ⟨24, [⟨.literal, ⟨"word"⟩, "declared_guard_key_absent", [], none⟩], .selection, some "declared_guard_key_absent"⟩,
    ⟨25, [⟨.literal, ⟨"word"⟩, "return_truth_unread", [], none⟩], .selection, some "return_truth_unread"⟩,
    ⟨26, [⟨.literal, ⟨"word"⟩, "carrier_read_not_found", [], none⟩], .selection, some "carrier_read_not_found"⟩,
    ⟨27, [⟨.literal, ⟨"word"⟩, "header_read_default", [], none⟩], .selection, some "header_read_default"⟩,
    ⟨28, [⟨.literal, ⟨"word"⟩, "carrier_receiver_not_handler", [], none⟩], .selection, some "carrier_receiver_not_handler"⟩,
    ⟨29, [⟨.literal, ⟨"word"⟩, "declared_definition_binding_count", [], none⟩], .selection, some "declared_definition_binding_count"⟩,
    ⟨30, [⟨.literal, ⟨"word"⟩, "declared_definition_decorated", [], none⟩], .selection, some "declared_definition_decorated"⟩,
    ⟨31, [⟨.literal, ⟨"word"⟩, "exit_before_carrier_read", [], none⟩], .selection, some "exit_before_carrier_read"⟩,
    ⟨32, [⟨.literal, ⟨"word"⟩, "absent_value_used_before_test", [], none⟩], .selection, some "absent_value_used_before_test"⟩,
    ⟨33, [⟨.literal, ⟨"word"⟩, "absence_test_unread", [], none⟩], .selection, some "absence_test_unread"⟩,
    ⟨34, [⟨.literal, ⟨"word"⟩, "read_without_absent_test", [], none⟩], .selection, some "read_without_absent_test"⟩,
    ⟨35, [⟨.literal, ⟨"word"⟩, "raise_handled_in_guard", [], none⟩], .selection, some "raise_handled_in_guard"⟩,
    ⟨36, [⟨.literal, ⟨"word"⟩, "raise_under_with", [], none⟩], .selection, some "raise_under_with"⟩,
    ⟨37, [⟨.literal, ⟨"word"⟩, "statement_between_read_and_test", [], none⟩], .selection, some "statement_between_read_and_test"⟩,
    ⟨38, [⟨.literal, ⟨"word"⟩, "guard_admits_empty_value", [], none⟩], .selection, some "guard_admits_empty_value"⟩,
    ⟨39, [⟨.literal, ⟨"word"⟩, "guard_shape_without_entry", [], none⟩], .selection, some "guard_shape_without_entry"⟩,
    ⟨40, [⟨.literal, ⟨"word"⟩, "handler_class_not_declared", [], none⟩], .selection, some "handler_class_not_declared"⟩,
    ⟨41, [⟨.literal, ⟨"word"⟩, "server_dispatch_overridden", [], none⟩], .selection, some "server_dispatch_overridden"⟩,
    ⟨42, [⟨.literal, ⟨"word"⟩, "file_outcome_not_accepted", [], none⟩], .selection, some "file_outcome_not_accepted"⟩,
    ⟨43, [⟨.literal, ⟨"word"⟩, "folder_not_a_tried_application", [], none⟩], .selection, some "folder_not_a_tried_application"⟩,
    ⟨44, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨45, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"for"⟩, none, some "IDENT-1"⟩, ⟨⟨"part"⟩, none, some "ident1_n2_b"⟩]⟩
  expects := [⟨"n2.b", [("node", "n2"), ("part", "branch")]⟩]
  cap := 64

/-- RULES.json, row 14. -/
def rule14 : EachRule where
  row :=
    { rule_id := "fold.ident-1.ident1_n2_s", profile := "stdlib-http", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 14, input_kind := ["stdhttpa.ident1_n2_s"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "stdhttpa.fold_part", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["stdhttpa.ident1_n2_s", "stdhttpa.ident1_n2_s"]
  relation := "stdhttpa.ident1_n2_s"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "no_guard_of_a_read_form", [], none⟩], .selection, some "no_guard_of_a_read_form"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "definition_not_plain", [], none⟩], .selection, some "definition_not_plain"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "branch_shape_without_entry", [], none⟩], .selection, some "branch_shape_without_entry"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "branch_end_unread", [], none⟩], .selection, some "branch_end_unread"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "pre_guard_write_falls_through", [], none⟩], .selection, some "pre_guard_write_falls_through"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "passed_shape_without_entry", [], none⟩], .selection, some "passed_shape_without_entry"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "declared_definition_not_called", [], none⟩], .selection, some "declared_definition_not_called"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "declared_call_count", [], none⟩], .selection, some "declared_call_count"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "declared_call_conditional", [], none⟩], .selection, some "declared_call_conditional"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "declared_call_exception_handled", [], none⟩], .selection, some "declared_call_exception_handled"⟩,
    ⟨11, [⟨.literal, ⟨"word"⟩, "declared_call_finally_exits", [], none⟩], .selection, some "declared_call_finally_exits"⟩,
    ⟨12, [⟨.literal, ⟨"word"⟩, "dispatcher_binding_count", [], none⟩], .selection, some "dispatcher_binding_count"⟩,
    ⟨13, [⟨.literal, ⟨"word"⟩, "dispatcher_decorated", [], none⟩], .selection, some "dispatcher_decorated"⟩,
    ⟨14, [⟨.literal, ⟨"word"⟩, "guard_call_qualifier_not_handler_class", [], none⟩], .selection, some "guard_call_qualifier_not_handler_class"⟩,
    ⟨15, [⟨.literal, ⟨"word"⟩, "own_level_shape_without_entry", [], none⟩], .selection, some "own_level_shape_without_entry"⟩,
    ⟨16, [⟨.literal, ⟨"word"⟩, "branch_test_not_exact", [], none⟩], .selection, some "branch_test_not_exact"⟩,
    ⟨17, [⟨.literal, ⟨"word"⟩, "public_list_not_sent", [], none⟩], .selection, some "public_list_not_sent"⟩,
    ⟨18, [⟨.literal, ⟨"word"⟩, "disproven_witness_not_built", [], none⟩], .selection, some "disproven_witness_not_built"⟩,
    ⟨19, [⟨.literal, ⟨"word"⟩, "command_method_async", [], none⟩], .selection, some "command_method_async"⟩,
    ⟨20, [⟨.literal, ⟨"word"⟩, "command_method_form", [], none⟩], .selection, some "command_method_form"⟩,
    ⟨21, [⟨.literal, ⟨"word"⟩, "framework_route_scope_open", [], none⟩], .selection, some "framework_route_scope_open"⟩,
    ⟨22, [⟨.literal, ⟨"word"⟩, "command_method_body_other", [], none⟩], .selection, some "command_method_body_other"⟩,
    ⟨23, [⟨.literal, ⟨"word"⟩, "request_path_hook_overridden", [], none⟩], .selection, some "request_path_hook_overridden"⟩,
    ⟨24, [⟨.literal, ⟨"word"⟩, "declared_guard_key_absent", [], none⟩], .selection, some "declared_guard_key_absent"⟩,
    ⟨25, [⟨.literal, ⟨"word"⟩, "return_truth_unread", [], none⟩], .selection, some "return_truth_unread"⟩,
    ⟨26, [⟨.literal, ⟨"word"⟩, "carrier_read_not_found", [], none⟩], .selection, some "carrier_read_not_found"⟩,
    ⟨27, [⟨.literal, ⟨"word"⟩, "header_read_default", [], none⟩], .selection, some "header_read_default"⟩,
    ⟨28, [⟨.literal, ⟨"word"⟩, "carrier_receiver_not_handler", [], none⟩], .selection, some "carrier_receiver_not_handler"⟩,
    ⟨29, [⟨.literal, ⟨"word"⟩, "declared_definition_binding_count", [], none⟩], .selection, some "declared_definition_binding_count"⟩,
    ⟨30, [⟨.literal, ⟨"word"⟩, "declared_definition_decorated", [], none⟩], .selection, some "declared_definition_decorated"⟩,
    ⟨31, [⟨.literal, ⟨"word"⟩, "exit_before_carrier_read", [], none⟩], .selection, some "exit_before_carrier_read"⟩,
    ⟨32, [⟨.literal, ⟨"word"⟩, "absent_value_used_before_test", [], none⟩], .selection, some "absent_value_used_before_test"⟩,
    ⟨33, [⟨.literal, ⟨"word"⟩, "absence_test_unread", [], none⟩], .selection, some "absence_test_unread"⟩,
    ⟨34, [⟨.literal, ⟨"word"⟩, "read_without_absent_test", [], none⟩], .selection, some "read_without_absent_test"⟩,
    ⟨35, [⟨.literal, ⟨"word"⟩, "raise_handled_in_guard", [], none⟩], .selection, some "raise_handled_in_guard"⟩,
    ⟨36, [⟨.literal, ⟨"word"⟩, "raise_under_with", [], none⟩], .selection, some "raise_under_with"⟩,
    ⟨37, [⟨.literal, ⟨"word"⟩, "statement_between_read_and_test", [], none⟩], .selection, some "statement_between_read_and_test"⟩,
    ⟨38, [⟨.literal, ⟨"word"⟩, "guard_admits_empty_value", [], none⟩], .selection, some "guard_admits_empty_value"⟩,
    ⟨39, [⟨.literal, ⟨"word"⟩, "guard_shape_without_entry", [], none⟩], .selection, some "guard_shape_without_entry"⟩,
    ⟨40, [⟨.literal, ⟨"word"⟩, "handler_class_not_declared", [], none⟩], .selection, some "handler_class_not_declared"⟩,
    ⟨41, [⟨.literal, ⟨"word"⟩, "server_dispatch_overridden", [], none⟩], .selection, some "server_dispatch_overridden"⟩,
    ⟨42, [⟨.literal, ⟨"word"⟩, "file_outcome_not_accepted", [], none⟩], .selection, some "file_outcome_not_accepted"⟩,
    ⟨43, [⟨.literal, ⟨"word"⟩, "folder_not_a_tried_application", [], none⟩], .selection, some "folder_not_a_tried_application"⟩,
    ⟨44, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨45, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"for"⟩, none, some "IDENT-1"⟩, ⟨⟨"part"⟩, none, some "ident1_n2_s"⟩]⟩
  expects := [⟨"n2.s", [("node", "n2"), ("part", "statement")]⟩]
  cap := 64

/-- RULES.json, row 15. -/
def rule15 : EachRule where
  row :=
    { rule_id := "fold.ident-1.ident1_n2_g", profile := "stdlib-http", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 15, input_kind := ["stdhttpa.ident1_n2_g"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "stdhttpa.fold_part", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["stdhttpa.ident1_n2_g", "stdhttpa.ident1_n2_g"]
  relation := "stdhttpa.ident1_n2_g"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "no_guard_of_a_read_form", [], none⟩], .selection, some "no_guard_of_a_read_form"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "definition_not_plain", [], none⟩], .selection, some "definition_not_plain"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "branch_shape_without_entry", [], none⟩], .selection, some "branch_shape_without_entry"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "branch_end_unread", [], none⟩], .selection, some "branch_end_unread"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "pre_guard_write_falls_through", [], none⟩], .selection, some "pre_guard_write_falls_through"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "passed_shape_without_entry", [], none⟩], .selection, some "passed_shape_without_entry"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "declared_definition_not_called", [], none⟩], .selection, some "declared_definition_not_called"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "declared_call_count", [], none⟩], .selection, some "declared_call_count"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "declared_call_conditional", [], none⟩], .selection, some "declared_call_conditional"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "declared_call_exception_handled", [], none⟩], .selection, some "declared_call_exception_handled"⟩,
    ⟨11, [⟨.literal, ⟨"word"⟩, "declared_call_finally_exits", [], none⟩], .selection, some "declared_call_finally_exits"⟩,
    ⟨12, [⟨.literal, ⟨"word"⟩, "dispatcher_binding_count", [], none⟩], .selection, some "dispatcher_binding_count"⟩,
    ⟨13, [⟨.literal, ⟨"word"⟩, "dispatcher_decorated", [], none⟩], .selection, some "dispatcher_decorated"⟩,
    ⟨14, [⟨.literal, ⟨"word"⟩, "guard_call_qualifier_not_handler_class", [], none⟩], .selection, some "guard_call_qualifier_not_handler_class"⟩,
    ⟨15, [⟨.literal, ⟨"word"⟩, "own_level_shape_without_entry", [], none⟩], .selection, some "own_level_shape_without_entry"⟩,
    ⟨16, [⟨.literal, ⟨"word"⟩, "branch_test_not_exact", [], none⟩], .selection, some "branch_test_not_exact"⟩,
    ⟨17, [⟨.literal, ⟨"word"⟩, "public_list_not_sent", [], none⟩], .selection, some "public_list_not_sent"⟩,
    ⟨18, [⟨.literal, ⟨"word"⟩, "disproven_witness_not_built", [], none⟩], .selection, some "disproven_witness_not_built"⟩,
    ⟨19, [⟨.literal, ⟨"word"⟩, "command_method_async", [], none⟩], .selection, some "command_method_async"⟩,
    ⟨20, [⟨.literal, ⟨"word"⟩, "command_method_form", [], none⟩], .selection, some "command_method_form"⟩,
    ⟨21, [⟨.literal, ⟨"word"⟩, "framework_route_scope_open", [], none⟩], .selection, some "framework_route_scope_open"⟩,
    ⟨22, [⟨.literal, ⟨"word"⟩, "command_method_body_other", [], none⟩], .selection, some "command_method_body_other"⟩,
    ⟨23, [⟨.literal, ⟨"word"⟩, "request_path_hook_overridden", [], none⟩], .selection, some "request_path_hook_overridden"⟩,
    ⟨24, [⟨.literal, ⟨"word"⟩, "declared_guard_key_absent", [], none⟩], .selection, some "declared_guard_key_absent"⟩,
    ⟨25, [⟨.literal, ⟨"word"⟩, "return_truth_unread", [], none⟩], .selection, some "return_truth_unread"⟩,
    ⟨26, [⟨.literal, ⟨"word"⟩, "carrier_read_not_found", [], none⟩], .selection, some "carrier_read_not_found"⟩,
    ⟨27, [⟨.literal, ⟨"word"⟩, "header_read_default", [], none⟩], .selection, some "header_read_default"⟩,
    ⟨28, [⟨.literal, ⟨"word"⟩, "carrier_receiver_not_handler", [], none⟩], .selection, some "carrier_receiver_not_handler"⟩,
    ⟨29, [⟨.literal, ⟨"word"⟩, "declared_definition_binding_count", [], none⟩], .selection, some "declared_definition_binding_count"⟩,
    ⟨30, [⟨.literal, ⟨"word"⟩, "declared_definition_decorated", [], none⟩], .selection, some "declared_definition_decorated"⟩,
    ⟨31, [⟨.literal, ⟨"word"⟩, "exit_before_carrier_read", [], none⟩], .selection, some "exit_before_carrier_read"⟩,
    ⟨32, [⟨.literal, ⟨"word"⟩, "absent_value_used_before_test", [], none⟩], .selection, some "absent_value_used_before_test"⟩,
    ⟨33, [⟨.literal, ⟨"word"⟩, "absence_test_unread", [], none⟩], .selection, some "absence_test_unread"⟩,
    ⟨34, [⟨.literal, ⟨"word"⟩, "read_without_absent_test", [], none⟩], .selection, some "read_without_absent_test"⟩,
    ⟨35, [⟨.literal, ⟨"word"⟩, "raise_handled_in_guard", [], none⟩], .selection, some "raise_handled_in_guard"⟩,
    ⟨36, [⟨.literal, ⟨"word"⟩, "raise_under_with", [], none⟩], .selection, some "raise_under_with"⟩,
    ⟨37, [⟨.literal, ⟨"word"⟩, "statement_between_read_and_test", [], none⟩], .selection, some "statement_between_read_and_test"⟩,
    ⟨38, [⟨.literal, ⟨"word"⟩, "guard_admits_empty_value", [], none⟩], .selection, some "guard_admits_empty_value"⟩,
    ⟨39, [⟨.literal, ⟨"word"⟩, "guard_shape_without_entry", [], none⟩], .selection, some "guard_shape_without_entry"⟩,
    ⟨40, [⟨.literal, ⟨"word"⟩, "handler_class_not_declared", [], none⟩], .selection, some "handler_class_not_declared"⟩,
    ⟨41, [⟨.literal, ⟨"word"⟩, "server_dispatch_overridden", [], none⟩], .selection, some "server_dispatch_overridden"⟩,
    ⟨42, [⟨.literal, ⟨"word"⟩, "file_outcome_not_accepted", [], none⟩], .selection, some "file_outcome_not_accepted"⟩,
    ⟨43, [⟨.literal, ⟨"word"⟩, "folder_not_a_tried_application", [], none⟩], .selection, some "folder_not_a_tried_application"⟩,
    ⟨44, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨45, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"for"⟩, none, some "IDENT-1"⟩, ⟨⟨"part"⟩, none, some "ident1_n2_g"⟩]⟩
  expects := [⟨"n2.g", [("node", "n2"), ("part", "guard")]⟩]
  cap := 64

/-- RULES.json, row 16. -/
def rule16 : EachRule where
  row :=
    { rule_id := "fold.ident-1.ident1_n3_b", profile := "stdlib-http", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 16, input_kind := ["stdhttpa.ident1_n3_b"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "stdhttpa.fold_part", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["stdhttpa.ident1_n3_b", "stdhttpa.ident1_n3_b"]
  relation := "stdhttpa.ident1_n3_b"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "no_guard_of_a_read_form", [], none⟩], .selection, some "no_guard_of_a_read_form"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "definition_not_plain", [], none⟩], .selection, some "definition_not_plain"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "branch_shape_without_entry", [], none⟩], .selection, some "branch_shape_without_entry"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "branch_end_unread", [], none⟩], .selection, some "branch_end_unread"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "pre_guard_write_falls_through", [], none⟩], .selection, some "pre_guard_write_falls_through"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "passed_shape_without_entry", [], none⟩], .selection, some "passed_shape_without_entry"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "declared_definition_not_called", [], none⟩], .selection, some "declared_definition_not_called"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "declared_call_count", [], none⟩], .selection, some "declared_call_count"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "declared_call_conditional", [], none⟩], .selection, some "declared_call_conditional"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "declared_call_exception_handled", [], none⟩], .selection, some "declared_call_exception_handled"⟩,
    ⟨11, [⟨.literal, ⟨"word"⟩, "declared_call_finally_exits", [], none⟩], .selection, some "declared_call_finally_exits"⟩,
    ⟨12, [⟨.literal, ⟨"word"⟩, "dispatcher_binding_count", [], none⟩], .selection, some "dispatcher_binding_count"⟩,
    ⟨13, [⟨.literal, ⟨"word"⟩, "dispatcher_decorated", [], none⟩], .selection, some "dispatcher_decorated"⟩,
    ⟨14, [⟨.literal, ⟨"word"⟩, "guard_call_qualifier_not_handler_class", [], none⟩], .selection, some "guard_call_qualifier_not_handler_class"⟩,
    ⟨15, [⟨.literal, ⟨"word"⟩, "own_level_shape_without_entry", [], none⟩], .selection, some "own_level_shape_without_entry"⟩,
    ⟨16, [⟨.literal, ⟨"word"⟩, "branch_test_not_exact", [], none⟩], .selection, some "branch_test_not_exact"⟩,
    ⟨17, [⟨.literal, ⟨"word"⟩, "public_list_not_sent", [], none⟩], .selection, some "public_list_not_sent"⟩,
    ⟨18, [⟨.literal, ⟨"word"⟩, "disproven_witness_not_built", [], none⟩], .selection, some "disproven_witness_not_built"⟩,
    ⟨19, [⟨.literal, ⟨"word"⟩, "command_method_async", [], none⟩], .selection, some "command_method_async"⟩,
    ⟨20, [⟨.literal, ⟨"word"⟩, "command_method_form", [], none⟩], .selection, some "command_method_form"⟩,
    ⟨21, [⟨.literal, ⟨"word"⟩, "framework_route_scope_open", [], none⟩], .selection, some "framework_route_scope_open"⟩,
    ⟨22, [⟨.literal, ⟨"word"⟩, "command_method_body_other", [], none⟩], .selection, some "command_method_body_other"⟩,
    ⟨23, [⟨.literal, ⟨"word"⟩, "request_path_hook_overridden", [], none⟩], .selection, some "request_path_hook_overridden"⟩,
    ⟨24, [⟨.literal, ⟨"word"⟩, "declared_guard_key_absent", [], none⟩], .selection, some "declared_guard_key_absent"⟩,
    ⟨25, [⟨.literal, ⟨"word"⟩, "return_truth_unread", [], none⟩], .selection, some "return_truth_unread"⟩,
    ⟨26, [⟨.literal, ⟨"word"⟩, "carrier_read_not_found", [], none⟩], .selection, some "carrier_read_not_found"⟩,
    ⟨27, [⟨.literal, ⟨"word"⟩, "header_read_default", [], none⟩], .selection, some "header_read_default"⟩,
    ⟨28, [⟨.literal, ⟨"word"⟩, "carrier_receiver_not_handler", [], none⟩], .selection, some "carrier_receiver_not_handler"⟩,
    ⟨29, [⟨.literal, ⟨"word"⟩, "declared_definition_binding_count", [], none⟩], .selection, some "declared_definition_binding_count"⟩,
    ⟨30, [⟨.literal, ⟨"word"⟩, "declared_definition_decorated", [], none⟩], .selection, some "declared_definition_decorated"⟩,
    ⟨31, [⟨.literal, ⟨"word"⟩, "exit_before_carrier_read", [], none⟩], .selection, some "exit_before_carrier_read"⟩,
    ⟨32, [⟨.literal, ⟨"word"⟩, "absent_value_used_before_test", [], none⟩], .selection, some "absent_value_used_before_test"⟩,
    ⟨33, [⟨.literal, ⟨"word"⟩, "absence_test_unread", [], none⟩], .selection, some "absence_test_unread"⟩,
    ⟨34, [⟨.literal, ⟨"word"⟩, "read_without_absent_test", [], none⟩], .selection, some "read_without_absent_test"⟩,
    ⟨35, [⟨.literal, ⟨"word"⟩, "raise_handled_in_guard", [], none⟩], .selection, some "raise_handled_in_guard"⟩,
    ⟨36, [⟨.literal, ⟨"word"⟩, "raise_under_with", [], none⟩], .selection, some "raise_under_with"⟩,
    ⟨37, [⟨.literal, ⟨"word"⟩, "statement_between_read_and_test", [], none⟩], .selection, some "statement_between_read_and_test"⟩,
    ⟨38, [⟨.literal, ⟨"word"⟩, "guard_admits_empty_value", [], none⟩], .selection, some "guard_admits_empty_value"⟩,
    ⟨39, [⟨.literal, ⟨"word"⟩, "guard_shape_without_entry", [], none⟩], .selection, some "guard_shape_without_entry"⟩,
    ⟨40, [⟨.literal, ⟨"word"⟩, "handler_class_not_declared", [], none⟩], .selection, some "handler_class_not_declared"⟩,
    ⟨41, [⟨.literal, ⟨"word"⟩, "server_dispatch_overridden", [], none⟩], .selection, some "server_dispatch_overridden"⟩,
    ⟨42, [⟨.literal, ⟨"word"⟩, "file_outcome_not_accepted", [], none⟩], .selection, some "file_outcome_not_accepted"⟩,
    ⟨43, [⟨.literal, ⟨"word"⟩, "folder_not_a_tried_application", [], none⟩], .selection, some "folder_not_a_tried_application"⟩,
    ⟨44, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨45, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"for"⟩, none, some "IDENT-1"⟩, ⟨⟨"part"⟩, none, some "ident1_n3_b"⟩]⟩
  expects := [⟨"n3.b", [("node", "n3"), ("part", "form")]⟩]
  cap := 64

/-- RULES.json, row 17. -/
def rule17 : EachRule where
  row :=
    { rule_id := "fold.ident-1.ident1_n3_p", profile := "stdlib-http", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 17, input_kind := ["stdhttpa.ident1_n3_p"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "stdhttpa.fold_part", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["stdhttpa.ident1_n3_p", "stdhttpa.ident1_n3_p"]
  relation := "stdhttpa.ident1_n3_p"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "no_guard_of_a_read_form", [], none⟩], .selection, some "no_guard_of_a_read_form"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "definition_not_plain", [], none⟩], .selection, some "definition_not_plain"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "branch_shape_without_entry", [], none⟩], .selection, some "branch_shape_without_entry"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "branch_end_unread", [], none⟩], .selection, some "branch_end_unread"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "pre_guard_write_falls_through", [], none⟩], .selection, some "pre_guard_write_falls_through"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "passed_shape_without_entry", [], none⟩], .selection, some "passed_shape_without_entry"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "declared_definition_not_called", [], none⟩], .selection, some "declared_definition_not_called"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "declared_call_count", [], none⟩], .selection, some "declared_call_count"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "declared_call_conditional", [], none⟩], .selection, some "declared_call_conditional"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "declared_call_exception_handled", [], none⟩], .selection, some "declared_call_exception_handled"⟩,
    ⟨11, [⟨.literal, ⟨"word"⟩, "declared_call_finally_exits", [], none⟩], .selection, some "declared_call_finally_exits"⟩,
    ⟨12, [⟨.literal, ⟨"word"⟩, "dispatcher_binding_count", [], none⟩], .selection, some "dispatcher_binding_count"⟩,
    ⟨13, [⟨.literal, ⟨"word"⟩, "dispatcher_decorated", [], none⟩], .selection, some "dispatcher_decorated"⟩,
    ⟨14, [⟨.literal, ⟨"word"⟩, "guard_call_qualifier_not_handler_class", [], none⟩], .selection, some "guard_call_qualifier_not_handler_class"⟩,
    ⟨15, [⟨.literal, ⟨"word"⟩, "own_level_shape_without_entry", [], none⟩], .selection, some "own_level_shape_without_entry"⟩,
    ⟨16, [⟨.literal, ⟨"word"⟩, "branch_test_not_exact", [], none⟩], .selection, some "branch_test_not_exact"⟩,
    ⟨17, [⟨.literal, ⟨"word"⟩, "public_list_not_sent", [], none⟩], .selection, some "public_list_not_sent"⟩,
    ⟨18, [⟨.literal, ⟨"word"⟩, "disproven_witness_not_built", [], none⟩], .selection, some "disproven_witness_not_built"⟩,
    ⟨19, [⟨.literal, ⟨"word"⟩, "command_method_async", [], none⟩], .selection, some "command_method_async"⟩,
    ⟨20, [⟨.literal, ⟨"word"⟩, "command_method_form", [], none⟩], .selection, some "command_method_form"⟩,
    ⟨21, [⟨.literal, ⟨"word"⟩, "framework_route_scope_open", [], none⟩], .selection, some "framework_route_scope_open"⟩,
    ⟨22, [⟨.literal, ⟨"word"⟩, "command_method_body_other", [], none⟩], .selection, some "command_method_body_other"⟩,
    ⟨23, [⟨.literal, ⟨"word"⟩, "request_path_hook_overridden", [], none⟩], .selection, some "request_path_hook_overridden"⟩,
    ⟨24, [⟨.literal, ⟨"word"⟩, "declared_guard_key_absent", [], none⟩], .selection, some "declared_guard_key_absent"⟩,
    ⟨25, [⟨.literal, ⟨"word"⟩, "return_truth_unread", [], none⟩], .selection, some "return_truth_unread"⟩,
    ⟨26, [⟨.literal, ⟨"word"⟩, "carrier_read_not_found", [], none⟩], .selection, some "carrier_read_not_found"⟩,
    ⟨27, [⟨.literal, ⟨"word"⟩, "header_read_default", [], none⟩], .selection, some "header_read_default"⟩,
    ⟨28, [⟨.literal, ⟨"word"⟩, "carrier_receiver_not_handler", [], none⟩], .selection, some "carrier_receiver_not_handler"⟩,
    ⟨29, [⟨.literal, ⟨"word"⟩, "declared_definition_binding_count", [], none⟩], .selection, some "declared_definition_binding_count"⟩,
    ⟨30, [⟨.literal, ⟨"word"⟩, "declared_definition_decorated", [], none⟩], .selection, some "declared_definition_decorated"⟩,
    ⟨31, [⟨.literal, ⟨"word"⟩, "exit_before_carrier_read", [], none⟩], .selection, some "exit_before_carrier_read"⟩,
    ⟨32, [⟨.literal, ⟨"word"⟩, "absent_value_used_before_test", [], none⟩], .selection, some "absent_value_used_before_test"⟩,
    ⟨33, [⟨.literal, ⟨"word"⟩, "absence_test_unread", [], none⟩], .selection, some "absence_test_unread"⟩,
    ⟨34, [⟨.literal, ⟨"word"⟩, "read_without_absent_test", [], none⟩], .selection, some "read_without_absent_test"⟩,
    ⟨35, [⟨.literal, ⟨"word"⟩, "raise_handled_in_guard", [], none⟩], .selection, some "raise_handled_in_guard"⟩,
    ⟨36, [⟨.literal, ⟨"word"⟩, "raise_under_with", [], none⟩], .selection, some "raise_under_with"⟩,
    ⟨37, [⟨.literal, ⟨"word"⟩, "statement_between_read_and_test", [], none⟩], .selection, some "statement_between_read_and_test"⟩,
    ⟨38, [⟨.literal, ⟨"word"⟩, "guard_admits_empty_value", [], none⟩], .selection, some "guard_admits_empty_value"⟩,
    ⟨39, [⟨.literal, ⟨"word"⟩, "guard_shape_without_entry", [], none⟩], .selection, some "guard_shape_without_entry"⟩,
    ⟨40, [⟨.literal, ⟨"word"⟩, "handler_class_not_declared", [], none⟩], .selection, some "handler_class_not_declared"⟩,
    ⟨41, [⟨.literal, ⟨"word"⟩, "server_dispatch_overridden", [], none⟩], .selection, some "server_dispatch_overridden"⟩,
    ⟨42, [⟨.literal, ⟨"word"⟩, "file_outcome_not_accepted", [], none⟩], .selection, some "file_outcome_not_accepted"⟩,
    ⟨43, [⟨.literal, ⟨"word"⟩, "folder_not_a_tried_application", [], none⟩], .selection, some "folder_not_a_tried_application"⟩,
    ⟨44, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨45, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"for"⟩, none, some "IDENT-1"⟩, ⟨⟨"part"⟩, none, some "ident1_n3_p"⟩]⟩
  expects := [⟨"n3.p", [("node", "n3"), ("part", "pairs")]⟩]
  cap := 64

/-- RULES.json, row 18. -/
def rule18 : EachRule where
  row :=
    { rule_id := "fold.ident-1.ident1_n1_m", profile := "stdlib-http", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 18, input_kind := ["stdhttpa.ident1_n1_m"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "stdhttpa.fold_part", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["stdhttpa.ident1_n1_m", "stdhttpa.ident1_n1_m"]
  relation := "stdhttpa.ident1_n1_m"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "no_guard_of_a_read_form", [], none⟩], .selection, some "no_guard_of_a_read_form"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "definition_not_plain", [], none⟩], .selection, some "definition_not_plain"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "branch_shape_without_entry", [], none⟩], .selection, some "branch_shape_without_entry"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "branch_end_unread", [], none⟩], .selection, some "branch_end_unread"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "pre_guard_write_falls_through", [], none⟩], .selection, some "pre_guard_write_falls_through"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "passed_shape_without_entry", [], none⟩], .selection, some "passed_shape_without_entry"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "declared_definition_not_called", [], none⟩], .selection, some "declared_definition_not_called"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "declared_call_count", [], none⟩], .selection, some "declared_call_count"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "declared_call_conditional", [], none⟩], .selection, some "declared_call_conditional"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "declared_call_exception_handled", [], none⟩], .selection, some "declared_call_exception_handled"⟩,
    ⟨11, [⟨.literal, ⟨"word"⟩, "declared_call_finally_exits", [], none⟩], .selection, some "declared_call_finally_exits"⟩,
    ⟨12, [⟨.literal, ⟨"word"⟩, "dispatcher_binding_count", [], none⟩], .selection, some "dispatcher_binding_count"⟩,
    ⟨13, [⟨.literal, ⟨"word"⟩, "dispatcher_decorated", [], none⟩], .selection, some "dispatcher_decorated"⟩,
    ⟨14, [⟨.literal, ⟨"word"⟩, "guard_call_qualifier_not_handler_class", [], none⟩], .selection, some "guard_call_qualifier_not_handler_class"⟩,
    ⟨15, [⟨.literal, ⟨"word"⟩, "own_level_shape_without_entry", [], none⟩], .selection, some "own_level_shape_without_entry"⟩,
    ⟨16, [⟨.literal, ⟨"word"⟩, "branch_test_not_exact", [], none⟩], .selection, some "branch_test_not_exact"⟩,
    ⟨17, [⟨.literal, ⟨"word"⟩, "public_list_not_sent", [], none⟩], .selection, some "public_list_not_sent"⟩,
    ⟨18, [⟨.literal, ⟨"word"⟩, "disproven_witness_not_built", [], none⟩], .selection, some "disproven_witness_not_built"⟩,
    ⟨19, [⟨.literal, ⟨"word"⟩, "command_method_async", [], none⟩], .selection, some "command_method_async"⟩,
    ⟨20, [⟨.literal, ⟨"word"⟩, "command_method_form", [], none⟩], .selection, some "command_method_form"⟩,
    ⟨21, [⟨.literal, ⟨"word"⟩, "framework_route_scope_open", [], none⟩], .selection, some "framework_route_scope_open"⟩,
    ⟨22, [⟨.literal, ⟨"word"⟩, "command_method_body_other", [], none⟩], .selection, some "command_method_body_other"⟩,
    ⟨23, [⟨.literal, ⟨"word"⟩, "request_path_hook_overridden", [], none⟩], .selection, some "request_path_hook_overridden"⟩,
    ⟨24, [⟨.literal, ⟨"word"⟩, "declared_guard_key_absent", [], none⟩], .selection, some "declared_guard_key_absent"⟩,
    ⟨25, [⟨.literal, ⟨"word"⟩, "return_truth_unread", [], none⟩], .selection, some "return_truth_unread"⟩,
    ⟨26, [⟨.literal, ⟨"word"⟩, "carrier_read_not_found", [], none⟩], .selection, some "carrier_read_not_found"⟩,
    ⟨27, [⟨.literal, ⟨"word"⟩, "header_read_default", [], none⟩], .selection, some "header_read_default"⟩,
    ⟨28, [⟨.literal, ⟨"word"⟩, "carrier_receiver_not_handler", [], none⟩], .selection, some "carrier_receiver_not_handler"⟩,
    ⟨29, [⟨.literal, ⟨"word"⟩, "declared_definition_binding_count", [], none⟩], .selection, some "declared_definition_binding_count"⟩,
    ⟨30, [⟨.literal, ⟨"word"⟩, "declared_definition_decorated", [], none⟩], .selection, some "declared_definition_decorated"⟩,
    ⟨31, [⟨.literal, ⟨"word"⟩, "exit_before_carrier_read", [], none⟩], .selection, some "exit_before_carrier_read"⟩,
    ⟨32, [⟨.literal, ⟨"word"⟩, "absent_value_used_before_test", [], none⟩], .selection, some "absent_value_used_before_test"⟩,
    ⟨33, [⟨.literal, ⟨"word"⟩, "absence_test_unread", [], none⟩], .selection, some "absence_test_unread"⟩,
    ⟨34, [⟨.literal, ⟨"word"⟩, "read_without_absent_test", [], none⟩], .selection, some "read_without_absent_test"⟩,
    ⟨35, [⟨.literal, ⟨"word"⟩, "raise_handled_in_guard", [], none⟩], .selection, some "raise_handled_in_guard"⟩,
    ⟨36, [⟨.literal, ⟨"word"⟩, "raise_under_with", [], none⟩], .selection, some "raise_under_with"⟩,
    ⟨37, [⟨.literal, ⟨"word"⟩, "statement_between_read_and_test", [], none⟩], .selection, some "statement_between_read_and_test"⟩,
    ⟨38, [⟨.literal, ⟨"word"⟩, "guard_admits_empty_value", [], none⟩], .selection, some "guard_admits_empty_value"⟩,
    ⟨39, [⟨.literal, ⟨"word"⟩, "guard_shape_without_entry", [], none⟩], .selection, some "guard_shape_without_entry"⟩,
    ⟨40, [⟨.literal, ⟨"word"⟩, "handler_class_not_declared", [], none⟩], .selection, some "handler_class_not_declared"⟩,
    ⟨41, [⟨.literal, ⟨"word"⟩, "server_dispatch_overridden", [], none⟩], .selection, some "server_dispatch_overridden"⟩,
    ⟨42, [⟨.literal, ⟨"word"⟩, "file_outcome_not_accepted", [], none⟩], .selection, some "file_outcome_not_accepted"⟩,
    ⟨43, [⟨.literal, ⟨"word"⟩, "folder_not_a_tried_application", [], none⟩], .selection, some "folder_not_a_tried_application"⟩,
    ⟨44, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨45, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"for"⟩, none, some "IDENT-1"⟩, ⟨⟨"part"⟩, none, some "ident1_n1_m"⟩]⟩
  expects := [⟨"n1.m", [("node", "n1"), ("part", "methods")]⟩]
  cap := 64

/-- RULES.json, row 19. -/
def rule19 : EachRule where
  row :=
    { rule_id := "fold.ident-1.ident1_n1_h", profile := "stdlib-http", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 19, input_kind := ["stdhttpa.ident1_n1_h"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "stdhttpa.fold_part", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["stdhttpa.ident1_n1_h", "stdhttpa.ident1_n1_h"]
  relation := "stdhttpa.ident1_n1_h"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "no_guard_of_a_read_form", [], none⟩], .selection, some "no_guard_of_a_read_form"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "definition_not_plain", [], none⟩], .selection, some "definition_not_plain"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "branch_shape_without_entry", [], none⟩], .selection, some "branch_shape_without_entry"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "branch_end_unread", [], none⟩], .selection, some "branch_end_unread"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "pre_guard_write_falls_through", [], none⟩], .selection, some "pre_guard_write_falls_through"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "passed_shape_without_entry", [], none⟩], .selection, some "passed_shape_without_entry"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "declared_definition_not_called", [], none⟩], .selection, some "declared_definition_not_called"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "declared_call_count", [], none⟩], .selection, some "declared_call_count"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "declared_call_conditional", [], none⟩], .selection, some "declared_call_conditional"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "declared_call_exception_handled", [], none⟩], .selection, some "declared_call_exception_handled"⟩,
    ⟨11, [⟨.literal, ⟨"word"⟩, "declared_call_finally_exits", [], none⟩], .selection, some "declared_call_finally_exits"⟩,
    ⟨12, [⟨.literal, ⟨"word"⟩, "dispatcher_binding_count", [], none⟩], .selection, some "dispatcher_binding_count"⟩,
    ⟨13, [⟨.literal, ⟨"word"⟩, "dispatcher_decorated", [], none⟩], .selection, some "dispatcher_decorated"⟩,
    ⟨14, [⟨.literal, ⟨"word"⟩, "guard_call_qualifier_not_handler_class", [], none⟩], .selection, some "guard_call_qualifier_not_handler_class"⟩,
    ⟨15, [⟨.literal, ⟨"word"⟩, "own_level_shape_without_entry", [], none⟩], .selection, some "own_level_shape_without_entry"⟩,
    ⟨16, [⟨.literal, ⟨"word"⟩, "branch_test_not_exact", [], none⟩], .selection, some "branch_test_not_exact"⟩,
    ⟨17, [⟨.literal, ⟨"word"⟩, "public_list_not_sent", [], none⟩], .selection, some "public_list_not_sent"⟩,
    ⟨18, [⟨.literal, ⟨"word"⟩, "disproven_witness_not_built", [], none⟩], .selection, some "disproven_witness_not_built"⟩,
    ⟨19, [⟨.literal, ⟨"word"⟩, "command_method_async", [], none⟩], .selection, some "command_method_async"⟩,
    ⟨20, [⟨.literal, ⟨"word"⟩, "command_method_form", [], none⟩], .selection, some "command_method_form"⟩,
    ⟨21, [⟨.literal, ⟨"word"⟩, "framework_route_scope_open", [], none⟩], .selection, some "framework_route_scope_open"⟩,
    ⟨22, [⟨.literal, ⟨"word"⟩, "command_method_body_other", [], none⟩], .selection, some "command_method_body_other"⟩,
    ⟨23, [⟨.literal, ⟨"word"⟩, "request_path_hook_overridden", [], none⟩], .selection, some "request_path_hook_overridden"⟩,
    ⟨24, [⟨.literal, ⟨"word"⟩, "declared_guard_key_absent", [], none⟩], .selection, some "declared_guard_key_absent"⟩,
    ⟨25, [⟨.literal, ⟨"word"⟩, "return_truth_unread", [], none⟩], .selection, some "return_truth_unread"⟩,
    ⟨26, [⟨.literal, ⟨"word"⟩, "carrier_read_not_found", [], none⟩], .selection, some "carrier_read_not_found"⟩,
    ⟨27, [⟨.literal, ⟨"word"⟩, "header_read_default", [], none⟩], .selection, some "header_read_default"⟩,
    ⟨28, [⟨.literal, ⟨"word"⟩, "carrier_receiver_not_handler", [], none⟩], .selection, some "carrier_receiver_not_handler"⟩,
    ⟨29, [⟨.literal, ⟨"word"⟩, "declared_definition_binding_count", [], none⟩], .selection, some "declared_definition_binding_count"⟩,
    ⟨30, [⟨.literal, ⟨"word"⟩, "declared_definition_decorated", [], none⟩], .selection, some "declared_definition_decorated"⟩,
    ⟨31, [⟨.literal, ⟨"word"⟩, "exit_before_carrier_read", [], none⟩], .selection, some "exit_before_carrier_read"⟩,
    ⟨32, [⟨.literal, ⟨"word"⟩, "absent_value_used_before_test", [], none⟩], .selection, some "absent_value_used_before_test"⟩,
    ⟨33, [⟨.literal, ⟨"word"⟩, "absence_test_unread", [], none⟩], .selection, some "absence_test_unread"⟩,
    ⟨34, [⟨.literal, ⟨"word"⟩, "read_without_absent_test", [], none⟩], .selection, some "read_without_absent_test"⟩,
    ⟨35, [⟨.literal, ⟨"word"⟩, "raise_handled_in_guard", [], none⟩], .selection, some "raise_handled_in_guard"⟩,
    ⟨36, [⟨.literal, ⟨"word"⟩, "raise_under_with", [], none⟩], .selection, some "raise_under_with"⟩,
    ⟨37, [⟨.literal, ⟨"word"⟩, "statement_between_read_and_test", [], none⟩], .selection, some "statement_between_read_and_test"⟩,
    ⟨38, [⟨.literal, ⟨"word"⟩, "guard_admits_empty_value", [], none⟩], .selection, some "guard_admits_empty_value"⟩,
    ⟨39, [⟨.literal, ⟨"word"⟩, "guard_shape_without_entry", [], none⟩], .selection, some "guard_shape_without_entry"⟩,
    ⟨40, [⟨.literal, ⟨"word"⟩, "handler_class_not_declared", [], none⟩], .selection, some "handler_class_not_declared"⟩,
    ⟨41, [⟨.literal, ⟨"word"⟩, "server_dispatch_overridden", [], none⟩], .selection, some "server_dispatch_overridden"⟩,
    ⟨42, [⟨.literal, ⟨"word"⟩, "file_outcome_not_accepted", [], none⟩], .selection, some "file_outcome_not_accepted"⟩,
    ⟨43, [⟨.literal, ⟨"word"⟩, "folder_not_a_tried_application", [], none⟩], .selection, some "folder_not_a_tried_application"⟩,
    ⟨44, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨45, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"for"⟩, none, some "IDENT-1"⟩, ⟨⟨"part"⟩, none, some "ident1_n1_h"⟩]⟩
  expects := [⟨"n1.h", [("node", "n1"), ("part", "hooks")]⟩]
  cap := 64

/-- RULES.json, row 20. -/
def rule20 : EachRule where
  row :=
    { rule_id := "fold.ident-1.ident1_n4", profile := "stdlib-http", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 20, input_kind := ["stdhttpa.ident1_n4"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "stdhttpa.fold_part", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["stdhttpa.ident1_n4", "stdhttpa.ident1_n4"]
  relation := "stdhttpa.ident1_n4"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "no_guard_of_a_read_form", [], none⟩], .selection, some "no_guard_of_a_read_form"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "definition_not_plain", [], none⟩], .selection, some "definition_not_plain"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "branch_shape_without_entry", [], none⟩], .selection, some "branch_shape_without_entry"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "branch_end_unread", [], none⟩], .selection, some "branch_end_unread"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "pre_guard_write_falls_through", [], none⟩], .selection, some "pre_guard_write_falls_through"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "passed_shape_without_entry", [], none⟩], .selection, some "passed_shape_without_entry"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "declared_definition_not_called", [], none⟩], .selection, some "declared_definition_not_called"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "declared_call_count", [], none⟩], .selection, some "declared_call_count"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "declared_call_conditional", [], none⟩], .selection, some "declared_call_conditional"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "declared_call_exception_handled", [], none⟩], .selection, some "declared_call_exception_handled"⟩,
    ⟨11, [⟨.literal, ⟨"word"⟩, "declared_call_finally_exits", [], none⟩], .selection, some "declared_call_finally_exits"⟩,
    ⟨12, [⟨.literal, ⟨"word"⟩, "dispatcher_binding_count", [], none⟩], .selection, some "dispatcher_binding_count"⟩,
    ⟨13, [⟨.literal, ⟨"word"⟩, "dispatcher_decorated", [], none⟩], .selection, some "dispatcher_decorated"⟩,
    ⟨14, [⟨.literal, ⟨"word"⟩, "guard_call_qualifier_not_handler_class", [], none⟩], .selection, some "guard_call_qualifier_not_handler_class"⟩,
    ⟨15, [⟨.literal, ⟨"word"⟩, "own_level_shape_without_entry", [], none⟩], .selection, some "own_level_shape_without_entry"⟩,
    ⟨16, [⟨.literal, ⟨"word"⟩, "branch_test_not_exact", [], none⟩], .selection, some "branch_test_not_exact"⟩,
    ⟨17, [⟨.literal, ⟨"word"⟩, "public_list_not_sent", [], none⟩], .selection, some "public_list_not_sent"⟩,
    ⟨18, [⟨.literal, ⟨"word"⟩, "disproven_witness_not_built", [], none⟩], .selection, some "disproven_witness_not_built"⟩,
    ⟨19, [⟨.literal, ⟨"word"⟩, "command_method_async", [], none⟩], .selection, some "command_method_async"⟩,
    ⟨20, [⟨.literal, ⟨"word"⟩, "command_method_form", [], none⟩], .selection, some "command_method_form"⟩,
    ⟨21, [⟨.literal, ⟨"word"⟩, "framework_route_scope_open", [], none⟩], .selection, some "framework_route_scope_open"⟩,
    ⟨22, [⟨.literal, ⟨"word"⟩, "command_method_body_other", [], none⟩], .selection, some "command_method_body_other"⟩,
    ⟨23, [⟨.literal, ⟨"word"⟩, "request_path_hook_overridden", [], none⟩], .selection, some "request_path_hook_overridden"⟩,
    ⟨24, [⟨.literal, ⟨"word"⟩, "declared_guard_key_absent", [], none⟩], .selection, some "declared_guard_key_absent"⟩,
    ⟨25, [⟨.literal, ⟨"word"⟩, "return_truth_unread", [], none⟩], .selection, some "return_truth_unread"⟩,
    ⟨26, [⟨.literal, ⟨"word"⟩, "carrier_read_not_found", [], none⟩], .selection, some "carrier_read_not_found"⟩,
    ⟨27, [⟨.literal, ⟨"word"⟩, "header_read_default", [], none⟩], .selection, some "header_read_default"⟩,
    ⟨28, [⟨.literal, ⟨"word"⟩, "carrier_receiver_not_handler", [], none⟩], .selection, some "carrier_receiver_not_handler"⟩,
    ⟨29, [⟨.literal, ⟨"word"⟩, "declared_definition_binding_count", [], none⟩], .selection, some "declared_definition_binding_count"⟩,
    ⟨30, [⟨.literal, ⟨"word"⟩, "declared_definition_decorated", [], none⟩], .selection, some "declared_definition_decorated"⟩,
    ⟨31, [⟨.literal, ⟨"word"⟩, "exit_before_carrier_read", [], none⟩], .selection, some "exit_before_carrier_read"⟩,
    ⟨32, [⟨.literal, ⟨"word"⟩, "absent_value_used_before_test", [], none⟩], .selection, some "absent_value_used_before_test"⟩,
    ⟨33, [⟨.literal, ⟨"word"⟩, "absence_test_unread", [], none⟩], .selection, some "absence_test_unread"⟩,
    ⟨34, [⟨.literal, ⟨"word"⟩, "read_without_absent_test", [], none⟩], .selection, some "read_without_absent_test"⟩,
    ⟨35, [⟨.literal, ⟨"word"⟩, "raise_handled_in_guard", [], none⟩], .selection, some "raise_handled_in_guard"⟩,
    ⟨36, [⟨.literal, ⟨"word"⟩, "raise_under_with", [], none⟩], .selection, some "raise_under_with"⟩,
    ⟨37, [⟨.literal, ⟨"word"⟩, "statement_between_read_and_test", [], none⟩], .selection, some "statement_between_read_and_test"⟩,
    ⟨38, [⟨.literal, ⟨"word"⟩, "guard_admits_empty_value", [], none⟩], .selection, some "guard_admits_empty_value"⟩,
    ⟨39, [⟨.literal, ⟨"word"⟩, "guard_shape_without_entry", [], none⟩], .selection, some "guard_shape_without_entry"⟩,
    ⟨40, [⟨.literal, ⟨"word"⟩, "handler_class_not_declared", [], none⟩], .selection, some "handler_class_not_declared"⟩,
    ⟨41, [⟨.literal, ⟨"word"⟩, "server_dispatch_overridden", [], none⟩], .selection, some "server_dispatch_overridden"⟩,
    ⟨42, [⟨.literal, ⟨"word"⟩, "file_outcome_not_accepted", [], none⟩], .selection, some "file_outcome_not_accepted"⟩,
    ⟨43, [⟨.literal, ⟨"word"⟩, "folder_not_a_tried_application", [], none⟩], .selection, some "folder_not_a_tried_application"⟩,
    ⟨44, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨45, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"for"⟩, none, some "IDENT-1"⟩, ⟨⟨"part"⟩, none, some "ident1_n4"⟩]⟩
  expects := [⟨"n4", [("node", "n4")]⟩]
  cap := 64

/-- RULES.json, row 21. -/
def rule21 : EachRule where
  row :=
    { rule_id := "fold.ident-1.ident1_n0_f", profile := "stdlib-http", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 21, input_kind := ["stdhttpa.ident1_n0_f"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "stdhttpa.fold_part", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["stdhttpa.ident1_n0_f", "stdhttpa.ident1_n0_f"]
  relation := "stdhttpa.ident1_n0_f"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "no_guard_of_a_read_form", [], none⟩], .selection, some "no_guard_of_a_read_form"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "definition_not_plain", [], none⟩], .selection, some "definition_not_plain"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "branch_shape_without_entry", [], none⟩], .selection, some "branch_shape_without_entry"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "branch_end_unread", [], none⟩], .selection, some "branch_end_unread"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "pre_guard_write_falls_through", [], none⟩], .selection, some "pre_guard_write_falls_through"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "passed_shape_without_entry", [], none⟩], .selection, some "passed_shape_without_entry"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "declared_definition_not_called", [], none⟩], .selection, some "declared_definition_not_called"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "declared_call_count", [], none⟩], .selection, some "declared_call_count"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "declared_call_conditional", [], none⟩], .selection, some "declared_call_conditional"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "declared_call_exception_handled", [], none⟩], .selection, some "declared_call_exception_handled"⟩,
    ⟨11, [⟨.literal, ⟨"word"⟩, "declared_call_finally_exits", [], none⟩], .selection, some "declared_call_finally_exits"⟩,
    ⟨12, [⟨.literal, ⟨"word"⟩, "dispatcher_binding_count", [], none⟩], .selection, some "dispatcher_binding_count"⟩,
    ⟨13, [⟨.literal, ⟨"word"⟩, "dispatcher_decorated", [], none⟩], .selection, some "dispatcher_decorated"⟩,
    ⟨14, [⟨.literal, ⟨"word"⟩, "guard_call_qualifier_not_handler_class", [], none⟩], .selection, some "guard_call_qualifier_not_handler_class"⟩,
    ⟨15, [⟨.literal, ⟨"word"⟩, "own_level_shape_without_entry", [], none⟩], .selection, some "own_level_shape_without_entry"⟩,
    ⟨16, [⟨.literal, ⟨"word"⟩, "branch_test_not_exact", [], none⟩], .selection, some "branch_test_not_exact"⟩,
    ⟨17, [⟨.literal, ⟨"word"⟩, "public_list_not_sent", [], none⟩], .selection, some "public_list_not_sent"⟩,
    ⟨18, [⟨.literal, ⟨"word"⟩, "disproven_witness_not_built", [], none⟩], .selection, some "disproven_witness_not_built"⟩,
    ⟨19, [⟨.literal, ⟨"word"⟩, "command_method_async", [], none⟩], .selection, some "command_method_async"⟩,
    ⟨20, [⟨.literal, ⟨"word"⟩, "command_method_form", [], none⟩], .selection, some "command_method_form"⟩,
    ⟨21, [⟨.literal, ⟨"word"⟩, "framework_route_scope_open", [], none⟩], .selection, some "framework_route_scope_open"⟩,
    ⟨22, [⟨.literal, ⟨"word"⟩, "command_method_body_other", [], none⟩], .selection, some "command_method_body_other"⟩,
    ⟨23, [⟨.literal, ⟨"word"⟩, "request_path_hook_overridden", [], none⟩], .selection, some "request_path_hook_overridden"⟩,
    ⟨24, [⟨.literal, ⟨"word"⟩, "declared_guard_key_absent", [], none⟩], .selection, some "declared_guard_key_absent"⟩,
    ⟨25, [⟨.literal, ⟨"word"⟩, "return_truth_unread", [], none⟩], .selection, some "return_truth_unread"⟩,
    ⟨26, [⟨.literal, ⟨"word"⟩, "carrier_read_not_found", [], none⟩], .selection, some "carrier_read_not_found"⟩,
    ⟨27, [⟨.literal, ⟨"word"⟩, "header_read_default", [], none⟩], .selection, some "header_read_default"⟩,
    ⟨28, [⟨.literal, ⟨"word"⟩, "carrier_receiver_not_handler", [], none⟩], .selection, some "carrier_receiver_not_handler"⟩,
    ⟨29, [⟨.literal, ⟨"word"⟩, "declared_definition_binding_count", [], none⟩], .selection, some "declared_definition_binding_count"⟩,
    ⟨30, [⟨.literal, ⟨"word"⟩, "declared_definition_decorated", [], none⟩], .selection, some "declared_definition_decorated"⟩,
    ⟨31, [⟨.literal, ⟨"word"⟩, "exit_before_carrier_read", [], none⟩], .selection, some "exit_before_carrier_read"⟩,
    ⟨32, [⟨.literal, ⟨"word"⟩, "absent_value_used_before_test", [], none⟩], .selection, some "absent_value_used_before_test"⟩,
    ⟨33, [⟨.literal, ⟨"word"⟩, "absence_test_unread", [], none⟩], .selection, some "absence_test_unread"⟩,
    ⟨34, [⟨.literal, ⟨"word"⟩, "read_without_absent_test", [], none⟩], .selection, some "read_without_absent_test"⟩,
    ⟨35, [⟨.literal, ⟨"word"⟩, "raise_handled_in_guard", [], none⟩], .selection, some "raise_handled_in_guard"⟩,
    ⟨36, [⟨.literal, ⟨"word"⟩, "raise_under_with", [], none⟩], .selection, some "raise_under_with"⟩,
    ⟨37, [⟨.literal, ⟨"word"⟩, "statement_between_read_and_test", [], none⟩], .selection, some "statement_between_read_and_test"⟩,
    ⟨38, [⟨.literal, ⟨"word"⟩, "guard_admits_empty_value", [], none⟩], .selection, some "guard_admits_empty_value"⟩,
    ⟨39, [⟨.literal, ⟨"word"⟩, "guard_shape_without_entry", [], none⟩], .selection, some "guard_shape_without_entry"⟩,
    ⟨40, [⟨.literal, ⟨"word"⟩, "handler_class_not_declared", [], none⟩], .selection, some "handler_class_not_declared"⟩,
    ⟨41, [⟨.literal, ⟨"word"⟩, "server_dispatch_overridden", [], none⟩], .selection, some "server_dispatch_overridden"⟩,
    ⟨42, [⟨.literal, ⟨"word"⟩, "file_outcome_not_accepted", [], none⟩], .selection, some "file_outcome_not_accepted"⟩,
    ⟨43, [⟨.literal, ⟨"word"⟩, "folder_not_a_tried_application", [], none⟩], .selection, some "folder_not_a_tried_application"⟩,
    ⟨44, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨45, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"for"⟩, none, some "IDENT-1"⟩, ⟨⟨"part"⟩, none, some "ident1_n0_f"⟩]⟩
  expects := [⟨"n0.f", [("node", "n0"), ("part", "constructions")]⟩]
  cap := 64

/-- RULES.json, row 22. -/
def rule22 : EachRule where
  row :=
    { rule_id := "fold.ident-1.ident1_n0_s", profile := "stdlib-http", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 22, input_kind := ["stdhttpa.ident1_n0_s"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "stdhttpa.fold_part", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["stdhttpa.ident1_n0_s", "stdhttpa.ident1_n0_s"]
  relation := "stdhttpa.ident1_n0_s"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "no_guard_of_a_read_form", [], none⟩], .selection, some "no_guard_of_a_read_form"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "definition_not_plain", [], none⟩], .selection, some "definition_not_plain"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "branch_shape_without_entry", [], none⟩], .selection, some "branch_shape_without_entry"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "branch_end_unread", [], none⟩], .selection, some "branch_end_unread"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "pre_guard_write_falls_through", [], none⟩], .selection, some "pre_guard_write_falls_through"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "passed_shape_without_entry", [], none⟩], .selection, some "passed_shape_without_entry"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "declared_definition_not_called", [], none⟩], .selection, some "declared_definition_not_called"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "declared_call_count", [], none⟩], .selection, some "declared_call_count"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "declared_call_conditional", [], none⟩], .selection, some "declared_call_conditional"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "declared_call_exception_handled", [], none⟩], .selection, some "declared_call_exception_handled"⟩,
    ⟨11, [⟨.literal, ⟨"word"⟩, "declared_call_finally_exits", [], none⟩], .selection, some "declared_call_finally_exits"⟩,
    ⟨12, [⟨.literal, ⟨"word"⟩, "dispatcher_binding_count", [], none⟩], .selection, some "dispatcher_binding_count"⟩,
    ⟨13, [⟨.literal, ⟨"word"⟩, "dispatcher_decorated", [], none⟩], .selection, some "dispatcher_decorated"⟩,
    ⟨14, [⟨.literal, ⟨"word"⟩, "guard_call_qualifier_not_handler_class", [], none⟩], .selection, some "guard_call_qualifier_not_handler_class"⟩,
    ⟨15, [⟨.literal, ⟨"word"⟩, "own_level_shape_without_entry", [], none⟩], .selection, some "own_level_shape_without_entry"⟩,
    ⟨16, [⟨.literal, ⟨"word"⟩, "branch_test_not_exact", [], none⟩], .selection, some "branch_test_not_exact"⟩,
    ⟨17, [⟨.literal, ⟨"word"⟩, "public_list_not_sent", [], none⟩], .selection, some "public_list_not_sent"⟩,
    ⟨18, [⟨.literal, ⟨"word"⟩, "disproven_witness_not_built", [], none⟩], .selection, some "disproven_witness_not_built"⟩,
    ⟨19, [⟨.literal, ⟨"word"⟩, "command_method_async", [], none⟩], .selection, some "command_method_async"⟩,
    ⟨20, [⟨.literal, ⟨"word"⟩, "command_method_form", [], none⟩], .selection, some "command_method_form"⟩,
    ⟨21, [⟨.literal, ⟨"word"⟩, "framework_route_scope_open", [], none⟩], .selection, some "framework_route_scope_open"⟩,
    ⟨22, [⟨.literal, ⟨"word"⟩, "command_method_body_other", [], none⟩], .selection, some "command_method_body_other"⟩,
    ⟨23, [⟨.literal, ⟨"word"⟩, "request_path_hook_overridden", [], none⟩], .selection, some "request_path_hook_overridden"⟩,
    ⟨24, [⟨.literal, ⟨"word"⟩, "declared_guard_key_absent", [], none⟩], .selection, some "declared_guard_key_absent"⟩,
    ⟨25, [⟨.literal, ⟨"word"⟩, "return_truth_unread", [], none⟩], .selection, some "return_truth_unread"⟩,
    ⟨26, [⟨.literal, ⟨"word"⟩, "carrier_read_not_found", [], none⟩], .selection, some "carrier_read_not_found"⟩,
    ⟨27, [⟨.literal, ⟨"word"⟩, "header_read_default", [], none⟩], .selection, some "header_read_default"⟩,
    ⟨28, [⟨.literal, ⟨"word"⟩, "carrier_receiver_not_handler", [], none⟩], .selection, some "carrier_receiver_not_handler"⟩,
    ⟨29, [⟨.literal, ⟨"word"⟩, "declared_definition_binding_count", [], none⟩], .selection, some "declared_definition_binding_count"⟩,
    ⟨30, [⟨.literal, ⟨"word"⟩, "declared_definition_decorated", [], none⟩], .selection, some "declared_definition_decorated"⟩,
    ⟨31, [⟨.literal, ⟨"word"⟩, "exit_before_carrier_read", [], none⟩], .selection, some "exit_before_carrier_read"⟩,
    ⟨32, [⟨.literal, ⟨"word"⟩, "absent_value_used_before_test", [], none⟩], .selection, some "absent_value_used_before_test"⟩,
    ⟨33, [⟨.literal, ⟨"word"⟩, "absence_test_unread", [], none⟩], .selection, some "absence_test_unread"⟩,
    ⟨34, [⟨.literal, ⟨"word"⟩, "read_without_absent_test", [], none⟩], .selection, some "read_without_absent_test"⟩,
    ⟨35, [⟨.literal, ⟨"word"⟩, "raise_handled_in_guard", [], none⟩], .selection, some "raise_handled_in_guard"⟩,
    ⟨36, [⟨.literal, ⟨"word"⟩, "raise_under_with", [], none⟩], .selection, some "raise_under_with"⟩,
    ⟨37, [⟨.literal, ⟨"word"⟩, "statement_between_read_and_test", [], none⟩], .selection, some "statement_between_read_and_test"⟩,
    ⟨38, [⟨.literal, ⟨"word"⟩, "guard_admits_empty_value", [], none⟩], .selection, some "guard_admits_empty_value"⟩,
    ⟨39, [⟨.literal, ⟨"word"⟩, "guard_shape_without_entry", [], none⟩], .selection, some "guard_shape_without_entry"⟩,
    ⟨40, [⟨.literal, ⟨"word"⟩, "handler_class_not_declared", [], none⟩], .selection, some "handler_class_not_declared"⟩,
    ⟨41, [⟨.literal, ⟨"word"⟩, "server_dispatch_overridden", [], none⟩], .selection, some "server_dispatch_overridden"⟩,
    ⟨42, [⟨.literal, ⟨"word"⟩, "file_outcome_not_accepted", [], none⟩], .selection, some "file_outcome_not_accepted"⟩,
    ⟨43, [⟨.literal, ⟨"word"⟩, "folder_not_a_tried_application", [], none⟩], .selection, some "folder_not_a_tried_application"⟩,
    ⟨44, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨45, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"for"⟩, none, some "IDENT-1"⟩, ⟨⟨"part"⟩, none, some "ident1_n0_s"⟩]⟩
  expects := [⟨"n0.s", [("node", "n0"), ("part", "servers")]⟩]
  cap := 64

/-- RULES.json, row 23. -/
def rule23 : EachRule where
  row :=
    { rule_id := "fold.ident-1.ident1_n5", profile := "stdlib-http", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 23, input_kind := ["stdhttpa.ident1_n5"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "stdhttpa.fold_part", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["stdhttpa.ident1_n5", "stdhttpa.ident1_n5"]
  relation := "stdhttpa.ident1_n5"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "no_guard_of_a_read_form", [], none⟩], .selection, some "no_guard_of_a_read_form"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "definition_not_plain", [], none⟩], .selection, some "definition_not_plain"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "branch_shape_without_entry", [], none⟩], .selection, some "branch_shape_without_entry"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "branch_end_unread", [], none⟩], .selection, some "branch_end_unread"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "pre_guard_write_falls_through", [], none⟩], .selection, some "pre_guard_write_falls_through"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "passed_shape_without_entry", [], none⟩], .selection, some "passed_shape_without_entry"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "declared_definition_not_called", [], none⟩], .selection, some "declared_definition_not_called"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "declared_call_count", [], none⟩], .selection, some "declared_call_count"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "declared_call_conditional", [], none⟩], .selection, some "declared_call_conditional"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "declared_call_exception_handled", [], none⟩], .selection, some "declared_call_exception_handled"⟩,
    ⟨11, [⟨.literal, ⟨"word"⟩, "declared_call_finally_exits", [], none⟩], .selection, some "declared_call_finally_exits"⟩,
    ⟨12, [⟨.literal, ⟨"word"⟩, "dispatcher_binding_count", [], none⟩], .selection, some "dispatcher_binding_count"⟩,
    ⟨13, [⟨.literal, ⟨"word"⟩, "dispatcher_decorated", [], none⟩], .selection, some "dispatcher_decorated"⟩,
    ⟨14, [⟨.literal, ⟨"word"⟩, "guard_call_qualifier_not_handler_class", [], none⟩], .selection, some "guard_call_qualifier_not_handler_class"⟩,
    ⟨15, [⟨.literal, ⟨"word"⟩, "own_level_shape_without_entry", [], none⟩], .selection, some "own_level_shape_without_entry"⟩,
    ⟨16, [⟨.literal, ⟨"word"⟩, "branch_test_not_exact", [], none⟩], .selection, some "branch_test_not_exact"⟩,
    ⟨17, [⟨.literal, ⟨"word"⟩, "public_list_not_sent", [], none⟩], .selection, some "public_list_not_sent"⟩,
    ⟨18, [⟨.literal, ⟨"word"⟩, "disproven_witness_not_built", [], none⟩], .selection, some "disproven_witness_not_built"⟩,
    ⟨19, [⟨.literal, ⟨"word"⟩, "command_method_async", [], none⟩], .selection, some "command_method_async"⟩,
    ⟨20, [⟨.literal, ⟨"word"⟩, "command_method_form", [], none⟩], .selection, some "command_method_form"⟩,
    ⟨21, [⟨.literal, ⟨"word"⟩, "framework_route_scope_open", [], none⟩], .selection, some "framework_route_scope_open"⟩,
    ⟨22, [⟨.literal, ⟨"word"⟩, "command_method_body_other", [], none⟩], .selection, some "command_method_body_other"⟩,
    ⟨23, [⟨.literal, ⟨"word"⟩, "request_path_hook_overridden", [], none⟩], .selection, some "request_path_hook_overridden"⟩,
    ⟨24, [⟨.literal, ⟨"word"⟩, "declared_guard_key_absent", [], none⟩], .selection, some "declared_guard_key_absent"⟩,
    ⟨25, [⟨.literal, ⟨"word"⟩, "return_truth_unread", [], none⟩], .selection, some "return_truth_unread"⟩,
    ⟨26, [⟨.literal, ⟨"word"⟩, "carrier_read_not_found", [], none⟩], .selection, some "carrier_read_not_found"⟩,
    ⟨27, [⟨.literal, ⟨"word"⟩, "header_read_default", [], none⟩], .selection, some "header_read_default"⟩,
    ⟨28, [⟨.literal, ⟨"word"⟩, "carrier_receiver_not_handler", [], none⟩], .selection, some "carrier_receiver_not_handler"⟩,
    ⟨29, [⟨.literal, ⟨"word"⟩, "declared_definition_binding_count", [], none⟩], .selection, some "declared_definition_binding_count"⟩,
    ⟨30, [⟨.literal, ⟨"word"⟩, "declared_definition_decorated", [], none⟩], .selection, some "declared_definition_decorated"⟩,
    ⟨31, [⟨.literal, ⟨"word"⟩, "exit_before_carrier_read", [], none⟩], .selection, some "exit_before_carrier_read"⟩,
    ⟨32, [⟨.literal, ⟨"word"⟩, "absent_value_used_before_test", [], none⟩], .selection, some "absent_value_used_before_test"⟩,
    ⟨33, [⟨.literal, ⟨"word"⟩, "absence_test_unread", [], none⟩], .selection, some "absence_test_unread"⟩,
    ⟨34, [⟨.literal, ⟨"word"⟩, "read_without_absent_test", [], none⟩], .selection, some "read_without_absent_test"⟩,
    ⟨35, [⟨.literal, ⟨"word"⟩, "raise_handled_in_guard", [], none⟩], .selection, some "raise_handled_in_guard"⟩,
    ⟨36, [⟨.literal, ⟨"word"⟩, "raise_under_with", [], none⟩], .selection, some "raise_under_with"⟩,
    ⟨37, [⟨.literal, ⟨"word"⟩, "statement_between_read_and_test", [], none⟩], .selection, some "statement_between_read_and_test"⟩,
    ⟨38, [⟨.literal, ⟨"word"⟩, "guard_admits_empty_value", [], none⟩], .selection, some "guard_admits_empty_value"⟩,
    ⟨39, [⟨.literal, ⟨"word"⟩, "guard_shape_without_entry", [], none⟩], .selection, some "guard_shape_without_entry"⟩,
    ⟨40, [⟨.literal, ⟨"word"⟩, "handler_class_not_declared", [], none⟩], .selection, some "handler_class_not_declared"⟩,
    ⟨41, [⟨.literal, ⟨"word"⟩, "server_dispatch_overridden", [], none⟩], .selection, some "server_dispatch_overridden"⟩,
    ⟨42, [⟨.literal, ⟨"word"⟩, "file_outcome_not_accepted", [], none⟩], .selection, some "file_outcome_not_accepted"⟩,
    ⟨43, [⟨.literal, ⟨"word"⟩, "folder_not_a_tried_application", [], none⟩], .selection, some "folder_not_a_tried_application"⟩,
    ⟨44, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨45, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"for"⟩, none, some "IDENT-1"⟩, ⟨⟨"part"⟩, none, some "ident1_n5"⟩]⟩
  expects := [⟨"n5", [("node", "n5")]⟩]
  cap := 64

/-- RULES.json, row 24. -/
def rule24 : EachRule where
  row :=
    { rule_id := "fold.ident-1.ident1_n2_d", profile := "stdlib-http", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 24, input_kind := ["stdhttpa.ident1_n2_d"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "stdhttpa.fold_part", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["stdhttpa.ident1_n2_d", "stdhttpa.ident1_n2_d"]
  relation := "stdhttpa.ident1_n2_d"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "no_guard_of_a_read_form", [], none⟩], .selection, some "no_guard_of_a_read_form"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "definition_not_plain", [], none⟩], .selection, some "definition_not_plain"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "branch_shape_without_entry", [], none⟩], .selection, some "branch_shape_without_entry"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "branch_end_unread", [], none⟩], .selection, some "branch_end_unread"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "pre_guard_write_falls_through", [], none⟩], .selection, some "pre_guard_write_falls_through"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "passed_shape_without_entry", [], none⟩], .selection, some "passed_shape_without_entry"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "declared_definition_not_called", [], none⟩], .selection, some "declared_definition_not_called"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "declared_call_count", [], none⟩], .selection, some "declared_call_count"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "declared_call_conditional", [], none⟩], .selection, some "declared_call_conditional"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "declared_call_exception_handled", [], none⟩], .selection, some "declared_call_exception_handled"⟩,
    ⟨11, [⟨.literal, ⟨"word"⟩, "declared_call_finally_exits", [], none⟩], .selection, some "declared_call_finally_exits"⟩,
    ⟨12, [⟨.literal, ⟨"word"⟩, "dispatcher_binding_count", [], none⟩], .selection, some "dispatcher_binding_count"⟩,
    ⟨13, [⟨.literal, ⟨"word"⟩, "dispatcher_decorated", [], none⟩], .selection, some "dispatcher_decorated"⟩,
    ⟨14, [⟨.literal, ⟨"word"⟩, "guard_call_qualifier_not_handler_class", [], none⟩], .selection, some "guard_call_qualifier_not_handler_class"⟩,
    ⟨15, [⟨.literal, ⟨"word"⟩, "own_level_shape_without_entry", [], none⟩], .selection, some "own_level_shape_without_entry"⟩,
    ⟨16, [⟨.literal, ⟨"word"⟩, "branch_test_not_exact", [], none⟩], .selection, some "branch_test_not_exact"⟩,
    ⟨17, [⟨.literal, ⟨"word"⟩, "public_list_not_sent", [], none⟩], .selection, some "public_list_not_sent"⟩,
    ⟨18, [⟨.literal, ⟨"word"⟩, "disproven_witness_not_built", [], none⟩], .selection, some "disproven_witness_not_built"⟩,
    ⟨19, [⟨.literal, ⟨"word"⟩, "command_method_async", [], none⟩], .selection, some "command_method_async"⟩,
    ⟨20, [⟨.literal, ⟨"word"⟩, "command_method_form", [], none⟩], .selection, some "command_method_form"⟩,
    ⟨21, [⟨.literal, ⟨"word"⟩, "framework_route_scope_open", [], none⟩], .selection, some "framework_route_scope_open"⟩,
    ⟨22, [⟨.literal, ⟨"word"⟩, "command_method_body_other", [], none⟩], .selection, some "command_method_body_other"⟩,
    ⟨23, [⟨.literal, ⟨"word"⟩, "request_path_hook_overridden", [], none⟩], .selection, some "request_path_hook_overridden"⟩,
    ⟨24, [⟨.literal, ⟨"word"⟩, "declared_guard_key_absent", [], none⟩], .selection, some "declared_guard_key_absent"⟩,
    ⟨25, [⟨.literal, ⟨"word"⟩, "return_truth_unread", [], none⟩], .selection, some "return_truth_unread"⟩,
    ⟨26, [⟨.literal, ⟨"word"⟩, "carrier_read_not_found", [], none⟩], .selection, some "carrier_read_not_found"⟩,
    ⟨27, [⟨.literal, ⟨"word"⟩, "header_read_default", [], none⟩], .selection, some "header_read_default"⟩,
    ⟨28, [⟨.literal, ⟨"word"⟩, "carrier_receiver_not_handler", [], none⟩], .selection, some "carrier_receiver_not_handler"⟩,
    ⟨29, [⟨.literal, ⟨"word"⟩, "declared_definition_binding_count", [], none⟩], .selection, some "declared_definition_binding_count"⟩,
    ⟨30, [⟨.literal, ⟨"word"⟩, "declared_definition_decorated", [], none⟩], .selection, some "declared_definition_decorated"⟩,
    ⟨31, [⟨.literal, ⟨"word"⟩, "exit_before_carrier_read", [], none⟩], .selection, some "exit_before_carrier_read"⟩,
    ⟨32, [⟨.literal, ⟨"word"⟩, "absent_value_used_before_test", [], none⟩], .selection, some "absent_value_used_before_test"⟩,
    ⟨33, [⟨.literal, ⟨"word"⟩, "absence_test_unread", [], none⟩], .selection, some "absence_test_unread"⟩,
    ⟨34, [⟨.literal, ⟨"word"⟩, "read_without_absent_test", [], none⟩], .selection, some "read_without_absent_test"⟩,
    ⟨35, [⟨.literal, ⟨"word"⟩, "raise_handled_in_guard", [], none⟩], .selection, some "raise_handled_in_guard"⟩,
    ⟨36, [⟨.literal, ⟨"word"⟩, "raise_under_with", [], none⟩], .selection, some "raise_under_with"⟩,
    ⟨37, [⟨.literal, ⟨"word"⟩, "statement_between_read_and_test", [], none⟩], .selection, some "statement_between_read_and_test"⟩,
    ⟨38, [⟨.literal, ⟨"word"⟩, "guard_admits_empty_value", [], none⟩], .selection, some "guard_admits_empty_value"⟩,
    ⟨39, [⟨.literal, ⟨"word"⟩, "guard_shape_without_entry", [], none⟩], .selection, some "guard_shape_without_entry"⟩,
    ⟨40, [⟨.literal, ⟨"word"⟩, "handler_class_not_declared", [], none⟩], .selection, some "handler_class_not_declared"⟩,
    ⟨41, [⟨.literal, ⟨"word"⟩, "server_dispatch_overridden", [], none⟩], .selection, some "server_dispatch_overridden"⟩,
    ⟨42, [⟨.literal, ⟨"word"⟩, "file_outcome_not_accepted", [], none⟩], .selection, some "file_outcome_not_accepted"⟩,
    ⟨43, [⟨.literal, ⟨"word"⟩, "folder_not_a_tried_application", [], none⟩], .selection, some "folder_not_a_tried_application"⟩,
    ⟨44, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨45, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"for"⟩, none, some "IDENT-1"⟩, ⟨⟨"part"⟩, none, some "ident1_n2_d"⟩]⟩
  expects := [⟨"n2.d", [("node", "n2"), ("part", "dispatcher")]⟩]
  cap := 64

/-- RULES.json, row 25. -/
def rule25 : EachRule where
  row :=
    { rule_id := "fold.ident-1.ident1_n0_t", profile := "stdlib-http", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 25, input_kind := ["stdhttpa.ident1_n0_t"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "stdhttpa.fold_part", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["stdhttpa.ident1_n0_t", "stdhttpa.ident1_n0_t"]
  relation := "stdhttpa.ident1_n0_t"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "no_guard_of_a_read_form", [], none⟩], .selection, some "no_guard_of_a_read_form"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "definition_not_plain", [], none⟩], .selection, some "definition_not_plain"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "branch_shape_without_entry", [], none⟩], .selection, some "branch_shape_without_entry"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "branch_end_unread", [], none⟩], .selection, some "branch_end_unread"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "pre_guard_write_falls_through", [], none⟩], .selection, some "pre_guard_write_falls_through"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "passed_shape_without_entry", [], none⟩], .selection, some "passed_shape_without_entry"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "declared_definition_not_called", [], none⟩], .selection, some "declared_definition_not_called"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "declared_call_count", [], none⟩], .selection, some "declared_call_count"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "declared_call_conditional", [], none⟩], .selection, some "declared_call_conditional"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "declared_call_exception_handled", [], none⟩], .selection, some "declared_call_exception_handled"⟩,
    ⟨11, [⟨.literal, ⟨"word"⟩, "declared_call_finally_exits", [], none⟩], .selection, some "declared_call_finally_exits"⟩,
    ⟨12, [⟨.literal, ⟨"word"⟩, "dispatcher_binding_count", [], none⟩], .selection, some "dispatcher_binding_count"⟩,
    ⟨13, [⟨.literal, ⟨"word"⟩, "dispatcher_decorated", [], none⟩], .selection, some "dispatcher_decorated"⟩,
    ⟨14, [⟨.literal, ⟨"word"⟩, "guard_call_qualifier_not_handler_class", [], none⟩], .selection, some "guard_call_qualifier_not_handler_class"⟩,
    ⟨15, [⟨.literal, ⟨"word"⟩, "own_level_shape_without_entry", [], none⟩], .selection, some "own_level_shape_without_entry"⟩,
    ⟨16, [⟨.literal, ⟨"word"⟩, "branch_test_not_exact", [], none⟩], .selection, some "branch_test_not_exact"⟩,
    ⟨17, [⟨.literal, ⟨"word"⟩, "public_list_not_sent", [], none⟩], .selection, some "public_list_not_sent"⟩,
    ⟨18, [⟨.literal, ⟨"word"⟩, "disproven_witness_not_built", [], none⟩], .selection, some "disproven_witness_not_built"⟩,
    ⟨19, [⟨.literal, ⟨"word"⟩, "command_method_async", [], none⟩], .selection, some "command_method_async"⟩,
    ⟨20, [⟨.literal, ⟨"word"⟩, "command_method_form", [], none⟩], .selection, some "command_method_form"⟩,
    ⟨21, [⟨.literal, ⟨"word"⟩, "framework_route_scope_open", [], none⟩], .selection, some "framework_route_scope_open"⟩,
    ⟨22, [⟨.literal, ⟨"word"⟩, "command_method_body_other", [], none⟩], .selection, some "command_method_body_other"⟩,
    ⟨23, [⟨.literal, ⟨"word"⟩, "request_path_hook_overridden", [], none⟩], .selection, some "request_path_hook_overridden"⟩,
    ⟨24, [⟨.literal, ⟨"word"⟩, "declared_guard_key_absent", [], none⟩], .selection, some "declared_guard_key_absent"⟩,
    ⟨25, [⟨.literal, ⟨"word"⟩, "return_truth_unread", [], none⟩], .selection, some "return_truth_unread"⟩,
    ⟨26, [⟨.literal, ⟨"word"⟩, "carrier_read_not_found", [], none⟩], .selection, some "carrier_read_not_found"⟩,
    ⟨27, [⟨.literal, ⟨"word"⟩, "header_read_default", [], none⟩], .selection, some "header_read_default"⟩,
    ⟨28, [⟨.literal, ⟨"word"⟩, "carrier_receiver_not_handler", [], none⟩], .selection, some "carrier_receiver_not_handler"⟩,
    ⟨29, [⟨.literal, ⟨"word"⟩, "declared_definition_binding_count", [], none⟩], .selection, some "declared_definition_binding_count"⟩,
    ⟨30, [⟨.literal, ⟨"word"⟩, "declared_definition_decorated", [], none⟩], .selection, some "declared_definition_decorated"⟩,
    ⟨31, [⟨.literal, ⟨"word"⟩, "exit_before_carrier_read", [], none⟩], .selection, some "exit_before_carrier_read"⟩,
    ⟨32, [⟨.literal, ⟨"word"⟩, "absent_value_used_before_test", [], none⟩], .selection, some "absent_value_used_before_test"⟩,
    ⟨33, [⟨.literal, ⟨"word"⟩, "absence_test_unread", [], none⟩], .selection, some "absence_test_unread"⟩,
    ⟨34, [⟨.literal, ⟨"word"⟩, "read_without_absent_test", [], none⟩], .selection, some "read_without_absent_test"⟩,
    ⟨35, [⟨.literal, ⟨"word"⟩, "raise_handled_in_guard", [], none⟩], .selection, some "raise_handled_in_guard"⟩,
    ⟨36, [⟨.literal, ⟨"word"⟩, "raise_under_with", [], none⟩], .selection, some "raise_under_with"⟩,
    ⟨37, [⟨.literal, ⟨"word"⟩, "statement_between_read_and_test", [], none⟩], .selection, some "statement_between_read_and_test"⟩,
    ⟨38, [⟨.literal, ⟨"word"⟩, "guard_admits_empty_value", [], none⟩], .selection, some "guard_admits_empty_value"⟩,
    ⟨39, [⟨.literal, ⟨"word"⟩, "guard_shape_without_entry", [], none⟩], .selection, some "guard_shape_without_entry"⟩,
    ⟨40, [⟨.literal, ⟨"word"⟩, "handler_class_not_declared", [], none⟩], .selection, some "handler_class_not_declared"⟩,
    ⟨41, [⟨.literal, ⟨"word"⟩, "server_dispatch_overridden", [], none⟩], .selection, some "server_dispatch_overridden"⟩,
    ⟨42, [⟨.literal, ⟨"word"⟩, "file_outcome_not_accepted", [], none⟩], .selection, some "file_outcome_not_accepted"⟩,
    ⟨43, [⟨.literal, ⟨"word"⟩, "folder_not_a_tried_application", [], none⟩], .selection, some "folder_not_a_tried_application"⟩,
    ⟨44, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨45, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"for"⟩, none, some "IDENT-1"⟩, ⟨⟨"part"⟩, none, some "ident1_n0_t"⟩]⟩
  expects := [⟨"n0.t", [("node", "n0"), ("part", "tree")]⟩]
  cap := 64

/-- RULES.json, row 26. -/
def rule26 : EachRule where
  row :=
    { rule_id := "fold.ident-1", profile := "stdlib-http", schema_version := 1, phase := .parseBinding, priority := 2,
      source_order := 26, input_kind := ["stdhttpa.fold_part"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "stdhttpa.obligation", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["stdhttpa.fold_part", "stdhttpa.fold_part"]
  relation := "stdhttpa.fold_part"
  order := .source
  keys := [⟨⟨"for"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "no_guard_of_a_read_form", [], none⟩], .selection, some "no_guard_of_a_read_form"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "definition_not_plain", [], none⟩], .selection, some "definition_not_plain"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "branch_shape_without_entry", [], none⟩], .selection, some "branch_shape_without_entry"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "branch_end_unread", [], none⟩], .selection, some "branch_end_unread"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "pre_guard_write_falls_through", [], none⟩], .selection, some "pre_guard_write_falls_through"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "passed_shape_without_entry", [], none⟩], .selection, some "passed_shape_without_entry"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "declared_definition_not_called", [], none⟩], .selection, some "declared_definition_not_called"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "declared_call_count", [], none⟩], .selection, some "declared_call_count"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "declared_call_conditional", [], none⟩], .selection, some "declared_call_conditional"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "declared_call_exception_handled", [], none⟩], .selection, some "declared_call_exception_handled"⟩,
    ⟨11, [⟨.literal, ⟨"word"⟩, "declared_call_finally_exits", [], none⟩], .selection, some "declared_call_finally_exits"⟩,
    ⟨12, [⟨.literal, ⟨"word"⟩, "dispatcher_binding_count", [], none⟩], .selection, some "dispatcher_binding_count"⟩,
    ⟨13, [⟨.literal, ⟨"word"⟩, "dispatcher_decorated", [], none⟩], .selection, some "dispatcher_decorated"⟩,
    ⟨14, [⟨.literal, ⟨"word"⟩, "guard_call_qualifier_not_handler_class", [], none⟩], .selection, some "guard_call_qualifier_not_handler_class"⟩,
    ⟨15, [⟨.literal, ⟨"word"⟩, "own_level_shape_without_entry", [], none⟩], .selection, some "own_level_shape_without_entry"⟩,
    ⟨16, [⟨.literal, ⟨"word"⟩, "branch_test_not_exact", [], none⟩], .selection, some "branch_test_not_exact"⟩,
    ⟨17, [⟨.literal, ⟨"word"⟩, "public_list_not_sent", [], none⟩], .selection, some "public_list_not_sent"⟩,
    ⟨18, [⟨.literal, ⟨"word"⟩, "disproven_witness_not_built", [], none⟩], .selection, some "disproven_witness_not_built"⟩,
    ⟨19, [⟨.literal, ⟨"word"⟩, "command_method_async", [], none⟩], .selection, some "command_method_async"⟩,
    ⟨20, [⟨.literal, ⟨"word"⟩, "command_method_form", [], none⟩], .selection, some "command_method_form"⟩,
    ⟨21, [⟨.literal, ⟨"word"⟩, "framework_route_scope_open", [], none⟩], .selection, some "framework_route_scope_open"⟩,
    ⟨22, [⟨.literal, ⟨"word"⟩, "command_method_body_other", [], none⟩], .selection, some "command_method_body_other"⟩,
    ⟨23, [⟨.literal, ⟨"word"⟩, "request_path_hook_overridden", [], none⟩], .selection, some "request_path_hook_overridden"⟩,
    ⟨24, [⟨.literal, ⟨"word"⟩, "declared_guard_key_absent", [], none⟩], .selection, some "declared_guard_key_absent"⟩,
    ⟨25, [⟨.literal, ⟨"word"⟩, "return_truth_unread", [], none⟩], .selection, some "return_truth_unread"⟩,
    ⟨26, [⟨.literal, ⟨"word"⟩, "carrier_read_not_found", [], none⟩], .selection, some "carrier_read_not_found"⟩,
    ⟨27, [⟨.literal, ⟨"word"⟩, "header_read_default", [], none⟩], .selection, some "header_read_default"⟩,
    ⟨28, [⟨.literal, ⟨"word"⟩, "carrier_receiver_not_handler", [], none⟩], .selection, some "carrier_receiver_not_handler"⟩,
    ⟨29, [⟨.literal, ⟨"word"⟩, "declared_definition_binding_count", [], none⟩], .selection, some "declared_definition_binding_count"⟩,
    ⟨30, [⟨.literal, ⟨"word"⟩, "declared_definition_decorated", [], none⟩], .selection, some "declared_definition_decorated"⟩,
    ⟨31, [⟨.literal, ⟨"word"⟩, "exit_before_carrier_read", [], none⟩], .selection, some "exit_before_carrier_read"⟩,
    ⟨32, [⟨.literal, ⟨"word"⟩, "absent_value_used_before_test", [], none⟩], .selection, some "absent_value_used_before_test"⟩,
    ⟨33, [⟨.literal, ⟨"word"⟩, "absence_test_unread", [], none⟩], .selection, some "absence_test_unread"⟩,
    ⟨34, [⟨.literal, ⟨"word"⟩, "read_without_absent_test", [], none⟩], .selection, some "read_without_absent_test"⟩,
    ⟨35, [⟨.literal, ⟨"word"⟩, "raise_handled_in_guard", [], none⟩], .selection, some "raise_handled_in_guard"⟩,
    ⟨36, [⟨.literal, ⟨"word"⟩, "raise_under_with", [], none⟩], .selection, some "raise_under_with"⟩,
    ⟨37, [⟨.literal, ⟨"word"⟩, "statement_between_read_and_test", [], none⟩], .selection, some "statement_between_read_and_test"⟩,
    ⟨38, [⟨.literal, ⟨"word"⟩, "guard_admits_empty_value", [], none⟩], .selection, some "guard_admits_empty_value"⟩,
    ⟨39, [⟨.literal, ⟨"word"⟩, "guard_shape_without_entry", [], none⟩], .selection, some "guard_shape_without_entry"⟩,
    ⟨40, [⟨.literal, ⟨"word"⟩, "handler_class_not_declared", [], none⟩], .selection, some "handler_class_not_declared"⟩,
    ⟨41, [⟨.literal, ⟨"word"⟩, "server_dispatch_overridden", [], none⟩], .selection, some "server_dispatch_overridden"⟩,
    ⟨42, [⟨.literal, ⟨"word"⟩, "file_outcome_not_accepted", [], none⟩], .selection, some "file_outcome_not_accepted"⟩,
    ⟨43, [⟨.literal, ⟨"word"⟩, "folder_not_a_tried_application", [], none⟩], .selection, some "folder_not_a_tried_application"⟩,
    ⟨44, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨45, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "IDENT-1"⟩]⟩
  expects := [
    ⟨"fold.ident-1.ident1_n2_b", [("for", "IDENT-1"), ("part", "ident1_n2_b")]⟩,
    ⟨"fold.ident-1.ident1_n2_s", [("for", "IDENT-1"), ("part", "ident1_n2_s")]⟩,
    ⟨"fold.ident-1.ident1_n2_g", [("for", "IDENT-1"), ("part", "ident1_n2_g")]⟩,
    ⟨"fold.ident-1.ident1_n3_b", [("for", "IDENT-1"), ("part", "ident1_n3_b")]⟩,
    ⟨"fold.ident-1.ident1_n3_p", [("for", "IDENT-1"), ("part", "ident1_n3_p")]⟩,
    ⟨"fold.ident-1.ident1_n1_m", [("for", "IDENT-1"), ("part", "ident1_n1_m")]⟩,
    ⟨"fold.ident-1.ident1_n1_h", [("for", "IDENT-1"), ("part", "ident1_n1_h")]⟩,
    ⟨"fold.ident-1.ident1_n4", [("for", "IDENT-1"), ("part", "ident1_n4")]⟩,
    ⟨"fold.ident-1.ident1_n0_f", [("for", "IDENT-1"), ("part", "ident1_n0_f")]⟩,
    ⟨"fold.ident-1.ident1_n0_s", [("for", "IDENT-1"), ("part", "ident1_n0_s")]⟩,
    ⟨"fold.ident-1.ident1_n5", [("for", "IDENT-1"), ("part", "ident1_n5")]⟩,
    ⟨"fold.ident-1.ident1_n2_d", [("for", "IDENT-1"), ("part", "ident1_n2_d")]⟩,
    ⟨"fold.ident-1.ident1_n0_t", [("for", "IDENT-1"), ("part", "ident1_n0_t")]⟩]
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
    rule26]

/-- KINDS.maker.json's kinds. -/
def makerKinds : List KindDecl :=
  [
    ⟨"stdhttp.handler_class", [⟨"path", .string, false, none, .identity, none, none⟩, ⟨"node", .integer, false, none, .identity, none, none⟩, ⟨"line", .integer, false, none, .value, none, none⟩, ⟨"col", .integer, false, none, .value, none, none⟩, ⟨"end_line", .integer, false, none, .value, none, none⟩, ⟨"end_col", .integer, false, none, .value, none, none⟩, ⟨"module", .string, false, none, .value, none, none⟩, ⟨"name", .string, false, none, .value, none, none⟩, ⟨"definition", .string, false, none, .value, none, some "syn.definition"⟩, ⟨"release_base", .string, true, none, .value, none, none⟩, ⟨"base_hops", .integer, true, none, .value, none, none⟩], none⟩,
    ⟨"stdhttp.command_method", [⟨"path", .string, true, none, .identity, none, none⟩, ⟨"node", .integer, true, none, .identity, none, none⟩, ⟨"line", .integer, true, none, .value, none, none⟩, ⟨"col", .integer, true, none, .value, none, none⟩, ⟨"end_line", .integer, true, none, .value, none, none⟩, ⟨"end_col", .integer, true, none, .value, none, none⟩, ⟨"class", .string, false, none, .identity, none, some "stdhttp.handler_class"⟩, ⟨"command", .string, false, none, .identity, none, none⟩, ⟨"release_class", .string, true, none, .identity, none, none⟩, ⟨"defined_in", .string, true, none, .value, none, some "syn.definition"⟩, ⟨"form", .string, false, some ["def", "async_def", "alias", "release_inherited", "other"], .value, none, none⟩, ⟨"alias_of", .string, true, none, .value, none, none⟩, ⟨"decorators", .integer, false, none, .value, none, none⟩, ⟨"body_form", .string, true, some ["call_self_method", "other"], .value, none, none⟩, ⟨"called", .string, true, none, .value, none, none⟩], none⟩,
    ⟨"stdhttp.request_path_override", [⟨"path", .string, false, none, .identity, none, none⟩, ⟨"node", .integer, false, none, .identity, none, none⟩, ⟨"line", .integer, false, none, .value, none, none⟩, ⟨"col", .integer, false, none, .value, none, none⟩, ⟨"end_line", .integer, false, none, .value, none, none⟩, ⟨"end_col", .integer, false, none, .value, none, none⟩, ⟨"class", .string, false, none, .identity, none, some "stdhttp.handler_class"⟩, ⟨"hook", .string, false, none, .identity, none, none⟩, ⟨"super_call", .string, true, none, .value, none, some "syn.call"⟩, ⟨"super_call_reach", .string, true, none, .value, none, some "syn.control_reach"⟩], none⟩,
    ⟨"stdhttp.command_attribute_store", [⟨"path", .string, false, none, .identity, none, none⟩, ⟨"node", .integer, false, none, .identity, none, none⟩, ⟨"line", .integer, false, none, .value, none, none⟩, ⟨"col", .integer, false, none, .value, none, none⟩, ⟨"end_line", .integer, false, none, .value, none, none⟩, ⟨"end_col", .integer, false, none, .value, none, none⟩, ⟨"attribute", .string, false, none, .value, none, none⟩, ⟨"command", .string, false, none, .value, none, none⟩, ⟨"receiver_is_self", .boolean, false, none, .value, none, none⟩, ⟨"receiver_form", .string, false, some ["name", "attribute_chain", "call", "literal", "container_literal", "lambda", "other"], .value, none, none⟩], none⟩,
    ⟨"stdhttp.release_name_override", [⟨"path", .string, false, none, .identity, none, none⟩, ⟨"node", .integer, false, none, .identity, none, none⟩, ⟨"line", .integer, false, none, .value, none, none⟩, ⟨"col", .integer, false, none, .value, none, none⟩, ⟨"end_line", .integer, false, none, .value, none, none⟩, ⟨"end_col", .integer, false, none, .value, none, none⟩, ⟨"class", .string, false, none, .value, none, some "syn.definition"⟩, ⟨"owner", .string, false, some ["handler", "server"], .value, none, none⟩, ⟨"name", .string, false, none, .value, none, none⟩, ⟨"binding", .string, false, none, .value, none, some "syn.binding"⟩], none⟩,
    ⟨"stdhttp.release_name_store", [⟨"path", .string, false, none, .identity, none, none⟩, ⟨"node", .integer, false, none, .identity, none, none⟩, ⟨"line", .integer, false, none, .value, none, none⟩, ⟨"col", .integer, false, none, .value, none, none⟩, ⟨"end_line", .integer, false, none, .value, none, none⟩, ⟨"end_col", .integer, false, none, .value, none, none⟩, ⟨"attribute", .string, false, none, .value, none, none⟩, ⟨"context", .string, false, some ["store", "update", "delete"], .value, none, none⟩, ⟨"receiver_is_self", .boolean, false, none, .value, none, none⟩, ⟨"receiver_form", .string, false, some ["name", "attribute_chain", "call", "literal", "container_literal", "lambda", "other"], .value, none, none⟩, ⟨"function", .string, true, none, .value, none, some "syn.definition"⟩], none⟩,
    ⟨"stdhttp.server_construction", [⟨"path", .string, false, none, .identity, none, none⟩, ⟨"node", .integer, false, none, .identity, none, none⟩, ⟨"line", .integer, false, none, .value, none, none⟩, ⟨"col", .integer, false, none, .value, none, none⟩, ⟨"end_line", .integer, false, none, .value, none, none⟩, ⟨"end_col", .integer, false, none, .value, none, none⟩, ⟨"construct", .string, false, some ["call", "handler_class_store", "server_subclass"], .value, none, none⟩, ⟨"server_class", .string, true, none, .value, none, none⟩, ⟨"handler_arg_form", .string, true, some ["name", "call", "literal", "container_literal", "other", "attribute_chain", "starred", "lambda"], .value, none, none⟩, ⟨"handler_written", .string, true, none, .value, none, none⟩, ⟨"handler_resolved", .string, true, none, .value, none, some "syn.binding_site"⟩], none⟩,
    ⟨"stdhttp.declared_app", [⟨"pointer", .string, false, none, .identity, none, none⟩, ⟨"kind_word", .string, false, some ["app", "router"], .value, none, none⟩, ⟨"module", .string, false, none, .value, none, none⟩, ⟨"name", .string, false, none, .value, none, none⟩, ⟨"func", .string, true, none, .value, none, none⟩, ⟨"var", .string, true, none, .value, none, none⟩, ⟨"class_definition", .string, true, none, .value, none, some "syn.definition"⟩, ⟨"dispatcher_definition", .string, true, none, .value, none, some "syn.definition"⟩], none⟩,
    ⟨"stdhttp.declared_public_route", [⟨"pointer", .string, false, none, .identity, none, none⟩, ⟨"method", .string, false, none, .value, none, none⟩, ⟨"path_template", .string, false, none, .value, none, none⟩], none⟩,
    ⟨"stdhttp.declared_guard", [⟨"pointer", .string, false, none, .identity, none, none⟩, ⟨"form", .string, false, none, .value, none, none⟩, ⟨"definition", .string, false, none, .value, none, none⟩, ⟨"requires", .string, true, none, .value, none, none⟩, ⟨"key", .string, true, none, .value, none, none⟩, ⟨"resolved_definition", .string, true, none, .value, none, some "syn.definition"⟩, ⟨"key_given", .boolean, false, none, .value, none, none⟩], none⟩,
    ⟨"stdhttp.declared_carrier", [⟨"pointer", .string, false, none, .identity, none, none⟩, ⟨"credential", .string, false, none, .value, none, none⟩, ⟨"carrier", .string, false, some ["header", "query", "body"], .value, none, none⟩, ⟨"carrier_name_casefold", .string, false, none, .value, none, none⟩], none⟩,
    ⟨"stdhttp.command_binding_count", [⟨"class", .string, false, none, .identity, none, some "stdhttp.handler_class"⟩, ⟨"n", .integer, true, none, .value, none, none⟩], none⟩,
    ⟨"stdhttp.construction_count", [⟨"owner", .string, false, some ["app"], .identity, none, none⟩, ⟨"n", .integer, true, none, .value, none, none⟩], none⟩,
    ⟨"stdhttp.method_call_join", [⟨"call", .string, false, none, .identity, none, some "syn.call"⟩, ⟨"qualifier_class", .string, false, none, .identity, none, some "stdhttp.handler_class"⟩, ⟨"function", .string, false, none, .value, none, some "syn.definition"⟩, ⟨"target", .string, true, none, .value, none, some "syn.definition"⟩, ⟨"resolved", .boolean, true, none, .value, none, none⟩], none⟩,
    ⟨"stdhttp.header_read", [⟨"path", .string, false, none, .identity, none, none⟩, ⟨"node", .integer, false, none, .identity, none, none⟩, ⟨"line", .integer, false, none, .value, none, none⟩, ⟨"col", .integer, false, none, .value, none, none⟩, ⟨"end_line", .integer, false, none, .value, none, none⟩, ⟨"end_col", .integer, false, none, .value, none, none⟩, ⟨"function", .string, false, none, .value, none, some "syn.definition"⟩, ⟨"receiver", .string, false, some ["self_headers", "param_headers", "other_headers"], .value, none, none⟩, ⟨"param_index", .integer, true, none, .value, none, none⟩, ⟨"method", .string, false, some ["get", "get_all", "subscript"], .value, none, none⟩, ⟨"name_casefold", .string, true, none, .value, none, none⟩, ⟨"default_given", .boolean, false, none, .value, none, none⟩, ⟨"bound_to", .string, true, none, .value, none, none⟩], none⟩,
    ⟨"stdhttp.guard_shape", [⟨"definition", .string, false, none, .identity, none, some "syn.definition"⟩, ⟨"carrier_read", .string, true, some ["found", "not_found"], .value, none, none⟩, ⟨"read_default", .boolean, true, none, .value, none, none⟩, ⟨"read_receiver", .string, true, some ["self", "handler_param_joined", "other"], .value, none, none⟩, ⟨"before_read", .string, true, some ["falls_through_only", "exit"], .value, none, none⟩, ⟨"value_used_before_test", .boolean, true, none, .value, none, none⟩, ⟨"first_test", .string, true, some ["absent_true", "absent_false", "other_test", "none"], .value, none, none⟩, ⟨"test_place_form", .string, true, some ["own_level_after_assignments"], .value, none, none⟩, ⟨"test_body_form", .string, true, some ["simple_statements_last_a_raise", "simple_statements_last_not_a_raise"], .value, none, none⟩, ⟨"raise_leaves", .string, true, some ["leaves", "handled_in_try", "finally_returns", "under_with"], .value, none, none⟩, ⟨"between", .string, true, some ["nothing", "returns", "swallows", "rebinds"], .value, none, none⟩, ⟨"form_b", .boolean, false, none, .value, none, none⟩, ⟨"first_test_on_empty", .boolean, true, none, .value, none, none⟩, ⟨"entry_shape_form", .string, true, some ["shape_the_entries_speak_of", "inside_the_lists_another_shape"], .value, none, none⟩], none⟩,
    ⟨"stdhttp.guard_statement_count", [⟨"definition", .string, false, none, .identity, none, some "syn.definition"⟩, ⟨"n", .integer, true, none, .value, none, none⟩], none⟩,
    ⟨"stdhttp.dispatch_branch", [⟨"path", .string, false, none, .identity, none, none⟩, ⟨"node", .integer, false, none, .identity, none, none⟩, ⟨"line", .integer, false, none, .value, none, none⟩, ⟨"col", .integer, false, none, .value, none, none⟩, ⟨"end_line", .integer, false, none, .value, none, none⟩, ⟨"end_col", .integer, false, none, .value, none, none⟩, ⟨"function", .string, false, none, .value, none, some "syn.definition"⟩, ⟨"index", .integer, false, none, .value, none, none⟩, ⟨"enclosing_try", .string, true, none, .value, none, some "syn.statement"⟩, ⟨"var", .string, false, none, .value, none, none⟩, ⟨"test_form", .string, false, some ["eq", "in_literal", "prefix", "suffix", "or_of", "and_command", "other"], .value, none, none⟩, ⟨"command", .string, true, none, .value, none, none⟩, ⟨"literals", .integer, true, none, .value, none, none⟩, ⟨"body_last", .string, false, none, .value, none, some "syn.statement"⟩, ⟨"body_end_form", .string, true, some ["simple_statements_last_a_return_or_raise", "simple_statements_none_an_exit"], .value, none, none⟩, ⟨"body_entry_form", .string, true, some ["shape_the_entry_speaks_of", "another_shape"], .value, none, none⟩, ⟨"pre_guard", .boolean, false, none, .value, none, none⟩], none⟩,
    ⟨"stdhttp.dispatch_branch_literal", [⟨"path", .string, false, none, .identity, none, none⟩, ⟨"node", .integer, false, none, .identity, none, none⟩, ⟨"line", .integer, false, none, .value, none, none⟩, ⟨"col", .integer, false, none, .value, none, none⟩, ⟨"end_line", .integer, false, none, .value, none, none⟩, ⟨"end_col", .integer, false, none, .value, none, none⟩, ⟨"branch", .string, false, none, .value, none, some "stdhttp.dispatch_branch"⟩, ⟨"index", .integer, false, none, .value, none, none⟩, ⟨"value", .string, false, none, .value, none, none⟩], none⟩,
    ⟨"stdhttp.pre_guard_statement", [⟨"path", .string, false, none, .identity, none, none⟩, ⟨"node", .integer, false, none, .identity, none, none⟩, ⟨"line", .integer, false, none, .value, none, none⟩, ⟨"col", .integer, false, none, .value, none, none⟩, ⟨"end_line", .integer, false, none, .value, none, none⟩, ⟨"end_col", .integer, false, none, .value, none, none⟩, ⟨"function", .string, false, none, .value, none, some "syn.definition"⟩, ⟨"index", .integer, false, none, .value, none, none⟩, ⟨"branch", .string, true, none, .value, none, some "stdhttp.dispatch_branch"⟩, ⟨"statement", .string, false, none, .value, none, some "syn.statement"⟩, ⟨"at_d_level", .boolean, false, none, .value, none, none⟩, ⟨"refusing_end", .boolean, true, none, .value, none, none⟩, ⟨"passed_entry_form", .string, true, some ["shape_the_entry_speaks_of", "another_shape", "no_entry_asked"], .value, none, none⟩], none⟩,
    ⟨"stdhttp.response_write", [⟨"path", .string, false, none, .identity, none, none⟩, ⟨"node", .integer, false, none, .identity, none, none⟩, ⟨"line", .integer, false, none, .value, none, none⟩, ⟨"col", .integer, false, none, .value, none, none⟩, ⟨"end_line", .integer, false, none, .value, none, none⟩, ⟨"end_col", .integer, false, none, .value, none, none⟩, ⟨"function", .string, false, none, .value, none, some "syn.definition"⟩, ⟨"index", .integer, false, none, .value, none, none⟩, ⟨"writer", .string, false, none, .value, none, none⟩, ⟨"write_status", .integer, true, none, .value, none, none⟩, ⟨"via", .string, false, some ["method", "wfile", "connection"], .value, none, none⟩], none⟩,
    ⟨"stdhttp.selected_pair", [⟨"branch", .string, false, none, .identity, none, some "stdhttp.dispatch_branch"⟩, ⟨"command", .string, false, none, .identity, none, none⟩, ⟨"template", .string, false, none, .identity, none, none⟩, ⟨"public_sent", .string, false, some ["sent", "not_sent"], .value, none, none⟩], none⟩,
    ⟨"stdhttp.call_enclosure", [⟨"call", .string, false, none, .identity, none, some "syn.call"⟩, ⟨"handler_end", .string, false, some ["none", "raise_or_refusal_every_path", "other"], .value, none, none⟩, ⟨"finally_exit", .string, false, some ["none", "exits"], .value, none, none⟩, ⟨"with_manager", .string, false, some ["none", "in_ctxmgr", "other"], .value, none, none⟩], none⟩,
    ⟨"stdhttp.branch_answer_path", [⟨"branch", .string, false, none, .identity, none, some "stdhttp.dispatch_branch"⟩, ⟨"walk", .string, false, some ["clear", "through_unread", "none"], .value, none, none⟩], none⟩,
    ⟨"stdhttp.pre_guard_helper", [⟨"call", .string, false, none, .identity, none, some "syn.call"⟩, ⟨"dispatcher", .string, false, none, .value, none, some "syn.definition"⟩, ⟨"index", .integer, false, none, .value, none, none⟩, ⟨"definition", .string, false, none, .value, none, some "syn.definition"⟩], none⟩,
    ⟨"stdhttp.route_table_lookup_binding", [⟨"path", .string, false, none, .identity, none, none⟩, ⟨"node", .integer, false, none, .identity, none, none⟩, ⟨"line", .integer, false, none, .value, none, none⟩, ⟨"col", .integer, false, none, .value, none, none⟩, ⟨"end_line", .integer, false, none, .value, none, none⟩, ⟨"end_col", .integer, false, none, .value, none, none⟩, ⟨"function", .string, false, none, .value, none, some "syn.definition"⟩, ⟨"index", .integer, false, none, .value, none, none⟩, ⟨"statement", .string, false, none, .value, none, some "syn.statement"⟩, ⟨"name", .string, false, none, .value, none, none⟩, ⟨"sole_binding", .boolean, false, none, .value, none, none⟩, ⟨"table_statement", .string, false, none, .value, none, some "syn.statement"⟩], none⟩,
    ⟨"stdhttp.guard_call_reach", [⟨"call", .string, false, none, .identity, none, some "syn.call"⟩, ⟨"function", .string, false, none, .value, none, some "syn.definition"⟩, ⟨"reach", .string, true, some ["passed", "conditional"], .value, none, none⟩, ⟨"own_level_entry_form", .string, true, some ["shape_the_entry_speaks_of", "another_shape"], .value, none, none⟩], none⟩,
    ⟨"stdhttp.pre_guard_statement_count", [⟨"function", .string, false, none, .identity, none, some "syn.definition"⟩, ⟨"n", .integer, true, none, .value, none, none⟩], none⟩,
    ⟨"stdhttp.exempt_branch_count", [⟨"function", .string, false, none, .identity, none, some "syn.definition"⟩, ⟨"n", .integer, true, none, .value, none, none⟩], none⟩,
    ⟨"stdhttp.guard_call_count", [⟨"function", .string, false, none, .identity, none, some "syn.definition"⟩, ⟨"n", .integer, true, none, .value, none, none⟩], none⟩,
    ⟨"stdhttp.dispatcher_error_call_and_raise_count", [⟨"function", .string, false, none, .identity, none, some "syn.definition"⟩, ⟨"n", .integer, true, none, .value, none, none⟩], none⟩,
    ⟨"stdhttp.dispatcher_repository_call_count", [⟨"function", .string, false, none, .identity, none, some "syn.definition"⟩, ⟨"n", .integer, true, none, .value, none, none⟩], none⟩,
    ⟨"stdhttp.in_n2_b", [⟨"member", .string, false, none, .identity, none, none⟩, ⟨"function", .string, true, none, .value, none, none⟩, ⟨"index", .integer, true, none, .value, none, none⟩, ⟨"isd", .string, true, some ["some", "none"], .value, none, none⟩, ⟨"pre_guard", .boolean, true, none, .value, none, none⟩, ⟨"bef", .string, true, some ["simple_statements_last_a_return_or_raise", "simple_statements_none_an_exit"], .value, none, none⟩, ⟨"bentf", .string, true, some ["shape_the_entry_speaks_of", "another_shape"], .value, none, none⟩, ⟨"bp", .string, true, some ["clear", "through_unread", "none"], .value, none, none⟩, ⟨"part", .string, true, some ["member", "empty"], .value, none, none⟩], none⟩,
    ⟨"stdhttp.in_n2_s", [⟨"member", .string, false, none, .identity, none, none⟩, ⟨"function", .string, true, none, .value, none, none⟩, ⟨"index", .integer, true, none, .value, none, none⟩, ⟨"isd", .string, true, some ["some", "none"], .value, none, none⟩, ⟨"at_d_level", .boolean, true, none, .value, none, none⟩, ⟨"bbef", .string, true, some ["simple_statements_last_a_return_or_raise", "simple_statements_none_an_exit"], .value, none, none⟩, ⟨"bbentf", .string, true, some ["shape_the_entry_speaks_of", "another_shape"], .value, none, none⟩, ⟨"bbp", .string, true, some ["clear", "through_unread", "none"], .value, none, none⟩, ⟨"w", .string, true, some ["some", "none"], .value, none, none⟩, ⟨"xr", .string, true, some ["some", "none"], .value, none, none⟩, ⟨"xk", .string, true, some ["return", "raise", "raise_from", "bare_raise", "break", "continue", "expression_body"], .value, none, none⟩, ⟨"refusing_end", .boolean, true, none, .value, none, none⟩, ⟨"wst", .boolean, true, none, .value, none, none⟩, ⟨"hna", .string, true, some ["some", "none"], .value, none, none⟩, ⟨"hng", .string, true, some ["some", "none"], .value, none, none⟩, ⟨"cnt", .integer, true, none, .value, none, none⟩, ⟨"pef", .string, true, some ["shape_the_entry_speaks_of", "another_shape", "no_entry_asked"], .value, none, none⟩, ⟨"das", .boolean, true, none, .value, none, none⟩, ⟨"dgn", .boolean, true, none, .value, none, none⟩, ⟨"part", .string, true, some ["member", "empty"], .value, none, none⟩], none⟩,
    ⟨"stdhttp.in_n2_g", [⟨"member", .string, false, none, .identity, none, none⟩, ⟨"call", .string, true, none, .value, none, none⟩, ⟨"isg", .string, true, some ["some", "none"], .value, none, none⟩, ⟨"isd", .string, true, some ["some", "none"], .value, none, none⟩, ⟨"gc", .integer, true, none, .value, none, none⟩, ⟨"rch", .string, true, some ["passed", "conditional"], .value, none, none⟩, ⟨"he", .string, true, some ["none", "raise_or_refusal_every_path", "other"], .value, none, none⟩, ⟨"fe", .string, true, some ["none", "exits"], .value, none, none⟩, ⟨"wm", .string, true, some ["none", "in_ctxmgr", "other"], .value, none, none⟩, ⟨"dbc", .integer, true, none, .value, none, none⟩, ⟨"ddc", .integer, true, none, .value, none, none⟩, ⟨"dct", .string, true, some ["calls_through", "does_not"], .value, none, none⟩, ⟨"das", .boolean, true, none, .value, none, none⟩, ⟨"dgn", .boolean, true, none, .value, none, none⟩, ⟨"isc", .string, true, some ["some", "none"], .value, none, none⟩, ⟨"olef", .string, true, some ["shape_the_entry_speaks_of", "another_shape"], .value, none, none⟩, ⟨"ecr", .integer, true, none, .value, none, none⟩, ⟨"drc", .integer, true, none, .value, none, none⟩, ⟨"part", .string, true, some ["member", "empty"], .value, none, none⟩], none⟩,
    ⟨"stdhttp.in_n3_b", [⟨"member", .string, false, none, .identity, none, none⟩, ⟨"function", .string, true, none, .value, none, none⟩, ⟨"index", .integer, true, none, .value, none, none⟩, ⟨"isd", .string, true, some ["some", "none"], .value, none, none⟩, ⟨"pre_guard", .boolean, true, none, .value, none, none⟩, ⟨"bef", .string, true, some ["simple_statements_last_a_return_or_raise", "simple_statements_none_an_exit"], .value, none, none⟩, ⟨"bentf", .string, true, some ["shape_the_entry_speaks_of", "another_shape"], .value, none, none⟩, ⟨"bp", .string, true, some ["clear", "through_unread", "none"], .value, none, none⟩, ⟨"test_form", .string, true, some ["eq", "in_literal", "prefix", "suffix", "or_of", "and_command", "other"], .value, none, none⟩, ⟨"part", .string, true, some ["member", "empty"], .value, none, none⟩], none⟩,
    ⟨"stdhttp.in_n3_p", [⟨"member", .string, false, none, .identity, none, none⟩, ⟨"branch", .string, true, none, .value, none, none⟩, ⟨"command", .string, true, none, .value, none, none⟩, ⟨"template", .string, true, none, .value, none, none⟩, ⟨"bef", .string, true, some ["simple_statements_last_a_return_or_raise", "simple_statements_none_an_exit"], .value, none, none⟩, ⟨"bentf", .string, true, some ["shape_the_entry_speaks_of", "another_shape"], .value, none, none⟩, ⟨"bp", .string, true, some ["clear", "through_unread", "none"], .value, none, none⟩, ⟨"pub", .string, true, some ["some", "none"], .value, none, none⟩, ⟨"public_sent", .string, true, some ["sent", "not_sent"], .value, none, none⟩, ⟨"ne", .integer, true, none, .value, none, none⟩, ⟨"pre_guard", .boolean, true, none, .value, none, none⟩, ⟨"part", .string, true, some ["member", "empty"], .value, none, none⟩], none⟩,
    ⟨"stdhttp.in_n1_m", [⟨"member", .string, false, none, .identity, none, none⟩, ⟨"class", .string, true, none, .value, none, none⟩, ⟨"command", .string, true, none, .value, none, none⟩, ⟨"isc", .string, true, some ["some", "none"], .value, none, none⟩, ⟨"form", .string, true, some ["def", "async_def", "alias", "release_inherited", "other"], .value, none, none⟩, ⟨"ra", .string, true, some ["refusing_end", "not_refusing_end"], .value, none, none⟩, ⟨"fsm", .string, true, some ["some", "none"], .value, none, none⟩, ⟨"fsc", .string, true, some ["in", "out"], .value, none, none⟩, ⟨"decorators", .integer, true, none, .value, none, none⟩, ⟨"ct", .string, true, some ["calls_through", "does_not"], .value, none, none⟩, ⟨"body_form", .string, true, some ["call_self_method", "other"], .value, none, none⟩, ⟨"isd", .string, true, some ["some", "none"], .value, none, none⟩, ⟨"nb", .integer, true, none, .value, none, none⟩, ⟨"mas", .boolean, true, none, .value, none, none⟩, ⟨"mgn", .boolean, true, none, .value, none, none⟩, ⟨"part", .string, true, some ["member", "empty"], .value, none, none⟩], none⟩,
    ⟨"stdhttp.in_n1_h", [⟨"member", .string, false, none, .identity, none, none⟩, ⟨"class", .string, true, none, .value, none, none⟩, ⟨"hook", .string, true, none, .value, none, none⟩, ⟨"sr", .boolean, true, none, .value, none, none⟩, ⟨"has", .boolean, true, none, .value, none, none⟩, ⟨"hgn", .boolean, true, none, .value, none, none⟩, ⟨"part", .string, true, some ["member", "empty"], .value, none, none⟩], none⟩,
    ⟨"stdhttp.in_n4", [⟨"member", .string, false, none, .identity, none, none⟩, ⟨"pointer", .string, true, none, .value, none, none⟩, ⟨"key_given", .boolean, true, none, .value, none, none⟩, ⟨"fb", .boolean, true, none, .value, none, none⟩, ⟨"cr", .string, true, some ["found", "not_found"], .value, none, none⟩, ⟨"dflt", .boolean, true, none, .value, none, none⟩, ⟨"rcv", .string, true, some ["self", "handler_param_joined", "other"], .value, none, none⟩, ⟨"gbc", .integer, true, none, .value, none, none⟩, ⟨"gdc", .integer, true, none, .value, none, none⟩, ⟨"gct", .string, true, some ["calls_through", "does_not"], .value, none, none⟩, ⟨"bfr", .string, true, some ["falls_through_only", "exit"], .value, none, none⟩, ⟨"vu", .boolean, true, none, .value, none, none⟩, ⟨"ft", .string, true, some ["absent_true", "absent_false", "other_test", "none"], .value, none, none⟩, ⟨"tpf", .string, true, some ["own_level_after_assignments"], .value, none, none⟩, ⟨"rl", .string, true, some ["leaves", "handled_in_try", "finally_returns", "under_with"], .value, none, none⟩, ⟨"tbf", .string, true, some ["simple_statements_last_a_raise", "simple_statements_last_not_a_raise"], .value, none, none⟩, ⟨"btw", .string, true, some ["nothing", "returns", "swallows", "rebinds"], .value, none, none⟩, ⟨"gas", .boolean, true, none, .value, none, none⟩, ⟨"ggn", .boolean, true, none, .value, none, none⟩, ⟨"das", .boolean, true, none, .value, none, none⟩, ⟨"dgn", .boolean, true, none, .value, none, none⟩, ⟨"fte", .boolean, true, none, .value, none, none⟩, ⟨"esf", .string, true, some ["shape_the_entries_speak_of", "inside_the_lists_another_shape"], .value, none, none⟩, ⟨"gn", .integer, true, none, .value, none, none⟩], none⟩,
    ⟨"stdhttp.in_n0_f", [⟨"member", .string, false, none, .identity, none, none⟩, ⟨"path", .string, true, none, .value, none, none⟩, ⟨"line", .integer, true, none, .value, none, none⟩, ⟨"col", .integer, true, none, .value, none, none⟩, ⟨"isc", .string, true, some ["some", "none"], .value, none, none⟩, ⟨"nf", .integer, true, none, .value, none, none⟩], none⟩,
    ⟨"stdhttp.in_n0_s", [⟨"member", .string, false, none, .identity, none, none⟩, ⟨"class", .string, true, none, .value, none, none⟩, ⟨"name", .string, true, none, .value, none, none⟩, ⟨"owner", .string, true, some ["handler", "server"], .value, none, none⟩, ⟨"part", .string, true, some ["member", "empty"], .value, none, none⟩], none⟩,
    ⟨"stdhttp.in_n5", [⟨"member", .string, false, none, .identity, none, none⟩, ⟨"path", .string, true, none, .value, none, none⟩, ⟨"used", .string, true, some ["some", "none"], .value, none, none⟩, ⟨"outcome", .string, true, some ["not_utf8", "byte_order_mark", "encoding_declared", "syntax_error", "value_error", "symbol_table_refused", "code_refused", "parse_recursion_limit", "parse_memory_limit", "symbol_table_recursion_limit", "symbol_table_memory_limit", "code_recursion_limit", "code_memory_limit", "code_time_limit", "node_form_constant_limit", "node_form_depth_limit", "over_size_cap", "not_read_input_cap", "path_form", "accepted"], .value, none, none⟩], none⟩]

/-- KINDS.answers.json's kinds. -/
def answerKinds : List KindDecl :=
  [
    ⟨"stdhttpa.ident1_n2_b", [⟨"member", .string, true, none, .identity, none, none⟩, ⟨"node", .string, false, some ["n2"], .identity, none, none⟩, ⟨"part", .string, false, some ["branch"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "no_guard_of_a_read_form", "branch_shape_without_entry", "branch_end_unread", "pre_guard_write_falls_through", "definition_not_plain", "passed_shape_without_entry", "declared_definition_not_called", "declared_call_count", "declared_call_conditional", "declared_call_exception_handled", "declared_call_finally_exits", "dispatcher_binding_count", "dispatcher_decorated", "guard_call_qualifier_not_handler_class", "own_level_shape_without_entry", "branch_test_not_exact", "public_list_not_sent", "disproven_witness_not_built", "command_method_async", "command_method_form", "framework_route_scope_open", "command_method_body_other", "request_path_hook_overridden", "declared_guard_key_absent", "return_truth_unread", "carrier_read_not_found", "header_read_default", "carrier_receiver_not_handler", "declared_definition_binding_count", "declared_definition_decorated", "exit_before_carrier_read", "absent_value_used_before_test", "absence_test_unread", "read_without_absent_test", "raise_handled_in_guard", "raise_under_with", "statement_between_read_and_test", "guard_admits_empty_value", "guard_shape_without_entry", "handler_class_not_declared", "server_dispatch_overridden", "file_outcome_not_accepted", "folder_not_a_tried_application", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"stdhttpa.ident1_n2_s", [⟨"member", .string, true, none, .identity, none, none⟩, ⟨"node", .string, false, some ["n2"], .identity, none, none⟩, ⟨"part", .string, false, some ["statement"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "no_guard_of_a_read_form", "branch_shape_without_entry", "branch_end_unread", "pre_guard_write_falls_through", "definition_not_plain", "passed_shape_without_entry", "declared_definition_not_called", "declared_call_count", "declared_call_conditional", "declared_call_exception_handled", "declared_call_finally_exits", "dispatcher_binding_count", "dispatcher_decorated", "guard_call_qualifier_not_handler_class", "own_level_shape_without_entry", "branch_test_not_exact", "public_list_not_sent", "disproven_witness_not_built", "command_method_async", "command_method_form", "framework_route_scope_open", "command_method_body_other", "request_path_hook_overridden", "declared_guard_key_absent", "return_truth_unread", "carrier_read_not_found", "header_read_default", "carrier_receiver_not_handler", "declared_definition_binding_count", "declared_definition_decorated", "exit_before_carrier_read", "absent_value_used_before_test", "absence_test_unread", "read_without_absent_test", "raise_handled_in_guard", "raise_under_with", "statement_between_read_and_test", "guard_admits_empty_value", "guard_shape_without_entry", "handler_class_not_declared", "server_dispatch_overridden", "file_outcome_not_accepted", "folder_not_a_tried_application", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"stdhttpa.ident1_n2_g", [⟨"member", .string, true, none, .identity, none, none⟩, ⟨"node", .string, false, some ["n2"], .identity, none, none⟩, ⟨"part", .string, false, some ["guard"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "no_guard_of_a_read_form", "branch_shape_without_entry", "branch_end_unread", "pre_guard_write_falls_through", "definition_not_plain", "passed_shape_without_entry", "declared_definition_not_called", "declared_call_count", "declared_call_conditional", "declared_call_exception_handled", "declared_call_finally_exits", "dispatcher_binding_count", "dispatcher_decorated", "guard_call_qualifier_not_handler_class", "own_level_shape_without_entry", "branch_test_not_exact", "public_list_not_sent", "disproven_witness_not_built", "command_method_async", "command_method_form", "framework_route_scope_open", "command_method_body_other", "request_path_hook_overridden", "declared_guard_key_absent", "return_truth_unread", "carrier_read_not_found", "header_read_default", "carrier_receiver_not_handler", "declared_definition_binding_count", "declared_definition_decorated", "exit_before_carrier_read", "absent_value_used_before_test", "absence_test_unread", "read_without_absent_test", "raise_handled_in_guard", "raise_under_with", "statement_between_read_and_test", "guard_admits_empty_value", "guard_shape_without_entry", "handler_class_not_declared", "server_dispatch_overridden", "file_outcome_not_accepted", "folder_not_a_tried_application", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"stdhttpa.ident1_n3_b", [⟨"member", .string, true, none, .identity, none, none⟩, ⟨"node", .string, false, some ["n3"], .identity, none, none⟩, ⟨"part", .string, false, some ["form"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "no_guard_of_a_read_form", "branch_shape_without_entry", "branch_end_unread", "pre_guard_write_falls_through", "definition_not_plain", "passed_shape_without_entry", "declared_definition_not_called", "declared_call_count", "declared_call_conditional", "declared_call_exception_handled", "declared_call_finally_exits", "dispatcher_binding_count", "dispatcher_decorated", "guard_call_qualifier_not_handler_class", "own_level_shape_without_entry", "branch_test_not_exact", "public_list_not_sent", "disproven_witness_not_built", "command_method_async", "command_method_form", "framework_route_scope_open", "command_method_body_other", "request_path_hook_overridden", "declared_guard_key_absent", "return_truth_unread", "carrier_read_not_found", "header_read_default", "carrier_receiver_not_handler", "declared_definition_binding_count", "declared_definition_decorated", "exit_before_carrier_read", "absent_value_used_before_test", "absence_test_unread", "read_without_absent_test", "raise_handled_in_guard", "raise_under_with", "statement_between_read_and_test", "guard_admits_empty_value", "guard_shape_without_entry", "handler_class_not_declared", "server_dispatch_overridden", "file_outcome_not_accepted", "folder_not_a_tried_application", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"stdhttpa.ident1_n3_p", [⟨"member", .string, true, none, .identity, none, none⟩, ⟨"node", .string, false, some ["n3"], .identity, none, none⟩, ⟨"part", .string, false, some ["pairs"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "no_guard_of_a_read_form", "branch_shape_without_entry", "branch_end_unread", "pre_guard_write_falls_through", "definition_not_plain", "passed_shape_without_entry", "declared_definition_not_called", "declared_call_count", "declared_call_conditional", "declared_call_exception_handled", "declared_call_finally_exits", "dispatcher_binding_count", "dispatcher_decorated", "guard_call_qualifier_not_handler_class", "own_level_shape_without_entry", "branch_test_not_exact", "public_list_not_sent", "disproven_witness_not_built", "command_method_async", "command_method_form", "framework_route_scope_open", "command_method_body_other", "request_path_hook_overridden", "declared_guard_key_absent", "return_truth_unread", "carrier_read_not_found", "header_read_default", "carrier_receiver_not_handler", "declared_definition_binding_count", "declared_definition_decorated", "exit_before_carrier_read", "absent_value_used_before_test", "absence_test_unread", "read_without_absent_test", "raise_handled_in_guard", "raise_under_with", "statement_between_read_and_test", "guard_admits_empty_value", "guard_shape_without_entry", "handler_class_not_declared", "server_dispatch_overridden", "file_outcome_not_accepted", "folder_not_a_tried_application", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"stdhttpa.ident1_n1_m", [⟨"member", .string, true, none, .identity, none, none⟩, ⟨"node", .string, false, some ["n1"], .identity, none, none⟩, ⟨"part", .string, false, some ["methods"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "no_guard_of_a_read_form", "branch_shape_without_entry", "branch_end_unread", "pre_guard_write_falls_through", "definition_not_plain", "passed_shape_without_entry", "declared_definition_not_called", "declared_call_count", "declared_call_conditional", "declared_call_exception_handled", "declared_call_finally_exits", "dispatcher_binding_count", "dispatcher_decorated", "guard_call_qualifier_not_handler_class", "own_level_shape_without_entry", "branch_test_not_exact", "public_list_not_sent", "disproven_witness_not_built", "command_method_async", "command_method_form", "framework_route_scope_open", "command_method_body_other", "request_path_hook_overridden", "declared_guard_key_absent", "return_truth_unread", "carrier_read_not_found", "header_read_default", "carrier_receiver_not_handler", "declared_definition_binding_count", "declared_definition_decorated", "exit_before_carrier_read", "absent_value_used_before_test", "absence_test_unread", "read_without_absent_test", "raise_handled_in_guard", "raise_under_with", "statement_between_read_and_test", "guard_admits_empty_value", "guard_shape_without_entry", "handler_class_not_declared", "server_dispatch_overridden", "file_outcome_not_accepted", "folder_not_a_tried_application", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"stdhttpa.ident1_n1_h", [⟨"member", .string, true, none, .identity, none, none⟩, ⟨"node", .string, false, some ["n1"], .identity, none, none⟩, ⟨"part", .string, false, some ["hooks"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "no_guard_of_a_read_form", "branch_shape_without_entry", "branch_end_unread", "pre_guard_write_falls_through", "definition_not_plain", "passed_shape_without_entry", "declared_definition_not_called", "declared_call_count", "declared_call_conditional", "declared_call_exception_handled", "declared_call_finally_exits", "dispatcher_binding_count", "dispatcher_decorated", "guard_call_qualifier_not_handler_class", "own_level_shape_without_entry", "branch_test_not_exact", "public_list_not_sent", "disproven_witness_not_built", "command_method_async", "command_method_form", "framework_route_scope_open", "command_method_body_other", "request_path_hook_overridden", "declared_guard_key_absent", "return_truth_unread", "carrier_read_not_found", "header_read_default", "carrier_receiver_not_handler", "declared_definition_binding_count", "declared_definition_decorated", "exit_before_carrier_read", "absent_value_used_before_test", "absence_test_unread", "read_without_absent_test", "raise_handled_in_guard", "raise_under_with", "statement_between_read_and_test", "guard_admits_empty_value", "guard_shape_without_entry", "handler_class_not_declared", "server_dispatch_overridden", "file_outcome_not_accepted", "folder_not_a_tried_application", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"stdhttpa.ident1_n4", [⟨"member", .string, true, none, .identity, none, none⟩, ⟨"node", .string, false, some ["n4"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "no_guard_of_a_read_form", "branch_shape_without_entry", "branch_end_unread", "pre_guard_write_falls_through", "definition_not_plain", "passed_shape_without_entry", "declared_definition_not_called", "declared_call_count", "declared_call_conditional", "declared_call_exception_handled", "declared_call_finally_exits", "dispatcher_binding_count", "dispatcher_decorated", "guard_call_qualifier_not_handler_class", "own_level_shape_without_entry", "branch_test_not_exact", "public_list_not_sent", "disproven_witness_not_built", "command_method_async", "command_method_form", "framework_route_scope_open", "command_method_body_other", "request_path_hook_overridden", "declared_guard_key_absent", "return_truth_unread", "carrier_read_not_found", "header_read_default", "carrier_receiver_not_handler", "declared_definition_binding_count", "declared_definition_decorated", "exit_before_carrier_read", "absent_value_used_before_test", "absence_test_unread", "read_without_absent_test", "raise_handled_in_guard", "raise_under_with", "statement_between_read_and_test", "guard_admits_empty_value", "guard_shape_without_entry", "handler_class_not_declared", "server_dispatch_overridden", "file_outcome_not_accepted", "folder_not_a_tried_application", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"stdhttpa.ident1_n0_f", [⟨"member", .string, true, none, .identity, none, none⟩, ⟨"node", .string, false, some ["n0"], .identity, none, none⟩, ⟨"part", .string, false, some ["constructions"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "no_guard_of_a_read_form", "branch_shape_without_entry", "branch_end_unread", "pre_guard_write_falls_through", "definition_not_plain", "passed_shape_without_entry", "declared_definition_not_called", "declared_call_count", "declared_call_conditional", "declared_call_exception_handled", "declared_call_finally_exits", "dispatcher_binding_count", "dispatcher_decorated", "guard_call_qualifier_not_handler_class", "own_level_shape_without_entry", "branch_test_not_exact", "public_list_not_sent", "disproven_witness_not_built", "command_method_async", "command_method_form", "framework_route_scope_open", "command_method_body_other", "request_path_hook_overridden", "declared_guard_key_absent", "return_truth_unread", "carrier_read_not_found", "header_read_default", "carrier_receiver_not_handler", "declared_definition_binding_count", "declared_definition_decorated", "exit_before_carrier_read", "absent_value_used_before_test", "absence_test_unread", "read_without_absent_test", "raise_handled_in_guard", "raise_under_with", "statement_between_read_and_test", "guard_admits_empty_value", "guard_shape_without_entry", "handler_class_not_declared", "server_dispatch_overridden", "file_outcome_not_accepted", "folder_not_a_tried_application", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"stdhttpa.ident1_n0_s", [⟨"member", .string, true, none, .identity, none, none⟩, ⟨"node", .string, false, some ["n0"], .identity, none, none⟩, ⟨"part", .string, false, some ["servers"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "no_guard_of_a_read_form", "branch_shape_without_entry", "branch_end_unread", "pre_guard_write_falls_through", "definition_not_plain", "passed_shape_without_entry", "declared_definition_not_called", "declared_call_count", "declared_call_conditional", "declared_call_exception_handled", "declared_call_finally_exits", "dispatcher_binding_count", "dispatcher_decorated", "guard_call_qualifier_not_handler_class", "own_level_shape_without_entry", "branch_test_not_exact", "public_list_not_sent", "disproven_witness_not_built", "command_method_async", "command_method_form", "framework_route_scope_open", "command_method_body_other", "request_path_hook_overridden", "declared_guard_key_absent", "return_truth_unread", "carrier_read_not_found", "header_read_default", "carrier_receiver_not_handler", "declared_definition_binding_count", "declared_definition_decorated", "exit_before_carrier_read", "absent_value_used_before_test", "absence_test_unread", "read_without_absent_test", "raise_handled_in_guard", "raise_under_with", "statement_between_read_and_test", "guard_admits_empty_value", "guard_shape_without_entry", "handler_class_not_declared", "server_dispatch_overridden", "file_outcome_not_accepted", "folder_not_a_tried_application", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"stdhttpa.ident1_n5", [⟨"member", .string, true, none, .identity, none, none⟩, ⟨"node", .string, false, some ["n5"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "no_guard_of_a_read_form", "branch_shape_without_entry", "branch_end_unread", "pre_guard_write_falls_through", "definition_not_plain", "passed_shape_without_entry", "declared_definition_not_called", "declared_call_count", "declared_call_conditional", "declared_call_exception_handled", "declared_call_finally_exits", "dispatcher_binding_count", "dispatcher_decorated", "guard_call_qualifier_not_handler_class", "own_level_shape_without_entry", "branch_test_not_exact", "public_list_not_sent", "disproven_witness_not_built", "command_method_async", "command_method_form", "framework_route_scope_open", "command_method_body_other", "request_path_hook_overridden", "declared_guard_key_absent", "return_truth_unread", "carrier_read_not_found", "header_read_default", "carrier_receiver_not_handler", "declared_definition_binding_count", "declared_definition_decorated", "exit_before_carrier_read", "absent_value_used_before_test", "absence_test_unread", "read_without_absent_test", "raise_handled_in_guard", "raise_under_with", "statement_between_read_and_test", "guard_admits_empty_value", "guard_shape_without_entry", "handler_class_not_declared", "server_dispatch_overridden", "file_outcome_not_accepted", "folder_not_a_tried_application", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"stdhttpa.ident1_n2_d", [⟨"node", .string, false, some ["n2"], .identity, none, none⟩, ⟨"part", .string, false, some ["dispatcher"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "no_guard_of_a_read_form", "branch_shape_without_entry", "branch_end_unread", "pre_guard_write_falls_through", "definition_not_plain", "passed_shape_without_entry", "declared_definition_not_called", "declared_call_count", "declared_call_conditional", "declared_call_exception_handled", "declared_call_finally_exits", "dispatcher_binding_count", "dispatcher_decorated", "guard_call_qualifier_not_handler_class", "own_level_shape_without_entry", "branch_test_not_exact", "public_list_not_sent", "disproven_witness_not_built", "command_method_async", "command_method_form", "framework_route_scope_open", "command_method_body_other", "request_path_hook_overridden", "declared_guard_key_absent", "return_truth_unread", "carrier_read_not_found", "header_read_default", "carrier_receiver_not_handler", "declared_definition_binding_count", "declared_definition_decorated", "exit_before_carrier_read", "absent_value_used_before_test", "absence_test_unread", "read_without_absent_test", "raise_handled_in_guard", "raise_under_with", "statement_between_read_and_test", "guard_admits_empty_value", "guard_shape_without_entry", "handler_class_not_declared", "server_dispatch_overridden", "file_outcome_not_accepted", "folder_not_a_tried_application", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"stdhttpa.ident1_n0_t", [⟨"node", .string, false, some ["n0"], .identity, none, none⟩, ⟨"part", .string, false, some ["tree"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "no_guard_of_a_read_form", "branch_shape_without_entry", "branch_end_unread", "pre_guard_write_falls_through", "definition_not_plain", "passed_shape_without_entry", "declared_definition_not_called", "declared_call_count", "declared_call_conditional", "declared_call_exception_handled", "declared_call_finally_exits", "dispatcher_binding_count", "dispatcher_decorated", "guard_call_qualifier_not_handler_class", "own_level_shape_without_entry", "branch_test_not_exact", "public_list_not_sent", "disproven_witness_not_built", "command_method_async", "command_method_form", "framework_route_scope_open", "command_method_body_other", "request_path_hook_overridden", "declared_guard_key_absent", "return_truth_unread", "carrier_read_not_found", "header_read_default", "carrier_receiver_not_handler", "declared_definition_binding_count", "declared_definition_decorated", "exit_before_carrier_read", "absent_value_used_before_test", "absence_test_unread", "read_without_absent_test", "raise_handled_in_guard", "raise_under_with", "statement_between_read_and_test", "guard_admits_empty_value", "guard_shape_without_entry", "handler_class_not_declared", "server_dispatch_overridden", "file_outcome_not_accepted", "folder_not_a_tried_application", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"stdhttpa.fold_part", [⟨"for", .string, false, some ["IDENT-1"], .identity, none, none⟩, ⟨"part", .string, false, some ["ident1_n2_b", "ident1_n2_s", "ident1_n2_g", "ident1_n3_b", "ident1_n3_p", "ident1_n1_m", "ident1_n1_h", "ident1_n4", "ident1_n0_f", "ident1_n0_s", "ident1_n5", "ident1_n2_d", "ident1_n0_t"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "no_guard_of_a_read_form", "branch_shape_without_entry", "branch_end_unread", "pre_guard_write_falls_through", "definition_not_plain", "passed_shape_without_entry", "declared_definition_not_called", "declared_call_count", "declared_call_conditional", "declared_call_exception_handled", "declared_call_finally_exits", "dispatcher_binding_count", "dispatcher_decorated", "guard_call_qualifier_not_handler_class", "own_level_shape_without_entry", "branch_test_not_exact", "public_list_not_sent", "disproven_witness_not_built", "command_method_async", "command_method_form", "framework_route_scope_open", "command_method_body_other", "request_path_hook_overridden", "declared_guard_key_absent", "return_truth_unread", "carrier_read_not_found", "header_read_default", "carrier_receiver_not_handler", "declared_definition_binding_count", "declared_definition_decorated", "exit_before_carrier_read", "absent_value_used_before_test", "absence_test_unread", "read_without_absent_test", "raise_handled_in_guard", "raise_under_with", "statement_between_read_and_test", "guard_admits_empty_value", "guard_shape_without_entry", "handler_class_not_declared", "server_dispatch_overridden", "file_outcome_not_accepted", "folder_not_a_tried_application", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"stdhttpa.obligation", [⟨"obligation", .string, false, some ["IDENT-1"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "no_guard_of_a_read_form", "branch_shape_without_entry", "branch_end_unread", "pre_guard_write_falls_through", "definition_not_plain", "passed_shape_without_entry", "declared_definition_not_called", "declared_call_count", "declared_call_conditional", "declared_call_exception_handled", "declared_call_finally_exits", "dispatcher_binding_count", "dispatcher_decorated", "guard_call_qualifier_not_handler_class", "own_level_shape_without_entry", "branch_test_not_exact", "public_list_not_sent", "disproven_witness_not_built", "command_method_async", "command_method_form", "framework_route_scope_open", "command_method_body_other", "request_path_hook_overridden", "declared_guard_key_absent", "return_truth_unread", "carrier_read_not_found", "header_read_default", "carrier_receiver_not_handler", "declared_definition_binding_count", "declared_definition_decorated", "exit_before_carrier_read", "absent_value_used_before_test", "absence_test_unread", "read_without_absent_test", "raise_handled_in_guard", "raise_under_with", "statement_between_read_and_test", "guard_admits_empty_value", "guard_shape_without_entry", "handler_class_not_declared", "server_dispatch_overridden", "file_outcome_not_accepted", "folder_not_a_tried_application", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩]

/-- The member lookups the two kinds files declare. -/
def members : List Member :=
  [
    ⟨"stdhttp.in_n2_b", ["member"], "tree_1", "trunk.input_pair", [(.literal (.str "1b62c21ffba5301eac6d1ae327bed2e6d7bc43f5cae19b3c2f02625a429e6be3"), "pair_sha256")], "tried", "untried", .unsaid⟩,
    ⟨"stdhttp.in_n2_s", ["member"], "tree_1", "trunk.input_pair", [(.literal (.str "1b62c21ffba5301eac6d1ae327bed2e6d7bc43f5cae19b3c2f02625a429e6be3"), "pair_sha256")], "tried", "untried", .unsaid⟩,
    ⟨"stdhttp.in_n2_g", ["member"], "tree_1", "trunk.input_pair", [(.literal (.str "1b62c21ffba5301eac6d1ae327bed2e6d7bc43f5cae19b3c2f02625a429e6be3"), "pair_sha256")], "tried", "untried", .unsaid⟩,
    ⟨"stdhttp.in_n3_b", ["member"], "tree_1", "trunk.input_pair", [(.literal (.str "1b62c21ffba5301eac6d1ae327bed2e6d7bc43f5cae19b3c2f02625a429e6be3"), "pair_sha256")], "tried", "untried", .unsaid⟩,
    ⟨"stdhttp.in_n3_p", ["member"], "tree_1", "trunk.input_pair", [(.literal (.str "1b62c21ffba5301eac6d1ae327bed2e6d7bc43f5cae19b3c2f02625a429e6be3"), "pair_sha256")], "tried", "untried", .unsaid⟩,
    ⟨"stdhttp.in_n1_m", ["member"], "tree_1", "trunk.input_pair", [(.literal (.str "1b62c21ffba5301eac6d1ae327bed2e6d7bc43f5cae19b3c2f02625a429e6be3"), "pair_sha256")], "tried", "untried", .unsaid⟩,
    ⟨"stdhttp.in_n1_h", ["member"], "tree_1", "trunk.input_pair", [(.literal (.str "1b62c21ffba5301eac6d1ae327bed2e6d7bc43f5cae19b3c2f02625a429e6be3"), "pair_sha256")], "tried", "untried", .unsaid⟩,
    ⟨"stdhttp.in_n4", ["member"], "tree_1", "trunk.input_pair", [(.literal (.str "1b62c21ffba5301eac6d1ae327bed2e6d7bc43f5cae19b3c2f02625a429e6be3"), "pair_sha256")], "tried", "untried", .unsaid⟩,
    ⟨"stdhttp.in_n0_f", ["member"], "tree_1", "trunk.input_pair", [(.literal (.str "1b62c21ffba5301eac6d1ae327bed2e6d7bc43f5cae19b3c2f02625a429e6be3"), "pair_sha256")], "tried", "untried", .unsaid⟩,
    ⟨"stdhttp.in_n0_s", ["member"], "tree_1", "trunk.input_pair", [(.literal (.str "1b62c21ffba5301eac6d1ae327bed2e6d7bc43f5cae19b3c2f02625a429e6be3"), "pair_sha256")], "tried", "untried", .unsaid⟩,
    ⟨"stdhttp.in_n5", ["member"], "tree_1", "trunk.input_pair", [(.literal (.str "1b62c21ffba5301eac6d1ae327bed2e6d7bc43f5cae19b3c2f02625a429e6be3"), "pair_sha256")], "tried", "untried", .unsaid⟩]

/-- Every lookup the two kinds files declare: a membership, a copy or a count. -/
def lookups : List Lookup :=
  [
    .member ⟨"stdhttp.in_n2_b", ["member"], "tree_1", "trunk.input_pair", [(.literal (.str "1b62c21ffba5301eac6d1ae327bed2e6d7bc43f5cae19b3c2f02625a429e6be3"), "pair_sha256")], "tried", "untried", .unsaid⟩,
    .member ⟨"stdhttp.in_n2_s", ["member"], "tree_1", "trunk.input_pair", [(.literal (.str "1b62c21ffba5301eac6d1ae327bed2e6d7bc43f5cae19b3c2f02625a429e6be3"), "pair_sha256")], "tried", "untried", .unsaid⟩,
    .member ⟨"stdhttp.in_n2_g", ["member"], "tree_1", "trunk.input_pair", [(.literal (.str "1b62c21ffba5301eac6d1ae327bed2e6d7bc43f5cae19b3c2f02625a429e6be3"), "pair_sha256")], "tried", "untried", .unsaid⟩,
    .member ⟨"stdhttp.in_n3_b", ["member"], "tree_1", "trunk.input_pair", [(.literal (.str "1b62c21ffba5301eac6d1ae327bed2e6d7bc43f5cae19b3c2f02625a429e6be3"), "pair_sha256")], "tried", "untried", .unsaid⟩,
    .member ⟨"stdhttp.in_n3_p", ["member"], "tree_1", "trunk.input_pair", [(.literal (.str "1b62c21ffba5301eac6d1ae327bed2e6d7bc43f5cae19b3c2f02625a429e6be3"), "pair_sha256")], "tried", "untried", .unsaid⟩,
    .member ⟨"stdhttp.in_n1_m", ["member"], "tree_1", "trunk.input_pair", [(.literal (.str "1b62c21ffba5301eac6d1ae327bed2e6d7bc43f5cae19b3c2f02625a429e6be3"), "pair_sha256")], "tried", "untried", .unsaid⟩,
    .member ⟨"stdhttp.in_n1_h", ["member"], "tree_1", "trunk.input_pair", [(.literal (.str "1b62c21ffba5301eac6d1ae327bed2e6d7bc43f5cae19b3c2f02625a429e6be3"), "pair_sha256")], "tried", "untried", .unsaid⟩,
    .member ⟨"stdhttp.in_n4", ["member"], "tree_1", "trunk.input_pair", [(.literal (.str "1b62c21ffba5301eac6d1ae327bed2e6d7bc43f5cae19b3c2f02625a429e6be3"), "pair_sha256")], "tried", "untried", .unsaid⟩,
    .member ⟨"stdhttp.in_n0_f", ["member"], "tree_1", "trunk.input_pair", [(.literal (.str "1b62c21ffba5301eac6d1ae327bed2e6d7bc43f5cae19b3c2f02625a429e6be3"), "pair_sha256")], "tried", "untried", .unsaid⟩,
    .member ⟨"stdhttp.in_n0_s", ["member"], "tree_1", "trunk.input_pair", [(.literal (.str "1b62c21ffba5301eac6d1ae327bed2e6d7bc43f5cae19b3c2f02625a429e6be3"), "pair_sha256")], "tried", "untried", .unsaid⟩,
    .member ⟨"stdhttp.in_n5", ["member"], "tree_1", "trunk.input_pair", [(.literal (.str "1b62c21ffba5301eac6d1ae327bed2e6d7bc43f5cae19b3c2f02625a429e6be3"), "pair_sha256")], "tried", "untried", .unsaid⟩]

/-- The kinds that declare an `empty`. -/
def emptyKinds : List String :=
  []

/-- The gap constructs the two kinds files declare. -/
def gapConstructs : List GapConstruct :=
  [
    ⟨"stdhttp.base_unread", ["reader_construct", "input"], .list ["stdhttp.handler_class"], ["fact"]⟩,
    ⟨"stdhttp.class_made_by_code", ["reader_construct"], .list ["stdhttp.handler_class"], ["fact"]⟩,
    ⟨"stdhttp.attribute_lookup_overridden", ["reader_construct"], .list ["stdhttp.handler_class"], ["fact"]⟩,
    ⟨"stdhttp.attribute_store_overridden", ["reader_construct"], .list ["stdhttp.handler_class"], ["fact"]⟩,
    ⟨"stdhttp.command_method_set_on_instance", ["reader_construct"], .list ["stdhttp.declared_app"], ["fact"]⟩,
    ⟨"stdhttp.command_method_async", ["reader_construct"], .list ["stdhttp.command_method"], ["fact"]⟩,
    ⟨"stdhttp.command_method_form", ["reader_construct"], .list ["stdhttp.command_method"], ["fact"]⟩,
    ⟨"stdhttp.server_dispatch_overridden", ["reader_construct"], .list ["stdhttp.server_construction"], ["fact"]⟩,
    ⟨"stdhttp.handler_class_computed", ["reader_construct"], .list ["stdhttp.server_construction"], ["fact"]⟩,
    ⟨"stdhttp.handler_class_disagrees", ["input"], .list ["stdhttp.server_construction"], ["fact"]⟩,
    ⟨"stdhttp.handler_class_not_declared", ["input", "declaration"], .list ["stdhttp.server_construction"], ["fact"]⟩,
    ⟨"stdhttp.handler_class_not_read", ["input", "declaration"], .list ["stdhttp.declared_app", "stdhttp.construction_count"], ["fact"]⟩,
    ⟨"stdhttp.declared_class_absent", ["input", "declaration"], .list ["stdhttp.declared_app"], ["fact"]⟩,
    ⟨"stdhttp.declared_dispatcher_absent", ["input", "declaration"], .list ["stdhttp.declared_app"], ["fact"]⟩,
    ⟨"stdhttp.declared_table_module_absent", ["input", "declaration"], .list ["stdhttp.declared_app"], ["fact"]⟩,
    ⟨"stdhttp.declared_definition_unresolved", ["input", "declaration"], .list ["stdhttp.declared_guard"], ["fact"]⟩,
    ⟨"stdhttp.declared_guard_key_absent", ["declaration"], .list ["stdhttp.declared_guard"], ["fact"]⟩,
    ⟨"stdhttp.super_call_reach_unmade", ["unit"], .list ["stdhttp.request_path_override"], ["fact"]⟩,
    ⟨"stdhttp.release_name_set_computed", ["input"], .list ["stdhttp.release_name_store"], ["input"]⟩,
    ⟨"stdhttp.declared_callee_not_single", ["reader_construct"], .list ["stdhttp.method_call_join"], ["fact"]⟩,
    ⟨"stdhttp.callee_not_plain", ["reader_construct"], .list ["stdhttp.method_call_join"], ["fact"]⟩,
    ⟨"stdhttp.header_name_unread", ["reader_construct"], .list ["stdhttp.header_read", "stdhttp.guard_shape", "stdhttp.guard_statement_count"], ["fact"]⟩,
    ⟨"stdhttp.header_read_form", ["reader_construct"], .list ["stdhttp.header_read", "stdhttp.guard_shape", "stdhttp.guard_statement_count"], ["fact"]⟩,
    ⟨"stdhttp.release_method_overridden", ["reader_construct"], .list ["stdhttp.header_read", "stdhttp.guard_shape", "stdhttp.guard_statement_count"], ["fact"]⟩,
    ⟨"stdhttp.callee_body_past_cap", ["reader_construct"], .list ["stdhttp.guard_shape", "stdhttp.guard_statement_count"], ["fact"]⟩,
    ⟨"stdhttp.test_form_outside_list", ["reader_construct"], .list ["stdhttp.guard_shape"], ["fact"]⟩,
    ⟨"stdhttp.guard_entry_condition_not_told", ["reader_construct"], .list ["stdhttp.guard_shape"], ["fact"]⟩,
    ⟨"stdhttp.branch_test_unread", ["reader_construct"], .list ["stdhttp.dispatch_branch"], ["fact"]⟩,
    ⟨"stdhttp.guard_call_reach_unread", ["reader_construct"], .list ["stdhttp.guard_call_reach", "stdhttp.pre_guard_statement"], ["fact"]⟩,
    ⟨"stdhttp.dispatch_release_method_overridden", ["reader_construct"], .list ["stdhttp.response_write", "stdhttp.pre_guard_statement", "stdhttp.dispatcher_error_call_and_raise_count"], ["fact"]⟩,
    ⟨"stdhttp.before_call_unread", ["reader_construct"], .list ["stdhttp.pre_guard_helper"], ["fact"]⟩,
    ⟨"stdhttp.pre_guard_callee_unread", ["reader_construct"], .list ["stdhttp.pre_guard_helper"], ["fact"]⟩,
    ⟨"stdhttp.pre_guard_form_unlisted", ["reader_construct"], .list ["stdhttp.pre_guard_helper", "stdhttp.pre_guard_statement"], ["fact"]⟩,
    ⟨"stdhttp.declared_var_unread", ["input", "declaration"], .list ["stdhttp.declared_app"], ["fact"]⟩,
    ⟨"stdhttp.branch_body_form_outside_list", ["reader_construct"], .list ["stdhttp.dispatch_branch"], ["fact"]⟩,
    ⟨"stdhttp.dispatch_entry_condition_not_told", ["reader_construct"], .list ["stdhttp.dispatch_branch", "stdhttp.pre_guard_statement", "stdhttp.guard_call_reach"], ["fact"]⟩,
    ⟨"stdhttp.guard_call_not_read", ["reader_construct"], .list ["stdhttp.guard_shape"], ["fact"]⟩,
    ⟨"stdhttp.yield_not_placed", ["reader_construct"], .list ["stdhttp.guard_shape"], ["fact"]⟩,
    ⟨"stdhttp.declaration_member_not_read", ["declaration"], .list ["stdhttp.declared_app", "stdhttp.declared_public_route", "stdhttp.declared_guard", "stdhttp.declared_carrier"], ["input"]⟩,
    ⟨"stdhttp.declaration_member_not_given", ["declaration"], .list ["stdhttp.declared_app", "stdhttp.declared_public_route", "stdhttp.declared_guard", "stdhttp.declared_carrier"], ["input"]⟩,
    ⟨"stdhttp.listing_not_read_in_file", ["reader_construct"], .list ["stdhttp.handler_class", "stdhttp.command_method", "stdhttp.request_path_override", "stdhttp.command_attribute_store", "stdhttp.release_name_override", "stdhttp.release_name_store", "stdhttp.server_construction", "stdhttp.declared_app", "stdhttp.declared_guard", "stdhttp.command_binding_count", "stdhttp.construction_count", "stdhttp.method_call_join", "stdhttp.header_read", "stdhttp.guard_shape", "stdhttp.guard_statement_count", "stdhttp.dispatch_branch", "stdhttp.dispatch_branch_literal", "stdhttp.pre_guard_statement", "stdhttp.response_write", "stdhttp.selected_pair", "stdhttp.call_enclosure", "stdhttp.branch_answer_path", "stdhttp.pre_guard_helper", "stdhttp.route_table_lookup_binding", "stdhttp.guard_call_reach", "stdhttp.pre_guard_statement_count", "stdhttp.exempt_branch_count", "stdhttp.guard_call_count", "stdhttp.dispatcher_error_call_and_raise_count", "stdhttp.dispatcher_repository_call_count"], ["file", "fact"]⟩,
    ⟨"stdhttp.header_block_stored", ["reader_construct"], .list ["stdhttp.header_read", "stdhttp.guard_shape", "stdhttp.guard_statement_count"], ["fact"]⟩,
    ⟨"stdhttp.carrier_list_not_whole", ["reader_construct"], .list ["stdhttp.guard_shape", "stdhttp.guard_statement_count"], ["fact"]⟩,
    ⟨"stdhttp.private_name_in_class", ["reader_construct"], .list ["stdhttp.declared_app", "stdhttp.declared_guard", "stdhttp.method_call_join"], ["fact"]⟩]

/-- The operands that carry one of the four operand keys, each key as some text or none. -/
def operandKeys : List OperandKeys :=
  []

/-- WORDS.json: the no-case word, each word with its reading, and the order. -/
def words : Fold.WordsFile where
  noCase := "no_case"
  words := [
    ⟨"holds", some .holds, none⟩,
    ⟨"no_guard_of_a_read_form", some .notEstablished, none⟩,
    ⟨"branch_shape_without_entry", some .notEstablished, none⟩,
    ⟨"branch_end_unread", some .notEstablished, none⟩,
    ⟨"pre_guard_write_falls_through", some .notEstablished, none⟩,
    ⟨"definition_not_plain", some .notEstablished, none⟩,
    ⟨"passed_shape_without_entry", some .notEstablished, none⟩,
    ⟨"declared_definition_not_called", some .notEstablished, none⟩,
    ⟨"declared_call_count", some .notEstablished, none⟩,
    ⟨"declared_call_conditional", some .notEstablished, none⟩,
    ⟨"declared_call_exception_handled", some .notEstablished, none⟩,
    ⟨"declared_call_finally_exits", some .notEstablished, none⟩,
    ⟨"dispatcher_binding_count", some .notEstablished, none⟩,
    ⟨"dispatcher_decorated", some .notEstablished, none⟩,
    ⟨"guard_call_qualifier_not_handler_class", some .notEstablished, none⟩,
    ⟨"own_level_shape_without_entry", some .notEstablished, none⟩,
    ⟨"branch_test_not_exact", some .notEstablished, none⟩,
    ⟨"public_list_not_sent", some .notEstablished, none⟩,
    ⟨"disproven_witness_not_built", some .notEstablished, none⟩,
    ⟨"command_method_async", some .notEstablished, none⟩,
    ⟨"command_method_form", some .notEstablished, none⟩,
    ⟨"framework_route_scope_open", some .notEstablished, none⟩,
    ⟨"command_method_body_other", some .notEstablished, none⟩,
    ⟨"request_path_hook_overridden", some .notEstablished, none⟩,
    ⟨"declared_guard_key_absent", some .notEstablished, none⟩,
    ⟨"return_truth_unread", some .notEstablished, none⟩,
    ⟨"carrier_read_not_found", some .notEstablished, none⟩,
    ⟨"header_read_default", some .notEstablished, none⟩,
    ⟨"carrier_receiver_not_handler", some .notEstablished, none⟩,
    ⟨"declared_definition_binding_count", some .notEstablished, none⟩,
    ⟨"declared_definition_decorated", some .notEstablished, none⟩,
    ⟨"exit_before_carrier_read", some .notEstablished, none⟩,
    ⟨"absent_value_used_before_test", some .notEstablished, none⟩,
    ⟨"absence_test_unread", some .notEstablished, none⟩,
    ⟨"read_without_absent_test", some .notEstablished, none⟩,
    ⟨"raise_handled_in_guard", some .notEstablished, none⟩,
    ⟨"raise_under_with", some .notEstablished, none⟩,
    ⟨"statement_between_read_and_test", some .notEstablished, none⟩,
    ⟨"guard_admits_empty_value", some .notEstablished, none⟩,
    ⟨"guard_shape_without_entry", some .notEstablished, none⟩,
    ⟨"handler_class_not_declared", some .notEstablished, none⟩,
    ⟨"server_dispatch_overridden", some .notEstablished, none⟩,
    ⟨"file_outcome_not_accepted", some .notEstablished, none⟩,
    ⟨"folder_not_a_tried_application", some .notEstablished, none⟩,
    ⟨"no_case", none, none⟩]
  order := ["no_guard_of_a_read_form", "definition_not_plain", "branch_shape_without_entry", "branch_end_unread", "pre_guard_write_falls_through", "passed_shape_without_entry", "declared_definition_not_called", "declared_call_count", "declared_call_conditional", "declared_call_exception_handled", "declared_call_finally_exits", "dispatcher_binding_count", "dispatcher_decorated", "guard_call_qualifier_not_handler_class", "own_level_shape_without_entry", "branch_test_not_exact", "public_list_not_sent", "disproven_witness_not_built", "command_method_async", "command_method_form", "framework_route_scope_open", "command_method_body_other", "request_path_hook_overridden", "declared_guard_key_absent", "return_truth_unread", "carrier_read_not_found", "header_read_default", "carrier_receiver_not_handler", "declared_definition_binding_count", "declared_definition_decorated", "exit_before_carrier_read", "absent_value_used_before_test", "absence_test_unread", "read_without_absent_test", "raise_handled_in_guard", "raise_under_with", "statement_between_read_and_test", "guard_admits_empty_value", "guard_shape_without_entry", "handler_class_not_declared", "server_dispatch_overridden", "file_outcome_not_accepted", "folder_not_a_tried_application", "holds", "no_case"]

/-- WORDS.json's answer kinds, each with its stamp fields and their literals. -/
def answerStamps : List (String × List (String × List String)) :=
  [
    ("stdhttpa.ident1_n2_b", [("node", ["n2"]), ("part", ["branch"])]),
    ("stdhttpa.ident1_n2_s", [("node", ["n2"]), ("part", ["statement"])]),
    ("stdhttpa.ident1_n2_g", [("node", ["n2"]), ("part", ["guard"])]),
    ("stdhttpa.ident1_n3_b", [("node", ["n3"]), ("part", ["form"])]),
    ("stdhttpa.ident1_n3_p", [("node", ["n3"]), ("part", ["pairs"])]),
    ("stdhttpa.ident1_n1_m", [("node", ["n1"]), ("part", ["methods"])]),
    ("stdhttpa.ident1_n1_h", [("node", ["n1"]), ("part", ["hooks"])]),
    ("stdhttpa.ident1_n4", [("node", ["n4"])]),
    ("stdhttpa.ident1_n0_f", [("node", ["n0"]), ("part", ["constructions"])]),
    ("stdhttpa.ident1_n0_s", [("node", ["n0"]), ("part", ["servers"])]),
    ("stdhttpa.ident1_n5", [("node", ["n5"])]),
    ("stdhttpa.ident1_n2_d", [("node", ["n2"]), ("part", ["dispatcher"])]),
    ("stdhttpa.ident1_n0_t", [("node", ["n0"]), ("part", ["tree"])]),
    ("stdhttpa.fold_part", [("for", ["IDENT-1"]), ("part", ["ident1_n2_b", "ident1_n2_s", "ident1_n2_g", "ident1_n3_b", "ident1_n3_p", "ident1_n1_m", "ident1_n1_h", "ident1_n4", "ident1_n0_f", "ident1_n0_s", "ident1_n5", "ident1_n2_d", "ident1_n0_t"])]),
    ("stdhttpa.obligation", [("obligation", ["IDENT-1"])]),
    ("stdhttpa.selected_entry", [("obligation", ["IDENT-1"])])]

end Assure.PythonStdlibHttpIdentityRules
