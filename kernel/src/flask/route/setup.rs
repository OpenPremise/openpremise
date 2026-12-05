//! Extension set-up reading (`extension-setups-table.json`): models what a pinned release of a listed extension does
//! when handed the Flask application object, once, shared across module-top, factory and blueprint places.
//!
//! The table is read from the pinned folder alone (`EXTENSION_SETUPS`). Absent table means no model: no set-up is
//! matched and no application reference is credited through it. No fallback constant stands in for the table.
//!
//! For Flask-Login 0.6.3 under Flask 3.1.2, the model credits exactly ONE set-up reaching the declared application:
//! - `<manager>.init_app(app[, add_context_processor])` on a module-scope LoginManager bound once (in its own module
//!   or imported from another module of the input), as an expression statement at the admitted place; or
//! - `<manager> = LoginManager(app[, add_context_processor])` at module top in the application's module, bound once.
//!
//! Admitted places:
//! - module top level in the application's own module, outside all control flow (for a module-level application); or
//! - factory body top level, outside all control flow (for a factory-built application).
//!
//! `setup_app` is refused by name per the table's `refused_forms`. Any release other than a release listed in the
//! table's `releases` (or an unpinned package with no `pysyn.pinned_package` fact) is refused. More than one set-up
//! admitted call reaching the application is refused. A second site of unknown reach stays unread. Any non-boolean-literal `add_context_processor`, extra argument, starred argument,
//! unbound `LoginManager.init_app(...)`, or `LoginManager` subclass is refused.

use std::collections::{BTreeMap, BTreeSet};

use crate::trunk::step::PyInput;

use super::*;

/// The pinned table of extension set-ups.
pub(super) const EXTENSION_SETUPS: &str = "extension-setups-table.json";

/// One parsed row of `extension-setups-table.json`.
#[derive(Clone, Debug, PartialEq, Eq)]
pub(super) struct SetupRow {
    pub(super) package: String,
    pub(super) import_package: String,
    pub(super) classes: Vec<String>,
    pub(super) admitted_methods: Vec<String>,
    pub(super) admitted_constructor: bool,
    pub(super) refused_methods: Vec<String>,
    pub(super) releases: BTreeSet<String>,
}

/// The reason a set-up was refused, corresponding to the profile's refusal families.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub(super) enum SetupRefusalKind {
    /// Table not handed or malformed.
    TableAbsent,
    /// Release not pinned or not listed in the table's footed releases.
    ReleaseUnlisted,
    /// More than one set-up call reaches the application.
    SetupTwice,
    /// Unread set-up form: `setup_app` refused by name, wrong place (control flow/view/hook/helper),
    /// non-literal `add_context_processor`, unbound class method call, extra/starred args, or subclass.
    SetupUnread,
}

/// One structured refusal with its source place and plain explanation.
#[derive(Clone, Debug, PartialEq, Eq)]
pub(super) struct SetupIssue {
    pub(super) kind: SetupRefusalKind,
    pub(super) path: String,
    pub(super) line: i64,
    pub(super) col: i64,
    pub(super) detail: String,
}

/// The single matched, release-pinned extension set-up for an application.
#[derive(Clone, Debug, PartialEq, Eq)]
pub(super) struct MatchedSetup {
    pub(super) package: String,
    pub(super) release: String,
    /// Binding id of the one module-scope LoginManager attached to the application.
    pub(super) manager_bid: String,
    /// Qualified name `<module>.<name>` of that manager (for cross-file join).
    pub(super) manager_qualified: String,
    /// Call id of the matched set-up (`init_app` or `LoginManager(app, ...)`).
    pub(super) call_id: String,
    /// Effective boolean value of `add_context_processor` (default true).
    pub(super) add_context_processor: bool,
}

/// Full result of analyzing extension set-ups on the declared application.
#[derive(Clone, Debug, Default)]
pub(super) struct SetupReport {
    pub(super) table_loaded: bool,
    pub(super) matched: Option<MatchedSetup>,
    /// Application and callee reference ids admitted by the one matched set-up (empty unless `matched.is_some()`).
    pub(super) read_refs: BTreeSet<String>,
    /// Call id of a matched set-up inside a factory body (spared from `factory_targets` unread list).
    pub(super) factory_setup_call: Option<String>,
    /// First refusal encountered while reading extension set-ups, if any.
    pub(super) issue: Option<SetupIssue>,
}

/// Parse `extension-setups-table.json` from the pinned folder. Returns `None` if absent or malformed.
pub(super) fn load_rows(p: &PyInput) -> Option<Vec<SetupRow>> {
    let m = table(p, EXTENSION_SETUPS)?;
    parse_table_members(&m)
}

/// Parse the members of an `extension-setups-table.json` JSON object (pure helper, unit-tested).
fn parse_table_members(m: &[(String, Value)]) -> Option<Vec<SetupRow>> {
    match json::get(m, "schema") {
        Some(Value::Str(s)) if s == "assure-core.flask.extension-setups-table/v1" => {}
        _ => return None,
    }
    let Value::Arr(rows) = json::get(m, "rows")? else {
        return None;
    };
    let mut out = Vec::new();
    for r in rows {
        let Value::Obj(rm) = r else { return None };
        let package = match json::get(rm, "package") {
            Some(Value::Str(s)) if !s.is_empty() => s.clone(),
            _ => return None,
        };
        let import_package = match json::get(rm, "import_package") {
            Some(Value::Str(s)) if !s.is_empty() => s.clone(),
            _ => return None,
        };
        let Value::Arr(cls_arr) = json::get(rm, "classes")? else {
            return None;
        };
        let mut classes = Vec::new();
        for c in cls_arr {
            let Value::Str(s) = c else { return None };
            classes.push(s.clone());
        }
        let Value::Arr(ad_arr) = json::get(rm, "admitted_forms")? else {
            return None;
        };
        let mut admitted_methods = Vec::new();
        let mut admitted_constructor = false;
        for f in ad_arr {
            let Value::Obj(fm) = f else { return None };
            let form = match json::get(fm, "form") {
                Some(Value::Str(s)) => s.as_str(),
                _ => return None,
            };
            let name = match json::get(fm, "name") {
                Some(Value::Str(s)) => s.clone(),
                _ => return None,
            };
            match form {
                "method" => admitted_methods.push(name),
                "constructor" if name == "__init__" => admitted_constructor = true,
                _ => return None,
            }
        }
        let mut refused_methods = Vec::new();
        if let Some(Value::Arr(ref_arr)) = json::get(rm, "refused_forms") {
            for f in ref_arr {
                let Value::Obj(fm) = f else { return None };
                if let Some(Value::Str(name)) = json::get(fm, "name") {
                    refused_methods.push(name.clone());
                }
            }
        }
        let Value::Arr(rel_arr) = json::get(rm, "releases")? else {
            return None;
        };
        let mut releases = BTreeSet::new();
        for rel in rel_arr {
            let Value::Obj(relm) = rel else { return None };
            if let Some(Value::Str(v)) = json::get(relm, "release") {
                releases.insert(v.clone());
            }
        }
        out.push(SetupRow {
            package,
            import_package,
            classes,
            admitted_methods,
            admitted_constructor,
            refused_methods,
            releases,
        });
    }
    Some(out)
}

#[derive(Clone, Debug)]
struct ManagerBinding {
    bid: String,
    scope: String,
    name: String,
    qualified: String,
    ctor_call: String,
}

#[derive(Clone, Copy, Debug)]
enum ReleaseStatus<'a> {
    Listed(&'a str),
    Unlisted(&'a str),
    Unpinned,
}

fn pinned_release<'a>(x: &Facts<'a>, row: &SetupRow) -> ReleaseStatus<'a> {
    let mut found: Vec<&'a str> = Vec::new();
    for (_, f) in x.of("pysyn.pinned_package") {
        if !matches!(f.status, crate::trunk::step::Status::Known) {
            continue;
        }
        if x.s(f, "package") == Some(row.package.as_str())
            && let Some(rel) = x.s(f, "release")
        {
            found.push(rel);
        }
    }
    match found.as_slice() {
        [rel] if row.releases.contains(*rel) => ReleaseStatus::Listed(rel),
        [rel] => ReleaseStatus::Unlisted(rel),
        _ => ReleaseStatus::Unpinned,
    }
}

fn issue_at<'a>(x: &Facts<'a>, kind: SetupRefusalKind, f: &'a Made, detail: String) -> SetupIssue {
    SetupIssue {
        kind,
        path: x.s(f, "path").unwrap_or("").to_string(),
        line: x.i(f, "line").unwrap_or(0),
        col: x.i(f, "col").unwrap_or(0),
        detail,
    }
}

/// Whether `stmt` stands at the one admitted place for the declared application:
/// module top outside control flow (module-level app) or factory body top outside control flow (factory app).
fn at_admitted_place<'a>(cx: &Ctx<'a>, app: &App, call: &'a Made, stmt: &'a Made) -> bool {
    let x = &cx.x;
    let Some(constructor) = x.by_id(&app.constructor) else { return false };
    let Some(place) = x.i(call, "node") else { return false };
    if x.s(constructor, "path") != x.s(call, "path")
        || !x.i(constructor, "node").is_some_and(|n| n < place)
    {
        return false;
    }
    // A direct statement can still be beyond an earlier return or raise.
    // Follow statement owners to distinguish exits in other definitions.
    let owner = app.factory.as_ref().map(|(_, fdef)| fdef.as_str());
    for (_, candidate) in x.of("syn.statement") {
        if x.s(candidate, "path") != x.s(call, "path")
            || !x.i(candidate, "node").is_some_and(|n| n < place)
            || !matches!(x.s(candidate, "statement_class"), Some("Return") | Some("Raise"))
        {
            continue;
        }
        let mut st = *candidate;
        while let Some(parent) = x.s(st, "owner_statement").and_then(|id| x.by_id(id)) {
            st = parent;
        }
        if x.s(st, "owner_definition") == owner {
            return false;
        }
    }
    match &app.factory {
        None => x.s(call, "scope") == Some(app.module_scope.as_str()) && cx.top_level(stmt),
        Some((fscope, fdef)) => {
            x.s(call, "scope") == Some(fscope.as_str())
                && matches!(x.v(stmt, "owner_statement"), Value::Null)
                && x.s(stmt, "owner_definition") == Some(fdef.as_str())
        }
    }
}

/// Match the actual direct AST child. A nested constructor or a short-circuited
/// method call shares a statement with the outer expression without being its value.
fn direct_child_is(cx: &Ctx, stmt: &Made, field: &str, fact: &Made) -> bool {
    let x = &cx.x;
    let (Some(path), Some(node), Some(class)) =
        (x.s(stmt, "path"), x.i(stmt, "node"), x.s(stmt, "statement_class"))
    else { return false };
    let nodes = super::decorator::enclosed_next(cx, path, node, class, field);
    matches!(nodes.as_slice(), [id] if x.by_id(id).is_some_and(|child|
        child.kind == "syn.node" && x.s(child, "path") == x.s(fact, "path")
        && x.i(child, "node").is_some() && x.i(child, "node") == x.i(fact, "node")))
}

/// Parse `(app[, add_context_processor])` arguments of a set-up call.
/// Returns `Ok((app_arg_rid, add_context_processor))` on exact match, or `Err(reason)` otherwise.
fn parse_setup_args<'a>(
    cx: &Ctx<'a>,
    cid: &str,
    call: &'a Made,
) -> Result<(String, bool), &'static str> {
    let x = &cx.x;
    if x.b(call, "has_star") != Some(false) || x.b(call, "has_double_star") != Some(false) {
        return Err("starred or keyword-unpacked arguments are not read");
    }
    let args = cx.args(cid);
    if args.is_empty() || args.len() > 2 {
        return Err("set-up call must pass the application and at most add_context_processor");
    }
    let mut app_rid: Option<String> = None;
    let mut ctx_val: Option<bool> = None;
    for a in &args {
        if x.b(a, "is_star") != Some(false) || x.b(a, "is_double_star") != Some(false) {
            return Err("starred or keyword-unpacked arguments are not read");
        }
        match (x.s(a, "keyword"), x.i(a, "position")) {
            (None, Some(0)) => {
                if app_rid.is_some() {
                    return Err("duplicate positional application argument");
                }
                if x.s(a, "form") != Some("name") {
                    return Err("application argument must be a bare name");
                }
                let Some((arid, ar)) =
                    super::decorator::one_at_node(cx, "syn.reference", x.s(a, "value"))
                else {
                    return Err("application argument reference not read");
                };
                if !cx.is_app_ref(arid, ar) || x.i(ar, "parts") != Some(1) {
                    return Err("first argument is not the declared application object");
                }
                app_rid = Some(arid.to_string());
            }
            (None, Some(1)) | (Some("add_context_processor"), None) => {
                if ctx_val.is_some() {
                    return Err("duplicate add_context_processor argument");
                }
                if x.s(a, "form") != Some("literal") {
                    return Err("add_context_processor must be a boolean literal");
                }
                let Some(lit) = cx.literal(x.s(a, "literal")) else {
                    return Err("add_context_processor literal not read");
                };
                if x.s(lit, "literal_type") != Some("bool") {
                    return Err("add_context_processor must be a boolean literal");
                }
                let Some(b) = x.b(lit, "value_bool") else {
                    return Err("add_context_processor boolean value not read");
                };
                ctx_val = Some(b);
            }
            _ => {
                return Err("unexpected argument to extension set-up");
            }
        }
    }
    let Some(rid) = app_rid else {
        return Err("application object must be passed positionally as the first argument");
    };
    Ok((rid, ctx_val.unwrap_or(true)))
}

/// Analyze `flask_login` set-up calls against `extension-setups-table.json`.
pub(super) fn analyze<'a>(cx: &Ctx<'a>, p: &PyInput) -> SetupReport {
    analyze_with(cx, p, false)
}

pub(super) fn analyze_with<'a>(cx: &Ctx<'a>, p: &PyInput, allow_external: bool) -> SetupReport {
    let Some(app) = cx.app.as_ref() else {
        return SetupReport::default();
    };
    let Some(rows) = load_rows(p) else {
        return SetupReport {
            table_loaded: false,
            matched: None,
            read_refs: BTreeSet::new(),
            factory_setup_call: None,
            issue: Some(SetupIssue {
                kind: SetupRefusalKind::TableAbsent,
                path: String::new(),
                line: 0,
                col: 0,
                detail: format!("{EXTENSION_SETUPS} is absent or malformed"),
            }),
        };
    };
    let Some(row) = rows.iter().find(|r| r.package == "flask-login") else {
        return SetupReport {
            table_loaded: true,
            ..SetupReport::default()
        };
    };
    let x = &cx.x;
    let is_mgr_class = |name: &str| row.classes.iter().any(|c| c == name);
    let mut issues: Vec<SetupIssue> = Vec::new();

    // 1. Refuse any input class subclassing LoginManager (M5f / R6).
    for (_, cb) in x.of("syn.class_base") {
        let (Some(path), Some(node)) = (x.s(cb, "path"), x.i(cb, "node")) else {
            continue;
        };
        if super::decorator::at(cx, "syn.reference", path, node)
            .iter()
            .any(|(rid, r)| cx.resolved(rid, r).is_some_and(|q| is_mgr_class(&q)))
        {
            issues.push(issue_at(
                x,
                SetupRefusalKind::SetupUnread,
                cb,
                "subclass of LoginManager is not read".to_string(),
            ));
        }
    }

    // 2. Collect every call constructing LoginManager and map module-scope bindings made by one.
    let mut ctor_by_stmt: BTreeMap<&'a str, (&str, &'a Made)> = BTreeMap::new();
    let mut all_ctors: Vec<(&str, &'a Made)> = Vec::new();
    for (cid, c) in x.of("syn.call") {
        if cx.callee_resolved(c).is_some_and(|n| is_mgr_class(&n)) {
            all_ctors.push((cid.as_str(), *c));
            if let Some(st) = x.s(c, "statement") {
                ctor_by_stmt.entry(st).or_insert((cid.as_str(), *c));
            }
        }
    }

    let imported = |b: &'a Made| {
        matches!(
            x.s(b, "construct"),
            Some("import")
                | Some("import_from")
                | Some("import_dotted_head")
                | Some("import_submodule_side")
        )
    };
    let mut all_manager_bids: BTreeSet<&str> = BTreeSet::new();
    let mut valid_managers: BTreeMap<String, ManagerBinding> = BTreeMap::new();
    let mut by_qualified: BTreeMap<String, ManagerBinding> = BTreeMap::new();
    let mut ctor_to_manager: BTreeMap<String, ManagerBinding> = BTreeMap::new();
    for (bid, b) in x.of("syn.binding") {
        let Some(st_id) = x.s(b, "statement") else {
            continue;
        };
        let Some(&(cid, ctor)) = ctor_by_stmt.get(st_id) else {
            continue;
        };
        if imported(b) {
            continue;
        }
        all_manager_bids.insert(bid.as_str());
        let (Some(sc), Some(nm)) = (x.s(b, "scope"), x.s(b, "name")) else {
            continue;
        };
        let Some(stmt) = x.by_id(st_id) else { continue };
        let valid = x.s(b, "construct") == Some("assign")
            && x.s(stmt, "statement_class") == Some("Assign")
            && direct_child_is(cx, stmt, "value", ctor)
            && direct_child_is(cx, stmt, "targets", b)
            && cx.top_level(stmt)
            && x.by_id(sc).and_then(|s| x.s(s, "scope_kind")) == Some("module")
            && cx.binding_count(sc, nm) == Some(1)
            && !cx.written_through_module(sc, nm);
        if valid && let Some(m) = cx.module_named(sc) {
            let mb = ManagerBinding {
                bid: bid.clone(),
                scope: sc.to_string(),
                name: nm.to_string(),
                qualified: format!("{m}.{nm}"),
                ctor_call: cid.to_string(),
            };
            valid_managers.insert(bid.clone(), mb.clone());
            by_qualified.insert(mb.qualified.clone(), mb.clone());
            ctor_to_manager.insert(cid.to_string(), mb);
        }
    }

    // Helper: resolve a reference `<m>.<attr>` to a valid module-scope ManagerBinding.
    let resolve_valid_manager = |rid: &str, r: &'a Made| -> Option<&ManagerBinding> {
        if x.i(r, "parts") == Some(2) {
            if let Some(site) = cx.site(rid).and_then(|bs| x.s(bs, "site"))
                && let Some(mb) = valid_managers.get(site)
            {
                return Some(mb);
            }
        }
        let resolved = cx.resolved(rid, r)?;
        let (recv, _) = resolved.rsplit_once('.')?;
        // Ensure a local import alias in the calling file is also bound once (not rebound).
        if let Some(bs) = cx.site(rid)
            && let (Some(sc), Some(nm)) = (x.s(bs, "scope_found"), x.s(bs, "name"))
            && cx.binding_count(sc, nm).is_some_and(|n| n > 1)
        {
            return None;
        }
        by_qualified.get(recv)
    };

    // Helper: whether a reference targets ANY LoginManager binding (even an invalid/rebound one).
    let targets_any_manager = |rid: &str, r: &'a Made| -> bool {
        if cx
            .site(rid)
            .and_then(|bs| x.s(bs, "site"))
            .is_some_and(|s| all_manager_bids.contains(s))
        {
            return true;
        }
        cx.resolved(rid, r)
            .and_then(|q| q.rsplit_once('.').map(|(p, _)| p.to_string()))
            .is_some_and(|p| by_qualified.contains_key(&p))
    };

    struct GoodCandidate<'a> {
        mb: ManagerBinding,
        call_id: String,
        call: &'a Made,
        add_context_processor: bool,
        read_refs: Vec<String>,
        in_factory: bool,
    }
    let mut good: Vec<GoodCandidate<'a>> = Vec::new();

    // 3. Scan constructor set-up calls: LoginManager(app, ...) (R-b).
    for &(cid, c) in &all_ctors {
        let args = cx.args(cid);
        if args.is_empty()
            && x.b(c, "has_star") == Some(false)
            && x.b(c, "has_double_star") == Some(false)
        {
            continue;
        }
        if !row.admitted_constructor {
            issues.push(issue_at(
                x,
                SetupRefusalKind::SetupUnread,
                c,
                "constructor set-up is not admitted by the table".to_string(),
            ));
            continue;
        }
        let Some(mb) = ctor_to_manager.get(cid) else {
            issues.push(issue_at(
                x,
                SetupRefusalKind::SetupUnread,
                c,
                "LoginManager(app) must bind a module-scope name once at module top".to_string(),
            ));
            continue;
        };
        let Some(stmt) = x.s(c, "statement").and_then(|st| x.by_id(st)) else {
            issues.push(issue_at(
                x,
                SetupRefusalKind::SetupUnread,
                c,
                "LoginManager(app) statement not read".to_string(),
            ));
            continue;
        };
        // Constructor form requires module-level app in the same module at top level (module-scope manager).
        if app.factory.is_some()
            || !at_admitted_place(cx, app, c, stmt)
            || x.s(stmt, "statement_class") != Some("Assign")
        {
            issues.push(issue_at(
                x,
                SetupRefusalKind::SetupUnread,
                c,
                "LoginManager(app) must stand at module top in the application's module"
                    .to_string(),
            ));
            continue;
        }
        match parse_setup_args(cx, cid, c) {
            Ok((app_rid, ctx_proc)) => {
                let mut refs = vec![app_rid];
                if let Some((crid, _)) = cx.callee_of(c) {
                    refs.push(crid.to_string());
                }
                good.push(GoodCandidate {
                    mb: mb.clone(),
                    call_id: cid.to_string(),
                    call: c,
                    add_context_processor: ctx_proc,
                    read_refs: refs,
                    in_factory: false,
                });
            }
            Err(why) => {
                issues.push(issue_at(
                    x,
                    SetupRefusalKind::SetupUnread,
                    c,
                    format!("LoginManager(app): {why}"),
                ));
            }
        }
    }

    // 4. Scan method calls: `<m>.init_app(...)`, `<m>.setup_app(...)`, and unbound `LoginManager.init_app(...)`.
    for (cid, c) in x.of("syn.call") {
        let Some((rid, r)) = cx.callee_of(c) else {
            continue;
        };
        let last = x.s(r, "last").unwrap_or("");
        let resolved = cx.callee_resolved(c);

        // Unbound class method calls: LoginManager.init_app(...) / LoginManager.setup_app(...) (M5e).
        if let Some(ref res) = resolved
            && let Some((cls, meth)) = res.rsplit_once('.')
            && is_mgr_class(cls)
        {
            if row.refused_methods.iter().any(|m| m == meth) {
                issues.push(issue_at(
                    x,
                    SetupRefusalKind::SetupUnread,
                    c,
                    format!("{meth} is deprecated and refused by name"),
                ));
                continue;
            }
            if row.admitted_methods.iter().any(|m| m == meth) {
                issues.push(issue_at(
                    x,
                    SetupRefusalKind::SetupUnread,
                    c,
                    format!("unbound {cls}.{meth}(...) is not read"),
                ));
                continue;
            }
        }

        if !targets_any_manager(rid, r) {
            continue;
        }

        // Refused methods by name (setup_app).
        if row.refused_methods.iter().any(|m| m == last) {
            issues.push(issue_at(
                x,
                SetupRefusalKind::SetupUnread,
                c,
                format!("{last} is deprecated and refused by name"),
            ));
            continue;
        }

        if !row.admitted_methods.iter().any(|m| m == last) {
            continue;
        }


        let Some(mb) = resolve_valid_manager(rid, r) else {
            issues.push(issue_at(
                x,
                SetupRefusalKind::SetupUnread,
                c,
                format!("{last}: receiver is not a module-scope LoginManager bound once"),
            ));
            continue;
        };
        let Some(stmt) = x.s(c, "statement").and_then(|st| x.by_id(st)) else {
            issues.push(issue_at(
                x,
                SetupRefusalKind::SetupUnread,
                c,
                format!("{last}: statement not read"),
            ));
            continue;
        };
        let receiver_ready = x.by_id(&mb.ctor_call).is_some_and(|ctor| {
            x.s(ctor, "scope") != x.s(c, "scope")
                || matches!((x.i(ctor, "node"), x.i(c, "node")), (Some(a), Some(b)) if a < b)
        });
        if !receiver_ready || !at_admitted_place(cx, app, c, stmt) || x.s(stmt, "statement_class") != Some("Expr")
            || !direct_child_is(cx, stmt, "value", c)
        {
            issues.push(issue_at(
                x,
                SetupRefusalKind::SetupUnread,
                c,
                format!("{last} must stand as a top-level statement at module top or in the factory body, outside control flow"),
            ));
            continue;
        }
        match parse_setup_args(cx, cid, c) {
            Ok((app_rid, ctx_proc)) => {
                let refs = vec![rid.to_string(), app_rid];
                good.push(GoodCandidate {
                    mb: mb.clone(),
                    call_id: cid.clone(),
                    call: c,
                    add_context_processor: ctx_proc,
                    read_refs: refs,
                    in_factory: app.factory.is_some(),
                });
            }
            Err(why) => {
                issues.push(issue_at(
                    x,
                    SetupRefusalKind::SetupUnread,
                    c,
                    format!("{last}: {why}"),
                ));
            }
        }
    }

    let nodes = good.iter().filter_map(|g| x.i(g.call, "node")).collect();
    let reached = if good.is_empty() {
        BTreeSet::new()
    } else if allow_external {
        super::startup_prefix::trace_for_elevation(cx, p, &nodes).setups
    } else {
        super::startup_prefix::trace(cx, p, &nodes).setups
    };
    good.retain(|g| {
        if x.i(g.call, "node").is_some_and(|n| reached.contains(&n)) {
            true
        } else {
            issues.push(issue_at(x, SetupRefusalKind::SetupUnread, g.call,
                "normal startup completion before this set-up is not established".to_string()));
            false
        }
    });

    // Count only admissions. An unread second site remains an open reach question.
    good.sort_by_key(|g| (x.s(g.call, "path"), x.i(g.call, "line"), x.i(g.call, "col")));
    if let Some(second) = good.get(1) {
        let issue = issue_at(
            x,
            SetupRefusalKind::SetupTwice,
            second.call,
            "two direct LoginManager set-up calls on the declared application were found".to_string(),
        );
        return SetupReport {
            table_loaded: true,
            matched: None,
            read_refs: BTreeSet::new(),
            factory_setup_call: None,
            issue: Some(issue),
        };
    }

    // 6. Any structural/place/form refusal beats matching.
    if !issues.is_empty() {
        issues.sort_by(|a, b| {
            (&a.path, a.line, a.col, &a.detail).cmp(&(&b.path, b.line, b.col, &b.detail))
        });
        return SetupReport {
            table_loaded: true,
            matched: None,
            read_refs: BTreeSet::new(),
            factory_setup_call: None,
            issue: issues.into_iter().next(),
        };
    }

    // 7. No set-up call at all: leave matched = None (join withholds if a library guard is used).
    let [one] = good.as_slice() else {
        return SetupReport {
            table_loaded: true,
            matched: None,
            read_refs: BTreeSet::new(),
            factory_setup_call: None,
            issue: None,
        };
    };

    // 8. Pinned release check (R1a 0.4.0, R1b unpinned, R1c unlisted 0.6.2).
    match pinned_release(x, row) {
        ReleaseStatus::Listed(rel) => {
            let mut read_refs = BTreeSet::new();
            for r in &one.read_refs {
                read_refs.insert(r.clone());
            }
            let matched = MatchedSetup {
                package: row.package.clone(),
                release: rel.to_string(),
                manager_bid: one.mb.bid.clone(),
                manager_qualified: one.mb.qualified.clone(),
                call_id: one.call_id.clone(),
                add_context_processor: one.add_context_processor,
            };
            // Include the matched `@<manager>.user_loader` decorator reference in read_refs so
            // `login_manager = LoginManager(app)` (R-b) does not open reach_openers at the loader.
            for (rid, r) in x.of("syn.reference") {
                if x.s(r, "last") == Some("user_loader")
                    && x.s(r, "context") == Some("load")
                    && decorator_matches_manager(cx, rid, r, &matched)
                {
                    read_refs.insert(rid.clone());
                }
            }
            SetupReport {
                table_loaded: true,
                matched: Some(matched),
                read_refs,
                factory_setup_call: one.in_factory.then(|| one.call_id.clone()),
                issue: None,
            }
        }
        ReleaseStatus::Unlisted(rel) => {
            let call = x
                .of("syn.call")
                .iter()
                .find(|(cid, _)| cid.as_str() == one.call_id.as_str())
                .map(|(_, c)| *c);
            let detail = format!(
                "{} release {rel} is not listed in {EXTENSION_SETUPS}",
                row.package
            );
            let issue = match call {
                Some(f) => issue_at(x, SetupRefusalKind::ReleaseUnlisted, f, detail),
                None => SetupIssue {
                    kind: SetupRefusalKind::ReleaseUnlisted,
                    path: String::new(),
                    line: 0,
                    col: 0,
                    detail,
                },
            };
            SetupReport {
                table_loaded: true,
                matched: None,
                read_refs: BTreeSet::new(),
                factory_setup_call: None,
                issue: Some(issue),
            }
        }
        ReleaseStatus::Unpinned => {
            let call = x
                .of("syn.call")
                .iter()
                .find(|(cid, _)| cid.as_str() == one.call_id.as_str())
                .map(|(_, c)| *c);
            let detail = format!(
                "{} release is not pinned to a release listed in {EXTENSION_SETUPS}",
                row.package
            );
            let issue = match call {
                Some(f) => issue_at(x, SetupRefusalKind::ReleaseUnlisted, f, detail),
                None => SetupIssue {
                    kind: SetupRefusalKind::ReleaseUnlisted,
                    path: String::new(),
                    line: 0,
                    col: 0,
                    detail,
                },
            };
            SetupReport {
                table_loaded: true,
                matched: None,
                read_refs: BTreeSet::new(),
                factory_setup_call: None,
                issue: Some(issue),
            }
        }
    }
}

/// Whether a decorator reference `<m>.user_loader` resolves to the one matched set-up's manager (THE JOIN).
pub(super) fn decorator_matches_manager<'a>(
    cx: &Ctx<'a>,
    rid: &str,
    r: &'a Made,
    matched: &MatchedSetup,
) -> bool {
    let x = &cx.x;
    if x.i(r, "parts") == Some(2)
        && cx.site(rid).and_then(|bs| x.s(bs, "site")) == Some(matched.manager_bid.as_str())
    {
        return true;
    }
    cx.resolved(rid, r)
        .is_some_and(|n| n == format!("{}.user_loader", matched.manager_qualified))
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn parse_valid_flask_login_row() {
        let raw = br#"{
 "schema": "assure-core.flask.extension-setups-table/v1",
 "rows": [
  {
   "package": "flask-login",
   "import_package": "flask_login",
   "classes": ["flask_login.LoginManager", "flask_login.login_manager.LoginManager"],
   "admitted_forms": [
    {"form": "method", "name": "init_app", "lines": [124, 140]},
    {"form": "constructor", "name": "__init__", "lines": [49, 107]}
   ],
   "refused_forms": [
    {"form": "method", "name": "setup_app", "lines": [109, 122]}
   ],
   "releases": [
    {"release": "0.6.3", "footing": "read"}
   ]
  }
 ]
}"#;
        let parsed = json::parse_unique(raw).expect("valid json");
        let Value::Obj(m) = parsed else {
            panic!("expected object")
        };
        let rows = parse_table_members(&m).expect("parsed rows");
        assert_eq!(rows.len(), 1);
        assert_eq!(rows[0].package, "flask-login");
        assert!(rows[0].admitted_constructor);
        assert_eq!(rows[0].admitted_methods, vec!["init_app"]);
        assert_eq!(rows[0].refused_methods, vec!["setup_app"]);
        assert!(rows[0].releases.contains("0.6.3"));
        assert!(!rows[0].releases.contains("0.4.0"));
    }

    #[test]
    fn wrong_schema_returns_none() {
        let raw = br#"{"schema": "other/v1", "rows": []}"#;
        let parsed = json::parse_unique(raw).expect("valid json");
        let Value::Obj(m) = parsed else {
            panic!("expected object")
        };
        assert!(parse_table_members(&m).is_none());
    }
}
