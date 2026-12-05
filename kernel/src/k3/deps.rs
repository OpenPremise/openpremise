//! Dependency lists and guards (x:462-704): `dependencies=` values, named immutable lists, ordinary dependencies,
//! `Depends`/`Security` guards (class guards and module-level instances included), their depth-first chains, the
//! dotted-receiver identity check (x:8043-8069) and parameter defaults (x:4944-4957). A guard is its index in
//! `K3View::guards`; a guard id is the declaration's value, compared with Python's `==` only.

use std::collections::BTreeSet;

use super::common::{FUNCS, LIBRARY_IMPORT, call_last, declared, first_tree, head_seg, last_seg, nk, refusal, rsplit1};
use super::objects::{qualify, resolve_local};
use super::view::{K3View, gget};
use super::{K3Result, NodeKey, PyErr, Refusal, py};
use crate::json::Value;
use crate::k2::queries::module_scope_nodes;
use crate::k2::{NodeId, Tree, bindings};

/// `_COPYING_METHODS` x:486.
const COPYING_METHODS: [&str; 11] =
    ["get", "post", "put", "delete", "patch", "options", "head", "trace", "api_route", "add_api_route", "include_router"];

/// `_dependency_guards(view, node, path, line, refusals)` x:462-483.
pub fn dependency_guards(
    v: &K3View,
    node: Option<&NodeKey>,
    path: &str,
    line: i64,
    refusals: &mut Vec<Refusal>,
) -> K3Result<Vec<Value>> {
    let mut out: Vec<Value> = Vec::new();
    let mut node: Option<NodeKey> = node.cloned();
    if let Some(n) = node.clone()
        && v.tree_of(&n).ty(n.node) == "Name"
    {
        let bound = named_dependency_list(v, path, &n)?;
        if bound.is_none() {
            let id = v.tree_of(&n).str_of(n.node, "id").unwrap_or("").to_string();
            refusals.push(refusal(
                "unresolved_call",
                "dependencies",
                "a dependencies list bound once at module scope and read only as dependencies= of FastAPI, APIRouter, \
                 include_router or a route registration",
                format!("{id} at {path}:{line}"),
                format!("{path}:{line}"),
            ));
        }
        node = bound;
    }
    if let Some(n) = node {
        let t = v.tree_of(&n);
        if t.is(n.node, &["List", "Tuple"]) {
            for el in t.list(n.node, "elts") {
                if let Some(g) = depends_guard(v, Some(&nk(t, el)))? {
                    for gid in depends_chain(v, g, &[])? {
                        if !py::py_in(&gid, &out) {
                            out.push(gid);
                        }
                    }
                }
            }
        }
    }
    Ok(out)
}

/// `_named_dependency_list(view, path, name)` x:489-515: the literal List/Tuple the name is bound to.
pub fn named_dependency_list(v: &K3View, path: &str, name: &NodeKey) -> K3Result<Option<NodeKey>> {
    let Some(tree) = v.tree(path) else { return Ok(None) };
    let id = v.tree_of(name).str_of(name.node, "id").unwrap_or("").to_string();
    if !py::bound_once(tree, &id) || name.tree != tree.id || !module_scope_nodes(tree)[name.node.0 as usize] {
        return Ok(None);
    }
    let hits: Vec<NodeId> = tree
        .list(NodeId(0), "body")
        .into_iter()
        .filter(|&n| {
            if tree.ty(n) != "Assign" {
                return false;
            }
            let targets = tree.list(n, "targets");
            targets.len() == 1 && tree.ty(targets[0]) == "Name" && tree.str_of(targets[0], "id") == Some(&id)
        })
        .collect();
    let value = match hits.as_slice() {
        [h] => match tree.node(*h, "value") {
            Some(x) if tree.is(x, &["List", "Tuple"]) => x,
            _ => return Ok(None),
        },
        _ => return Ok(None),
    };
    let mut as_kw: Vec<NodeId> = Vec::new();
    for c in tree.walk(NodeId(0)) {
        if tree.ty(c) == "Call" && copying_call(v, path, &nk(tree, c))? {
            for k in tree.list(c, "keywords") {
                if tree.str_of(k, "arg") == Some("dependencies") {
                    as_kw.extend(tree.node(k, "value"));
                }
            }
        }
    }
    if tree.walk(NodeId(0)).into_iter().any(|n| {
        tree.ty(n) == "Name" && tree.str_of(n, "id") == Some(&id) && tree.ctx(n) == "Load" && !as_kw.contains(&n)
    }) {
        return Ok(None);
    }
    for (other, tid) in v.loaded.view.trees.iter() {
        if other == path {
            continue;
        }
        let t = &v.loaded.arenas[tid];
        let named = t.walk(NodeId(0)).into_iter().any(|n| match t.ty(n) {
            "Name" => t.str_of(n, "id") == Some(&id),
            "Attribute" => t.str_of(n, "attr") == Some(&id),
            "alias" => last_seg(t.str_of(n, "name").unwrap_or("")) == id || t.str_of(n, "asname") == Some(&id),
            _ => false,
        });
        if named {
            return Ok(None);
        }
    }
    Ok(Some(nk(tree, value)))
}

/// `_copying_call(view, path, call)` x:518-529.
pub fn copying_call(v: &K3View, path: &str, call: &NodeKey) -> K3Result<bool> {
    let t = v.tree_of(call);
    let Some(f) = t.node(call.node, "func") else { return Ok(false) };
    match t.ty(f) {
        "Name" => Ok(matches!(t.str_of(f, "id"), Some("FastAPI" | "APIRouter"))),
        "Attribute" => {
            let Some(val) = t.node(f, "value").filter(|x| t.ty(*x) == "Name") else { return Ok(false) };
            let recv = t.str_of(val, "id").unwrap_or("");
            let attr = t.str_of(f, "attr").unwrap_or("");
            if recv == "fastapi" && matches!(attr, "FastAPI" | "APIRouter") {
                return Ok(true);
            }
            Ok(COPYING_METHODS.contains(&attr) && declared(v, &v.module_of(path), recv))
        }
        _ => Ok(false),
    }
}

/// `_plain_dependency(view, node)` x:549-574.
pub fn plain_dependency(v: &K3View, node: &NodeKey) -> K3Result<bool> {
    let t = v.tree_of(node);
    let n = node.node;
    if t.ty(n) != "Call" || !matches!(call_last(t, n)?.as_str(), "Depends" | "Security") {
        return Ok(false);
    }
    let args = t.list(n, "args");
    if !(args.len() == 1 && t.ty(args[0]) == "Name") {
        return Ok(false);
    }
    let kws = t.list(n, "keywords");
    if kws.len() > 1
        || kws.iter().any(|k| {
            t.str_of(*k, "arg") != Some("use_cache")
                || !t.node(*k, "value").is_some_and(|x| t.ty(x) == "Constant" && matches!(t.scalar(x, "value"), Some(Value::Bool(_))))
        })
    {
        return Ok(false);
    }
    let module = v.node_module(node);
    let paths = module.as_ref().and_then(|m| v.loaded.view.module_paths.get(m)).cloned().unwrap_or_default();
    if paths.len() != 1 {
        return Ok(false);
    }
    let module = module.unwrap_or_default();
    let tree = v.tree(&paths[0]).expect("a module path has a tree");
    let name = t.str_of(args[0], "id").unwrap_or("").to_string();
    let in_scope = node.tree == tree.id && module_scope_nodes(tree)[n.0 as usize];
    if !in_scope || !py::bound_once(tree, &name) {
        return Ok(false);
    }
    let qualified = resolve_local(v, &module, Some(&name));
    let function = qualified.as_deref().and_then(|q| v.def(q));
    let target_mod = qualified.as_deref().map(|q| rsplit1(q).0.to_string());
    let target_paths =
        target_mod.as_ref().and_then(|m| v.loaded.view.module_paths.get(m)).cloned().unwrap_or_default();
    let Some(function) = function else { return Ok(false) };
    let ft = v.tree_of(&function);
    if target_paths.len() != 1 || !ft.is(function.node, &FUNCS) || !ft.list(function.node, "decorator_list").is_empty() {
        return Ok(false);
    }
    let target_tree = v.tree(&target_paths[0]).expect("a module path has a tree");
    let fname = ft.str_of(function.node, "name").unwrap_or("");
    Ok(super::common::in_body(target_tree, &function)
        && py::bound_once(target_tree, fname)
        && (target_mod.as_deref() != Some(module.as_str()) || ft.line(function.node) < t.line(n)))
}

/// `_depends_guard(view, node)` x:577-590: the guard a `Depends(...)` / `Security(...)` call brings.
pub fn depends_guard(v: &K3View, node: Option<&NodeKey>) -> K3Result<Option<usize>> {
    let Some(node) = node else { return Ok(None) };
    let t = v.tree_of(node);
    let n = node.node;
    if t.ty(n) != "Call" || !matches!(call_last(t, n)?.as_str(), "Depends" | "Security") {
        return Ok(None);
    }
    let args = t.list_holes(n, "args");
    let Some(Some(arg)) = args.first().copied() else { return Ok(None) };
    if t.ty(arg) == "Call" {
        // `Depends(RoleChecker([...]))`: a declared class guard instance
        return class_guard(v, v.node_module(node).as_deref(), Some(&nk(t, arg)));
    }
    let arg_name = py::name(t, Some(arg))?;
    let mut g = v.guard_by_name(arg_name.as_deref(), &["dependency"])?;
    if let Some(gi) = g
        && !receiver_ok(v, v.node_module(node).as_deref(), arg_name.as_deref(), gi)?
    {
        g = None;
    }
    if let Some(gi) = g
        && class_defined(v, gi)?
    {
        g = None;
    }
    if g.is_none() && t.ty(arg) == "Name" {
        let id = t.str_of(arg, "id").unwrap_or("");
        g = match instance_call(v, v.node_module(node).as_deref(), id) {
            Some((home, call)) => class_guard(v, Some(&home), Some(&call))?,
            None => class_guard(v, None, None)?,
        };
    }
    Ok(g)
}

/// `_class_defined(view, guard)` x:593-596.
pub fn class_defined(v: &K3View, guard: usize) -> K3Result<bool> {
    let d = match gget(&v.guards[guard], "definition") {
        Some(x) if x.truthy() => match x {
            Value::Str(s) => s.as_str(),
            _ => return Err(PyErr::Attribute.into()),
        },
        _ => "",
    };
    if d.ends_with(".__call__") {
        return Ok(true);
    }
    Ok(v.def(d).is_some_and(|n| v.tree_of(&n).ty(n.node) == "ClassDef"))
}

/// `_class_guard(view, mod, call)` x:627-641.
pub fn class_guard(v: &K3View, module: Option<&str>, call: Option<&NodeKey>) -> K3Result<Option<usize>> {
    let Some(call) = call else { return Ok(None) };
    let t = v.tree_of(call);
    if t.ty(call.node) != "Call" {
        return Ok(None);
    }
    let cn = py::call_name(t, Some(call.node))?;
    let q = qualify(v, module, cn.as_deref());
    let Some(q) = q else { return Ok(None) };
    if !v.def(&q).is_some_and(|n| v.tree_of(&n).ty(n.node) == "ClassDef") {
        return Ok(None);
    }
    for (i, g) in v.guards.iter().enumerate() {
        // `d = g.get("definition") or ""` is read for every guard; `.endswith` only after the form test
        let d = gget(g, "definition").filter(|x| x.truthy());
        if gget(g, "form").and_then(Value::as_str) != Some("dependency") {
            continue;
        }
        let d = match d {
            None => "",
            Some(Value::Str(s)) => s.as_str(),
            Some(_) => return Err(PyErr::Attribute.into()),
        };
        let base = d.strip_suffix(".__call__").unwrap_or(d);
        if base != q {
            continue;
        }
        match gget(g, "role").filter(|x| x.truthy()) {
            None => return Ok(Some(i)),
            Some(role) => {
                let roles = literal_roles(t, call.node);
                // `{g["role"]}` is built after `_literal_roles(call)`: an unhashable role raises there
                let role = match role {
                    Value::Arr(_) | Value::Obj(_) => return Err(PyErr::Type.into()),
                    Value::Str(s) => Some(s),
                    _ => None,
                };
                if let (Some(rs), Some(role)) = (roles, role)
                    && rs.len() == 1
                    && rs.contains(role)
                {
                    return Ok(Some(i));
                }
            }
        }
    }
    Ok(None)
}

/// `_literal_roles(call)` x:644-658: None when any argument is not a constant.
pub fn literal_roles(t: &Tree, call: NodeId) -> Option<BTreeSet<String>> {
    let mut out = BTreeSet::new();
    let mut stack = t.list(call, "args");
    for k in t.list(call, "keywords") {
        stack.extend(t.node(k, "value"));
    }
    while let Some(n) = stack.pop() {
        match t.ty(n) {
            "List" | "Tuple" | "Set" => stack.extend(t.list(n, "elts")),
            "Constant" => {
                if let Some(s) = t.str_of(n, "value") {
                    out.insert(s.to_string());
                }
            }
            _ => return None,
        }
    }
    Some(out)
}

/// `_instance_call(view, mod, name)` x:661-672: `(module, call)` for a single `name = Class(...)`.
pub fn instance_call(v: &K3View, module: Option<&str>, name: &str) -> Option<(String, NodeKey)> {
    let q = qualify(v, module, Some(name)).unwrap_or_default();
    let (home, last) = rsplit1(&q);
    let paths = v.loaded.view.module_paths.get(&home.to_string()).cloned().unwrap_or_default();
    if paths.len() != 1 {
        return None;
    }
    if module != Some(home) {
        // `_bindings(view.trees.get((view.module_paths.get(mod) or [""])[0]), name)`
        let mod_tree = module
            .and_then(|m| v.loaded.view.module_paths.get(&m.to_string()))
            .and_then(|ps| ps.first())
            .and_then(|p| v.tree(p));
        if mod_tree.is_some_and(|t| !bindings(t, name).is_empty()) {
            return None;
        }
    }
    let tree = v.tree(&paths[0]).expect("a module path has a tree");
    let hits: Vec<NodeId> = tree
        .list(NodeId(0), "body")
        .into_iter()
        .filter_map(|n| {
            if tree.ty(n) != "Assign" {
                return None;
            }
            let targets = tree.list(n, "targets");
            let value = tree.node(n, "value")?;
            (targets.len() == 1
                && tree.ty(targets[0]) == "Name"
                && tree.str_of(targets[0], "id") == Some(last)
                && tree.ty(value) == "Call")
                .then_some(value)
        })
        .collect();
    match hits.as_slice() {
        [h] if bindings(tree, last).len() == 1 => Some((home.to_string(), nk(tree, *h))),
        _ => None,
    }
}

/// `_depends_chain(view, guard, _seen)` x:683-701: depth first, then the guard's own id.
pub fn depends_chain(v: &K3View, guard: usize, seen: &[Value]) -> K3Result<Vec<Value>> {
    let mut out: Vec<Value> = Vec::new();
    let f = v.definition_node(guard)?;
    let id = || gget(&v.guards[guard], "id").cloned().ok_or(super::Stop::Raises(PyErr::Key));
    if let Some(f) = f
        && v.tree_of(&f).is(f.node, &FUNCS)
        && !py::py_in(&id()?, seen)
    {
        let t = v.tree_of(&f);
        let mut dflts: Vec<NodeId> = Vec::new();
        if let Some(a) = t.node(f.node, "args") {
            dflts.extend(t.list(a, "defaults"));
            dflts.extend(t.list(a, "kw_defaults"));
        }
        let mut seen2: Vec<Value> = seen.to_vec();
        seen2.push(id()?);
        for d in dflts {
            if let Some(sub) = depends_guard(v, Some(&nk(t, d)))? {
                for gid in depends_chain(v, sub, &seen2)? {
                    if !py::py_in(&gid, &out) {
                        out.push(gid);
                    }
                }
            }
        }
    }
    let own = id()?;
    if !py::py_in(&own, &out) {
        out.push(own);
    }
    Ok(out)
}

/// `_receiver_ok(view, mod, dotted, g)` x:8043-8069.
pub fn receiver_ok(v: &K3View, module: Option<&str>, dotted: Option<&str>, guard: usize) -> K3Result<bool> {
    let (Some(module), Some(dotted)) = (module, dotted.filter(|d| d.contains('.'))) else { return Ok(true) };
    let (recv, last) = rsplit1(dotted);
    let imports = v.loaded.view.module_imports.get(&module.to_string());
    if !imports.is_some_and(|d| d.contains(&head_seg(recv).to_string())) {
        return Ok(false);
    }
    match first_tree(v, module) {
        Some(tree) if py::bound_once(tree, head_seg(recv)) => {}
        _ => return Ok(false),
    }
    let q = resolve_local(v, module, Some(recv)).unwrap_or_default();
    let g = &v.guards[guard];
    if let Some(Value::Str(definition)) = gget(g, "definition")
        && !definition.is_empty()
    {
        let mut full = format!("{q}.{last}");
        for _ in 0..8 {
            if full == *definition || definition.starts_with(&format!("{full}.")) {
                return Ok(true);
            }
            let (head, tail) = rsplit1(&full);
            let next = v
                .loaded
                .view
                .module_imports
                .get(&head.to_string())
                .and_then(|d| d.get(&tail.to_string()))
                .cloned();
            match next {
                None => return Ok(false),
                Some(n) => full = n,
            }
        }
        return Ok(false);
    }
    let lib = match gget(g, "library") {
        Some(Value::Obj(m)) => crate::json::get(m, "name"),
        _ => None,
    };
    let Some(lib) = lib.filter(|l| l.truthy()) else { return Ok(false) };
    let Value::Str(lib) = lib else { return Err(PyErr::Attribute.into()) };
    let low = py::lower(lib);
    let want = match LIBRARY_IMPORT.iter().find(|(k, _)| *k == low) {
        Some((_, x)) => x.to_string(),
        None => py::lower(lib).replace('-', "_"),
    };
    Ok(head_seg(&q) == want)
}

/// `_param_defaults(fn)` x:4944-4957: `(arg, value)` pairs, the kw-only ones aligned through `list_holes`.
pub fn param_defaults(t: &Tree, f: NodeId) -> Vec<(NodeId, NodeId)> {
    if !t.is(f, &FUNCS) {
        return Vec::new();
    }
    let Some(a) = t.node(f, "args") else { return Vec::new() };
    let mut pos = t.list(a, "posonlyargs");
    pos.extend(t.list(a, "args"));
    let defaults = t.list(a, "defaults");
    let start = pos.len().saturating_sub(defaults.len());
    let mut out: Vec<(NodeId, NodeId)> = pos[start..].iter().copied().zip(defaults).collect();
    let kwonly = t.list(a, "kwonlyargs");
    for (k, d) in kwonly.iter().zip(t.list_holes(a, "kw_defaults")) {
        if let Some(d) = d {
            out.push((*k, d));
        }
    }
    // `arg: Annotated[T, Depends(g)]` binds the same dependency as `arg = Depends(g)`
    for arg in pos.iter().chain(kwonly.iter()) {
        let Some(ann) = t.node(*arg, "annotation") else { continue };
        if t.ty(ann) != "Subscript" {
            continue;
        }
        // `_name` recurses once per attribute. K3 does not model CPython's frame limit: on an input nested past it
        // the previous implementation raises RecursionError and has no artifact, and K3, where the input has a
        // snapshot, writes one
        let head = py::name(t, t.node(ann, "value")).unwrap_or(None).unwrap_or_default();
        if last_seg(&head) != "Annotated" {
            continue;
        }
        let Some(sl) = t.node(ann, "slice").filter(|s| t.ty(*s) == "Tuple") else { continue };
        for m in t.list(sl, "elts").into_iter().skip(1) {
            if t.ty(m) == "Call" {
                out.push((*arg, m));
            }
        }
    }
    out
}
