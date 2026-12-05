//! The maker of `flask.role_guard_listing` and `flask.role_guard_route` for `python/flask` AUTH-2:
//! "Routes that carry a declared role guard are reachable only by that role."
//!
//! Disjoint from `flask/route.rs`, `flask/decl_public.rs`, and `flask/route/census.rs`.
//! Reads the Python half's facts (`syn.*`, `pysyn.*`), Flask route-listing gaps from `route.rs`,
//! and the declaration's bytes. Writes zero facts to `flask.route` / `flask.decl_public` / `flask.sink`.

use std::collections::{BTreeMap, BTreeSet};

use crate::guard_dominance::{Outcome, Step, denial_under_premise};
use crate::json::{self, Value};
use crate::trunk::step::{Handed, Made, Returned, fact_id};

use super::{Draft, Facts, declaration, finish, input};

const KIND_LISTING: &str = "flask.role_guard_listing";
const KIND_ROUTE: &str = "flask.role_guard_route";

const ROUTE_METHODS: &[&str] = &["route", "get", "post", "put", "delete", "patch"];

const STOCK_ROLE_LIBS: &[&str] = &[
    "flask_security",
    "flask_user",
    "flask_principal",
    "flask_rbac",
    "flask_authorize",
];

const STOCK_ROLE_DECORATORS: &[&str] = &[
    "roles_required",
    "roles_accepted",
    "permissions_required",
    "permissions_accepted",
    "role_required",
    "permission_required",
];

struct Ctx<'a> {
    x: &'a Facts<'a>,
    site_of: BTreeMap<&'a str, &'a Made>,
    mod_by_path: BTreeMap<&'a str, &'a str>,
    def_by_path_node: BTreeMap<(&'a str, i64), (&'a str, &'a Made)>,
    call_by_path_node: BTreeMap<(&'a str, i64), (&'a str, &'a Made)>,
    ref_by_path_node: BTreeMap<(&'a str, i64), (&'a str, &'a Made)>,
    lit_by_path_node: BTreeMap<(&'a str, i64), (&'a str, &'a Made)>,
    args_by_call: BTreeMap<&'a str, Vec<&'a Made>>,
    decs_by_def: BTreeMap<&'a str, Vec<&'a Made>>,
    params_by_def: BTreeMap<&'a str, Vec<&'a Made>>,
    stmts_by_def: BTreeMap<&'a str, Vec<(&'a str, &'a Made)>>,
    stmts_by_owner: BTreeMap<&'a str, BTreeMap<&'a str, Vec<(&'a str, &'a Made)>>>,
    declared_roles: BTreeMap<String, Vec<(String, String)>>,
    registered_views: BTreeMap<String, (String, i64)>,
    scoped_release: bool,
}

impl<'a> Ctx<'a> {
    fn new(x: &'a Facts<'a>, decl: &[(String, Value)]) -> Self {
        let mut site_of = BTreeMap::new();
        for (_, bs) in x.of("syn.binding_site") {
            if let Some(r) = x.s(bs, "reference") {
                site_of.insert(r, *bs);
            }
        }
        let mut mod_by_path = BTreeMap::new();
        for (_, m) in x.of("pysyn.module_name") {
            if let (Some(p), Some(mn)) = (x.s(m, "path"), x.s(m, "module")) {
                mod_by_path.insert(p, mn);
            }
        }
        let mut def_by_path_node = BTreeMap::new();
        for (id, d) in x.of("syn.definition") {
            if let (Some(p), Some(n)) = (x.s(d, "path"), x.i(d, "node")) {
                def_by_path_node.insert((p, n), (&id[..], *d));
            }
        }
        let mut call_by_path_node = BTreeMap::new();
        for (id, c) in x.of("syn.call") {
            if let (Some(p), Some(n)) = (x.s(c, "path"), x.i(c, "node")) {
                call_by_path_node.insert((p, n), (&id[..], *c));
            }
        }
        let mut ref_by_path_node = BTreeMap::new();
        for (id, r) in x.of("syn.reference") {
            if let (Some(p), Some(n)) = (x.s(r, "path"), x.i(r, "node")) {
                ref_by_path_node.insert((p, n), (&id[..], *r));
            }
        }
        let mut lit_by_path_node = BTreeMap::new();
        for (id, l) in x.of("syn.literal") {
            if let (Some(p), Some(n)) = (x.s(l, "path"), x.i(l, "node")) {
                lit_by_path_node.insert((p, n), (&id[..], *l));
            }
        }
        let mut args_by_call: BTreeMap<&'a str, Vec<&'a Made>> = BTreeMap::new();
        for (_, a) in x.of("syn.call_argument") {
            if let Some(cid) = x.s(a, "call") {
                args_by_call.entry(cid).or_default().push(*a);
            }
        }
        for v in args_by_call.values_mut() {
            v.sort_by_key(|a| x.i(a, "position").unwrap_or(9999));
        }
        let mut decs_by_def: BTreeMap<&'a str, Vec<&'a Made>> = BTreeMap::new();
        for (_, d) in x.of("syn.decorator") {
            if let Some(did) = x.s(d, "definition") {
                decs_by_def.entry(did).or_default().push(*d);
            }
        }
        for v in decs_by_def.values_mut() {
            v.sort_by_key(|d| x.i(d, "index").unwrap_or(-1));
        }
        let mut params_by_def: BTreeMap<&'a str, Vec<&'a Made>> = BTreeMap::new();
        for (_, p) in x.of("syn.parameter") {
            if let Some(did) = x.s(p, "definition") {
                params_by_def.entry(did).or_default().push(*p);
            }
        }
        for v in params_by_def.values_mut() {
            v.sort_by_key(|p| x.i(p, "index").unwrap_or(-1));
        }
        let mut stmts_by_def: BTreeMap<&'a str, Vec<(&'a str, &'a Made)>> = BTreeMap::new();
        let mut stmts_by_owner: BTreeMap<&'a str, BTreeMap<&'a str, Vec<(&'a str, &'a Made)>>> =
            BTreeMap::new();
        for (sid, s) in x.of("syn.statement") {
            let owner_stmt = x.s(s, "owner_statement");
            let bf = x.s(s, "body_field").unwrap_or("");
            if let Some(os) = owner_stmt {
                stmts_by_owner
                    .entry(os)
                    .or_default()
                    .entry(bf)
                    .or_default()
                    .push((&sid[..], *s));
            } else if let Some(od) = x.s(s, "owner_definition") {
                if bf == "body" {
                    stmts_by_def.entry(od).or_default().push((&sid[..], *s));
                }
            }
        }
        for v in stmts_by_def.values_mut() {
            v.sort_by_key(|(_, s)| x.i(s, "index").unwrap_or(-1));
        }
        for m in stmts_by_owner.values_mut() {
            for v in m.values_mut() {
                v.sort_by_key(|(_, s)| x.i(s, "index").unwrap_or(-1));
            }
        }

        let mut declared_roles: BTreeMap<String, Vec<(String, String)>> = BTreeMap::new();
        if let Some(Value::Arr(guards)) = json::get(decl, "guards") {
            for g in guards {
                let Value::Obj(row) = g else { continue };
                let field = |key| json::get(row, key).and_then(Value::as_str);
                if field("requires") == Some("actor_role") {
                    if let (Some(name), Some(def), Some(role)) =
                        (field("decorator"), field("definition"), field("role"))
                    {
                        declared_roles
                            .entry(name.to_string())
                            .or_default()
                            .push((def.to_string(), role.to_string()));
                    }
                }
            }
        }
        let scoped_release = x
            .of("pysyn.pinned_package")
            .iter()
            .filter(|(_, p)| x.s(p, "package") == Some("flask"))
            .map(|(_, p)| x.s(p, "release"))
            .eq([Some("3.1.2")]);
        Ctx {
            x,
            site_of,
            mod_by_path,
            def_by_path_node,
            call_by_path_node,
            ref_by_path_node,
            lit_by_path_node,
            args_by_call,
            decs_by_def,
            params_by_def,
            stmts_by_def,
            stmts_by_owner,
            declared_roles,
            registered_views: BTreeMap::new(),
            scoped_release,
        }
    }

    fn node_pn(&self, node_id: Option<&str>) -> Option<(&'a str, i64)> {
        let n = self.x.by_id(node_id?)?;
        if n.kind != "syn.node" {
            return None;
        }
        Some((self.x.s(n, "path")?, self.x.i(n, "node")?))
    }

    fn args(&self, call_id: &str) -> &[&'a Made] {
        self.args_by_call
            .get(call_id)
            .map(Vec::as_slice)
            .unwrap_or(&[])
    }

    fn str_lit_from_arg(&self, a: &'a Made) -> Option<&'a str> {
        let lid = self.x.s(a, "literal")?;
        let l = self.x.by_id(lid)?;
        if self.x.s(l, "literal_type") == Some("str") {
            self.x.s(l, "value_str")
        } else {
            None
        }
    }

    fn int_lit_from_arg(&self, a: &'a Made) -> Option<i64> {
        let lid = self.x.s(a, "literal")?;
        let l = self.x.by_id(lid)?;
        if self.x.s(l, "literal_type") == Some("int") {
            self.x.i(l, "value_int")
        } else {
            None
        }
    }

    fn def_body(&self, def_id: &str) -> &[(&'a str, &'a Made)] {
        self.stmts_by_def
            .get(def_id)
            .map(Vec::as_slice)
            .unwrap_or(&[])
    }

    fn children(&self, stmt_id: &str, field: &str) -> &[(&'a str, &'a Made)] {
        self.stmts_by_owner
            .get(stmt_id)
            .and_then(|m| m.get(field))
            .map(Vec::as_slice)
            .unwrap_or(&[])
    }

    fn exit_in_stmt(&self, stmt_id: &str) -> Option<&'a Made> {
        self.x
            .of("syn.exit")
            .iter()
            .find(|(_, e)| self.x.s(e, "statement") == Some(stmt_id))
            .map(|(_, e)| *e)
    }

    /// Resolve a `syn.reference` (by id) to an in-repo `syn.definition` id if it resolves to one.
    fn resolve_ref_to_def(&self, ref_id: &str, r: &'a Made) -> Option<(&'a str, &'a Made)> {
        let site = self.site_of.get(ref_id)?;
        let binding = self.x.s(site, "site").and_then(|id| self.x.by_id(id))?;
        if self.x.s(binding, "construct") == Some("function_def")
            && self.x.i(r, "parts") == Some(1)
            && self.x.i(site, "sites") == Some(1)
            && self.x.b(site, "falls_through") == Some(false)
        {
            return self
                .def_by_path_node
                .get(&(self.x.s(binding, "path")?, self.x.i(binding, "node")?))
                .copied();
        }
        None
    }

    fn resolved(&self, ref_id: &str, r: &'a Made) -> Option<String> {
        let site = self.site_of.get(ref_id)?;
        if self.x.s(site, "target") != Some("outside_input")
            || self.x.i(site, "sites") != Some(1)
            || self.x.b(site, "falls_through") != Some(false)
        {
            return None;
        }
        let qualified = self.x.s(site, "qualified")?;
        let dotted = self.x.s(r, "dotted")?;
        let root = self.x.s(r, "root")?;
        let rest = dotted.strip_prefix(root)?;
        let binding = self.x.s(site, "site").and_then(|id| self.x.by_id(id))?;
        if !matches!(
            self.x.s(binding, "construct"),
            Some("import" | "import_from" | "import_dotted_head")
        ) {
            return None;
        }
        if self.x.s(binding, "construct") == Some("import_dotted_head")
            && (qualified == root || qualified.starts_with(&format!("{root}.")))
        {
            return Some(dotted.to_string());
        }
        Some(format!("{qualified}{rest}"))
    }

    fn direct_child(&self, parent: &'a Made, role: &str) -> Option<(&'a str, i64)> {
        let path = self.x.s(parent, "path")?;
        let node = self.x.i(parent, "node")?;
        self.x.of("syn.enclosure").iter().find_map(|(_, edge)| {
            (self.x.s(edge, "role") == Some(role)
                && self.x.i(edge, "distance") == Some(1)
                && self.node_pn(self.x.s(edge, "ancestor")) == Some((path, node)))
            .then(|| self.node_pn(self.x.s(edge, "inner")))
            .flatten()
        })
    }

    fn callee(&self, call: &'a Made) -> Option<(&'a str, &'a Made)> {
        self.ref_by_path_node
            .get(&self.direct_child(call, "func")?)
            .copied()
    }

    fn view_qualified_name(&self, def: &'a Made) -> String {
        let p = self.x.s(def, "path").unwrap_or("");
        let n = self.x.s(def, "name").unwrap_or("<view>");
        if let Some(m) = self.mod_by_path.get(p) {
            format!("{m}.{n}")
        } else {
            format!("{p}:{n}")
        }
    }
}

fn normalize_rule(prefix: Option<&str>, rule: &str) -> String {
    match prefix {
        Some(p) if !p.is_empty() => {
            let p_trim = p.trim_end_matches('/');
            if rule.starts_with('/') {
                format!("{p_trim}{rule}")
            } else {
                format!("{p_trim}/{rule}")
            }
        }
        _ => rule.to_string(),
    }
}

/// What execution of one wrapper does for a caller lacking its declared role.
/// The predicate is tied to the declaration's exact defining function and role.
#[derive(Clone)]
struct Guard {
    step: Step,
    role: Option<String>,
    assumes_loader: bool,
    loader_site: Option<(String, i64)>,
    marked: bool,
    reason: String,
}

impl Guard {
    fn unread(reason: &str) -> Self {
        Self {
            step: Step::Unresolved,
            role: None,
            assumes_loader: false,
            loader_site: None,
            marked: true,
            reason: reason.to_string(),
        }
    }
}

fn node_of<'a>(cx: &Ctx<'a>, fact: &'a Made) -> Option<(&'a str, i64)> {
    Some((cx.x.s(fact, "path")?, cx.x.i(fact, "node")?))
}

fn direct_call<'a>(cx: &Ctx<'a>, stmt: &'a Made) -> Option<(&'a str, &'a Made)> {
    cx.call_by_path_node
        .get(&cx.direct_child(stmt, "value")?)
        .copied()
}

fn synchronous<'a>(cx: &Ctx<'a>, def: &'a Made) -> bool {
    cx.x.b(def, "is_async") == Some(false) && cx.x.b(def, "is_generator") == Some(false)
}

fn literal_response<'a>(cx: &Ctx<'a>, stmt: &'a Made) -> bool {
    cx.x.s(stmt, "statement_class") == Some("Return")
        && cx
            .direct_child(stmt, "value")
            .and_then(|key| cx.lit_by_path_node.get(&key))
            .is_some_and(|(_, lit)| cx.x.s(lit, "value_str").is_some())
}

fn flask_denial<'a>(cx: &Ctx<'a>, stmt: &'a Made) -> bool {
    if cx.x.s(stmt, "statement_class") != Some("Expr") {
        return false;
    }
    let Some((cid, call)) = direct_call(cx, stmt) else {
        return false;
    };
    let Some((rid, reference)) = cx.callee(call) else {
        return false;
    };
    if cx.resolved(rid, reference).as_deref() != Some("flask.abort") {
        return false;
    }
    matches!(cx.args(cid), [a] if cx.x.i(a,"position") == Some(0)
        && matches!(cx.int_lit_from_arg(a), Some(401 | 403)))
}

/// Under an explicitly named loader premise, a missing role selects the false
/// value of exactly the imported current_user.is_<declared_role> attribute.
fn known_test<'a>(cx: &Ctx<'a>, test: &'a Made, role: Option<&str>) -> Option<bool> {
    let form = cx.x.s(test, "test_form")?;
    if form == "literal" {
        let (_, literal) = cx.lit_by_path_node.get(&node_of(cx, test)?)?;
        return cx.x.b(literal, "value_bool");
    }
    let node = match form {
        "attribute_chain" => node_of(cx, test)?,
        "not" => cx.node_pn(cx.x.s(test, "left"))?,
        _ => return None,
    };
    let role = role?;
    let (rid, reference) = cx.ref_by_path_node.get(&node)?;
    let expected = format!("flask_login.current_user.is_{role}");
    (cx.resolved(rid, reference).as_deref() == Some(&expected[..])).then_some(form == "not")
}

fn direct_forward<'a>(cx: &Ctx<'a>, stmt: &'a Made, outer_param: &str, wrapper_id: &str) -> bool {
    if cx.x.s(stmt, "statement_class") != Some("Return") {
        return false;
    }
    let Some((cid, call)) = direct_call(cx, stmt) else {
        return false;
    };
    let Some((rid, r)) = cx.callee(call) else {
        return false;
    };
    let Some(binding) = cx
        .site_of
        .get(rid)
        .and_then(|site| cx.x.s(site, "site"))
        .and_then(|id| cx.x.by_id(id))
    else {
        return false;
    };
    let Some((outer, _)) = cx.params_by_def.iter().find(|(_, params)| {
        params.iter().any(|p| {
            node_of(cx, p) == node_of(cx, binding) && cx.x.s(p, "name") == Some(outer_param)
        })
    }) else {
        return false;
    };
    if find_returned_inner_def(cx, outer).map(|(id, _)| id) != Some(wrapper_id)
        || cx.x.s(r, "dotted") != Some(outer_param)
    {
        return false;
    }
    // This witnessed subset has a static URL and a view accepting the empty request
    // argument list. Passing other values requires a separate call-signature witness.
    cx.args(cid).is_empty()
}

#[derive(Clone, Copy, PartialEq, Eq)]
enum Walk {
    Denied,
    Forward,
    Fallthrough,
    Unread,
}

/// Interpret only the selected caller path. Falling off a selected if arm resumes its
/// parent's tail. Dead arms and statements after the first terminal never contribute.
fn missing_path<'a>(
    cx: &Ctx<'a>,
    block: &[(&str, &'a Made)],
    wrapped: Option<(&str, &str)>,
    role: Option<&str>,
    depth: usize,
) -> Walk {
    if depth > 32 {
        return Walk::Unread;
    }
    for (id, stmt) in block {
        if flask_denial(cx, stmt) {
            return Walk::Denied;
        }
        match cx.x.s(stmt, "statement_class") {
            Some("If") => {
                let Some(node) = cx.direct_child(stmt, "test") else {
                    return Walk::Unread;
                };
                let Some((_, cmp)) =
                    cx.x.of("pysyn.comparison")
                        .iter()
                        .find(|(_, c)| node_of(cx, c) == Some(node))
                else {
                    return Walk::Unread;
                };
                let Some(selected) = known_test(cx, cmp, role) else {
                    return Walk::Unread;
                };
                let next = missing_path(
                    cx,
                    cx.children(id, if selected { "body" } else { "orelse" }),
                    wrapped,
                    role,
                    depth + 1,
                );
                if next != Walk::Fallthrough {
                    return next;
                }
            }
            Some("Pass") => {}
            Some("Return")
                if wrapped.is_some_and(|(param, def)| direct_forward(cx, stmt, param, def)) =>
            {
                return Walk::Forward;
            }
            Some("Return") if wrapped.is_none() && literal_response(cx, stmt) => {
                return Walk::Forward;
            }
            _ => return Walk::Unread,
        }
    }
    Walk::Fallthrough
}

/// Read the returned bare identifier of a `Return` statement (`return wrapper`, `return f`).
/// Note: `syn.exit` only populates `dotted` for `Raise`; for `Return` with `value_form == "name"`,
/// read the bare reference that is the returned value.
fn returned_name_in_stmt<'a>(cx: &Ctx<'a>, sid: &str, s: &'a Made) -> Option<&'a str> {
    if cx.x.s(s, "statement_class") != Some("Return") {
        return None;
    }
    let ex = cx.exit_in_stmt(sid)?;
    if cx.x.s(ex, "value_form") != Some("name") {
        return None;
    }
    let (_, reference) = cx.ref_by_path_node.get(&cx.direct_child(s, "value")?)?;
    (cx.x.i(reference, "parts") == Some(1))
        .then(|| cx.x.s(reference, "dotted"))
        .flatten()
}

/// Find the inner wrapper `def` returned by a decorator `def`: `def dec(f): ... def wrapper(...): ... return wrapper`.
fn find_returned_inner_def<'a>(cx: &Ctx<'a>, outer_def_id: &str) -> Option<(&'a str, &'a Made)> {
    let body = cx.def_body(outer_def_id);
    let [(_, stmt), (rid, ret)] = body else {
        return None;
    };
    if cx.x.s(stmt, "statement_class") != Some("FunctionDef") {
        return None;
    }
    let name = returned_name_in_stmt(cx, rid, ret)?;
    let def = cx
        .def_by_path_node
        .get(&(cx.x.s(stmt, "path")?, cx.x.i(stmt, "node")?))?;
    (cx.x.s(def.1, "name") == Some(name)).then_some(*def)
}

fn decorator<'a>(cx: &Ctx<'a>, dec: &'a Made) -> Guard {
    let dotted = cx.x.s(dec, "dotted").unwrap_or("");
    let called = cx.x.b(dec, "is_call") == Some(true);
    let node = node_of(cx, dec);
    let reference = node.and_then(|pn| {
        if called {
            cx.call_by_path_node
                .get(&pn)
                .and_then(|(_, c)| cx.callee(c))
        } else {
            cx.ref_by_path_node.get(&pn).copied()
        }
    });
    let external = reference.and_then(|(rid, r)| cx.resolved(rid, r));
    let role_decl = cx.declared_roles.get(dotted);

    let unread = |why: &str| {
        Guard::unread(&format!(
            "{dotted}: {why}. On Enterprise: supply the selected guard definition and matching role."
        ))
    };
    if external.as_deref().is_some_and(|q| {
        STOCK_ROLE_LIBS.contains(&q.split('.').next().unwrap_or(""))
            && STOCK_ROLE_DECORATORS.contains(&q.rsplit('.').next().unwrap_or(""))
    }) {
        return unread("third-party role behavior has no matching implementation footing");
    }
    let Some([(definition, role)]) = role_decl.map(Vec::as_slice) else {
        return unread("declared role and defining function unread");
    };
    let Some((did, def)) = reference.and_then(|(rid, r)| cx.resolve_ref_to_def(rid, r)) else {
        return unread("callable binding unread");
    };
    if !synchronous(cx, def)
        || definition != &cx.view_qualified_name(def)
        || called
        || role.is_empty()
        || cx.decs_by_def.contains_key(did)
    {
        return unread("declared definition, factory arguments or decorator application unread");
    }
    let Some([param]) = cx.params_by_def.get(did).map(Vec::as_slice) else {
        return unread("wrapped parameter unread");
    };
    if !matches!(
        cx.x.s(param, "parameter_kind"),
        Some("positional_or_keyword" | "positional_only")
    ) {
        return unread("decorator invocation unread");
    }
    let Some(name) = cx.x.s(param, "name") else {
        return unread("wrapped parameter unread");
    };
    let Some((wid, wrapper)) = find_returned_inner_def(cx, did) else {
        return unread("function returned by the decorator unread");
    };
    if !synchronous(cx, wrapper) {
        return unread("wrapper execution is deferred");
    }
    if cx.params_by_def.get(wid).is_some_and(|params| {
        params.iter().any(|p| {
            !matches!(
                cx.x.s(p, "parameter_kind"),
                Some("var_positional" | "var_keyword")
            )
        })
    }) {
        return unread("wrapper request signature unread");
    }
    if let Some(decs) = cx.decs_by_def.get(wid) {
        // The wrapped function may itself have been replaced by another decorator. functools.wraps
        // only copies metadata, but its call and captured parameter must both be read.
        let [w] = decs.as_slice() else {
            return unread("wrapper has other decorators");
        };
        let Some((cid, c)) = node_of(cx, w).and_then(|pn| cx.call_by_path_node.get(&pn).copied())
        else {
            return unread("wrapper metadata decorator unread");
        };
        if cx
            .callee(c)
            .and_then(|(rid, r)| cx.resolved(rid, r))
            .as_deref()
            != Some("functools.wraps")
            || !matches!(cx.args(cid), [a] if cx.x.s(a,"dotted") == Some(name) && cx.x.i(a,"position") == Some(0))
        {
            return unread("wrapper metadata decorator unread");
        }
    }
    let walk = |role| missing_path(cx, cx.def_body(wid), Some((name, wid)), role, 0);
    let unconditional = walk(None);
    let assumes_loader = cx.x.s(wrapper, "path").is_some()
        && cx.x.i(wrapper, "line").is_some()
        && unconditional == Walk::Unread
        && walk(Some(role)) == Walk::Denied;
    let step = match unconditional {
        Walk::Denied => Step::Deny,
        Walk::Forward => Step::Forward,
        _ if assumes_loader => Step::Deny,
        _ => Step::Unresolved,
    };
    Guard {
        step,
        role: Some(role.clone()),
        assumes_loader,
        loader_site: cx
            .x
            .s(wrapper, "path")
            .zip(cx.x.i(wrapper, "line"))
            .map(|(p, l)| (p.to_string(), l)),
        marked: true,
        reason: format!("{definition}: required role {role}"),
    }
}

/// The existing route maker establishes closed registration, a unique rule, and
/// the absence of pre-view hooks for a concrete method. Additional aliases, blueprint
/// bindings and middleware paths require their own invocation evidence.
fn registered_view(cx: &Ctx, definition: &str, registration: i64, methods: &str, path: &str) -> bool {
    if !cx.x.by_id(definition).is_some_and(|def| synchronous(cx, def)) || !cx.scoped_release || path.contains('<') || methods.is_empty() {
        return false;
    }
    // Match registration identity as well as method and rule. A dead route
    // elsewhere can spell exactly the same rule as a registered export.
    methods.split(',').all(|method| {
        let at = format!("{method} {path}");
        if !cx.registered_views.get(&at).is_some_and(|(id, position)| id == definition && *position == registration) {
            return false;
        }
        let mut rows = cx.x.of("flask.route").iter().filter(|(_, r)| cx.x.s(r, "at") == Some(at.as_str()));
        let Some((_, r)) = rows.next() else { return false };
        rows.next().is_none()
            && cx.x.s(r, "listed") == Some("closed")
            && cx.x.s(r, "view_form") == Some("repository")
            && cx.x.s(r, "pre_view") == Some("none")
            && cx.x.s(r, "signals") == Some("none")
            && cx.x.s(r, "same_reduced") == Some("one")
            && cx.x.s(r, "reach_opener") == Some("")
            && cx.x.s(r, "footing_exception") == Some("none")
            && cx.x.s(r, "view_parameters") == Some("rule_variables")
    })
}

type RouteState = (
    &'static str,
    &'static str,
    Option<&'static str>,
    Option<String>,
);

fn classify_route<'a>(
    cx: &Ctx<'a>,
    did: &str,
    guards: &[Guard],
    above: bool,
    registered: bool,
    file: &str,
    line: i64,
) -> RouteState {
    let body = cx.def_body(did);
    let location = format!("{file}:{line}");
    let marked = guards.iter().filter(|g| g.marked).collect::<Vec<_>>();
    let plain_body = matches!(body, [(_, s)] if literal_response(cx,s));
    if registered && marked.is_empty() && !above && plain_body {
        return ("plain", "none", None, None);
    }
    let unread = |why: &str| {
        (
            "role_guarded",
            "unread_guard",
            Some("route_chain"),
            Some(format!(
                "{location} {why}. On Enterprise: read the selected role, registration and callable chain."
            )),
        )
    };
    let Some(required) = marked.iter().find(|g| g.role.is_some()) else {
        return unread("required role and defining function unread");
    };
    if above {
        return unread("declared role appears above the registration");
    }
    let role = required.role.as_deref();
    if marked
        .iter()
        .any(|g| g.role.is_some() && g.role.as_deref() != role)
    {
        return unread("different declared role predicates");
    }
    let terminal = match missing_path(cx, body, None, None, 0) {
        Walk::Denied => Outcome::Denied,
        Walk::Forward => Outcome::Reaches,
        _ => Outcome::Unread,
    };
    if !registered {
        if marked.iter().any(|g| g.step == Step::Unresolved) {
            return (
                "role_guarded",
                "unread_body",
                Some("route_chain"),
                Some(format!(
                    "{location} {}, refusal path and effective registration unread. On Enterprise: supply the wrapper and request configuration.",
                    marked[0].reason
                )),
            );
        }
        return unread("effective application registration and pre-view chain unread");
    }
    let evidence = &required.reason;
    // Other roles and opaque wrappers may replace the continuation. Only an
    // earlier denial on this same caller can make their behavior immaterial.
    let steps = guards.iter().map(|g| {
        let step = if g.role.as_deref() == role {
            g.step
        } else {
            Step::Unresolved
        };
        (
            if g.assumes_loader {
                Step::Unresolved
            } else {
                step
            },
            step,
        )
    });
    let (outcome, assumes_loader) = denial_under_premise(steps, terminal);
    if assumes_loader {
        return (
            "role_guarded",
            "role_source_unread",
            Some("route_chain"),
            Some(format!(
                "{location} {evidence}. On Enterprise: inspect the deployed user loader and its role mapping."
            )),
        );
    }
    match outcome {
        Outcome::Denied => (
            "role_guarded",
            "enforced",
            Some("route_chain"),
            Some(format!(
                "{location} {evidence}, denial before the protected effect"
            )),
        ),
        Outcome::Reaches => (
            "role_guarded",
            "unauthorized_reach",
            Some("route_chain"),
            Some(format!(
                "{location} {evidence}, missing-role path reaches the selected view result"
            )),
        ),
        Outcome::Unread => (
            "role_guarded",
            "unread_body",
            Some("route_chain"),
            Some(format!(
                "{location} {evidence}, role source or refusal path unread. On Enterprise: supply the selected wrapper and the caller-to-role binding."
            )),
        ),
    }
}

struct DiscoveredRoute {
    loader_site: Option<(String, i64)>,
    at: String,
    route_path: String,
    view_def_id: Option<String>,
    view_target: String,
    route_kind: &'static str,
    guard_state: &'static str,
    guard_form: Option<&'static str>,
    detail: Option<String>,
}

fn extract_route_rule_and_methods<'a>(
    cx: &Ctx<'a>,
    cid: &str,
    method_name: &str,
) -> (Option<String>, String) {
    let args = cx.args(cid);
    let rule = args
        .iter()
        .find(|a| cx.x.i(a, "position") == Some(0) && matches!(cx.x.v(a, "keyword"), Value::Null))
        .or_else(|| args.iter().find(|a| cx.x.s(a, "keyword") == Some("rule")))
        .and_then(|a| cx.str_lit_from_arg(a))
        .map(str::to_string);

    let default_m = match method_name {
        "get" => "GET",
        "post" => "POST",
        "put" => "PUT",
        "delete" => "DELETE",
        "patch" => "PATCH",
        _ => "GET",
    };
    let mut methods = default_m.to_string();
    if let Some(ma) = args
        .iter()
        .find(|a| cx.x.s(a, "keyword") == Some("methods"))
    {
        if let Some(lid) = cx.x.s(ma, "literal") {
            let mut ms: Vec<String> =
                cx.x.of("syn.literal")
                    .iter()
                    .filter(|(_, l)| {
                        cx.x.s(l, "parent") == Some(lid) && cx.x.s(l, "literal_type") == Some("str")
                    })
                    .filter_map(|(_, l)| cx.x.s(l, "value_str").map(|s| s.to_ascii_uppercase()))
                    .collect();
            if !ms.is_empty() {
                ms.sort();
                ms.dedup();
                methods = ms.join(",");
            }
        }
    }
    (rule, methods)
}

/// Unwrap an expression passed as `view_func` in `add_url_rule`: returns `(Option<(view_def_id, view_def)>, Vec<(call_id, call)>)`.
fn unwrap_view_func<'a>(
    cx: &Ctx<'a>,
    arg: &'a Made,
) -> (Option<(&'a str, &'a Made)>, Vec<(&'a str, &'a Made)>) {
    let mut wrappers = Vec::new();
    let Some(val_id) = cx.x.s(arg, "value") else {
        return (None, wrappers);
    };
    let Some((vp, vn)) = cx.node_pn(Some(val_id)) else {
        return (None, wrappers);
    };
    // Case 1: direct reference to a def (`view_func=panel` or `view_func=views.panel`)
    if let Some((rid, r)) = cx.ref_by_path_node.get(&(vp, vn)).copied() {
        if let Some(def) = cx.resolve_ref_to_def(rid, r) {
            return (Some(def), wrappers);
        }
    }
    // Case 2: call wrapping a view (`view_func=admin_required(panel)` or `view_func=permission_required("edit")(panel)`)
    if let Some((cid, c)) = cx.call_by_path_node.get(&(vp, vn)).copied() {
        wrappers.push((cid, c));
        if let Some(a0) = cx.args(cid).first() {
            let (inner_def, mut more) = unwrap_view_func(cx, *a0);
            wrappers.append(&mut more);
            return (inner_def, wrappers);
        }
    }
    (None, wrappers)
}

pub(super) fn make(handed: &Handed) -> Returned {
    super::with_factory_condition(handed, read(handed), "flask.role_guard_assumption")
}

fn read(handed: &Handed) -> Returned {
    let py = input(handed.input)?;
    let decl = declaration(py)?;
    let x = Facts::from_handed(handed)?;
    let mut cx = Ctx::new(&x, &decl);
    cx.registered_views = super::route::registered_views(handed)?;

    let mut listing_complete = matches!(
        json::get(&decl, "registrations_complete"),
        Some(Value::Bool(true))
    );
    let mut stopping_gap =
        (!listing_complete).then(|| "route registration inventory unstated".to_string());
    let mut custom_role_decorators: BTreeSet<String> = BTreeSet::new();

    // 1. Check file outcomes, syntax gaps, and dynamic sites for listing completeness
    for (_, fo) in cx.x.of("syn.file_outcome") {
        let outcome = cx.x.s(fo, "outcome").unwrap_or("");
        if outcome != "accepted" {
            listing_complete = false;
            if stopping_gap.is_none() {
                let p = cx.x.s(fo, "path").unwrap_or("<file>");
                stopping_gap = Some(format!("file_outcome:{p}:{outcome}"));
            }
        }
    }
    const LISTING_FLASK_GAPS: &[&str] = &[
        "flask.factory_declared",
        "flask.app_objects_several",
        "flask.app_objects_absent",
        "flask.app_construction_unread",
        "flask.app_objects_not_of_type",
        "flask.module_not_found",
        "flask.binding_not_one",
        "flask.constructor_not_read",
        "flask.file_refused",
        "flask.file_in_no_root",
        "flask.file_over_bound",
        "flask.file_not_decoded",
        "flask.syntax_gap",
    ];
    const LISTING_PYSYN_GAPS: &[&str] = &[
        "pysyn.import_of_unread_file_of_input",
        "pysyn.import_of_module_of_input_not_in_folder",
        "pysyn.import_dynamic",
        "pysyn.import_system_changed",
        "pysyn.packages_imported_not_whole",
        "pysyn.import_of_bare_folder",
        "pysyn.module_shadowed",
        "pysyn.file_parse_failed",
    ];
    for (_, g) in cx.x.of("syn.gap") {
        let ext = cx.x.s(g, "extent").unwrap_or("");
        let wk = cx.x.s(g, "withholds_kind").unwrap_or("");
        let c = cx.x.s(g, "construct").unwrap_or("gap");
        // A gap in the base identity decorator's credit is not by itself
        // a missing registration. This maker binds the declared role and
        // walks the actual decorators on the already registered callable.
        let registration_gap = wk == "flask.route"
            && matches!(cx.x.s(g, "withholds_field"), None | Some("listed"))
            && !matches!(
                c,
                "flask.decorator_not_declared" | "flask.guard_definition_differs"
            );
        if registration_gap || LISTING_FLASK_GAPS.contains(&c) || LISTING_PYSYN_GAPS.contains(&c) {
            listing_complete = false;
            if stopping_gap.is_none() {
                let p = cx.x.s(g, "withholds_path").unwrap_or("<input>");
                stopping_gap = Some(format!("listing_gap:{c}:{p}"));
            }
            continue;
        }
        if matches!(ext, "file" | "module" | "input")
            && matches!(
                wk,
                "syn.file_outcome"
                    | "syn.statement"
                    | "syn.definition"
                    | "syn.decorator"
                    | "syn.call"
                    | "syn.call_argument"
                    | "syn.reference"
                    | "syn.binding"
                    | "syn.binding_site"
                    | "syn.import"
                    | "syn.exit"
                    | "syn.scope"
                    | "pysyn.module_name"
                    | "pysyn.comparison"
                    | "pysyn.boolean_operand"
            )
        {
            listing_complete = false;
            if stopping_gap.is_none() {
                let p = cx.x.s(g, "withholds_path").unwrap_or("<input>");
                stopping_gap = Some(format!("syntax_gap:{c}:{p}"));
            }
        }
    }
    for (_, ds) in cx.x.of("syn.dynamic_site") {
        listing_complete = false;
        if stopping_gap.is_none() {
            let p = cx.x.s(ds, "path").unwrap_or("<file>");
            let l = cx.x.i(ds, "line").unwrap_or(0);
            stopping_gap = Some(format!("dynamic_site:{p}:{l}"));
        }
    }

    // 2. Discover Blueprint prefixes (`bp = Blueprint("admin", __name__, url_prefix="/admin")` and `app.register_blueprint(bp, url_prefix="/admin")`)
    let mut bp_prefixes: BTreeMap<String, String> = BTreeMap::new();
    for (cid, c) in cx.x.of("syn.call") {
        let last = cx.x.s(c, "last").unwrap_or("");
        if last == "Blueprint" {
            if let Some(up) = cx
                .args(cid)
                .iter()
                .find(|a| cx.x.s(a, "keyword") == Some("url_prefix"))
                .and_then(|a| cx.str_lit_from_arg(a))
            {
                if let Some(sid) = cx.x.s(c, "statement") {
                    for (_, b) in cx.x.of("syn.binding") {
                        if cx.x.s(b, "statement") == Some(sid) {
                            if let Some(bn) = cx.x.s(b, "name") {
                                bp_prefixes.insert(bn.to_string(), up.to_string());
                            }
                        }
                    }
                }
            }
        } else if last == "register_blueprint" {
            let args = cx.args(cid);
            if let Some(bp_arg) = args.first() {
                if let Some(bp_name) = cx.x.s(bp_arg, "last").or_else(|| cx.x.s(bp_arg, "dotted")) {
                    if let Some(up) = args
                        .iter()
                        .find(|a| cx.x.s(a, "keyword") == Some("url_prefix"))
                        .and_then(|a| cx.str_lit_from_arg(a))
                    {
                        bp_prefixes.insert(bp_name.to_string(), up.to_string());
                    }
                }
            }
        }
    }

    // 3. Collect decorator route registrations across every function `def`
    let mut routes: Vec<DiscoveredRoute> = Vec::new();
    let mut used_ats: BTreeMap<String, usize> = BTreeMap::new();
    let mut unique_at = |base: String| -> String {
        let mut s = base;
        while s.len() > 210 {
            s.pop();
        }
        let n = used_ats.entry(s.clone()).or_insert(0);
        *n += 1;
        if *n == 1 { s } else { format!("{s}#{n}") }
    };

    for (def_id, def) in cx.x.of("syn.definition") {
        if cx.x.s(def, "definition_kind") != Some("function") {
            continue;
        }
        let decs = cx
            .decs_by_def
            .get(&def_id[..])
            .map(Vec::as_slice)
            .unwrap_or(&[]);
        if decs.is_empty() {
            continue;
        }
        // Identify which decorators on this def are route registrations
        let mut reg_indices: Vec<(i64, &Made)> = Vec::new();
        for d in decs {
            let is_call = cx.x.b(d, "is_call") == Some(true);
            let last = cx.x.s(d, "last").unwrap_or("");
            if is_call && ROUTE_METHODS.contains(&last) {
                let idx = cx.x.i(d, "index").unwrap_or(-1);
                reg_indices.push((idx, *d));
            }
        }
        if reg_indices.is_empty() {
            continue;
        }

        let view_target = cx.view_qualified_name(def);

        for (reg_idx, reg_dec) in &reg_indices {
            let rpath = cx.x.s(reg_dec, "path").unwrap_or("");
            let rnode = cx.x.i(reg_dec, "node").unwrap_or(-1);
            let rline = cx.x.i(reg_dec, "line").unwrap_or(0);
            let mname = cx.x.s(reg_dec, "last").unwrap_or("route");
            let recv_last =
                cx.x.s(reg_dec, "receiver_last")
                    .or_else(|| cx.x.s(reg_dec, "root"))
                    .unwrap_or("");
            let prefix = bp_prefixes.get(recv_last).map(String::as_str);

            let (rule_opt, methods) =
                if let Some((cid, _)) = cx.call_by_path_node.get(&(rpath, rnode)) {
                    extract_route_rule_and_methods(&cx, cid, mname)
                } else {
                    (None, "GET".to_string())
                };

            let full_rule = match rule_opt {
                Some(r) => normalize_rule(prefix, &r),
                None => {
                    listing_complete = false;
                    if stopping_gap.is_none() {
                        stopping_gap = Some(format!("route_rule_unread:{rpath}:{rline}"));
                    }
                    format!("<unread@{rpath}:{rline}>")
                }
            };

            let mut applied = Vec::new();
            let mut above = false;
            for d in decs {
                let i = cx.x.i(d, "index").unwrap_or(-1);
                if reg_indices.iter().any(|(r, _)| *r == i) {
                    continue;
                }
                let part = decorator(&cx, d);
                if part.marked {
                    custom_role_decorators
                        .insert(cx.x.s(d, "dotted").unwrap_or("unread").to_string());
                }
                if i > *reg_idx {
                    applied.push(part);
                } else if part.marked {
                    above = true;
                }
            }
            let registered = registered_view(&cx, def_id, *reg_idx, &methods, &full_rule);
            let (route_kind, guard_state, guard_form, detail) =
                classify_route(&cx, def_id, &applied, above, registered, rpath, rline);
            let at = unique_at(format!("{methods} {full_rule} [{rpath}:{rline}]"));
            routes.push(DiscoveredRoute {
                loader_site: applied
                    .iter()
                    .find(|g| g.assumes_loader)
                    .and_then(|g| g.loader_site.clone()),
                at,
                route_path: format!("{methods} {full_rule}"),
                view_def_id: Some(def_id.clone()),
                view_target: view_target.clone(),
                route_kind,
                guard_state,
                guard_form,
                detail,
            });
        }
    }

    // 4. Collect `add_url_rule(...)` registrations
    for (cid, c) in cx.x.of("syn.call") {
        if cx.x.s(c, "attr") != Some("add_url_rule") {
            continue;
        }
        let rpath = cx.x.s(c, "path").unwrap_or("");
        let rline = cx.x.i(c, "line").unwrap_or(0);
        let recv_last =
            cx.x.s(c, "receiver_last")
                .or_else(|| cx.x.s(c, "root"))
                .unwrap_or("");
        let prefix = bp_prefixes.get(recv_last).map(String::as_str);

        let (rule_opt, methods) = extract_route_rule_and_methods(&cx, cid, "route");
        let full_rule = match rule_opt {
            Some(r) => normalize_rule(prefix, &r),
            None => {
                listing_complete = false;
                if stopping_gap.is_none() {
                    stopping_gap = Some(format!("add_url_rule_unread:{rpath}:{rline}"));
                }
                continue;
            }
        };

        let args = cx.args(cid);
        let vf_arg = args
            .iter()
            .find(|a| cx.x.s(a, "keyword") == Some("view_func"))
            .or_else(|| {
                args.iter().find(|a| {
                    cx.x.i(a, "position") == Some(2) && matches!(cx.x.v(a, "keyword"), Value::Null)
                })
            });
        let Some(vf) = vf_arg else {
            listing_complete = false;
            stopping_gap.get_or_insert_with(|| format!("{rpath}:{rline} endpoint callable unread"));
            continue;
        };
        let (view, wrappers) = unwrap_view_func(&cx, vf);
        let mut parts: Vec<Guard> = wrappers
            .into_iter()
            .map(|_| Guard::unread("unread inline wrapper binding"))
            .collect();
        let (view_def_id, view_target, route_kind, guard_state, guard_form, detail) =
            if let Some((did, d)) = view {
                if let Some(decs) = cx.decs_by_def.get(did) {
                    for dec in decs {
                        if !ROUTE_METHODS.contains(&cx.x.s(dec, "last").unwrap_or("")) {
                            parts.push(decorator(&cx, dec));
                        }
                    }
                }
                let registered = registered_view(&cx, did, -1, &methods, &full_rule);
                let (kind, state, form, why) =
                    classify_route(&cx, did, &parts, false, registered, rpath, rline);
                (
                    Some(did.to_string()),
                    cx.view_qualified_name(d),
                    kind,
                    state,
                    form,
                    why,
                )
            } else {
                listing_complete = false;
                stopping_gap
                    .get_or_insert_with(|| format!("{rpath}:{rline} registered callable unread"));
                (
                    None,
                    "<unread>".to_string(),
                    "role_guarded",
                    "unread_guard",
                    Some("registration"),
                    Some(format!("{rpath}:{rline} registered callable unread")),
                )
            };
        let at = unique_at(format!("{methods} {full_rule} [{rpath}:{rline}]"));
        routes.push(DiscoveredRoute {
            loader_site: None,
            at,
            route_path: format!("{methods} {full_rule}"),
            view_def_id,
            view_target,
            route_kind,
            guard_state,
            guard_form,
            detail,
        });
    }

    // Shared callables require the role and request chain of each registration.
    let mut guarded_route_for_view: BTreeMap<String, String> = BTreeMap::new();
    for r in &routes {
        if r.route_kind == "role_guarded" {
            if let Some(vid) = &r.view_def_id {
                guarded_route_for_view
                    .entry(vid.clone())
                    .or_insert_with(|| r.route_path.clone());
            }
        }
    }
    for r in &mut routes {
        if r.route_kind == "plain" {
            if let Some(vid) = &r.view_def_id {
                if let Some(guarded_rp) = guarded_route_for_view.get(vid) {
                    r.route_kind = "role_guarded";
                    r.guard_state = "unread_guard";
                    r.guard_form = Some("alias_route");
                    r.detail = Some(format!(
                        "registration {} shares callable {} with {}; same required role and request chain unread",
                        r.route_path, r.view_target, guarded_rp
                    ));
                }
            }
        }
    }

    // Every explicitly registered repository entry read by the base inventory must be
    // represented here before a negative inventory can be returned.
    if cx.x.of("flask.route").is_empty()
        || cx.x.of("flask.route").iter().any(|(_, r)| {
            cx.x.s(r, "listed") != Some("closed")
                || (cx.x.s(r, "implicit") == Some("no")
                    && cx.x.s(r, "view_form") == Some("repository")
                    && !routes
                        .iter()
                        .any(|seen| cx.x.s(r, "at") == Some(seen.route_path.as_str())))
        })
    {
        listing_complete = false;
        stopping_gap.get_or_insert_with(|| "registered route inventory unread".to_string());
    }

    // 6. Emit facts
    let total_route_count = routes.len() as i64;
    let role_route_count = routes
        .iter()
        .filter(|r| r.route_kind == "role_guarded")
        .count() as i64;
    let custom_count = custom_role_decorators.len() as i64;

    let mut drafts: Vec<Draft> = Vec::with_capacity(routes.len() + 2);
    drafts.push(Draft {
        kind: KIND_LISTING,
        values: vec![
            ("scope", Value::Str("application".to_string())),
            (
                "listing_complete",
                Value::Str(
                    if listing_complete {
                        "complete"
                    } else {
                        "incomplete"
                    }
                    .to_string(),
                ),
            ),
            ("role_route_count", Value::Int(role_route_count.to_string())),
            (
                "total_route_count",
                Value::Int(total_route_count.to_string()),
            ),
            (
                "custom_role_decorators",
                Value::Int(custom_count.to_string()),
            ),
            ("stopping_gap", stopping_gap.map_or(Value::Null, Value::Str)),
        ],
    });

    if routes.is_empty() {
        // Emit one sentinel plain route fact so auth2_route_fold always emits `no_case` cleanly on 0-route apps
        drafts.push(Draft {
            kind: KIND_ROUTE,
            values: vec![
                ("at", Value::Str("application".to_string())),
                ("route_kind", Value::Str("plain".to_string())),
                ("guard_state", Value::Str("none".to_string())),
                ("guard_form", Value::Null),
                ("view_target", Value::Null),
                ("detail", Value::Null),
            ],
        });
    } else {
        let supports_loader = handed
            .kinds
            .files
            .iter()
            .flat_map(|f| &f.kinds)
            .any(|kind| kind.id == "flask.role_guard_assumption");
        for mut r in routes {
            if r.guard_state == "role_source_unread" && !supports_loader {
                r.guard_state = "unread_body";
            }
            if r.guard_state == "role_source_unread" {
                let (path, line) = r.loader_site.ok_or(crate::trunk::step::Stop)?;
                let on = fact_id(handed.kinds, KIND_ROUTE, &[Value::Str(r.at.clone())])?;
                drafts.push(Draft {
                    kind: "flask.role_guard_assumption",
                    values: vec![
                        ("shape", Value::Str("flask.role_source_loader".into())),
                        ("path", Value::Str(path)),
                        ("line", Value::Int(line.to_string())),
                        ("on_kind", Value::Str(KIND_ROUTE.into())),
                        ("on", Value::Str(on)),
                    ],
                });
            }
            drafts.push(Draft {
                kind: KIND_ROUTE,
                values: vec![
                    ("at", Value::Str(r.at)),
                    ("route_kind", Value::Str(r.route_kind.to_string())),
                    ("guard_state", Value::Str(r.guard_state.to_string())),
                    (
                        "guard_form",
                        r.guard_form
                            .map_or(Value::Null, |s| Value::Str(s.to_string())),
                    ),
                    ("view_target", Value::Str(r.view_target)),
                    ("detail", r.detail.map_or(Value::Null, Value::Str)),
                ],
            });
        }
    }

    finish(handed.kinds, drafts)
}
