import grammar.Ops
import grammar.OpsLookup
import profiles.RuleSetGaps

/-! A kinds file of the tree's own vocabulary as a term in the operator model's own types: the print of
tools/profile_rules_lean.py --vocabulary over the one file whose name and sha256 `source` holds. No line of
this file is written by hand, and it holds no theorem. What the term carries of the file and what it leaves
out is the program's own text. -/

namespace Assure.Vocabulary.PysynKind

open Assure.Vocab Assure.Ops Assure.RuleSet

/-- The file this term is the print of, with the sha256 of its bytes. -/
def source : String × String :=
  ("PYSYN-KINDS.json", "3bdc144c15ef78c1d09f4e09770647e63629f0250b387d2b5c7a45b9eea17e0c")

/-- The file's kinds, in its order. -/
def kinds : List KindDecl :=
  [
    ⟨"pysyn.module_name", [⟨"path", .string, false, none, .identity, none, none⟩, ⟨"module", .string, false, none, .value, none, none⟩, ⟨"root", .string, false, none, .value, none, none⟩, ⟨"is_package_init", .boolean, false, none, .value, none, none⟩, ⟨"parts", .integer, false, none, .value, none, none⟩], none⟩,
    ⟨"pysyn.scope_declaration", [⟨"path", .string, false, none, .identity, none, none⟩, ⟨"node", .integer, false, none, .identity, none, none⟩, ⟨"line", .integer, false, none, .value, none, none⟩, ⟨"col", .integer, false, none, .value, none, none⟩, ⟨"end_line", .integer, false, none, .value, none, none⟩, ⟨"end_col", .integer, false, none, .value, none, none⟩, ⟨"scope", .string, false, none, .value, none, some "syn.scope"⟩, ⟨"name", .string, false, none, .value, none, none⟩, ⟨"form", .string, false, some ["global", "nonlocal", "annotation_only"], .value, none, none⟩, ⟨"index", .integer, false, none, .identity, none, none⟩], none⟩,
    ⟨"pysyn.comparison", [⟨"path", .string, false, none, .identity, none, none⟩, ⟨"node", .integer, false, none, .identity, none, none⟩, ⟨"line", .integer, false, none, .value, none, none⟩, ⟨"col", .integer, false, none, .value, none, none⟩, ⟨"end_line", .integer, false, none, .value, none, none⟩, ⟨"end_col", .integer, false, none, .value, none, none⟩, ⟨"test_form", .string, false, some ["compare", "bool_and", "bool_or", "not", "name", "call", "attribute_chain", "literal", "other"], .value, none, none⟩, ⟨"operators", .integer, false, none, .value, none, none⟩, ⟨"first_operator", .string, true, some ["Eq", "NotEq", "Lt", "LtE", "Gt", "GtE", "Is", "IsNot", "In", "NotIn"], .value, none, none⟩, ⟨"left", .string, true, none, .value, none, some "syn.node"⟩, ⟨"right", .string, true, none, .value, none, some "syn.node"⟩, ⟨"polarity", .boolean, true, none, .value, none, none⟩], none⟩,
    ⟨"pysyn.path_part", [⟨"path", .string, false, none, .identity, none, none⟩, ⟨"index", .integer, false, none, .identity, none, none⟩, ⟨"part", .string, false, none, .value, none, none⟩, ⟨"is_last", .boolean, false, none, .value, none, none⟩, ⟨"prefix", .string, false, none, .value, none, none⟩], none⟩,
    ⟨"pysyn.import_link", [⟨"scope", .string, false, none, .identity, none, some "syn.scope"⟩, ⟨"name", .string, false, none, .identity, none, none⟩, ⟨"target", .string, false, some ["binding_in_input", "module_in_input", "outside_input", "builtin_name", "implicit_name", "attribute_or_submodule", "unbound"], .value, none, none⟩, ⟨"site", .string, true, none, .value, none, some "syn.binding"⟩, ⟨"sites", .integer, true, none, .value, none, none⟩, ⟨"import", .string, true, none, .value, none, some "syn.import"⟩, ⟨"via_import", .string, true, none, .value, none, some "syn.import_target"⟩, ⟨"next", .string, true, none, .value, none, some "pysyn.import_link"⟩, ⟨"module", .string, true, none, .value, none, none⟩, ⟨"qualified", .string, true, none, .value, none, none⟩], none⟩,
    ⟨"pysyn.conditional_expression", [⟨"path", .string, false, none, .identity, none, none⟩, ⟨"node", .integer, false, none, .identity, none, none⟩, ⟨"line", .integer, false, none, .value, none, none⟩, ⟨"col", .integer, false, none, .value, none, none⟩, ⟨"end_line", .integer, false, none, .value, none, none⟩, ⟨"end_col", .integer, false, none, .value, none, none⟩, ⟨"test", .string, false, none, .value, none, some "syn.node"⟩], none⟩,
    ⟨"pysyn.declared_interpreter_release", [⟨"doc", .string, false, some ["declaration"], .identity, none, none⟩, ⟨"release", .string, false, none, .value, none, none⟩], none⟩,
    ⟨"pysyn.pinned_package", [⟨"package", .string, false, none, .identity, none, none⟩, ⟨"release", .string, false, none, .value, none, none⟩, ⟨"locator", .string, false, none, .value, none, none⟩], none⟩,
    ⟨"pysyn.boolean_operand", [⟨"path", .string, false, none, .identity, none, none⟩, ⟨"operation", .integer, false, none, .identity, none, none⟩, ⟨"index", .integer, false, none, .identity, none, none⟩, ⟨"line", .integer, false, none, .value, none, none⟩, ⟨"col", .integer, false, none, .value, none, none⟩, ⟨"end_line", .integer, false, none, .value, none, none⟩, ⟨"end_col", .integer, false, none, .value, none, none⟩, ⟨"operator", .string, false, some ["and", "or"], .value, none, none⟩, ⟨"count", .integer, false, none, .value, none, none⟩, ⟨"operand", .string, false, none, .value, none, some "syn.node"⟩, ⟨"language", .string, false, some ["python", "javascript", "typescript"], .value, none, none⟩], none⟩,
    ⟨"pysyn.receiver_write", [⟨"path", .string, false, none, .identity, none, none⟩, ⟨"node", .integer, false, none, .identity, none, none⟩, ⟨"line", .integer, false, none, .value, none, none⟩, ⟨"col", .integer, false, none, .value, none, none⟩, ⟨"end_line", .integer, false, none, .value, none, none⟩, ⟨"end_col", .integer, false, none, .value, none, none⟩, ⟨"write_form", .string, false, some ["attribute_store", "attribute_delete", "attribute_update", "set_by_call", "delete_by_call"], .value, none, none⟩, ⟨"receiver_of", .string, false, some ["outside_input", "module_in_input", "class_in_input", "function_in_input"], .value, none, none⟩, ⟨"receiver_qualified", .string, false, none, .value, none, none⟩, ⟨"receiver_told", .string, false, some ["whole", "root_alone"], .value, none, none⟩, ⟨"written_name", .string, true, none, .value, none, none⟩], none⟩,
    ⟨"pysyn.package_imported_unread", [⟨"package", .string, false, none, .identity, none, none⟩, ⟨"imports", .integer, false, none, .value, none, none⟩], none⟩,
    ⟨"pysyn.declared_import_root", [⟨"place", .integer, false, none, .identity, none, none⟩, ⟨"root", .string, false, none, .value, none, none⟩], none⟩,
    ⟨"pysyn.source_file_under_no_app_root", [⟨"path", .string, false, none, .identity, none, none⟩], none⟩,
    ⟨"pysyn.interpreter_file_release", [⟨"file", .string, false, none, .identity, none, none⟩, ⟨"set", .string, false, none, .value, none, none⟩], none⟩]

/-- The file's gap kinds, in its order: each kind one of whose operands carries both construct keys. -/
def gapKinds : List GapKind :=
  []

/-- The operands that carry one of the four operand keys, each key as some text or none. -/
def operandKeys : List OperandKeys :=
  []

/-- The gap constructs the file declares. -/
def gapConstructs : List GapConstruct :=
  [
    ⟨"pysyn.attribute_write_dynamic", ["reader_construct"], .list ["pysyn.import_link", "pysyn.receiver_write", "syn.binding_site", "syn.definition_edge"], ["fact"]⟩,
    ⟨"pysyn.builtin_names_not_handed", ["reader_construct"], .list ["syn.binding_site", "syn.definition_edge"], ["fact"]⟩,
    ⟨"pysyn.builtins_write", ["reader_construct"], .list ["pysyn.receiver_write", "syn.binding_site", "syn.definition_edge"], ["fact", "global"]⟩,
    ⟨"pysyn.cap_reached", ["reader_construct"], .list ["syn.enclosure"], ["file"]⟩,
    ⟨"pysyn.declared_release_not_read", ["reader_construct", "input", "declaration"], .list ["pysyn.declared_interpreter_release"], ["input"]⟩,
    ⟨"pysyn.dunder_all_computed", ["reader_construct"], .list ["pysyn.import_link", "pysyn.receiver_write", "syn.binding_site", "syn.definition_edge"], ["fact"]⟩,
    ⟨"pysyn.file_code_refused", ["reader_construct", "input"], .list ["pysyn.comparison", "pysyn.conditional_expression", "pysyn.import_link", "pysyn.package_imported_unread", "pysyn.receiver_write", "pysyn.scope_declaration", "syn.binding", "syn.binding_site", "syn.call", "syn.call_argument", "syn.class_base", "syn.decorator", "syn.definition", "syn.definition_edge", "syn.dynamic_site", "syn.enclosure", "syn.exit", "syn.import", "syn.import_target", "syn.literal", "syn.node", "syn.parameter", "syn.reference", "syn.scope", "syn.statement"], ["fact", "file"]⟩,
    ⟨"pysyn.file_not_decoded", ["reader_construct"], .list ["pysyn.comparison", "pysyn.conditional_expression", "pysyn.import_link", "pysyn.package_imported_unread", "pysyn.receiver_write", "pysyn.scope_declaration", "syn.binding", "syn.binding_site", "syn.call", "syn.call_argument", "syn.class_base", "syn.decorator", "syn.definition", "syn.definition_edge", "syn.dynamic_site", "syn.enclosure", "syn.exit", "syn.import", "syn.import_target", "syn.literal", "syn.node", "syn.parameter", "syn.reference", "syn.scope", "syn.statement"], ["fact", "file"]⟩,
    ⟨"pysyn.file_not_read", ["reader_construct"], .list ["pysyn.comparison", "pysyn.conditional_expression", "pysyn.import_link", "pysyn.package_imported_unread", "pysyn.receiver_write", "pysyn.scope_declaration", "syn.binding", "syn.binding_site", "syn.call", "syn.call_argument", "syn.class_base", "syn.decorator", "syn.definition", "syn.definition_edge", "syn.dynamic_site", "syn.enclosure", "syn.exit", "syn.import", "syn.import_target", "syn.literal", "syn.node", "syn.parameter", "syn.reference", "syn.scope", "syn.statement"], ["fact", "file"]⟩,
    ⟨"pysyn.file_parse_failed", ["reader_construct", "input"], .list ["pysyn.comparison", "pysyn.conditional_expression", "pysyn.import_link", "pysyn.package_imported_unread", "pysyn.receiver_write", "pysyn.scope_declaration", "syn.binding", "syn.binding_site", "syn.call", "syn.call_argument", "syn.class_base", "syn.decorator", "syn.definition", "syn.definition_edge", "syn.dynamic_site", "syn.enclosure", "syn.exit", "syn.import", "syn.import_target", "syn.literal", "syn.node", "syn.parameter", "syn.reference", "syn.scope", "syn.statement"], ["fact", "file"]⟩,
    ⟨"pysyn.file_path_form", ["reader_construct"], .list ["pysyn.comparison", "pysyn.conditional_expression", "pysyn.import_link", "pysyn.package_imported_unread", "pysyn.receiver_write", "pysyn.scope_declaration", "syn.binding", "syn.binding_count", "syn.binding_site", "syn.call", "syn.call_argument", "syn.class_base", "syn.decorator", "syn.definition", "syn.definition_edge", "syn.dynamic_site", "syn.enclosure", "syn.exit", "syn.import", "syn.import_target", "syn.literal", "syn.node", "syn.parameter", "syn.reference", "syn.scope", "syn.statement"], ["fact", "input"]⟩,
    ⟨"pysyn.file_symbol_table_refused", ["reader_construct", "input"], .list ["pysyn.comparison", "pysyn.conditional_expression", "pysyn.import_link", "pysyn.package_imported_unread", "pysyn.receiver_write", "pysyn.scope_declaration", "syn.binding", "syn.binding_site", "syn.call", "syn.call_argument", "syn.class_base", "syn.decorator", "syn.definition", "syn.definition_edge", "syn.dynamic_site", "syn.enclosure", "syn.exit", "syn.import", "syn.import_target", "syn.literal", "syn.node", "syn.parameter", "syn.reference", "syn.scope", "syn.statement"], ["fact", "file"]⟩,
    ⟨"pysyn.file_under_no_import_root", ["declaration"], .list ["pysyn.import_link", "pysyn.module_name", "pysyn.receiver_write", "syn.binding_site", "syn.definition_edge", "syn.import_target"], ["fact"]⟩,
    ⟨"pysyn.import_by_other_spelling", ["reader_construct", "declaration"], .list ["pysyn.import_link", "pysyn.receiver_write", "syn.binding_site", "syn.definition_edge", "syn.import_target"], ["fact"]⟩,
    ⟨"pysyn.import_cycle", ["reader_construct"], .list ["pysyn.import_link", "pysyn.receiver_write", "syn.binding_site", "syn.definition_edge"], ["fact"]⟩,
    ⟨"pysyn.import_dynamic", ["reader_construct"], .list ["pysyn.import_link", "pysyn.receiver_write", "syn.binding_site", "syn.definition_edge", "syn.import_target"], ["fact", "input"]⟩,
    ⟨"pysyn.import_of_bare_folder", ["reader_construct"], .list ["pysyn.import_link", "pysyn.receiver_write", "syn.binding_site", "syn.definition_edge", "syn.import_target"], ["fact"]⟩,
    ⟨"pysyn.import_of_module_of_input_not_in_folder", ["input", "declaration"], .list ["pysyn.import_link", "pysyn.receiver_write", "syn.binding_site", "syn.definition_edge", "syn.import_target"], ["fact"]⟩,
    ⟨"pysyn.import_of_unread_file_of_input", ["input", "declaration"], .list ["pysyn.import_link", "pysyn.receiver_write", "syn.binding_site", "syn.definition_edge", "syn.import_target"], ["fact"]⟩,
    ⟨"pysyn.import_roots_not_read", ["declaration"], .list ["pysyn.declared_import_root", "pysyn.import_link", "pysyn.module_name", "pysyn.receiver_write", "syn.binding_site", "syn.definition_edge", "syn.import_target"], ["fact", "input"]⟩,
    ⟨"pysyn.import_system_changed", ["reader_construct"], .list ["pysyn.import_link", "pysyn.module_name", "pysyn.receiver_write", "syn.binding_site", "syn.definition_edge", "syn.import_target"], ["fact", "input"]⟩,
    ⟨"pysyn.initialiser_root", ["reader_construct", "input", "declaration"], .list ["pysyn.import_link", "pysyn.module_name", "pysyn.receiver_write", "syn.binding_site", "syn.definition_edge", "syn.import_target"], ["fact", "file"]⟩,
    ⟨"pysyn.interpreter_file_not_read", ["reader_construct", "input"], .list ["pysyn.interpreter_file_release"], ["input"]⟩,
    ⟨"pysyn.module_below_top", ["reader_construct"], .list ["pysyn.import_link", "pysyn.receiver_write", "syn.binding_site", "syn.definition_edge", "syn.import_target"], ["fact"]⟩,
    ⟨"pysyn.module_getattr", ["reader_construct"], .list ["pysyn.import_link", "pysyn.receiver_write", "syn.binding_site", "syn.definition_edge"], ["fact"]⟩,
    ⟨"pysyn.module_own_names_not_handed", ["reader_construct"], .list ["pysyn.receiver_write", "syn.binding_site", "syn.definition_edge"], ["fact"]⟩,
    ⟨"pysyn.module_shadowed", ["reader_construct"], .list ["pysyn.import_link", "pysyn.module_name", "pysyn.receiver_write", "syn.binding_site", "syn.definition_edge", "syn.import_target"], ["fact", "module"]⟩,
    ⟨"pysyn.namespace_write_dynamic", ["reader_construct"], .list ["pysyn.import_link", "pysyn.receiver_write", "syn.binding", "syn.binding_site", "syn.definition_edge"], ["fact", "input", "name_in_scope", "scope"]⟩,
    ⟨"pysyn.nonlocal_unbound", ["reader_construct"], .list ["pysyn.receiver_write", "syn.binding_site", "syn.definition", "syn.definition_edge"], ["fact"]⟩,
    ⟨"pysyn.not_importable_name", ["reader_construct"], .list ["pysyn.import_link", "pysyn.module_name", "pysyn.receiver_write", "syn.binding_site", "syn.definition_edge", "syn.import_target"], ["fact", "file"]⟩,
    ⟨"pysyn.packages_imported_not_whole", ["reader_construct", "input", "declaration"], .list ["pysyn.package_imported_unread"], ["input"]⟩,
    ⟨"pysyn.pinned_package_version_disagrees", ["input", "declaration"], .list ["pysyn.pinned_package"], ["input"]⟩,
    ⟨"pysyn.private_name_read_in_class", ["reader_construct"], .list ["pysyn.import_link", "pysyn.receiver_write", "syn.binding_site", "syn.definition_edge", "syn.import_target"], ["fact"]⟩,
    ⟨"pysyn.relative_import_beyond_top", ["reader_construct"], .list ["pysyn.import_link", "pysyn.receiver_write", "syn.binding_site", "syn.definition_edge", "syn.import_target"], ["fact"]⟩,
    ⟨"pysyn.root_not_text", ["input", "declaration"], .list ["pysyn.import_link", "pysyn.module_name", "pysyn.receiver_write", "pysyn.source_file_under_no_app_root", "syn.binding_site", "syn.definition_edge", "syn.import_target"], ["fact", "input"]⟩,
    ⟨"pysyn.root_reads_no_file", ["input", "declaration"], .list ["pysyn.import_link", "pysyn.module_name", "pysyn.receiver_write", "syn.binding_site", "syn.definition_edge", "syn.import_target"], ["fact", "input"]⟩,
    ⟨"pysyn.roots_read_no_source_file", ["input", "declaration"], .list ["pysyn.comparison", "pysyn.conditional_expression", "pysyn.import_link", "pysyn.package_imported_unread", "pysyn.receiver_write", "pysyn.scope_declaration", "syn.binding", "syn.binding_count", "syn.binding_site", "syn.call", "syn.call_argument", "syn.class_base", "syn.decorator", "syn.definition", "syn.definition_edge", "syn.dynamic_site", "syn.enclosure", "syn.exit", "syn.import", "syn.import_target", "syn.literal", "syn.node", "syn.parameter", "syn.reference", "syn.scope", "syn.statement"], ["input"]⟩,
    ⟨"pysyn.star_import", ["reader_construct"], .list ["pysyn.import_link", "pysyn.receiver_write", "syn.binding", "syn.binding_site", "syn.definition_edge"], ["fact", "scope"]⟩,
    ⟨"pysyn.submodule_bound_from_outside", ["reader_construct"], .list ["pysyn.import_link", "pysyn.receiver_write", "syn.binding", "syn.binding_site", "syn.definition_edge"], ["fact", "name_in_scope", "scope"]⟩,
    ⟨"pysyn.submodule_side_unread", ["reader_construct"], .list ["pysyn.import_link", "pysyn.receiver_write", "syn.binding", "syn.binding_site", "syn.definition_edge"], ["fact", "name_in_scope"]⟩,
    ⟨"pysyn.type_parameter_named_not_local", ["reader_construct"], .list ["pysyn.receiver_write", "syn.binding_site", "syn.definition_edge"], ["fact"]⟩,
    ⟨"pysyn.type_parameters_in_class_body", ["reader_construct"], .list ["pysyn.receiver_write", "syn.binding_site", "syn.definition_edge"], ["fact"]⟩,
    ⟨"pysyn.value_over_bound", ["reader_construct"], .list ["pysyn.import_link", "pysyn.module_name", "pysyn.receiver_write", "pysyn.scope_declaration", "syn.binding", "syn.binding_count", "syn.binding_site", "syn.call", "syn.call_argument", "syn.class_base", "syn.decorator", "syn.definition", "syn.definition_edge", "syn.dynamic_site", "syn.exit", "syn.import", "syn.import_target", "syn.literal", "syn.parameter", "syn.reference", "syn.scope"], ["fact", "input"]⟩,
    ⟨"pysyn.walk_left_out", ["reader_construct"], .list ["pysyn.comparison", "pysyn.conditional_expression", "pysyn.import_link", "pysyn.package_imported_unread", "pysyn.receiver_write", "pysyn.scope_declaration", "syn.binding", "syn.binding_count", "syn.binding_site", "syn.call", "syn.call_argument", "syn.class_base", "syn.decorator", "syn.definition", "syn.definition_edge", "syn.dynamic_site", "syn.enclosure", "syn.exit", "syn.import", "syn.import_target", "syn.literal", "syn.node", "syn.parameter", "syn.reference", "syn.scope", "syn.statement"], ["fact", "input"]⟩]

end Assure.Vocabulary.PysynKind
