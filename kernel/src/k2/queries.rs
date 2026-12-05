//! The binding queries and the scope walkers of extract.py at 343cd51a, each ported as written: _bindings_of
//! (:1159-1181), _scope_bindings (:772-783) with _binds_name (:756-769), _module_bindings (:3405-3444), _bindings
//! (:675-680), _walk_own (:3259-3268), the effective _own_nodes (:8186-8199; the def at :2337 is shadowed by it),
//! _names_bound_in (:425-448), _param_names (:1541-1543), _body_statements (:174-178), _bound_targets (:745-753),
//! _parents_in (:4257-4262) with _owner (:4330-4337), _module_scope (:7595-7606), _module_scope_nodes (:532-546) and
//! _all_aliases (:8674-8696).

use std::collections::BTreeSet;

use super::tree::{DEFS, FUNCS, SCOPES};
use super::{NodeId, PyDict, Tree};

const STORE_DEL: [&str; 2] = ["Store", "Del"];

/// `a.asname or a.name.split(".")[0]` for one alias.
fn local(t: &Tree, a: NodeId) -> &str {
    match t.str_of(a, "asname") {
        Some(x) if !x.is_empty() => x,
        _ => t.str_of(a, "name").unwrap_or("").split('.').next().unwrap_or(""),
    }
}

/// `node.name == name` where name may be None.
fn named(t: &Tree, n: NodeId, f: &str, name: &str) -> bool {
    t.str_of(n, f) == Some(name)
}

fn import_count(t: &Tree, n: NodeId, name: &str) -> u32 {
    t.list(n, "names").into_iter().filter(|a| local(t, *a) == name).count() as u32
}

pub(super) fn bindings_of(t: &Tree, head: &str) -> u32 {
    let mut n = 0;
    for node in t.walk(NodeId(0)) {
        n += match t.ty(node) {
            "Name" => u32::from(named(t, node, "id", head) && STORE_DEL.contains(&t.ctx(node))),
            "FunctionDef" | "AsyncFunctionDef" | "ClassDef" => u32::from(named(t, node, "name", head)),
            "arg" => u32::from(named(t, node, "arg", head)),
            "Global" | "Nonlocal" => u32::from(t.strs(node, "names").contains(&head)),
            "Import" | "ImportFrom" => import_count(t, node, head),
            "ExceptHandler" | "MatchAs" | "MatchStar" => u32::from(named(t, node, "name", head)),
            "MatchMapping" => u32::from(named(t, node, "rest", head)),
            _ => 0,
        };
    }
    n
}

pub(crate) fn binds_name(t: &Tree, node: NodeId, name: &str) -> u32 {
    match t.ty(node) {
        "Name" => u32::from(named(t, node, "id", name) && STORE_DEL.contains(&t.ctx(node))),
        "FunctionDef" | "AsyncFunctionDef" | "ClassDef" => u32::from(named(t, node, "name", name)),
        "Import" | "ImportFrom" => import_count(t, node, name),
        "ExceptHandler" | "MatchAs" | "MatchStar" => u32::from(named(t, node, "name", name)),
        "MatchMapping" => u32::from(named(t, node, "rest", name)),
        _ => 0,
    }
}

/// `sum(_binds_name(c, name) for st in scope.body for c in _walk_own(st))`.
fn own_body_count(t: &Tree, scope: NodeId, name: &str) -> u32 {
    let mut n = 0;
    for st in t.list(scope, "body") {
        for c in walk_own(t, st) {
            n += binds_name(t, c, name);
        }
    }
    n
}

fn has_global(t: &Tree, root: NodeId, name: &str) -> bool {
    t.walk(root).into_iter().any(|g| t.ty(g) == "Global" && t.strs(g, "names").contains(&name))
}

pub(super) fn scope_bindings(t: &Tree, scope: NodeId, name: &str) -> u32 {
    let mut n = own_body_count(t, scope, name);
    if t.is(scope, &FUNCS) {
        n += param_names(t, scope).iter().filter(|p| *p == name).count() as u32;
    } else {
        for f in t.walk(scope) {
            if t.is(f, &FUNCS) && has_global(t, f, name) {
                n += own_body_count(t, f, name);
            }
        }
    }
    n
}

pub(super) fn module_bindings(t: &Tree, name: &str) -> Option<u32> {
    let mut count = 0u32;
    let mut plain_dotted = 0u32;
    let mut stack = t.list(NodeId(0), "body");
    while let Some(node) = stack.pop() {
        let ty = t.ty(node);
        if DEFS.contains(&ty) {
            count += u32::from(named(t, node, "name", name));
            if has_global(t, node, name) {
                return None;
            }
            stack.extend(t.list(node, "decorator_list"));
            if ty == "ClassDef" {
                stack.extend(t.list(node, "bases"));
                stack.extend(t.list(node, "keywords"));
            } else if let Some(a) = t.node(node, "args") {
                stack.extend(t.list(a, "defaults"));
                stack.extend(t.list(a, "kw_defaults"));
                let mut params = t.list(a, "posonlyargs");
                params.extend(t.list(a, "args"));
                params.extend(t.list(a, "kwonlyargs"));
                params.extend(t.node(a, "vararg"));
                params.extend(t.node(a, "kwarg"));
                stack.extend(params.into_iter().filter_map(|x| t.node(x, "annotation")));
                stack.extend(t.node(node, "returns"));
            }
            continue;
        }
        if ty == "Lambda" {
            if let Some(a) = t.node(node, "args") {
                stack.extend(t.list(a, "defaults"));
                stack.extend(t.list(a, "kw_defaults"));
            }
            continue;
        }
        match ty {
            "Import" | "ImportFrom" => {
                for a in t.list(node, "names") {
                    let full = t.str_of(a, "name").unwrap_or("");
                    if full == "*" {
                        return None;
                    }
                    let asname = t.str_of(a, "asname").filter(|x| !x.is_empty());
                    if local(t, a) == name && asname.is_none() && full.contains('.') {
                        plain_dotted += 1;
                        continue;
                    }
                    count += u32::from(local(t, a) == name);
                }
            }
            "Name" => {
                if STORE_DEL.contains(&t.ctx(node)) {
                    count += u32::from(named(t, node, "id", name));
                }
            }
            "ExceptHandler" | "MatchAs" | "MatchStar" => count += u32::from(named(t, node, "name", name)),
            "MatchMapping" => count += u32::from(named(t, node, "rest", name)),
            _ => {}
        }
        stack.extend(t.kids(node).iter().copied());
    }
    Some(count + u32::from(plain_dotted > 0))
}

pub(super) fn bindings(t: &Tree, name: &str) -> Vec<NodeId> {
    t.walk(NodeId(0))
        .into_iter()
        .filter(|&n| match t.ty(n) {
            "Name" => t.ctx(n) == "Store" && named(t, n, "id", name),
            "FunctionDef" | "AsyncFunctionDef" | "ClassDef" => named(t, n, "name", name),
            _ => false,
        })
        .collect()
}

/// _walk_own(node): a LIFO stack, a nested def, lambda or class yielded but not entered.
pub(crate) fn walk_own(t: &Tree, node: NodeId) -> Vec<NodeId> {
    let mut out = Vec::new();
    let mut todo = vec![node];
    while let Some(n) = todo.pop() {
        out.push(n);
        if t.is(n, &SCOPES) {
            continue;
        }
        todo.extend(t.kids(n).iter().copied());
    }
    out
}

/// The effective _own_nodes(fn): a LIFO stack seeded with the body; a def adds its decorators and positional defaults,
/// a class its decorators and bases, a lambda nothing.
pub(crate) fn own_nodes(t: &Tree, f: NodeId) -> Vec<NodeId> {
    let mut out = Vec::new();
    let mut todo = t.list(f, "body");
    while let Some(n) = todo.pop() {
        out.push(n);
        match t.ty(n) {
            "FunctionDef" | "AsyncFunctionDef" => {
                todo.extend(t.list(n, "decorator_list"));
                if let Some(a) = t.node(n, "args") {
                    todo.extend(t.list(a, "defaults"));
                }
            }
            "ClassDef" => {
                todo.extend(t.list(n, "decorator_list"));
                todo.extend(t.list(n, "bases"));
            }
            "Lambda" => {}
            _ => todo.extend(t.kids(n).iter().copied()),
        }
    }
    out
}

/// _param_names: posonlyargs + args + kwonlyargs (no vararg, no kwarg).
pub(crate) fn param_names(t: &Tree, f: NodeId) -> Vec<String> {
    let mut out = Vec::new();
    if let Some(a) = t.node(f, "args") {
        for field in ["posonlyargs", "args", "kwonlyargs"] {
            for x in t.list(a, field) {
                out.push(t.str_of(x, "arg").unwrap_or("").to_string());
            }
        }
    }
    out
}

/// _body_statements: the body without a leading string-constant expression.
pub(crate) fn body_statements(t: &Tree, f: NodeId) -> Vec<NodeId> {
    let mut body = t.list(f, "body");
    if let Some(&first) = body.first()
        && t.ty(first) == "Expr"
        && let Some(v) = t.node(first, "value")
        && t.ty(v) == "Constant"
        && matches!(t.scalar(v, "value"), Some(crate::json::Value::Str(_)))
    {
        body.remove(0);
    }
    body
}

/// _names_bound_in(fn), sorted.
pub(crate) fn names_bound_in(t: &Tree, f: NodeId) -> Vec<String> {
    let mut out: BTreeSet<String> = BTreeSet::new();
    if let Some(a) = t.node(f, "args") {
        for field in ["posonlyargs", "args", "kwonlyargs"] {
            for x in t.list(a, field) {
                out.insert(t.str_of(x, "arg").unwrap_or("").to_string());
            }
        }
        for field in ["vararg", "kwarg"] {
            if let Some(x) = t.node(a, field) {
                out.insert(t.str_of(x, "arg").unwrap_or("").to_string());
            }
        }
    }
    for n in t.walk(f) {
        if n == f {
            continue;
        }
        let truthy = |field: &str| t.str_of(n, field).filter(|s| !s.is_empty()).map(str::to_string);
        match t.ty(n) {
            "Name" => {
                if STORE_DEL.contains(&t.ctx(n)) {
                    out.insert(t.str_of(n, "id").unwrap_or("").to_string());
                }
            }
            "FunctionDef" | "AsyncFunctionDef" | "ClassDef" => {
                out.insert(t.str_of(n, "name").unwrap_or("").to_string());
            }
            "arg" => {
                out.insert(t.str_of(n, "arg").unwrap_or("").to_string());
            }
            "Import" | "ImportFrom" => {
                for a in t.list(n, "names") {
                    out.insert(local(t, a).to_string());
                }
            }
            "ExceptHandler" | "MatchAs" | "MatchStar" => out.extend(truthy("name")),
            "Global" | "Nonlocal" => out.extend(t.strs(n, "names").into_iter().map(str::to_string)),
            _ => {}
        }
    }
    out.into_iter().collect()
}

/// _bound_targets(node), sorted.
pub(crate) fn bound_targets(t: &Tree, n: NodeId) -> Vec<String> {
    fn go(t: &Tree, n: NodeId, out: &mut BTreeSet<String>) {
        match t.ty(n) {
            "Name" => {
                out.insert(t.str_of(n, "id").unwrap_or("").to_string());
            }
            "Tuple" | "List" => t.list(n, "elts").into_iter().for_each(|e| go(t, e, out)),
            "Starred" => {
                if let Some(v) = t.node(n, "value") {
                    go(t, v, out);
                }
            }
            _ => {}
        }
    }
    let mut out = BTreeSet::new();
    go(t, n, &mut out);
    out.into_iter().collect()
}

/// The sites _bound_targets is called on (k2.py bound_target_sites), in ast.walk order.
pub(super) fn bound_target_sites(t: &Tree) -> Vec<NodeId> {
    let mut out = Vec::new();
    for n in t.walk(NodeId(0)) {
        match t.ty(n) {
            "For" | "AsyncFor" | "comprehension" => out.extend(t.node(n, "target")),
            "With" | "AsyncWith" => {
                for i in t.list(n, "items") {
                    out.extend(t.node(i, "optional_vars"));
                }
            }
            _ => {}
        }
    }
    out
}

/// `x in ast.walk(s)` with `_owner(x, s, _parents_in(s))`: s itself first.
pub(crate) fn owned(t: &Tree, s: NodeId) -> Vec<NodeId> {
    t.walk(s)
        .into_iter()
        .filter(|&x| {
            if x == s {
                return true;
            }
            let mut cur = t.parent(x);
            while let Some(c) = cur {
                if c == s {
                    break;
                }
                if t.is(c, &SCOPES) {
                    return false;
                }
                cur = t.parent(c);
            }
            true
        })
        .collect()
}

/// _module_scope(tree): a FIFO queue seeded with the body.
pub(crate) fn module_scope(t: &Tree) -> Vec<NodeId> {
    let mut out = Vec::new();
    let mut queue: std::collections::VecDeque<NodeId> = t.list(NodeId(0), "body").into();
    while let Some(st) = queue.pop_front() {
        out.push(st);
        if t.is(st, &DEFS) {
            continue;
        }
        for field in ["body", "orelse", "finalbody", "handlers"] {
            for x in t.list(st, field) {
                if super::tree::is_stmt(t.ty(x)) || t.ty(x) == "ExceptHandler" {
                    queue.push_back(x);
                }
            }
        }
        for case in t.list(st, "cases") {
            queue.extend(t.list(case, "body"));
        }
    }
    out
}

/// _module_scope_nodes(tree), as a membership mark by NodeId.
pub(crate) fn module_scope_nodes(t: &Tree) -> Vec<bool> {
    let mut seen = vec![false; t.len()];
    let mut stack = t.list(NodeId(0), "body");
    while let Some(node) = stack.pop() {
        seen[node.0 as usize] = true;
        match t.ty(node) {
            "FunctionDef" | "AsyncFunctionDef" | "Lambda" => {
                stack.extend(t.list(node, "decorator_list"));
                if let Some(a) = t.node(node, "args") {
                    stack.extend(t.list(a, "defaults"));
                    stack.extend(t.list(a, "kw_defaults"));
                }
            }
            "ClassDef" => {
                stack.extend(t.list(node, "decorator_list"));
                stack.extend(t.list(node, "bases"));
                stack.extend(t.list(node, "keywords"));
            }
            "ListComp" | "SetComp" | "DictComp" | "GeneratorExp" | "TypeAlias" => {}
            _ => stack.extend(t.kids(node).iter().copied()),
        }
    }
    seen
}

/// _all_aliases(tree): {name: [value]} in ast.walk order.
pub(crate) fn all_aliases(t: &Tree) -> PyDict<String, Vec<NodeId>> {
    let mut out: PyDict<String, Vec<NodeId>> = PyDict::new();
    for st in t.walk(NodeId(0)) {
        let mut pairs: Vec<(NodeId, NodeId)> = Vec::new();
        match t.ty(st) {
            "Assign" => {
                let Some(value) = t.node(st, "value") else { continue };
                for tg in t.list(st, "targets") {
                    let seq = |n: NodeId| matches!(t.ty(n), "Tuple" | "List");
                    if seq(tg) && seq(value) && t.list(tg, "elts").len() == t.list(value, "elts").len() {
                        pairs.extend(t.list(tg, "elts").into_iter().zip(t.list(value, "elts")));
                    } else {
                        pairs.push((tg, value));
                    }
                }
            }
            "NamedExpr" => match (t.node(st, "target"), t.node(st, "value")) {
                (Some(a), Some(v)) => pairs.push((a, v)),
                _ => continue,
            },
            _ => continue,
        }
        for (a, v) in pairs {
            if t.ty(a) == "Name" && matches!(t.ty(v), "Name" | "Attribute" | "Subscript" | "Call") {
                out.setdefault(t.str_of(a, "id").unwrap_or("").to_string(), Vec::new()).push(v);
            }
        }
    }
    out
}
