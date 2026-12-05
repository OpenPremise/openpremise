//! The maker of `flask.elevation_route` and `flask.elevation_app` for Flask `AUTH-5`:
//! "Elevated sessions start only from a signed-in admin."
//!
//! Reads the declaration's `session_elevation_keys`, `elevation_writers`, `session_identity_key`,
//! `guards`, `libraries`, and `machinery`, together with the Python half's syntax/binding facts
//! and the earlier Flask steps (`flask.route`, `flask.machinery`, `flask.route_reach`).
//!
//! Two elevation surfaces are read across every repository route and resolved in-repo helpers
//! (bounded depth, cycle-safe):
//! 1. Session elevation key writes (`session[k] = ...`, `session.setdefault(k, ...)`,
//!    `session.update(...)`) for keys declared in `session_elevation_keys`;
//! 2. ORM/model role-attribute writes (`user.is_admin = ...`, `user.role = ...`,
//!    `user.is_superuser = ...`, `user.roles.append(...)`, `setattr(user, "is_admin", ...)`).
//!
//! Every decorator on a view is read in exact stack order (`index < route_idx` is above
//! `@app.route` and bypassed on dispatch; `index > route_idx` wraps the registered view).
//! In-repo role decorators and decorator factories are read whole (detecting fall-through
//! wrappers); unplaced or unfooted third-party decorators (e.g. `flask_security.roles_required`,
//! `@mystery_guard`) leave `role_guard = "unread"` and `unplaced_decorator = "some"` so the
//! engine never claims silent `holds` and never emits a false `disproven`.

use std::cell::RefCell;
use std::collections::{BTreeMap, BTreeSet};

use crate::json::{self, Value};
use crate::trunk::step::{Handed, Made, Returned, Status};

use super::principal_read::role_receivers::{Receiver, RoleReceivers};
use super::{Draft, Facts, declaration, file_word, finish, input, made_libraries};

const ELEVATION_ROUTE: &str = "flask.elevation_route";
const ELEVATION_APP: &str = "flask.elevation_app";

const ROLE_ATTRS: [&str; 12] = [
    "is_admin",
    "is_superuser",
    "is_staff",
    "is_superadmin",
    "role",
    "roles",
    "admin",
    "permissions",
    "user_role",
    "account_role",
    "privilege",
    "privileges",
];

const ROLE_COLLECTIONS: [&str; 5] = ["roles", "permissions", "groups", "user_permissions", "privileges"];
const COLLECTION_MUTATORS: [&str; 6] = ["append", "add", "extend", "insert", "update", "set"];

const ADMIN_FLAGS: &[&str] = &["is_admin", "is_superuser", "is_superadmin", "admin"];
const ROLE_NAMES: &[&str] = &["role", "role_name", "user_role", "account_role"];
const FLASK_LOGIN_UNSAFE_MARKERS: [&str; 6] = [
    "LOGIN_DISABLED",
    "_login_disabled",
    "request_loader",
    "header_loader",
    "anonymous_user",
    "_get_user",
];

const LISTING_GAP_CONSTRUCTS: [&str; 16] = [
    "flask.registration_unread",
    "flask.file_in_no_root",
    "flask.file_refused",
    "flask.file_over_bound",
    "flask.file_not_decoded",
    "flask.factory_declared",
    "flask.app_objects_absent",
    "flask.app_objects_several",
    "flask.app_objects_not_of_type",
    "flask.constructor_not_read",
    "flask.module_not_found",
    "flask.binding_not_one",
    "flask.app_object_undeclared",
    "flask.app_construction_unread",
    "flask.route_twice",
    "flask.route_over_length",
];

const READS: &[(&str, &[&str])] = &[
    ("syn.file_outcome", &["path", "outcome"]),
    ("syn.gap", &["construct", "withholds_kind", "extent", "withholds_path", "withholds_scope"]),
    ("pysyn.module_name", &["path", "module"]),
    ("syn.scope", &["path", "scope_kind"]),
    ("syn.binding", &["path", "node", "name", "scope", "construct", "statement"]),
    (
        "syn.statement",
        &[
            "path",
            "node",
            "line",
            "col",
            "end_line",
            "end_col",
            "statement_class",
            "owner_statement",
            "owner_definition",
            "body_field",
            "index",
        ],
    ),
    (
        "syn.call",
        &[
            "path",
            "node",
            "line",
            "col",
            "end_line",
            "end_col",
            "positional",
            "keywords",
            "attr",
            "has_star",
            "has_double_star",
            "statement",
            "dotted",
            "callee_form",
        ],
    ),
    (
        "syn.call_argument",
        &[
            "path",
            "node",
            "line",
            "col",
            "end_line",
            "end_col",
            "call",
            "position",
            "keyword",
            "form",
            "literal",
            "is_star",
            "is_double_star",
            "value",
            "dotted",
        ],
    ),
    (
        "syn.literal",
        &[
            "path",
            "node",
            "line",
            "col",
            "end_line",
            "end_col",
            "literal_type",
            "value_str",
            "value_bool",
            "items",
            "parent",
            "index",
            "key_str",
            "has_spread",
        ],
    ),
    (
        "syn.reference",
        &[
            "path",
            "node",
            "line",
            "col",
            "end_line",
            "end_col",
            "scope",
            "form",
            "context",
            "key_str",
            "dotted",
            "root",
            "last",
            "parts",
        ],
    ),
    ("syn.binding_site", &["reference", "scope_found", "name", "site", "qualified", "target", "sites", "falls_through"]),
    (
        "syn.decorator",
        &["path", "node", "line", "col", "definition", "index", "is_call", "dotted", "last", "parts", "form", "root"],
    ),
    ("syn.definition", &["path", "node", "line", "end_line", "definition_kind", "name", "bound_in", "written_in", "opens"]),
    ("syn.parameter", &["definition", "index", "name"]),
    ("syn.exit", &["exit_kind", "statement", "value_form", "dotted"]),
    ("syn.import", &["path", "node", "form", "module", "imported", "local"]),
    ("syn.enclosure", &["path", "node", "inner", "ancestor", "ancestor_class", "role", "distance"]),
    ("syn.node", &["path", "node", "line", "col", "end_line", "end_col"]),
    (
        "pysyn.comparison",
        &["path", "node", "line", "col", "end_line", "end_col", "test_form", "operators", "first_operator", "left", "right", "polarity"],
    ),
    ("flask.route", &["at", "method", "route_key", "view_form"]),
    ("flask.machinery", &["machinery", "census", "exceptions", "listing", "files_not_read", "name_table"]),
    ("flask.route_reach", &["at", "reach_closes", "footing_reach", "footing_key", "footing_exception"]),
];

fn s(text: &str) -> Value {
    Value::Str(text.to_string())
}

fn only_unreferenced_dormant_route_sinks(x: &Facts, machinery_exceptions: i64) -> Option<BTreeSet<String>> {
    if x.knows("flask.sink", &["at", "path", "line", "machinery", "form", "exception"]).is_err() {
        return None;
    }
    if x.knows("syn.dynamic_site", &["path"]).is_ok() && !x.of("syn.dynamic_site").is_empty() {
        return None;
    }
    if x.knows("syn.reference", &["root", "last"]).is_err()
        || x.knows("syn.import", &["imported"]).is_err()
        || x.of("syn.reference").iter().any(|(_, rr)| rr.status != Status::Known)
        || x.of("syn.import").iter().any(|(_, imp)| imp.status != Status::Known)
    {
        return None;
    }
    let exc_sinks: Vec<&Made> = x
        .of("flask.sink")
        .iter()
        .filter(|(_, sk)| x.s(sk, "exception").is_some_and(|e| e != "none"))
        .map(|(_, sk)| *sk)
        .collect();
    if machinery_exceptions <= 0 || exc_sinks.len() as i64 != machinery_exceptions {
        return None;
    }
    let mut dormant_fe = BTreeSet::new();
    for sk in exc_sinks {
        if x.s(sk, "machinery") != Some("routing")
            || x.s(sk, "form") != Some("registration")
            || x.s(sk, "exception") != Some("e5_not_read")
        {
            return None;
        }
        let (Some(sat), Some(spath), Some(sline)) = (x.s(sk, "at"), x.s(sk, "path"), x.i(sk, "line")) else {
            return None;
        };
        let decs: Vec<&Made> = x
            .of("syn.decorator")
            .iter()
            .filter(|(_, d)| x.s(d, "path") == Some(spath) && x.i(d, "line") == Some(sline))
            .map(|(_, d)| *d)
            .collect();
        if decs.is_empty() {
            return None;
        }
        for d in decs {
            let (Some(root), Some(nested_id)) = (x.s(d, "root"), x.s(d, "definition")) else {
                return None;
            };
            let Some(nested_def) = x.by_id(nested_id) else {
                return None;
            };
            let Some(enclosing_scope) = x.s(nested_def, "written_in") else {
                return None;
            };
            let Some((outer_id, outer_def)) = x.of("syn.definition").iter().find(|(_, od)| {
                x.s(od, "path") == Some(spath)
                    && x.s(od, "definition_kind") == Some("function")
                    && x.s(od, "opens") == Some(enclosing_scope)
            }) else {
                return None;
            };
            let is_module_top = x
                .s(outer_def, "written_in")
                .and_then(|sc| x.by_id(sc))
                .and_then(|sc| x.s(sc, "scope_kind"))
                == Some("module");
            let Some(outer_name) = x.s(outer_def, "name") else {
                return None;
            };
            let undecorated = x
                .of("syn.decorator")
                .iter()
                .all(|(_, dd)| x.s(dd, "definition") != Some(outer_id.as_str()));
            let param_matches = x.of("syn.parameter").iter().any(|(_, pr)| {
                x.s(pr, "definition") == Some(outer_id.as_str()) && x.s(pr, "name") == Some(root)
            });
            let never_referenced = x.of("syn.reference").iter().all(|(_, rr)| {
                x.s(rr, "root") != Some(outer_name) && x.s(rr, "last") != Some(outer_name)
            });
            let never_imported = x.of("syn.import").iter().all(|(_, imp)| {
                let imported = x.s(imp, "imported");
                imported != Some(outer_name) && imported != Some("*")
            });
            if !is_module_top || !undecorated || !param_matches || !never_referenced || !never_imported {
                return None;
            }
        }
        dormant_fe.insert(format!("e5_not_read at {sat}"));
    }
    Some(dormant_fe)
}

fn norm_pkg(name: &str) -> String {
    name.trim().to_ascii_lowercase().replace('-', "_")
}

#[derive(Clone, Debug, PartialEq, Eq)]
enum ElevKeys {
    Empty,
    Keys(BTreeSet<String>),
    Malformed,
}

#[derive(Clone, Debug, PartialEq, Eq)]
enum ElevWriters {
    Empty,
    NonEmpty,
    Malformed,
}

#[derive(Clone, Debug)]
struct DeclGuard {
    decorator: String,
    definition: Option<String>,
    requires: String,
    key: Option<String>,
    g_attr: Option<String>,
}

struct DeclInfo {
    identity_key: Option<String>,
    elev_keys: ElevKeys,
    elev_writers: ElevWriters,
    claimed: bool,
    guards: Vec<DeclGuard>,
    libraries: BTreeSet<String>,
    machinery: &'static str,
}

fn parse_decl(decl: &[(String, Value)], made_libs: BTreeSet<String>) -> DeclInfo {
    let identity_key = match json::get(decl, "session_identity_key") {
        Some(Value::Str(k)) if !k.is_empty() => Some(k.clone()),
        _ => None,
    };
    let elev_keys = match json::get(decl, "session_elevation_keys") {
        None | Some(Value::Null) => ElevKeys::Empty,
        Some(Value::Arr(items)) => {
            let mut set = BTreeSet::new();
            let mut ok = true;
            for item in items {
                match item {
                    Value::Str(k) if !k.is_empty() => {
                        set.insert(k.clone());
                    }
                    _ => {
                        ok = false;
                        break;
                    }
                }
            }
            if !ok {
                ElevKeys::Malformed
            } else if set.is_empty() {
                ElevKeys::Empty
            } else {
                ElevKeys::Keys(set)
            }
        }
        Some(_) => ElevKeys::Malformed,
    };
    let elev_writers = match json::get(decl, "elevation_writers") {
        None | Some(Value::Null) => ElevWriters::Empty,
        Some(Value::Arr(items)) => {
            let mut set = BTreeSet::new();
            let mut ok = true;
            for item in items {
                match item {
                    Value::Str(w) if !w.is_empty() => {
                        set.insert(w.clone());
                    }
                    _ => {
                        ok = false;
                        break;
                    }
                }
            }
            if !ok {
                ElevWriters::Malformed
            } else if set.is_empty() {
                ElevWriters::Empty
            } else {
                ElevWriters::NonEmpty
            }
        }
        Some(_) => ElevWriters::Malformed,
    };
    let claims_auth5 = match json::get(decl, "claims") {
        Some(Value::Arr(items)) => items.iter().any(|v| v.as_str() == Some("AUTH-5")),
        _ => false,
    };
    let claimed = matches!(elev_writers, ElevWriters::NonEmpty) || claims_auth5;

    let mut guards = Vec::new();
    if let Some(Value::Arr(items)) = json::get(decl, "guards") {
        for item in items {
            let Value::Obj(m) = item else { continue };
            let Some(Value::Str(decorator)) = json::get(m, "decorator") else { continue };
            let definition = match json::get(m, "definition") {
                Some(Value::Str(d)) if !d.is_empty() => Some(d.clone()),
                _ => None,
            };
            let requires = match json::get(m, "requires") {
                Some(Value::Str(r)) => r.clone(),
                _ => String::new(),
            };
            let key = match json::get(m, "key") {
                Some(Value::Str(k)) if !k.is_empty() => Some(k.clone()),
                _ => None,
            };
            let g_attr = match json::get(m, "g_attr") {
                Some(Value::Str(g)) if !g.is_empty() => Some(g.clone()),
                _ => None,
            };
            guards.push(DeclGuard { decorator: decorator.clone(), definition, requires, key, g_attr });
        }
    }

    let mut libraries: BTreeSet<String> = made_libs.into_iter().map(|l| norm_pkg(&l)).collect();
    if let Some(Value::Arr(items)) = json::get(decl, "libraries") {
        for item in items {
            match item {
                Value::Str(n) if !n.is_empty() => {
                    libraries.insert(norm_pkg(n));
                }
                Value::Obj(m) => {
                    if let Some(Value::Str(n)) = json::get(m, "name")
                        && !n.is_empty()
                    {
                        libraries.insert(norm_pkg(n));
                    }
                }
                _ => {}
            }
        }
    }

    let machinery = match json::get(decl, "machinery") {
        None => "absent",
        Some(Value::Str(w)) if w == "as_sent" => "as_sent",
        Some(_) => "other",
    };

    DeclInfo { identity_key, elev_keys, elev_writers, claimed, guards, libraries, machinery }
}

struct ECtx<'a> {
    x: &'a Facts<'a>,
    site_of: BTreeMap<&'a str, &'a Made>,
    callee_map: BTreeMap<(String, i64, i64, String), (&'a str, &'a Made)>,
    def_by_qualified: BTreeMap<String, (&'a str, &'a Made)>,
    def_by_path_node: BTreeMap<(&'a str, i64), (&'a str, &'a Made)>,
    node_id_by_pn: BTreeMap<(&'a str, i64), &'a str>,
    flask_login_unsafe: bool,
    flask_login_ready: bool,
    role_sites: RefCell<BTreeSet<(String, i64)>>,
    role_receivers: RoleReceivers<'a>,
}

impl<'a> ECtx<'a> {
    fn new(x: &'a Facts<'a>, flask_login_ready: bool, role_receivers: RoleReceivers<'a>) -> Self {
        let mut site_of = BTreeMap::new();
        for (_, bs) in x.of("syn.binding_site") {
            if let Some(r) = x.s(bs, "reference") {
                site_of.insert(r, *bs);
            }
        }
        let mut callee_map = BTreeMap::new();
        for (rid, r) in x.of("syn.reference") {
            if x.s(r, "context") != Some("load") {
                continue;
            }
            if let (Some(p), Some(l), Some(c), Some(d)) = (x.s(r, "path"), x.i(r, "line"), x.i(r, "col"), x.s(r, "dotted")) {
                callee_map.entry((p.to_string(), l, c, d.to_string())).or_insert((rid.as_str(), *r));
            }
        }
        let mut module_by_path = BTreeMap::new();
        for (_, m) in x.of("pysyn.module_name") {
            if let (Some(p), Some(md)) = (x.s(m, "path"), x.s(m, "module")) {
                module_by_path.insert(p, md);
            }
        }
        let mut def_by_qualified = BTreeMap::new();
        let mut def_by_path_node = BTreeMap::new();
        for (did, d) in x.of("syn.definition") {
            if let (Some(p), Some(n)) = (x.s(d, "path"), x.i(d, "node")) {
                def_by_path_node.insert((p, n), (did.as_str(), *d));
                if x.s(d, "definition_kind") == Some("function")
                    && let Some(name) = x.s(d, "name")
                    && let Some(md) = module_by_path.get(p)
                    && x.s(d, "bound_in")
                        .and_then(|sc| x.by_id(sc))
                        .is_some_and(|sc| x.s(sc, "scope_kind") == Some("module"))
                {
                    def_by_qualified.entry(format!("{md}.{name}")).or_insert((did.as_str(), *d));
                }
            }
        }
        let mut node_id_by_pn = BTreeMap::new();
        for (nid, n) in x.of("syn.node") {
            if let (Some(p), Some(num)) = (x.s(n, "path"), x.i(n, "node")) {
                node_id_by_pn.insert((p, num), nid.as_str());
            }
        }
        let flask_login_unsafe = has_flask_login_unsafe(x);
        ECtx { x, site_of, callee_map, def_by_qualified, def_by_path_node, node_id_by_pn, flask_login_unsafe, flask_login_ready, role_sites: RefCell::default(), role_receivers }
    }

    fn record_role_site(&self, st: &Made) {
        if let (Some(path), Some(line)) = (self.x.s(st, "path"), self.x.i(st, "line")) {
            self.role_sites.borrow_mut().insert((path.to_owned(), line));
        }
    }

    fn site(&self, rid: &str) -> Option<&'a Made> {
        self.site_of.get(rid).copied()
    }

    fn resolved(&self, rid: &str, r: &'a Made) -> Option<String> {
        let site = self.site(rid)?;
        if self.x.i(site, "sites") != Some(1) || self.x.b(site, "falls_through") != Some(false) { return None }
        let q = self.x.s(site, "qualified")?;
        let dotted = self.x.s(r, "dotted")?;
        let root = self.x.s(r, "root")?;
        let rest = dotted.strip_prefix(root)?;
        let head = self
            .x
            .s(site, "site")
            .and_then(|b| self.x.by_id(b))
            .is_some_and(|b| self.x.s(b, "construct") == Some("import_dotted_head"));
        if head && (q == root || q.starts_with(&format!("{root}."))) {
            return Some(dotted.to_string());
        }
        Some(format!("{q}{rest}"))
    }

    fn callee_of(&self, c: &'a Made) -> Option<(&'a str, &'a Made)> {
        let key = (
            self.x.s(c, "path")?.to_string(),
            self.x.i(c, "line")?,
            self.x.i(c, "col")?,
            self.x.s(c, "dotted")?.to_string(),
        );
        self.callee_map.get(&key).copied()
    }

    fn decorator_ref(&self, d: &'a Made) -> Option<(&'a str, &'a Made)> {
        let key = (
            self.x.s(d, "path")?.to_string(),
            self.x.i(d, "line")?,
            self.x.i(d, "col")?,
            self.x.s(d, "dotted")?.to_string(),
        );
        if let Some(found) = self.callee_map.get(&key).copied() {
            return Some(found);
        }
        let (p, n) = (self.x.s(d, "path")?, self.x.i(d, "node")?);
        self.x
            .of("syn.reference")
            .iter()
            .find(|(_, r)| self.x.s(r, "path") == Some(p) && self.x.i(r, "node") == Some(n))
            .map(|(i, r)| (i.as_str(), *r))
    }

    fn resolve_to_input_def(&self, rid: &str, r: &'a Made) -> Option<(&'a str, &'a Made)> {
        let bs = self.site(rid)?;
        if self.x.i(bs, "sites") != Some(1) || self.x.b(bs, "falls_through") != Some(false) { return None }
        let target = self.x.s(bs, "target")?;
        if target == "outside_input" || target == "builtin_name" {
            return None;
        }
        if let Some(bid) = self.x.s(bs, "site")
            && let Some(b) = self.x.by_id(bid)
        {
            if self.x.s(b, "construct") == Some("function_def")
                && let (Some(p), Some(n)) = (self.x.s(b, "path"), self.x.i(b, "node"))
                && let Some(found) = self.def_by_path_node.get(&(p, n)).copied()
            {
                return Some(found);
            }
        }
        if let Some(q) = self.resolved(rid, r)
            && let Some(found) = self.def_by_qualified.get(&q).copied()
        {
            return Some(found);
        }
        if let Some(q) = self.x.s(bs, "qualified")
            && let Some(found) = self.def_by_qualified.get(q).copied()
        {
            return Some(found);
        }
        None
    }

    fn is_flask_session(&self, rid: &str, r: &'a Made) -> bool {
        if let Some(n) = self.resolved(rid, r)
            && (n == "flask.session"
                || n.starts_with("flask.session.")
                || n == "flask.globals.session"
                || n.starts_with("flask.globals.session."))
        {
            return self.site(rid).and_then(|bs| self.x.s(bs, "target")) == Some("outside_input");
        }
        false
    }

    fn is_flask_g(&self, rid: &str, r: &'a Made) -> bool {
        if let Some(n) = self.resolved(rid, r)
            && (n == "flask.g"
                || n.starts_with("flask.g.")
                || n == "flask.globals.g"
                || n.starts_with("flask.globals.g."))
        {
            return self.site(rid).and_then(|bs| self.x.s(bs, "target")) == Some("outside_input");
        }
        false
    }

    fn is_current_user(&self, rid: &str, r: &'a Made, decl: &DeclInfo) -> bool {
        if !decl.libraries.contains("flask_login") || !self.flask_login_ready || self.flask_login_unsafe {
            return false;
        }
        if let Some(n) = self.resolved(rid, r)
            && (n == "flask_login.current_user"
                || n.starts_with("flask_login.current_user.")
                || n == "flask_login.utils.current_user"
                || n.starts_with("flask_login.utils.current_user."))
        {
            return self.site(rid).and_then(|bs| self.x.s(bs, "target")) == Some("outside_input");
        }
        false
    }

    fn is_flask_request(&self, rid: &str, r: &'a Made) -> bool {
        if let Some(n) = self.resolved(rid, r)
            && (n == "flask.request"
                || n.starts_with("flask.request.")
                || n == "flask.globals.request"
                || n.starts_with("flask.globals.request."))
        {
            return true;
        }
        matches!(self.x.s(r, "root"), Some("request"))
    }

    fn args_of(&self, cid: &str) -> Vec<&'a Made> {
        let mut out: Vec<&'a Made> = self
            .x
            .of("syn.call_argument")
            .iter()
            .filter(|(_, a)| self.x.s(a, "call") == Some(cid))
            .map(|(_, a)| *a)
            .collect();
        out.sort_by_key(|a| (self.x.i(a, "position").unwrap_or(i64::MAX), self.x.i(a, "col").unwrap_or(0)));
        out
    }

    fn literal(&self, id: Option<&str>) -> Option<&'a Made> {
        let f = self.x.by_id(id?)?;
        (f.kind == "syn.literal").then_some(f)
    }

    fn str_arg(&self, a: &'a Made) -> Option<String> {
        if self.x.s(a, "form") != Some("literal") {
            return None;
        }
        let l = self.literal(self.x.s(a, "literal"))?;
        (self.x.s(l, "literal_type") == Some("str"))
            .then(|| self.x.s(l, "value_str").map(str::to_string))
            .flatten()
    }

    fn def_body_stmts(&self, def_id: &str) -> Vec<(&'a str, &'a Made)> {
        let mut out: Vec<(&'a str, &'a Made)> = self
            .x
            .of("syn.statement")
            .iter()
            .filter(|(_, st)| {
                self.x.s(st, "owner_definition") == Some(def_id)
                    && matches!(self.x.v(st, "owner_statement"), Value::Null)
                    && self.x.s(st, "body_field") == Some("body")
            })
            .map(|(i, st)| (i.as_str(), *st))
            .collect();
        out.sort_by_key(|(_, st)| self.x.i(st, "index").unwrap_or(0));
        out
    }

    fn child_stmts(&self, sid: &str, field: Option<&str>) -> Vec<(&'a str, &'a Made)> {
        let mut out: Vec<(&'a str, &'a Made)> = self
            .x
            .of("syn.statement")
            .iter()
            .filter(|(_, st)| {
                self.x.s(st, "owner_statement") == Some(sid)
                    && field.is_none_or(|f| self.x.s(st, "body_field") == Some(f))
            })
            .map(|(i, st)| (i.as_str(), *st))
            .collect();
        out.sort_by_key(|(_, st)| (self.x.i(st, "line").unwrap_or(0), self.x.i(st, "index").unwrap_or(0)));
        out
    }

    /// All statements belonging to `def_id` (including inside `If`/`For`/`With`/`Try` blocks),
    /// stopping at nested `FunctionDef`/`AsyncFunctionDef`/`ClassDef` boundaries.
    fn direct_scope_stmts(&self, def_id: &str) -> Vec<(&'a str, &'a Made)> {
        let mut out = Vec::new();
        let mut stack = self.def_body_stmts(def_id);
        stack.reverse();
        while let Some((sid, st)) = stack.pop() {
            let cls = self.x.s(st, "statement_class").unwrap_or("");
            if matches!(cls, "FunctionDef" | "AsyncFunctionDef" | "ClassDef") {
                continue;
            }
            out.push((sid, st));
            let mut kids = self.child_stmts(sid, None);
            kids.reverse();
            stack.extend(kids);
        }
        out
    }

    /// Spans of nested `FunctionDef`/`AsyncFunctionDef`/`ClassDef` directly inside `def_id`,
    /// used to exclude nested defs when scanning references by source span.
    fn nested_def_spans(&self, def_id: &str) -> Vec<(&'a str, i64, i64, i64, i64)> {
        let mut spans = Vec::new();
        let mut stack = self.def_body_stmts(def_id);
        while let Some((sid, st)) = stack.pop() {
            let cls = self.x.s(st, "statement_class").unwrap_or("");
            if matches!(cls, "FunctionDef" | "AsyncFunctionDef" | "ClassDef") {
                if let (Some(p), Some(l), Some(c), Some(el), Some(ec)) = (
                    self.x.s(st, "path"),
                    self.x.i(st, "line"),
                    self.x.i(st, "col"),
                    self.x.i(st, "end_line"),
                    self.x.i(st, "end_col"),
                ) {
                    spans.push((p, l, c, el, ec));
                }
                continue;
            }
            stack.extend(self.child_stmts(sid, None));
        }
        spans
    }

    fn params_of(&self, def_id: &str) -> Vec<&'a Made> {
        let mut p: Vec<&'a Made> = self
            .x
            .of("syn.parameter")
            .iter()
            .filter(|(_, pr)| self.x.s(pr, "definition") == Some(def_id))
            .map(|(_, pr)| *pr)
            .collect();
        p.sort_by_key(|pr| self.x.i(pr, "index").unwrap_or(0));
        p
    }

    fn calls_in_stmt(&self, sid: &str) -> Vec<(&'a str, &'a Made)> {
        self.x
            .of("syn.call")
            .iter()
            .filter(|(_, c)| self.x.s(c, "statement") == Some(sid))
            .map(|(i, c)| (i.as_str(), *c))
            .collect()
    }

    fn exits_in_stmt(&self, sid: &str) -> Vec<&'a Made> {
        self.x
            .of("syn.exit")
            .iter()
            .filter(|(_, e)| self.x.s(e, "statement") == Some(sid))
            .map(|(_, e)| *e)
            .collect()
    }

    fn enclosed_direct(&self, path: &str, node: i64, class: &str, role: &str) -> Vec<&'a str> {
        let Some(&anc) = self.node_id_by_pn.get(&(path, node)) else { return Vec::new() };
        self.x
            .of("syn.enclosure")
            .iter()
            .filter(|(_, e)| {
                self.x.s(e, "ancestor") == Some(anc)
                    && self.x.s(e, "ancestor_class") == Some(class)
                    && self.x.s(e, "role") == Some(role)
                    && self.x.i(e, "distance") == Some(1)
            })
            .filter_map(|(_, e)| self.x.s(e, "inner"))
            .collect()
    }

    fn in_span(x: &Facts, f: &Made, path: &str, l0: i64, c0: i64, l1: i64, c1: i64) -> bool {
        x.s(f, "path") == Some(path)
            && match (x.i(f, "line"), x.i(f, "col"), x.i(f, "end_line"), x.i(f, "end_col")) {
                (Some(l), Some(c), Some(el), Some(ec)) => (l, c) >= (l0, c0) && (el, ec) <= (l1, c1),
                _ => false,
            }
    }
}

fn has_flask_login_unsafe(x: &Facts) -> bool {
    let bad = |t: &str| FLASK_LOGIN_UNSAFE_MARKERS.iter().any(|m| t == *m || t.split('.').any(|p| p == *m));
    x.of("syn.literal").iter().any(|(_, l)| x.s(l, "value_str").is_some_and(|v| FLASK_LOGIN_UNSAFE_MARKERS.iter().any(|m| v.contains(m))))
        || x.of("syn.reference")
            .iter()
            .any(|(_, r)| [x.s(r, "dotted"), x.s(r, "key_str"), x.s(r, "last")].into_iter().flatten().any(bad))
        || x.of("syn.binding").iter().any(|(_, b)| x.s(b, "name").is_some_and(bad))
        || x.of("syn.call_argument").iter().any(|(_, a)| x.s(a, "keyword").is_some_and(bad))
}

#[derive(Default, Clone, Debug)]
struct WriteScan {
    session_write_lines: Vec<i64>,
    orm_write_lines: Vec<i64>,
    possible_orm_lines: Vec<i64>,
    dynamic_session_write_lines: Vec<i64>,
    helper_guarded_session_line: Option<i64>,
    helper_guarded_orm_line: Option<i64>,
    helper_unread: bool,
    visited_defs: BTreeSet<String>,
}

impl WriteScan {
    fn push_unique(slot: &mut Vec<i64>, line: i64) {
        if !slot.contains(&line) {
            slot.push(line);
        }
    }

    fn role_write(&mut self, receiver: Receiver, line: i64) {
        match receiver {
            Receiver::Identity => Self::push_unique(&mut self.orm_write_lines, line),
            Receiver::Unread => Self::push_unique(&mut self.possible_orm_lines, line),
            Receiver::Unrelated => {}
        }
    }

    fn take_min(slot: &mut Option<i64>, line: i64) {
        *slot = Some(match *slot {
            Some(prev) => prev.min(line),
            None => line,
        });
    }

    fn earliest_session(&self) -> Option<i64> {
        let a = self.session_write_lines.iter().copied().min();
        match (a, self.helper_guarded_session_line) {
            (Some(x), Some(y)) => Some(x.min(y)),
            (Some(x), None) => Some(x),
            (None, Some(y)) => Some(y),
            (None, None) => None,
        }
    }

    fn earliest_orm(&self) -> Option<i64> {
        let a = self.orm_write_lines.iter().copied().min();
        match (a, self.helper_guarded_orm_line) {
            (Some(x), Some(y)) => Some(x.min(y)),
            (Some(x), None) => Some(x),
            (None, Some(y)) => Some(y),
            (None, None) => None,
        }
    }

    fn earliest_dynamic_session(&self) -> Option<i64> {
        self.dynamic_session_write_lines.iter().copied().min()
    }
}

fn dict_literal_keys(cx: &ECtx, dict_lit: &Made, dict_lit_id: &str) -> (Vec<String>, bool) {
    let x = cx.x;
    let mut keys = Vec::new();
    let mut dynamic = x.b(dict_lit, "has_spread") == Some(true);
    let expected_items = x.i(dict_lit, "items").unwrap_or(0);

    if let (Some(path), Some(node)) = (x.s(dict_lit, "path"), x.i(dict_lit, "node")) {
        let key_nodes = cx.enclosed_direct(path, node, "Dict", "keys");
        if !key_nodes.is_empty() {
            if (key_nodes.len() as i64) != expected_items {
                dynamic = true;
            }
            for kn_id in key_nodes {
                let Some(kn) = x.by_id(kn_id) else {
                    dynamic = true;
                    continue;
                };
                let (Some(kp), Some(knum)) = (x.s(kn, "path"), x.i(kn, "node")) else {
                    dynamic = true;
                    continue;
                };
                let lit = x
                    .of("syn.literal")
                    .iter()
                    .find(|(_, l)| x.s(l, "path") == Some(kp) && x.i(l, "node") == Some(knum))
                    .map(|(_, l)| *l);
                match lit {
                    Some(l) if x.s(l, "literal_type") == Some("str") => {
                        if let Some(v) = x.s(l, "value_str") {
                            keys.push(v.to_string());
                        } else {
                            dynamic = true;
                        }
                    }
                    _ => dynamic = true,
                }
            }
            return (keys, dynamic);
        }
    }

    // Fallback: inspect child `syn.literal` nodes whose `parent == dict_lit_id`.
    // In `shape.rs`, dict VALUE literals carry `index = Some(i)` and `key_str = Some(k)` (or `None` for non-str keys),
    // while dict KEY string literals carry `index = None` and `value_str = Some(k)`.
    let mut val_non_str_key = false;
    for (_, ch) in x.of("syn.literal") {
        if x.s(ch, "parent") != Some(dict_lit_id) {
            continue;
        }
        if x.i(ch, "index").is_some() {
            if let Some(k) = x.s(ch, "key_str") {
                if !keys.iter().any(|e| e == k) {
                    keys.push(k.to_string());
                }
            } else {
                val_non_str_key = true;
            }
        } else if x.s(ch, "literal_type") == Some("str")
            && let Some(k) = x.s(ch, "value_str")
            && !keys.iter().any(|e| e == k)
        {
            keys.push(k.to_string());
        }
    }
    if val_non_str_key || (keys.len() as i64) < expected_items {
        dynamic = true;
    }
    (keys, dynamic)
}

/// Compute dead-code line bounds in `def_id`:
/// - `dead_after_line`: end line of the earliest top-level statement that unconditionally terminates
///   (`abort`, `raise`, `return`, or an `if`/`else` whose both branches unconditionally terminate);
/// - `dead_if_spans`: body line ranges of top-level `if False:` blocks.
fn dead_line_filter(cx: &ECtx, def_id: &str, decl: &DeclInfo) -> (Option<i64>, Vec<(i64, i64)>) {
    let x = cx.x;
    let body = cx.def_body_stmts(def_id);
    let mut dead_after: Option<i64> = None;
    let mut dead_spans: Vec<(i64, i64)> = Vec::new();
    for (sid, st) in &body {
        if x.s(st, "statement_class") == Some("If") {
            let info = classify_if_test(cx, sid, st, decl, None);
            if info.is_literal_false {
                let if_body = cx.child_stmts(sid, Some("body"));
                if let (Some(lo), Some(hi)) = (
                    if_body.iter().filter_map(|(_, b)| x.i(b, "line")).min(),
                    if_body.iter().filter_map(|(_, b)| x.i(b, "end_line")).max(),
                ) {
                    dead_spans.push((lo, hi));
                }
            }
        }
        if branch_always_refuses(cx, &[(*sid, *st)], None, 4) {
            dead_after = x.i(st, "end_line").or_else(|| x.i(st, "line"));
            break;
        }
    }
    (dead_after, dead_spans)
}

fn is_dead_line(line: i64, dead_after: Option<i64>, dead_spans: &[(i64, i64)]) -> bool {
    dead_after.is_some_and(|dl| line > dl) || dead_spans.iter().any(|(a, b)| line >= *a && line <= *b)
}

fn scan_def_writes<'a>(
    cx: &ECtx<'a>,
    def_id: &'a str,
    def: &'a Made,
    elev_keys: Option<&BTreeSet<String>>,
    depth: u32,
    visited: &mut BTreeSet<&'a str>,
    decl: &DeclInfo,
) -> WriteScan {
    let x = cx.x;
    let mut res = WriteScan::default();
    if !visited.insert(def_id) {
        return res;
    }
    res.visited_defs.insert(def_id.to_owned());

    let (Some(path), Some(l0), Some(l1)) = (x.s(def, "path"), x.i(def, "line"), x.i(def, "end_line")) else {
        visited.remove(def_id);
        return res;
    };
    let (dead_after, dead_spans) = dead_line_filter(cx, def_id, decl);
    let stmts = cx.direct_scope_stmts(def_id);
    let stmt_ids: BTreeSet<&str> = stmts.iter().map(|(sid, _)| *sid).collect();
    let nested_spans = cx.nested_def_spans(def_id);
    let in_nested = |f: &Made| -> bool {
        nested_spans
            .iter()
            .any(|(np, nl, nc, nel, nec)| ECtx::in_span(x, f, np, *nl, *nc, *nel, *nec))
    };

    // 1. Scan non-load references directly inside `def` (excluding dead/unreachable writes)
    for (rid, r) in x.of("syn.reference") {
        let ctx = x.s(r, "context").unwrap_or("load");
        if ctx == "load" {
            continue;
        }
        if x.s(r, "path") != Some(path) {
            continue;
        }
        let Some(rline) = x.i(r, "line") else { continue };
        if rline < l0 || rline > l1 || in_nested(r) || is_dead_line(rline, dead_after, &dead_spans) {
            continue;
        }
        let form = x.s(r, "form").unwrap_or("");
        // 1a. Session elevation subscript writes
        if let Some(ekeys) = elev_keys
            && form == "subscript_on_chain"
            && cx.is_flask_session(rid, r)
        {
            match x.s(r, "key_str") {
                Some(k) => {
                    if ekeys.contains(k) {
                        WriteScan::push_unique(&mut res.session_write_lines, rline);
                    }
                }
                None => {
                    res.helper_unread = true;
                    WriteScan::push_unique(&mut res.dynamic_session_write_lines, rline);
                }
            }
            continue;
        }
        // 1b. ORM / model role-attribute writes (`user.is_admin = True`, `user.role = "admin"`, ...)
        if form == "attribute_chain"
            && x.i(r, "parts").is_some_and(|n| n >= 2)
            && !cx.is_flask_session(rid, r)
            && !cx.is_flask_g(rid, r)
            && let Some(last) = x.s(r, "last")
            && ROLE_ATTRS.contains(&last)
        {
            let dotted = x.s(r, "dotted").unwrap_or("");
            if !dotted.contains(".config.") {
                res.role_write(cx.role_receivers.classify(x, r), rline);
            }
        }
    }

    // 2. Scan calls directly inside `def`'s statements (excluding dead/unreachable calls)
    for (cid, c) in x.of("syn.call") {
        let Some(st_id) = x.s(c, "statement") else { continue };
        if !stmt_ids.contains(st_id) {
            continue;
        }
        let cline = x.i(c, "line").unwrap_or(l0);
        if is_dead_line(cline, dead_after, &dead_spans) {
            continue;
        }
        let attr = x.s(c, "attr").unwrap_or("");
        let dotted = x.s(c, "dotted").unwrap_or("");
        let args = cx.args_of(cid);

        // 2a. Session mutating method calls (`setdefault`, `update`, `__setitem__`)
        if let Some(ekeys) = elev_keys
            && let Some((rid, r)) = cx.callee_of(c)
            && cx.is_flask_session(rid, r)
        {
            if attr == "setdefault" || attr == "__setitem__" {
                let first = args.iter().find(|a| x.i(a, "position") == Some(0) && x.s(a, "keyword").is_none());
                match first.and_then(|a| cx.str_arg(a)) {
                    Some(k) => {
                        if ekeys.contains(&k) {
                            WriteScan::push_unique(&mut res.session_write_lines, cline);
                        }
                    }
                    None => {
                        res.helper_unread = true;
                        WriteScan::push_unique(&mut res.dynamic_session_write_lines, cline);
                    }
                }
                continue;
            }
            if attr == "update" {
                let mut any_dyn = x.b(c, "has_star") == Some(true) || x.b(c, "has_double_star") == Some(true);
                for a in &args {
                    if let Some(kw) = x.s(a, "keyword") {
                        if ekeys.contains(kw) {
                            WriteScan::push_unique(&mut res.session_write_lines, cline);
                        }
                    } else if x.i(a, "position") == Some(0) {
                        if x.s(a, "form") == Some("container_literal")
                            && let Some(lit_id) = x.s(a, "literal")
                            && let Some(lit) = cx.literal(Some(lit_id))
                            && x.s(lit, "literal_type") == Some("dict")
                        {
                            let (dkeys, ddyn) = dict_literal_keys(cx, lit, lit_id);
                            for k in dkeys {
                                if ekeys.contains(&k) {
                                    WriteScan::push_unique(&mut res.session_write_lines, cline);
                                }
                            }
                            if ddyn {
                                any_dyn = true;
                            }
                        } else {
                            any_dyn = true;
                        }
                    }
                }
                if any_dyn {
                    res.helper_unread = true;
                    WriteScan::push_unique(&mut res.dynamic_session_write_lines, cline);
                }
                continue;
            }
        }

        // 2b. ORM role collection mutations (`user.roles.append("admin")`, `user.permissions.add(...)`)
        let parts: Vec<&str> = dotted.split('.').collect();
        if parts.len() >= 3
            && COLLECTION_MUTATORS.contains(&attr)
            && ROLE_COLLECTIONS.contains(&parts[parts.len() - 2])
        {
            res.role_write(cx.role_receivers.classify(x, c), cline);
            continue;
        }

        // 2c. `setattr(obj, "<role_attr>", ...)`
        if dotted == "setattr"
            && cx
                .callee_of(c)
                .and_then(|(rid, _)| cx.site(rid))
                .and_then(|bs| x.s(bs, "target"))
                == Some("builtin_name")
        {
            let attr_arg = args.iter().find(|a| x.i(a, "position") == Some(1) && x.s(a, "keyword").is_none());
            if let Some(aname) = attr_arg.and_then(|a| cx.str_arg(a))
                && ROLE_ATTRS.contains(&aname.as_str())
            {
                let receiver = args.iter().find(|a| x.i(a, "position") == Some(0) && x.s(a, "keyword").is_none())
                    .map_or(Receiver::Unread, |a| cx.role_receivers.classify(x, a));
                res.role_write(receiver, cline);
            }
            continue;
        }

        // 2d. Follow resolved in-repo helper calls (bounded depth 8), isolating helper-internal guards
        if let Some((rid, r)) = cx.callee_of(c) {
            if let Some((h_id, h_def)) = cx.resolve_to_input_def(rid, r) {
                if depth == 0 {
                    res.helper_unread = true;
                } else if !visited.contains(h_id) {
                    let sub = scan_def_writes(cx, h_id, h_def, elev_keys, depth - 1, visited, decl);
                    res.visited_defs.extend(sub.visited_defs.iter().cloned());
                    if !sub.session_write_lines.is_empty() {
                        let (hs, hr, hu, _) = eval_inbody_guards(cx, h_id, &sub.session_write_lines, decl);
                        if hs && hr {
                            WriteScan::take_min(&mut res.helper_guarded_session_line, cline);
                        } else {
                            WriteScan::push_unique(&mut res.session_write_lines, cline);
                            if hu {
                                res.helper_unread = true;
                            }
                        }
                    }
                    if sub.helper_guarded_session_line.is_some() {
                        WriteScan::take_min(&mut res.helper_guarded_session_line, cline);
                    }
                    if !sub.orm_write_lines.is_empty() {
                        let (_, hr, hu, _) = eval_inbody_guards(cx, h_id, &sub.orm_write_lines, decl);
                        if hr {
                            WriteScan::take_min(&mut res.helper_guarded_orm_line, cline);
                        } else {
                            WriteScan::push_unique(&mut res.orm_write_lines, cline);
                            if hu {
                                res.helper_unread = true;
                            }
                        }
                    }
                    if !sub.possible_orm_lines.is_empty() {
                        WriteScan::push_unique(&mut res.possible_orm_lines, cline);
                    }
                    if sub.helper_guarded_orm_line.is_some() {
                        WriteScan::take_min(&mut res.helper_guarded_orm_line, cline);
                    }
                    if !sub.dynamic_session_write_lines.is_empty() {
                        WriteScan::push_unique(&mut res.dynamic_session_write_lines, cline);
                    }
                    if sub.helper_unread {
                        res.helper_unread = true;
                    }
                }
            } else if elev_keys.is_some() {
                // If `session` is passed directly to an external/unread call when elevation keys are declared
                let passes_session = args.iter().any(|a| {
                    matches!(x.s(a, "form"), Some("name") | Some("attribute_chain"))
                        && x.s(a, "path")
                            .zip(x.i(a, "line"))
                            .zip(x.i(a, "col"))
                            .zip(x.s(a, "dotted"))
                            .and_then(|(((p, l), col), d)| cx.callee_map.get(&(p.to_string(), l, col, d.to_string())).copied())
                            .is_some_and(|(arid, ar)| cx.is_flask_session(arid, ar))
                });
                if passes_session {
                    res.helper_unread = true;
                    WriteScan::push_unique(&mut res.dynamic_session_write_lines, cline);
                }
            }
        }
    }

    visited.remove(def_id);
    res
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
enum GuardEval {
    None,
    Effective,
    Bypassed,
    Unread,
}

#[derive(Clone, Copy, Debug)]
struct DecEffect {
    sign_in: GuardEval,
    role: GuardEval,
    unplaced: bool,
    denies_all: bool,
}

impl Default for DecEffect {
    fn default() -> Self {
        DecEffect {
            sign_in: GuardEval::None,
            role: GuardEval::None,
            unplaced: false,
            denies_all: false,
        }
    }
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
enum CondPolarity {
    None,
    DeniesUnauthorized,
    AdmitsAuthorized,
}

#[derive(Clone, Copy, Debug)]
struct IfTestInfo {
    signin: CondPolarity,
    role: CondPolarity,
    is_bool_and: bool,
    is_bool_or: bool,
    is_literal_false: bool,
    is_attacker_only: bool,
}

impl Default for IfTestInfo {
    fn default() -> Self {
        IfTestInfo {
            signin: CondPolarity::None,
            role: CondPolarity::None,
            is_bool_and: false,
            is_bool_or: false,
            is_literal_false: false,
            is_attacker_only: false,
        }
    }
}

fn stmt_calls_abort(cx: &ECtx, sid: &str) -> bool {
    let x = cx.x;
    let Some(st) = x.by_id(sid) else { return false };
    let (Some(path), Some(node)) = (x.s(st, "path"), x.i(st, "node")) else { return false };
    let expr = cx.enclosed_direct(path, node, "Expr", "value");
    cx.calls_in_stmt(sid).iter().any(|(_, c)| {
        let direct = x.i(c, "node").and_then(|n| cx.node_id_by_pn.get(&(path, n)));
        if c.status != Status::Known || !direct.is_some_and(|id| expr.contains(id)) {
            return false;
        }
        let Some((rid, r)) = cx.callee_of(c) else { return false };
        r.status == Status::Known
            && cx.site(rid).is_some_and(|site| site.status == Status::Known && x.s(site, "target") == Some("outside_input"))
            && matches!(cx.resolved(rid, r).as_deref(), Some("flask.abort" | "werkzeug.exceptions.abort"))
    })
}

fn stmt_calls_wrapped_param(cx: &ECtx, sid: &str, wrapped_param: Option<&str>) -> bool {
    let Some(wp) = wrapped_param else { return false };
    cx.calls_in_stmt(sid).iter().any(|(_, c)| cx.x.s(c, "dotted") == Some(wp))
}

fn stmts_ever_call_wrapped(cx: &ECtx, stmts: &[(&str, &Made)], wrapped_param: &str, depth: u32) -> bool {
    if depth == 0 {
        return true;
    }
    for (sid, st) in stmts {
        let x = cx.x;
        let (Some(path), Some(l), Some(c), Some(el), Some(ec)) = (x.s(st, "path"),
            x.i(st, "line"), x.i(st, "col"), x.i(st, "end_line"), x.i(st, "end_col")) else { return true };
        if x.of("syn.reference").iter().any(|(_, r)| x.s(r, "root") == Some(wrapped_param)
            && ECtx::in_span(x, r, path, l, c, el, ec)) {
            return true;
        }
        let kids = cx.child_stmts(sid, None);
        if !kids.is_empty() && stmts_ever_call_wrapped(cx, &kids, wrapped_param, depth - 1) {
            return true;
        }
    }
    false
}

/// Whether a sequence of statements always terminates execution (via `abort`, `raise`,
/// `return` not calling `wrapped_param`, or an `If` whose both branches terminate).
fn branch_always_refuses(cx: &ECtx, stmts: &[(&str, &Made)], wrapped_param: Option<&str>, depth: u32) -> bool {
    if depth == 0 {
        return false;
    }
    let x = cx.x;
    for (sid, st) in stmts {
        match x.s(st, "statement_class") {
            Some("Raise") => return true,
            Some("Return") => {
                if !stmt_calls_wrapped_param(cx, sid, wrapped_param) {
                    return true;
                }
            }
            Some("Expr") => {
                if stmt_calls_abort(cx, sid) {
                    return true;
                }
            }
            Some("If") => {
                let body = cx.child_stmts(sid, Some("body"));
                let orelse = cx.child_stmts(sid, Some("orelse"));
                if !body.is_empty()
                    && !orelse.is_empty()
                    && branch_always_refuses(cx, &body, wrapped_param, depth - 1)
                    && branch_always_refuses(cx, &orelse, wrapped_param, depth - 1)
                {
                    return true;
                }
            }
            _ => {}
        }
    }
    false
}

fn span_contains(a: (i64, i64, i64, i64), b: (i64, i64, i64, i64)) -> bool {
    (b.0, b.1) >= (a.0, a.1) && (b.2, b.3) <= (a.2, a.3)
}

fn collect_decl_signin_targets(decl: &DeclInfo) -> (BTreeSet<&str>, BTreeSet<&str>) {
    let mut signin_keys: BTreeSet<&str> = BTreeSet::new();
    if let Some(k) = &decl.identity_key {
        signin_keys.insert(k.as_str());
    }
    let mut signin_g_attrs: BTreeSet<&str> = BTreeSet::new();
    for g in &decl.guards {
        if matches!(g.requires.as_str(), "session_key_present" | "credential_key_present")
            && let Some(k) = &g.key
        {
            signin_keys.insert(k.as_str());
        }
        if g.requires == "g_identity_present"
            && let Some(ga) = &g.g_attr
        {
            signin_g_attrs.insert(ga.as_str());
        }
    }
    (signin_keys, signin_g_attrs)
}

#[derive(Clone, Copy, PartialEq, Eq)]
enum PrincipalTest {
    Identity,
    SignIn,
    Anonymous,
    AdminFlag,
    RoleName,
}

fn principal_test(cx: &ECtx, node: &Made, decl: &DeclInfo) -> Option<PrincipalTest> {
    let x = cx.x;
    let path = x.s(node, "path")?;
    let n = x.i(node, "node")?;
    let at_node = |f: &Made| x.s(f, "path") == Some(path) && x.i(f, "node") == Some(n);
    let (keys, attrs) = collect_decl_signin_targets(decl);
    let session_key = |key: &str| {
        if keys.contains(key) {
            Some(PrincipalTest::Identity)
        } else if ADMIN_FLAGS.contains(&key) {
            Some(PrincipalTest::AdminFlag)
        } else if ROLE_NAMES.contains(&key) {
            Some(PrincipalTest::RoleName)
        } else {
            None
        }
    };
    if let Some((cid, call)) = x.of("syn.call").iter().find(|(_, c)| at_node(c)) {
        let (rid, r) = cx.callee_of(call)?;
        let args = cx.args_of(cid);
        let [a] = args.as_slice() else { return None };
        if !cx.is_flask_session(rid, r) || x.i(r, "parts") != Some(2) || x.s(call, "attr") != Some("get")
            || x.i(call, "positional") != Some(1) || x.i(call, "keywords") != Some(0)
            || x.b(call, "has_star") != Some(false) || x.b(call, "has_double_star") != Some(false)
        {
            return None;
        }
        return session_key(&cx.str_arg(a)?);
    }
    let (rid, r) = x.of("syn.reference").iter().find(|(_, r)| at_node(r))?;
    if cx.is_flask_session(rid, r) && x.i(r, "parts") == Some(1) {
        return session_key(x.s(r, "key_str")?);
    }
    let name = x.s(r, "last")?;
    if x.i(r, "parts") != Some(2) {
        return None;
    }
    let is_current = cx.is_current_user(rid, r, decl);
    if !is_current && !cx.is_flask_g(rid, r) {
        return None;
    }
    if is_current && name == "is_authenticated" {
        Some(PrincipalTest::SignIn)
    } else if is_current && name == "is_anonymous" {
        Some(PrincipalTest::Anonymous)
    } else if !is_current && attrs.contains(name) {
        Some(PrincipalTest::Identity)
    } else if ADMIN_FLAGS.contains(&name) {
        Some(PrincipalTest::AdminFlag)
    } else if ROLE_NAMES.contains(&name) {
        Some(PrincipalTest::RoleName)
    } else {
        None
    }
}

fn classify_single_clause(
    cx: &ECtx, cmp: Option<&Made>, decl: &DeclInfo, admin_binding: Option<&str>,
) -> (CondPolarity, CondPolarity) {
    use CondPolarity::{AdmitsAuthorized, DeniesUnauthorized};
    use PrincipalTest::{AdminFlag, Anonymous, Identity, RoleName, SignIn};
    let unknown = (CondPolarity::None, CondPolarity::None);
    let Some(cmp) = cmp else { return unknown };
    let x = cx.x;
    let operand = |side: &str| x.s(cmp, side).and_then(|id| x.by_id(id)).filter(|n| n.kind == "syn.node");
    let form = x.s(cmp, "test_form");
    let test = match form {
        Some("not" | "compare") => operand("left"),
        Some("call" | "attribute_chain" | "name" | "other") => Some(cmp),
        _ => None,
    };
    let Some(test) = test else { return unknown };
    let node_matches = |a: &Made, b: &Made| {
        x.s(a, "path").is_some() && x.s(a, "path") == x.s(b, "path")
            && x.i(a, "node").is_some() && x.i(a, "node") == x.i(b, "node")
    };
    let op = x.s(cmp, "first_operator");
    if form == Some("compare") && x.i(cmp, "operators") != Some(1) { return unknown }
    if matches!(op, Some("In" | "NotIn")) {
        let Some(rhs) = operand("right") else { return unknown };
        let (keys, _) = collect_decl_signin_targets(decl);
        let key = x.of("syn.literal").iter().find(|(_, l)| node_matches(l, test)).and_then(|(_, l)| x.s(l, "value_str"));
        let session = x.of("syn.reference").iter().any(|(rid, r)| node_matches(rhs, r)
            && cx.is_flask_session(rid, r) && x.i(r, "parts") == Some(1) && x.s(r, "key_str").is_none());
        return if session && key.is_some_and(|k| keys.contains(k)) {
            (if op == Some("In") { AdmitsAuthorized } else { DeniesUnauthorized }, CondPolarity::None)
        } else { unknown };
    }
    let Some(principal) = principal_test(cx, test, decl) else { return unknown };
    let negative = if form == Some("compare") {
        let Some(rhs) = operand("right") else { return unknown };
        let literal = x.of("syn.literal").iter().find(|(_, l)| node_matches(rhs, l)).map(|(_, l)| *l);
        let literal_type = literal.and_then(|l| x.s(l, "literal_type"));
        match (principal, literal_type, op) {
            (Identity, Some("none"), Some("Is" | "IsNot")) => op == Some("Is"),
            (AdminFlag | SignIn | Anonymous, Some("bool"), Some("Is" | "IsNot" | "Eq" | "NotEq"))
                if literal.and_then(|l| x.b(l, "value_bool")) == Some(true) => matches!(op, Some("IsNot" | "NotEq")),
            (RoleName, _, Some("Eq" | "NotEq")) => {
                let literal_admin = literal.and_then(|l| x.s(l, "value_str")) == Some("admin");
                let captured_admin = admin_binding.is_some() && x.of("syn.reference").iter().any(|(rid, r)| {
                    node_matches(rhs, r) && x.i(r, "parts") == Some(1)
                        && cx.site(rid).is_some_and(|bs| x.s(bs, "site") == admin_binding && x.i(bs, "sites") == Some(1)
                            && x.b(bs, "falls_through") == Some(false))
                });
                if !literal_admin && !captured_admin { return unknown }
                op == Some("NotEq")
            }
            // A missing value and False are distinct Python values. A scalar role's
            // truth or presence alone also says nothing about administrative rank.
            _ => return unknown,
        }
    } else if principal == RoleName {
        return unknown;
    } else {
        form == Some("not")
    };
    let pol = if negative != (principal == Anonymous) { DeniesUnauthorized } else { AdmitsAuthorized };
    match principal {
        AdminFlag | RoleName => (CondPolarity::None, pol),
        Identity | SignIn | Anonymous => (pol, CondPolarity::None),
    }
}

/// Inspect the test expression of an `If` statement with strict boolean polarity & principal-source checking.
fn classify_if_test(cx: &ECtx, if_sid: &str, if_st: &Made, decl: &DeclInfo, admin_binding: Option<&str>) -> IfTestInfo {
    let x = cx.x;
    let body = cx.child_stmts(if_sid, Some("body"));
    let Some((_, first_body)) = body.first() else { return IfTestInfo::default() };
    let (Some(path), Some(l0), Some(c0), Some(bl), Some(bc)) = (
        x.s(if_st, "path"),
        x.i(if_st, "line"),
        x.i(if_st, "col"),
        x.i(first_body, "line"),
        x.i(first_body, "col"),
    ) else {
        return IfTestInfo::default();
    };
    let in_test = |f: &Made| ECtx::in_span(x, f, path, l0, c0, bl, bc);

    let mut cmps: Vec<(&Made, (i64, i64, i64, i64))> = x
        .of("pysyn.comparison")
        .iter()
        .filter(|(_, cmp)| in_test(cmp))
        .filter_map(|(_, cmp)| {
            Some((
                *cmp,
                (x.i(cmp, "line")?, x.i(cmp, "col")?, x.i(cmp, "end_line")?, x.i(cmp, "end_col")?),
            ))
        })
        .collect();
    cmps.sort_by_key(|(_, sp)| (sp.0, sp.1, -sp.2, -sp.3));
    let widest = cmps.first().copied();

    // Detect attacker-only `request.*` tests (`if request.args.get("role") != "admin":`)
    let mut has_attacker_req = false;
    let mut has_non_req_ref = false;
    for (rid, r) in x.of("syn.reference") {
        if !in_test(r) {
            continue;
        }
        if cx.is_flask_request(rid, r) {
            has_attacker_req = true;
        } else {
            has_non_req_ref = true;
        }
    }
    for (_, c) in x.of("syn.call") {
        if !in_test(c) {
            continue;
        }
        if cx.callee_of(c).is_some_and(|(rid, r)| cx.is_flask_request(rid, r)) {
            has_attacker_req = true;
        } else {
            has_non_req_ref = true;
        }
    }

    let mut info = IfTestInfo {
        is_attacker_only: has_attacker_req && !has_non_req_ref,
        ..IfTestInfo::default()
    };

    // Detect `if False:` dead branch
    if let Some((wcmp, wsp)) = widest
        && x.s(wcmp, "test_form") == Some("literal")
        && x.of("syn.literal").iter().any(|(_, l)| {
            ECtx::in_span(x, l, path, wsp.0, wsp.1, wsp.2, wsp.3)
                && x.s(l, "literal_type") == Some("bool")
                && x.b(l, "value_bool") == Some(false)
        })
    {
        info.is_literal_false = true;
        return info;
    }

    let maximal_children = |parent_span: (i64, i64, i64, i64)| -> Vec<(&Made, (i64, i64, i64, i64))> {
        let mut inner: Vec<(&Made, (i64, i64, i64, i64))> = cmps
            .iter()
            .copied()
            .filter(|(_, sp)| *sp != parent_span && span_contains(parent_span, *sp))
            .collect();
        inner.sort_by_key(|(_, sp)| (sp.0, sp.1, -sp.2, -sp.3));
        let mut out: Vec<(&Made, (i64, i64, i64, i64))> = Vec::new();
        for item in inner {
            if !out.iter().any(|(_, osp)| span_contains(*osp, item.1)) {
                out.push(item);
            }
        }
        out
    };

    match widest.and_then(|(c, _)| x.s(c, "test_form")) {
        Some("bool_or") => {
            info.is_bool_or = true;
            if let Some((_, wsp)) = widest {
                for (ch, _) in maximal_children(wsp) {
                    let (si, rl) = classify_single_clause(cx, Some(ch), decl, admin_binding);
                    if si == CondPolarity::DeniesUnauthorized {
                        info.signin = CondPolarity::DeniesUnauthorized;
                    }
                    if rl == CondPolarity::DeniesUnauthorized {
                        info.role = CondPolarity::DeniesUnauthorized;
                    }
                }
            }
        }
        Some("bool_and") => {
            info.is_bool_and = true;
            if let Some((_, wsp)) = widest {
                for (ch, _) in maximal_children(wsp) {
                    let (si, rl) = classify_single_clause(cx, Some(ch), decl, admin_binding);
                    if si == CondPolarity::AdmitsAuthorized {
                        info.signin = CondPolarity::AdmitsAuthorized;
                    }
                    if rl == CondPolarity::AdmitsAuthorized {
                        info.role = CondPolarity::AdmitsAuthorized;
                    }
                }
            }
        }
        Some("not") => {
            if let Some((wcmp, wsp)) = widest {
                let kids = maximal_children(wsp);
                if kids.len() == 1 && x.s(kids[0].0, "test_form") == Some("bool_and") {
                    // De Morgan: `not (A and B)` == `not A or not B` -> denies whenever any positive conjunct fails
                    for (ch, _) in maximal_children(kids[0].1) {
                        let (si, rl) = classify_single_clause(cx, Some(ch), decl, admin_binding);
                        if si == CondPolarity::AdmitsAuthorized {
                            info.signin = CondPolarity::DeniesUnauthorized;
                        }
                        if rl == CondPolarity::AdmitsAuthorized {
                            info.role = CondPolarity::DeniesUnauthorized;
                        }
                    }
                } else if kids.len() == 1 && x.s(kids[0].0, "test_form") == Some("bool_or") {
                    // De Morgan: `not (A or B)` == `not A and not B` -> unsafe for early-refusal
                    info.is_bool_and = true;
                } else {
                    let (si, rl) = classify_single_clause(cx, Some(wcmp), decl, admin_binding);
                    info.signin = si;
                    info.role = rl;
                }
            }
        }
        _ => {
            let (si, rl) = classify_single_clause(cx, widest.map(|(c, _)| c), decl, admin_binding);
            info.signin = si;
            info.role = rl;
        }
    }

    info
}

/// Find the nested `FunctionDef` returned by a decorator or decorator-factory body.
fn find_returned_nested_def<'a>(cx: &ECtx<'a>, outer_def_id: &str) -> Option<(&'a str, &'a Made)> {
    let x = cx.x;
    let body = cx.def_body_stmts(outer_def_id);
    let [(_, st), (ret_id, ret)] = body.as_slice() else { return None };
    if x.s(st, "statement_class") != Some("FunctionDef") || x.s(ret, "statement_class") != Some("Return") {
        return None;
    }
    let path = x.s(st, "path")?;
    let (did, def) = cx.def_by_path_node.get(&(path, x.i(st, "node")?)).copied()?;
    let name = x.s(def, "name")?;
    // An additional decorator can replace the nested function before it is returned.
    for (_, d) in x.of("syn.decorator").iter().filter(|(_, d)| x.s(d, "definition") == Some(did)) {
        let (rid, r) = cx.decorator_ref(d)?;
        if x.b(d, "is_call") != Some(true) || cx.site(rid).and_then(|bs| x.s(bs, "target")) != Some("outside_input")
            || cx.resolved(rid, r).as_deref() != Some("functools.wraps") { return None }
    }
    if !cx.exits_in_stmt(ret_id).iter().any(|e| x.s(e, "exit_kind") == Some("return") && x.s(e, "value_form") == Some("name")) {
        return None;
    }
    let children = cx.enclosed_direct(path, x.i(ret, "node")?, "Return", "value");
    let [child] = children.as_slice() else { return None };
    let inner = x.by_id(child)?;
    let node = x.i(inner, "node")?;
    x.of("syn.reference").iter().any(|(rid, r)| {
        x.s(r, "path") == Some(path) && x.i(r, "node") == Some(node) && x.s(r, "dotted") == Some(name)
            && cx.resolve_to_input_def(rid, r).is_some_and(|(actual, _)| actual == did)
    }).then_some((did, def))
}

/// Check if a decorator function simply returns its own first parameter unchanged (`def id(fn): return fn`).
fn is_identity_decorator(cx: &ECtx, dec_def_id: &str) -> bool {
    let x = cx.x;
    let ps = cx.params_of(dec_def_id);
    let [p] = ps.as_slice() else { return false };
    let Some(pname) = x.s(p, "name") else { return false };
    let body = cx.def_body_stmts(dec_def_id);
    let [(sid, st)] = body.as_slice() else { return false };
    if x.s(st, "statement_class") != Some("Return") || !cx.calls_in_stmt(sid).is_empty() {
        return false;
    }
    if cx
        .exits_in_stmt(sid)
        .iter()
        .any(|e| x.s(e, "exit_kind") == Some("return") && x.s(e, "value_form") == Some("name") && x.s(e, "dotted") == Some(pname))
    {
        return true;
    }
    if let (Some(pth), Some(n)) = (x.s(st, "path"), x.i(st, "node")) {
        for inner_id in cx.enclosed_direct(pth, n, "Return", "value") {
            if let Some(in_node) = x.by_id(inner_id)
                && let (Some(ip), Some(inum)) = (x.s(in_node, "path"), x.i(in_node, "node"))
                && x.of("syn.reference")
                    .iter()
                    .any(|(_, r)| x.s(r, "path") == Some(ip) && x.i(r, "node") == Some(inum) && x.s(r, "dotted") == Some(pname))
            {
                return true;
            }
        }
    }
    false
}

/// Inspect a wrapper function body (`def wrapper(*args, **kwargs): ... return fn(*args, **kwargs)`)
/// inside an in-repo decorator taking `wrapped_param`, enforcing Foundation 1 Laws 1 and 2.
fn inspect_wrapper(cx: &ECtx, wrapper_id: &str, wrapped_param: &str, decl: &DeclInfo, decl_requires: Option<&str>, admin_binding: Option<&str>) -> DecEffect {
    let x = cx.x;
    let body = cx.def_body_stmts(wrapper_id);
    if body.is_empty() {
        return DecEffect { unplaced: true, ..DecEffect::default() };
    }

    // Find the earliest top-level statement that directly calls `wrapped_param(...)`
    let call_stmt_idx = body
        .iter()
        .position(|(sid, _)| stmt_calls_wrapped_param(cx, sid, Some(wrapped_param)));

    // Law 2: deny-all wrapper (`abort(403)` unconditionally before calling `wrapped_param`, or never calls `wrapped_param` and always refuses)
    if let Some(cidx) = call_stmt_idx {
        if !stmts_ever_call_wrapped(cx, &body[..cidx], wrapped_param, 4)
            && branch_always_refuses(cx, &body[..cidx], Some(wrapped_param), 4) {
            return DecEffect { denies_all: true, ..DecEffect::default() };
        }
    } else if !stmts_ever_call_wrapped(cx, &body, wrapped_param, 4) && branch_always_refuses(cx, &body, Some(wrapped_param), 4) {
        return DecEffect { denies_all: true, ..DecEffect::default() };
    }

    if let Some(cidx) = call_stmt_idx
        && stmts_ever_call_wrapped(cx, &body[..cidx], wrapped_param, 4)
    {
        return DecEffect { unplaced: true, ..DecEffect::default() };
    }

    // A wrapped parameter passed as a value can be retained or invoked by another
    // callable. The body alone can certify a direct, synchronous delegation.
    if call_stmt_idx.is_none() && !body.iter().any(|(sid, _)|
        cx.child_stmts(sid, Some("body")).iter().any(|(kid, _)| stmt_calls_wrapped_param(cx, kid, Some(wrapped_param))))
    {
        return DecEffect { unplaced: true, ..DecEffect::default() };
    }

    let mut eff = DecEffect::default();
    let mut saw_role_check_without_refusal = false;
    let mut saw_signin_check_without_refusal = false;
    let mut saw_unrecognized_refusal = false;

    for (idx, (sid, st)) in body.iter().enumerate() {
        if x.s(st, "statement_class") != Some("If") {
            continue;
        }
        let info = classify_if_test(cx, sid, st, decl, admin_binding);
        if info.is_literal_false {
            continue;
        }
        let if_body = cx.child_stmts(sid, Some("body"));
        let if_orelse = cx.child_stmts(sid, Some("orelse"));

        // Strictly before `call_stmt_idx`
        if call_stmt_idx.is_none_or(|cidx| idx < cidx) {
            if branch_always_refuses(cx, &if_body, Some(wrapped_param), 4) {
                // Pattern A: early-refusal `if <neg>: abort(403)` strictly before `wrapped_param(...)`
                let mut credited = false;
                if !info.is_bool_and {
                    if info.signin == CondPolarity::DeniesUnauthorized {
                        eff.sign_in = GuardEval::Effective;
                        credited = true;
                    }
                    if info.role == CondPolarity::DeniesUnauthorized {
                        cx.record_role_site(st);
                        eff.role = GuardEval::Effective;
                        credited = true;
                    }
                }
                if info.role == CondPolarity::AdmitsAuthorized {
                    // Inverted check: denies admin and lets non-admin reach `fn(...)`!
                    saw_role_check_without_refusal = true;
                }
                if info.signin == CondPolarity::AdmitsAuthorized {
                    saw_signin_check_without_refusal = true;
                }
                if !credited
                    && info.role == CondPolarity::None
                    && info.signin == CondPolarity::None
                    && !info.is_attacker_only
                {
                    saw_unrecognized_refusal = true;
                }
            } else {
                // Pattern B: positive-guarded call `if <pos>: return fn(...)` with refusing else/tail
                let calls_in_body = if_body.iter().any(|(bsid, _)| stmt_calls_wrapped_param(cx, bsid, Some(wrapped_param)));
                let tail_refuses = branch_always_refuses(cx, &if_orelse, Some(wrapped_param), 4)
                    || (call_stmt_idx.is_none() && branch_always_refuses(cx, &body[idx + 1..], Some(wrapped_param), 4));
                if calls_in_body && tail_refuses {
                    let mut credited = false;
                    if !info.is_bool_or {
                        if info.signin == CondPolarity::AdmitsAuthorized {
                            eff.sign_in = GuardEval::Effective;
                            credited = true;
                        }
                        if info.role == CondPolarity::AdmitsAuthorized {
                            cx.record_role_site(st);
                        eff.role = GuardEval::Effective;
                            credited = true;
                        }
                    }
                    if info.role == CondPolarity::DeniesUnauthorized {
                        saw_role_check_without_refusal = true;
                    }
                    if info.signin == CondPolarity::DeniesUnauthorized {
                        saw_signin_check_without_refusal = true;
                    }
                    if !credited
                        && info.role == CondPolarity::None
                        && info.signin == CondPolarity::None
                        && !info.is_attacker_only
                    {
                        saw_unrecognized_refusal = true;
                    }
                } else {
                    if info.role != CondPolarity::None {
                        saw_role_check_without_refusal = true;
                    }
                    if info.signin != CondPolarity::None {
                        saw_signin_check_without_refusal = true;
                    }
                }
            }
        } else {
            // Check appears AFTER calling the wrapped view -> ineffective/bypassed
            if info.role != CondPolarity::None {
                saw_role_check_without_refusal = true;
            }
            if info.signin != CondPolarity::None {
                saw_signin_check_without_refusal = true;
            }
        }
    }

    if eff.role == GuardEval::None && eff.sign_in == GuardEval::None && saw_unrecognized_refusal {
        eff.unplaced = true;
        eff.role = GuardEval::Unread;
        eff.sign_in = GuardEval::Unread;
        return eff;
    }

    if eff.role == GuardEval::None && (saw_role_check_without_refusal || decl_requires == Some("actor_role")) {
        eff.role = GuardEval::Bypassed;
    }
    if eff.sign_in == GuardEval::None
        && (saw_signin_check_without_refusal
            || matches!(decl_requires, Some("session_key_present" | "g_identity_present" | "credential_key_present")))
    {
        eff.sign_in = GuardEval::Bypassed;
    }

    eff
}

/// Bind a single literal argument of a role decorator factory to its lexical
/// parameter. A mere variable name or a different role string supplies no evidence.
fn captured_admin<'a>(cx: &ECtx<'a>, d: &Made, factory: &'a Made, factory_id: &str) -> Option<&'a str> {
    let x = cx.x;
    let (cid, _) = x.of("syn.call").iter().find(|(_, c)| x.s(c, "path") == x.s(d, "path") && x.i(c, "node") == x.i(d, "node"))?;
    let args = cx.args_of(cid);
    let [a] = args.as_slice() else { return None };
    if x.s(a, "keyword").is_some() || cx.str_arg(a)? != "admin" { return None }
    let params = cx.params_of(factory_id);
    let [p] = params.as_slice() else { return None };
    let scope = x.s(factory, "opens")?;
    let name = x.s(p, "name")?;
    let mut bindings = x.of("syn.binding").iter().filter(|(_, b)| x.s(b, "scope") == Some(scope) && x.s(b, "name") == Some(name));
    let (bid, b) = bindings.next()?;
    if bindings.next().is_some() || x.s(b, "construct") != Some("parameter") { return None }
    Some(bid.as_str())
}

/// Evaluate one non-route decorator on a view.
fn eval_decorator(cx: &ECtx, d: &Made, decl: &DeclInfo) -> DecEffect {
    let x = cx.x;
    let is_call = x.b(d, "is_call") == Some(true);
    let dotted = x.s(d, "dotted").unwrap_or("");
    let Some((rid, r)) = cx.decorator_ref(d) else {
        return DecEffect { unplaced: true, ..DecEffect::default() };
    };
    let resolved = cx.resolved(rid, r);
    let target = cx.site(rid).and_then(|bs| x.s(bs, "target"));

    // Match declared guard metadata if any
    let decl_guard = decl.guards.iter().find(|g| {
        g.decorator == dotted
            || resolved.as_deref().is_some_and(|res| g.definition.as_deref() == Some(res))
    });

    // 1. Footed library guard: `flask_login.login_required` (bare decorator)
    if !is_call
        && target == Some("outside_input")
        && resolved
            .as_deref()
            .is_some_and(|n| matches!(n, "flask_login.login_required" | "flask_login.utils.login_required"))
    {
        if decl.libraries.contains("flask_login") && cx.flask_login_ready && !cx.flask_login_unsafe {
            return DecEffect {
                sign_in: GuardEval::Effective,
                role: GuardEval::None,
                unplaced: false,
                denies_all: false,
            };
        }
        return DecEffect {
            sign_in: GuardEval::Unread,
            role: GuardEval::None,
            unplaced: true,
            denies_all: false,
        };
    }

    // 2. In-repo decorator (`@admin_required`) or decorator factory (`@roles_required("admin")`)
    if let Some((def_id, factory)) = cx.resolve_to_input_def(rid, r) {
        let decl_req = decl_guard.map(|g| g.requires.as_str());
        if !is_call {
            if is_identity_decorator(cx, def_id) {
                return if decl_req == Some("actor_role") {
                    DecEffect {
                        sign_in: GuardEval::None,
                        role: GuardEval::Bypassed,
                        unplaced: false,
                        denies_all: false,
                    }
                } else {
                    DecEffect::default()
                };
            }
            let ps = cx.params_of(def_id);
            let Some(wrapped_param) = ps.first().and_then(|p| x.s(p, "name")) else {
                return DecEffect { unplaced: true, ..DecEffect::default() };
            };
            let Some((w_id, _)) = find_returned_nested_def(cx, def_id) else {
                return DecEffect { unplaced: true, ..DecEffect::default() };
            };
            return inspect_wrapper(cx, w_id, wrapped_param, decl, decl_req, None);
        } else {
            // Parameterized decorator factory: F(...) -> decorator(fn) -> wrapper(*args, **kwargs)
            let Some((inner_dec_id, _)) = find_returned_nested_def(cx, def_id) else {
                return DecEffect { unplaced: true, ..DecEffect::default() };
            };
            if is_identity_decorator(cx, inner_dec_id) {
                return if decl_req == Some("actor_role") {
                    DecEffect {
                        sign_in: GuardEval::None,
                        role: GuardEval::Bypassed,
                        unplaced: false,
                        denies_all: false,
                    }
                } else {
                    DecEffect::default()
                };
            }
            let ps = cx.params_of(inner_dec_id);
            let Some(wrapped_param) = ps.first().and_then(|p| x.s(p, "name")) else {
                return DecEffect { unplaced: true, ..DecEffect::default() };
            };
            let Some((w_id, _)) = find_returned_nested_def(cx, inner_dec_id) else {
                return DecEffect { unplaced: true, ..DecEffect::default() };
            };
            return inspect_wrapper(cx, w_id, wrapped_param, decl, decl_req, captured_admin(cx, d, factory, def_id));
        }
    }

    // 3. Any other decorator (unfooted third-party like `flask_security.roles_required`, `@mystery_guard`, unresolved)
    // Could enforce both sign-in and role -> mark `Unread` on both so we never emit false `disproven` or silent `holds`.
    DecEffect {
        sign_in: GuardEval::Unread,
        role: GuardEval::Unread,
        unplaced: true,
        denies_all: false,
    }
}

/// Inspect in-body pre-write sign-in and role checks dominating EVERY live line in `write_lines`.
/// Returns `(all_writes_signin_ok, all_writes_role_ok, any_unrecognized_refusal_before_write, any_inverted_role)`.
fn eval_inbody_guards(cx: &ECtx, def_id: &str, write_lines: &[i64], decl: &DeclInfo) -> (bool, bool, bool, bool) {
    if write_lines.is_empty() {
        return (false, false, false, false);
    }
    let x = cx.x;
    let body = cx.def_body_stmts(def_id);
    let mut all_signin_ok = true;
    let mut all_role_ok = true;
    let mut any_unread = false;
    let mut any_inverted_role = false;

    for &write_line in write_lines {
        let mut wl_signin = false;
        let mut wl_role = false;

        for (sid, st) in &body {
            if x.s(st, "statement_class") != Some("If") {
                continue;
            }
            let (Some(sl), Some(sel)) = (x.i(st, "line"), x.i(st, "end_line")) else { continue };
            let info = classify_if_test(cx, sid, st, decl, None);
            if info.is_literal_false {
                continue;
            }

            // Case 1: top-level early-exit rejecting `If` strictly BEFORE `write_line`
            if sel < write_line {
                let if_body = cx.child_stmts(sid, Some("body"));
                if branch_always_refuses(cx, &if_body, None, 4) {
                    if !info.is_bool_and {
                        if info.signin == CondPolarity::DeniesUnauthorized {
                            wl_signin = true;
                        }
                        if info.role == CondPolarity::DeniesUnauthorized {
                            cx.record_role_site(st);
                        wl_role = true;
                        }
                    }
                    if info.role == CondPolarity::AdmitsAuthorized {
                        any_inverted_role = true;
                    }
                    if info.signin == CondPolarity::None
                        && info.role == CondPolarity::None
                        && !info.is_attacker_only
                    {
                        any_unread = true;
                    }
                }
            }
            // Case 2: top-level positive enclosing `If` wrapping `write_line` strictly inside its `body`
            else if sl < write_line && write_line <= sel {
                let if_body = cx.child_stmts(sid, Some("body"));
                let write_in_body = if_body
                    .iter()
                    .any(|(_, bst)| x.i(bst, "line").is_some_and(|l| l <= write_line) && x.i(bst, "end_line").is_some_and(|el| write_line <= el));
                if write_in_body && !info.is_attacker_only && info.signin == CondPolarity::None && info.role == CondPolarity::None {
                    any_unread = true;
                }
                if write_in_body && !info.is_bool_or {
                    if info.signin == CondPolarity::AdmitsAuthorized {
                        wl_signin = true;
                    }
                    if info.role == CondPolarity::AdmitsAuthorized {
                        cx.record_role_site(st);
                        wl_role = true;
                    }
                }
            }
        }

        if !wl_signin {
            all_signin_ok = false;
        }
        if !wl_role {
            all_role_ok = false;
        }
    }

    (all_signin_ok, all_role_ok, any_unread, any_inverted_role)
}

#[allow(clippy::too_many_arguments)]
fn elevation_route_draft(
    at: &str,
    method: &str,
    route_key: &str,
    view_form: &str,
    elevation_kind: &str,
    write_line: Option<i64>,
    signed_in: &str,
    role_guard: &str,
    unplaced_decorator: &str,
    helper_unread: &str,
) -> Draft {
    Draft {
        kind: ELEVATION_ROUTE,
        values: vec![
            ("at", Value::Str(at.to_string())),
            ("method", Value::Str(method.to_string())),
            ("route_key", Value::Str(route_key.to_string())),
            ("view_form", s(view_form)),
            ("elevation_kind", s(elevation_kind)),
            ("write_line", write_line.map_or(Value::Null, |l| Value::Int(l.to_string()))),
            ("signed_in", s(signed_in)),
            ("role_guard", s(role_guard)),
            ("unplaced_decorator", s(unplaced_decorator)),
            ("helper_unread", s(helper_unread)),
        ],
    }
}

#[allow(clippy::too_many_arguments)]
fn elevation_app_draft(
    listing: &str,
    model_state: &str,
    violation: &str,
    guard_unread: &str,
    footing_reach: &str,
    footing_key: &str,
    footing_exception: &str,
) -> Draft {
    Draft {
        kind: ELEVATION_APP,
        values: vec![
            ("doc", s("app")),
            ("listing", s(listing)),
            ("model_state", s(model_state)),
            ("violation", s(violation)),
            ("guard_unread", s(guard_unread)),
            ("footing_reach", s(footing_reach)),
            ("footing_key", s(footing_key)),
            ("footing_exception", s(footing_exception)),
        ],
    }
}

fn combine_surface(session_flag: bool, orm_flag: bool) -> &'static str {
    match (session_flag, orm_flag) {
        (true, true) => "both",
        (true, false) => "session",
        (false, true) => "orm",
        (false, false) => "none",
    }
}

pub(super) fn make(given: &Handed) -> Returned {
    super::with_factory_condition(given, read(given), "flask.elevation_assumption")
}

fn read(given: &Handed) -> Returned {
    let p = input(given.input)?;
    let kinds = given.kinds;
    let scope = crate::pysyn::runtime_scope::RuntimeScope::from_handed(given);
    let x = Facts::runtime(given, &scope)?;
    for (k, ops) in READS {
        x.knows(k, ops)?;
    }
    // Hold emitted kind forms before computing facts.
    finish(
        kinds,
        vec![
            elevation_route_draft("GET /", "GET", "GET /", "repository", "none", None, "unguarded", "missing", "none", "none"),
            elevation_app_draft("closed", "no_case", "none", "none", "closes", "absent", "none"),
        ],
    )?;

    let decl_raw = declaration(p)?;
    let decl = parse_decl(&decl_raw, made_libraries(p));
    let registration = super::route::elevation_listing(given)?;
    let application = registration.application.as_ref().map(|(binding, name)| (binding.as_str(), name.as_str()));
    let role_receivers = RoleReceivers::new(given, &x, application, registration.flask_login_ready && !has_flask_login_unsafe(&x))?;
    let cx = ECtx::new(&x, registration.flask_login_ready, role_receivers);
    let x = cx.x;

    // 1. Determine route listing completeness and footing from `flask.machinery`, `flask.route_reach`, and gaps.
    let machinery_fact = x.of("flask.machinery").first().map(|(_, m)| *m);
    let any_unread_file = x.of("syn.file_outcome").iter().any(|(_, f)| file_word(x.s(f, "outcome")).is_some());
    let py_paths: Vec<&str> = x
        .of("syn.file_outcome")
        .iter()
        .filter_map(|(_, f)| x.s(f, "path"))
        .filter(|pth| pth.ends_with(".py"))
        .collect();
    let named_paths: BTreeSet<&str> = x.of("pysyn.module_name").iter().filter_map(|(_, m)| x.s(m, "path")).collect();
    let any_file_no_module = py_paths.iter().any(|pth| !named_paths.contains(pth));

    let listing_gap_present = x.of("syn.gap").iter().any(|(_, g)| {
        let wk = x.s(g, "withholds_kind").unwrap_or("");
        let cons = x.s(g, "construct").unwrap_or("");
        let ext = x.s(g, "extent").unwrap_or("");
        if wk == "flask.route" {
            if cons == "flask.registration_unread"
                && registration.application.is_some()
                && !registration.has_unread_reg
            {
                false
            } else {
                LISTING_GAP_CONSTRUCTS.contains(&cons)
                    || (cons == "flask.syntax_gap" && matches!(ext, "module" | "input"))
            }
        } else {
            false
        }
    });

    let mut listing_closed = !any_unread_file
        && !any_file_no_module
        && !listing_gap_present
        && machinery_fact.is_some_and(|m| {
            x.s(m, "census") == Some("read")
                && x.s(m, "listing") == Some("closed")
                && x.s(m, "files_not_read").unwrap_or("").is_empty()
        });

    let footing_key = machinery_fact
        .and_then(|m| x.s(m, "machinery"))
        .unwrap_or(decl.machinery);

    let route_reaches = x.of("flask.route_reach");
    let footing_reach = if route_reaches.iter().any(|(_, rr)| x.s(rr, "footing_reach") == Some("not") || x.s(rr, "reach_closes") == Some("no")) {
        "not"
    } else {
        "closes"
    };
    let machinery_exceptions = machinery_fact.and_then(|m| x.i(m, "exceptions")).unwrap_or(0);
    let dormant_reach_excs = only_unreferenced_dormant_route_sinks(x, machinery_exceptions);
    let any_non_dormant_reach_exc = route_reaches.iter().any(|(_, rr)| {
        x.s(rr, "footing_exception").is_some_and(|fe| {
            fe != "none" && !dormant_reach_excs.as_ref().is_some_and(|ds| ds.contains(fe))
        })
    });
    let footing_exception = if any_non_dormant_reach_exc
        || (machinery_exceptions > 0 && dormant_reach_excs.is_none())
    {
        "some"
    } else {
        "none"
    };

    // 2. Map every served Flask route to its view definition and evaluate elevation writes + guards.
    listing_closed &= registration.application.is_some();
    let elev_keys_ref = match &decl.elev_keys {
        ElevKeys::Keys(k) => Some(k),
        ElevKeys::Empty | ElevKeys::Malformed => None,
    };

    let mut drafts: Vec<Draft> = Vec::new();
    let mut static_session_writer_count: usize = 0;
    let mut session_violation = false;
    let mut orm_violation = false;
    let mut session_unread = false;
    let mut orm_unread = false;
    // Earlier pinned vocabularies cannot describe an unresolved receiver or a wrapper premise.
    let receiver_vocabulary = kinds.files.iter().flat_map(|file| &file.kinds)
        .find(|kind| kind.id == ELEVATION_ROUTE)
        .and_then(|kind| kind.operands.iter().find(|op| op.name == "elevation_kind"))
        .and_then(|op| op.words.as_ref())
        .is_some_and(|words| words.iter().any(|word| word == "possible_orm_write"));
    let mut source_sites = BTreeSet::new();
    let mut wrapper_sites = BTreeSet::new();
    let mut ext_binding_keys: BTreeMap<&str, (String, i64)> = BTreeMap::new();
    if !registration.external_imports.is_empty() {
        for (bid, b) in x.of("syn.binding") {
            if x.s(b, "construct") == Some("import_from")
                && let (Some(bp), Some(bn)) = (x.s(b, "path"), x.i(b, "node"))
            {
                let key = (bp.to_owned(), bn);
                if registration.external_imports.contains(&key) {
                    ext_binding_keys.insert(bid.as_str(), key);
                }
            }
        }
    }
    let mut accounted_externals: BTreeSet<(String, i64)> = BTreeSet::new();

    for (_, rt) in x.of("flask.route") {
        let (Some(at), Some(method), Some(route_key), Some(view_form)) =
            (x.s(rt, "at"), x.s(rt, "method"), x.s(rt, "route_key"), x.s(rt, "view_form"))
        else {
            continue;
        };
        if view_form != "repository" {
            drafts.push(elevation_route_draft(
                at,
                method,
                route_key,
                view_form,
                "none",
                None,
                "unguarded",
                "missing",
                "none",
                "none",
            ));
            continue;
        }
        let Some(view) = registration.views.get(at) else {
            // A repository route emitted by `flask.route` could not be tied to its definition: never skip silently.
            listing_closed = false;
            continue;
        };

        if registration.hooks_unread || registration.unread_hook_routes.contains(at)
            || registration.hooks.get(at).is_none_or(|hooks| !hooks.is_empty())
        {
            listing_closed = false;
            continue;
        }
        let def_id = &view.definition;
        cx.role_sites.borrow_mut().clear();
        let Some(def) = x.by_id(def_id) else { return Err(crate::trunk::step::Stop) };
        let mut visited = BTreeSet::new();
        let scan = scan_def_writes(&cx, def_id, def, elev_keys_ref, 8, &mut visited, &decl);

        // Evaluate all non-route decorators on `def_id`
        let mut decs: Vec<&Made> = x
            .of("syn.decorator")
            .iter()
            .filter(|(_, d)| x.s(d, "definition") == Some(def_id.as_str()))
            .map(|(_, d)| *d)
            .collect();
        decs.sort_by_key(|d| x.i(d, "index").unwrap_or(0));

        let mut dec_signin_effective = false;
        let mut dec_signin_unread = false;
        let mut dec_role_effective = false;
        let mut dec_role_bypassed = false;
        let mut dec_role_unread = false;
        let mut unplaced_below = false;
        let mut wrapper_candidates = BTreeSet::new();
        let mut wrapper_external_keys: BTreeSet<(String, i64)> = BTreeSet::new();
        let mut wrapper_supported = true;
        let mut denies_all_below = false;

        for d in decs {
            let idx = x.i(d, "index").unwrap_or(0);
            if view.registration_indices.contains(&idx) {
                continue;
            }
            let outer_sources = if idx < view.registration {
                Some(cx.role_sites.take())
            } else {
                None
            };
            let eff = eval_decorator(&cx, d, &decl);
            if let Some(saved) = outer_sources {
                cx.role_sites.replace(saved);
            }
            if idx < view.registration {
                // ABOVE `@app.route(...)` -> bypassed on Flask dispatch, or unread outer decorator!
                if eff.unplaced {
                    listing_closed = false;
                }
                if eff.role == GuardEval::Effective || eff.role == GuardEval::Bypassed {
                    dec_role_bypassed = true;
                }
            } else {
                // BELOW `@app.route(...)` -> wraps the registered view
                if eff.denies_all {
                    denies_all_below = !unplaced_below;
                    wrapper_supported = false;
                    break;
                }
                if eff.unplaced {
                    unplaced_below = true;
                    if let Some((rid, _)) = cx.decorator_ref(d)
                        && let Some(site) = cx.site(rid)
                        && let Some(bid) = x.s(site, "site")
                        && let Some(key) = ext_binding_keys.get(bid)
                    {
                        wrapper_external_keys.insert(key.clone());
                    }
                    let external = cx.decorator_ref(d).and_then(|(rid, _)| cx.site(rid)).is_some_and(|site|
                        site.status == Status::Known && x.s(site, "target") == Some("outside_input")
                            && x.i(site, "sites") == Some(1) && x.b(site, "falls_through") == Some(false));
                    if external && d.status == Status::Known && x.b(d, "is_call") == Some(false)
                        && let (Some(path), Some(line)) = (x.s(d, "path"), x.i(d, "line"))
                    {
                        wrapper_candidates.insert((path.to_owned(), line));
                        continue;
                    }
                    wrapper_supported = false;
                    break;
                }
                match eff.sign_in {
                    GuardEval::Effective => dec_signin_effective = true,
                    GuardEval::Unread => dec_signin_unread = true,
                    GuardEval::Bypassed | GuardEval::None => {}
                }
                match eff.role {
                    GuardEval::Effective => dec_role_effective = true,
                    GuardEval::Bypassed => dec_role_bypassed = true,
                    GuardEval::Unread => dec_role_unread = true,
                    GuardEval::None => {}
                }
            }
        }

        // Law 1 & Law 2: if a below-route wrapper unconditionally denies before calling the view,
        // no elevation write in the view is reachable (never `disproven` and never counts as a live writer).
        if denies_all_below {
            drafts.push(elevation_route_draft(
                at,
                method,
                route_key,
                view_form,
                "none",
                None,
                "unguarded",
                "missing",
                "none",
                "none",
            ));
            continue;
        }

        let has_unguarded_session = !scan.session_write_lines.is_empty();
        let has_helper_guarded_session = scan.helper_guarded_session_line.is_some();
        let has_static_session = has_unguarded_session || has_helper_guarded_session;
        let has_dyn_session = !scan.dynamic_session_write_lines.is_empty();
        let has_session = has_static_session || has_dyn_session;

        let has_unguarded_orm = !scan.orm_write_lines.is_empty();
        let has_helper_guarded_orm = scan.helper_guarded_orm_line.is_some();
        let has_orm = has_unguarded_orm || has_helper_guarded_orm;
        let possible_orm = scan.possible_orm_lines.iter().copied().min();
        orm_unread |= possible_orm.is_some();
        if (unplaced_below || scan.helper_unread) && !has_session && !has_orm && possible_orm.is_none() {
            listing_closed = false;
        }

        if has_static_session {
            static_session_writer_count += 1;
        }

        let elevation_kind = match (has_session, has_orm) {
            (true, true) => "both",
            (true, false) => "session_write",
            (false, true) => "orm_write",
            (false, false) if possible_orm.is_some() && receiver_vocabulary => "possible_orm_write",
            (false, false) => "none",
        };
        let write_line = match (scan.earliest_session().or_else(|| scan.earliest_dynamic_session()), scan.earliest_orm()) {
            (Some(a), Some(b)) => Some(a.min(b)),
            (Some(a), None) => Some(a),
            (None, Some(b)) => Some(b),
            (None, None) => possible_orm,
        };

        // Evaluate in-body pre-write guards dominating EVERY live write line per surface
        let (s_inbody_si, s_inbody_rl, s_inbody_unread, s_inbody_inv) = if has_unguarded_session {
            eval_inbody_guards(&cx, def_id, &scan.session_write_lines, &decl)
        } else if has_helper_guarded_session {
            (true, true, false, false)
        } else {
            (false, false, false, false)
        };
        let (_, o_inbody_rl, o_inbody_unread, o_inbody_inv) = if has_unguarded_orm {
            eval_inbody_guards(&cx, def_id, &scan.orm_write_lines, &decl)
        } else if has_helper_guarded_orm {
            (true, true, false, false)
        } else {
            (false, false, false, false)
        };

        // An external wrapper may be named only when protection for every live write is
        // established independently. A local unread wrapper or an unguarded body stays unread.
        let conditional_wrapper = receiver_vocabulary && unplaced_below && wrapper_supported && !wrapper_candidates.is_empty()
            && (has_static_session || has_orm) && !has_dyn_session && possible_orm.is_none() && !scan.helper_unread
            && (!has_session || ((dec_signin_effective || s_inbody_si) && (dec_role_effective || s_inbody_rl)))
            && (!has_orm || dec_role_effective || o_inbody_rl);
        if conditional_wrapper { wrapper_sites.extend(wrapper_candidates); }
        let opaque = unplaced_below && !conditional_wrapper;
        if conditional_wrapper || opaque {
            accounted_externals.extend(wrapper_external_keys);
        }
        if possible_orm.is_some() && !ext_binding_keys.is_empty() {
            let visited_scopes: BTreeSet<&str> = scan
                .visited_defs
                .iter()
                .filter_map(|vid| x.by_id(vid))
                .filter_map(|vd| x.s(vd, "opens"))
                .collect();
            for (rid, rr) in x.of("syn.reference") {
                if x.s(rr, "scope").is_some_and(|sc| visited_scopes.contains(sc))
                    && let Some(site) = cx.site(rid)
                    && let Some(bid) = x.s(site, "site")
                    && let Some(key) = ext_binding_keys.get(bid)
                {
                    accounted_externals.insert(key.clone());
                }
            }
        }

        // Law 2 lattice priority:
        //   signed_in:  guarded  > unread > unguarded
        //   role_guard: effective > unread > bypassed > missing
        let mut sess_signed_in = if opaque {
            "unread"
        } else if dec_signin_effective || s_inbody_si {
            "guarded"
        } else if dec_signin_unread || opaque || s_inbody_unread {
            "unread"
        } else {
            "unguarded"
        };
        let mut sess_role_guard = if opaque {
            "unread"
        } else if dec_role_effective || s_inbody_rl {
            "effective"
        } else if dec_role_unread || opaque || s_inbody_unread {
            "unread"
        } else if dec_role_bypassed || s_inbody_inv {
            "bypassed"
        } else {
            "missing"
        };
        let orm_role_guard = if opaque {
            "unread"
        } else if dec_role_effective || o_inbody_rl {
            "effective"
        } else if dec_role_unread || opaque || o_inbody_unread {
            "unread"
        } else if dec_role_bypassed || o_inbody_inv {
            "bypassed"
        } else {
            "missing"
        };

        // Dynamic-only session write (`session[key_name] = ...` with NO static elevation key write):
        // We cannot prove the dynamic key is an elevation key (never false `disproven`) nor that it isn't
        // (never silent `holds`) -> keep `guard_unread`, never `violation`.
        if has_dyn_session && !has_static_session {
            if sess_signed_in == "unguarded" {
                sess_signed_in = "unread";
            }
            if sess_role_guard == "missing" || sess_role_guard == "bypassed" {
                sess_role_guard = "unread";
            }
        }

        let signed_in = if has_session {
            sess_signed_in
        } else if dec_signin_effective {
            "guarded"
        } else if dec_signin_unread || opaque {
            "unread"
        } else {
            "unguarded"
        };

        let role_guard = match (has_session, has_orm) {
            (true, false) => sess_role_guard,
            (false, true) => orm_role_guard,
            (true, true) => {
                // Both surfaces present: any definite failure dominates, then unread, then effective
                if matches!(sess_role_guard, "missing" | "bypassed") {
                    sess_role_guard
                } else if matches!(orm_role_guard, "missing" | "bypassed") {
                    orm_role_guard
                } else if sess_role_guard == "unread" || orm_role_guard == "unread" {
                    "unread"
                } else {
                    "effective"
                }
            }
            (false, false) => {
                if dec_role_effective {
                    "effective"
                } else if dec_role_unread || opaque {
                    "unread"
                } else if dec_role_bypassed {
                    "bypassed"
                } else {
                    "missing"
                }
            }
        };

        let unplaced_needed = opaque
            && ((has_session && (sess_signed_in != "guarded" || sess_role_guard != "effective"))
                || (has_orm && orm_role_guard != "effective"));
        let unplaced_word = if unplaced_needed || conditional_wrapper { "some" } else { "none" };
        let helper_word = if scan.helper_unread || possible_orm.is_some() { "some" } else { "none" };

        if (has_session || has_orm) && role_guard == "effective" {
            source_sites.extend(cx.role_sites.take());
        }
        // Aggregate app-level violation / guard_unread counters matching `auth5_route`
        if has_session {
            if sess_signed_in == "unguarded" || matches!(sess_role_guard, "missing" | "bypassed") {
                session_violation = true;
            } else if sess_signed_in == "unread" || sess_role_guard == "unread" || scan.helper_unread {
                session_unread = true;
            }
        }
        if has_orm {
            if matches!(orm_role_guard, "missing" | "bypassed") && !unplaced_needed {
                orm_violation = true;
            } else if unplaced_needed || orm_role_guard == "unread" || scan.helper_unread {
                orm_unread = true;
            }
        }

        drafts.push(elevation_route_draft(
            at,
            method,
            route_key,
            view_form,
            elevation_kind,
            write_line,
            if conditional_wrapper { "unread" } else { signed_in },
            if conditional_wrapper { "unread" } else { role_guard },
            unplaced_word,
            helper_word,
        ));
    }

    if registration.external_imports.iter().any(|k| !accounted_externals.contains(k)) {
        listing_closed = false;
    }
    let listing_word = if listing_closed { "closed" } else { "unread" };
    let model_state = match (&decl.elev_keys, &decl.elev_writers) {
        (ElevKeys::Malformed, _) | (_, ElevWriters::Malformed) => "malformed",
        (ElevKeys::Empty, _) => {
            if decl.claimed {
                "claimed_no_keys"
            } else {
                "no_case"
            }
        }
        (ElevKeys::Keys(_), _) => {
            if static_session_writer_count > 0 {
                "ready"
            } else {
                "no_writers"
            }
        }
    };
    let violation = combine_surface(session_violation, orm_violation);
    let otherwise_positive = listing_closed && model_state == "ready" && violation == "none"
        && !session_unread && !orm_unread && footing_exception == "none" && footing_key != "other";
    if otherwise_positive {
        let supports_sites = kinds.files.iter().flat_map(|file| &file.kinds)
            .any(|kind| kind.id == "flask.elevation_assumption");
        if !supports_sites || source_sites.is_empty() {
            session_unread = true;
        } else {
            let on = crate::trunk::step::fact_id(kinds, ELEVATION_APP, &[s("app")])?;
            for (shape, (path, line)) in source_sites.into_iter().map(|site| ("flask.elevation_role_source", site))
                .chain(wrapper_sites.into_iter().map(|site| ("flask.elevation_wrapper", site)))
            {
                drafts.push(Draft {
                    kind: "flask.elevation_assumption",
                    values: vec![
                        ("shape", s(shape)),
                        ("path", Value::Str(path)),
                        ("line", Value::Int(line.to_string())),
                        ("on_kind", s(ELEVATION_APP)),
                        ("on", s(&on)),
                    ],
                });
            }
        }
    }
    let guard_unread = combine_surface(session_unread, orm_unread);

    drafts.push(elevation_app_draft(
        listing_word,
        model_state,
        violation,
        guard_unread,
        footing_reach,
        footing_key,
        footing_exception,
    ));

    finish(kinds, drafts)
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn parse_decl_handles_keys_writers_and_normalization() {
        let raw = br#"{
            "session_identity_key": "_user_id",
            "session_elevation_keys": ["elevated"],
            "elevation_writers": ["app.admin_sudo"],
            "libraries": [{"name": "flask-login", "version": "0.6.3"}],
            "guards": [{"decorator": "admin_required", "definition": "app.admin_required", "requires": "actor_role", "role": "admin"}],
            "machinery": "as_sent"
        }"#;
        let Value::Obj(m) = json::parse_unique(raw).unwrap() else { panic!("obj") };
        let info = parse_decl(&m, BTreeSet::new());
        assert_eq!(info.identity_key.as_deref(), Some("_user_id"));
        assert!(matches!(info.elev_keys, ElevKeys::Keys(ref s) if s.contains("elevated")));
        assert!(info.claimed);
        assert!(info.libraries.contains("flask_login"));
        assert_eq!(info.machinery, "as_sent");
        assert_eq!(info.guards.len(), 1);
    }

    #[test]
    fn parse_decl_marks_malformed_elevation_keys() {
        let raw = br#"{"session_elevation_keys": [42]}"#;
        let Value::Obj(m) = json::parse_unique(raw).unwrap() else { panic!("obj") };
        let info = parse_decl(&m, BTreeSet::new());
        assert_eq!(info.elev_keys, ElevKeys::Malformed);
    }

    #[test]
    fn combine_surface_covers_all_four_words() {
        assert_eq!(combine_surface(false, false), "none");
        assert_eq!(combine_surface(true, false), "session");
        assert_eq!(combine_surface(false, true), "orm");
        assert_eq!(combine_surface(true, true), "both");
    }

    #[test]
    fn dead_line_filter_respects_dead_after_and_false_spans() {
        assert!(is_dead_line(20, Some(15), &[]));
        assert!(!is_dead_line(15, Some(15), &[]));
        assert!(is_dead_line(10, None, &[(8, 12)]));
        assert!(!is_dead_line(13, None, &[(8, 12)]));
    }

    #[test]
    fn span_contains_handles_nested_and_disjoint_ranges() {
        assert!(span_contains((1, 0, 1, 40), (1, 4, 1, 20)));
        assert!(!span_contains((1, 4, 1, 20), (1, 0, 1, 40)));
        assert!(!span_contains((1, 0, 1, 10), (1, 15, 1, 25)));
    }
}
