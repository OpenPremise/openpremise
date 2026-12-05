//! The include/mount graph and registration recognisers: U29 call bindings (x:1559-1628), declared-object resolution
//! (x:3118-3170), the composition calls in the old core's order (x:3173-3268), bound and parameter registration
//! (x:1478-1538), the registration and unknown-form recognisers (x:1631-1671) and constructor middleware
//! (x:2797-2832).

use std::collections::{BTreeSet, HashMap};

use super::common::{
    FUNCS, HTTP_METHODS, REGISTRATION_FORMS, UNKNOWN_REGISTRATION_ATTRS, attr_form, call_last, declared, in_body,
    last_seg, nk, partition, refusal, route_attr, rsplit1,
};
use super::objects::{is_factory, local_apps};
use super::view::K3View;
use super::{AppObject, Bound, EdgeKind, K3Result, NodeKey, ObjKey, ObjKind, PyAtom, PyErr, Refusal, py};
use crate::json::Value;
use crate::k2::queries::{param_names, walk_own};
use crate::k2::view::imports;
use crate::k2::{NodeId, PyDict, Tree, module_bindings};

/// The declared objects `_app_objects` returns.
pub type Objs = PyDict<ObjKey, AppObject>;

/// One U29 binding: parameter -> declared object or the chain's root, in Python dict order.
pub type Binding = PyDict<String, Bound>;

/// One composition call: `(path, call, parent, child)` (x:3255).
#[derive(Clone, Debug)]
pub struct Composition {
    pub path: String,
    pub call: NodeKey,
    pub parent: Option<ObjKey>,
    pub child: ObjKey,
}

/// One bound route decorator (x:1536): `(path, configure def, decorated def, decorator call, key or None)` but the
/// configure def, which nothing reads.
#[derive(Clone, Debug)]
pub struct BoundDecorator {
    pub path: String,
    pub def: NodeKey,
    pub decorator: NodeKey,
    pub key: Option<ObjKey>,
}

fn okey(module: &str, name: &str) -> ObjKey {
    ObjKey { module: module.to_string(), name: name.to_string() }
}

/// `bound[recv]` read as a parent: None for `_ROOT`.
fn bound_parent(b: &Bound) -> Option<ObjKey> {
    match b {
        Bound::Obj(k) => Some(k.clone()),
        Bound::Root => None,
    }
}

/// A def's `name`.
fn def_name(t: &Tree, f: NodeId) -> &str {
    t.str_of(f, "name").unwrap_or("")
}

/// `_call_bindings(view, objs, fn, mod, every)` x:1591-1623.
pub fn call_bindings(v: &K3View, objs: &Objs, f: &NodeKey, module: &str, every: bool) -> K3Result<Vec<Binding>> {
    let ft = v.tree_of(f);
    let key = format!("{module}.{}", def_name(ft, f.node));
    let all = v.call_sites()?;
    let sites = all.get(&key).map(Vec::as_slice).unwrap_or(&[]);
    if !every && sites.len() != 1 {
        return Ok(Vec::new());
    }
    if !every {
        let s = &sites[0];
        if !s.direct {
            return Ok(Vec::new());
        }
        if let Some(enc) = &s.enclosing
            && !is_factory(v, &s.module, enc)?
        {
            return Ok(Vec::new());
        }
    }
    let params = param_names(ft, f.node);
    let mut out = Vec::new();
    for s in sites {
        let tree = v.tree(&s.path).expect("a call site's path has a tree");
        let imps = imports(tree, &s.module, Some(&s.path));
        let local: BTreeSet<String> = match &s.enclosing {
            Some(e) => local_apps(v.tree_of(e), e.node)?,
            None => BTreeSet::new(),
        };
        let ct = v.tree_of(&s.call);
        let mut pairs: Vec<(String, NodeId)> =
            params.iter().cloned().zip(ct.list(s.call.node, "args")).collect();
        for k in ct.list(s.call.node, "keywords") {
            if let (Some(arg), Some(val)) = (ct.str_of(k, "arg").filter(|a| !a.is_empty()), ct.node(k, "value")) {
                pairs.push((arg.to_string(), val));
            }
        }
        let mut b: Binding = PyDict::new();
        for (pname, value) in pairs {
            let name = py::name(ct, Some(value))?;
            if let Some(k) = object_key(objs, &s.module, &imps, name.as_deref()) {
                b.insert(pname, Bound::Obj(k));
            } else if let Some(enc) = &s.enclosing
                && name.as_ref().is_some_and(|n| local.contains(n))
            {
                let et = v.tree_of(enc);
                let fk = v.factory_keys.get(&format!("{}.{}", s.module, def_name(et, enc.node)));
                let bound = match fk {
                    Some((k, Some(ret))) if Some(ret) == name.as_ref() => Bound::Obj(k.clone()),
                    _ => Bound::Root,
                };
                b.insert(pname, bound);
            }
        }
        if b.len() > 0 {
            out.push(b);
        }
    }
    Ok(out)
}

/// `_object_key(objs, mod, imports, dotted)` x:3118-3131.
pub fn object_key(objs: &Objs, module: &str, imports: &PyDict<String, String>, dotted: Option<&str>) -> Option<ObjKey> {
    let dotted = dotted.filter(|d| !d.is_empty())?;
    let own = okey(module, dotted);
    if objs.contains(&own) {
        return Some(own);
    }
    let (head, rest) = partition(dotted);
    let q = imports.get(&head.to_string())?;
    let full = if rest.is_empty() { q.clone() } else { format!("{q}.{rest}") };
    let (m, name) = rsplit1(&full);
    let k = okey(m, name);
    objs.contains(&k).then_some(k)
}

/// `_resolve_declared(view, objs, mod, dotted, depth)` x:3134-3156.
pub fn resolve_declared(v: &K3View, objs: &Objs, module: &str, dotted: Option<&str>, depth: u32) -> Option<ObjKey> {
    let dotted = dotted.filter(|d| !d.is_empty())?;
    if depth > 8 {
        return None;
    }
    let own = okey(module, dotted);
    if objs.contains(&own) {
        return Some(own);
    }
    let (head, rest) = partition(dotted);
    if depth > 0 {
        // a re-export hop must bind the name it passes on exactly once
        let hop = v.loaded.view.modules.get(&module.to_string()).and_then(|p| v.tree(p));
        if !hop.is_some_and(|t| module_bindings(t, head) == Some(1)) {
            return None;
        }
    }
    let target = v.loaded.view.module_imports.get(&module.to_string()).and_then(|d| d.get(&head.to_string()))?;
    let full = if rest.is_empty() { target.clone() } else { format!("{target}.{rest}") };
    let parts: Vec<&str> = full.split('.').collect();
    for i in (1..parts.len()).rev() {
        let m = parts[..i].join(".");
        if v.loaded.view.modules.contains(&m) {
            return resolve_declared(v, objs, &m, Some(&parts[i..].join(".")), depth + 1);
        }
    }
    None
}

/// `_decorator_key(view, objs, mod, tree, obj)` x:3159-3170.
pub fn decorator_key(v: &K3View, objs: &Objs, module: &str, t: &Tree, obj: Option<&str>) -> Option<ObjKey> {
    let obj = obj.filter(|o| !o.is_empty())?;
    let own = okey(module, obj);
    if objs.contains(&own) {
        return Some(own);
    }
    let key = resolve_declared(v, objs, module, Some(obj), 0)?;
    (module_bindings(t, partition(obj).0) == Some(1)).then_some(key)
}

/// `_mount_child(call)` x:3173-3175.
pub fn mount_child(t: &Tree, call: NodeId) -> Option<NodeId> {
    let args = t.list(call, "args");
    if args.len() > 1 { Some(args[1]) } else { py::kw(t, call, "app") }
}

/// `_mount_prefix(call)` x:3178-3180.
pub fn mount_prefix(t: &Tree, call: NodeId) -> Option<NodeId> {
    match t.list(call, "args").first() {
        Some(a) => Some(*a),
        None => py::kw(t, call, "path"),
    }
}

/// The child expression of a composition call: `args[0]` for include_router (x:3187), `_mount_child` for mount.
fn child_of(t: &Tree, call: NodeId, kind: EdgeKind) -> Option<NodeId> {
    match kind {
        EdgeKind::Include => t.list(call, "args").first().copied(),
        EdgeKind::Mount => mount_child(t, call),
    }
}

/// `_composition_calls(view, objs, suffix, child_of)` x:3198-3256: BFS at tree scope, LIFO (`_walk_own`) at def
/// scope.
pub fn composition_calls(v: &K3View, objs: &Objs, kind: EdgeKind) -> K3Result<Vec<Composition>> {
    let suffix = match kind {
        EdgeKind::Include => ".include_router",
        EdgeKind::Mount => ".mount",
    };
    let mut out = Vec::new();
    for (path, tid) in v.loaded.view.trees.iter() {
        let tree = &v.loaded.arenas[tid];
        let module = v.module_of(path);
        let imps = imports(tree, &module, Some(path));
        let root = NodeId(0);
        let mut scopes = vec![root];
        scopes.extend(tree.walk(root).into_iter().filter(|n| tree.is(*n, &FUNCS)));
        for scope in scopes {
            let at_tree = scope == root;
            let scope_key = nk(tree, scope);
            let local: BTreeSet<String> = if at_tree { BTreeSet::new() } else { local_apps(tree, scope)? };
            // U29 rule 1: a module-level function's first binding
            let mut bound: Binding = PyDict::new();
            if !at_tree
                && in_body(tree, &scope_key)
                && let Some(b) = call_bindings(v, objs, &scope_key, &module, false)?.into_iter().next()
            {
                bound = b;
            }
            // the innermost loop around each call (a later, deeper loop overwrites)
            let mut loops: HashMap<NodeId, NodeId> = HashMap::new();
            for lp in tree.walk(scope) {
                if tree.is(lp, &["For", "AsyncFor", "While"]) {
                    for stmt in tree.list(lp, "body") {
                        for c in tree.walk(stmt) {
                            if tree.ty(c) == "Call" {
                                loops.insert(c, lp);
                            }
                        }
                    }
                }
            }
            for node in tree.list(scope, "body") {
                let calls = if at_tree { tree.walk(node) } else { walk_own(tree, node) };
                for call in calls {
                    if tree.ty(call) != "Call" {
                        continue;
                    }
                    let Some(n) = py::call_name(tree, Some(call))? else { continue };
                    if n.is_empty() || !n.ends_with(suffix) {
                        continue;
                    }
                    let recv = &n[..n.len() - suffix.len()];
                    let child_name = py::name(tree, child_of(tree, call, kind))?;
                    let mut children: Vec<Option<ObjKey>> = Vec::new();
                    match loops.get(&call) {
                        None => children.push(object_key(objs, &module, &imps, child_name.as_deref())),
                        Some(&lp) => {
                            let target = tree.node(lp, "target").filter(|x| tree.ty(*x) == "Name");
                            let iter = tree.node(lp, "iter").filter(|x| tree.is(*x, &["List", "Tuple"]));
                            if tree.ty(lp) == "For"
                                && let (Some(target), Some(iter)) = (target, iter)
                                && child_name.is_some()
                                && child_name.as_deref() == tree.str_of(target, "id")
                                && !tree.list(iter, "elts").is_empty()
                            {
                                for e in tree.list(iter, "elts") {
                                    let en = py::name(tree, Some(e))?;
                                    children.push(object_key(objs, &module, &imps, en.as_deref()));
                                }
                            }
                        }
                    }
                    if children.is_empty() || children.iter().any(Option::is_none) {
                        continue;
                    }
                    let mut parent = object_key(objs, &module, &imps, Some(recv));
                    if let Some(b) = bound.get(&recv.to_string()) {
                        // a U29-bound parameter wins over a module name it shadows
                        parent = bound_parent(b);
                    } else if parent.is_some() && !at_tree && !is_factory(v, &module, &scope_key)? {
                        continue; // the declared app named inside a plain function
                    }
                    if parent.is_none() && local.contains(recv) && !at_tree {
                        let fk = v.factory_keys.get(&format!("{module}.{}", def_name(tree, scope)));
                        match fk {
                            Some((k, Some(ret))) if ret == recv => parent = Some(k.clone()),
                            _ => continue, // a factory whose result no declared object names
                        }
                    } else if parent.is_none() && !local.contains(recv) {
                        match bound.get(&recv.to_string()) {
                            None => continue,
                            Some(b) => parent = bound_parent(b),
                        }
                    }
                    if at_tree {
                        // read under its own function scope: some def between the call and the statement
                        let mut up = Some(call);
                        let mut in_def = false;
                        while let Some(u) = up {
                            if tree.is(u, &FUNCS) {
                                in_def = true;
                                break;
                            }
                            if u == node {
                                break;
                            }
                            up = tree.parent(u);
                        }
                        if in_def {
                            continue;
                        }
                    }
                    for child in children.into_iter().flatten() {
                        out.push(Composition {
                            path: path.clone(),
                            call: nk(tree, call),
                            parent: parent.clone(),
                            child,
                        });
                    }
                }
            }
        }
    }
    Ok(out)
}

/// `include_calls(view, objs)` x:3183-3187.
pub fn include_calls(v: &K3View, objs: &Objs) -> K3Result<Vec<Composition>> {
    composition_calls(v, objs, EdgeKind::Include)
}

/// `mount_calls(view, objs)` x:3190-3195: children of kind "app" only.
pub fn mount_calls(v: &K3View, objs: &Objs) -> K3Result<Vec<Composition>> {
    let all = composition_calls(v, objs, EdgeKind::Mount)?;
    let mut out = Vec::new();
    for c in all {
        match objs.get(&c.child) {
            Some(o) if o.kind == ObjKind::App => out.push(c),
            Some(_) => {}
            None => return Err(PyErr::Key.into()),
        }
    }
    Ok(out)
}

/// `_composer_loop(loop, parent)` x:1201-1214 (L holds For/AsyncFor only, k3.py 2607819f).
pub fn composer_loop(t: &Tree, lp: NodeId) -> K3Result<bool> {
    let Some(target) = t.node(lp, "target") else { return Err(PyErr::Attribute.into()) };
    if t.ty(target) != "Name" {
        return Ok(false);
    }
    let id = t.str_of(target, "id").unwrap_or("");
    let mut uses = Vec::new();
    for st in t.list(lp, "body") {
        for n in t.walk(st) {
            if t.ty(n) == "Name" && t.str_of(n, "id") == Some(id) && t.ctx(n) == "Load" {
                uses.push(n);
            }
        }
    }
    for n in &uses {
        let ok = t.parent(*n).is_some_and(|call| {
            t.ty(call) == "Call"
                && t.node(call, "func").is_some_and(|f| {
                    t.ty(f) == "Attribute" && matches!(t.str_of(f, "attr"), Some("include_router" | "mount"))
                })
                && t.list(call, "args").contains(n)
        });
        if !ok {
            return Ok(false);
        }
    }
    Ok(!uses.is_empty())
}

/// `_is_bound_registration(node, bound)` x:1478-1484.
pub fn is_bound_registration(t: &Tree, node: NodeId, bound: &Binding) -> K3Result<bool> {
    let n = if t.ty(node) == "Call" { py::call_name(t, Some(node))? } else { None };
    let Some(n) = n.filter(|x| x.contains('.')) else { return Ok(false) };
    let (obj, attr) = rsplit1(&n);
    Ok(bound.contains(&obj.to_string())
        && (HTTP_METHODS.contains(&attr) || matches!(attr, "api_route" | "add_api_route" | "include_router" | "mount")))
}

/// `_is_parameter_registration(view, objs, fn, mod, node)` x:1487-1507.
pub fn is_parameter_registration(v: &K3View, objs: &Objs, f: &NodeKey, module: &str, node: &NodeKey) -> K3Result<bool> {
    let t = v.tree_of(node);
    if t.ty(node.node) != "Call" {
        return Ok(false);
    }
    let n = py::call_name(t, Some(node.node))?;
    let Some(n) = n.filter(|x| x.contains('.')) else { return Ok(false) };
    let (obj, attr) = rsplit1(&n);
    let ft = v.tree_of(f);
    if !param_names(ft, f.node).iter().any(|p| p == obj) {
        return Ok(false);
    }
    let any_bound = |v: &K3View| -> K3Result<bool> {
        Ok(call_bindings(v, objs, f, module, true)?.iter().any(|b| b.contains(&obj.to_string())))
    };
    if route_attr(attr) {
        return any_bound(v);
    }
    if attr != "include_router" && attr != "mount" {
        return Ok(false);
    }
    let child = if attr == "mount" { mount_child(t, node.node) } else { t.list(node.node, "args").first().copied() };
    let mpath = v.loaded.view.modules.get(&module.to_string()).cloned();
    let Some(tree) = mpath.as_deref().and_then(|p| v.tree(p)) else { return Ok(false) };
    let imps = imports(tree, module, mpath.as_deref());
    let child_name = py::name(t, child)?;
    if object_key(objs, module, &imps, child_name.as_deref()).is_none() {
        return Ok(false);
    }
    any_bound(v)
}

/// `bound_route_decorators(view, objs)` x:1510-1538.
pub fn bound_route_decorators(v: &K3View, objs: &Objs) -> K3Result<Vec<BoundDecorator>> {
    let mut out = Vec::new();
    for (path, tid) in v.loaded.view.trees.iter() {
        let tree = &v.loaded.arenas[tid];
        let module = v.module_of(path);
        for scope in tree.list(NodeId(0), "body") {
            if !tree.is(scope, &FUNCS) {
                continue;
            }
            let scope_key = nk(tree, scope);
            let mut bound: Binding =
                call_bindings(v, objs, &scope_key, &module, false)?.into_iter().next().unwrap_or_else(PyDict::new);
            if let Some((k, Some(ret))) = v.factory_keys.get(&format!("{module}.{}", def_name(tree, scope)))
                && !ret.is_empty()
            {
                // R3124: a decorator on the factory's own local registers on the declared app
                bound.insert(ret.clone(), Bound::Obj(k.clone()));
            }
            if bound.len() == 0 {
                continue;
            }
            for f in tree.list(scope, "body") {
                if !tree.is(f, &FUNCS) {
                    continue;
                }
                for d in tree.list(f, "decorator_list") {
                    let n = py::call_name(tree, Some(d))?;
                    let Some(n) = n.filter(|x| tree.ty(d) == "Call" && x.contains('.')) else { continue };
                    let (obj, attr) = rsplit1(&n);
                    if let Some(b) = bound.get(&obj.to_string())
                        && route_attr(attr)
                    {
                        out.push(BoundDecorator {
                            path: path.clone(),
                            def: nk(tree, f),
                            decorator: nk(tree, d),
                            key: bound_parent(b),
                        });
                        break;
                    }
                }
            }
        }
    }
    Ok(out)
}

/// `_is_registration(view, node, mod, mount)` x:1631-1645.
pub fn is_registration(v: &K3View, node: &NodeKey, module: &str, mount: bool) -> K3Result<bool> {
    let t = v.tree_of(node);
    if t.ty(node.node) != "Call" {
        return Ok(false);
    }
    let n = py::call_name(t, Some(node.node))?;
    let Some(n) = n.filter(|x| x.contains('.')) else { return Ok(false) };
    let (obj, attr) = rsplit1(&n);
    let form = HTTP_METHODS.contains(&attr)
        || matches!(attr, "api_route" | "add_api_route" | "include_router")
        || (mount && attr == "mount");
    if !(declared(v, module, obj) && form) {
        return Ok(false);
    }
    if attr == "mount" {
        let args = t.list(node.node, "args");
        let sub = if args.len() > 1 {
            Some(args[1])
        } else {
            t.list(node.node, "keywords")
                .into_iter()
                .find(|k| t.str_of(*k, "arg") == Some("app"))
                .and_then(|k| t.node(k, "value"))
        };
        let name = py::name(t, sub)?;
        let Some(name) = name.filter(|x| !x.is_empty()) else { return Ok(false) };
        let short = last_seg(&name);
        return Ok(v.app_objects.iter().any(|(k, _)| matches!(&k.1, PyAtom::Str(s) if s == short)));
    }
    Ok(true)
}

/// `find_unknown_registration_forms(view)` x:1652-1671, over the declared app_objects.
pub fn find_unknown_registration_forms(v: &K3View) -> K3Result<Vec<Refusal>> {
    let mut out = Vec::new();
    let forms = REGISTRATION_FORMS.join(", ");
    for (path, tid) in v.loaded.view.trees.iter() {
        let tree = &v.loaded.arenas[tid];
        let module = v.module_of(path);
        for node in tree.walk(NodeId(0)) {
            let n = py::call_name(tree, Some(node))?;
            let Some(n) = n.filter(|x| x.contains('.')) else { continue };
            let (obj, attr) = rsplit1(&n);
            let obj = obj.strip_suffix(".router").unwrap_or(obj);
            if !declared(v, &module, obj) {
                continue;
            }
            let unlisted = attr_form(attr).is_some_and(|f| !REGISTRATION_FORMS.contains(&f));
            if UNKNOWN_REGISTRATION_ATTRS.contains(&attr) || unlisted {
                out.push(refusal("unknown_registration_form", "registration", &forms, n.clone(), path.clone()));
            }
        }
    }
    Ok(out)
}

/// `constructor_middlewares(mod, node, objs)` x:2797-2807: `(key, Middleware call)` in list order.
pub fn constructor_middlewares(t: &Tree, module: &str, node: NodeId, objs: &Objs) -> K3Result<Vec<(ObjKey, NodeId)>> {
    if t.ty(node) != "Assign" {
        return Ok(Vec::new());
    }
    let targets = t.list(node, "targets");
    if !(targets.len() == 1 && t.ty(targets[0]) == "Name") {
        return Ok(Vec::new());
    }
    let key = okey(module, t.str_of(targets[0], "id").unwrap_or(""));
    if !objs.contains(&key) {
        return Ok(Vec::new());
    }
    let Some(value) = t.node(node, "value").filter(|x| t.ty(*x) == "Call") else { return Ok(Vec::new()) };
    if call_last(t, value)? != "FastAPI" {
        return Ok(Vec::new());
    }
    let elts = match py::kw(t, value, "middleware") {
        Some(m) if t.is(m, &["List", "Tuple", "Set"]) => t.list(m, "elts"),
        _ => Vec::new(),
    };
    let mut out = Vec::new();
    for m in elts {
        if t.ty(m) == "Call" && call_last(t, m)? == "Middleware" && !t.list(m, "args").is_empty() {
            out.push((key.clone(), m));
        }
    }
    Ok(out)
}

/// A guard's `["id"]` (KeyError when absent).
fn guard_id(v: &K3View, g: usize) -> K3Result<Value> {
    super::view::gget(&v.guards[g], "id").cloned().ok_or(super::Stop::Raises(PyErr::Key))
}

/// `find_middleware_bindings(view, objs)` x:2810-2832: key -> guard ids, in binding order.
pub fn find_middleware_bindings(v: &K3View, objs: &Objs) -> K3Result<PyDict<ObjKey, Vec<Value>>> {
    let mut out: PyDict<ObjKey, Vec<Value>> = PyDict::new();
    for (path, tid) in v.loaded.view.trees.iter() {
        let tree = &v.loaded.arenas[tid];
        let module = v.module_of(path);
        for node in tree.list(NodeId(0), "body") {
            for (key, m) in constructor_middlewares(tree, &module, node, objs)? {
                let first = tree.list(m, "args")[0];
                let g = v.guard_by_name(py::name(tree, Some(first))?.as_deref(), &["middleware"])?;
                if let Some(g) = g {
                    let ids = v.test_guard_effect(path, vec![guard_id(v, g)?], "middleware", &nk(tree, m));
                    out.setdefault(key, Vec::new()).extend(ids);
                }
            }
        }
        for node in tree.walk(NodeId(0)) {
            let n = py::call_name(tree, Some(node))?;
            let Some(n) = n.filter(|x| !x.is_empty()) else { continue };
            let args = tree.list(node, "args");
            let Some(obj) = n.strip_suffix(".add_middleware") else { continue };
            if args.is_empty() {
                continue;
            }
            let key = okey(&module, obj);
            if !objs.contains(&key) {
                continue;
            }
            let g = v.guard_by_name(py::name(tree, Some(args[0]))?.as_deref(), &["middleware"])?;
            if let Some(g) = g {
                let ids = v.test_guard_effect(path, vec![guard_id(v, g)?], "middleware", &nk(tree, node));
                out.setdefault(key, Vec::new()).extend(ids);
            }
        }
    }
    Ok(out)
}
