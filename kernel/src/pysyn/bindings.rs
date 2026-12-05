//! The bindings' maker: one module, two entries of the order of making.
//!
//! `bindings_source`, at the first step: for each tree, one binding fact for each form the one function of what binds
//! a name gives (binding_forms.rs), in the order the trees were inserted into the second stage's map and, within a
//! tree, in the order of the function's forms; one star import's gap for each import of `*`, withholding every
//! binding of the import's scope; and, at the end of the step, a value's gap for each binding fact written not known
//! because a text of it passes the bound on a string. A fact that a gap of a LATER step covers is still written: the
//! driver leaves it out of the finished document, and only then (a gap made by the fact's own step or by an earlier
//! one leaves it written); so under a gap of the input's extent of the outcome maker's rows (outcome.rs,
//! `input_gap`), which an earlier step makes and which withholds the binding kind for every file, neither entry
//! writes anything.
//!
//! A STOP OF THE FIRST ENTRY: a binding form's node with no position. The snapshot tool writes a position on every
//! node of the classes the forms stand at, so such a node is a fault of ours and nothing a source can be. So the entry
//! writes a binding not known in ONE case only, a text of it past the bound, and always with its gap.
//!
//! `bindings_second_run`, at the end of the import target's step: the gap of a submodule bound from outside (or in
//! its package's initialiser by a spelling that writes no binding of its name there), and the gap of a side binding
//! unread (an import of a package's own submodule, in its initialiser, whose first part meets no read source file),
//! AND NOTHING ELSE. It writes, changes and removes no binding fact: what it computes is a list of gaps alone.
//!
//! THE STATEMENT A BINDING NAMES. A binding's `statement`, nullable in the kind, names the `syn.statement` of its
//! form's statement only where that fact stands in the facts made (shape.rs, `stands`, over the statement ids built
//! once per run); where it does not stand the operand is null.
//!
//! THE SCOPE-WIDE GAP of a submodule bound from outside stands over the module scopes a submodule's import can bind
//! into (a package initialiser's, a file's that writes the bare Name `__path__`), and over every module scope only
//! where an import door, another module's attribute `__path__` or a use of a finder list (`sys.meta_path`,
//! `sys.path_hooks`) can make any module a package: a finder on the finder list can give any name a spec that marks
//! a plain module a package. The construct is a submodule's binding in its parent, and which file an import names
//! under the same grounds is row 12's. A door spelled `reload` is read as a site of `sys.path` is: it finds a module
//! again by its own name, and which file it finds is the import system's question, not this construct's.
//!
//! THE BINDING's TWO NAMES. A binding fact's `name` is the name AS BOUND: a name of the private form inside a class
//! rewritten as the compiler rewrites it (binding_forms.rs, `mangled`); its `written` is the name AS WRITTEN.

use std::collections::BTreeMap;

use super::binding_forms::{self, ScopeAt};
use super::dynamic::DOORS;
use super::node_index;
use super::outcome;
use super::shape;
use crate::eval::kinds::{KindDecl, KindList, Sort};
use crate::eval::types::Reason;
use crate::json::Value;
use crate::k2::{Loaded, NodeId, Tree};
use crate::trunk::step::{self, Handed, Input, Made, Returned, Status, Stop};

const BINDING: &str = "syn.binding";
const SCOPE: &str = "syn.scope";
const STATEMENT: &str = "syn.statement";
const IMPORT: &str = "syn.import";
const IMPORT_TARGET: &str = "syn.import_target";
const MODULE_NAME: &str = "pysyn.module_name";
const SPELLED: &str = "syn.dynamic_site";

/// The constructs this module writes, each its row's construct name under Python's own prefix.
const STAR_IMPORT: &str = "pysyn.star_import";
const SUBMODULE_BOUND_FROM_OUTSIDE: &str = "pysyn.submodule_bound_from_outside";
/// A side binding the import machinery MAY leave where no read text shows it: the first part of a package's own
/// submodule, imported in its initialiser, meets no read source file, so the statement may bind it or raise.
const SUBMODULE_SIDE_UNREAD: &str = "pysyn.submodule_side_unread";
const VALUE_OVER_BOUND: &str = "pysyn.value_over_bound";

/// The evaluator's cap on a string's bytes.
const STRING_BYTES: &str = "value.string_bytes";

/// The forms by spelling that the row of a dynamic import names as its grounds: where any stands, the list of import
/// targets is not whole.
const IMPORT_DYNAMIC_FORMS: [&str; 7] = [
    "import_module_call",
    "dunder_import_call",
    "sys_modules_use",
    "builtin_name_load",
    "import_door_site",
    "import_function_import_from",
    "import_door_import_from",
];

/// The forms of a changed import system, every ground of its row: where one stands, a submodule may be brought from
/// outside a package's own directory, or a module that is no package made into one, so every name of each module
/// scope a submodule's import can bind into is withheld (`submodule_gaps`, its last road, sorts the scopes). A use of
/// a finder list keeps every module scope, as a door does: a finder on the finder list can give any name a spec that
/// marks a plain module a package. A door spelled `reload` sorts as a site of `sys.path`: it finds a module by its
/// own name, and which file it finds is the import system's question, not this construct's.
const FROM_OUTSIDE_FORMS: [&str; 6] = [
    "sys_path_use",
    "finder_list_use",
    "sys_modules_use",
    "dunder_path_use",
    "import_door_site",
    "import_door_import_from",
];

/// The two call forms of a dynamic import, by the callee's spelling.
const IMPORT_CALLEES: [&str; 2] = ["__import__", "import_module"];

/// The gap kind's operand the driver fills once over the finished document; a maker leaves it out.
const NUMBERED_BY_THE_DRIVER: &str = "index";

/// The second stage's load, from the Python half's input; the driver handing another stage's input is a stop.
pub(super) fn loaded<'a>(h: &Handed<'a>) -> Result<&'a Loaded, Stop> {
    match h.input {
        Input::Py(p) => Ok(&p.loaded),
        _ => Err(Stop),
    }
}

/// The kind of the list of that id.
pub(super) fn kind<'a>(kinds: &'a KindList, id: &str) -> Result<&'a KindDecl, Stop> {
    kinds.files.iter().flat_map(|f| f.kinds.iter()).find(|k| k.id == id).ok_or(Stop)
}

/// The one kind of the list that carries a construct operand (an operand with both construct keys), told by data.
pub(super) fn gap_kind(kinds: &KindList) -> Result<&KindDecl, Stop> {
    let mut found = kinds.files.iter().flat_map(|f| f.kinds.iter()).filter(|k| carries_construct(k));
    match (found.next(), found.next()) {
        (Some(one), None) => Ok(one),
        _ => Err(Stop),
    }
}

/// Whether a kind carries a construct operand.
fn carries_construct(k: &KindDecl) -> bool {
    k.operands.iter().any(|o| o.construct_kind_operand.is_some() && o.construct_extent_operand.is_some())
}

/// A handed fact's operand's value by its name, by its kind's declared order (for a gap, every operand but the
/// driver's), where the fact carries it.
pub(super) fn value<'m>(kinds: &KindList, m: &'m Made, name: &str) -> Option<&'m Value> {
    let decl = kinds.files.iter().flat_map(|f| f.kinds.iter()).find(|k| k.id == m.kind)?;
    let gap = carries_construct(decl);
    let at = decl.operands.iter().filter(|o| !(gap && o.name == NUMBERED_BY_THE_DRIVER)).position(|o| o.name == name)?;
    m.values.get(at)
}

/// A handed fact's operand's text, where the fact carries one.
pub(super) fn text<'m>(kinds: &KindList, m: &'m Made, name: &str) -> Option<&'m str> {
    value(kinds, m, name).and_then(Value::as_str)
}

/// A made fact of a kind, its values in the kind's declared order. `given` holds every operand the maker writes,
/// by name. An operand the kind declares that `given` does not hold is a kind the maker's code does not know; an
/// operand of `given` the kind does not declare is the second fault. On a fact that is not known every operand of
/// sort value is null; its identity operands are kept.
pub(super) fn made(kind: &KindDecl, status: Status, given: Vec<(&str, Value)>) -> Result<Made, Stop> {
    if given.iter().any(|(n, _)| !kind.operands.iter().any(|o| o.name == *n)) {
        return Err(Stop);
    }
    let known = status == Status::Known;
    let mut values = Vec::with_capacity(kind.operands.len());
    for o in &kind.operands {
        match given.iter().find(|(n, _)| *n == o.name) {
            Some(_) if !known && o.sort == Sort::Value => values.push(Value::Null),
            Some((_, v)) => values.push(v.clone()),
            None => return Err(Stop),
        }
    }
    Ok(Made { kind: kind.id.clone(), status, values })
}

/// A reference to a fact by its kind and its identity operands: the id the driver gives that fact, over the identity
/// operands' values in the kind's declared order, by the one id function, whose stop is this step's.
fn reference(kinds: &KindList, kind: &KindDecl, identity: &[(&str, Value)]) -> Result<Value, Stop> {
    let mut held: Vec<Value> = Vec::new();
    for o in kind.operands.iter().filter(|o| o.sort == Sort::Identity) {
        match identity.iter().find(|(n, _)| *n == o.name).map(|(_, v)| v) {
            Some(v @ (Value::Str(_) | Value::Int(_))) => held.push(v.clone()),
            _ => return Err(Stop),
        }
    }
    if held.len() != identity.len() {
        return Err(Stop);
    }
    Ok(Value::Str(step::fact_id(kinds, &kind.id, &held)?))
}

/// What a gap fact says, beside its place: its construct, the kind and extent it withholds, the operands that name
/// what it withholds, the cap it names, its ground and its reason. Every operand not given is null.
struct Gap {
    place: Vec<(&'static str, Value)>,
    construct: String,
    withholds: String,
    extent: &'static str,
    named: Vec<(&'static str, Value)>,
    reason: &'static str,
}

/// A gap fact of the gap kind, by the construct operand's keys and the named operands; the driver's operand left out.
fn gap(kind: &KindDecl, g: Gap) -> Result<Made, Stop> {
    let construct = kind.operands.iter().find(|o| o.construct_kind_operand.is_some() && o.construct_extent_operand.is_some());
    let construct = match construct {
        Some(c) => c,
        None => return Err(Stop),
    };
    let mut values = Vec::with_capacity(kind.operands.len());
    for o in &kind.operands {
        if o.name == NUMBERED_BY_THE_DRIVER {
            continue;
        }
        let v = if o.name == construct.name {
            Value::Str(g.construct.clone())
        } else if construct.construct_kind_operand.as_deref() == Some(o.name.as_str()) {
            Value::Str(g.withholds.clone())
        } else if construct.construct_extent_operand.as_deref() == Some(o.name.as_str()) {
            Value::Str(g.extent.to_string())
        } else if o.name == "gap_reason" {
            Value::Str(g.reason.to_string())
        } else if o.name == "language" {
            Value::Str("python".to_string())
        } else if let Some((_, v)) = g.place.iter().chain(g.named.iter()).find(|(n, _)| *n == o.name) {
            v.clone()
        } else {
            Value::Null
        };
        values.push(v);
    }
    for (n, _) in g.place.iter().chain(g.named.iter()) {
        if !kind.operands.iter().any(|o| o.name != NUMBERED_BY_THE_DRIVER && o.name == *n) {
            return Err(Stop);
        }
    }
    Ok(Made { kind: kind.id.clone(), status: Status::Known, values })
}

fn last_part(path: &str) -> &str {
    path.rsplit('/').next().unwrap_or(path)
}

/// A path's folder, empty at the input's top.
fn folder(path: &str) -> &str {
    path.rsplit_once('/').map(|(d, _)| d).unwrap_or("")
}

/// A node's place: the path, the node by the one pre-order index of its file (node_index.rs; the stop where it has
/// none) and its four positions (null where the node has none).
fn place(path: &str, tree: &Tree, index: &BTreeMap<u32, u32>, n: NodeId) -> Result<Vec<(&'static str, Value)>, Stop> {
    let (line, col, end_line, end_col) = match tree.pos(n) {
        Some([a, b, c, d]) => (int(a), int(b), int(c), int(d)),
        None => (Value::Null, Value::Null, Value::Null, Value::Null),
    };
    Ok(vec![
        ("path", Value::Str(path.to_string())),
        ("node", pre(index, n)?),
        ("line", line),
        ("col", col),
        ("end_line", end_line),
        ("end_col", end_col),
    ])
}

/// A node's pre-order index in its file (node_index.rs), as a value; the stop where the index has no such node.
fn pre(index: &BTreeMap<u32, u32>, n: NodeId) -> Result<Value, Stop> {
    index.get(&n.0).map(|i| Value::Int(i.to_string())).ok_or(Stop)
}

fn int(v: i64) -> Value {
    Value::Int(v.to_string())
}

/// A reference to the scope fact of a scope of a file.
pub(super) fn scope_ref(kinds: &KindList, kind: &KindDecl, path: &str, index: &BTreeMap<u32, u32>, s: ScopeAt) -> Result<Value, Stop> {
    reference(
        kinds,
        kind,
        &[
            ("path", Value::Str(path.to_string())),
            ("node", pre(index, s.node)?),
            ("scope_kind", Value::Str(s.kind.to_string())),
        ],
    )
}

/// The module scope of a file: its root, pre-order index 0.
fn module_ref(kinds: &KindList, kind: &KindDecl, path: &str) -> Result<Value, Stop> {
    let root = BTreeMap::from([(0, 0)]);
    scope_ref(kinds, kind, path, &root, ScopeAt { node: NodeId(0), kind: "module" })
}

/// The bound on a string's bytes, where the caps handed with the list carry it.
fn string_bound(h: &Handed<'_>) -> Option<usize> {
    h.caps.get(STRING_BYTES).and_then(|v| usize::try_from(*v).ok())
}

/// THE FIRST ENTRY, at the first step: the binding facts, the star import's gap, and the value's gap at its end.
pub fn bindings_source(h: &Handed<'_>) -> Returned {
    let input = loaded(h)?;
    let binding = kind(h.kinds, BINDING)?;
    let scope = kind(h.kinds, SCOPE)?;
    let statement = kind(h.kinds, STATEMENT)?;
    let gap_kind = gap_kind(h.kinds)?;
    if outcome::input_gap(h.kinds, h.made).is_some() {
        return Ok(Vec::new());
    }
    let bound = string_bound(h);
    let mut out = Vec::new();
    let mut over = Vec::new();
    // the statement facts made, by id, once for this run: a binding's statement names one only where it stands
    let statements = shape::FactIds::of(h.kinds, h.made, STATEMENT);
    for (path, tree_id) in input.view.trees.iter() {
        let tree = match input.arenas.get(tree_id) {
            Some(t) => t,
            None => continue,
        };
        // a path past the bound is an identity no fact of the file can carry: the file's own gap stands for it
        if bound.is_some_and(|b| path.len() > b) {
            continue;
        }
        let package_init = last_part(path) == "__init__.py";
        let index = node_index::number(tree).ok_or(Stop)?;
        for f in binding_forms::binding_forms(tree, package_init) {
            let past = bound.is_some_and(|b| f.name.len() > b || f.written.len() > b);
            let at = place(path, tree, &index, f.node)?;
            // the snapshot tool writes a position on every node a form stands at: none is a fault of ours
            if tree.pos(f.node).is_none() {
                return Err(Stop);
            }
            let text = |s: &str| if past { Value::Null } else { Value::Str(s.to_string()) };
            let statement_ref = match f.statement {
                Some(s) => match reference(
                    h.kinds,
                    statement,
                    &[("path", Value::Str(path.to_string())), ("node", pre(&index, s)?)],
                )? {
                    // named only where that statement fact stands (shape.rs, `stands`)
                    Value::Str(id) if shape::stands(&statements, &id) => Value::Str(id),
                    _ => Value::Null,
                },
                None => Value::Null,
            };
            let mut given = at.clone();
            given.extend([
                ("name", text(&f.name)),
                ("scope", scope_ref(h.kinds, scope, path, &index, f.scope)?),
                ("written_in", scope_ref(h.kinds, scope, path, &index, f.written_in)?),
                ("construct", Value::Str(f.construct.to_string())),
                ("written", text(&f.written)),
                ("statement", statement_ref),
                ("decorated", Value::Bool(f.decorated)),
                ("via", Value::Str(f.via.to_string())),
                ("language", Value::Str("python".to_string())),
            ]);
            let status = if past {
                Status::Uncertain(Reason::BoundExhausted)
            } else {
                Status::Known
            };
            out.push(made(binding, status, given)?);
            if past {
                let fact = reference(
                    h.kinds,
                    binding,
                    &[("path", Value::Str(path.to_string())), ("node", pre(&index, f.node)?)],
                )?;
                over.push(gap(
                    gap_kind,
                    Gap {
                        place: at,
                        construct: VALUE_OVER_BOUND.to_string(),
                        withholds: BINDING.to_string(),
                        extent: "fact",
                        named: vec![("withholds_fact", fact), ("cap", Value::Str(STRING_BYTES.to_string()))],
                        reason: "bound_exhausted",
                    },
                )?);
            }
        }
        for (n, s) in binding_forms::star_imports(tree) {
            out.push(gap(
                gap_kind,
                Gap {
                    place: place(path, tree, &index, n)?,
                    construct: STAR_IMPORT.to_string(),
                    withholds: BINDING.to_string(),
                    extent: "scope",
                    named: vec![("withholds_scope", scope_ref(h.kinds, scope, path, &index, s)?)],
                    reason: "unsupported",
                },
            )?);
        }
    }
    out.extend(over);
    Ok(out)
}

/// THE SECOND ENTRY, at the end of the import target's step: the gaps of a submodule bound from outside (or in its
/// package's initialiser by a spelling that writes no binding of its name there) and of a side binding unread, and
/// nothing else. It reads the
/// entry `bindings_source` names nothing of: no binding fact is read, written, changed or removed.
pub fn bindings_second_run(h: &Handed<'_>) -> Returned {
    let gap_kind = gap_kind(h.kinds)?;
    if outcome::input_gap(h.kinds, h.made).is_some() {
        return Ok(Vec::new());
    }
    let mut out = Vec::new();
    for g in submodule_gaps(h)? {
        out.push(gap(gap_kind, g)?);
    }
    Ok(out)
}

/// The pairs of the paths: for each file that is a package's initialiser by its path's last part, each module file or
/// package folder beside it, as the initialiser's path and that neighbour's first part.
fn pairs_of_paths(paths: &[String]) -> Vec<(String, String)> {
    let mut out: Vec<(String, String)> = Vec::new();
    for init in paths.iter().filter(|p| last_part(p) == "__init__.py") {
        let dir = folder(init);
        for q in paths.iter().filter(|q| *q != init) {
            let rest = if dir.is_empty() { Some(q.as_str()) } else { q.strip_prefix(dir).and_then(|r| r.strip_prefix('/')) };
            let name = match rest.map(|r| r.split_once('/')) {
                Some(Some((d, _))) => Some(d),
                Some(None) => rest.and_then(|r| r.strip_suffix(".py")).filter(|s| *s != "__init__"),
                None => None,
            };
            if let Some(name) = name {
                if !out.iter().any(|(i, n)| i == init && n == name) {
                    out.push((init.clone(), name.to_string()));
                }
            }
        }
    }
    out
}

/// The pair an import target names, where its file is a submodule or a package folder of a package of the input:
/// the package's initialiser and the target's first part below it.
fn pair_of_target(target: &str, paths: &[String]) -> Option<(String, String)> {
    let (dir, name) = if last_part(target) == "__init__.py" {
        let pkg = folder(target);
        (folder(pkg), last_part(pkg))
    } else {
        (folder(target), last_part(target).strip_suffix(".py")?)
    };
    let init = if dir.is_empty() { "__init__.py".to_string() } else { format!("{dir}/__init__.py") };
    if name.is_empty() || !paths.iter().any(|p| *p == init) {
        return None;
    }
    Some((init, name.to_string()))
}

/// A handed fact's place: its site's path where it has one (an import target's own `path` is the target's file),
/// else its path, and the node and positions it carries.
fn place_of(kinds: &KindList, m: &Made) -> Vec<(&'static str, Value)> {
    let path = value(kinds, m, "site_path").or_else(|| value(kinds, m, "path")).cloned().unwrap_or(Value::Null);
    let mut at = vec![("path", path)];
    for n in ["node", "line", "col", "end_line", "end_col"] {
        at.push((n, value(kinds, m, n).cloned().unwrap_or(Value::Null)));
    }
    at
}

/// An import target's own import statement's fact, by the identity the two share (the site's path and node): a target
/// not known writes no place of its own, its operands of sort value null, and its import's place is the same node's.
fn import_of<'m>(kinds: &KindList, made: &'m [Made], m: &Made) -> Option<&'m Made> {
    if m.kind != IMPORT_TARGET {
        return None;
    }
    let (path, node) = (text(kinds, m, "site_path")?, value(kinds, m, "node")?);
    made.iter().find(|x| {
        x.kind == IMPORT
            && text(kinds, x, "path") == Some(path)
            && matches!((value(kinds, x, "node"), node), (Some(Value::Int(a)), Value::Int(b)) if a == b)
    })
}

/// A dynamic import's call as it is spelled, in any tree: a call whose callee's name, or its attribute's name, is one
/// of the two. The first found, with its place.
fn spelled_import_call(input: &Loaded) -> Result<Option<Vec<(&'static str, Value)>>, Stop> {
    for (path, tree_id) in input.view.trees.iter() {
        let tree = match input.arenas.get(tree_id) {
            Some(t) => t,
            None => continue,
        };
        let mut stack = vec![NodeId(0)];
        while let Some(n) = stack.pop() {
            if tree.ty(n) == "Call" {
                let callee = tree.node(n, "func").and_then(|f| tree.str_of(f, "id").or_else(|| tree.str_of(f, "attr")));
                if callee.is_some_and(|c| IMPORT_CALLEES.contains(&c)) {
                    let index = node_index::number(tree).ok_or(Stop)?;
                    return Ok(Some(place(path, tree, &index, n)?));
                }
            }
            stack.extend(tree.kids(n).iter().rev().copied());
        }
    }
    Ok(None)
}

/// Whether the import statement of an import target in a package's initialiser writes the binding of the
/// submodule's name in the initialiser's module scope: the statement stands at that scope and binds the name itself,
/// or it is the from-form one level up whose module's first part is the name (binding_forms.rs). A statement not
/// found writes none.
fn binds_in_init(kinds: &KindList, made: &[Made], m: &Made, scope: &KindDecl, init: &str, name: &str) -> Result<bool, Stop> {
    let at = match module_ref(kinds, scope, init)? {
        Value::Str(s) => s,
        _ => return Err(Stop),
    };
    let i = match import_of(kinds, made, m) {
        Some(i) if text(kinds, i, "scope") == Some(at.as_str()) => i,
        _ => return Ok(false),
    };
    let first = text(kinds, i, "module").and_then(|x| x.split('.').next());
    let up_one = matches!(value(kinds, i, "level"), Some(Value::Int(l)) if l == "1");
    Ok(text(kinds, i, "local") == Some(name) || (text(kinds, i, "form") == Some("from_import") && up_one && first == Some(name)))
}

/// The class of a spelled site's node in its file's tree (`Name` or `Attribute` for a use of `__path__`, as
/// dynamic.rs `spelled_form` tells them), by the site's path and its node's pre-order index; none where the file, the
/// node or the index is not found, which the caller reads as the wide side.
fn site_class<'t>(input: &'t Loaded, kinds: &KindList, m: &Made) -> Option<&'t str> {
    let path = text(kinds, m, "path")?;
    let want = match value(kinds, m, "node")? {
        Value::Int(s) => s.parse::<u32>().ok()?,
        _ => return None,
    };
    let (_, tree_id) = input.view.trees.iter().find(|(p, _)| p.as_str() == path)?;
    let tree = input.arenas.get(tree_id)?;
    let index = node_index::number(tree)?;
    let (&arena, _) = index.iter().find(|(_, pre)| **pre == want)?;
    Some(tree.ty(NodeId(arena)))
}

/// The names a door site's node calls its door by, as written: for a `Call` node its callee's last name (a Name's
/// `id`, or an Attribute's `attr`), for a `Name` node its `id`, for an `Attribute` node its `attr`; for the alias an
/// import_door_import_from stands at (dynamic.rs `spelled_form`), each door name its `ImportFrom` statement imports.
/// None where the file, the node or the index is not found, or the node is of no such class, which the caller reads
/// as the wide side.
fn door_names<'t>(input: &'t Loaded, kinds: &KindList, m: &Made) -> Option<Vec<&'t str>> {
    let path = text(kinds, m, "path")?;
    let want = match value(kinds, m, "node")? {
        Value::Int(s) => s.parse::<u32>().ok()?,
        _ => return None,
    };
    let (_, tree_id) = input.view.trees.iter().find(|(p, _)| p.as_str() == path)?;
    let tree = input.arenas.get(tree_id)?;
    let index = node_index::number(tree)?;
    let (&arena, _) = index.iter().find(|(_, pre)| **pre == want)?;
    let n = NodeId(arena);
    let last = |f: NodeId| match tree.ty(f) {
        "Name" => tree.str_of(f, "id"),
        "Attribute" => tree.str_of(f, "attr"),
        _ => None,
    };
    match tree.ty(n) {
        "Call" => Some(vec![last(tree.node(n, "func")?)?]),
        "Name" | "Attribute" => Some(vec![last(n)?]),
        "alias" => {
            let p = tree.parent(n).filter(|&p| tree.ty(p) == "ImportFrom")?;
            let names: Vec<&str> = tree.list(p, "names").into_iter().filter_map(|a| tree.str_of(a, "name")).collect();
            Some(names.into_iter().filter(|x| DOORS.contains(x)).collect())
        }
        _ => None,
    }
}

/// The gaps of the second run, as gaps alone. Where the list of import targets cannot be seen whole (a ground of a
/// dynamic import, by spelling or as a form made by spelling; an import target or a module name not known; a gap on
/// either), every pair of the paths whose package initialiser has a module scope fact is withheld at its name (a
/// gap names no scope that no fact is); else each import target that is a submodule of a package
/// of the input whose initialiser has a module scope fact (the same: no gap names a scope that no fact is),
/// imported in any file but that package's initialiser, or in the initialiser itself by a spelling that writes
/// no binding of the name there (`binds_in_init`). Then each import of a package's initialiser that
/// names a submodule of that package (`own_submodule_imports`, any scope of the file, either form): where the first
/// part meets no read source file under the package (a read file as a module, a read package's initialiser, or a
/// folder on the way that holds a read source file), the gap of a side binding unread at the statement, extent
/// name_in_scope, so that no side binding and no count of the name there is known; a listed entry that is no read
/// source meets nothing. Where it meets one and the spelling writes no binding of the name there, the gap of a
/// submodule bound, where none is found above. And at each ground that can bring a submodule from
/// outside a package's folder, every name of each module scope a submodule's import can bind into: the construct is
/// a submodule's binding in its PARENT package's namespace, and the interpreter imports a dotted name only through a
/// parent that has `__path__`, so the scopes are every package initialiser's and each of a file that writes the bare
/// Name `__path__` (it makes itself a package), and EVERY module scope where an import door, `__path__` written as
/// another module's attribute or a use of a finder list stands (such a ground can make any module a package, so no
/// scope can be told safe; a finder on the finder list can give any name a spec that marks a plain module a package),
/// save a door named `reload` (`door_names`), read as a site of `sys.path` is: it finds a module by its own name, and
/// which file it finds is the import system's question, not this construct's;
/// which file an import names under the same grounds is not this construct's but row 12's (dynamic.rs,
/// `grounds_row_12`), which withholds the module name over the input.
fn submodule_gaps(h: &Handed<'_>) -> Result<Vec<Gap>, Stop> {
    let input = loaded(h)?;
    let kinds = h.kinds;
    let scope = kind(kinds, SCOPE)?;
    let gap_kind = gap_kind(kinds)?;
    let withholds = gap_kind.operands.iter().find_map(|o| o.construct_kind_operand.clone());
    let paths = &input.repo_paths;
    let spelled: Vec<&Made> = h.made.iter().filter(|m| m.kind == SPELLED).collect();
    let form_in = |m: &Made, forms: &[&str]| text(kinds, m, "form").is_some_and(|f| forms.contains(&f));
    let spelled_call = spelled_import_call(input)?;
    // the first ground that leaves the list of targets not whole, with its place
    let not_whole = spelled
        .iter()
        .find(|m| form_in(m, &IMPORT_DYNAMIC_FORMS))
        .map(|m| place_of(kinds, m))
        .or_else(|| spelled_call.clone())
        .or_else(|| {
            h.made
                .iter()
                .find(|m| (m.kind == IMPORT_TARGET || m.kind == MODULE_NAME) && m.status != Status::Known)
                .map(|m| place_of(kinds, import_of(kinds, h.made, m).unwrap_or(m)))
        })
        .or_else(|| {
            h.made
                .iter()
                .find(|m| {
                    m.kind == gap_kind.id
                        && withholds.as_deref().and_then(|w| text(kinds, m, w)).is_some_and(|k| k == IMPORT_TARGET || k == MODULE_NAME)
                })
                .map(|m| place_of(kinds, m))
        });
    let mut found: Vec<(Vec<(&'static str, Value)>, String, String)> = Vec::new();
    // whether a package initialiser's module scope fact is made: a gap names no scope that no fact is (where the
    // package's own file is listed and unread, the import target's gap of an unread file stands at the import)
    let scoped = |init: &str| {
        h.made.iter().any(|m| m.kind == SCOPE && text(kinds, m, "path") == Some(init) && text(kinds, m, "scope_kind") == Some("module"))
    };
    match not_whole {
        Some(at) => {
            for (init, name) in pairs_of_paths(paths).into_iter().filter(|(init, _)| scoped(init)) {
                found.push((at.clone(), init, name));
            }
        }
        None => {
            for m in h.made.iter().filter(|m| m.kind == IMPORT_TARGET && m.status == Status::Known) {
                let (target, site) = match (text(kinds, m, "path"), text(kinds, m, "site_path")) {
                    (Some(t), Some(s)) => (t, s),
                    _ => continue,
                };
                if let Some((init, name)) = pair_of_target(target, paths).filter(|(init, _)| scoped(init)) {
                    let outside = site != init || !binds_in_init(kinds, h.made, m, scope, &init, &name)?;
                    if outside && !found.iter().any(|(_, i, n)| *i == init && *n == name) {
                        found.push((place_of(kinds, m), init, name));
                    }
                }
            }
        }
    }
    // each import of a package's initialiser that names a submodule of that package: where the first part meets no
    // read source file under the package, the side binding is not read (any spelling); where it meets one and the
    // spelling writes no binding of the name there, the gap of a submodule bound, if not already found above
    let mut unread: Vec<(Vec<(&'static str, Value)>, String, String)> = Vec::new();
    for (init, tree_id) in input.view.trees.iter().filter(|(p, _)| last_part(p) == "__init__.py") {
        let Some(tree) = input.arenas.get(tree_id) else { continue };
        let package = h
            .made
            .iter()
            .find(|m| m.kind == MODULE_NAME && m.status == Status::Known && text(kinds, m, "path") == Some(init.as_str()))
            .and_then(|m| text(kinds, m, "module"));
        let dir = folder(init);
        let index = node_index::number(tree).ok_or(Stop)?;
        for (n, name, side) in binding_forms::own_submodule_imports(tree, package) {
            let under = if dir.is_empty() { name.clone() } else { format!("{dir}/{name}") };
            let (as_file, as_dir) = (format!("{under}.py"), format!("{under}/"));
            let met = input.view.trees.iter().any(|(p, _)| *p == as_file || p.starts_with(&as_dir));
            let known = |l: &[(Vec<(&'static str, Value)>, String, String)]| l.iter().any(|(_, i, x)| i == init && *x == name);
            if !met && !known(&unread) {
                unread.push((place(init, tree, &index, n)?, init.clone(), name));
            } else if met && !side && !known(&found) {
                found.push((place(init, tree, &index, n)?, init.clone(), name));
            }
        }
    }
    let mut out = Vec::new();
    // the gap of a submodule bound stands at a package's module scope only where that scope's fact is made
    for (at, init, name) in found.into_iter().filter(|(_, init, _)| scoped(init)) {
        out.push(Gap {
            place: at,
            construct: SUBMODULE_BOUND_FROM_OUTSIDE.to_string(),
            withholds: BINDING.to_string(),
            extent: "name_in_scope",
            named: vec![("withholds_scope", module_ref(h.kinds, scope, &init)?), ("withholds_name", Value::Str(name))],
            reason: "unsupported",
        });
    }
    for (at, init, name) in unread {
        out.push(Gap {
            place: at,
            construct: SUBMODULE_SIDE_UNREAD.to_string(),
            withholds: BINDING.to_string(),
            extent: "name_in_scope",
            named: vec![("withholds_scope", module_ref(h.kinds, scope, &init)?), ("withholds_name", Value::Str(name))],
            reason: "unsupported",
        });
    }
    // the scope-wide gap: over every module scope where a ground can make any module a package (an import door,
    // `__path__` written as another module's attribute, or a use of a finder list); else over the scopes a submodule
    // import can bind into alone, each package initialiser's and each of a file that writes the bare Name `__path__`;
    // a door named `reload` alone is read as a site of `sys.path` is
    let grounds: Vec<&&Made> = spelled.iter().filter(|m| form_in(m, &FROM_OUTSIDE_FORMS)).collect();
    if let Some(m) = grounds.first() {
        let mut every = false;
        let mut bare: Vec<&str> = Vec::new();
        for g in &grounds {
            match text(kinds, g, "form") {
                Some("import_door_site" | "import_door_import_from") => match door_names(input, kinds, g) {
                    Some(names) if !names.is_empty() && names.iter().all(|x| *x == "reload") => {}
                    _ => every = true,
                },
                Some("dunder_path_use") => match (text(kinds, g, "path"), site_class(input, kinds, g)) {
                    (Some(p), Some("Name")) => bare.push(p),
                    _ => every = true,
                },
                Some("finder_list_use") => every = true,
                _ => {}
            }
        }
        let can_bind = |p: &str| every || last_part(p) == "__init__.py" || bare.contains(&p);
        for (path, _) in input.view.trees.iter().filter(|(p, _)| scoped(p) && can_bind(p)) {
            out.push(Gap {
                place: place_of(kinds, m),
                construct: SUBMODULE_BOUND_FROM_OUTSIDE.to_string(),
                withholds: BINDING.to_string(),
                extent: "scope",
                named: vec![("withholds_scope", module_ref(h.kinds, scope, path)?)],
                reason: "unsupported",
            });
        }
    }
    Ok(out)
}
