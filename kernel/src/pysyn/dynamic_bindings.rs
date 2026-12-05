//! What binds a name in a scope: a construct of the source that binds that name in that scope, as the binding kind
//! states it; this function gives each such construct once, and nothing else.
//!
//! The constructs are the binding kind's own classes, each by the tree's own class name: Name (ctx Store or Del),
//! NamedExpr (through its target, a Name), FunctionDef, AsyncFunctionDef, ClassDef, arg, alias, ExceptHandler,
//! MatchAs and MatchStar whose `name` is present, MatchMapping (`rest`), TypeVar, ParamSpec, TypeVarTuple and
//! TypeAlias (through its name, a Name). This module is the one place of this folder that names those classes; a
//! maker that counts bindings counts what `bindings` gives and walks the source for bindings in no other way.
//!
//! It reads the tree through the tree's own accessors only (ty, is, parent, node, list, str_of, strs, kids), holds no
//! state, and decides nothing but where each construct binds.

#![allow(dead_code)] // no entry calls the makers of this folder yet

use super::shape;
use crate::k2::{NodeId, Tree};

/// The classes that open a scope of their own, and the classes of the comprehensions.
const FUNCTION_SCOPES: [&str; 3] = ["FunctionDef", "AsyncFunctionDef", "Lambda"];
const COMPREHENSIONS: [&str; 4] = ["ListComp", "SetComp", "DictComp", "GeneratorExp"];

/// The binding kind's classes that bind by a `name` field holding text.
const NAMED: [&str; 8] =
    ["FunctionDef", "AsyncFunctionDef", "ClassDef", "ExceptHandler", "MatchAs", "MatchStar", "TypeVar", "ParamSpec"];

/// A construct that binds: the node, the name it binds and the scope node it binds that name in.
#[derive(Clone, Debug, PartialEq, Eq)]
pub(crate) struct Binding {
    pub node: NodeId,
    pub name: String,
    pub scope: NodeId,
}

/// Whether `child`, a child of `p`, is read inside the scope `p` opens: a definition's or a class's body, a lambda's
/// body, a comprehension's every part but its first iterator. A decorator, a default, an annotation of a def, and a
/// class's bases are read in the scope around it; a site's own placement (`site_scope`) puts the own parts of a
/// definition that has type parameters in the scopes the language opens for them.
fn inside(t: &Tree, p: NodeId, child: NodeId, below: Option<NodeId>) -> bool {
    if t.is(p, &["FunctionDef", "AsyncFunctionDef", "ClassDef"]) {
        return t.list(p, "body").contains(&child);
    }
    if t.ty(p) == "Lambda" {
        return t.node(p, "body") == Some(child);
    }
    if t.is(p, &COMPREHENSIONS) {
        let first = t.list(p, "generators").first().copied();
        if first == Some(child) {
            // the first generator's iterator is read in the scope around the comprehension
            return below.is_none() || below != t.node(child, "iter");
        }
        return true;
    }
    false
}

/// Whether `n` opens a scope.
pub(crate) fn opens_scope(t: &Tree, n: NodeId) -> bool {
    n.0 == 0 || t.is(n, &FUNCTION_SCOPES) || t.ty(n) == "ClassDef" || t.is(n, &COMPREHENSIONS)
}

/// The scope kind's word for a node that opens a scope.
pub(crate) fn scope_kind(t: &Tree, s: NodeId) -> &'static str {
    match t.ty(s) {
        "FunctionDef" | "AsyncFunctionDef" => "function",
        "Lambda" => "lambda",
        "ClassDef" => "class",
        "ListComp" | "SetComp" | "DictComp" => "comprehension",
        "GeneratorExp" => "generator_expression",
        _ => "module",
    }
}

/// The scope a node is read in: the nearest enclosing node that opens a scope and holds it inside, or the module
/// (node 0). Each step goes to a parent, so the walk ends at the module.
pub(crate) fn scope_of(t: &Tree, n: NodeId) -> NodeId {
    let mut below: Option<NodeId> = None;
    let mut cur = n;
    while let Some(p) = t.parent(cur) {
        if opens_scope(t, p) && p.0 != 0 && inside(t, p, cur, below) {
            return p;
        }
        below = Some(cur);
        cur = p;
    }
    NodeId(0)
}

/// The scope a site is read in, by the node the scopes step opens it at and its kind's word: as `scope_of`, except that
/// where a function, a class or an alias statement has type parameters, a node in its own parts stands in the scope the
/// language opens for them, by the one placement the reference maker reads too (`shape::own_part`). A function's
/// parameter and return annotations stand in its annotation scope, a class's bases and keywords in its scope for the
/// type parameters, an alias statement's value in its alias scope, each at the definition's node; a type parameter's
/// bound (its constraints among them) and default stand in their own scopes, at the parameter's node. Decorators and
/// defaults are no such part, and a definition with no type parameters has none. Each step goes to a parent, so the
/// walk ends at the module.
pub(crate) fn site_scope(t: &Tree, n: NodeId) -> (NodeId, &'static str) {
    let mut below: Option<NodeId> = None;
    let mut cur = n;
    while let Some(p) = t.parent(cur) {
        if let Some(kind) = shape::own_part(t, p, cur, below) {
            return (p, kind);
        }
        if opens_scope(t, p) && p.0 != 0 && inside(t, p, cur, below) {
            return (p, scope_kind(t, p));
        }
        below = Some(cur);
        cur = p;
    }
    (NodeId(0), "module")
}

/// The scopes beside a site's own that its gap of a scope's extent withholds too, where `n` is in the own parts (as
/// `site_scope` places them) of a definition with type parameters whose enclosing scope is a class body: code in the
/// scopes opened for those parts reaches the class body's names. The class is taken from the scope around the
/// definition (`scope_of`), not from its parent node, so a definition under a compound statement in the body (an if,
/// a try, a with, a loop, a match: no scope opens there) has it as well. Where `n` stands in a lambda or a
/// comprehension written in those parts, the walk goes on through that scope, and the scope opened for the part is
/// given too, before the class body's. Empty for a node in no such part, for a definition with no type parameters,
/// for a lambda or a comprehension anywhere else (a body, a decorator, a default), and for a definition whose
/// enclosing scope is a function, a lambda, a comprehension or the module.
pub(crate) fn scopes_beside(t: &Tree, n: NodeId) -> Vec<(NodeId, &'static str)> {
    let mut below: Option<NodeId> = None;
    let mut cur = n;
    let mut through = false;
    while let Some(p) = t.parent(cur) {
        if let Some(kind) = shape::own_part(t, p, cur, below) {
            let def = if matches!(t.ty(p), "TypeVar" | "ParamSpec" | "TypeVarTuple") { t.parent(p) } else { Some(p) };
            let Some(class) = def.map(|d| scope_of(t, d)).filter(|c| c.0 != 0 && t.ty(*c) == "ClassDef") else {
                return Vec::new();
            };
            let mut out = Vec::new();
            if through {
                out.push((p, kind));
            }
            out.push((class, "class"));
            return out;
        }
        if opens_scope(t, p) && p.0 != 0 && inside(t, p, cur, below) {
            if !(t.ty(p) == "Lambda" || t.is(p, &COMPREHENSIONS)) {
                return Vec::new();
            }
            through = true;
        }
        below = Some(cur);
        cur = p;
    }
    Vec::new()
}

/// The scope a parameter binds in: its function or lambda.
fn scope_of_arg(t: &Tree, n: NodeId) -> NodeId {
    let mut cur = n;
    while let Some(p) = t.parent(cur) {
        if t.is(p, &FUNCTION_SCOPES) {
            return p;
        }
        cur = p;
    }
    NodeId(0)
}

/// The scope a name binds in where the scope it is written in declares it `global` (the module) or `nonlocal`
/// (none here: the binding is the enclosing function's, which binds the name itself).
fn declared_away(t: &Tree, decls: &[NodeId], scope: NodeId, name: &str) -> Option<Option<NodeId>> {
    if scope.0 == 0 {
        return None;
    }
    for &d in decls {
        if scope_of(t, d) == scope && t.strs(d, "names").contains(&name) {
            return Some(if t.ty(d) == "Global" { Some(NodeId(0)) } else { None });
        }
    }
    None
}

/// Every node of the tree, each once: a walk over the children from the module. The tree is a tree, so each node is
/// pushed once and the loop ends after as many turns as the tree has nodes.
pub(crate) fn every_node(t: &Tree) -> Vec<NodeId> {
    let mut out = Vec::new();
    let mut todo = vec![NodeId(0)];
    while let Some(n) = todo.pop() {
        out.push(n);
        todo.extend(t.kids(n).iter().rev().copied());
    }
    out
}

/// The `global` and `nonlocal` statements among the nodes handed.
pub(crate) fn declarations(t: &Tree, all: &[NodeId]) -> Vec<NodeId> {
    all.iter().copied().filter(|&d| t.is(d, &["Global", "Nonlocal"])).collect()
}

/// The name a binding construct binds, where `n` is one.
fn bound_name(t: &Tree, n: NodeId) -> Option<String> {
    let ty = t.ty(n);
    if ty == "Name" {
        let ctx = t.node(n, "ctx").map(|c| t.ty(c));
        return match ctx {
            Some("Store") | Some("Del") => t.str_of(n, "id").map(str::to_string),
            _ => None,
        };
    }
    if t.is(n, &NAMED) || ty == "TypeVarTuple" {
        return t.str_of(n, "name").map(str::to_string);
    }
    if ty == "arg" {
        return t.str_of(n, "arg").map(str::to_string);
    }
    if ty == "MatchMapping" {
        return t.str_of(n, "rest").map(str::to_string);
    }
    if ty == "alias" {
        let asname = t.str_of(n, "asname");
        let name = t.str_of(n, "name")?;
        if let Some(a) = asname {
            return Some(a.to_string());
        }
        if name == "*" {
            return None;
        }
        // `import a.b` binds `a`; an import-from binds the name itself
        let from = t.parent(n).is_some_and(|p| t.ty(p) == "ImportFrom");
        return Some(if from { name.to_string() } else { name.split('.').next().unwrap_or(name).to_string() });
    }
    None
}

/// Every construct of the tree that binds a name, each once, with the name and the scope it binds it in, in the
/// order of a walk over the children from the module. A NamedExpr and a TypeAlias bind through their Name target,
/// which is given as itself. A NamedExpr's target inside a comprehension binds in the scope around the
/// comprehensions.
pub(crate) fn bindings(t: &Tree) -> Vec<Binding> {
    let all = every_node(t);
    let decls = declarations(t, &all);
    let mut out = Vec::new();
    for &n in &all {
        let name = match bound_name(t, n) {
            Some(x) => x,
            None => continue,
        };
        let mut scope = if t.ty(n) == "arg" { scope_of_arg(t, n) } else { scope_of(t, n) };
        let walrus = t.parent(n).is_some_and(|p| t.ty(p) == "NamedExpr" && t.node(p, "target") == Some(n));
        if walrus {
            while t.is(scope, &COMPREHENSIONS) {
                scope = scope_of(t, scope);
            }
        }
        match declared_away(t, &decls, scope, &name) {
            Some(Some(module)) => scope = module,
            Some(None) => continue,
            None => {}
        }
        out.push(Binding { node: n, name, scope });
    }
    out
}
