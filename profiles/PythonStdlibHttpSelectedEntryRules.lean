import profiles.RuleSetLookups
import profiles.RuleSetGaps
import grammar.OpsFold

/-! A profile group's rule set of the fourteenth operator as a term in the operator model's own types: the
print of tools/profile_rules_lean.py over the group's four files RULES.json, KINDS.maker.json,
KINDS.answers.json and WORDS.json, whose sha256 `source` holds. No line of this file is written by hand, and
it holds no theorem. What the term carries of the four files and what it leaves out is the program's own
text. -/

namespace Assure.PythonStdlibHttpSelectedEntryRules

open Assure.Vocab Assure.Ops Assure.RuleSet

/-- The four files this term is the print of, each with the sha256 of its bytes. -/
def source : List (String × String) :=
  [
    ("RULES.json", "5636b90115435a8157bd1a998922eb305638083ed692b39cd76184ede61e5723"),
    ("KINDS.maker.json", "78e5569a5a7e1fb626ef0cfa75c41ade263a07dbb0260b36519c7e82d8ff1c79"),
    ("KINDS.answers.json", "d13013887014a322ff74e7117bbc16ac7fcc9f316c47b317080096872f1d9210"),
    ("WORDS.json", "1ebac30aade6499d109e590aa18b6923af709a1005f8cc8f232a097d80acf22d")]

/-- RULES.json, row 0. -/
def rule0 : EachRule where
  row :=
    { rule_id := "selected-entry.ident-1", profile := "stdlib-http", schema_version := 1, phase := .parseBinding,
      priority := 3, source_order := 27, input_kind := ["stdhttp.selected_entry"], bindings := ["over"],
      selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "stdhttpa.selected_entry", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["stdhttp.selected_entry", "stdhttp.selected_entry"]
  relation := "stdhttp.selected_entry"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"status_at_entry"⟩, "unread", [], none⟩], .selection, some "no_guard_of_a_read_form"⟩,
    ⟨2, [⟨.literal, ⟨"status_at_entry"⟩, "denied", [], none⟩], .selection, some "holds"⟩,
    ⟨3, [⟨.literal, ⟨"status_at_entry"⟩, "denied_outside_public_path", [], none⟩], .selection, some "holds"⟩]⟩
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "IDENT-1"⟩]⟩
  expects := []
  cap := 64

/-- RULES.json: the rows in the file's order. -/
def rules : List EachRule :=
  [rule0]

/-- KINDS.maker.json's kinds. -/
def makerKinds : List KindDecl :=
  [
    ⟨"stdhttp.selected_entry", [⟨"obligation", .string, false, some ["IDENT-1"], .identity, none, none⟩, ⟨"status_at_entry", .string, false, some ["denied", "unread", "denied_outside_public_path"], .value, none, none⟩, ⟨"path", .string, true, none, .value, none, none⟩, ⟨"line", .integer, true, none, .value, none, none⟩, ⟨"guard_receipt", .string, true, none, .value, none, none⟩], none⟩]

/-- KINDS.answers.json's kinds. -/
def answerKinds : List KindDecl :=
  [
    ⟨"stdhttpa.selected_entry", [⟨"obligation", .string, false, some ["IDENT-1"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "no_guard_of_a_read_form", "branch_shape_without_entry", "branch_end_unread", "pre_guard_write_falls_through", "definition_not_plain", "passed_shape_without_entry", "declared_definition_not_called", "declared_call_count", "declared_call_conditional", "declared_call_exception_handled", "declared_call_finally_exits", "dispatcher_binding_count", "dispatcher_decorated", "guard_call_qualifier_not_handler_class", "own_level_shape_without_entry", "branch_test_not_exact", "public_list_not_sent", "disproven_witness_not_built", "command_method_async", "command_method_form", "framework_route_scope_open", "command_method_body_other", "request_path_hook_overridden", "declared_guard_key_absent", "return_truth_unread", "carrier_read_not_found", "header_read_default", "carrier_receiver_not_handler", "declared_definition_binding_count", "declared_definition_decorated", "exit_before_carrier_read", "absent_value_used_before_test", "absence_test_unread", "read_without_absent_test", "raise_handled_in_guard", "raise_under_with", "statement_between_read_and_test", "guard_admits_empty_value", "guard_shape_without_entry", "handler_class_not_declared", "server_dispatch_overridden", "file_outcome_not_accepted", "folder_not_a_tried_application", "no_case"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩]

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

end Assure.PythonStdlibHttpSelectedEntryRules
