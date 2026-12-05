//! Declared app objects and factories (x:288-459), name resolution through a module's imports (x:608-624,
//! x:3274-3281), and R-3124's constructed factory (x:8202-8391, with `_plain_factory` x:8615-8629, a callee K4 cites).

use std::cmp::Ordering;
use std::collections::BTreeSet;

use super::common::{
    FACTORY_RETURN_KEYWORDS, FASTAPI_MARKERS, FRAMEWORK_CTORS, FUNCS, PURE_FACTORY_DECORATORS, call_last, declared,
    first_tree, head_seg, last_seg, nk, partition, refusal, rsplit1,
};
use super::view::K3View;
use super::{AppObject, K3Result, NodeKey, ObjKey, ObjKind, PrefixNote, PyAtom, PyErr, Refusal, py, pyast};
use crate::k2::queries::{names_bound_in, own_nodes};
use crate::k2::view::imports;
use crate::k2::{NodeId, PyDict, Tree, module_bindings};

/// A factory's direct-return reading (x:386-422): None, `(ret, None)` or `(None, why)`.
#[derive(Clone, Debug)]
pub struct DirectReturn {
    pub ret: Option<NodeKey>,
    pub why: Option<String>,
}

/// Python's `<` on two int texts json.loads made.
fn int_cmp(a: &str, b: &str) -> Ordering {
    let (na, da) = a.strip_prefix('-').map(|d| (true, d)).unwrap_or((false, a));
    let (nb, db) = b.strip_prefix('-').map(|d| (true, d)).unwrap_or((false, b));
    let mag = da.len().cmp(&db.len()).then_with(|| da.cmp(db));
    match (na, nb) {
        (false, false) => mag,
        (true, true) => mag.reverse(),
        (true, false) => Ordering::Less,
        (false, true) => Ordering::Greater,
    }
}

/// `sorted(k for k in view.app_objects if isinstance(k[0], str))` x:294: the declared keys with a str module, sorted as
/// tuples. Two keys sharing a module with names of unorderable kinds (str against int, None against anything) make
/// the sort raise TypeError (SPEC T5).
fn sorted_declared(v: &K3View) -> K3Result<Vec<(String, crate::json::Value)>> {
    let mut keys: Vec<(&str, &PyAtom, &crate::json::Value)> = Vec::new();
    for (k, o) in v.app_objects.iter() {
        if let PyAtom::Str(m) = &k.0 {
            keys.push((m.as_str(), &k.1, &o.name));
        }
    }
    let class = |a: &PyAtom| match a {
        PyAtom::Str(_) => 0,
        PyAtom::Int(_) => 1,
        PyAtom::None => 2,
    };
    for (i, a) in keys.iter().enumerate() {
        for b in &keys[i + 1..] {
            if a.0 == b.0 && (class(a.1) != class(b.1) || class(a.1) == 2) {
                return Err(PyErr::Type.into());
            }
        }
    }
    keys.sort_by(|a, b| {
        a.0.cmp(b.0).then_with(|| match (a.1, b.1) {
            (PyAtom::Str(x), PyAtom::Str(y)) => x.cmp(y),
            (PyAtom::Int(x), PyAtom::Int(y)) => int_cmp(x, y),
            _ => Ordering::Equal,
        })
    });
    Ok(keys.into_iter().map(|(m, _, n)| (m.to_string(), n.clone())).collect())
}

/// `_app_objects(view, refusals)` x:288-369: the declared objects in insertion order; writes `view.factory_keys`.
pub fn app_objects(v: &mut K3View, refusals: &mut Vec<Refusal>) -> K3Result<PyDict<ObjKey, AppObject>> {
    let mut out: PyDict<ObjKey, AppObject> = PyDict::new();
    let mut ambiguous: BTreeSet<String> = BTreeSet::new();
    v.factory_keys = PyDict::new();
    for (dmod, dname) in sorted_declared(v)? {
        let paths = v.loaded.view.module_paths.get(&dmod).cloned().unwrap_or_default();
        if paths.is_empty() {
            refusals.push(refusal(
                "definition_absent",
                "app_object",
                &format!("{dmod}.{} under one import root", py::py_str(&dname)?),
                "absent".to_string(),
                String::new(),
            ));
        } else if paths.len() > 1 {
            ambiguous.insert(dmod.clone());
            refusals.push(refusal(
                "ambiguous_definition",
                "app_object",
                &format!("{dmod} under one import root"),
                format!("under {}", paths.join(", ")),
                paths[0].clone(),
            ));
        }
    }
    let paths: Vec<String> = v.loaded.view.trees.iter().map(|(p, _)| p.clone()).collect();
    for path in paths {
        let module = v.module_of(&path);
        if ambiguous.contains(&module) {
            continue;
        }
        let tree = v.tree(&path).expect("a view path has a tree");
        for node in tree.list(NodeId(0), "body") {
            let tree = v.tree(&path).expect("a view path has a tree");
            if tree.ty(node) != "Assign" {
                continue;
            }
            let targets = tree.list(node, "targets");
            let Some(value) = tree.node(node, "value") else { continue };
            if !(targets.len() == 1 && tree.ty(targets[0]) == "Name" && tree.ty(value) == "Call") {
                continue;
            }
            let name = tree.str_of(targets[0], "id").unwrap_or("").to_string();
            let line = tree.line(node);
            let cn = py::call_name(tree, Some(value))?;
            let mut ctor: String = cn.as_deref().map(last_seg).unwrap_or("").to_string();
            let mut factory: Option<NodeKey> = None;
            let mut fmod = module.clone();
            let mut ctor_call = nk(tree, value);
            if ctor != "FastAPI" && ctor != "APIRouter" {
                // U29: `view.defs.get(f"{mod}.{_call_name(node.value)}")`, the whole dotted name (None prints "None")
                factory = v.def(&format!("{module}.{}", cn.as_deref().unwrap_or("None")));
                fmod = module.clone();
                if factory.is_none() {
                    // a factory imported from another module
                    if let Some(q) = qualify(v, Some(&module), cn.as_deref())
                        && let Some(d) = v.def(&q)
                        && v.tree_of(&d).is(d.node, &FUNCS)
                    {
                        factory = Some(d);
                        fmod = rsplit1(&q).0.to_string();
                    }
                }
                let fctor = match &factory {
                    Some(f) => factory_ctor(v.tree_of(f), f.node)?,
                    None => None,
                };
                match fctor {
                    Some(c) => ctor = c.to_string(),
                    None => {
                        // a factory whose every return is a direct framework constructor call
                        let Some(returned) = direct_return_ctor(v, &module, &nk(tree, value))? else { continue };
                        factory = None;
                        if let Some(why) = returned.why {
                            if declared(v, &module, &name) {
                                let text = pyast::unparse(tree, value)?;
                                refusals.push(refusal(
                                    "unknown_registration_form",
                                    "router_construction",
                                    "an app or router built by FastAPI's or Starlette's own class",
                                    format!("{name} = {}: {why}", py::prefix_chars(&text, 60)),
                                    format!("{path}:{line}"),
                                ));
                            }
                            continue;
                        }
                        ctor_call = returned.ret.expect("a direct return without a why has its constructor");
                        ctor = "FastAPI".to_string();
                    }
                }
            }
            let key = ObjKey { module: module.clone(), name: name.clone() };
            if !declared(v, &module, &name) {
                refusals.push(refusal(
                    "undeclared_app_object",
                    "app_objects",
                    &format!("{module}.{name} declared in app_objects"),
                    format!("{ctor} at {path}:{line}"),
                    path.clone(),
                ));
                continue;
            }
            if let Some(f) = &factory {
                // keyed by the factory's own module (a factory imported from another module)
                let ft = v.tree_of(f);
                let fname = ft.str_of(f.node, "name").unwrap_or("").to_string();
                let returns = factory_returns_name(ft, f.node);
                v.factory_keys.insert(format!("{fmod}.{fname}"), (key.clone(), returns));
                let local = r3124_local(v, &fmod, f)?;
                if let Some((l, call)) = local
                    && Some(l) == factory_returns_name(v.tree_of(f), f.node)
                {
                    ctor_call = call;
                }
            }
            let ct = v.tree_of(&ctor_call);
            let pnode = py::kw(ct, ctor_call.node, "prefix");
            let mut prefix = String::new();
            let mut prefix_notes = Vec::new();
            if let Some(p) = pnode {
                match py::str_const(ct, Some(p)) {
                    Some(s) => prefix = s,
                    None => match super::routes::settings_ref(ct, p)? {
                        // DD-167 (1)
                        Some(sref) => prefix_notes.push(PrefixNote { name: sref, at: format!("{path}:{line}") }),
                        None => {
                            refusals.push(refusal(
                                "computed_prefix",
                                "prefix",
                                "a literal prefix",
                                py::prefix_chars(&pyast::dump(ct, p)?, 80).to_string(),
                                path.clone(),
                            ));
                        }
                    },
                }
            }
            let deps = py::kw(ct, ctor_call.node, "dependencies").map(|d| nk(ct, d));
            let guards = super::deps::dependency_guards(v, deps.as_ref(), &path, line, refusals)?;
            let group_guards = v.test_guard_effect(&path, guards, "objects", &ctor_call);
            out.insert(
                key,
                AppObject {
                    module: module.clone(),
                    name,
                    kind: if ctor == "FastAPI" { ObjKind::App } else { ObjKind::Router },
                    path: path.clone(),
                    line,
                    prefix,
                    prefix_notes,
                    group_guards,
                },
            );
        }
    }
    Ok(out)
}

/// `_factory_returns_name(fn)` x:372-376, over the effective `_own_nodes` (x:8186-8199).
pub fn factory_returns_name(t: &Tree, f: NodeId) -> Option<String> {
    let mut names: Vec<Option<String>> = Vec::new();
    for r in own_nodes(t, f) {
        if t.ty(r) == "Return" {
            // `_name` recurses once per attribute. K3 does not model CPython's frame limit: on an input nested past it
            // the previous implementation raises RecursionError and has no artifact, and K3, where the input has a
            // snapshot, writes one
            let n = py::name(t, t.node(r, "value")).unwrap_or(None);
            if !names.contains(&n) {
                names.push(n);
            }
        }
    }
    match names.as_slice() {
        [Some(n)] => Some(n.clone()),
        _ => None,
    }
}

/// `_factory_ctor(fn)` x:451-459: "FastAPI" or "APIRouter".
pub fn factory_ctor(t: &Tree, f: NodeId) -> K3Result<Option<&'static str>> {
    if !t.is(f, &FUNCS) {
        return Ok(None);
    }
    let ret = factory_returns_name(t, f);
    let mut ctors: Vec<String> = Vec::new();
    for n in t.walk(f) {
        if t.ty(n) != "Assign" {
            continue;
        }
        let targets = t.list(n, "targets");
        if targets.len() == 1
            && t.ty(targets[0]) == "Name"
            && ret.is_some()
            && t.str_of(targets[0], "id") == ret.as_deref()
            && let Some(value) = t.node(n, "value")
            && t.ty(value) == "Call"
        {
            ctors.push(call_last(t, value)?);
        }
    }
    Ok(match ctors.as_slice() {
        [c] if c == "FastAPI" => Some("FastAPI"),
        [c] if c == "APIRouter" => Some("APIRouter"),
        _ => None,
    })
}

/// The `Return` values of a def's own body, gathered by the LIFO walk x:404-411 (x:8380-8387): nested defs, classes
/// and lambdas are not entered. A bare `return` gives None.
fn lifo_returns(t: &Tree, f: NodeId) -> Vec<Option<NodeId>> {
    let mut rets = Vec::new();
    let mut stack = t.list(f, "body");
    while let Some(n) = stack.pop() {
        if t.is(n, &["FunctionDef", "AsyncFunctionDef", "ClassDef", "Lambda"]) {
            continue;
        }
        if t.ty(n) == "Return" {
            rets.push(t.node(n, "value"));
        }
        stack.extend(t.kids(n).iter().copied());
    }
    rets
}

/// The Name ids anywhere under a call's keyword values (x:419, x:8218).
fn keyword_names(t: &Tree, call: NodeId) -> BTreeSet<String> {
    let mut out = BTreeSet::new();
    for k in t.list(call, "keywords") {
        if let Some(val) = t.node(k, "value") {
            for n in t.walk(val) {
                if t.ty(n) == "Name" {
                    out.insert(t.str_of(n, "id").unwrap_or("").to_string());
                }
            }
        }
    }
    out
}

/// `call.args or any(k.arg is None or k.arg not in _FACTORY_RETURN_KEYWORDS for k in call.keywords)`.
fn foreign_arguments(t: &Tree, call: NodeId) -> bool {
    !t.list(call, "args").is_empty()
        || t.list(call, "keywords").into_iter().any(|k| match t.str_of(k, "arg") {
            Some(a) => !FACTORY_RETURN_KEYWORDS.contains(&a),
            None => true,
        })
}

/// `_direct_return_ctor(view, mod, call)` x:386-422; the returns are gathered LIFO (x:404-411).
pub fn direct_return_ctor(v: &K3View, module: &str, call: &NodeKey) -> K3Result<Option<DirectReturn>> {
    let ct = v.tree_of(call);
    let cn = py::call_name(ct, Some(call.node))?;
    let q = match cn.as_deref() {
        Some(c) if !c.is_empty() => resolve_local(v, module, Some(c)),
        _ => None,
    };
    let Some(f) = v.def(q.as_deref().unwrap_or("")) else { return Ok(None) };
    let ft = v.tree_of(&f);
    if !ft.is(f.node, &FUNCS) {
        return Ok(None);
    }
    let q = q.unwrap_or_default();
    let fmod = rsplit1(&q).0;
    if !(returns_framework_ctor(v, fmod, &f)? && plain_factory(v, fmod, &f)?) {
        return Ok(None);
    }
    let head = head_seg(cn.as_deref().unwrap_or("")).to_string();
    let tree = v.loaded.view.modules.get(&module.to_string()).and_then(|p| v.tree(p));
    if tree.is_none_or(|t| module_bindings(t, &head) != Some(1)) {
        return Ok(Some(DirectReturn {
            ret: None,
            why: Some(format!("the factory name {head} is bound more than once in {module}")),
        }));
    }
    let rets = lifo_returns(ft, f.node);
    // every return is a Call here (_returns_framework_ctor)
    let rets: Vec<NodeId> = rets.into_iter().flatten().collect();
    let first = rets[0];
    for r in &rets[1..] {
        if !pyast::dump_eq(ft, *r, ft, first)? {
            return Ok(Some(DirectReturn { ret: None, why: Some("returns that differ".to_string()) }));
        }
    }
    if foreign_arguments(ft, first) {
        return Ok(Some(DirectReturn {
            ret: None,
            why: Some("a constructor argument the census does not read".to_string()),
        }));
    }
    let bound: BTreeSet<String> = names_bound_in(ft, f.node).into_iter().collect();
    let shadowed: Vec<String> = keyword_names(ft, first).into_iter().filter(|n| bound.contains(n)).collect();
    if !shadowed.is_empty() {
        return Ok(Some(DirectReturn {
            ret: None,
            why: Some(format!("a constructor argument the factory binds itself ({})", shadowed.join(", "))),
        }));
    }
    Ok(Some(DirectReturn { ret: Some(nk(ft, first)), why: None }))
}

/// A module's import table (`view.module_imports.get(mod, {}).get(name)`).
fn import_of(v: &K3View, module: &str, name: &str) -> Option<String> {
    v.loaded.view.module_imports.get(&module.to_string()).and_then(|d| d.get(&name.to_string())).cloned()
}

/// `_qualify(view, mod, dotted)` x:608-624: through the import table and at most eight re-exports.
pub fn qualify(v: &K3View, module: Option<&str>, dotted: Option<&str>) -> Option<String> {
    let module = module.filter(|m| !m.is_empty())?;
    let dotted = dotted.filter(|d| !d.is_empty())?;
    let (head, rest) = partition(dotted);
    let mut q = match import_of(v, module, head).filter(|x| !x.is_empty()) {
        Some(t) if !rest.is_empty() => format!("{t}.{rest}"),
        Some(t) => t,
        None => format!("{module}.{dotted}"),
    };
    for _ in 0..8 {
        if v.loaded.view.defs.contains(&q) {
            return Some(q);
        }
        let (m, last) = rsplit1(&q);
        match import_of(v, m, last).filter(|x| !x.is_empty()) {
            None => return Some(q),
            Some(next) => q = next,
        }
    }
    Some(q)
}

/// `_resolve_local(view, mod, dotted)` x:3274-3281.
pub fn resolve_local(v: &K3View, module: &str, dotted: Option<&str>) -> Option<String> {
    let dotted = dotted.filter(|d| !d.is_empty())?;
    let (head, rest) = partition(dotted);
    let base = import_of(v, module, head).unwrap_or_else(|| format!("{module}.{head}"));
    Some(if rest.is_empty() { base } else { format!("{base}.{rest}") })
}

/// `_local_apps(fn)` x:1546-1553: the names a def binds to FastAPI(...) or APIRouter(...).
pub fn local_apps(t: &Tree, f: NodeId) -> K3Result<BTreeSet<String>> {
    let mut out = BTreeSet::new();
    for n in t.walk(f) {
        if t.ty(n) != "Assign" {
            continue;
        }
        let targets = t.list(n, "targets");
        if targets.len() == 1
            && t.ty(targets[0]) == "Name"
            && let Some(value) = t.node(n, "value")
            && t.ty(value) == "Call"
            && matches!(call_last(t, value)?.as_str(), "FastAPI" | "APIRouter")
        {
            out.insert(t.str_of(targets[0], "id").unwrap_or("").to_string());
        }
    }
    Ok(out)
}

/// `_is_factory(view, mod, fn)` x:1626-1628.
pub fn is_factory(v: &K3View, module: &str, f: &NodeKey) -> K3Result<bool> {
    let t = v.tree_of(f);
    let q = format!("{module}.{}", t.str_of(f.node, "name").unwrap_or(""));
    Ok(v.factory_keys.contains(&q) || !local_apps(t, f.node)?.is_empty())
}

/// `_r3124_local(view, mod, fn)` x:8202-8234: `(L, its constructor call)`.
pub fn r3124_local(v: &K3View, module: &str, f: &NodeKey) -> K3Result<Option<(String, NodeKey)>> {
    let t = v.tree_of(f);
    let mut ctors: Vec<NodeId> = Vec::new();
    for st in t.list(f.node, "body") {
        if t.ty(st) != "Assign" {
            continue;
        }
        let targets = t.list(st, "targets");
        let Some(value) = t.node(st, "value") else { continue };
        if !(targets.len() == 1 && t.ty(targets[0]) == "Name" && t.ty(value) == "Call") {
            continue;
        }
        let cn = py::call_name(t, Some(value))?.unwrap_or_default();
        let resolved = resolve_local(v, module, Some(&cn));
        let Some(r) = resolved.filter(|r| FRAMEWORK_CTORS.contains(&r.as_str())) else { continue };
        if last_seg(&cn) != "APIRouter" && matches!(last_seg(&r), "FastAPI" | "Starlette") {
            ctors.push(st);
        }
    }
    let [st] = ctors.as_slice() else { return Ok(None) };
    let targets = t.list(*st, "targets");
    let l = t.str_of(targets[0], "id").unwrap_or("").to_string();
    let call = t.node(*st, "value").expect("a ctor binding has a value");
    if foreign_arguments(t, call) {
        return Ok(None);
    }
    let bound: BTreeSet<String> = names_bound_in(t, f.node).into_iter().filter(|n| *n != l).collect();
    if keyword_names(t, call).iter().any(|n| bound.contains(n)) {
        return Ok(None);
    }
    let mut binds = 0u32;
    for n in t.walk(f.node) {
        let named = |field: &str| t.str_of(n, field) == Some(l.as_str());
        let hit = match t.ty(n) {
            "Name" => named("id") && matches!(t.ctx(n), "Store" | "Del"),
            "Global" | "Nonlocal" => {
                if t.strs(n, "names").contains(&l.as_str()) {
                    return Ok(None);
                }
                false
            }
            "FunctionDef" | "AsyncFunctionDef" | "ClassDef" | "ExceptHandler" => named("name"),
            "arg" => named("arg"),
            "Import" | "ImportFrom" => t.list(n, "names").into_iter().any(|a| {
                let local = match t.str_of(a, "asname").filter(|x| !x.is_empty()) {
                    Some(x) => x,
                    None => head_seg(t.str_of(a, "name").unwrap_or("")),
                };
                local == l
            }),
            _ => false,
        };
        binds += u32::from(hit);
    }
    Ok(if binds == 1 { Some((l, nk(t, call))) } else { None })
}

/// `_ends_in_return(block, L)` x:8237-8248.
pub fn ends_in_return(t: &Tree, block: &[NodeId], l: &str) -> K3Result<bool> {
    let Some(&last) = block.last() else { return Ok(false) };
    Ok(match t.ty(last) {
        "Return" => t.node(last, "value").is_some_and(|x| t.ty(x) == "Name" && t.str_of(x, "id") == Some(l)),
        "Raise" => true,
        "If" => ends_in_return(t, &t.list(last, "body"), l)? && ends_in_return(t, &t.list(last, "orelse"), l)?,
        _ => false,
    })
}

/// `_r3124_factory(view, mod, path, binding, fn)` x:8251-8320.
pub fn r3124_factory(v: &K3View, module: &str, path: &str, binding: &NodeKey, f: Option<&NodeKey>) -> K3Result<bool> {
    let Some(f) = f else { return Ok(false) };
    let t = v.tree_of(f);
    if t.ty(f.node) != "FunctionDef" || !plain_factory(v, module, f)? {
        return Ok(false);
    }
    if let Some(a) = t.node(f.node, "args")
        && (!t.list(a, "posonlyargs").is_empty()
            || !t.list(a, "args").is_empty()
            || !t.list(a, "kwonlyargs").is_empty()
            || t.node(a, "vararg").is_some()
            || t.node(a, "kwarg").is_some())
    {
        return Ok(false);
    }
    let bt = v.tree_of(binding);
    let bvalue = bt.node(binding.node, "value").expect("an A site has a call value");
    if !bt.list(bvalue, "args").is_empty() || !bt.list(bvalue, "keywords").is_empty() {
        return Ok(false);
    }
    let Some((l, _call)) = r3124_local(v, module, f)? else { return Ok(false) };
    let fname = t.str_of(f.node, "name").unwrap_or("").to_string();
    match v.factory_keys.get(&format!("{module}.{fname}")) {
        Some((_, Some(ret))) if *ret == l => {}
        _ => return Ok(false),
    }
    let own = own_nodes(t, f.node);
    if own.iter().any(|n| t.is(*n, &["Yield", "YieldFrom", "Await", "Global", "Nonlocal"])) {
        return Ok(false);
    }
    for n in t.walk(f.node) {
        if t.ty(n) == "Attribute"
            && t.str_of(n, "attr") == Some("modules")
            && py::name(t, Some(n))?.as_deref() == Some("sys.modules")
        {
            return Ok(false);
        }
    }
    let rets: Vec<NodeId> = own.iter().copied().filter(|n| t.ty(*n) == "Return").collect();
    if rets.is_empty()
        || rets.iter().any(|r| !t.node(*r, "value").is_some_and(|x| t.ty(x) == "Name" && t.str_of(x, "id") == Some(&l)))
    {
        return Ok(false);
    }
    for r in &rets {
        let mut up = t.parent(*r);
        while let Some(u) = up {
            if u == f.node {
                break;
            }
            if t.is(u, &["For", "AsyncFor", "While", "Try", "With", "AsyncWith", "Match", "TryStar"]) {
                return Ok(false);
            }
            up = t.parent(u);
        }
    }
    if !ends_in_return(t, &t.list(f.node, "body"), &l)? {
        return Ok(false);
    }
    let tree = v.tree(path).expect("a view path has a tree");
    let bname = bt.str_of(bt.list(binding.node, "targets")[0], "id").unwrap_or("");
    if !py::bound_once(tree, bname) || !py::bound_once(tree, &fname) {
        return Ok(false);
    }
    let fpaths = v.loaded.view.module_paths.get(&module.to_string()).cloned().unwrap_or_default();
    if fpaths.len() != 1 {
        return Ok(false);
    }
    let ftree = v.tree(&fpaths[0]).expect("a module path has a tree");
    if fpaths[0] != path && !py::bound_once(ftree, &fname) {
        return Ok(false);
    }
    if fpaths[0] != path {
        let in_fn = function_bindings(t, f.node);
        for n in t.walk(f.node) {
            if t.ty(n) == "Call" && matches!(call_last(t, n)?.as_str(), "Depends" | "Security") {
                let cn = py::call_name(t, Some(n))?;
                let head = partition(cn.as_deref().unwrap_or("")).0.to_string();
                let q = resolve_local(v, module, cn.as_deref()).unwrap_or_default();
                if !FASTAPI_MARKERS.contains(&q.as_str()) || in_fn.contains(&head) || !py::bound_once(ftree, &head) {
                    return Ok(false);
                }
            }
        }
    }
    let target = format!("{module}.{fname}");
    let mut uses: Vec<NodeKey> = Vec::new();
    for (p, tid) in v.loaded.view.trees.iter() {
        let pt = &v.loaded.arenas[tid];
        let pm = v.module_of(p);
        let _ = imports(pt, &pm, None); // x:8314: computed and unused
        for n in pt.walk(NodeId(0)) {
            if pt.is(n, &["Name", "Attribute"]) && pt.ctx(n) == "Load" {
                let nm = py::name(pt, Some(n))?;
                if let Some(nm) = nm.filter(|x| !x.is_empty())
                    && resolve_local(v, &pm, Some(&nm)).as_deref() == Some(target.as_str())
                {
                    uses.push(nk(pt, n));
                }
            }
        }
    }
    Ok(uses.len() == 1 && uses[0].tree == bt.id && bt.node(bvalue, "func") == Some(uses[0].node))
}

/// `_function_bindings(fn)` x:8323-8345.
pub fn function_bindings(t: &Tree, f: NodeId) -> BTreeSet<String> {
    let mut out = BTreeSet::new();
    if let Some(a) = t.node(f, "args") {
        let mut params = t.list(a, "posonlyargs");
        params.extend(t.list(a, "args"));
        params.extend(t.list(a, "kwonlyargs"));
        params.extend(t.node(a, "vararg"));
        params.extend(t.node(a, "kwarg"));
        for x in params {
            out.insert(t.str_of(x, "arg").unwrap_or("").to_string());
        }
    }
    let truthy = |n: NodeId, field: &str| t.str_of(n, field).filter(|s| !s.is_empty()).map(str::to_string);
    for n in t.walk(f) {
        match t.ty(n) {
            "Name" => {
                if matches!(t.ctx(n), "Store" | "Del") {
                    out.insert(t.str_of(n, "id").unwrap_or("").to_string());
                }
            }
            "FunctionDef" | "AsyncFunctionDef" | "ClassDef" if n != f => {
                out.insert(t.str_of(n, "name").unwrap_or("").to_string());
            }
            "Import" | "ImportFrom" => {
                for al in t.list(n, "names") {
                    let local = match t.str_of(al, "asname").filter(|x| !x.is_empty()) {
                        Some(x) => x,
                        None => t.str_of(al, "name").unwrap_or(""),
                    };
                    out.insert(partition(local).0.to_string());
                }
            }
            "ExceptHandler" | "MatchAs" | "MatchStar" => out.extend(truthy(n, "name")),
            "Global" | "Nonlocal" => out.extend(t.strs(n, "names").into_iter().map(str::to_string)),
            "arg" => {
                out.insert(t.str_of(n, "arg").unwrap_or("").to_string());
            }
            "MatchMapping" => out.extend(truthy(n, "rest")),
            _ => {}
        }
    }
    out
}

/// `_returns_framework_ctor(view, mod, fn)` x:8377-8389.
pub fn returns_framework_ctor(v: &K3View, module: &str, f: &NodeKey) -> K3Result<bool> {
    let t = v.tree_of(f);
    let rets = lifo_returns(t, f.node);
    if rets.is_empty() {
        return Ok(false);
    }
    for r in rets {
        let Some(r) = r.filter(|r| t.ty(*r) == "Call") else { return Ok(false) };
        let cn = py::call_name(t, Some(r))?;
        let Some(cn) = cn.filter(|c| !c.is_empty()) else { return Ok(false) };
        if !resolve_local(v, module, Some(&cn)).is_some_and(|q| FRAMEWORK_CTORS.contains(&q.as_str())) {
            return Ok(false);
        }
    }
    Ok(true)
}

/// `_plain_factory(view, mod, fn)` x:8615-8629 (forms 206-208: owned by K4, which cites this one).
pub fn plain_factory(v: &K3View, module: &str, f: &NodeKey) -> K3Result<bool> {
    let Some(tree) = first_tree(v, module) else { return Ok(false) };
    let t = v.tree_of(f);
    for d in t.list(f.node, "decorator_list") {
        let name = if t.ty(d) == "Call" { py::call_name(t, Some(d))? } else { py::dotted_name(t, d)? };
        let Some(name) = name.filter(|x| !x.is_empty()) else { return Ok(false) };
        if !resolve_local(v, module, Some(&name)).is_some_and(|q| PURE_FACTORY_DECORATORS.contains(&q.as_str())) {
            return Ok(false);
        }
        if !py::bound_once(tree, head_seg(&name)) {
            return Ok(false);
        }
    }
    Ok(py::bound_once(tree, t.str_of(f.node, "name").unwrap_or("")))
}
