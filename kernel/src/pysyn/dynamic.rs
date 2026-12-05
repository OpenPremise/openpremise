//! The dynamic sites' maker: a fact of the kind `syn.dynamic_site` for each place where a source file is written in
//! one of the kind's closed list of forms, made at two steps of the order, and the gap facts that follow from them.
//! It decides nothing.
//!
//! TWO ENTRIES, ONE MODULE. `dynamic_spelling` makes every form whose word does not end `_call`, by spelling alone,
//! and writes at its end the gap on module names (row 12) for those of its sites that ground it. `dynamic_least_set`
//! makes the forms whose word ends `_call`: each such call is a candidate, and every candidate is written as a site,
//! whatever the file defines. A call spelled by one of the eleven listed names, or through any receiver by an
//! attribute whose last part is `import_module`, is a site whatever the file binds that name to. ITS COST: a file
//! that defines its own function by one of those names and calls it reads a site. It then writes the gaps on bindings
//! (row 7), import targets (row 11) and binding sites (row 13) from those sites, the spelled sites' among them. Each
//! form's row and extent is data here; no gap, of this maker's own rows or of another maker's, is read to decide a
//! site, but one: under a gap of the input's extent of the outcome maker's rows (outcome.rs, `input_gap`), which
//! withholds the kind for every file, neither entry writes anything.
//!
//! Each step is one function from what it is handed to the facts it made or a stop; it holds nothing between calls,
//! reads no file, table, rule set or clock, gives no fact an id and no gap its number (the gap kind's numbering
//! operand is not among the values returned), and changes nothing it is handed. A reference operand names the fact it
//! refers to in that kind's own id form, from the path's part of the id as the file's entry gives it and the node.
//! A site's `target` names a `syn.reference` only where the reference maker writes that fact (shape.rs,
//! `written_reference`, which `reference` itself asks) and only where that fact stands in the facts made (shape.rs,
//! `stands`, asked in `site_fact` of the id it builds); elsewhere the operand, nullable in the kind, is null.

#![allow(dead_code)] // no entry calls the makers of this folder yet

use std::collections::BTreeMap;

use super::dynamic_bindings::{self, Binding};
use super::node_index;
use super::outcome;
use super::shape;
use crate::eval::kinds::{KindDecl, KindList, Sort};
use crate::eval::types::Reason;
use crate::json::Value;
use crate::k2::{NodeId, Tree};
use crate::trunk::step::{self, Caps, Handed, Input, Made, Returned, Status, Stop};

/// The two entries' names, each a word of the order's closed list.
pub(crate) const SPELLING: &str = "dynamic_spelling";
pub(crate) const LEAST_SET: &str = "dynamic_least_set";

/// The kind this maker makes.
const KIND: &str = "syn.dynamic_site";
/// The prefix of the file that declares this maker's constructs, and the language word.
const PREFIX: &str = "pysyn";
const LANGUAGE: &str = "python";
/// The cap of a text value, by its id in the caps handed.
const STRING_CAP: &str = "value.string_bytes";
/// The gap kind's operand that the driver numbers; never among the values a step returns.
const NUMBERED_BY_THE_DRIVER: &str = "index";

/// The closed list of forms, as the kind's `form` operand lists them.
const FORMS: [&str; 28] = [
    "exec_call",
    "eval_call",
    "compile_call",
    "namespace_mapping_call",
    "setattr_call",
    "delattr_call",
    "getattr_call",
    "dict_use",
    "import_module_call",
    "dunder_import_call",
    "builtin_name_load",
    "sys_modules_use",
    "sys_path_use",
    "finder_list_use",
    "dunder_path_use",
    "builtins_use",
    "module_getattr_binding",
    "dunder_all_binding",
    "dunder_all_use",
    "attr_method_use",
    "namespace_attr_use",
    "dunder_builtins_use",
    "builtins_import_from",
    "import_door_site",
    "class_maker_site",
    "import_function_import_from",
    "import_door_import_from",
    "builtins_import",
];

/// The names a form ending `_call` is spelled by, each with its form.
const CALL_NAMES: [(&str, &str); 11] = [
    ("exec", "exec_call"),
    ("eval", "eval_call"),
    ("compile", "compile_call"),
    ("globals", "namespace_mapping_call"),
    ("vars", "namespace_mapping_call"),
    ("locals", "namespace_mapping_call"),
    ("setattr", "setattr_call"),
    ("delattr", "delattr_call"),
    ("getattr", "getattr_call"),
    ("import_module", "import_module_call"),
    ("__import__", "dunder_import_call"),
];

/// The import doors, a closed list held as data.
pub(super) const DOORS: [&str; 9] = [
    "reload",
    "spec_from_file_location",
    "module_from_spec",
    "exec_module",
    "load_module",
    "run_module",
    "run_path",
    "addsitedir",
    "extend_path",
];

/// The attributes of `sys` the forms of the module table, the search path and the finder lists are spelled by.
const SYS_ATTRS: [(&str, &str); 4] = [
    ("modules", "sys_modules_use"),
    ("path", "sys_path_use"),
    ("meta_path", "finder_list_use"),
    ("path_hooks", "finder_list_use"),
];

/// The attribute names of the namespace forms and of the attribute-method form.
const NAMESPACE_ATTRS: [&str; 4] = ["__globals__", "f_globals", "f_locals", "f_builtins"];
const ATTR_METHODS: [&str; 2] = ["__setattr__", "__delattr__"];

/// A gap row this maker writes: its number, its construct's word, the kind it withholds.
const ROW_7: (u8, &str, &str) = (7, "namespace_write_dynamic", "syn.binding");
const ROW_11: (u8, &str, &str) = (11, "import_dynamic", "syn.import_target");
const ROW_12: (u8, &str, &str) = (12, "import_system_changed", "pysyn.module_name");
const ROW_13: (u8, &str, &str) = (13, "builtins_write", "syn.binding_site");
const ROW_21: (u8, &str, &str) = (21, "value_over_bound", "syn.dynamic_site");

/// The loaded names whose load grounds row 7 (the names of the code and namespace calls) and row 11 (the import
/// calls'); a load of `setattr`, `delattr` or `getattr` grounds no row of this maker.
const ROW_7_LOADS: [&str; 6] = ["exec", "eval", "compile", "globals", "vars", "locals"];
const ROW_11_LOADS: [&str; 2] = ["__import__", "import_module"];

// What a step may stop on (the shared `Stop`, which names no cause): a closed list, each a fault of ours that cannot
// be. No step stops on a form of the source; for that it writes the fact not known with its gap. (1) A kind of the
// vocabulary list (or a word of its form operand) that this code does not know, or the driver handing it another
// stage's input; (2) an operand its kind does not declare; (3) a count that does not fit its type.

/// One source file as a step reads it from the Python half's input: its path and its tree.
struct SourceFile<'a> {
    path: &'a str,
    tree: &'a Tree,
    /// The checked list, for the one id function.
    kinds: &'a KindList,
    /// Each node's one pre-order index (node_index.rs), by its arena number: the node every fact and id writes.
    index: BTreeMap<u32, u32>,
}

/// The input's files that have a tree, in the order of the input's entries: each entry with a path, its tree reached
/// through the second stage's load by the path. Another stage's input is a stop.
fn source_files<'a>(h: &Handed<'a>) -> Result<Vec<SourceFile<'a>>, Stop> {
    let Input::Py(p) = h.input else { return Err(Stop) };
    let mut out = Vec::new();
    for e in &p.files {
        let Some(path) = e.path.as_deref() else { continue };
        let Some(tree) = p.loaded.view.trees.get(&path.to_string()).and_then(|id| p.loaded.arenas.get(id)) else {
            continue;
        };
        let index = node_index::number(tree).ok_or(Stop)?;
        out.push(SourceFile { path, tree, kinds: h.kinds, index });
    }
    Ok(out)
}

/// A site: its file, its node, its form, the scope it is read in (the node the scope is opened at and its kind's
/// word), and its three optional values; `loaded` is the name a load form loads, read by the gaps' data and written
/// as no operand.
#[derive(Clone, Debug, PartialEq)]
struct Site {
    file: usize,
    node: NodeId,
    form: String,
    scope: (NodeId, &'static str),
    name_literal: Option<String>,
    target: Option<NodeId>,
    callee: Option<String>,
    loaded: Option<String>,
    literal_key: Option<String>,
}

/// The kind this maker makes, as the handed list declares it; its form operand's words must each be a form this
/// code knows.
fn own_kind(kinds: &KindList) -> Result<&KindDecl, Stop> {
    let decl = kinds.files.iter().flat_map(|f| f.kinds.iter()).find(|k| k.id == KIND).ok_or(Stop)?;
    let form = decl.operands.iter().find(|o| o.name == "form").ok_or(Stop)?;
    let words = form.words.as_ref().ok_or(Stop)?;
    if words.iter().any(|w| !FORMS.contains(&w.as_str())) {
        return Err(Stop);
    }
    Ok(decl)
}

/// The one kind of the handed list that carries a construct operand: the gap kind, told by data.
fn gap_kind(kinds: &KindList) -> Result<&KindDecl, Stop> {
    let mut found = kinds.files.iter().flat_map(|f| f.kinds.iter()).filter(|k| {
        k.operands.iter().any(|o| o.construct_kind_operand.is_some() && o.construct_extent_operand.is_some())
    });
    match (found.next(), found.next()) {
        (Some(one), None) => Ok(one),
        _ => Err(Stop),
    }
}

/// The cap of a text value, where it is handed.
fn string_cap(caps: &Caps) -> Option<u64> {
    caps.get(STRING_CAP).copied()
}

/// A fact of `decl` from the values this code gives it, by name, in the kind's declared order: an operand this code
/// gives that the kind does not declare is a stop; an operand the kind declares that this code does not give is null;
/// the gap kind's numbering operand is left out. On a fact that is not known every operand of sort value is null; its
/// identity operands are kept.
fn made(decl: &KindDecl, status: Status, own: Vec<(&str, Value)>) -> Result<Made, Stop> {
    if own.iter().any(|(n, _)| !decl.operands.iter().any(|o| o.name == *n)) {
        return Err(Stop);
    }
    let known = status == Status::Known;
    let mut values = Vec::new();
    for o in &decl.operands {
        if o.name == NUMBERED_BY_THE_DRIVER && decl.id != KIND {
            continue;
        }
        if !known && o.sort == Sort::Value {
            values.push(Value::Null);
            continue;
        }
        let v = own.iter().find(|(n, _)| *n == o.name).map(|(_, v)| v.clone()).unwrap_or(Value::Null);
        values.push(v);
    }
    Ok(Made { kind: decl.id.clone(), status, values })
}

/// A value of a made fact, by its operand's name: its place among its kind's declared operands, the gap kind's
/// numbering operand left out as in `made`.
fn value_of<'a>(kinds: &KindList, m: &'a Made, name: &str) -> Option<&'a Value> {
    let decl = kinds.files.iter().flat_map(|f| f.kinds.iter()).find(|k| k.id == m.kind)?;
    let place = decl
        .operands
        .iter()
        .filter(|o| !(o.name == NUMBERED_BY_THE_DRIVER && decl.id != KIND))
        .position(|o| o.name == name)?;
    m.values.get(place)
}

fn text(s: &str) -> Value {
    Value::Str(s.to_string())
}

fn text_or_null(s: Option<String>) -> Value {
    s.map(Value::Str).unwrap_or(Value::Null)
}

/// The ids of the facts a reference operand names, each the id the driver gives it over its identity operands.
/// Where the one id function stops, so does the step.
fn scope_id(f: &SourceFile, s: (NodeId, &str)) -> Result<String, Stop> {
    step::fact_id(f.kinds, "syn.scope", &[text(f.path), pre(f, s.0)?, text(s.1)])
}

fn site_id(f: &SourceFile, n: NodeId) -> Result<String, Stop> {
    step::fact_id(f.kinds, KIND, &[text(f.path), pre(f, n)?])
}

fn reference_id(f: &SourceFile, n: NodeId) -> Result<String, Stop> {
    step::fact_id(f.kinds, "syn.reference", &[text(f.path), pre(f, n)?])
}

/// A node's pre-order index in its file, as a value; the stop where the index has no such node.
fn pre(f: &SourceFile, n: NodeId) -> Result<Value, Stop> {
    f.index.get(&n.0).map(|i| Value::Int(i.to_string())).ok_or(Stop)
}

/// Whether a node is the callee of a call.
fn is_callee(t: &Tree, n: NodeId) -> bool {
    t.parent(n).is_some_and(|p| t.ty(p) == "Call" && t.node(p, "func") == Some(n))
}

/// Whether a Name is read (its ctx Load).
fn is_load(t: &Tree, n: NodeId) -> bool {
    t.node(n, "ctx").is_some_and(|c| t.ty(c) == "Load")
}

/// The last name a callee is spelled by: a Name's own, an attribute chain's last part.
fn last_name(t: &Tree, f: NodeId) -> Option<&str> {
    match t.ty(f) {
        "Name" => t.str_of(f, "id"),
        "Attribute" => t.str_of(f, "attr"),
        _ => None,
    }
}

/// A text constant's value.
fn str_constant(t: &Tree, n: Option<NodeId>) -> Option<String> {
    let n = n?;
    if t.ty(n) != "Constant" {
        return None;
    }
    t.str_of(n, "value").map(str::to_string)
}

/// Three arguments, read as three positional arguments; a starred or double-starred argument counted as may-be
/// three.
fn may_be_three(t: &Tree, call: NodeId) -> bool {
    let args = t.list(call, "args");
    let plain = args.iter().filter(|&&a| t.ty(a) != "Starred").count();
    let starred = args.iter().any(|&a| t.ty(a) == "Starred")
        || t.list(call, "keywords").iter().any(|&k| t.str_of(k, "arg").is_none());
    plain == 3 || (starred && plain <= 3)
}

/// A binding of `__all__` to a literal list or tuple of text: an assignment's direct target whose value is such a
/// literal.
fn literal_export_list(t: &Tree, b: &Binding) -> bool {
    let p = match t.parent(b.node) {
        Some(p) => p,
        None => return false,
    };
    let value = match t.ty(p) {
        "Assign" if t.list(p, "targets").contains(&b.node) => t.node(p, "value"),
        "AnnAssign" if t.node(p, "target") == Some(b.node) => t.node(p, "value"),
        _ => None,
    };
    match value {
        Some(v) if t.is(v, &["List", "Tuple"]) => {
            t.list(v, "elts").iter().all(|&e| str_constant(t, Some(e)).is_some())
        }
        _ => false,
    }
}

/// The names a file binds by `import sys as <name>`, each once: the attribute `modules` read on such a name is the
/// module table's form as it is on `sys` itself (the other attributes of `SYS_ATTRS` are read on `sys` alone, as
/// before). ITS COST: a name the file binds so and binds otherwise too reads the form wherever its `modules` is
/// read, whichever binding the read reaches; the form is a site, which only withholds.
fn sys_aliases(t: &Tree) -> Vec<String> {
    let mut out: Vec<String> = Vec::new();
    for n in dynamic_bindings::every_node(t) {
        if t.ty(n) != "alias" || !t.parent(n).is_some_and(|p| t.ty(p) == "Import") || t.str_of(n, "name") != Some("sys") {
            continue;
        }
        if let Some(a) = t.str_of(n, "asname") {
            if a != "sys" && !out.iter().any(|o| o == a) {
                out.push(a.to_string());
            }
        }
    }
    out
}

/// The form a node is written in by spelling alone, where it is one, with the name a load form loads. `sys_names`
/// are the names other than `sys` the file binds by `import sys as <name>` (`sys_aliases`).
fn spelled_form<'t>(t: &'t Tree, n: NodeId, sys_names: &[String]) -> Option<(&'t str, Option<String>)> {
    match t.ty(n) {
        "Name" => {
            let id = t.str_of(n, "id")?;
            if is_load(t, n) && !is_callee(t, n) {
                if CALL_NAMES.iter().any(|(c, _)| *c == id) {
                    return Some(("builtin_name_load", Some(id.to_string())));
                }
                if DOORS.contains(&id) {
                    return Some(("import_door_site", None));
                }
            }
            match id {
                "__path__" => Some(("dunder_path_use", None)),
                "builtins" => Some(("builtins_use", None)),
                "__builtins__" => Some(("dunder_builtins_use", None)),
                "__all__" => Some(("dunder_all_use", None)),
                _ => None,
            }
        }
        "Attribute" => {
            let attr = t.str_of(n, "attr")?;
            let on_sys = t.node(n, "value").is_some_and(|v| {
                t.ty(v) == "Name"
                    && t.str_of(v, "id").is_some_and(|id| id == "sys" || (attr == "modules" && sys_names.iter().any(|a| a == id)))
            });
            if on_sys {
                if let Some((_, form)) = SYS_ATTRS.iter().find(|(a, _)| *a == attr) {
                    return Some((form, None));
                }
            }
            if NAMESPACE_ATTRS.contains(&attr) {
                return Some(("namespace_attr_use", None));
            }
            if ATTR_METHODS.contains(&attr) {
                return Some(("attr_method_use", None));
            }
            match attr {
                "__dict__" => return Some(("dict_use", None)),
                "__path__" => return Some(("dunder_path_use", None)),
                "builtins" => return Some(("builtins_use", None)),
                "__builtins__" => return Some(("dunder_builtins_use", None)),
                "__all__" => return Some(("dunder_all_use", None)),
                _ => {}
            }
            if !is_callee(t, n) {
                if attr == "import_module" {
                    return Some(("builtin_name_load", Some(attr.to_string())));
                }
                if DOORS.contains(&attr) {
                    return Some(("import_door_site", None));
                }
            }
            None
        }
        "Call" => {
            let last = last_name(t, t.node(n, "func")?)?;
            if DOORS.contains(&last) {
                return Some(("import_door_site", None));
            }
            if last == "new_class" || (last == "type" && may_be_three(t, n)) {
                return Some(("class_maker_site", None));
            }
            None
        }
        "ImportFrom" => {
            let top = t.scalar(n, "level").is_none_or(|l| matches!(l, Value::Int(s) if s == "0"));
            if top && t.str_of(n, "module") == Some("builtins") {
                return Some(("builtins_import_from", None));
            }
            None
        }
        "alias" => {
            let p = t.parent(n)?;
            let name = t.str_of(n, "name")?;
            if t.ty(p) == "Import" {
                if name == "builtins" || name.starts_with("builtins.") {
                    return Some(("builtins_import", None));
                }
                return None;
            }
            if t.ty(p) != "ImportFrom" || t.str_of(p, "module") == Some("builtins") {
                return None;
            }
            // `from sys import modules` binds the module table's own object to a name
            let top = t.scalar(p, "level").is_none_or(|l| matches!(l, Value::Int(s) if s == "0"));
            if top && t.str_of(p, "module") == Some("sys") && name == "modules" {
                return Some(("sys_modules_use", None));
            }
            if name == "import_module" {
                return Some(("import_function_import_from", None));
            }
            if DOORS.contains(&name) {
                return Some(("import_door_import_from", None));
            }
            if name == "builtins" || t.str_of(n, "asname") == Some("builtins") {
                return Some(("builtins_use", None));
            }
            None
        }
        _ => None,
    }
}

fn site(t: &Tree, file: usize, node: NodeId, form: &str, loaded: Option<String>) -> Site {
    Site {
        file,
        node,
        form: form.to_string(),
        scope: dynamic_bindings::site_scope(t, node),
        name_literal: None,
        target: None,
        callee: None,
        loaded,
        literal_key: None,
    }
}

/// The sites of one file made by spelling alone, in the order of the tree's node numbers. A node is written in one
/// form at most: the module's bindings of `__getattr__` and `__all__` first, then each node's spelling.
fn spelled_sites(t: &Tree, file: usize) -> Vec<Site> {
    let mut out: Vec<Site> = Vec::new();
    let mut first_export_list = true;
    let sys_names = sys_aliases(t);
    for b in dynamic_bindings::bindings(t) {
        if b.scope.0 != 0 {
            continue;
        }
        if b.name == "__getattr__" {
            out.push(site(t, file, b.node, "module_getattr_binding", None));
        }
        if b.name == "__all__" {
            if !(first_export_list && literal_export_list(t, &b)) {
                out.push(site(t, file, b.node, "dunder_all_binding", None));
            }
            first_export_list = false;
        }
    }
    for n in dynamic_bindings::every_node(t) {
        if out.iter().any(|s| s.node == n) {
            continue;
        }
        if let Some((form, loaded)) = spelled_form(t, n, &sys_names) {
            out.push(site(t, file, n, form, loaded));
        }
    }
    out.sort_by_key(|s| s.node);
    out
}

/// The candidates of one file: each call of a form whose word ends `_call`, by the name its callee is spelled by (a
/// Name, or for `import_module` the last part of a chain too), with its literal name, its object argument where that
/// is a chain the reference maker writes a fact of (whether that fact stands is asked where its id is built,
/// `site_fact`), and, for a namespace mapping read by a literal subscript, that key.
fn candidates(f: &SourceFile, file: usize) -> Vec<Site> {
    let t = f.tree;
    let mut out = Vec::new();
    for n in dynamic_bindings::every_node(t) {
        if t.ty(n) != "Call" {
            continue;
        }
        let func = match t.node(n, "func") {
            Some(func) => func,
            None => continue,
        };
        let name = match t.ty(func) {
            "Name" => t.str_of(func, "id"),
            "Attribute" => t.str_of(func, "attr").filter(|a| *a == "import_module"),
            _ => None,
        };
        let (callee, form) = match name.and_then(|x| CALL_NAMES.iter().find(|(c, _)| *c == x)) {
            Some(pair) => *pair,
            None => continue,
        };
        let args = t.list(n, "args");
        let mut s = site(t, file, n, form, None);
        s.callee = Some(callee.to_string());
        match form {
            "setattr_call" | "delattr_call" | "getattr_call" => {
                s.name_literal = str_constant(t, args.get(1).copied());
                // the object argument names a reference only where the reference maker writes one of that node
                // (shape.rs, `written_reference`, the one answer `reference` itself asks): an Attribute whose root
                // is a call, a subscript or another node, read, is no fact, and the target is then null
                s.target = args
                    .first()
                    .copied()
                    .filter(|&a| t.is(a, &["Name", "Attribute"]) && shape::written_reference(t, a).is_some());
            }
            "import_module_call" | "dunder_import_call" => {
                s.name_literal = str_constant(t, args.first().copied());
            }
            "namespace_mapping_call" => {
                s.literal_key = t
                    .parent(n)
                    .filter(|&p| t.ty(p) == "Subscript" && t.node(p, "value") == Some(n))
                    .and_then(|p| str_constant(t, t.node(p, "slice")));
            }
            _ => {}
        }
        out.push(s);
    }
    out
}

/// The scope a site's row 7 gap withholds at, with its extent: a namespace mapping of `globals` the module's, every
/// other the call's own; beside a class body more gaps withhold that body's scope too (`step_4_gaps`).
fn row_7_scope(s: &Site) -> (NodeId, &'static str) {
    if s.callee.as_deref() == Some("globals") { (NodeId(0), "module") } else { s.scope }
}

/// A site's fact, with row 21's gap where a value is past its bound or one the type cannot carry: the fact is then
/// written not known, that value null. Its `target` names the reference only where the id built for the node stands
/// among the reference facts made (`refs`, built once per run; shape.rs, `stands`); elsewhere it is null.
fn site_fact(
    decl: &KindDecl,
    gap: &KindDecl,
    f: &SourceFile,
    s: &Site,
    cap: Option<u64>,
    refs: &shape::FactIds,
) -> Result<Vec<Made>, Stop> {
    let over = |v: &Option<String>| match (v, cap) {
        (Some(x), Some(c)) => u64::try_from(x.len()).map_or(true, |n| n > c),
        _ => false,
    };
    let literal_over = over(&s.name_literal);
    let callee_over = over(&s.callee);
    let pos = f.tree.pos(s.node);
    let at = |i: usize| pos.and_then(|p| p.get(i).copied()).map(|x| Value::Int(x.to_string())).unwrap_or(Value::Null);
    let known = !literal_over && !callee_over && pos.is_some();
    let status = if known {
        Status::Known
    } else if pos.is_some() {
        Status::Uncertain(Reason::BoundExhausted)
    } else {
        Status::Uncertain(Reason::Unsupported)
    };
    let fact = made(
        decl,
        status,
        vec![
            ("path", text(f.path)),
            ("node", pre(f, s.node)?),
            ("line", at(0)),
            ("col", at(1)),
            ("end_line", at(2)),
            ("end_col", at(3)),
            ("scope", text(&scope_id(f, s.scope)?)),
            ("form", text(&s.form)),
            ("name_literal", if literal_over { Value::Null } else { text_or_null(s.name_literal.clone()) }),
            // the id is built here, and here alone asked whether its fact stands (shape.rs, `stands`)
            (
                "target",
                text_or_null(s.target.map(|n| reference_id(f, n)).transpose()?.filter(|id| shape::stands(refs, id))),
            ),
            ("callee", if callee_over { Value::Null } else { text_or_null(s.callee.clone()) }),
            ("language", text(LANGUAGE)),
        ],
    )?;
    let mut out = vec![fact];
    if !known {
        let (reason, bound) = if pos.is_some() { ("bound_exhausted", Some(STRING_CAP)) } else { ("unsupported", None) };
        out.push(gap_fact(gap, f, s, ROW_21, "fact", None, None, reason, bound)?);
    }
    Ok(out)
}

/// A gap of one of this maker's rows, at its ground's place; the ground is the site, named by its id.
#[allow(clippy::too_many_arguments)]
fn gap_fact(
    gap: &KindDecl,
    f: &SourceFile,
    s: &Site,
    row: (u8, &str, &str),
    extent: &str,
    scope: Option<(NodeId, &'static str)>,
    name: Option<String>,
    reason: &str,
    cap: Option<&str>,
) -> Result<Made, Stop> {
    let pos = f.tree.pos(s.node);
    let at = |i: usize| pos.and_then(|p| p.get(i).copied()).map(|x| Value::Int(x.to_string())).unwrap_or(Value::Null);
    let (_, word, withheld) = row;
    made(
        gap,
        Status::Known,
        vec![
            ("path", text(f.path)),
            ("node", pre(f, s.node)?),
            ("line", at(0)),
            ("col", at(1)),
            ("end_line", at(2)),
            ("end_col", at(3)),
            ("construct", Value::Str(format!("{PREFIX}.{word}"))),
            ("withholds_kind", text(withheld)),
            ("extent", text(extent)),
            ("withholds_scope", text_or_null(scope.map(|x| scope_id(f, x)).transpose()?)),
            ("withholds_name", text_or_null(name)),
            ("withholds_fact", if row.0 == ROW_21.0 { text(&site_id(f, s.node)?) } else { Value::Null }),
            ("cap", text_or_null(cap.map(str::to_string))),
            ("met_by_kind", text(KIND)),
            ("met_by", text(&site_id(f, s.node)?)),
            ("gap_reason", text(reason)),
            ("language", text(LANGUAGE)),
        ],
    )
}

/// The gaps of rows 7, 11 and 13 a site grounds, from its form's row and extent as data. A gap whose extent names a
/// scope is written once for each scope it withholds: its own, and, for a site in the own parts of a definition with
/// type parameters whose enclosing scope is a class body, the class body's scope too, and, for a site in a lambda or
/// a comprehension written in those parts, the scope opened for the part as well (`scopes_beside`), one gap fact for
/// each, since code in the scopes opened there reaches the class body's names.
fn step_4_gaps(gap: &KindDecl, f: &SourceFile, s: &Site) -> Result<Vec<Made>, Stop> {
    let u = "unsupported";
    let loaded = s.loaded.as_deref().unwrap_or("");
    let mut out = Vec::new();
    let beside = dynamic_bindings::scopes_beside(f.tree, s.node);
    let scopes = |own: (NodeId, &'static str)| {
        let mut all = vec![own];
        for c in &beside {
            if !all.contains(c) {
                all.push(*c);
            }
        }
        all
    };
    match s.form.as_str() {
        "exec_call" | "eval_call" | "compile_call" => {
            for at in scopes(s.scope) {
                out.push(gap_fact(gap, f, s, ROW_7, "scope", Some(at), None, u, None)?);
            }
        }
        "namespace_mapping_call" => {
            for at in scopes(row_7_scope(s)) {
                out.push(match &s.literal_key {
                    Some(k) => gap_fact(gap, f, s, ROW_7, "name_in_scope", Some(at), Some(k.clone()), u, None)?,
                    None => gap_fact(gap, f, s, ROW_7, "scope", Some(at), None, u, None)?,
                });
            }
        }
        "builtin_name_load" if ROW_7_LOADS.contains(&loaded) => {
            out.push(gap_fact(gap, f, s, ROW_7, "input", None, None, u, None)?);
        }
        "builtin_name_load" if ROW_11_LOADS.contains(&loaded) => {
            out.push(gap_fact(gap, f, s, ROW_11, "input", None, None, u, None)?);
        }
        "namespace_attr_use" => out.push(gap_fact(gap, f, s, ROW_7, "input", None, None, u, None)?),
        "import_module_call"
        | "dunder_import_call"
        | "sys_modules_use"
        | "import_door_site"
        | "import_function_import_from"
        | "import_door_import_from" => out.push(gap_fact(gap, f, s, ROW_11, "input", None, None, u, None)?),
        "builtins_use" | "dunder_builtins_use" | "builtins_import_from" | "builtins_import" => {
            out.push(gap_fact(gap, f, s, ROW_13, "global", None, None, u, None)?);
        }
        _ => {}
    }
    Ok(out)
}

/// Whether a spelled form grounds row 12, written at the end of the spelled forms' step.
fn grounds_row_12(form: &str) -> bool {
    matches!(
        form,
        "sys_modules_use"
            | "sys_path_use"
            | "finder_list_use"
            | "dunder_path_use"
            | "import_door_site"
            | "import_door_import_from"
    )
}

/// THE FIRST ENTRY, `dynamic_spelling`: every site of a form made by spelling alone, in each file's node order, then
/// row 12's gap for each that grounds it and row 21's for each value past its bound.
pub fn dynamic_spelling(h: &Handed) -> Returned {
    let decl = own_kind(h.kinds)?;
    let gap = gap_kind(h.kinds)?;
    if outcome::input_gap(h.kinds, h.made).is_some() {
        return Ok(Vec::new());
    }
    let cap = string_cap(h.caps);
    let files = source_files(h)?;
    let mut facts = Vec::new();
    let mut gaps = Vec::new();
    // the spelled forms carry no target: the set of reference ids this entry asks is empty, and none is built
    let refs = shape::FactIds::default();
    for (i, f) in files.iter().enumerate() {
        for s in spelled_sites(f.tree, i) {
            let mut made = site_fact(decl, gap, f, &s, cap, &refs)?.into_iter();
            facts.extend(made.next());
            gaps.extend(made);
            if grounds_row_12(&s.form) {
                gaps.push(gap_fact(gap, f, &s, ROW_12, "input", None, None, "unsupported", None)?);
            }
        }
    }
    facts.extend(gaps);
    Ok(facts)
}

/// The paths of the input's source files in which this maker's own two finders meet a site (`spelled_sites`, the
/// first entry's, and `candidates`, the second's: a namespace write by a computed key among them), each once: for a
/// maker that stands before the second entry and must not read a file's bindings as whole where a dynamic spelling
/// stands in it. It writes no fact and reads no fact.
pub(super) fn spelled_in(h: &Handed) -> Result<std::collections::BTreeSet<String>, Stop> {
    let mut out = std::collections::BTreeSet::new();
    for (i, f) in source_files(h)?.iter().enumerate() {
        if !spelled_sites(f.tree, i).is_empty() || !candidates(f, i).is_empty() {
            out.insert(f.path.to_string());
        }
    }
    Ok(out)
}

/// The sites the first entry made, read back from the facts handed: each by its file's path and its node, its load
/// name read again from the tree by the same spelling.
fn spelled_back(h: &Handed, files: &[SourceFile]) -> Result<Vec<Site>, Stop> {
    let mut out = Vec::new();
    for m in h.made.iter().filter(|m| m.kind == KIND) {
        let form = value_of(h.kinds, m, "form").and_then(Value::as_str).unwrap_or("");
        if form.ends_with("_call") {
            continue;
        }
        let path = value_of(h.kinds, m, "path").and_then(Value::as_str).unwrap_or("");
        let file = match files.iter().position(|f| f.path == path) {
            Some(i) => i,
            None => continue,
        };
        let at = match value_of(h.kinds, m, "node") {
            Some(Value::Int(s)) => s.parse::<u32>().map_err(|_| Stop)?,
            _ => return Err(Stop),
        };
        let (t, index) = match files.get(file) {
            Some(f) => (f.tree, &f.index),
            None => continue,
        };
        // the node is written as its pre-order index: the arena node of that index
        let node = index.iter().find(|(_, p)| **p == at).map(|(a, _)| NodeId(*a)).ok_or(Stop)?;
        let loaded = spelled_form(t, node, &sys_aliases(t)).and_then(|(_, l)| l);
        out.push(site(t, file, node, form, loaded));
    }
    Ok(out)
}

/// THE SECOND ENTRY, `dynamic_least_set`: every candidate is a site, in candidate order (the entry keeps its word of
/// the order; no lookup narrows the set); then rows 7 and 11's gaps of those sites, and rows 7, 11 and 13's of the
/// spelled sites; and row 21's for each value past its bound.
pub fn dynamic_least_set(h: &Handed) -> Returned {
    let decl = own_kind(h.kinds)?;
    let gap = gap_kind(h.kinds)?;
    if outcome::input_gap(h.kinds, h.made).is_some() {
        return Ok(Vec::new());
    }
    let cap = string_cap(h.caps);
    let files = source_files(h)?;
    let spelled = spelled_back(h, &files)?;
    let mut facts = Vec::new();
    let mut gaps = Vec::new();
    // the reference facts made, by id, once for this run: a site's target names one only where it stands
    let refs = shape::FactIds::of(h.kinds, h.made, "syn.reference");
    for (i, f) in files.iter().enumerate() {
        for c in candidates(f, i) {
            let mut made = site_fact(decl, gap, f, &c, cap, &refs)?.into_iter();
            facts.extend(made.next());
            gaps.extend(made);
            gaps.extend(step_4_gaps(gap, f, &c)?);
        }
    }
    for s in &spelled {
        if let Some(f) = files.get(s.file) {
            gaps.extend(step_4_gaps(gap, f, s)?);
        }
    }
    facts.extend(gaps);
    Ok(facts)
}
