//! The shared guard denial rule, gd:1-420 less K2's three (gd:174-236, re-exported from k2::identity), moved
//! unchanged behind its three exports (`decode_key`, `verifying_decode`, `denies_directly`) and the six
//! names extract reads (`resolve_import_from`, `gd_bound_once`, `gd_module_bindings`, `last_binding_instance`,
//! `authlib_decode`, `stored_elsewhere`).
//!
//! Each walk keeps the old one's order: `own` is the LIFO stack of gd:113-121, and the rule's `any` folds stop at the
//! first true in that order, so an AttributeError a later item would raise is never reached, as on the old side.

use std::collections::{HashMap, HashSet};

use super::{LIST_OR_TUPLE, LitKinds, ModuleCtx, Py, Raised, dotted, dynamic_reach, module_imports};
use crate::json::Value;
use crate::k2::tree::{DEFS, SCOPES};
use crate::k2::{NodeId, PyDict, Tree};

const ROOT: NodeId = NodeId(0);

/// gd:40-42 `_TRIES` and `_ENCLOSERS`.
const TRIES: [&str; 2] = ["Try", "TryStar"];
const ENCLOSERS_OR_HANDLER: [&str; 5] = ["Try", "TryStar", "With", "AsyncWith", "ExceptHandler"];
const STORE_DEL: [&str; 2] = ["Store", "Del"];

/// gd:239-240.
const AUTHLIB_JWT: &str = "authlib.jose.jwt";
const AUTHLIB_JWT_CLASSES: [&str; 2] = ["authlib.jose.JsonWebToken", "authlib.jose.rfc7519.JsonWebToken"];

/// The parent map gd:404-406 builds from its own walk: a top-level statement of the body maps to None.
type Parents = HashMap<NodeId, Option<NodeId>>;

/// `a.asname or a.name.split(".")[0]` for one alias.
fn alias_local(t: &Tree, a: NodeId) -> &str {
    match t.str_of(a, "asname") {
        Some(x) if !x.is_empty() => x,
        _ => t.str_of(a, "name").unwrap_or("").split('.').next().unwrap_or(""),
    }
}

/// `{k.arg: k.value for k in n.keywords if k.arg is not None}`.
fn kw_map(t: &Tree, call: NodeId) -> PyDict<String, NodeId> {
    let mut kw = PyDict::new();
    for k in t.list(call, "keywords") {
        if let (Some(arg), Some(v)) = (t.str_of(k, "arg"), t.node(k, "value")) {
            kw.insert(arg.to_string(), v);
        }
    }
    kw
}

fn kw_get(kw: &PyDict<String, NodeId>, key: &str) -> Option<NodeId> {
    kw.get(&key.to_string()).copied()
}

/// The credential argument of a decode call (gd:357, gd:384): the first positional, else the PyJWT keyword, else the
/// python-jose one.
fn credential_arg(t: &Tree, call: NodeId) -> Option<NodeId> {
    if let Some(&a) = t.list(call, "args").first() {
        return Some(a);
    }
    let kw = kw_map(t, call);
    kw_get(&kw, "jwt").or_else(|| kw_get(&kw, "token"))
}

/// `isinstance(x, ast.Constant) and x.value is True`.
fn const_true(t: &Tree, x: NodeId) -> bool {
    t.ty(x) == "Constant" && matches!(t.scalar(x, "value"), Some(Value::Bool(true)))
}

fn names_has(t: &Tree, x: NodeId, name: &str) -> bool {
    t.strs(x, "names").contains(&name)
}

/// Any `global` / `nonlocal` naming `name` anywhere in the tree.
fn declared_global(t: &Tree, name: &str) -> bool {
    t.walk(ROOT).into_iter().any(|x| t.is(x, &["Global", "Nonlocal"]) && names_has(t, x, name))
}

pub fn decode_key(t: &Tree, call: NodeId) -> Option<NodeId> {
    let args = t.list(call, "args");
    if args.len() >= 2 {
        return Some(args[1]);
    }
    let kw = kw_map(t, call);
    let n = args.len() + usize::from(kw.contains(&"jwt".to_string())) + usize::from(kw.contains(&"token".to_string()));
    if n == 1 { kw_get(&kw, "key") } else { None }
}

/// gd:56-78 with the tree the answer lives in: `node`'s own tree when it is the literal, else the module's.
fn module_literal_at<'a>(
    m: Option<&ModuleCtx<'a>>,
    t: &'a Tree,
    node: NodeId,
    kinds: LitKinds,
) -> Py<Option<(&'a Tree, NodeId)>> {
    if kinds.0.contains(&t.ty(node)) {
        return Ok(Some((t, node)));
    }
    let Some(m) = m else { return Ok(None) };
    if t.ty(node) != "Name" {
        return Ok(None);
    }
    // gd:65: ast.walk(None) raises AttributeError
    let mt = m.tree.ok_or(Raised::Attribute)?;
    let name = t.str_of(node, "id").unwrap_or("");
    let mut stores = 0u32;
    for x in mt.walk(ROOT) {
        match mt.ty(x) {
            "Name" if mt.str_of(x, "id") == Some(name) && STORE_DEL.contains(&mt.ctx(x)) => stores += 1,
            "arg" if mt.str_of(x, "arg") == Some(name) => stores += 2,
            "FunctionDef" | "AsyncFunctionDef" | "ClassDef" if mt.str_of(x, "name") == Some(name) => stores += 2,
            "alias" if alias_local(mt, x) == name => stores += 2,
            _ => {}
        }
    }
    let mut value = None;
    for st in mt.list(ROOT, "body") {
        if mt.ty(st) == "Assign" {
            let targets = mt.list(st, "targets");
            if targets.len() == 1 && mt.ty(targets[0]) == "Name" && mt.str_of(targets[0], "id") == Some(name) {
                value = mt.node(st, "value");
            }
        }
    }
    Ok(match value {
        Some(v) if stores == 1 && kinds.0.contains(&mt.ty(v)) => Some((mt, v)),
        _ => None,
    })
}

pub fn verifying_decode(t: &Tree, call: NodeId, m: Option<&ModuleCtx>) -> Py<bool> {
    let args = t.list(call, "args");
    if args.len() > 2 || args.iter().any(|&a| t.ty(a) == "Starred") {
        return Ok(false);
    }
    let mut kw: PyDict<String, NodeId> = PyDict::new();
    for k in t.list(call, "keywords") {
        match (t.str_of(k, "arg"), t.node(k, "value")) {
            (Some(arg), Some(v)) => kw.insert(arg.to_string(), v),
            _ => return Ok(false),
        }
    }
    if let Some(v) = kw_get(&kw, "verify")
        && !const_true(t, v)
    {
        return Ok(false);
    }
    if let Some(d) = kw_get(&kw, "options") {
        if t.ty(d) != "Dict" {
            return Ok(false);
        }
        let keys = t.list_holes(d, "keys");
        if keys.contains(&None) {
            return Ok(false);
        }
        let keys: Vec<NodeId> = keys.into_iter().flatten().collect();
        if !keys.iter().all(|&k| t.ty(k) == "Constant" && matches!(t.scalar(k, "value"), Some(Value::Str(_)))) {
            return Ok(false);
        }
        for (k, v) in keys.iter().zip(t.list(d, "values")) {
            let key = t.str_of(*k, "value").unwrap_or("");
            if (key == "verify_signature" || key == "verify") && !const_true(t, v) {
                return Ok(false);
            }
        }
    }
    let algs = match kw_get(&kw, "algorithms") {
        Some(a) => module_literal_at(m, t, a, LIST_OR_TUPLE)?,
        None => None,
    };
    Ok(algs.is_some_and(|(at, n)| !at.list(n, "elts").is_empty()))
}

/// gd:113-121 `_own(nodes)`: (node, parent) over `nodes` and their descendants, LIFO, nested scopes not yielded nor
/// entered; a root's parent is None.
fn own(t: &Tree, nodes: &[NodeId]) -> Vec<(NodeId, Option<NodeId>)> {
    let mut out = Vec::new();
    let mut todo: Vec<(NodeId, Option<NodeId>)> = nodes.iter().map(|&n| (n, None)).collect();
    while let Some((n, parent)) = todo.pop() {
        if t.is(n, &SCOPES) {
            continue;
        }
        out.push((n, parent));
        todo.extend(t.kids(n).iter().map(|&c| (c, Some(n))));
    }
    out
}

/// gd:124-127 `_is_super_call(n)`.
fn is_super_call(t: &Tree, n: NodeId) -> bool {
    if t.ty(n) != "Call" {
        return false;
    }
    let Some(f) = t.node(n, "func") else { return false };
    if t.ty(f) != "Attribute" || t.str_of(f, "attr") != Some("__call__") {
        return false;
    }
    let Some(inner) = t.node(f, "value") else { return false };
    if t.ty(inner) != "Call" {
        return false;
    }
    t.node(inner, "func").is_some_and(|g| t.ty(g) == "Name" && t.str_of(g, "id") == Some("super"))
}

/// gd:130-136 `_enclosed(n, parents)`.
fn enclosed(t: &Tree, n: NodeId, parents: &Parents) -> bool {
    let mut cur = parents.get(&n).copied().flatten();
    while let Some(c) = cur {
        if t.is(c, &ENCLOSERS_OR_HANDLER) {
            return true;
        }
        cur = parents.get(&c).copied().flatten();
    }
    false
}

/// gd:139-160 `_credential_names(fn)`.
fn credential_names(t: &Tree, f: NodeId) -> HashSet<String> {
    let a = t.node(f, "args");
    let arg_names = |field: &str| -> Vec<String> {
        a.map(|a| t.list(a, field).into_iter().map(|p| t.str_of(p, "arg").unwrap_or("").to_string()).collect())
            .unwrap_or_default()
    };
    let mut params = arg_names("posonlyargs");
    params.extend(arg_names("args"));
    if params.first().is_some_and(|p| p == "self" || p == "cls") {
        params.remove(0);
    }
    params.extend(arg_names("kwonlyargs"));
    let mut stores: HashMap<String, u32> = HashMap::new();
    let mut source: PyDict<String, NodeId> = PyDict::new();
    for (n, _) in own(t, &t.list(f, "body")) {
        if t.ty(n) == "Name" && STORE_DEL.contains(&t.ctx(n)) {
            *stores.entry(t.str_of(n, "id").unwrap_or("").to_string()).or_insert(0) += 1;
        } else if t.is(n, &["Global", "Nonlocal"]) {
            for nm in t.strs(n, "names") {
                *stores.entry(nm.to_string()).or_insert(0) += 2;
            }
        }
        if t.ty(n) == "Assign" {
            let targets = t.list(n, "targets");
            if targets.len() == 1
                && t.ty(targets[0]) == "Name"
                && let Some(v) = t.node(n, "value")
            {
                let v = if t.ty(v) == "Await" { t.node(v, "value").unwrap_or(v) } else { v };
                source.insert(t.str_of(targets[0], "id").unwrap_or("").to_string(), v);
            }
        }
    }
    let mut names: HashSet<String> = params.into_iter().filter(|p| !stores.contains_key(p)).collect();
    for _ in 0..2 {
        for (nm, v) in source.iter() {
            if stores.get(nm) == Some(&1) && (is_super_call(t, *v) || is_credential(t, *v, &names, true)) {
                names.insert(nm.clone());
            }
        }
    }
    names
}

/// gd:163-168 `_is_credential(node, names, attr_only)`.
fn is_credential(t: &Tree, node: NodeId, names: &HashSet<String>, attr_only: bool) -> bool {
    let mut node = node;
    if t.ty(node) == "Attribute" && t.str_of(node, "attr") == Some("credentials") {
        match t.node(node, "value") {
            Some(v) => node = v,
            None => return false,
        }
    } else if attr_only {
        return false;
    }
    t.ty(node) == "Name" && names.contains(t.str_of(node, "id").unwrap_or(""))
}

/// First user: the rfa_cred module.
#[allow(dead_code)]
pub fn gd_bound_once(t: &Tree, name: &str) -> bool {
    let mut count = 0u32;
    for x in t.walk(ROOT) {
        match t.ty(x) {
            "Name" if t.str_of(x, "id") == Some(name) && STORE_DEL.contains(&t.ctx(x)) => count += 1,
            "arg" if t.str_of(x, "arg") == Some(name) => count += 2,
            "FunctionDef" | "AsyncFunctionDef" | "ClassDef" if t.str_of(x, "name") == Some(name) => count += 2,
            "alias" if alias_local(t, x) == name => count += 1,
            "Global" | "Nonlocal" if names_has(t, x, name) => count += 2,
            _ => {}
        }
    }
    count == 1
}

pub fn authlib_decode(t: &Tree, call: NodeId, m: Option<&ModuleCtx>) -> bool {
    let Some(tree) = m.and_then(|m| m.tree) else { return false };
    let Some(func) = t.node(call, "func") else { return false };
    if t.ty(func) != "Attribute" || t.str_of(func, "attr") != Some("decode") {
        return false;
    }
    let args = t.list(call, "args");
    if args.len() != 2 || !t.list(call, "keywords").is_empty() || args.iter().any(|&a| t.ty(a) == "Starred") {
        return false;
    }
    let imports = module_imports(tree);
    let Some(recv) = t.node(func, "value") else { return false };
    let mut ok = dotted(t, recv, &imports).as_deref() == Some(AUTHLIB_JWT);
    if !ok && t.ty(recv) == "Name" {
        let id = t.str_of(recv, "id").unwrap_or("");
        ok = last_binding_instance(tree, id, &imports) && !stored_elsewhere(m, id);
    }
    ok && !dynamic_reach(tree)
}

pub fn gd_module_bindings(t: &Tree, name: &str) -> Vec<NodeId> {
    let mut out = Vec::new();
    for st in t.list(ROOT, "body") {
        if t.is(st, &DEFS) {
            if t.str_of(st, "name") == Some(name) {
                out.push(st);
            }
            continue;
        }
        // gd:275: `continue` skips a nested scope node itself; ast.walk still goes below it
        for x in t.walk(st) {
            if t.is(x, &SCOPES) && x != st {
                continue;
            }
            let binds = match t.ty(x) {
                "Name" => t.str_of(x, "id") == Some(name) && STORE_DEL.contains(&t.ctx(x)),
                "alias" => alias_local(t, x) == name,
                _ => false,
            };
            if binds {
                out.push(st);
                break;
            }
        }
    }
    out
}

pub fn last_binding_instance(t: &Tree, name: &str, imports: &PyDict<String, String>) -> bool {
    let binds = gd_module_bindings(t, name);
    let Some(&last) = binds.last() else { return false };
    if !t.list(ROOT, "body").contains(&last) || t.ty(last) != "Assign" {
        return false;
    }
    let targets = t.list(last, "targets");
    if targets.len() != 1 || t.ty(targets[0]) != "Name" || t.str_of(targets[0], "id") != Some(name) {
        return false;
    }
    let Some(value) = t.node(last, "value") else { return false };
    if t.ty(value) != "Call" {
        return false;
    }
    let class = t.node(value, "func").and_then(|f| dotted(t, f, imports));
    if !class.is_some_and(|c| AUTHLIB_JWT_CLASSES.contains(&c.as_str())) {
        return false;
    }
    !declared_global(t, name)
}

/// `s.rpartition(".")[0]`.
fn rpartition_head(s: &str) -> &str {
    s.rsplit_once('.').map(|(h, _)| h).unwrap_or("")
}

pub fn resolve_import_from(mod_name: &str, level: u32, module: Option<&str>, is_pkg: bool) -> String {
    let mut base = if is_pkg { mod_name } else { rpartition_head(mod_name) };
    for _ in 1..level {
        base = rpartition_head(base);
    }
    match module.filter(|m| !m.is_empty()) {
        Some(m) if !base.is_empty() => format!("{base}.{m}"),
        Some(m) => m.to_string(),
        None => base.to_string(),
    }
}

pub fn stored_elsewhere(m: Option<&ModuleCtx>, name: &str) -> bool {
    let Some(m) = m else { return true };
    let (Some(repo), Some(me), Some(names)) = (m.repo.as_ref(), m.name.as_deref(), m.names.as_ref()) else {
        return true;
    };
    if repo.is_empty() || me.is_empty() || !m.complete {
        return true;
    }
    for (path, tree) in repo {
        let tree: &Tree = tree;
        if dynamic_reach(tree) {
            return true;
        }
        let mod_name = match names.get(path) {
            Some(x) if !x.is_empty() => x.as_str(),
            _ => return true,
        };
        let is_pkg = path.ends_with("/__init__.py");
        let mut aliases: PyDict<String, String> = PyDict::new();
        for x in tree.walk(ROOT) {
            match tree.ty(x) {
                "Import" => {
                    for a in tree.list(x, "names") {
                        let full = tree.str_of(a, "name").unwrap_or("");
                        match tree.str_of(a, "asname").filter(|s| !s.is_empty()) {
                            Some(asname) => aliases.insert(asname.to_string(), full.to_string()),
                            None => {
                                let head = full.split('.').next().unwrap_or("");
                                aliases.insert(head.to_string(), head.to_string());
                            }
                        }
                    }
                }
                "ImportFrom" => {
                    let level = match tree.scalar(x, "level") {
                        Some(Value::Int(s)) => s.parse::<u32>().unwrap_or(0),
                        _ => 0,
                    };
                    let module = tree.str_of(x, "module");
                    let src = if level != 0 {
                        resolve_import_from(mod_name, level, module, is_pkg)
                    } else {
                        module.unwrap_or("").to_string()
                    };
                    for a in tree.list(x, "names") {
                        let an = tree.str_of(a, "name").unwrap_or("");
                        let local = tree.str_of(a, "asname").filter(|s| !s.is_empty()).unwrap_or(an);
                        aliases.insert(local.to_string(), format!("{src}.{an}"));
                    }
                }
                _ => {}
            }
        }
        if mod_name == me
            && tree.walk(ROOT).into_iter().any(|x| {
                tree.ty(x) == "Name"
                    && matches!(tree.str_of(x, "id"), Some("globals" | "vars"))
                    && tree.ctx(x) == "Load"
            })
        {
            return true;
        }
        let is_me = |n: Option<NodeId>| n.and_then(|n| dotted(tree, n, &aliases)).as_deref() == Some(me);
        for x in tree.walk(ROOT) {
            match tree.ty(x) {
                "Attribute" => {
                    if STORE_DEL.contains(&tree.ctx(x)) && tree.str_of(x, "attr") == Some(name) && is_me(tree.node(x, "value"))
                    {
                        return true;
                    }
                }
                "Call" => {
                    let func = tree.node(x, "func");
                    let first = tree.list(x, "args").first().copied();
                    if func.is_some_and(|f| {
                        tree.ty(f) == "Name" && matches!(tree.str_of(f, "id"), Some("setattr" | "delattr"))
                    }) && first.is_some()
                        && is_me(first)
                    {
                        return true;
                    }
                    if func.and_then(|f| dotted(tree, f, &aliases)).as_deref() == Some("importlib.import_module")
                        && let Some(a0) = first
                        && tree.ty(a0) == "Constant"
                        && matches!(tree.scalar(a0, "value"), Some(Value::Str(s)) if s == me)
                    {
                        return true;
                    }
                }
                _ => {}
            }
        }
    }
    false
}

/// gd:350-359 `_verifies_credential(n, names, module)`.
fn verifies_credential(t: &Tree, n: NodeId, names: &HashSet<String>, m: Option<&ModuleCtx>) -> Py<bool> {
    if t.ty(n) != "Call" {
        return Ok(false);
    }
    let callee = t.node(n, "func").and_then(|f| match t.ty(f) {
        "Attribute" => t.str_of(f, "attr"),
        "Name" => t.str_of(f, "id"),
        _ => None,
    });
    if callee != Some("decode") {
        return Ok(false);
    }
    let Some(cred) = credential_arg(t, n) else { return Ok(false) };
    Ok(is_credential(t, cred, names, false)
        && decode_key(t, n).is_some()
        && (verifying_decode(t, n, m)? || authlib_decode(t, n, m)))
}

/// gd:362-387 `_helper_decodes(n, names, module)`: one hop into the one module-level `def h` whose body is exactly
/// `return <decode>(<h's first parameter>, ...)`.
fn helper_decodes(t: &Tree, n: NodeId, names: &HashSet<String>, m: Option<&ModuleCtx>) -> Py<bool> {
    let Some(tree) = m.and_then(|m| m.tree) else { return Ok(false) };
    if t.ty(n) != "Call" {
        return Ok(false);
    }
    let Some(func) = t.node(n, "func") else { return Ok(false) };
    let args = t.list(n, "args");
    if t.ty(func) != "Name" || args.is_empty() || !is_credential(t, args[0], names, false) {
        return Ok(false);
    }
    let fname = t.str_of(func, "id").unwrap_or("");
    let defs: Vec<NodeId> = tree
        .list(ROOT, "body")
        .into_iter()
        .filter(|&st| tree.ty(st) == "FunctionDef" && tree.str_of(st, "name") == Some(fname))
        .collect();
    if defs.len() != 1 || gd_module_bindings(tree, fname).len() != 1 || declared_global(tree, fname) {
        return Ok(false);
    }
    let d = defs[0];
    let body = tree.list(d, "body");
    if !tree.list(d, "decorator_list").is_empty() || body.len() != 1 || tree.ty(body[0]) != "Return" {
        return Ok(false);
    }
    let Some(inner) = tree.node(body[0], "value").filter(|&v| tree.ty(v) == "Call") else { return Ok(false) };
    let mut params: Vec<&str> = Vec::new();
    if let Some(a) = tree.node(d, "args") {
        for field in ["posonlyargs", "args"] {
            params.extend(tree.list(a, field).into_iter().map(|p| tree.str_of(p, "arg").unwrap_or("")));
        }
    }
    let inner_func = tree.node(inner, "func");
    if params.is_empty()
        || !inner_func.is_some_and(|f| tree.ty(f) == "Attribute" && tree.str_of(f, "attr") == Some("decode"))
        || decode_key(tree, inner).is_none()
    {
        return Ok(false);
    }
    let first = credential_arg(tree, inner);
    if !first.is_some_and(|c| tree.ty(c) == "Name" && tree.str_of(c, "id") == Some(params[0])) {
        return Ok(false);
    }
    Ok(verifying_decode(tree, inner, m)? || authlib_decode(tree, inner, m))
}

/// gd:390-398 `_ends_unnested_handler(r, parents, names, module)`.
fn ends_unnested_handler(
    t: &Tree,
    r: NodeId,
    parents: &Parents,
    names: &HashSet<String>,
    m: Option<&ModuleCtx>,
) -> Py<bool> {
    let Some(h) = parents.get(&r).copied().flatten() else { return Ok(false) };
    if t.ty(h) != "ExceptHandler" || t.list(h, "body").last() != Some(&r) {
        return Ok(false);
    }
    // a handler's parent is its try (gd:394): a handler is never a root of the body's walk
    let Some(tr) = parents.get(&h).copied().flatten() else { return Ok(false) };
    if !t.list(tr, "orelse").is_empty() {
        return Ok(false);
    }
    let mut verified = false;
    for (x, _) in own(t, &t.list(tr, "body")) {
        if verifies_credential(t, x, names, m)? || helper_decodes(t, x, names, m)? {
            verified = true;
            break;
        }
    }
    if !verified {
        return Ok(false);
    }
    Ok(!enclosed(t, tr, parents))
}

pub fn denies_directly(t: &Tree, f: NodeId, super_denies: bool, m: Option<&ModuleCtx>) -> Py<bool> {
    let mut parents: Parents = HashMap::new();
    let mut raises = Vec::new();
    let mut supers = Vec::new();
    for (n, parent) in own(t, &t.list(f, "body")) {
        parents.insert(n, parent);
        // 1: a finally can return over the denial
        if t.is(n, &TRIES) && !t.list(n, "finalbody").is_empty() {
            return Ok(false);
        }
        // 2: every handler ends in a raise and never returns
        if t.ty(n) == "ExceptHandler" {
            let body = t.list(n, "body");
            if body.last().is_none_or(|&l| t.ty(l) != "Raise") {
                return Ok(false);
            }
            if own(t, &body).into_iter().any(|(x, _)| t.ty(x) == "Return") {
                return Ok(false);
            }
        }
        if t.ty(n) == "Raise" {
            raises.push(n);
        } else if super_denies && is_super_call(t, n) {
            supers.push(n);
        }
    }
    let names = credential_names(t, f);
    // 3, 4: the fold stops at the first counting denial, in the walk's order
    for r in raises {
        if !enclosed(t, r, &parents) || ends_unnested_handler(t, r, &parents, &names, m)? {
            return Ok(true);
        }
    }
    Ok(supers.into_iter().any(|c| !enclosed(t, c, &parents)))
}
