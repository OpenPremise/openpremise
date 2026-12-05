//! `_routes`' K3 part as the capture restates it (cap:67-243; extract.py x:3447-3633): the settings-flag scope
//! (x:94-145; forms 65-68, owned by K4, which cites these), the include edges and their prefix rules, the mount chains,
//! and each registration's path, method and listing up to the in-body guards, with guards_effective over it
//! (x:45-60), not the `_ids` step the capture applies to it (cap:234). Refusals are appended in emission order, never
//! de-duplicated: the previous implementation's own function de-duplicates the wrapper refusals (form 117) and the
//! dependencies refusals (forms 113-114) and the capture does not, and K3 is compared with the capture.

use std::collections::{BTreeSet, HashMap};

use super::common::{FUNCS, attr_form, call_last, last_seg, nk, refusal, route_attr, rsplit1};
use super::compose::{Objs, bound_route_decorators, decorator_key, include_calls, mount_calls, mount_prefix};
use super::deps::{depends_chain, depends_guard, dependency_guards, param_defaults, plain_dependency, receiver_ok};
use super::objects::resolve_local;
use super::view::{K3View, gget};
use super::{
    Condition, Include, K3Result, Link, ListingEntry, NodeKey, Notes, ObjKey, ObjKind, PrefixNote, PyErr, Refusal,
    Registration, SortKey, py, pyast,
};
use crate::json::Value;
use crate::k2::queries::body_statements;
use crate::k2::{NodeId, PyDict, Tree};

/// `_settings_flag_scope(tree, path)` x:127-145: each in-scope node's conditions, and the in-scope statements.
#[derive(Clone, Debug, Default)]
pub struct FlagScope {
    pub marks: HashMap<NodeId, Vec<Condition>>,
    pub stmts: Vec<(NodeId, Vec<Condition>)>,
}

/// `WRAPPER_EXPECTED` x:3271.
pub(crate) const WRAPPER_EXPECTED: &str = "a declared guard or an allow-listed call-through between the registration and the handler";

/// `_SETTINGS_TEST_NODES` x:102-103 (with ast.boolop's and ast.cmpop's instances).
const SETTINGS_TEST_NODES: [&str; 19] = [
    "BoolOp", "UnaryOp", "Compare", "Constant", "Attribute", "Name", "Load", "And", "Or", "Eq", "NotEq", "Lt", "LtE",
    "Gt", "GtE", "Is", "IsNot", "In", "NotIn",
];

/// `_COMPOUND` x:123-124.
const COMPOUND: [&str; 9] = ["If", "Try", "With", "AsyncWith", "For", "AsyncFor", "While", "Match", "TryStar"];

/// `_settings_ref(node)` x:94-99.
pub fn settings_ref(t: &Tree, n: NodeId) -> K3Result<Option<String>> {
    if t.ty(n) != "Attribute" {
        return Ok(None);
    }
    let mut cur = n;
    while t.ty(cur) == "Attribute" {
        match t.node(cur, "value") {
            Some(x) => cur = x,
            None => return Ok(None),
        }
    }
    if t.ty(cur) == "Name" && t.str_of(cur, "id") == Some("settings") { py::name(t, Some(n)) } else { Ok(None) }
}

/// `_settings_test(test)` x:106-120.
pub fn settings_test(t: &Tree, test: NodeId) -> K3Result<bool> {
    let mut refs = 0u32;
    for n in t.walk(test) {
        let ty = t.ty(n);
        if !SETTINGS_TEST_NODES.contains(&ty) && ty != "Not" {
            return Ok(false);
        }
        if ty == "UnaryOp" && !t.node(n, "op").is_some_and(|o| t.ty(o) == "Not") {
            return Ok(false);
        }
        let parent_attr = n != test && t.parent(n).is_some_and(|p| t.ty(p) == "Attribute");
        if ty == "Name" && (t.str_of(n, "id") != Some("settings") || !parent_attr) {
            return Ok(false);
        }
        if ty == "Attribute" {
            if settings_ref(t, n)?.is_none() {
                return Ok(false);
            }
            refs += u32::from(!parent_attr);
        }
    }
    Ok(refs > 0)
}

/// `_settings_flag_scope(tree, path)` x:127-145; `test` is `ast.unparse(st.test)`.
pub fn settings_flag_scope(t: &Tree, path: &str) -> K3Result<FlagScope> {
    fn visit(t: &Tree, path: &str, body: Vec<NodeId>, conds: &[Condition], out: &mut FlagScope) -> K3Result<()> {
        for st in body {
            let test = if t.ty(st) == "If" { t.node(st, "test") } else { None };
            if let Some(test) = test
                && settings_test(t, test)?
            {
                let c = Condition { test: pyast::unparse(t, test)?, at: format!("{path}:{}", t.line(st)) };
                let mut on = conds.to_vec();
                on.push(c.clone());
                visit(t, path, t.list(st, "body"), &on, out)?;
                let mut off = conds.to_vec();
                off.push(Condition { test: format!("not ({})", c.test), at: c.at.clone() });
                visit(t, path, t.list(st, "orelse"), &off, out)?;
            } else if !conds.is_empty() && !t.is(st, &COMPOUND) {
                out.stmts.push((st, conds.to_vec()));
                for n in t.walk(st) {
                    out.marks.insert(n, conds.to_vec());
                }
            }
        }
        Ok(())
    }
    let mut out = FlagScope::default();
    visit(t, path, t.list(NodeId(0), "body"), &[], &mut out)?;
    Ok(out)
}

/// `_registration_decorator(objs, mod, dec)` x:3333-3340.
pub fn registration_decorator(t: &Tree, objs: &Objs, module: &str, dec: NodeId) -> K3Result<bool> {
    let n = py::call_name(t, Some(dec))?;
    let Some(n) = n.filter(|x| x.contains('.')) else { return Ok(false) };
    let (obj, attr) = rsplit1(&n);
    Ok(objs.contains(&ObjKey { module: module.to_string(), name: obj.to_string() }) && route_attr(attr))
}

/// `_call_through(view, mod, dec)` x:3343-3361, with `hands_on`.
pub fn call_through(v: &K3View, module: &str, dec: &NodeKey) -> K3Result<bool> {
    let t = v.tree_of(dec);
    if t.ty(dec.node) == "Call" {
        return Ok(false);
    }
    let name = py::name(t, Some(dec.node))?;
    let q = resolve_local(v, module, name.as_deref());
    let f = q.as_deref().filter(|q| !q.is_empty()).and_then(|q| v.def(q));
    let Some(f) = f.filter(|f| v.tree_of(f).is(f.node, &FUNCS)) else { return Ok(false) };
    if name.as_deref().unwrap_or(".").contains('.') {
        return Ok(false);
    }
    let name = name.unwrap_or_default();
    let q = q.unwrap_or_default();
    let owner = rsplit1(&q).0.to_string();
    let ft = v.tree_of(&f);
    let fname = ft.str_of(f.node, "name").unwrap_or("").to_string();
    let mut tree: Option<&Tree> = None;
    for (m, nm) in [(module, name.as_str()), (owner.as_str(), fname.as_str())] {
        let paths = v.loaded.view.module_paths.get(&m.to_string()).cloned().unwrap_or_default();
        tree = paths.first().and_then(|p| v.tree(p));
        match tree {
            Some(tr) if paths.len() == 1 && py::bound_once(tr, nm) => {}
            _ => return Ok(false),
        }
    }
    let tree = tree.expect("the loop leaves the owner's tree");
    let wraps_of = |n: Option<&str>| -> Option<String> {
        let n = n.filter(|x| !x.is_empty())?;
        if py::bound_once(tree, n.split('.').next().unwrap_or("")) { resolve_local(v, &owner, Some(n)) } else { None }
    };
    hands_on(ft, f.node, &wraps_of)
}

/// `hands_on(fn, wraps_of)` x:3291-3330.
pub fn hands_on(t: &Tree, f: NodeId, wraps_of: &dyn Fn(Option<&str>) -> Option<String>) -> K3Result<bool> {
    let Some(a) = t.node(f, "args") else { return Ok(false) };
    let args = t.list(a, "args");
    if !t.list(f, "decorator_list").is_empty()
        || t.node(a, "vararg").is_some()
        || t.node(a, "kwarg").is_some()
        || !t.list(a, "kwonlyargs").is_empty()
        || !t.list(a, "posonlyargs").is_empty()
        || args.len() != 1
        || !t.list(a, "defaults").is_empty()
        || !t.list_holes(a, "kw_defaults").is_empty()
    {
        return Ok(false);
    }
    let fp = t.str_of(args[0], "arg").unwrap_or("");
    let body = body_statements(t, f);
    let is_name = |n: Option<NodeId>, id: &str| n.is_some_and(|x| t.ty(x) == "Name" && t.str_of(x, "id") == Some(id));
    if body.len() == 1 && t.ty(body[0]) == "Return" && is_name(t.node(body[0], "value"), fp) {
        return Ok(true);
    }
    if !(body.len() == 2 && t.is(body[0], &FUNCS) && t.ty(body[1]) == "Return") {
        return Ok(false);
    }
    let (inner, ret) = (body[0], body[1]);
    let iname = t.str_of(inner, "name").unwrap_or("");
    if !(is_name(t.node(ret, "value"), iname) && iname != fp) {
        return Ok(false);
    }
    let decs = t.list(inner, "decorator_list");
    if decs.len() != 1 {
        return Ok(false);
    }
    let w = decs[0];
    if t.ty(w) != "Call" {
        return Ok(false);
    }
    let wargs = t.list(w, "args");
    if !(wargs.len() == 1 && t.list(w, "keywords").is_empty() && is_name(Some(wargs[0]), fp)) {
        return Ok(false);
    }
    if wraps_of(py::name(t, t.node(w, "func"))?.as_deref()).as_deref() != Some("functools.wraps") {
        return Ok(false);
    }
    let Some(ia) = t.node(inner, "args") else { return Ok(false) };
    let (Some(va), Some(ka)) = (t.node(ia, "vararg"), t.node(ia, "kwarg")) else { return Ok(false) };
    if !t.list(ia, "args").is_empty() || !t.list(ia, "posonlyargs").is_empty() || !t.list(ia, "kwonlyargs").is_empty() {
        return Ok(false);
    }
    let (va, ka) = (t.str_of(va, "arg").unwrap_or(""), t.str_of(ka, "arg").unwrap_or(""));
    if fp == va || fp == ka {
        return Ok(false);
    }
    let ibody = body_statements(t, inner);
    if ibody.len() != 1 || t.ty(ibody[0]) != "Return" {
        return Ok(false);
    }
    let mut call = t.node(ibody[0], "value");
    if t.ty(inner) == "AsyncFunctionDef" {
        match call {
            Some(c) if t.ty(c) == "Await" => call = t.node(c, "value"),
            _ => return Ok(false),
        }
    }
    let Some(call) = call.filter(|c| t.ty(*c) == "Call") else { return Ok(false) };
    let cargs = t.list(call, "args");
    let ckw = t.list(call, "keywords");
    Ok(t.node(call, "func").is_some_and(|f| is_name(Some(f), fp))
        && cargs.len() == 1
        && t.ty(cargs[0]) == "Starred"
        && is_name(t.node(cargs[0], "value"), va)
        && ckw.len() == 1
        && t.str_of(ckw[0], "arg").is_none()
        && is_name(t.node(ckw[0], "value"), ka))
}

/// `guards_effective(listing, route_index)` x:45-60 over the K3 listing: each entry but the registration slot and
/// the bypassed ones, its id when that is not None, an id equal (`==`) to one already kept dropped, the first kept.
/// The result is `guards_effective` over the K3 listing, as oracle/projections/k3.py checks it, and no more: the
/// previous implementation's later normalising step (`_ids`, x:3726-3733) belongs to the unit that owns the tail of
/// `_routes`.
pub fn guards_effective(listing: &[ListingEntry], route_index: usize) -> Vec<Value> {
    let mut eff: Vec<Value> = Vec::new();
    for (i, e) in listing.iter().enumerate() {
        if i == route_index || e.bypassed {
            continue;
        }
        if let Some(gid) = e.gid.as_ref().filter(|g| !matches!(g, Value::Null))
            && !py::py_in(gid, &eff)
        {
            eff.push(gid.clone());
        }
    }
    eff
}

/// The edge loop (cap:77-90; x:3459-3472): `includes[child]` in edge order, with its refusals.
pub fn includes(
    v: &K3View,
    objs: &Objs,
    flags: &PyDict<String, FlagScope>,
    refusals: &mut Vec<Refusal>,
) -> K3Result<PyDict<ObjKey, Vec<Include>>> {
    let mut edges: Vec<(super::compose::Composition, bool)> = Vec::new();
    edges.extend(include_calls(v, objs)?.into_iter().map(|c| (c, false)));
    edges.extend(mount_calls(v, objs)?.into_iter().map(|c| (c, true)));
    let mut out: PyDict<ObjKey, Vec<Include>> = PyDict::new();
    for (e, mounted) in edges {
        let t = v.tree_of(&e.call);
        let call = e.call.node;
        let path = e.path.as_str();
        let line = t.line(call);
        let pnode = if mounted { mount_prefix(t, call) } else { py::kw(t, call, "prefix") };
        let mut extra: Option<String> = match pnode {
            Some(p) => py::str_const(t, Some(p)),
            None => Some(String::new()),
        };
        let cond = flags.get(&e.path).and_then(|f| f.marks.get(&call)).cloned().unwrap_or_default();
        let mut notes = Notes { prefix: Vec::new(), cond };
        if let Some(p) = pnode
            && extra.is_none()
        {
            match settings_ref(t, p)? {
                // form 110
                Some(sref) => notes.prefix = vec![PrefixNote { name: sref, at: format!("{path}:{line}") }],
                // form 109
                None => refusals.push(refusal(
                    "computed_prefix",
                    "prefix",
                    "a literal prefix",
                    py::prefix_chars(&pyast::dump(t, p)?, 80).to_string(),
                    format!("{path}:{line}"),
                )),
            }
            extra = Some(String::new());
        }
        if mounted {
            // form 111: every trailing slash
            extra = Some(extra.unwrap_or_default().trim_end_matches('/').to_string());
        }
        let deps = py::kw(t, call, "dependencies").map(|d| nk(t, d));
        let guards = dependency_guards(v, deps.as_ref(), path, line, refusals)?;
        let guards = v.test_guard_effect(path, guards, "include", &e.call);
        out.setdefault(e.child.clone(), Vec::new()).push(Include {
            parent: e.parent.clone(),
            extra: extra.unwrap_or_default(),
            guards,
            notes,
        });
    }
    Ok(out)
}

/// `chains(key)` (cap:92-102; x:3474-3486): every chain from a mount root down to the key, root first.
pub fn chains(includes: &PyDict<ObjKey, Vec<Include>>, key: &ObjKey) -> K3Result<Vec<Vec<Link>>> {
    fn go(includes: &PyDict<ObjKey, Vec<Include>>, k: &ObjKey, seen: &mut Vec<ObjKey>) -> Vec<Vec<Link>> {
        let es = includes.get(k).filter(|es| !es.is_empty());
        let Some(es) = es.filter(|_| !seen.contains(k)) else {
            return vec![vec![Link { key: k.clone(), extra: String::new(), guards: Vec::new(), notes: None }]];
        };
        let mut out = Vec::new();
        for inc in es {
            let link =
                Link { key: k.clone(), extra: inc.extra.clone(), guards: inc.guards.clone(), notes: Some(inc.notes.clone()) };
            match &inc.parent {
                None => out.push(vec![link]),
                Some(p) => {
                    seen.push(k.clone());
                    let up = go(includes, p, seen);
                    seen.pop();
                    for mut c in up {
                        c.push(link.clone());
                        out.push(c);
                    }
                }
            }
        }
        out
    }
    Ok(go(includes, key, &mut Vec::new()))
}

/// One registration site (cap:127, 142, 146): `(handler def, registration call, slot, obj, attr, key)`.
struct Site {
    node: NodeId,
    dec: NodeId,
    slot: Option<usize>,
    obj: String,
    attr: String,
    key: Option<ObjKey>,
}

/// The registration loop (cap:109-243), per path in sorted order.
pub fn registrations(
    v: &K3View,
    objs: &Objs,
    middleware: &PyDict<ObjKey, Vec<Value>>,
    includes: &PyDict<ObjKey, Vec<Include>>,
    flags: &PyDict<String, FlagScope>,
    refusals: &mut Vec<Refusal>,
) -> K3Result<Vec<Registration>> {
    // inner: path -> [(fn, decorator index, key)] (cap:109-111)
    let mut inner: PyDict<String, Vec<(NodeId, usize, Option<ObjKey>)>> = PyDict::new();
    for b in bound_route_decorators(v, objs)? {
        let t = v.tree_of(&b.def);
        let i = t.list(b.def.node, "decorator_list").iter().position(|d| *d == b.decorator.node).unwrap_or(0);
        inner.setdefault(b.path.clone(), Vec::new()).push((b.def.node, i, b.key.clone()));
    }
    let empty = FlagScope::default();
    let mut out = Vec::new();
    for (path, tid) in v.loaded.view.trees.iter() {
        let tree = &v.loaded.arenas[tid];
        let module = v.module_of(path);
        let flag = flags.get(path).unwrap_or(&empty);
        let mut body = tree.list(NodeId(0), "body");
        body.extend(flag.stmts.iter().map(|(st, _)| *st));
        let mut defs: HashMap<String, NodeId> = HashMap::new();
        for n in &body {
            if tree.is(*n, &FUNCS) {
                defs.insert(tree.str_of(*n, "name").unwrap_or("").to_string(), *n);
            }
        }
        let mut regs: Vec<Site> = Vec::new();
        for &node in &body {
            if tree.is(node, &FUNCS) {
                for (i, d) in tree.list(node, "decorator_list").into_iter().enumerate() {
                    let n = py::call_name(tree, Some(d))?;
                    let Some(n) = n.filter(|x| x.contains('.')) else { continue };
                    let (obj, attr) = rsplit1(&n);
                    let k = decorator_key(v, objs, &module, tree, Some(obj));
                    if k.is_some() && route_attr(attr) {
                        // forms 92-100
                        regs.push(Site { node, dec: d, slot: Some(i), obj: obj.to_string(), attr: attr.to_string(), key: k });
                        break;
                    }
                }
            } else if tree.ty(node) == "Expr"
                && let Some(d) = tree.node(node, "value").filter(|x| tree.ty(*x) == "Call")
            {
                let n = py::call_name(tree, Some(d))?.unwrap_or_default();
                let Some(obj) = n.strip_suffix(".add_api_route") else { continue };
                if decorator_key(v, objs, &module, tree, Some(obj)).is_none() {
                    continue;
                }
                // form 102
                let args = tree.list(d, "args");
                let ep = if args.len() > 1 { Some(args[1]) } else { py::kw(tree, d, "endpoint") };
                let f = match ep {
                    Some(e) => py::name(tree, Some(e))?.and_then(|nm| defs.get(&nm).copied()),
                    None => None,
                };
                let Some(f) = f else {
                    // form 103
                    let actual = match ep {
                        Some(e) => py::prefix_chars(&pyast::dump(tree, e)?, 80).to_string(),
                        None => "absent".to_string(),
                    };
                    refusals.push(refusal(
                        "unresolved_call",
                        "endpoint",
                        "a def of the registering module",
                        actual,
                        format!("{path}:{}", tree.line(d)),
                    ));
                    continue;
                };
                // form 101
                let key = decorator_key(v, objs, &module, tree, Some(obj));
                regs.push(Site { node: f, dec: d, slot: None, obj: obj.to_string(), attr: "add_api_route".into(), key });
            }
        }
        for (f, i, k) in inner.get(path).cloned().unwrap_or_default() {
            let d = tree.list(f, "decorator_list")[i];
            let n = py::call_name(tree, Some(d))?.unwrap_or_default();
            let (obj, attr) = rsplit1(&n);
            regs.push(Site { node: f, dec: d, slot: Some(i), obj: obj.to_string(), attr: attr.to_string(), key: k });
        }
        for site in regs {
            register(v, objs, middleware, includes, flag, path, &module, tree, &site, refusals, &mut out)?;
        }
    }
    Ok(out)
}

/// One registration site's records (cap:147-243).
#[allow(clippy::too_many_arguments)]
fn register(
    v: &K3View,
    objs: &Objs,
    middleware: &PyDict<ObjKey, Vec<Value>>,
    includes: &PyDict<ObjKey, Vec<Include>>,
    flag: &FlagScope,
    path: &str,
    module: &str,
    tree: &Tree,
    site: &Site,
    refusals: &mut Vec<Refusal>,
    out: &mut Vec<Registration>,
) -> K3Result<()> {
    let d = site.dec;
    let attr = site.attr.as_str();
    let dline = tree.line(d);
    // form 104
    let dargs = tree.list(d, "args");
    let raw_path = match dargs.first() {
        Some(a) => py::str_const(tree, Some(*a)),
        None => py::str_const(tree, py::kw(tree, d, "path")),
    };
    let Some(raw_path) = raw_path else {
        // form 105
        refusals.push(refusal(
            "computed_prefix",
            "path",
            "a literal path",
            py::prefix_chars(&pyast::dump(tree, d)?, 80).to_string(),
            path.to_string(),
        ));
        return Ok(());
    };
    let api = matches!(attr, "api_route" | "add_api_route");
    let mnode = if api { py::kw(tree, d, "methods") } else { None };
    if let Some(m) = mnode
        && !(tree.is(m, &["List", "Tuple", "Set"])
            && tree.list(m, "elts").into_iter().all(|e| py::str_const(tree, Some(e)).is_some()))
    {
        // form 107
        refusals.push(refusal(
            "unresolved_call",
            "methods",
            "literal methods",
            py::prefix_chars(&pyast::dump(tree, m)?, 80).to_string(),
            format!("{path}:{dline}"),
        ));
        return Ok(());
    }
    // form 106
    let methods: Vec<String> = if !api {
        vec![py::upper(attr)]
    } else {
        let elts = match mnode {
            Some(m) if tree.is(m, &["List", "Tuple", "Set"]) => tree.list(m, "elts"),
            _ => Vec::new(),
        };
        let ms: Vec<String> = elts
            .into_iter()
            .filter_map(|e| py::str_const(tree, Some(e)))
            .filter(|s| !s.is_empty())
            .map(|s| py::upper(&s))
            .collect();
        if ms.is_empty() { vec!["GET".to_string()] } else { ms }
    };
    let registration = attr_form(attr).ok_or(super::Stop::Raises(PyErr::Key))?;
    let own_cond = flag.marks.get(&d).cloned().unwrap_or_default();
    let mounts: Vec<Vec<Link>> = match &site.key {
        Some(k) => chains(includes, k)?,
        None => vec![Vec::new()],
    };
    let handler = nk(tree, site.node);
    let decorator = nk(tree, d);
    let decs = tree.list(site.node, "decorator_list");
    for mount in mounts {
        let mut full_prefix = String::new();
        let (mut global, mut group): (Vec<Value>, Vec<Value>) = (Vec::new(), Vec::new());
        let mut prefix_source: Vec<PrefixNote> = Vec::new();
        let mut conditions: Vec<Condition> = Vec::new();
        for link in &mount {
            let o = objs.get(&link.key).ok_or(super::Stop::Raises(PyErr::Key))?;
            full_prefix.push_str(&link.extra);
            full_prefix.push_str(&o.prefix);
            if let Some(n) = &link.notes {
                prefix_source.extend(n.prefix.iter().cloned());
            }
            prefix_source.extend(o.prefix_notes.iter().cloned());
            if let Some(n) = &link.notes {
                conditions.extend(n.cond.iter().cloned());
            }
            if o.kind == ObjKind::App {
                global.extend(middleware.get(&link.key).cloned().unwrap_or_default());
                global.extend(o.group_guards.iter().cloned());
            } else {
                // form 112
                group.extend(link.guards.iter().cloned());
                group.extend(o.group_guards.iter().cloned());
            }
        }
        // form 118
        conditions.extend(own_cond.iter().cloned());
        let full_path = {
            let p = format!("{full_prefix}{raw_path}");
            if p.is_empty() { "/".to_string() } else { p }
        };
        let mut listing: Vec<ListingEntry> = global
            .into_iter()
            .chain(group)
            .map(|g| ListingEntry { gid: Some(g), bypassed: false })
            .collect();
        let mut route_index: Option<usize> = None;
        if site.slot.is_none() {
            listing.push(ListingEntry { gid: None, bypassed: false });
            route_index = Some(listing.len() - 1);
        }
        for (i, &dec) in decs.iter().enumerate() {
            if Some(i) == site.slot {
                listing.push(ListingEntry { gid: None, bypassed: false });
                route_index = Some(listing.len() - 1);
                continue;
            }
            let dn = match py::call_name(tree, Some(dec))? {
                Some(n) if !n.is_empty() => Some(n),
                _ => py::name(tree, Some(dec))?,
            };
            let mut g = v.guard_by_name(dn.as_deref(), &["decorator"])?;
            if let Some(gi) = g
                && !receiver_ok(v, Some(module), dn.as_deref(), gi)?
            {
                g = None;
            }
            if let Some(gi) = g {
                let id = gget(&v.guards[gi], "id").cloned().ok_or(super::Stop::Raises(PyErr::Key))?;
                listing.push(ListingEntry { gid: Some(id), bypassed: site.slot.is_some_and(|s| i < s) });
            } else if site.slot.is_none_or(|s| i > s)
                && !call_through(v, module, &nk(tree, dec))?
                && !registration_decorator(tree, objs, module, dec)?
            {
                // form 117
                let text = pyast::unparse(tree, dec)?;
                refusals.push(refusal(
                    "unknown_guard_form",
                    "wrapper_not_allowed",
                    WRAPPER_EXPECTED,
                    format!("@{}", py::prefix_chars(&text, 80)),
                    format!("{path}:{}", tree.line(dec)),
                ));
            }
        }
        // the registration's dependencies= (forms 113-114)
        let dep_kws: Vec<NodeId> = tree
            .list(d, "keywords")
            .into_iter()
            .filter(|k| matches!(tree.str_of(*k, "arg"), Some("dependencies") | None))
            .collect();
        if let Some(&first) = dep_kws.first() {
            let dn = tree.node(first, "value").expect("a keyword has a value");
            let single = dep_kws.len() == 1 && tree.str_of(first, "arg") == Some("dependencies");
            let mut readable = false;
            if single {
                if tree.ty(dn) == "Name" {
                    readable = true;
                } else if tree.is(dn, &["List", "Tuple"]) {
                    readable = true;
                    for m in tree.list(dn, "elts") {
                        let mk = nk(tree, m);
                        if depends_guard(v, Some(&mk))?.is_none() && !plain_dependency(v, &mk)? {
                            readable = false;
                            break;
                        }
                    }
                }
            }
            if readable {
                let ids = dependency_guards(v, Some(&nk(tree, dn)), path, dline, refusals)?;
                listing.extend(ids.into_iter().map(|g| ListingEntry { gid: Some(g), bypassed: false }));
            } else {
                let actual = if single {
                    py::prefix_chars(&pyast::dump(tree, dn)?, 80).to_string()
                } else {
                    "duplicate dependencies keyword or **kwargs".to_string()
                };
                refusals.push(refusal(
                    "unresolved_call",
                    "dependencies",
                    "a literal list or tuple of declared guards or source-resolved ordinary Depends/Security functions",
                    actual,
                    format!("{path}:{dline}"),
                ));
            }
        }
        // parameter dependencies (forms 115-116, 119)
        let mut all_args: Vec<NodeId> = Vec::new();
        if let Some(a) = tree.node(site.node, "args") {
            all_args.extend(tree.list(a, "posonlyargs"));
            all_args.extend(tree.list(a, "args"));
            all_args.extend(tree.list(a, "kwonlyargs"));
        }
        let mut dependency_calls: PyDict<String, Vec<NodeId>> = PyDict::new();
        for (arg, value) in param_defaults(tree, site.node) {
            if tree.ty(value) == "Call" && matches!(call_last(tree, value)?.as_str(), "Depends" | "Security") {
                let an = tree.str_of(arg, "arg").unwrap_or("").to_string();
                dependency_calls.setdefault(an, Vec::new()).push(value);
            }
        }
        let mut default_of: HashMap<String, NodeId> = HashMap::new();
        for &arg in &all_args {
            let an = tree.str_of(arg, "arg").unwrap_or("").to_string();
            let calls = dependency_calls.get(&an).cloned().unwrap_or_default();
            if calls.len() > 1 {
                // form 116
                refusals.push(refusal(
                    "guard_shape",
                    "parameter_dependency",
                    "at most one Depends/Security per route parameter",
                    format!("{} ({} calls)", py::prefix_chars(&an, 80), calls.len()),
                    format!("{path}:{}", tree.line(arg)),
                ));
            } else if let Some(c) = calls.first() {
                default_of.insert(an, *c);
            }
        }
        let mut request_params: BTreeSet<String> = BTreeSet::new();
        let mut param_guards: Vec<(String, usize)> = Vec::new();
        for &a in &all_args {
            let an = tree.str_of(a, "arg").unwrap_or("").to_string();
            let ann = match tree.node(a, "annotation") {
                Some(x) => py::name(tree, Some(x))?,
                None => None,
            };
            if let Some(ann) = ann.filter(|x| !x.is_empty())
                && last_seg(&ann) == "Request"
            {
                // form 119
                request_params.insert(an.clone());
            }
            let call = default_of.get(&an).map(|c| nk(tree, *c));
            if let Some(g) = depends_guard(v, call.as_ref())? {
                // form 115
                let ids = depends_chain(v, g, &[])?;
                listing.extend(ids.into_iter().map(|g| ListingEntry { gid: Some(g), bypassed: false }));
                param_guards.push((an.clone(), g));
            }
        }
        // unreached: route_index is set before the decorator loop for a site with no slot, and in it for a site with
        // one, since every slot is the index of the site's own registration decorator in this decorator_list. The
        // arm returns TypeError, and the previous implementation raises no TypeError at this point: the kind stands
        // for no step of it
        let route_index = route_index.ok_or(super::Stop::Raises(PyErr::Type))?;
        let eff = guards_effective(&listing, route_index);
        for method in &methods {
            out.push(Registration {
                handler: handler.clone(),
                decorator: decorator.clone(),
                slot: site.slot,
                obj: site.obj.clone(),
                attr: attr.to_string(),
                chain_key: site.key.clone(),
                chain: mount.clone(),
                raw_path: raw_path.clone(),
                full_path: full_path.clone(),
                method: method.clone(),
                registration,
                prefix_source: prefix_source.clone(),
                registration_condition: conditions.clone(),
                request_params: request_params.iter().cloned().collect(),
                listing: listing.clone(),
                route_index,
                guards_effective: eff.clone(),
                id: format!("{method} {}", py::normalise(&full_path)),
                sort_key: SortKey {
                    module: module.to_string(),
                    line: dline,
                    method: method.clone(),
                    full_path: full_path.clone(),
                },
                param_guards: param_guards.clone(),
            });
        }
    }
    Ok(())
}
