//! The scopes maker: over each Python file's tree, the scope facts (`syn.scope`), the scope-declaration facts
//! (`pysyn.scope_declaration`) and the definition facts (`syn.definition`), and the value-over-bound gap for those
//! three kinds, and the gap of a definition declared nonlocal whose name no read scope's function binds
//! (`nonlocal_unbound`). It decides nothing: it reads the tree and writes what it holds.
//!
//! - The node index is the pre-order index in the file's tree, by a walk of this module's own: the root 0, each
//!   node's children in `_fields` order, every node counted, the context and operator nodes among them. The arena's
//!   own numbering is breadth first, and no arena number leaves this module.
//! - One input has one `global` scope, its place null, the parent of every file's module scope; under a gap of the
//!   input's extent of the outcome maker's rows (outcome.rs, `input_gap`), which withholds the three kinds for every
//!   file, it writes no fact at all, that scope's included. Every other scope is
//!   one block of the language at a node, listed as `symtable` lists its tables; list, set and dict comprehensions
//!   are scopes of their own (the kind states the language, not the interpreter's inlining). A type variable with a
//!   bound and a default opens two scopes at its one node. The annotation scope of a function body's own annotated
//!   statements stands at the first such statement, since the function's node holds its signature's annotation
//!   scope.
//! - A made fact is its kind, its status and its operands' values in the kind's declared order, as the handed list
//!   declares them (trunk/step.rs, `Made`). It carries no id of its own; a reference to another fact is written as
//!   the id the driver gives that fact, over its identity operands' values (trunk/step.rs, `fact_id`), the one
//!   `global` scope's as any other. A fact not known carries its reason. A gap carries no index: the driver
//!   numbers the gaps once over the finished document.
//! - A file is read where it is a source row under a declared root, not skipped, whose path ends `.py` and whose
//!   tree the arenas hold; each path's facts are its own, so two paths of equal bytes each have their facts. A file
//!   without a tree is the unit before's, which writes its gap.
//! - The output's order follows the source rows' order, then each tree's walk; no map is iterated.
//! - A definition's `returns_annotated` is read from the def's own node alone: true where its `returns` field holds
//!   a node, whatever its form; false for a def without one, a class and a lambda.
//! - It holds no state between calls, reads no file and no clock, and calls nothing of the evaluator.

use std::collections::BTreeMap;

use super::outcome;
use crate::eval::kinds::{KindList, Sort};
use crate::eval::types::Reason;
use crate::json::Value;
use crate::k2::{NodeId, Tree, TreeId};
use crate::trunk::step::{self, Handed, Input, Made, Returned, Status, Stop};

/// The kinds this maker writes, and the gap kind.
const SCOPE: &str = "syn.scope";
const DECLARATION: &str = "pysyn.scope_declaration";
const DEFINITION: &str = "syn.definition";
const GAP: &str = "syn.gap";

/// Row 21's construct, spelled as the gap rows' data gives it under Python's prefix.
const CONSTRUCT: &str = "pysyn.value_over_bound";

/// The construct of a definition declared nonlocal whose name no read scope's function binds.
const NONLOCAL_UNBOUND: &str = "pysyn.nonlocal_unbound";

/// The cap a name over the bound names: an id of the evaluator's caps file; its figure in bytes is the handed caps'.
const CAP: &str = "value.string_bytes";

/// The language word of every fact this maker writes.
const LANGUAGE: &str = "python";

// The maker's closed list of stops (`Stop`), each a fault of ours that cannot be: a kind the maker writes is not in
// the handed list, or the list declares for it an operand the maker's code does not know; the maker fills an operand
// its kind does not declare; a count does not fit its type; the caps handed hold no figure for the cap it names; a
// source row it reads has no per-file entry of its path in the input; another stage's input handed.

/// One scope of one file, as the walk finds it.
struct Scope {
    /// The node the scope stands at; none for `global`.
    node: Option<NodeId>,
    kind: &'static str,
    name: Option<String>,
    parent: Option<usize>,
    /// The definition's node the scope belongs to.
    owner: Option<NodeId>,
}

/// One declaration, as the walk finds it.
struct Declaration {
    node: NodeId,
    scope: usize,
    name: String,
    form: &'static str,
    index: usize,
}

/// One definition, as the walk finds it.
struct Definition {
    node: NodeId,
    kind: &'static str,
    written_in: usize,
    opens: usize,
}

/// What the walk of one file finds.
struct Found {
    scopes: Vec<Scope>,
    declarations: Vec<Declaration>,
    definitions: Vec<Definition>,
    /// The scopes that hold a yield, and those that hold an await, of their own.
    yields: Vec<usize>,
    awaits: Vec<usize>,
    /// Each block's annotation scope for its own annotated statements, by the block's scope.
    annotations: BTreeMap<usize, usize>,
}

/// The step: every fact of the three kinds, and row 21's gaps, over the handed input. `kinds` is the checked
/// vocabulary list handed with it; of the facts of the steps before (`made`) this step reads one thing alone, the
/// outcome maker's gap of the input's extent (outcome.rs, `input_gap`), under which it writes nothing.
pub fn scopes(given: &Handed) -> Returned {
    let p = match given.input {
        Input::Py(p) => p,
        _ => return Err(Stop),
    };
    let input = &p.loaded;
    let kinds = given.kinds;
    let max = given.caps.get(CAP).copied().ok_or(Stop)?;
    // under a gap of the input's extent of the outcome maker's rows, which withholds all three kinds for every file:
    // no fact, the `global` scope's included
    if outcome::input_gap(kinds, given.made).is_some() {
        return Ok(Vec::new());
    }
    let mut out: Vec<Made> = Vec::new();
    let global = vec![
        ("path", Value::Null),
        ("node", Value::Null),
        ("line", Value::Null),
        ("col", Value::Null),
        ("end_line", Value::Null),
        ("end_col", Value::Null),
        ("scope_kind", text("global")),
        ("name", Value::Null),
        ("parent", Value::Null),
        ("owner", Value::Null),
        ("language", text(LANGUAGE)),
    ];
    out.push(made(kinds, SCOPE, Status::Known, global)?);
    for row in &input.sources.rows {
        if !row.in_root || row.skipped || !row.path.ends_with(".py") {
            continue;
        }
        let Some(digest) = &row.sha256 else { continue };
        let tree = match input.arenas.get(&TreeId(digest.clone())) {
            Some(t) => t,
            None => continue,
        };
        p.files.iter().find(|f| f.path.as_deref() == Some(row.path.as_str())).ok_or(Stop)?;
        file(kinds, max, tree, &row.path, &mut out)?;
    }
    Ok(out)
}

/// The pre-order index of every node of a tree, by arena number: root 0, children in `_fields` order. The walk is a
/// stack of nodes still to number, bounded by the tree's nodes, each pushed once.
fn preorder(tree: &Tree) -> Result<BTreeMap<NodeId, i64>, Stop> {
    let mut index: BTreeMap<NodeId, i64> = BTreeMap::new();
    let mut next: i64 = 0;
    let mut stack: Vec<NodeId> = vec![NodeId(0)];
    while let Some(n) = stack.pop() {
        index.insert(n, next);
        next = next.checked_add(1).ok_or(Stop)?;
        for k in tree.kids(n).iter().rev() {
            stack.push(*k);
        }
    }
    Ok(index)
}

/// A scope's kind for a comprehension's class.
fn comprehension_kind(ty: &str) -> Option<&'static str> {
    match ty {
        "ListComp" | "SetComp" | "DictComp" => Some("comprehension"),
        "GeneratorExp" => Some("generator_expression"),
        _ => None,
    }
}

impl Found {
    fn open(
        &mut self,
        node: NodeId,
        kind: &'static str,
        name: Option<String>,
        parent: usize,
        owner: Option<NodeId>,
    ) -> usize {
        let at = self.scopes.len();
        self.scopes.push(Scope { node: Some(node), kind, name, parent: Some(parent), owner });
        at
    }

    fn kind_of(&self, s: usize) -> &'static str {
        self.scopes.get(s).map(|x| x.kind).unwrap_or("")
    }
}

/// The type parameters' bound and default scopes, each under the type-parameter scope `tp`; the expressions they
/// hold go on the walk's stack.
fn type_params(
    tree: &Tree,
    params: &[NodeId],
    tp: usize,
    owner: Option<NodeId>,
    found: &mut Found,
    stack: &mut Vec<(NodeId, usize)>,
) {
    for p in params {
        if let Some(b) = tree.node(*p, "bound") {
            let s = found.open(*p, "type_parameter_bound", None, tp, owner);
            stack.push((b, s));
        }
        if let Some(d) = tree.node(*p, "default_value") {
            let s = found.open(*p, "type_parameter_default", None, tp, owner);
            stack.push((d, s));
        }
    }
}

/// The walk of one tree: each node with the scope it stands in. The stack holds each node once (a tree has no
/// cycle), so the loop is bounded by the tree's nodes.
fn walk(tree: &Tree, order: &BTreeMap<NodeId, i64>) -> Found {
    let root = NodeId(0);
    let mut found = Found {
        scopes: vec![Scope { node: Some(root), kind: "module", name: None, parent: None, owner: None }],
        declarations: Vec::new(),
        definitions: Vec::new(),
        yields: Vec::new(),
        awaits: Vec::new(),
        annotations: BTreeMap::new(),
    };
    let mut stack: Vec<(NodeId, usize)> = tree.kids(root).iter().rev().map(|k| (*k, 0)).collect();
    while let Some((n, s)) = stack.pop() {
        let ty = tree.ty(n);
        match ty {
            "FunctionDef" | "AsyncFunctionDef" => {
                for d in tree.list(n, "decorator_list") {
                    stack.push((d, s));
                }
                let args = tree.node(n, "args");
                if let Some(a) = args {
                    for d in tree.list(a, "defaults").into_iter().chain(tree.list(a, "kw_defaults")) {
                        stack.push((d, s));
                    }
                }
                let params = tree.list(n, "type_params");
                let base = if params.is_empty() {
                    s
                } else {
                    let tp = found.open(n, "type_parameters", None, s, Some(n));
                    type_params(tree, &params, tp, Some(n), &mut found, &mut stack);
                    tp
                };
                let ann = found.open(n, "annotation", None, base, Some(n));
                if let Some(a) = args {
                    let mut each: Vec<NodeId> = tree.list(a, "posonlyargs");
                    each.extend(tree.list(a, "args"));
                    each.extend(tree.node(a, "vararg"));
                    each.extend(tree.list(a, "kwonlyargs"));
                    each.extend(tree.node(a, "kwarg"));
                    for arg in each {
                        if let Some(x) = tree.node(arg, "annotation") {
                            stack.push((x, ann));
                        }
                    }
                }
                if let Some(r) = tree.node(n, "returns") {
                    stack.push((r, ann));
                }
                let name = tree.str_of(n, "name").map(str::to_string);
                let body = found.open(n, "function", name, base, Some(n));
                for b in tree.list(n, "body").into_iter().rev() {
                    stack.push((b, body));
                }
                found.definitions.push(Definition { node: n, kind: "function", written_in: s, opens: body });
            }
            "Lambda" => {
                if let Some(a) = tree.node(n, "args") {
                    for d in tree.list(a, "defaults").into_iter().chain(tree.list(a, "kw_defaults")) {
                        stack.push((d, s));
                    }
                }
                let body = found.open(n, "lambda", None, s, Some(n));
                if let Some(b) = tree.node(n, "body") {
                    stack.push((b, body));
                }
                found.definitions.push(Definition { node: n, kind: "lambda", written_in: s, opens: body });
            }
            "ClassDef" => {
                for d in tree.list(n, "decorator_list") {
                    stack.push((d, s));
                }
                let params = tree.list(n, "type_params");
                let base = if params.is_empty() {
                    s
                } else {
                    let tp = found.open(n, "type_parameters", None, s, Some(n));
                    type_params(tree, &params, tp, Some(n), &mut found, &mut stack);
                    tp
                };
                for x in tree.list(n, "bases").into_iter().chain(tree.list(n, "keywords")) {
                    stack.push((x, base));
                }
                let name = tree.str_of(n, "name").map(str::to_string);
                let body = found.open(n, "class", name, base, Some(n));
                for b in tree.list(n, "body").into_iter().rev() {
                    stack.push((b, body));
                }
                found.definitions.push(Definition { node: n, kind: "class", written_in: s, opens: body });
            }
            "TypeAlias" => {
                let params = tree.list(n, "type_params");
                let base = if params.is_empty() {
                    s
                } else {
                    let tp = found.open(n, "type_parameters", None, s, None);
                    type_params(tree, &params, tp, None, &mut found, &mut stack);
                    tp
                };
                if let Some(x) = tree.node(n, "name") {
                    stack.push((x, s));
                }
                let value = found.open(n, "type_alias", None, base, None);
                if let Some(v) = tree.node(n, "value") {
                    stack.push((v, value));
                }
            }
            "AnnAssign" => {
                let target = tree.node(n, "target");
                let simple = matches!(tree.scalar(n, "simple"), Some(crate::json::Value::Int(v)) if v == "1");
                let bare = tree.node(n, "value").is_none();
                if let Some(t) = target {
                    if bare && simple && tree.ty(t) == "Name" {
                        if let Some(id) = tree.str_of(t, "id") {
                            found.declarations.push(Declaration {
                                node: n,
                                scope: s,
                                name: id.to_string(),
                                form: "annotation_only",
                                index: 0,
                            });
                        }
                    }
                    stack.push((t, s));
                }
                if let Some(v) = tree.node(n, "value") {
                    stack.push((v, s));
                }
                // the block's annotation scope: at the module's or the class's node, and for a function body at
                // its first annotated statement in the tree's order
                let ann = match found.annotations.get(&s) {
                    Some(a) => *a,
                    None => {
                        let (at, owner) = match found.scopes.get(s) {
                            Some(b) if b.kind == "function" => (n, b.owner),
                            Some(b) => (b.node.unwrap_or(root), b.owner),
                            None => (n, None),
                        };
                        let a = found.open(at, "annotation", None, s, owner);
                        found.annotations.insert(s, a);
                        a
                    }
                };
                if found.kind_of(s) == "function" {
                    let first = found.scopes.get(ann).and_then(|a| a.node).and_then(|a| order.get(&a));
                    if first.is_some_and(|f| order.get(&n).is_some_and(|me| me < f)) {
                        if let Some(a) = found.scopes.get_mut(ann) {
                            a.node = Some(n);
                        }
                    }
                }
                if let Some(x) = tree.node(n, "annotation") {
                    stack.push((x, ann));
                }
            }
            "Global" | "Nonlocal" => {
                let form = if ty == "Global" { "global" } else { "nonlocal" };
                for (i, name) in tree.strs(n, "names").into_iter().enumerate() {
                    found.declarations.push(Declaration { node: n, scope: s, name: name.to_string(), form, index: i });
                }
            }
            _ => {
                if let Some(kind) = comprehension_kind(ty) {
                    let generators = tree.list(n, "generators");
                    let own = found.open(n, kind, None, s, None);
                    for (i, g) in generators.iter().enumerate() {
                        if i == 0 {
                            if let Some(it) = tree.node(*g, "iter") {
                                stack.push((it, s));
                            }
                            if let Some(t) = tree.node(*g, "target") {
                                stack.push((t, own));
                            }
                            for x in tree.list(*g, "ifs") {
                                stack.push((x, own));
                            }
                        } else {
                            stack.push((*g, own));
                        }
                    }
                    for f in ["elt", "key", "value"] {
                        if let Some(x) = tree.node(n, f) {
                            stack.push((x, own));
                        }
                    }
                } else {
                    if ty == "Yield" || ty == "YieldFrom" {
                        found.yields.push(s);
                    }
                    if ty == "Await" {
                        found.awaits.push(s);
                    }
                    for k in tree.kids(n).iter().rev() {
                        stack.push((*k, s));
                    }
                }
            }
        }
    }
    found
}

/// The four place integers of a node, null where it has no position.
fn place(tree: &Tree, n: NodeId) -> [Value; 4] {
    match tree.pos(n) {
        Some([a, b, c, d]) => [int(a), int(b), int(c), int(d)],
        None => [Value::Null, Value::Null, Value::Null, Value::Null],
    }
}

/// An integer operand's value.
fn int(n: i64) -> Value {
    Value::Int(n.to_string())
}

/// A text operand's value.
fn text(s: &str) -> Value {
    Value::Str(s.to_string())
}

/// A name's value: the name, or null with the field's gap where it passes the cap.
fn bounded(name: Option<&str>, max: u64) -> (Value, bool) {
    match name {
        Some(x) if u64::try_from(x.len()).map_or(true, |l| l > max) => (Value::Null, true),
        Some(x) => (text(x), false),
        None => (Value::Null, false),
    }
}

/// The facts of one file, in order: its scopes, its declarations, its definitions, and row 21's gaps.
fn file(kinds: &KindList, max: u64, tree: &Tree, path: &str, out: &mut Vec<Made>) -> Result<(), Stop> {
    let order = preorder(tree)?;
    let found = walk(tree, &order);
    let at = |n: NodeId| order.get(&n).copied();
    let index = |n: NodeId| at(n).map(int).unwrap_or(Value::Null);
    let scope_ref = |s: usize| match found.scopes.get(s).and_then(|x| x.node.and_then(at).map(|i| (i, x.kind))) {
        Some((i, k)) => step::fact_id(kinds, SCOPE, &[text(path), int(i), text(k)]).map(|x| text(&x)),
        None => Ok(Value::Null),
    };
    let global_ref = text(&step::fact_id(kinds, SCOPE, &[Value::Null, Value::Null, text("global")])?);
    let definition_ref = |n: NodeId| match at(n) {
        Some(i) => step::fact_id(kinds, DEFINITION, &[text(path), int(i)]).map(|x| text(&x)),
        None => Ok(Value::Null),
    };
    let mut gaps: Vec<(Value, &'static str, NodeId, Option<&'static str>)> = Vec::new();
    // the definitions declared nonlocal that no read scope binds, and the file's binding forms, found once if needed
    let mut unbound_at: Vec<(Value, NodeId)> = Vec::new();
    let mut binding_forms: Option<Vec<super::binding_forms::Form>> = None;
    for (i, s) in found.scopes.iter().enumerate() {
        let n = s.node.unwrap_or(NodeId(0));
        let [line, col, end_line, end_col] = place(tree, n);
        let (name, over) = bounded(s.name.as_deref(), max);
        let me = scope_ref(i)?;
        if over {
            gaps.push((me.clone(), SCOPE, n, Some("name")));
        }
        let values = vec![
            ("path", text(path)),
            ("node", index(n)),
            ("line", line),
            ("col", col),
            ("end_line", end_line),
            ("end_col", end_col),
            ("scope_kind", text(s.kind)),
            ("name", name),
            ("parent", match s.parent {
                Some(p) => scope_ref(p)?,
                None => global_ref.clone(),
            }),
            ("owner", match s.owner {
                Some(o) => definition_ref(o)?,
                None => Value::Null,
            }),
            ("language", text(LANGUAGE)),
        ];
        out.push(made(kinds, SCOPE, Status::Known, values)?);
    }
    for d in &found.declarations {
        let [line, col, end_line, end_col] = place(tree, d.node);
        let (name, over) = bounded(Some(&d.name), max);
        let place_at = i64::try_from(d.index).map_err(|_| Stop)?;
        let me = match at(d.node) {
            Some(i) => text(&step::fact_id(kinds, DECLARATION, &[text(path), int(i), int(place_at)])?),
            None => Value::Null,
        };
        if over {
            gaps.push((me, DECLARATION, d.node, None));
        }
        let values = vec![
            ("path", text(path)),
            ("node", index(d.node)),
            ("line", line),
            ("col", col),
            ("end_line", end_line),
            ("end_col", end_col),
            ("scope", scope_ref(d.scope)?),
            ("name", name),
            ("form", text(d.form)),
            ("index", int(place_at)),
        ];
        let status = if over { Status::Uncertain(Reason::BoundExhausted) } else { Status::Known };
        out.push(made(kinds, DECLARATION, status, values)?);
    }
    for d in &found.definitions {
        let n = d.node;
        let [line, col, end_line, end_col] = place(tree, n);
        let raw = if d.kind == "lambda" { None } else { tree.str_of(n, "name") };
        let (name, over) = bounded(raw, max);
        let me = definition_ref(n)?;
        if over {
            gaps.push((me, DEFINITION, n, Some("name")));
        }
        // where the name is bound: none for a lambda; the file's module scope where the block declares it global;
        // where the block declares it nonlocal, the nearest enclosing function scope that binds the name, by the
        // binding forms' own rule (a function that itself declares it nonlocal does not bind it and is passed, a
        // class scope is passed), and not known with its gap where none of the read scopes binds it; else the block
        let mut unbound = false;
        let bound_in = match raw {
            None => Value::Null,
            Some(x) => {
                let declared = found.declarations.iter().find(|c| c.scope == d.written_in && c.name == x && c.form != "annotation_only");
                match declared.map(|c| c.form) {
                    Some("global") => scope_ref(0)?,
                    Some(_) => {
                        let forms = binding_forms.get_or_insert_with(|| super::binding_forms::binding_forms(tree, path.ends_with("/__init__.py") || path == "__init__.py"));
                        let home = forms.iter().find(|f| f.node == n && f.via == "nonlocal").map(|f| f.scope);
                        // the binding forms' rule gives the block itself back where no enclosing function binds it
                        let at = home.and_then(|h| {
                            found.scopes.iter().position(|x| x.node == Some(h.node) && x.kind == h.kind && matches!(x.kind, "function" | "lambda"))
                        });
                        match at.filter(|p| *p != d.written_in) {
                            Some(p) => scope_ref(p)?,
                            None => {
                                unbound = true;
                                Value::Null
                            }
                        }
                    }
                    None => scope_ref(d.written_in)?,
                }
            }
        };
        if unbound {
            unbound_at.push((definition_ref(n)?, n));
        }
        let count = |f: &str| i64::try_from(tree.list(n, f).len()).map_err(|_| Stop);
        let annotated = tree.is(n, &["FunctionDef", "AsyncFunctionDef"]) && tree.node(n, "returns").is_some();
        let (decorators, statements, params) =
            if d.kind == "lambda" { (0, 0, 0) } else { (count("decorator_list")?, count("body")?, count("type_params")?) };
        let values = vec![
            ("path", text(path)),
            ("node", index(n)),
            ("line", line),
            ("col", col),
            ("end_line", end_line),
            ("end_col", end_col),
            ("definition_kind", text(d.kind)),
            ("name", name),
            ("bound_in", bound_in),
            ("written_in", scope_ref(d.written_in)?),
            ("opens", scope_ref(d.opens)?),
            ("decorators", int(decorators)),
            ("is_async", Value::Bool(tree.ty(n) == "AsyncFunctionDef")),
            ("is_generator", Value::Bool(found.yields.contains(&d.opens))),
            ("has_await", Value::Bool(found.awaits.contains(&d.opens))),
            ("statements", int(statements)),
            ("type_params", int(params)),
            // a def's own node holds its return annotation, of any form, in its `returns` field; a class and a
            // lambda carry none
            ("returns_annotated", Value::Bool(annotated)),
            ("language", text(LANGUAGE)),
        ];
        let status = if unbound { Status::Uncertain(Reason::Unsupported) } else { Status::Known };
        out.push(made(kinds, DEFINITION, status, values)?);
    }
    for (fact, n) in unbound_at {
        let [line, col, end_line, end_col] = place(tree, n);
        let values = vec![
            ("path", text(path)),
            ("node", index(n)),
            ("line", line),
            ("col", col),
            ("end_line", end_line),
            ("end_col", end_col),
            ("construct", text(NONLOCAL_UNBOUND)),
            ("withholds_kind", text(DEFINITION)),
            ("extent", text("fact")),
            ("withholds_path", Value::Null),
            ("withholds_scope", Value::Null),
            ("origin_scope", Value::Null),
            ("withholds_name", Value::Null),
            ("withholds_fact", fact),
            ("withholds_field", Value::Null),
            ("cap", Value::Null),
            ("met_by_kind", Value::Null),
            ("met_by", Value::Null),
            ("gap_reason", text("unsupported")),
            ("language", text(LANGUAGE)),
        ];
        out.push(made(kinds, GAP, Status::Known, values)?);
    }
    for (fact, kind, n, field) in gaps {
        let [line, col, end_line, end_col] = place(tree, n);
        let values = vec![
            ("path", text(path)),
            ("node", index(n)),
            ("line", line),
            ("col", col),
            ("end_line", end_line),
            ("end_col", end_col),
            ("construct", text(CONSTRUCT)),
            ("withholds_kind", text(kind)),
            ("extent", text("fact")),
            ("withholds_path", Value::Null),
            ("withholds_scope", Value::Null),
            ("origin_scope", Value::Null),
            ("withholds_name", Value::Null),
            ("withholds_fact", fact),
            ("withholds_field", field.map(text).unwrap_or(Value::Null)),
            ("cap", text(CAP)),
            ("met_by_kind", Value::Null),
            ("met_by", Value::Null),
            ("gap_reason", text("bound_exhausted")),
            ("language", text(LANGUAGE)),
        ];
        out.push(made(kinds, GAP, Status::Known, values)?);
    }
    Ok(())
}

/// A made fact with its values in the handed kind's declared order. The gap kind's `index` is the driver's and is
/// left out. A kind the list does not hold, or a declared operand the maker does not fill, is a stop; so is a filled
/// operand the kind does not declare. On a fact that is not known every operand of sort value is null; its identity
/// operands are kept.
fn made(kinds: &KindList, kind: &str, status: Status, values: Vec<(&str, Value)>) -> Result<Made, Stop> {
    let decl = kinds.files.iter().flat_map(|f| f.kinds.iter()).find(|k| k.id == kind).ok_or(Stop)?;
    let known = status == Status::Known;
    let mut ordered: Vec<Value> = Vec::new();
    for o in &decl.operands {
        if kind == GAP && o.name == "index" {
            continue;
        }
        match values.iter().find(|(n, _)| *n == o.name) {
            Some(_) if !known && o.sort == Sort::Value => ordered.push(Value::Null),
            Some((_, v)) => ordered.push(v.clone()),
            None => return Err(Stop),
        }
    }
    if values.iter().any(|(n, _)| !decl.operands.iter().any(|o| o.name == *n)) {
        return Err(Stop);
    }
    Ok(Made { kind: kind.to_string(), status, values: ordered })
}
