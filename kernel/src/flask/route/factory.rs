//! Flask application factory: closed positive factory, blueprint, helper, config, and
//! third-party extension analysis.
//! Every admitted syntactic slot, argument count, keyword set, literal kind, and expression form is
//! read against a closed positive list. Anything outside the list emits a module-extent (or
//! input-extent for malformed `factory_external_call_conditions`) refusal gap withholding
//! `flask.route` (or `flask.factory_extension_condition`), never silently omitting a route,
//! blueprint, or helper.

use std::collections::{BTreeMap, BTreeSet};

use crate::json::{self, Value};
use crate::trunk::step::{Made, PyInput};

use super::{
    App, BLUEPRINT_CLASS, Ctx, FLASK_CLASS, Off, Place, STRING_BOUND, SIX, Target, Word, exported,
    module_scope, off_at,
};
use crate::flask::table;

mod startup;
mod session_config;
pub(super) use startup::{Startup, wrapper_construction};

const KNOWN_ACTIVE_TABLE: &str = "known-active-extensions-table.json";
const INERT_EXT_TABLE: &str = "inert-extensions-table.json";
const NAME_TABLE: &str = "flask-name-table.json";

/// Closed fallback B(1) deny list when `known-active-extensions-table.json` is not handed.
const FALLBACK_ACTIVE_PACKAGES: &[&str] = &[
    "flask_admin",
    "flask_bootstrap",
    "flask_dance",
    "flask_debugtoolbar",
    "flask_restful",
    "flask_restx",
    "flask_security",
    "flask_session",
    "flask_smorest",
    "pluggy",
    "whitenoise",
];

const FALLBACK_ACTIVE_CLASSES: &[&str] = &[];

/// Closed sensitive Flask config keys `S_CFG` .
const SENSITIVE_CONFIG_KEYS: &[&str] = &[
    "PROVIDE_AUTOMATIC_OPTIONS",
    "SERVER_NAME",
    "APPLICATION_ROOT",
    "SESSION_COOKIE_NAME",
    "SESSION_COOKIE_PATH",
    "SESSION_COOKIE_DOMAIN",
    "SESSION_COOKIE_HTTPONLY",
    "SESSION_COOKIE_SECURE",
    "SESSION_COOKIE_SAMESITE",
    "SESSION_COOKIE_PARTITIONED",
    "LOGIN_DISABLED",
    "TESTING",
    "DEBUG",
    "PROPAGATE_EXCEPTIONS",
    "TRAP_HTTP_EXCEPTIONS",
    "TRAP_BAD_REQUEST_ERRORS",
    "TRUSTED_HOSTS",
    "ID_ATTRIBUTE",
    "SECRET_KEY",
    "SECRET_KEY_FALLBACKS",
];

/// Closed `Flask`/`App`/`Scaffold` instance attributes + guard attributes (factory rules items 4-5)
/// plus core `Flask` path/table attributes as fallback when `flask-name-table.json` is absent.
const RESERVED_APP_ATTRS: &[&str] = &[
    "subdomain_matching",
    "aborter",
    "json",
    "cli",
    "extensions",
    "config",
    "blueprints",
    "url_map",
    "url_map_class",
    "url_rule_class",
    "root_path",
    "instance_path",
    "import_name",
    "template_folder",
    "static_folder",
    "static_url_path",
    "has_static_folder",
    "debug",
    "testing",
    "shell_context_processors",
    "url_build_error_handlers",
    "url_default_functions",
    "login_manager",
    "wsgi_app",
    "session_interface",
    "session_class",
    "request_class",
    "response_class",
    "app_ctx_globals_class",
    "ensure_sync",
    "request_context",
    "create_url_adapter",
    "raise_routing_exception",
    "handle_user_exception",
    "handle_http_exception",
    "handle_exception",
    "finalize_request",
    "process_response",
    "make_default_options_response",
    "redirect",
    "dispatch_request",
    "full_dispatch_request",
    "preprocess_request",
    "view_functions",
    "before_request_funcs",
    "after_request_funcs",
    "error_handler_spec",
    "teardown_request_funcs",
    "teardown_appcontext_funcs",
    "url_value_preprocessors",
    "template_context_processors",
    "secret_key",
    "permanent_session_lifetime",
    "jinja_env",
    "logger",
];

const ADMITTED_APP_HOOKS: &[&str] = &[
    "before_request",
    "after_request",
    "errorhandler",
    "register_error_handler",
    "teardown_request",
    "teardown_appcontext",
    "context_processor",
];

pub(super) const ADMITTED_BP_HOOKS: &[&str] = &[
    "before_request",
    "before_app_request",
    "after_request",
    "after_app_request",
    "url_value_preprocessor",
    "app_url_value_preprocessor",
    "teardown_request",
    "teardown_appcontext",
    "context_processor",
    "app_context_processor",
    "errorhandler",
    "app_errorhandler",
];

const ADMITTED_BP_TEMPLATE_DECS: &[&str] = &[
    "app_template_filter",
    "app_template_global",
    "app_template_test",
];

const ADMITTED_APP_TEMPLATE_METHODS: &[&str] = &[
    "shell_context_processor",
    "template_filter",
    "add_template_filter",
    "template_global",
    "add_template_global",
    "template_test",
    "add_template_test",
];

const ADMITTED_LOGGER_METHODS: &[&str] = &[
    "addHandler",
    "setLevel",
    "removeHandler",
    "info",
    "warning",
    "debug",
    "error",
];

const ADMITTED_LOGGING_LEVELS: &[&str] = &[
    "logging.DEBUG",
    "logging.INFO",
    "logging.WARNING",
    "logging.ERROR",
    "logging.CRITICAL",
    "logging.NOTSET",
];

const EXTERNAL_CONFIG_METHODS: &[&str] = &[
    "from_pyfile",
    "from_envvar",
    "from_prefixed_env",
    "from_file",
];

/// A direct route registration (`add_url_rule` or `route(...)(fn)`) on `A` or a helper parameter `p`.
pub(super) struct DirectReg<'a> {
    pub call_id: String,
    pub def: &'a Made,
    pub def_id: String,
    pub rule: String,
    pub methods: Vec<String>,
    pub endpoint: Option<String>,
    pub path: String,
    pub line: i64,
}

/// A standalone B(3) call `(call = "<path>:<line>", callee = "<written dotted>")`.
#[derive(Clone, Debug, PartialEq, Eq, PartialOrd, Ord)]
struct B3Call {
    call: String,
    callee: String,
}

/// Complete factory analysis output consumed by `route.rs` and `census.rs`.
pub(super) struct FactoryAnalysis<'a> {
    pub targets: Vec<Target>,
    pub direct_regs: Vec<DirectReg<'a>>,
    pub direct_view_defs: BTreeSet<String>,
    pub direct_view_refs: BTreeSet<String>,
    pub read_refs: BTreeSet<String>,
    pub admitted_bp_ctors: BTreeSet<String>,
    pub admitted_reg_bp_calls: BTreeSet<String>,
    pub gaps: Vec<(Word, Option<Off>)>,
    pub conditions_malformed: bool,
    pub condition_state: &'static str,
    pub stated_calls: String,
    pub session_key_sites: Vec<crate::flask::AssumedSite>,
    pub session_config_calls: BTreeSet<String>,
}

struct ActiveTable {
    packages: BTreeSet<String>,
    classes: BTreeSet<String>,
}

struct InertRow {
    package: String,
    class: String,
    methods: BTreeSet<String>,
    releases: BTreeSet<String>,
}

/// Parse `factory_external_call_conditions` from the declaration JSON.
/// Returns `Ok(None)` if absent, `Ok(Some(set))` if valid, `Err(())` if malformed or > 12 items.
pub(super) fn parse_ext_call_conditions(decl: &[(String, Value)]) -> Result<Option<BTreeSet<(String, String)>>, ()> {
    let Some(val) = json::get(decl, "factory_external_call_conditions") else {
        return Ok(None);
    };
    let Value::Arr(items) = val else { return Err(()) };
    if items.len() > 12 {
        return Err(());
    }
    let mut out = BTreeSet::new();
    for it in items {
        let Value::Obj(o) = it else { return Err(()) };
        if o.len() != 3 {
            return Err(());
        }
        let (Some(Value::Str(call)), Some(Value::Str(callee)), Some(Value::Str(effect))) = (
            json::get(o, "call"),
            json::get(o, "callee"),
            json::get(o, "effect"),
        ) else {
            return Err(());
        };
        if call.is_empty() || callee.is_empty() || effect != "no_routing_hook_or_guard_effect" {
            return Err(());
        }
        if !out.insert((call.clone(), callee.clone())) {
            return Err(());
        }
    }
    Ok(Some(out))
}

fn active_table(p: &PyInput) -> ActiveTable {
    if let Some(m) = table(p, KNOWN_ACTIVE_TABLE) {
        let packages = match json::get(&m, "packages") {
            Some(Value::Arr(a)) => a.iter().filter_map(|v| v.as_str().map(str::to_string)).collect(),
            _ => BTreeSet::new(),
        };
        let classes = match json::get(&m, "classes") {
            Some(Value::Arr(a)) => a.iter().filter_map(|v| v.as_str().map(str::to_string)).collect(),
            _ => BTreeSet::new(),
        };
        if !packages.is_empty() || !classes.is_empty() {
            return ActiveTable { packages, classes };
        }
    }
    ActiveTable {
        packages: FALLBACK_ACTIVE_PACKAGES.iter().map(|s| s.to_string()).collect(),
        classes: FALLBACK_ACTIVE_CLASSES.iter().map(|s| s.to_string()).collect(),
    }
}

fn inert_table(p: &PyInput) -> Vec<InertRow> {
    let Some(m) = table(p, INERT_EXT_TABLE) else { return Vec::new() };
    let Some(Value::Arr(rows)) = json::get(&m, "rows") else { return Vec::new() };
    let mut out = Vec::new();
    for r in rows {
        let Value::Obj(o) = r else { continue };
        let (Some(Value::Str(package)), Some(Value::Str(class))) = (json::get(o, "package"), json::get(o, "class")) else {
            continue;
        };
        let methods = match json::get(o, "methods") {
            Some(Value::Arr(a)) => a.iter().filter_map(|v| v.as_str().map(str::to_string)).collect(),
            _ => BTreeSet::new(),
        };
        let releases = match json::get(o, "releases") {
            Some(Value::Arr(a)) => a.iter().filter_map(|v| v.as_str().map(str::to_string)).collect(),
            _ => BTreeSet::new(),
        };
        out.push(InertRow { package: package.clone(), class: class.clone(), methods, releases });
    }
    out
}

fn reserved_app_attrs(p: &PyInput) -> BTreeSet<String> {
    let mut out: BTreeSet<String> = RESERVED_APP_ATTRS.iter().map(|s| s.to_string()).collect();
    if let Some(m) = table(p, NAME_TABLE) {
        if let Some(Value::Obj(names)) = json::get(&m, "names") {
            for (k, _) in names {
                out.insert(k.clone());
            }
        }
        if let Some(Value::Arr(pcs)) = json::get(&m, "path_classes") {
            for pc in pcs {
                if let Value::Obj(o) = pc
                    && json::get(o, "class").and_then(Value::as_str) == Some("flask.app.Flask")
                    && let Some(Value::Arr(ns)) = json::get(o, "names")
                {
                    for n in ns {
                        if let Some(s) = n.as_str() {
                            out.insert(s.to_string());
                        }
                    }
                }
            }
        }
    }
    out
}

fn name_table_sinks(p: &PyInput) -> BTreeSet<String> {
    let mut out = BTreeSet::new();
    if let Some(m) = table(p, NAME_TABLE)
        && let Some(Value::Obj(names)) = json::get(&m, "names")
    {
        for (k, _) in names {
            out.insert(k.clone());
        }
    }
    out
}

fn is_sensitive_config_key(k: &str) -> bool {
    SENSITIVE_CONFIG_KEYS.contains(&k) || k.starts_with("REMEMBER_COOKIE_")
}

fn is_upper_config_name(name: &str) -> bool {
    name.bytes().any(|b| b.is_ascii_alphabetic()) && name.bytes().all(|b| !b.is_ascii_lowercase())
}

fn is_flask_ctor_call<'a>(cx: &Ctx<'a>, c: &'a Made, flask_subclasses: &BTreeSet<String>) -> bool {
    if cx.callee_outside(c) && cx.callee_resolved(c).is_some_and(|n| FLASK_CLASS.contains(&n.as_str())) {
        return true;
    }
    is_subclass_ctor_call(cx, c, flask_subclasses)
}

fn is_subclass_ctor_call<'a>(cx: &Ctx<'a>, c: &'a Made, classes: &BTreeSet<String>) -> bool {
    if let Some((rid, _)) = cx.callee_of(c)
        && let Some(bs) = cx.site(rid)
        && let Some(site) = cx.x.s(bs, "site")
        && classes.contains(site)
    {
        return true;
    }
    if let Some(q) = cx.callee_resolved(c)
        && classes.contains(&q)
    {
        return true;
    }
    false
}

/// Collect class binding IDs and qualified names of any repo class inheriting from Flask or Blueprint.
fn collect_subclasses<'a>(cx: &Ctx<'a>, targets: &[&str]) -> BTreeSet<String> {
    let x = &cx.x;
    let mut out = BTreeSet::new();
    let mut class_info: Vec<(String, String, Option<String>)> = Vec::new();
    for (did, d) in x.of("syn.definition") {
        if x.s(d, "definition_kind") != Some("class") {
            continue;
        }
        let (Some(path), Some(node), Some(name)) = (x.s(d, "path"), x.i(d, "node"), x.s(d, "name")) else {
            continue;
        };
        let mod_name = x
            .of("pysyn.module_name")
            .iter()
            .find(|(_, m)| x.s(m, "path") == Some(path))
            .and_then(|(_, m)| x.s(m, "module"));
        let bid = x
            .of("syn.binding")
            .iter()
            .find(|(_, b)| x.s(b, "path") == Some(path) && x.i(b, "node") == Some(node) && x.s(b, "construct") == Some("class_def"))
            .map(|(i, _)| i.clone())
            .unwrap_or_default();
        let qual = mod_name.map(|m| format!("{m}.{name}"));
        class_info.push((did.clone(), bid, qual));
    }
    loop {
        let before = out.len();
        for (did, bid, qual) in &class_info {
            let matches_base = x.of("syn.class_base").iter().any(|(_, cb)| {
                if x.s(cb, "class") != Some(did.as_str()) || x.b(cb, "is_keyword") != Some(false) {
                    return false;
                }
                let (Some(path), Some(node)) = (x.s(cb, "path"), x.i(cb, "node")) else { return false };
                let Some((rid, r)) = x.of("syn.reference").iter().find(|(_, r)| x.s(r, "path") == Some(path) && x.i(r, "node") == Some(node)) else {
                    return false;
                };
                if let Some(q) = cx.resolved(rid, r)
                    && (targets.contains(&q.as_str()) || out.contains(&q))
                {
                    return true;
                }
                if let Some(site) = cx.site(rid).and_then(|bs| x.s(bs, "site"))
                    && out.contains(site)
                {
                    return true;
                }
                false
            });
            if matches_base {
                if !bid.is_empty() {
                    out.insert(bid.clone());
                }
                if let Some(q) = qual {
                    out.insert(q.clone());
                }
            }
        }
        if out.len() == before {
            break;
        }
    }
    out
}

fn node_place_pn<'a>(cx: &Ctx<'a>, node_id: &str) -> Option<(&'a str, i64)> {
    let n = cx.x.by_id(node_id)?;
    if n.kind != "syn.node" {
        return None;
    }
    Some((cx.x.s(n, "path")?, cx.x.i(n, "node")?))
}

/// Value node `(path, node)` of a `syn.call_argument` (for keyword args `a.node` is the `keyword`
/// node while `a.value` names the value expression's `syn.node`).
fn arg_value_pn<'a>(cx: &Ctx<'a>, a: &'a Made) -> Option<(&'a str, i64)> {
    cx.x.s(a, "value")
        .and_then(|nid| node_place_pn(cx, nid))
        .or_else(|| Some((cx.x.s(a, "path")?, cx.x.i(a, "node")?)))
}

/// The `syn.reference` of a positional or keyword `syn.call_argument`'s value expression.
fn arg_value_ref<'a, 'b>(cx: &'b Ctx<'a>, a: &'a Made) -> Option<(&'b str, &'a Made)> {
    let (path, node) = arg_value_pn(cx, a)?;
    let mut found = cx
        .x
        .of("syn.reference")
        .iter()
        .filter(|(_, r)| cx.x.s(r, "path") == Some(path) && cx.x.i(r, "node") == Some(node));
    match (found.next(), found.next()) {
        (Some((i, r)), None) => Some((i.as_str(), *r)),
        _ => None,
    }
}

fn is_holder_ref<'a>(cx: &Ctx<'a>, rid: &str, holder_binding: &str) -> bool {
    cx.site(rid).and_then(|bs| cx.x.s(bs, "site")) == Some(holder_binding)
}

/// Whether the `syn.literal` with id `lid` is a pure literal (`str`/`int`/`float`/`bool`/`none`,
/// or optionally a `tuple` of pure literals).
fn pure_literal_id<'a>(cx: &Ctx<'a>, lid: &str, allow_tuple: bool) -> bool {
    let x = &cx.x;
    let Some(l) = x.by_id(lid) else { return false };
    if l.kind != "syn.literal" {
        return false;
    }
    match x.s(l, "literal_type") {
        Some("str") | Some("int") | Some("float") | Some("bool") | Some("none") => true,
        Some("tuple") if allow_tuple && x.b(l, "all_items_literal") == Some(true) && x.b(l, "has_spread") != Some(true) => {
            let children: Vec<&str> = x
                .of("syn.literal")
                .iter()
                .filter(|(_, c)| x.s(c, "parent") == Some(lid))
                .map(|(i, _)| i.as_str())
                .collect();
            x.i(l, "items") == Some(children.len() as i64) && children.iter().all(|c| pure_literal_id(cx, c, true))
        }
        _ => false,
    }
}

/// Whether `(path, node)` is a pure literal (of `allowed_types` if specified, or any pure scalar
/// + optional tuple) OR a module-level name bound once to a pure literal.
fn pure_literal_at<'a>(cx: &Ctx<'a>, path: &str, node: i64, allow_tuple: bool, allowed_types: Option<&[&str]>) -> bool {
    let x = &cx.x;
    if let Some((lid, l)) = x.of("syn.literal").iter().find(|(_, l)| x.s(l, "path") == Some(path) && x.i(l, "node") == Some(node)) {
        if let Some(types) = allowed_types {
            return x.s(l, "literal_type").is_some_and(|t| types.contains(&t));
        }
        return pure_literal_id(cx, lid, allow_tuple);
    }
    let Some((rid, r)) = x.of("syn.reference").iter().find(|(_, r)| x.s(r, "path") == Some(path) && x.i(r, "node") == Some(node)) else {
        return false;
    };
    if x.s(r, "form") != Some("name") || x.i(r, "parts") != Some(1) {
        return false;
    }
    let Some(bs) = cx.site(rid) else { return false };
    let Some(bid) = x.s(bs, "site") else { return false };
    let Some(b) = x.by_id(bid) else { return false };
    let (Some(scope), Some(name)) = (x.s(b, "scope"), x.s(b, "name")) else { return false };
    if !x.by_id(scope).is_some_and(|sc| x.s(sc, "scope_kind") == Some("module"))
        || cx.binding_count(scope, name) != Some(1)
        || x.s(b, "construct") != Some("assign")
    {
        return false;
    }
    let Some(st) = x.s(b, "statement").and_then(|i| x.by_id(i)) else { return false };
    if !cx.top_level(st) || x.s(st, "statement_class") != Some("Assign") {
        return false;
    }
    let Some(pl) = cx.place(st) else { return false };
    if x.of("syn.call").iter().any(|(_, c)| cx.inside(c, &pl))
        || x.of("syn.reference").iter().any(|(_, rr)| cx.inside(rr, &pl) && x.s(rr, "context") == Some("load"))
    {
        return false;
    }
    let rhs = x.of("syn.literal").iter().find(|(_, l)| {
        matches!(x.v(l, "parent"), Value::Null)
            && cx.inside(l, &pl)
            && cx.place(l).is_some_and(|q| (q.3, q.4) == (pl.3, pl.4))
    });
    match (rhs, allowed_types) {
        (Some((_, l)), Some(types)) => x.s(l, "literal_type").is_some_and(|t| types.contains(&t)),
        (Some((lid, _)), None) => pure_literal_id(cx, lid, allow_tuple),
        (None, _) => false,
    }
}

fn is_none_arg<'a>(cx: &Ctx<'a>, a: &'a Made) -> bool {
    cx.x.s(a, "form") == Some("literal")
        && cx.literal(cx.x.s(a, "literal")).is_some_and(|l| cx.x.s(l, "literal_type") == Some("none"))
}

fn is_bool_false_arg<'a>(cx: &Ctx<'a>, a: &'a Made) -> bool {
    cx.x.s(a, "form") == Some("literal")
        && cx.literal(cx.x.s(a, "literal")).is_some_and(|l| cx.x.s(l, "literal_type") == Some("bool") && cx.x.b(l, "value_bool") == Some(false))
}

fn is_import_name_expr<'a>(cx: &Ctx<'a>, a: &'a Made) -> bool {
    let x = &cx.x;
    if x.s(a, "form") == Some("name") && x.s(a, "dotted") == Some("__name__") {
        return true;
    }
    if cx.str_arg(a).is_some() {
        return true;
    }
    // `__name__.split(".")[0]`
    if let Some(pl) = cx.place(a) {
        let calls: Vec<(&str, &'a Made)> = x
            .of("syn.call")
            .iter()
            .filter(|(_, c)| cx.inside(c, &pl))
            .map(|(i, c)| (i.as_str(), *c))
            .collect();
        if let &[(cid, c)] = calls.as_slice()
            && x.s(c, "dotted") == Some("__name__.split")
            && x.i(c, "positional") == Some(1)
            && x.i(c, "keywords") == Some(0)
            && cx.args(cid).first().copied().and_then(|arg| cx.str_arg(arg)).as_deref() == Some(".")
        {
            let zero = x.of("syn.literal").iter().any(|(_, l)| {
                cx.inside(l, &pl) && x.s(l, "literal_type") == Some("int") && x.i(l, "value_int") == Some(0)
            });
            return zero;
        }
    }
    false
}

/// Check `C1` on a factory's `A = Flask(...)` statement.
fn check_flask_ctor_factory<'a>(cx: &Ctx<'a>, stmt_id: &str, flask_subclasses: &BTreeSet<String>) -> Result<(String, bool), (Word, Option<Off>)> {
    let x = &cx.x;
    let calls: Vec<(&str, &'a Made)> = x
        .of("syn.call")
        .iter()
        .filter(|(_, c)| x.s(c, "statement") == Some(stmt_id))
        .map(|(i, c)| (i.as_str(), *c))
        .collect();
    let outer_calls: Vec<(&str, &'a Made)> = calls
        .iter()
        .copied()
        .filter(|(cid, c)| {
            let Some(cp) = cx.place(c) else { return true };
            !calls.iter().any(|(oid, o)| {
                *oid != *cid
                    && cx.place(o).is_some_and(|op| {
                        op.0 == cp.0 && (op.1, op.2) <= (cp.1, cp.2) && (op.3, op.4) >= (cp.3, cp.4) && op != cp
                    })
            })
        })
        .collect();
    let &[(cid, call)] = outer_calls.as_slice() else {
        let st_off = x.by_id(stmt_id).and_then(|s| off_at(cx, s, "Flask"));
        return Err((Word::FactoryDeclared, st_off));
    };
    let call_off = off_at(cx, call, x.s(call, "dotted").unwrap_or("Flask"));
    if !cx.callee_outside(call) || !cx.callee_resolved(call).is_some_and(|n| FLASK_CLASS.contains(&n.as_str())) {
        if is_flask_ctor_call(cx, call, flask_subclasses) {
            return Err((Word::FactoryUnadmittedCtorArg, call_off));
        }
        return Err((Word::FactoryDeclared, call_off));
    }
    if x.b(call, "has_star") != Some(false) || x.b(call, "has_double_star") != Some(false) {
        return Err((Word::FactoryUnadmittedCtorArg, call_off));
    }
    let args = cx.args(cid);
    let positional: Vec<&'a Made> = args.iter().copied().filter(|a| matches!(x.v(a, "keyword"), Value::Null)).collect();
    let mut kw_seen: BTreeSet<&str> = BTreeSet::new();
    let mut import_name_arg: Option<&'a Made> = None;
    let mut static_folder_arg: Option<&'a Made> = None;
    let mut static_url_path_arg: Option<&'a Made> = None;

    for &a in &args {
        if let Some(kw) = x.s(a, "keyword") {
            if !kw_seen.insert(kw) {
                return Err((Word::FactoryUnadmittedCtorArg, off_at(cx, a, kw)));
            }
            match kw {
                "import_name" => import_name_arg = Some(a),
                "static_folder" => static_folder_arg = Some(a),
                "static_url_path" => static_url_path_arg = Some(a),
                "host_matching" | "subdomain_matching" => {
                    if !is_bool_false_arg(cx, a) {
                        return Err((Word::FactoryUnadmittedCtorArg, off_at(cx, a, kw)));
                    }
                }
                "static_host" => {
                    if !is_none_arg(cx, a) {
                        return Err((Word::FactoryUnadmittedCtorArg, off_at(cx, a, kw)));
                    }
                }
                "template_folder" | "instance_path" | "instance_relative_config" | "root_path" => {
                    let Some((ap, an)) = arg_value_pn(cx, a) else {
                        return Err((Word::FactoryUnadmittedCtorArg, off_at(cx, a, kw)));
                    };
                    let allowed: &[&str] = if kw == "instance_relative_config" {
                        &["bool"]
                    } else {
                        &["str", "none"]
                    };
                    if !pure_literal_at(cx, ap, an, false, Some(allowed)) {
                        return Err((Word::FactoryUnadmittedCtorArg, off_at(cx, a, kw)));
                    }
                }
                _ => return Err((Word::FactoryUnadmittedCtorArg, off_at(cx, a, kw))),
            }
        }
    }

    let imp = match (positional.as_slice(), import_name_arg) {
        ([a], None) => *a,
        ([], Some(a)) => a,
        _ => return Err((Word::FactoryUnadmittedCtorArg, call_off)),
    };
    if !is_import_name_expr(cx, imp) {
        return Err((Word::FactoryUnadmittedCtorArg, off_at(cx, imp, "import_name")));
    }

    // C1 static_folder / static_url_path cases (a) and (b)
    let sf_none = static_folder_arg.is_some_and(|a| is_none_arg(cx, a));
    let sf_default = static_folder_arg.is_none() || static_folder_arg.and_then(|a| cx.str_arg(a)).as_deref() == Some("static");
    let sup_none = static_url_path_arg.is_none() || static_url_path_arg.is_some_and(|a| is_none_arg(cx, a));
    let sup_default = sup_none
        || matches!(static_url_path_arg.and_then(|a| cx.str_arg(a)).as_deref(), Some("/static") | Some("/static/"));

    if sf_none && sup_none {
        Ok((cid.to_string(), false))
    } else if sf_default && sup_default {
        Ok((cid.to_string(), true))
    } else {
        Err((Word::FactoryUnadmittedCtorArg, call_off))
    }
}

/// Check if a module scope defines top-level `__getattr__` or `__dir__`, or mutates
/// `sys.modules[...]` / `__class__`.
fn module_dunder_issue<'a>(cx: &Ctx<'a>, mod_path: &str, mod_scope: &str) -> Option<Off> {
    let x = &cx.x;
    for (_, b) in x.of("syn.binding") {
        if x.s(b, "scope") == Some(mod_scope)
            && matches!(x.s(b, "name"), Some("__getattr__") | Some("__dir__"))
        {
            return off_at(cx, b, x.s(b, "name").unwrap_or("__getattr__"));
        }
    }
    for (rid, r) in x.of("syn.reference") {
        if x.s(r, "path") != Some(mod_path) || x.s(r, "context") == Some("load") {
            continue;
        }
        if x.s(r, "last") == Some("__class__")
            || cx.resolved(rid, r).is_some_and(|q| q == "sys.modules" || q.starts_with("sys.modules."))
        {
            return off_at(cx, r, x.s(r, "dotted").unwrap_or("__class__"));
        }
    }
    None
}

/// Check if `mod_scope` binds any top-level Flask (or Flask subclass) instance, locally or via import.
fn top_level_flask_shadow<'a>(cx: &Ctx<'a>, mod_scope: &str, fname: &str, startup: Option<&Startup>, flask_subclasses: &BTreeSet<String>) -> Option<Off> {
    let x = &cx.x;
    for (bid, b) in x.of("syn.binding") {
        if x.s(b, "scope") != Some(mod_scope) || startup.is_some_and(|s| s.export == *bid) {
            continue;
        }
        let bname = x.s(b, "name").unwrap_or("");
        match x.s(b, "construct") {
            Some("assign") => {
                let Some(sid) = x.s(b, "statement") else { continue };
                let Some(st) = x.by_id(sid) else { continue };
                if !cx.top_level(st) {
                    continue;
                }
                for (_, c) in x.of("syn.call") {
                    if x.s(c, "statement") != Some(sid) {
                        continue;
                    }
                    if is_flask_ctor_call(cx, c, flask_subclasses)
                        || x.s(c, "dotted") == Some(fname)
                    {
                        return off_at(cx, b, bname);
                    }
                }
            }
            Some("import_from") => {
                let Some(bp) = x.s(b, "path") else { continue };
                let Some(mod_nm) = x.of("pysyn.module_name").iter().find(|(_, m)| x.s(m, "path") == Some(bp)).and_then(|(_, m)| x.s(m, "module")) else {
                    continue;
                };
                if let Some(chain) = exported(cx, mod_nm, bname)
                    && let Some((fm, fnm)) = chain.last()
                    && let Some((_, fsc)) = module_scope(cx, fm)
                {
                    let is_flask_val = x.of("syn.binding").iter().any(|(_, fb)| {
                        x.s(fb, "scope") == Some(fsc.as_str())
                            && x.s(fb, "name") == Some(fnm.as_str())
                            && x.s(fb, "construct") == Some("assign")
                            && x.s(fb, "statement").is_some_and(|fsid| {
                                x.of("syn.call").iter().any(|(_, c)| x.s(c, "statement") == Some(fsid) && is_flask_ctor_call(cx, c, flask_subclasses))
                            })
                    });
                    if is_flask_val {
                        return off_at(cx, b, bname);
                    }
                }
            }
            _ => {}
        }
    }
    None
}

/// read and validate the declared factory application.
pub(super) fn factory_application<'a>(cx: &Ctx<'a>, p: &PyInput, item: &[(String, Value)]) -> Result<App, (Word, Option<Off>)> {
    let x = &cx.x;
    let fd = |off: Option<Off>| (Word::FactoryDeclared, off);
    let (Some(Value::Str(entry)), Some(Value::Str(selected))) = (json::get(item, "module"), json::get(item, "factory")) else {
        return Err(fd(None));
    };
    // A WSGI module may export the app and import its factory directly from another input module.
    // The existing declaration selects the export and the factory binding together.
    let entry_chain = exported(cx, entry, selected);
    let imported = entry_chain.as_deref().is_some_and(|chain| chain.len() == 2);
    let (module, fname) = match entry_chain.as_deref() {
        Some([_, (m, n)]) => (m, n),
        Some(chain) if chain.len() > 2 => return Err(fd(None)),
        _ => (entry, selected),
    };
    let (mod_path, scope) = module_scope(cx, module).ok_or((Word::ModuleNotFound, None))?;
    let flask_subclasses = collect_subclasses(cx, &FLASK_CLASS);

    // factory rules(1): no module dunder (__getattr__, __dir__, sys.modules, __class__)
    if let Some(off) = module_dunder_issue(cx, &mod_path, &scope) {
        return Err((Word::ModuleDunderUnread, Some(off)));
    }
    // factory rules(2) sibling create_app shadows make_app
    if fname == "make_app" {
        if let Some((_, cdef)) = x.of("syn.definition").iter().find(|(_, d)| {
            x.s(d, "bound_in") == Some(scope.as_str())
                && x.s(d, "name") == Some("create_app")
                && x.s(d, "definition_kind") == Some("function")
        }) {
            return Err((Word::FactoryShadowedByCreateApp, off_at(cx, cdef, "create_app")));
        }
    }

    if cx.binding_count(&scope, fname) != Some(1) {
        return Err((Word::BindingNotOne, None));
    }
    let defs: Vec<(&str, &'a Made)> = x
        .of("syn.definition")
        .iter()
        .filter(|(_, d)| x.s(d, "name") == Some(fname.as_str()) && x.s(d, "bound_in") == Some(scope.as_str()))
        .map(|(i, d)| (i.as_str(), *d))
        .collect();
    let &[(def_id, def)] = defs.as_slice() else { return Err(fd(None)) };
    let def_off = off_at(cx, def, fname);
    let top = x.s(def, "path").zip(x.i(def, "node")).and_then(|(p, n)| cx.statement_at(p, n)).is_some_and(|(_, s)| cx.top_level(s));
    let decorated = x.of("syn.decorator").iter().any(|(_, d)| x.s(d, "definition") == Some(def_id));
    if x.s(def, "definition_kind") != Some("function")
        || x.s(def, "written_in") != Some(scope.as_str())
        || !top
        || decorated
        || x.b(def, "is_async") != Some(false)
        || x.b(def, "is_generator") != Some(false)
    {
        return Err(fd(def_off));
    }

    // factory rules(2): parameters, defaults, and factory_args arity
    let mut params: Vec<&'a Made> = x
        .of("syn.parameter")
        .iter()
        .filter(|(_, p)| x.s(p, "definition") == Some(def_id))
        .map(|(_, p)| *p)
        .collect();
    params.sort_by_key(|p| x.i(p, "index").unwrap_or(0));

    let mut default_sites = Vec::new();
    let mut required_pos = 0usize;
    let mut total_pos = 0usize;
    let mut required_kwonly = 0usize;
    for &prm in &params {
        let pkind = x.s(prm, "parameter_kind").unwrap_or("");
        let pname = x.s(prm, "name").unwrap_or("param");
        if matches!(pkind, "var_positional" | "var_keyword") {
            return Err((Word::FactoryArityMismatch, off_at(cx, prm, pname).or(def_off)));
        }
        let has_default = x.b(prm, "has_default") == Some(true);
        if has_default {
            let ok = x.s(prm, "default")
                .and_then(|nid| node_place_pn(cx, nid))
                .is_some_and(|(dp, dn)| pure_literal_at(cx, dp, dn, true, None));
            if !ok {
                let site = x.s(prm, "default").and_then(|n| node_place_pn(cx, n))
                    .and_then(|(path, node)| startup::deployment_default(cx, p, path, node, def));
                if let Some(site) = site {
                    default_sites.push(site);
                } else {
                    return Err((Word::FactoryNonLiteralDefault, off_at(cx, prm, pname).or(def_off)));
                }
            }
        }
        match pkind {
            "positional_only" | "positional_or_keyword" => {
                total_pos += 1;
                if !has_default {
                    required_pos += 1;
                }
            }
            "keyword_only" => {
                if !has_default {
                    required_kwonly += 1;
                }
            }
            _ => return Err((Word::FactoryArityMismatch, def_off)),
        }
    }

    // A declared WSGI export selects the actual startup, including one in another input module.
    // With the original declaration shape, use only its own module-level exported app.
    // A locally exported app can call a same-module factory even when every
    // parameter has a default. Its actual supplied literals override those defaults.
    let export_name = json::get(item, "name").and_then(Value::as_str);
    let local_export = export_name.is_some_and(|export| x.of("syn.binding").iter().any(|(_, b)| {
        x.s(b, "scope") == Some(scope.as_str()) && x.s(b, "name") == Some(export)
            && x.s(b, "construct") == Some("assign")
    }));
    let wants_source = imported || required_pos > 0 || required_kwonly > 0 || local_export;
    let mut startup = if wants_source {
        export_name.and_then(|export| startup::resolve(cx, p, entry, export, module, fname, def_id, def, &params, json::get(item, "factory_args")))
    } else { None };
    if wants_source && startup.is_none() {
        return Err((Word::FactoryRequiredParamUnbound, def_off));
    }
    if !default_sites.is_empty() {
        let Some(selected) = startup.as_mut() else {
            return Err((Word::FactoryNonLiteralDefault, def_off));
        };
        selected.default_sites = default_sites;
    }
    // factory rules(1): no top-level Flask instance shadowing the factory
    if let Some(off) = top_level_flask_shadow(cx, &scope, fname, startup.as_ref(), &flask_subclasses) {
        return Err((Word::FactoryShadowedByApp, Some(off)));
    }
    match json::get(item, "factory_args") {
        None => {
            if (required_pos > 0 || required_kwonly > 0) && startup.is_none() {
                return Err((Word::FactoryRequiredParamUnbound, def_off));
            }
        }
        Some(Value::Arr(fa)) => {
            if required_kwonly > 0 || fa.len() < required_pos || fa.len() > total_pos {
                return Err((Word::FactoryArityMismatch, def_off));
            }
        }
        Some(_) => return Err((Word::AppObjectsNotOfType, def_off)),
    }

    let fscope = x.s(def, "opens").ok_or(fd(def_off.clone()))?.to_string();
    let dplace = cx.place(def).ok_or(fd(def_off.clone()))?;
    let nested: Vec<Place> = x
        .of("syn.definition")
        .iter()
        .filter(|(i, d)| i.as_str() != def_id && cx.inside(d, &dplace))
        .filter_map(|(_, d)| cx.place(d))
        .collect();

    // factory rules(3): at most one Flask(...) call in the factory body
    let flask_calls_in_factory: Vec<&'a Made> = x
        .of("syn.call")
        .iter()
        .filter(|(_, c)| x.s(c, "scope") == Some(fscope.as_str()) && is_flask_ctor_call(cx, c, &flask_subclasses))
        .map(|(_, c)| *c)
        .collect();
    if flask_calls_in_factory.len() > 1 {
        let second = flask_calls_in_factory[1];
        return Err((Word::FactoryMultipleApps, off_at(cx, second, x.s(second, "dotted").unwrap_or("Flask"))));
    }

    // factory rules(3): exact one `return A`, as the last top-level statement of the factory
    let returns: Vec<&'a Made> = x
        .of("syn.statement")
        .iter()
        .filter(|(_, s)| x.s(s, "statement_class") == Some("Return") && cx.inside(s, &dplace))
        .filter(|(_, s)| !nested.iter().any(|n| cx.inside(s, n)))
        .map(|(_, s)| *s)
        .collect();
    let ret = match returns.as_slice() {
        [r]
            if matches!(x.v(r, "owner_statement"), Value::Null)
                && x.s(r, "owner_definition") == Some(def_id)
                && x.b(r, "is_last") == Some(true) =>
        {
            *r
        }
        [] => return Err((Word::FactoryReturnUnbound, def_off)),
        [r] => return Err((Word::FactoryReturnUnbound, off_at(cx, r, "return"))),
        [_, r, ..] => return Err((Word::FactoryReturnUnbound, off_at(cx, r, "return"))),
    };
    let ret_off = off_at(cx, ret, "return");
    let rplace = cx.place(ret).ok_or((Word::FactoryReturnUnbound, ret_off.clone()))?;
    let held: Vec<(&str, &'a Made)> = x
        .of("syn.reference")
        .iter()
        .filter(|(_, r)| cx.inside(r, &rplace))
        .map(|(i, r)| (i.as_str(), *r))
        .collect();
    let calls_in = x.of("syn.call").iter().any(|(_, c)| cx.inside(c, &rplace));
    let &[(rid, r)] = held.as_slice() else {
        return Err((Word::FactoryReturnUnbound, ret_off));
    };
    if calls_in || x.s(r, "form") != Some("name") || x.s(r, "context") != Some("load") || x.i(r, "parts") != Some(1) {
        return Err((Word::FactoryReturnUnbound, ret_off));
    }
    let name = x.s(r, "dotted").ok_or((Word::FactoryReturnUnbound, ret_off.clone()))?.to_string();
    let bid = cx.site(rid).and_then(|bs| x.s(bs, "site")).ok_or((Word::FactoryReturnUnbound, ret_off.clone()))?.to_string();
    let b = x.by_id(&bid).filter(|b| b.kind == "syn.binding").ok_or((Word::FactoryReturnUnbound, ret_off.clone()))?;
    let b_off = off_at(cx, b, &name);
    if x.s(b, "scope") != Some(fscope.as_str()) || x.s(b, "construct") != Some("assign") || cx.binding_count(&fscope, &name) != Some(1) {
        return Err((Word::FactoryReturnUnbound, b_off));
    }
    let stmt_id = x.s(b, "statement").ok_or((Word::FactoryReturnUnbound, b_off.clone()))?;
    let stmt = x.by_id(stmt_id).ok_or((Word::FactoryReturnUnbound, b_off.clone()))?;
    if !matches!(x.v(stmt, "owner_statement"), Value::Null)
        || x.s(stmt, "owner_definition") != Some(def_id)
        || x.s(stmt, "statement_class") != Some("Assign")
    {
        return Err((Word::FactoryReturnUnbound, b_off));
    }
    let (cid, static_rule) = check_flask_ctor_factory(cx, stmt_id, &flask_subclasses)?;
    if let Some(proof) = &mut startup {
        if startup::returns_constructed(p, cx, proof, def, b, &cid, &name).is_none() {
            return Err((Word::FactoryReturnUnbound, ret_off));
        }
        // The appended values are generated fact IDs (kind plus hexadecimal digest).
        proof.witness = format!(
            r#"{{"invocation":{},"constructor":"{}","return_value":"{}","returned_binding":"{}"}}"#,
            proof.witness, cid, rid, bid
        );
        if proof.witness.len() > STRING_BOUND {
            return Err((Word::FactoryRequiredParamUnbound, def_off));
        }
    }
    Ok(App {
        startup,
        module_scope: scope,
        binding: bid,
        qualified: format!("{module}.{name}"),
        static_rule,
        constructor: cid,
        factory: Some((fscope, def_id.to_string())),
        return_ref: Some(rid.to_string()),
        declared_bps: BTreeSet::new(),
        targets: Vec::new(),
        declared_unread: Vec::new(),
    })
}

/// Information about a module-level Blueprint construction in the repo.
struct BpInfo {
    binding: String,
    ctor_cid: String,
    ctor_callee_rid: Option<String>,
    def_path: String,
    def_mod: String,
    def_name: String,
    local: bool,
    bp_name: String,
    own_prefix: Option<String>,
    ctor_gap: Option<(Word, Option<Off>)>,
}

/// Inspect a module-level Blueprint construction assignment statement.
fn inspect_blueprint_binding<'a>(
    cx: &Ctx<'a>,
    bid: &str,
    b: &'a Made,
    def_mod: &str,
    local_owner: Option<&str>,
    bp_subclasses: &BTreeSet<String>,
) -> Option<BpInfo> {
    let x = &cx.x;
    if x.s(b, "construct") != Some("assign") {
        return None;
    }
    let stmt_id = x.s(b, "statement")?;
    let stmt = x.by_id(stmt_id)?;
    let direct = match local_owner {
        Some(owner) => x.s(stmt, "owner_definition") == Some(owner)
            && matches!(x.v(stmt, "owner_statement"), Value::Null)
            && x.s(stmt, "body_field") == Some("body"),
        None => cx.top_level(stmt),
    };
    if !direct || x.s(stmt, "statement_class") != Some("Assign")
        || x.s(b, "scope").zip(x.s(b, "name"))
            .and_then(|(scope, name)| cx.binding_count(scope, name)) != Some(1)
    {
        return None;
    }
    let calls: Vec<(&str, &'a Made)> = x
        .of("syn.call")
        .iter()
        .filter(|(_, c)| x.s(c, "statement") == Some(stmt_id))
        .map(|(i, c)| (i.as_str(), *c))
        .collect();
    let &[(cid, c)] = calls.as_slice() else { return None };
    let def_path = x.s(b, "path")?.to_string();
    let def_name = x.s(b, "name")?.to_string();
    let callee_rid = cx.callee_of(c).map(|(i, _)| i.to_string());

    let is_real_bp = cx.callee_outside(c) && cx.callee_resolved(c).is_some_and(|n| BLUEPRINT_CLASS.contains(&n.as_str()));
    let is_subclass = !is_real_bp && is_subclass_ctor_call(cx, c, bp_subclasses);
    if !is_real_bp && !is_subclass {
        return None;
    }
    if is_subclass {
        return Some(BpInfo {
            binding: bid.to_string(),
            ctor_cid: cid.to_string(),
            ctor_callee_rid: callee_rid,
            def_path,
            def_mod: def_mod.to_string(),
            def_name,
            local: local_owner.is_some(),
            bp_name: String::new(),
            own_prefix: None,
            ctor_gap: Some((Word::FactoryBpMutated, off_at(cx, c, x.s(c, "dotted").unwrap_or("Blueprint")))),
        });
    }

    let call_off = off_at(cx, c, x.s(c, "dotted").unwrap_or("Blueprint"));
    if x.b(c, "has_star") != Some(false) || x.b(c, "has_double_star") != Some(false) {
        return Some(BpInfo {
            binding: bid.to_string(),
            ctor_cid: cid.to_string(),
            ctor_callee_rid: callee_rid,
            def_path,
            def_mod: def_mod.to_string(),
            def_name,
            local: local_owner.is_some(),
            bp_name: String::new(),
            own_prefix: None,
            ctor_gap: Some((Word::FactoryUnadmittedRouteOrBpArg, call_off)),
        });
    }
    let args = cx.args(cid);
    let mut pos: Vec<&'a Made> = args.iter().copied().filter(|a| matches!(x.v(a, "keyword"), Value::Null)).collect();
    pos.sort_by_key(|a| x.i(a, "position").unwrap_or(0));

    let mut ctor_gap: Option<(Word, Option<Off>)> = None;
    let mut bp_name = String::new();
    if pos.len() != 2 {
        ctor_gap = Some((Word::FactoryUnadmittedRouteOrBpArg, call_off.clone()));
    } else {
        match cx.str_arg(pos[0]) {
            Some(nm) if !nm.contains('.') && !nm.is_empty() => bp_name = nm,
            Some(nm) if nm.contains('.') => ctor_gap = Some((Word::FactoryDottedNameOrEndpoint, off_at(cx, pos[0], &nm))),
            _ => ctor_gap = Some((Word::FactoryUnadmittedRouteOrBpArg, off_at(cx, pos[0], "name"))),
        }
        if ctor_gap.is_none() && !is_import_name_expr(cx, pos[1]) {
            ctor_gap = Some((Word::FactoryUnadmittedRouteOrBpArg, off_at(cx, pos[1], "import_name")));
        }
    }

    let mut own_prefix: Option<String> = None;
    let mut kw_seen: BTreeSet<&str> = BTreeSet::new();
    for &a in &args {
        let Some(kw) = x.s(a, "keyword") else { continue };
        if !kw_seen.insert(kw) {
            if ctor_gap.is_none() {
                ctor_gap = Some((Word::FactoryUnadmittedRouteOrBpArg, off_at(cx, a, kw)));
            }
            continue;
        }
        match kw {
            "static_folder" | "static_url_path" => {
                if !is_none_arg(cx, a) && ctor_gap.is_none() {
                    ctor_gap = Some((Word::FactoryBpStaticFolder, off_at(cx, a, kw)));
                }
            }
            "subdomain" | "url_defaults" => {
                if !is_none_arg(cx, a) && ctor_gap.is_none() {
                    ctor_gap = Some((Word::FactoryUnadmittedRouteOrBpArg, off_at(cx, a, kw)));
                }
            }
            "url_prefix" => {
                if is_none_arg(cx, a) {
                    own_prefix = None;
                } else if let Some(s) = cx.str_arg(a)
                    && s.starts_with('/')
                {
                    own_prefix = Some(s);
                } else if ctor_gap.is_none() {
                    ctor_gap = Some((Word::FactoryNonLiteralPrefix, off_at(cx, a, kw)));
                }
            }
            "template_folder" | "root_path" | "cli_group" => {
                let ok = arg_value_pn(cx, a).is_some_and(|(ap, an)| {
                    pure_literal_at(cx, ap, an, false, Some(&["str", "none"]))
                });
                if !ok && ctor_gap.is_none() {
                    ctor_gap = Some((Word::FactoryUnadmittedRouteOrBpArg, off_at(cx, a, kw)));
                }
            }
            _ => {
                if ctor_gap.is_none() {
                    ctor_gap = Some((Word::FactoryUnadmittedRouteOrBpArg, off_at(cx, a, kw)));
                }
            }
        }
    }

    Some(BpInfo {
        binding: bid.to_string(),
        ctor_cid: cid.to_string(),
        ctor_callee_rid: callee_rid,
        def_path,
        def_mod: def_mod.to_string(),
        def_name,
        local: local_owner.is_some(),
        bp_name,
        own_prefix,
        ctor_gap,
    })
}

/// Validate HTTP `methods` keyword literal (list/tuple of non-empty ASCII alphabetic strings,
/// uppercased, deduplicated).
pub(super) fn parse_methods_arg<'a>(cx: &Ctx<'a>, arg: &'a Made) -> Option<Vec<String>> {
    let x = &cx.x;
    if x.s(arg, "form") != Some("container_literal") {
        return None;
    }
    let lid = x.s(arg, "literal")?;
    let l = x.by_id(lid)?;
    if !matches!(x.s(l, "literal_type"), Some("list") | Some("tuple"))
        || x.b(l, "all_items_literal") != Some(true)
        || x.b(l, "has_spread") == Some(true)
    {
        return None;
    }
    let mut items: Vec<(i64, String)> = Vec::new();
    for (_, it) in x.of("syn.literal") {
        if x.s(it, "parent") == Some(lid) {
            if x.s(it, "literal_type") != Some("str") {
                return None;
            }
            let m = x.s(it, "value_str")?;
            if m.is_empty() || !m.bytes().all(|c| c.is_ascii_alphabetic()) {
                return None;
            }
            items.push((x.i(it, "index").unwrap_or(0), m.to_ascii_uppercase()));
        }
    }
    items.sort();
    let ms: Vec<String> = items.into_iter().map(|(_, m)| m).collect();
    if ms.is_empty() || x.i(l, "items") != Some(ms.len() as i64) {
        return None;
    }
    let distinct: BTreeSet<&String> = ms.iter().collect();
    if distinct.len() != ms.len() {
        return None;
    }
    Some(ms)
}

/// Validate `@target.route(...)` or `@target.{get,post,put,delete,patch}(...)` decorator args
/// against `factory rules(6)(6a)-(6b)`.
fn validate_route_decorator_call<'a>(
    cx: &Ctx<'a>,
    d: &'a Made,
    last: &str,
    allow_empty_rule: bool,
) -> Result<(String, Vec<String>), (Word, Option<Off>)> {
    let x = &cx.x;
    let d_off = off_at(cx, d, x.s(d, "dotted").unwrap_or(last));
    if x.b(d, "is_call") != Some(true) {
        return Err((Word::FactoryUnadmittedRouteOrBpArg, d_off));
    }
    let (Some(dp), Some(dn)) = (x.s(d, "path"), x.i(d, "node")) else {
        return Err((Word::FactoryUnadmittedRouteOrBpArg, d_off));
    };
    let Some((cid, call)) = cx.call_at(dp, dn) else {
        return Err((Word::FactoryUnadmittedRouteOrBpArg, d_off));
    };
    if x.b(call, "has_star") != Some(false) || x.b(call, "has_double_star") != Some(false) {
        return Err((Word::FactoryUnadmittedRouteOrBpArg, off_at(cx, call, last)));
    }
    let args = cx.args(cid);
    if args.iter().any(|a| x.b(a, "is_star") == Some(true) || x.b(a, "is_double_star") == Some(true)) {
        return Err((Word::FactoryUnadmittedRouteOrBpArg, off_at(cx, call, last)));
    }
    let pos: Vec<&'a Made> = args.iter().copied().filter(|a| matches!(x.v(a, "keyword"), Value::Null)).collect();
    let mut kw_seen: BTreeSet<&str> = BTreeSet::new();
    let mut rule_kw: Option<&'a Made> = None;
    let mut methods_kw: Option<&'a Made> = None;

    for &a in &args {
        let Some(kw) = x.s(a, "keyword") else { continue };
        if !kw_seen.insert(kw) {
            return Err((Word::FactoryUnadmittedRouteOrBpArg, off_at(cx, a, kw)));
        }
        match kw {
            "rule" => rule_kw = Some(a),
            "endpoint" => match cx.str_arg(a) {
                Some(ep) if ep.contains('.') => return Err((Word::FactoryDottedNameOrEndpoint, off_at(cx, a, &ep))),
                Some(ep) if !ep.is_empty() => {}
                _ => return Err((Word::FactoryUnadmittedRouteOrBpArg, off_at(cx, a, "endpoint"))),
            },
            "methods" if last == "route" => methods_kw = Some(a),
            _ => return Err((Word::FactoryUnadmittedRouteOrBpArg, off_at(cx, a, kw))),
        }
    }
    let rule_arg = match (pos.as_slice(), rule_kw) {
        ([a], None) => *a,
        ([], Some(a)) => a,
        _ => return Err((Word::FactoryUnadmittedRouteOrBpArg, off_at(cx, call, last))),
    };
    let Some(rule) = cx.str_arg(rule_arg) else {
        return Err((Word::FactoryUnadmittedRouteOrBpArg, off_at(cx, rule_arg, "rule")));
    };
    if !rule.starts_with('/') && !(allow_empty_rule && rule.is_empty()) {
        return Err((Word::FactoryUnadmittedRouteOrBpArg, off_at(cx, rule_arg, &rule)));
    }
    let methods = if last == "route" {
        match methods_kw {
            None => vec!["GET".to_string()],
            Some(m) => parse_methods_arg(cx, m).ok_or((Word::FactoryUnadmittedRouteOrBpArg, off_at(cx, m, "methods")))?,
        }
    } else {
        vec![last.to_ascii_uppercase()]
    };
    Ok((rule, methods))
}

/// Check if a view function def has any writes to `.methods`, `.required_methods`, or `.provide_automatic_options`.
pub(super) fn view_has_attr_write<'a>(cx: &Ctx<'a>, def: &'a Made) -> Option<Off> {
    let x = &cx.x;
    let (Some(name), Some(scope)) = (x.s(def, "name"), x.s(def, "bound_in")) else { return None };
    let bindings: BTreeSet<&str> = x
        .of("syn.binding")
        .iter()
        .filter(|(_, b)| x.s(b, "scope") == Some(scope) && x.s(b, "name") == Some(name) && x.s(b, "construct") == Some("function_def"))
        .map(|(i, _)| i.as_str())
        .collect();
    let qual = x.s(def, "path").and_then(|p| {
        x.of("pysyn.module_name").iter().find(|(_, m)| x.s(m, "path") == Some(p)).and_then(|(_, m)| x.s(m, "module"))
    }).map(|m| format!("{m}.{name}"));
    for (rid, r) in x.of("syn.reference") {
        if x.s(r, "context") == Some("load") {
            continue;
        }
        let matches_def = cx.site(rid).is_some_and(|bs| {
            x.s(bs, "site").is_some_and(|s| bindings.contains(s))
                || (qual.is_some() && x.s(bs, "qualified") == qual.as_deref())
        });
        if matches_def && matches!(x.s(r, "last"), Some("methods") | Some("required_methods") | Some("provide_automatic_options")) {
            return off_at(cx, r, x.s(r, "dotted").unwrap_or("methods"));
        }
    }
    None
}

/// Resolve an `syn.import` fact to the repository module name(s) it imports, if in the repo.
fn imported_repo_modules<'a>(cx: &Ctx<'a>, imp: &'a Made) -> Vec<String> {
    let x = &cx.x;
    let mut out = Vec::new();
    let Some(path) = x.s(imp, "path") else { return out };
    let cur_mod = x
        .of("pysyn.module_name")
        .iter()
        .find(|(_, m)| x.s(m, "path") == Some(path))
        .and_then(|(_, m)| x.s(m, "module"))
        .unwrap_or("");
    let level = x.i(imp, "level").unwrap_or(0);
    let named = x.s(imp, "module").unwrap_or("");
    let base = if level == 0 {
        named.to_string()
    } else {
        let mut parts: Vec<&str> = cur_mod.split('.').filter(|s| !s.is_empty()).collect();
        if !path.ends_with("/__init__.py") && path != "__init__.py" {
            parts.pop();
        }
        for _ in 1..level {
            if parts.pop().is_none() {
                return out;
            }
        }
        if !named.is_empty() {
            parts.push(named);
        }
        parts.join(".")
    };
    let is_repo = |m: &str| module_scope(cx, m).is_some();
    if !base.is_empty() && is_repo(&base) {
        out.push(base.clone());
    }
    if matches!(x.s(imp, "form"), Some("from_import") | Some("from_import_as"))
        && let Some(imported) = x.s(imp, "imported")
    {
        let sub = if base.is_empty() { imported.to_string() } else { format!("{base}.{imported}") };
        if is_repo(&sub) && !out.contains(&sub) {
            out.push(sub);
        }
    }
    out
}

/// Check factory rules module hygiene on a sent repository module.
fn check_repo_module_clean<'a>(
    cx: &Ctx<'a>,
    mod_name: &str,
    checked_mods: &mut BTreeSet<String>,
    gaps: &mut Vec<(Word, Option<Off>)>,
) {
    if !checked_mods.insert(mod_name.to_string()) {
        return;
    }
    let Some((mpath, mscope)) = module_scope(cx, mod_name) else { return };
    if let Some(off) = module_dunder_issue(cx, &mpath, &mscope) {
        gaps.push((Word::FactoryImportSideEffect, Some(off)));
    }
    for (_, imp) in cx.x.of("syn.import") {
        if cx.x.s(imp, "path") == Some(mpath.as_str()) && cx.x.s(imp, "form") == Some("star") {
            gaps.push((Word::FactoryImportSideEffect, off_at(cx, imp, "*")));
        }
    }
}

/// Validate factory rules `A.config.from_object(X)` where `X` resolves to a repo class (full MRO) or repo module.
fn check_from_object<'a>(
    cx: &Ctx<'a>,
    arg: &'a Made,
    gaps: &mut Vec<(Word, Option<Off>)>,
) {
    let x = &cx.x;
    let a_off = off_at(cx, arg, x.s(arg, "dotted").unwrap_or("from_object"));
    let Some((rid, r)) = arg_value_ref(cx, arg) else {
        gaps.push((Word::FactoryExternalConfigUnread, a_off));
        return;
    };
    let Some(bs) = cx.site(rid) else {
        gaps.push((Word::FactoryExternalConfigUnread, a_off));
        return;
    };
    let target = x.s(bs, "target").unwrap_or("");
    // Case (ii): sent repository module (bare module name only)
    if target == "module_in_input" && x.s(r, "form") == Some("name") && x.i(r, "parts") == Some(1) {
        let Some(q) = cx.resolved(rid, r) else {
            gaps.push((Word::FactoryExternalConfigUnread, a_off));
            return;
        };
        let Some((mpath, mscope)) = module_scope(cx, &q) else {
            gaps.push((Word::FactoryExternalConfigUnread, a_off));
            return;
        };
        if module_dunder_issue(cx, &mpath, &mscope).is_some()
            || x.of("syn.dynamic_site").iter().any(|(_, d)| x.s(d, "path") == Some(mpath.as_str()))
            || x.of("syn.import").iter().any(|(_, i)| x.s(i, "path") == Some(mpath.as_str()) && x.s(i, "form") == Some("star"))
        {
            gaps.push((Word::FactoryExternalConfigUnread, a_off));
            return;
        }
        for (_, b) in x.of("syn.binding") {
            if x.s(b, "scope") != Some(mscope.as_str()) {
                continue;
            }
            let name = x.s(b, "name").unwrap_or("");
            if !is_upper_config_name(name) {
                continue;
            }
            if is_sensitive_config_key(name) {
                gaps.push((Word::FactorySensitiveConfigWrite, off_at(cx, b, name)));
                return;
            }
            if !matches!(x.s(b, "construct"), Some("assign") | Some("import_from")) {
                gaps.push((Word::FactoryExternalConfigUnread, off_at(cx, b, name)));
                return;
            }
        }
        return;
    }

    // Case (i): sent repository class (full MRO inside repo)
    let resolve_class_def = |rid: &str, r: &'a Made| -> Option<(String, &'a Made, String)> {
        let bs = cx.site(rid)?;
        let (c_scope, c_name) = match x.s(bs, "target") {
            Some("binding_in_input") => {
                if x.s(r, "form") != Some("name") || x.i(r, "parts") != Some(1) {
                    return None;
                }
                let b = x.by_id(x.s(bs, "site")?)?;
                if x.s(b, "construct") != Some("class_def") {
                    return None;
                }
                let sc = x.s(b, "scope")?;
                let nm = x.s(b, "name")?;
                if cx.binding_count(sc, nm) != Some(1) {
                    return None;
                }
                (sc.to_string(), nm.to_string())
            }
            Some("attribute_or_submodule") | Some("module_in_input") => {
                if !matches!(x.s(r, "form"), Some("name") | Some("attribute_chain")) {
                    return None;
                }
                let q = cx.resolved(rid, r)?;
                let (m, n) = q.rsplit_once('.')?;
                let (_, sc) = module_scope(cx, m)?;
                if cx.binding_count(&sc, n) != Some(1) {
                    return None;
                }
                (sc, n.to_string())
            }
            _ => return None,
        };
        let (did, d) = x.of("syn.definition").iter().find(|(_, d)| {
            x.s(d, "definition_kind") == Some("class")
                && x.s(d, "bound_in") == Some(c_scope.as_str())
                && x.s(d, "name") == Some(c_name.as_str())
        })?;
        let bid = x.of("syn.binding").iter().find(|(_, b)| {
            x.s(b, "scope") == Some(c_scope.as_str())
                && x.s(b, "name") == Some(c_name.as_str())
                && x.s(b, "construct") == Some("class_def")
        }).map(|(i, _)| i.clone()).unwrap_or_default();
        Some((did.clone(), *d, bid))
    };

    let Some((start_did, start_def, start_bid)) = resolve_class_def(rid, r) else {
        gaps.push((Word::FactoryExternalConfigUnread, a_off));
        return;
    };

    let mut queue: Vec<(String, &'a Made, String)> = vec![(start_did, start_def, start_bid)];
    let mut visited: BTreeSet<String> = BTreeSet::new();
    while let Some((did, cdef, cbid)) = queue.pop() {
        if !visited.insert(did.clone()) {
            continue;
        }
        let Some(cscope) = x.s(cdef, "opens") else {
            gaps.push((Word::FactoryExternalConfigUnread, a_off));
            return;
        };
        let cname = x.s(cdef, "name").unwrap_or("");
        let cmod = x.s(cdef, "path").and_then(|p| {
            x.of("pysyn.module_name").iter().find(|(_, m)| x.s(m, "path") == Some(p)).and_then(|(_, m)| x.s(m, "module"))
        });
        let cqual = cmod.map(|m| format!("{m}.{cname}"));

        // Zero post-definition attribute writes to this class anywhere in the repo
        let mutated = x.of("syn.reference").iter().any(|(rrid, rr)| {
            x.s(rr, "context") != Some("load")
                && x.i(rr, "parts").is_some_and(|p| p >= 2)
                && cx.site(rrid).is_some_and(|s| {
                    (!cbid.is_empty() && x.s(s, "site") == Some(cbid.as_str()))
                        || (cqual.is_some() && x.s(s, "qualified") == cqual.as_deref())
                })
        });
        if mutated {
            gaps.push((Word::FactoryExternalConfigUnread, off_at(cx, cdef, cname)));
            return;
        }

        // Check all bindings in the class body
        for (_, b) in x.of("syn.binding") {
            if x.s(b, "scope") != Some(cscope) {
                continue;
            }
            let bn = x.s(b, "name").unwrap_or("");
            if matches!(bn, "__getattr__" | "__dir__") {
                gaps.push((Word::FactoryExternalConfigUnread, off_at(cx, b, bn)));
                return;
            }
            if !is_upper_config_name(bn) {
                continue;
            }
            if is_sensitive_config_key(bn) {
                gaps.push((Word::FactorySensitiveConfigWrite, off_at(cx, b, bn)));
                return;
            }
            if x.s(b, "construct") != Some("assign") || x.b(b, "decorated") == Some(true) {
                gaps.push((Word::FactoryExternalConfigUnread, off_at(cx, b, bn)));
                return;
            }
            let st_ok = x.s(b, "statement").and_then(|s| x.by_id(s)).is_some_and(|st| {
                let Some(pl) = cx.place(st) else { return false };
                !x.of("syn.call").iter().any(|(_, c)| cx.inside(c, &pl))
            });
            if !st_ok {
                gaps.push((Word::FactoryExternalConfigUnread, off_at(cx, b, bn)));
                return;
            }
        }

        // Walk all bases of this class
        for (_, cb) in x.of("syn.class_base") {
            if x.s(cb, "class") != Some(did.as_str()) {
                continue;
            }
            if x.b(cb, "is_keyword") == Some(true) {
                gaps.push((Word::FactoryExternalConfigUnread, off_at(cx, cb, x.s(cb, "keyword").unwrap_or("metaclass"))));
                return;
            }
            let (Some(bp), Some(bn)) = (x.s(cb, "path"), x.i(cb, "node")) else {
                gaps.push((Word::FactoryExternalConfigUnread, a_off));
                return;
            };
            let Some((brid, br)) = x.of("syn.reference").iter().find(|(_, r)| x.s(r, "path") == Some(bp) && x.i(r, "node") == Some(bn)) else {
                gaps.push((Word::FactoryExternalConfigUnread, off_at(cx, cb, "base")));
                return;
            };
            if cx.site(brid).is_some_and(|s| x.s(s, "target") == Some("builtin_name") && x.s(s, "name") == Some("object")) {
                continue;
            }
            match resolve_class_def(brid, br) {
                Some(parent) => queue.push(parent),
                None => {
                    gaps.push((Word::FactoryExternalConfigUnread, off_at(cx, cb, x.s(cb, "dotted").unwrap_or("base"))));
                    return;
                }
            }
        }
    }
}

/// Resolve an external call `c` receiving the application object to `(package, class_or_qual, full_qual, method, is_simple_two_part)`.
fn resolve_external_call<'a>(cx: &Ctx<'a>, c: &'a Made) -> Option<(String, String, String, Option<String>, bool)> {
    let x = &cx.x;
    let top = |q: &str| q.split('.').next().unwrap_or("").to_string();
    if let Some((rid, r)) = cx.callee_of(c) {
        let bs = cx.site(rid)?;
        let target = x.s(bs, "target")?;
        if target == "outside_input" {
            let q = cx.resolved(rid, r)?;
            let pkg = top(&q);
            if pkg == "flask" || pkg == "werkzeug" {
                return Some((pkg, q.clone(), q, x.s(r, "last").map(str::to_string), x.i(r, "parts") == Some(1)));
            }
            if x.i(r, "parts") == Some(1) {
                return Some((pkg, q.clone(), q, Some("__init__".to_string()), true));
            }
            let cls = q.rsplit_once('.').map(|(h, _)| h.to_string()).unwrap_or_else(|| q.clone());
            let meth = x.s(r, "last").map(str::to_string);
            return Some((pkg, cls, q, meth, x.i(r, "parts") == Some(2)));
        }
        if matches!(target, "binding_in_input" | "attribute_or_submodule")
            && x.s(r, "form") == Some("attribute_chain")
            && x.i(r, "parts").is_some_and(|n| n >= 2)
        {
            let (stmt_id, root_once) = if target == "binding_in_input" {
                let b = x.by_id(x.s(bs, "site")?)?;
                let sc = x.s(b, "scope")?;
                let nm = x.s(b, "name")?;
                if x.s(b, "construct") != Some("assign") {
                    return None;
                }
                (x.s(b, "statement")?.to_string(), cx.binding_count(sc, nm) == Some(1))
            } else {
                let q = x.s(bs, "qualified")?;
                let (m, n) = q.rsplit_once('.')?;
                let chain = exported(cx, m, n)?;
                let (fm, fnm) = chain.last()?;
                let (_, sc) = module_scope(cx, fm)?;
                let ab = x.of("syn.binding").iter().find(|(_, ab)| {
                    x.s(ab, "scope") == Some(sc.as_str())
                        && x.s(ab, "name") == Some(fnm.as_str())
                        && x.s(ab, "construct") == Some("assign")
                })?.1;
                (x.s(ab, "statement")?.to_string(), cx.binding_count(&sc, fnm) == Some(1))
            };
            if !root_once {
                return None;
            }
            // Require `stmt` to be a single-target plain `Assign`/`AnnAssign` whose direct RHS value
            // expression is itself a `syn.call` (never a subexpression inside a tuple/IfExp/wrapper).
            let stmt = x.by_id(&stmt_id)?;
            if !matches!(x.s(stmt, "statement_class"), Some("Assign") | Some("AnnAssign")) {
                return None;
            }
            if x.of("syn.binding").iter().filter(|(_, bb)| x.s(bb, "statement") == Some(stmt_id.as_str())).count() != 1 {
                return None;
            }
            let (sp, snode) = (x.s(stmt, "path")?, x.i(stmt, "node")?);
            let rhs_encl: Vec<&Made> = x
                .of("syn.enclosure")
                .iter()
                .filter(|(_, e)| {
                    x.s(e, "path") == Some(sp)
                        && x.i(e, "distance") == Some(1)
                        && matches!(x.s(e, "ancestor_class"), Some("Assign") | Some("AnnAssign"))
                        && x.s(e, "role") == Some("value")
                        && x.s(e, "ancestor")
                            .and_then(|a| x.by_id(a))
                            .is_some_and(|a| x.s(a, "path") == Some(sp) && x.i(a, "node") == Some(snode))
                })
                .map(|(_, e)| *e)
                .collect();
            let &[re] = rhs_encl.as_slice() else {
                return None;
            };
            let rhs_node = x.i(re, "node")?;
            let (_, inner) = x
                .of("syn.call")
                .iter()
                .find(|(_, k)| x.s(k, "path") == Some(sp) && x.i(k, "node") == Some(rhs_node))?;
            if !cx.callee_outside(inner) {
                return None;
            }
            let iq = cx.callee_resolved(inner)?;
            let pkg = top(&iq);
            let meth = x.s(r, "last").map(str::to_string);
            let full = match &meth {
                Some(m) => format!("{iq}.{m}"),
                None => iq.clone(),
            };
            return Some((pkg, iq, full, meth, x.i(r, "parts") == Some(2)));
        }
        return None;
    }
    // Method on a direct call result: `DemoInert().init_app(app)` via exact `Call -> func(Attribute) -> value(Call)`.
    if x.s(c, "receiver_form") == Some("call") {
        let (cp, cnode) = (x.s(c, "path")?, x.i(c, "node")?);
        let func_encl: Vec<&Made> = x
            .of("syn.enclosure")
            .iter()
            .filter(|(_, e)| {
                x.s(e, "path") == Some(cp)
                    && x.i(e, "distance") == Some(1)
                    && x.s(e, "ancestor_class") == Some("Call")
                    && x.s(e, "role") == Some("func")
                    && x.s(e, "ancestor")
                        .and_then(|a| x.by_id(a))
                        .is_some_and(|a| x.s(a, "path") == Some(cp) && x.i(a, "node") == Some(cnode))
            })
            .map(|(_, e)| *e)
            .collect();
        let &[fe] = func_encl.as_slice() else {
            return None;
        };
        let attr_node = x.i(fe, "node")?;
        let val_encl: Vec<&Made> = x
            .of("syn.enclosure")
            .iter()
            .filter(|(_, e)| {
                x.s(e, "path") == Some(cp)
                    && x.i(e, "distance") == Some(1)
                    && x.s(e, "ancestor_class") == Some("Attribute")
                    && x.s(e, "role") == Some("value")
                    && x.s(e, "ancestor")
                        .and_then(|a| x.by_id(a))
                        .is_some_and(|a| x.s(a, "path") == Some(cp) && x.i(a, "node") == Some(attr_node))
            })
            .map(|(_, e)| *e)
            .collect();
        let &[ve] = val_encl.as_slice() else {
            return None;
        };
        let recv_node = x.i(ve, "node")?;
        let (_, inner) = x
            .of("syn.call")
            .iter()
            .find(|(_, k)| x.s(k, "path") == Some(cp) && x.i(k, "node") == Some(recv_node) && !std::ptr::eq(*k, c))?;
        if !cx.callee_outside(inner) {
            return None;
        }
        let iq = cx.callee_resolved(inner)?;
        let pkg = top(&iq);
        let meth = x.s(c, "attr").map(str::to_string);
        let full = match &meth {
            Some(m) => format!("{iq}.{m}"),
            None => iq.clone(),
        };
        return Some((pkg, iq, full, meth, true));
    }
    None
}

/// Check if `decl.libraries` pins `pkg` with a non-empty `version` and non-empty `lock_locator`.
fn pinned_library_version(decl: &[(String, Value)], pkg: &str) -> Option<String> {
    let Value::Arr(items) = json::get(decl, "libraries")? else { return None };
    for it in items {
        let Value::Obj(o) = it else { continue };
        let (Some(Value::Str(n)), Some(Value::Str(v)), Some(Value::Str(loc))) = (
            json::get(o, "name"),
            json::get(o, "version"),
            json::get(o, "lock_locator"),
        ) else {
            continue;
        };
        if n == pkg && !v.is_empty() && !loc.is_empty() {
            return Some(v.clone());
        }
    }
    None
}

/// Resolve a factory rules repository-internal helper call `H(holder)` or `M.H(holder)`.
/// Returns `Some((param_binding, helper_opens, helper_def_id, helper_module_name))` if valid.
fn resolve_repo_helper<'a>(cx: &Ctx<'a>, c: &'a Made, args: &[&'a Made]) -> Option<(String, String, String, String)> {
    let x = &cx.x;
    let &[a] = args else { return None };
    if !matches!(x.v(a, "keyword"), Value::Null) || x.s(a, "form") != Some("name") {
        return None;
    }
    let (rid, r) = cx.callee_of(c)?;
    let parts = x.i(r, "parts")?;
    if !matches!(parts, 1 | 2) {
        return None;
    }
    let bs = cx.site(rid)?;
    let (mod_name, scope, name) = match (parts, x.s(bs, "target")) {
        (1, Some("binding_in_input")) => {
            let b = x.by_id(x.s(bs, "site")?)?;
            if x.s(b, "construct") != Some("function_def") {
                return None;
            }
            let sc = x.s(b, "scope")?;
            if !x.by_id(sc).is_some_and(|s| x.s(s, "scope_kind") == Some("module")) {
                return None;
            }
            let p = x.s(b, "path")?;
            let m = x.of("pysyn.module_name").iter().find(|(_, mn)| x.s(mn, "path") == Some(p)).and_then(|(_, mn)| x.s(mn, "module"))?;
            (m.to_string(), sc.to_string(), x.s(b, "name")?.to_string())
        }
        (1, Some("attribute_or_submodule")) => {
            let (m, n) = x.s(bs, "qualified")?.rsplit_once('.')?;
            let chain = exported(cx, m, n)?;
            let (fm, fname) = chain.last()?;
            let (_, sc) = module_scope(cx, fm)?;
            (fm.clone(), sc, fname.clone())
        }
        (2, Some("module_in_input") | Some("attribute_or_submodule")) => {
            let q = cx.resolved(rid, r)?;
            let (m, n) = q.rsplit_once('.')?;
            // M must be a sent repository module (never a class/instance)
            let (_, sc) = module_scope(cx, m)?;
            let chain = exported(cx, m, n)?;
            let (fm, fname) = chain.last()?;
            let (_, fsc) = module_scope(cx, fm)?;
            let _ = sc;
            (fm.clone(), fsc, fname.clone())
        }
        _ => return None,
    };

    if cx.binding_count(&scope, &name) != Some(1) {
        return None;
    }
    let (def_id, def) = x
        .of("syn.definition")
        .iter()
        .find(|(_, d)| x.s(d, "name") == Some(name.as_str()) && x.s(d, "bound_in") == Some(scope.as_str()))?;
    let top = x.s(def, "path").zip(x.i(def, "node")).and_then(|(p, n)| cx.statement_at(p, n)).is_some_and(|(_, s)| cx.top_level(s));
    let decorated = x.of("syn.decorator").iter().any(|(_, d)| x.s(d, "definition") == Some(def_id.as_str()));
    if x.s(def, "definition_kind") != Some("function")
        || x.s(def, "written_in") != Some(scope.as_str())
        || !top
        || decorated
        || x.b(def, "is_async") != Some(false)
        || x.b(def, "is_generator") != Some(false)
    {
        return None;
    }
    let params: Vec<&'a Made> = x
        .of("syn.parameter")
        .iter()
        .filter(|(_, p)| x.s(p, "definition") == Some(def_id.as_str()))
        .map(|(_, p)| *p)
        .collect();
    let &[prm] = params.as_slice() else { return None };
    if x.s(prm, "parameter_kind") != Some("positional_or_keyword")
        || x.i(prm, "index") != Some(0)
        || x.b(prm, "has_default") != Some(false)
    {
        return None;
    }
    let opens = x.s(def, "opens")?;
    let pname = x.s(prm, "name")?;
    if cx.binding_count(opens, pname) != Some(1) {
        return None;
    }
    let (pb, _) = x
        .of("syn.binding")
        .iter()
        .find(|(_, b)| x.s(b, "scope") == Some(opens) && x.s(b, "name") == Some(pname) && x.s(b, "construct") == Some("parameter"))?;
    Some((pb.clone(), opens.to_string(), def_id.clone(), mod_name))
}

/// A conditional helper is inert only when its resolved implementation is precisely a pass.
fn passive_init(cx: &Ctx, cid: &str, call: &Made) -> bool {
    let x = &cx.x;
    if x.s(call, "dotted").and_then(|n| n.rsplit('.').next()) != Some("init_app")
        || x.i(call, "positional") != Some(1) || x.i(call, "keywords") != Some(0)
        || x.b(call, "has_star") != Some(false) || x.b(call, "has_double_star") != Some(false)
    { return false; }
    let Some((_, _, def, _)) = resolve_repo_helper(cx, call, &cx.args(cid)) else { return false };
    let mut body = x.of("syn.statement").iter().filter(|(_, f)| x.s(f, "owner_definition") == Some(def.as_str()));
    matches!((body.next(), body.next()), (Some((_, statement)), None) if x.s(statement, "statement_class") == Some("Pass"))
}

/// Resolve a view_func argument of `add_url_rule` / `route(...)(fn)` to a repo `def`.
fn resolve_view_def<'a>(cx: &Ctx<'a>, arg: &'a Made) -> Option<(String, &'a Made, String)> {
    let x = &cx.x;
    let (rid, r) = arg_value_ref(cx, arg)?;
    let bs = cx.site(rid)?;
    let (def_id, def) = match x.s(bs, "target") {
        Some("binding_in_input") => {
            if x.s(r, "form") != Some("name") || x.i(r, "parts") != Some(1) {
                return None;
            }
            let b = x.by_id(x.s(bs, "site")?)?;
            if x.s(b, "construct") != Some("function_def") {
                return None;
            }
            let sc = x.s(b, "scope")?;
            let nm = x.s(b, "name")?;
            if cx.binding_count(sc, nm) != Some(1) {
                return None;
            }
            x.of("syn.definition").iter().find(|(_, d)| {
                x.s(d, "definition_kind") == Some("function")
                    && x.s(d, "bound_in") == Some(sc)
                    && x.s(d, "name") == Some(nm)
            })?
        }
        Some("attribute_or_submodule") | Some("module_in_input") => {
            if !matches!(x.s(r, "form"), Some("name") | Some("attribute_chain")) {
                return None;
            }
            let q = cx.resolved(rid, r)?;
            let (m, n) = q.rsplit_once('.')?;
            // Immediate parent `m` must be an input module, never a function/object attribute chain.
            module_scope(cx, m)?;
            let chain = exported(cx, m, n)?;
            let (fm, fname) = chain.last()?;
            let (_, sc) = module_scope(cx, fm)?;
            if cx.binding_count(&sc, fname) != Some(1) {
                return None;
            }
            x.of("syn.definition").iter().find(|(_, d)| {
                x.s(d, "definition_kind") == Some("function")
                    && x.s(d, "bound_in") == Some(sc.as_str())
                    && x.s(d, "name") == Some(fname.as_str())
            })?
        }
        _ => return None,
    };
    if x.b(def, "is_async") != Some(false) || x.b(def, "is_generator") != Some(false) {
        return None;
    }
    Some((def_id.clone(), *def, rid.to_string()))
}

struct Analyzer<'a, 'b> {
    input: &'b PyInput,
    cx: &'b Ctx<'a>,
    decl: &'b [(String, Value)],
    app: &'b App,
    setup_statement: Option<String>,
    active: ActiveTable,
    inert: Vec<InertRow>,
    reserved_attrs: BTreeSet<String>,
    sink_names: BTreeSet<String>,
    flask_subclasses: BTreeSet<String>,
    all_bps: Vec<BpInfo>,
    first_bp_by_binding: BTreeMap<&'b str, usize>,
    all_bp_qualified: BTreeMap<String, usize>,
    checked_mods: BTreeSet<String>,
    visited_helpers: BTreeSet<String>,
    registered_bp_bids: BTreeSet<String>,
    registered_bp_names: BTreeSet<String>,
    /// Tracks `(holder_scope, bp_binding) -> reg_line` to detect late setup in factory/helper after `register_blueprint`.
    reg_places: Vec<(String, String, i64)>,
    targets: Vec<Target>,
    direct_regs: Vec<DirectReg<'a>>,
    direct_view_defs: BTreeSet<String>,
    direct_view_refs: BTreeSet<String>,
    read_refs: BTreeSet<String>,
    admitted_bp_ctors: BTreeSet<String>,
    admitted_reg_bp_calls: BTreeSet<String>,
    gaps: Vec<(Word, Option<Off>)>,
    b3_calls: Vec<B3Call>,
    session_key_sites: Vec<crate::flask::AssumedSite>,
    session_config_calls: BTreeSet<String>,
}

impl<'a, 'b> Analyzer<'a, 'b> {
    fn refers_to_any_bp(&self, rid: &str, r: &'a Made) -> Option<usize> {
        let cx = self.cx;
        let x = &cx.x;
        if let Some(site) = cx.site(rid).and_then(|bs| x.s(bs, "site"))
            && let Some(&idx) = self.first_bp_by_binding.get(site)
        {
            return Some(idx);
        }
        if let Some(q) = cx.resolved(rid, r) {
            let dotted = x.s(r, "dotted").unwrap_or("");
            let root = x.s(r, "root").unwrap_or("");
            let head = q.strip_suffix(dotted.strip_prefix(root).unwrap_or("")).unwrap_or(&q);
            if let Some(&idx) = self.all_bp_qualified.get(head) {
                return Some(idx);
            }
            if let Some(&idx) = self.all_bp_qualified.get(&q) {
                return Some(idx);
            }
        }
        None
    }

    /// Check `factory hygiene` across all references/calls inside `region` (excluding `exempt_rids` and `exempt_cids`).
    /// Admitted read-only forms on `holder` (`holder.debug`, `holder.testing`, `holder.instance_path`,
    /// `holder.root_path`, `holder.config[str_lit]`, `holder.config.get(str_lit[, default])`) are added to `read_refs`.
    fn check_hygiene(
        &mut self,
        region: &Place,
        holder_binding: &str,
        exempt_rids: &BTreeSet<String>,
        exempt_cids: &BTreeSet<String>,
    ) {
        let cx = self.cx;
        let x = &cx.x;
        // 4. Zero walrus escape binding A or B (ordinary local walrus not touching holder or blueprint is admitted)
        let holder_name = x.by_id(holder_binding).and_then(|hb| x.s(hb, "name"));
        for (_, b) in x.of("syn.binding") {
            if x.s(b, "construct") != Some("named_expression") || !cx.inside(b, region) {
                continue;
            }
            let touches_app_or_bp = if holder_name.is_some() && x.s(b, "name") == holder_name {
                true
            } else if let (Some(bp), Some(bnode)) = (x.s(b, "path"), x.i(b, "node")) {
                // For `named_expression`, pysyn binds on the `NamedExpr` node itself (`binding_forms.rs`).
                let ne_place = x
                    .of("syn.node")
                    .iter()
                    .find(|(_, nd)| x.s(nd, "path") == Some(bp) && x.i(nd, "node") == Some(bnode))
                    .and_then(|(_, nd)| cx.place(nd));
                match ne_place {
                    Some(npl) => x.of("syn.reference").iter().any(|(rrid, rr)| {
                        cx.inside(rr, &npl)
                            && (is_holder_ref(cx, rrid, holder_binding) || self.refers_to_any_bp(rrid, rr).is_some())
                    }),
                    None => true,
                }
            } else {
                true
            };
            if touches_app_or_bp {
                self.gaps.push((Word::FactoryAppEscape, off_at(cx, b, x.s(b, "name").unwrap_or(":="))));
            }
        }
        // Check calls inside region for Flask construction or sink calls
        for (cid, c) in x.of("syn.call") {
            if exempt_cids.contains(cid) || !cx.inside(c, region) {
                continue;
            }
            if is_flask_ctor_call(cx, c, &self.flask_subclasses) {
                self.gaps.push((Word::FactoryMultipleApps, off_at(cx, c, x.s(c, "dotted").unwrap_or("Flask"))));
                continue;
            }
            // Check `holder.config.get(str_lit[, default])`
            if let Some((crid, cr)) = cx.callee_of(c)
                && is_holder_ref(cx, crid, holder_binding)
                && x.i(cr, "parts") == Some(3)
                && x.s(cr, "dotted").is_some_and(|d| d.ends_with(".config.get"))
            {
                let args = cx.args(cid);
                let ok = x.b(c, "has_star") == Some(false)
                    && x.b(c, "has_double_star") == Some(false)
                    && matches!(x.i(c, "positional"), Some(1) | Some(2))
                    && x.i(c, "keywords") == Some(0)
                    && args.iter().copied().find(|a| x.i(a, "position") == Some(0)).and_then(|a| cx.str_arg(a)).is_some();
                if ok {
                    self.read_refs.insert(crid.to_string());
                    continue;
                }
                self.gaps.push((Word::FactoryAppEscape, off_at(cx, c, x.s(c, "dotted").unwrap_or("config.get"))));
                continue;
            }
            // Check any sink call by name on an attribute chain
            if let Some(attr) = x.s(c, "attr")
                && attr != "get"
                && self.sink_names.contains(attr)
            {
                self.gaps.push((Word::FactoryAppEscape, off_at(cx, c, x.s(c, "dotted").unwrap_or(attr))));
            }
        }
        // Check all references inside region
        for (rid, r) in x.of("syn.reference") {
            if exempt_rids.contains(rid) || !cx.inside(r, region) {
                continue;
            }
            if is_holder_ref(cx, rid, holder_binding) {
                if self.read_refs.contains(rid) {
                    continue;
                }
                // Only load of the 6 closed read-only scalar forms is admitted
                if x.s(r, "context") != Some("load") {
                    self.gaps.push((Word::FactoryAppEscape, off_at(cx, r, x.s(r, "dotted").unwrap_or("app"))));
                    continue;
                }
                let form = x.s(r, "form").unwrap_or("");
                let parts = x.i(r, "parts").unwrap_or(0);
                let last = x.s(r, "last").unwrap_or("");
                let admitted_scalar = (form == "attribute_chain"
                    && parts == 2
                    && matches!(last, "debug" | "testing" | "instance_path" | "root_path"))
                    || (form == "subscript_on_chain"
                        && parts == 2
                        && last == "config"
                        && x.s(r, "key_str").is_some());
                if admitted_scalar {
                    self.read_refs.insert(rid.clone());
                } else {
                    self.gaps.push((Word::FactoryAppEscape, off_at(cx, r, x.s(r, "dotted").unwrap_or("app"))));
                }
                continue;
            }
            if let Some(bp_idx) = self.refers_to_any_bp(rid, r) {
                let bp_name = self.all_bps[bp_idx].def_name.clone();
                self.gaps.push((Word::FactoryBpMutated, off_at(cx, r, &bp_name)));
            }
        }
    }

    fn walk_body(
        &mut self,
        holder_binding: &str,
        scope: &str,
        owner_def: &str,
        owner_stmt: Option<&str>,
        body_field: &str,
        depth: usize,
        in_cf: bool,
        app_ctor_stmt: Option<&str>,
        return_stmt: Option<&str>,
    ) {
        let cx = self.cx;
        let x = &cx.x;
        let mut stmts: Vec<(&'b str, &'a Made)> = x
            .of("syn.statement")
            .iter()
            .filter(|(_, s)| {
                x.s(s, "body_field") == Some(body_field)
                    && match owner_stmt {
                        None => matches!(x.v(s, "owner_statement"), Value::Null) && x.s(s, "owner_definition") == Some(owner_def),
                        Some(os) => x.s(s, "owner_statement") == Some(os),
                    }
            })
            .map(|(i, s)| (i.as_str(), *s))
            .collect();
        stmts.sort_by_key(|(_, s)| x.i(s, "index").unwrap_or(0));

        let mut seen_ctor = app_ctor_stmt.is_none();
        for (idx, &(sid, st)) in stmts.iter().enumerate() {
            if app_ctor_stmt == Some(sid) {
                seen_ctor = true;
                continue;
            }
            if return_stmt == Some(sid) {
                // Record the return A load ref as read
                if let Some(pl) = cx.place(st) {
                    for (rid, r) in x.of("syn.reference") {
                        if cx.inside(r, &pl) && is_holder_ref(cx, rid, holder_binding) {
                            self.read_refs.insert(rid.clone());
                        }
                    }
                }
                continue;
            }
            let sclass = x.s(st, "statement_class").unwrap_or("");
            let Some(pl) = cx.place(st) else {
                self.gaps.push((Word::FactoryStatementOutsideList, None));
                continue;
            };
            // Statements referencing A may appear only after `A = Flask(...)`
            if !seen_ctor {
                let touches_holder = x.of("syn.reference").iter().any(|(rid, r)| {
                    cx.inside(r, &pl) && is_holder_ref(cx, rid, holder_binding)
                });
                if touches_holder {
                    self.gaps.push((Word::FactoryStatementOutsideList, off_at(cx, st, sclass)));
                    continue;
                }
            }

            // The setup reader proved this entire, unconditional statement on the selected app.
            if seen_ctor && depth == 0 && !in_cf && self.setup_statement.as_deref() == Some(sid) {
                continue;
            }
            match sclass {
                "Pass" => {}
                "Global" | "Nonlocal" => {
                    self.gaps.push((Word::FactoryHelperDiamondOrGlobal, off_at(cx, st, sclass)));
                }
                "With" | "AsyncWith" => {
                    self.gaps.push((Word::FactoryWithAppContextUnread, off_at(cx, st, sclass)));
                }
                "Import" | "ImportFrom" => {
                    if in_cf {
                        self.gaps.push((Word::FactoryConditionalImportOrHook, off_at(cx, st, sclass)));
                        continue;
                    }
                    for (_, imp) in x.of("syn.import") {
                        if !cx.inside(imp, &pl) {
                            continue;
                        }
                        if x.s(imp, "form") == Some("star") {
                            self.gaps.push((Word::FactoryImportSideEffect, off_at(cx, imp, "*")));
                            continue;
                        }
                        for m in imported_repo_modules(cx, imp) {
                            check_repo_module_clean(cx, &m, &mut self.checked_mods, &mut self.gaps);
                        }
                    }
                }
                "Return" => {
                    // In helpers (depth > 0), optional `return` or `return None` ONLY as last top-level statement
                    if depth > 0 && !in_cf && x.b(st, "is_last") == Some(true) {
                        let exit = x.of("syn.exit").iter().find(|(_, e)| x.s(e, "statement") == Some(sid)).map(|(_, e)| *e);
                        let no_val = exit.is_none_or(|e| matches!(x.v(e, "value_form"), Value::Null));
                        let none_lit = x.of("syn.reference").iter().all(|(_, r)| !cx.inside(r, &pl))
                            && x.of("syn.call").iter().all(|(_, c)| !cx.inside(c, &pl))
                            && x.of("syn.literal").iter().any(|(_, l)| cx.inside(l, &pl) && x.s(l, "literal_type") == Some("none"));
                        if no_val || none_lit {
                            continue;
                        }
                    }
                    self.gaps.push((Word::FactoryReturnUnbound, off_at(cx, st, "return")));
                }
                "If" | "For" => {
                    self.handle_control_flow(holder_binding, scope, owner_def, sid, st, &pl, sclass, depth);
                }
                "FunctionDef" => {
                    self.handle_nested_def(holder_binding, scope, sid, st, &pl, in_cf);
                }
                "Assign" => {
                    self.handle_assign(holder_binding, sid, st, &pl);
                }
                "Expr" => {
                    // factory rules(1): Docstring (`str` constant as first statement of body)
                    if !in_cf && idx == 0 {
                        let is_doc = x.of("syn.literal").iter().any(|(_, l)| {
                            matches!(x.v(l, "parent"), Value::Null)
                                && x.s(l, "literal_type") == Some("str")
                                && cx.place(l).as_ref() == Some(&pl)
                        }) && !x.of("syn.call").iter().any(|(_, c)| cx.inside(c, &pl))
                            && !x.of("syn.reference").iter().any(|(_, r)| cx.inside(r, &pl));
                        if is_doc {
                            continue;
                        }
                    }
                    self.handle_expr(holder_binding, scope, sid, st, &pl, depth, in_cf);
                }
                "AugAssign" | "Delete" => {
                    let touches_holder = x.of("syn.reference").iter().any(|(rid, r)| {
                        cx.inside(r, &pl) && is_holder_ref(cx, rid, holder_binding)
                    });
                    if touches_holder {
                        self.gaps.push((Word::FactoryAppEscape, off_at(cx, st, sclass)));
                    } else {
                        self.gaps.push((Word::FactoryStatementOutsideList, off_at(cx, st, sclass)));
                    }
                }
                _ => {
                    self.gaps.push((Word::FactoryStatementOutsideList, off_at(cx, st, sclass)));
                }
            }
        }
    }

    fn handle_control_flow(
        &mut self,
        holder_binding: &str,
        scope: &str,
        owner_def: &str,
        sid: &str,
        st: &'a Made,
        pl: &Place,
        sclass: &str,
        depth: usize,
    ) {
        let cx = self.cx;
        let x = &cx.x;
        // Header region: within `st` and strictly before the first body statement
        let first_body = x
            .of("syn.statement")
            .iter()
            .filter(|(_, c)| x.s(c, "owner_statement") == Some(sid) && x.s(c, "body_field") == Some("body"))
            .min_by_key(|(_, c)| x.i(c, "index").unwrap_or(0))
            .and_then(|(_, c)| Some((x.i(c, "line")?, x.i(c, "col")?)));
        if let Some((fl, fc)) = first_body {
            let header = (pl.0.clone(), pl.1, pl.2, fl, fc);
            // For `for target in iter:`, make sure loop target is not `holder` or a `Blueprint`
            let mut exempt_rids = BTreeSet::new();
            if sclass == "For" {
                for (rid, r) in x.of("syn.reference") {
                    if cx.inside(r, &header) && x.s(r, "context") == Some("store") {
                        if is_holder_ref(cx, rid, holder_binding) {
                            self.gaps.push((Word::FactoryAppEscape, off_at(cx, r, x.s(r, "dotted").unwrap_or("app"))));
                        } else {
                            exempt_rids.insert(rid.clone());
                        }
                    }
                }
            }
            self.check_hygiene(&header, holder_binding, &exempt_rids, &BTreeSet::new());
        } else {
            self.gaps.push((Word::FactoryStatementOutsideList, off_at(cx, st, sclass)));
            return;
        }
        self.walk_body(holder_binding, scope, owner_def, Some(sid), "body", depth, true, None, None);
        self.walk_body(holder_binding, scope, owner_def, Some(sid), "orelse", depth, true, None, None);
    }

    fn handle_nested_def(
        &mut self,
        holder_binding: &str,
        scope: &str,
        _sid: &str,
        st: &'a Made,
        _pl: &Place,
        in_cf: bool,
    ) {
        let cx = self.cx;
        let x = &cx.x;
        let (Some(sp), Some(sn)) = (x.s(st, "path"), x.i(st, "node")) else {
            self.gaps.push((Word::FactoryStatementOutsideList, off_at(cx, st, "def")));
            return;
        };
        let Some((did, def)) = x.of("syn.definition").iter().find(|(_, d)| x.s(d, "path") == Some(sp) && x.i(d, "node") == Some(sn)) else {
            self.gaps.push((Word::FactoryStatementOutsideList, off_at(cx, st, "def")));
            return;
        };
        let def = *def;
        let mut decs: Vec<&'a Made> = x
            .of("syn.decorator")
            .iter()
            .filter(|(_, d)| x.s(d, "definition") == Some(did.as_str()))
            .map(|(_, d)| *d)
            .collect();
        decs.sort_by_key(|d| x.i(d, "index").unwrap_or(0));

        // Check if any decorator is on a registered Blueprint (WF-28: late route/hook inside factory!)
        for &d in &decs {
            let Some(key) = x.s(d, "path").zip(x.i(d, "line")).zip(x.i(d, "col")).zip(x.s(d, "dotted")).map(|(((p, l), c), dt)| (p.to_string(), l, c, dt.to_string())) else {
                continue;
            };
            if let Some(&r) = cx.callee.get(&key)
                && let Some(rid) = cx.rid_of.get(&(r as *const Made as usize))
                && let Some(bp_idx) = self.refers_to_any_bp(rid, r)
            {
                let bp_binding = self.all_bps[bp_idx].binding.clone();
                let dline = x.i(d, "line").unwrap_or(0);
                let after_reg = self.reg_places.iter().any(|(sc, b, l)| sc == scope && *b == bp_binding && dline > *l);
                let bp = &self.all_bps[bp_idx];
                let last = x.s(d, "last").unwrap_or("");
                let constructor_before = x.by_id(&bp.ctor_cid).and_then(|c| x.i(c, "line"))
                    .is_some_and(|line| line < dline);
                if after_reg || self.registered_bp_bids.contains(&bp_binding) {
                    self.gaps.push((Word::FactorySetupAfterRegistration, off_at(cx, d, last)));
                } else if bp.local && constructor_before && !in_cf && decs.len() == 1
                    && x.i(d, "parts") == Some(2)
                    && self.app.factory.as_ref().is_some_and(|(_, owner)| cx.local_blueprint_view(def, scope, owner))
                    && x.b(def, "is_async") == Some(false) && x.b(def, "is_generator") == Some(false)
                    && super::operative_gate::definition_has_inert_signature(cx, self.input, def, last == "before_request")
                {
                    if SIX.contains(&last) {
                        match validate_route_decorator_call(cx, d, last, false) {
                            Ok(_) if view_has_attr_write(cx, def).is_none() => {
                                self.read_refs.insert(rid.clone());
                            }
                            Ok(_) => self.gaps.push((Word::FactoryBpMutated, off_at(cx, d, last))),
                            Err(gap) => self.gaps.push(gap),
                        }
                    } else if last == "before_request" && x.b(d, "is_call") == Some(false) {
                        self.read_refs.insert(rid.clone());
                    } else {
                        self.gaps.push((Word::FactoryBpMutated, off_at(cx, d, last)));
                    }
                } else {
                    self.gaps.push((Word::FactoryBpMutated, off_at(cx, d, last)));
                }
                return;
            }
        }

        // Check decorators on `holder`
        let mut saw_route = false;
        let mut saw_hook = false;
        let mut saw_cli_or_tpl = false;
        for &d in &decs {
            let Some(key) = x.s(d, "path").zip(x.i(d, "line")).zip(x.i(d, "col")).zip(x.s(d, "dotted")).map(|(((p, l), c), dt)| (p.to_string(), l, c, dt.to_string())) else {
                continue;
            };
            let Some(&r) = cx.callee.get(&key) else { continue };
            let Some(rid) = cx.rid_of.get(&(r as *const Made as usize)) else { continue };
            if !is_holder_ref(cx, rid, holder_binding) {
                continue;
            }
            let last = x.s(d, "last").unwrap_or("");
            let parts = x.i(d, "parts").unwrap_or(0);
            if parts == 2 && SIX.contains(&last) {
                if in_cf {
                    self.gaps.push((Word::FactoryConditionalRegistration, off_at(cx, d, last)));
                    return;
                }
                saw_route = true;
                match validate_route_decorator_call(cx, d, last, false) {
                    Ok(_) => {
                        if let Some(off) = view_has_attr_write(cx, def) {
                            self.gaps.push((Word::FactoryUnadmittedRouteOrBpArg, Some(off)));
                        } else {
                            self.read_refs.insert(rid.clone());
                        }
                    }
                    Err(g) => self.gaps.push(g),
                }
            } else if parts == 2 && ADMITTED_APP_HOOKS.contains(&last) {
                if in_cf {
                    self.gaps.push((Word::FactoryConditionalImportOrHook, off_at(cx, d, last)));
                    return;
                }
                if decs.len() != 1 {
                    self.gaps.push((Word::FactoryStatementOutsideList, off_at(cx, d, last)));
                    return;
                }
                saw_hook = true;
                self.read_refs.insert(rid.clone());
            } else if parts == 3 && x.s(d, "dotted").is_some_and(|dt| dt.ends_with(".cli.command")) {
                // Allow stacked non-holder CLI option decorators (e.g. `@click.option(...)`)
                let mut cli_ok = true;
                for &od in &decs {
                    if std::ptr::eq(od, d) {
                        continue;
                    }
                    if let Some(opl) = cx.place(od) {
                        let before = self.gaps.len();
                        self.check_hygiene(&opl, holder_binding, &BTreeSet::new(), &BTreeSet::new());
                        if self.gaps.len() > before {
                            cli_ok = false;
                            break;
                        }
                    }
                }
                if !cli_ok {
                    return;
                }
                saw_cli_or_tpl = true;
                self.read_refs.insert(rid.clone());
            } else if parts == 2 && ADMITTED_APP_TEMPLATE_METHODS.contains(&last) {
                if decs.len() != 1 {
                    self.gaps.push((Word::FactoryStatementOutsideList, off_at(cx, d, last)));
                    return;
                }
                saw_cli_or_tpl = true;
                self.read_refs.insert(rid.clone());
            } else {
                self.gaps.push((Word::FactoryStatementOutsideList, off_at(cx, d, x.s(d, "dotted").unwrap_or(last))));
                return;
            }
        }
        if !(saw_route || saw_hook || saw_cli_or_tpl) {
            // Undecorated local helper def inside factory: not in closed list factory rules(1)-(8)
            self.gaps.push((Word::FactoryStatementOutsideList, off_at(cx, st, x.s(def, "name").unwrap_or("def"))));
        }
    }

    fn handle_assign(&mut self, holder_binding: &str, sid: &str, st: &'a Made, pl: &Place) {
        let cx = self.cx;
        let x = &cx.x;
        let stores: Vec<(&'b str, &'a Made)> = x
            .of("syn.reference")
            .iter()
            .filter(|(_, r)| cx.inside(r, pl) && x.s(r, "context") != Some("load"))
            .map(|(i, r)| (i.as_str(), *r))
            .collect();
        let &[(trid, tr)] = stores.as_slice() else {
            self.gaps.push((Word::FactoryStatementOutsideList, off_at(cx, st, "assign")));
            return;
        };
        let mut exempt_rids = BTreeSet::new();
        exempt_rids.insert(trid.to_string());

        // Store whose root is `holder`: factory rules(4a), factory rules(5) jinja_env/extensions/logger/attr
        if is_holder_ref(cx, trid, holder_binding) {
            let form = x.s(tr, "form").unwrap_or("");
            let parts = x.i(tr, "parts").unwrap_or(0);
            let dotted = x.s(tr, "dotted").unwrap_or("");
            let last = x.s(tr, "last").unwrap_or("");
            let rest = x.s(tr, "root").and_then(|rt| dotted.strip_prefix(rt)).unwrap_or("");

            // factory rules(4a): `holder.config[K] = V`
            if form == "subscript_on_chain" && parts == 2 && last == "config" {
                match x.s(tr, "key_str") {
                    Some(k) if is_sensitive_config_key(k) => {
                        self.gaps.push((Word::FactorySensitiveConfigWrite, off_at(cx, tr, k)));
                        return;
                    }
                    Some(_) => {
                        self.read_refs.insert(trid.to_string());
                        self.check_hygiene(pl, holder_binding, &exempt_rids, &BTreeSet::new());
                        return;
                    }
                    None => {
                        self.gaps.push((Word::FactorySensitiveConfigWrite, off_at(cx, tr, dotted)));
                        return;
                    }
                }
            }
            // factory rules(5): `holder.jinja_env.filters[str_lit] = V`, `holder.jinja_env.globals[str_lit] = V`, `holder.extensions[str_lit] = V`
            if form == "subscript_on_chain"
                && x.s(tr, "key_str").is_some()
                && matches!(rest, ".jinja_env.filters" | ".jinja_env.globals" | ".extensions")
            {
                self.read_refs.insert(trid.to_string());
                self.check_hygiene(pl, holder_binding, &exempt_rids, &BTreeSet::new());
                return;
            }
            // factory rules(5): `holder.logger.handlers = V`
            if form == "attribute_chain" && rest == ".logger.handlers" {
                self.read_refs.insert(trid.to_string());
                self.check_hygiene(pl, holder_binding, &exempt_rids, &BTreeSet::new());
                return;
            }
            // factory rules(5): `holder.<attr> = V`
            if form == "attribute_chain" && parts == 2 {
                if last.starts_with('_') || self.reserved_attrs.contains(last) {
                    self.gaps.push((Word::FactoryReservedAttrWrite, off_at(cx, tr, dotted)));
                    return;
                }
                // Check RHS obeys factory hygiene (e.g., WF-43b `app.mail = Mail(app)` catches bare `app` in RHS!)
                self.read_refs.insert(trid.to_string());
                self.check_hygiene(pl, holder_binding, &exempt_rids, &BTreeSet::new());
                return;
            }
            // Rebinding bare `holder` or any other store on `holder`
            self.gaps.push((Word::FactoryAppEscape, off_at(cx, tr, dotted)));
            return;
        }

        // Only the direct constructor assignment is read on a local Blueprint.
        if let Some((bid, _)) = x.of("syn.binding").iter().find(|(_, binding)| {
            x.s(binding, "statement") == Some(sid) && x.i(binding, "node") == x.i(tr, "node")
                && x.s(binding, "path") == x.s(tr, "path")
        })
            && let Some(bp) = self.all_bps.iter().find(|bp| bp.local && &bp.binding == bid)
        {
            if let Some(gap) = &bp.ctor_gap {
                self.gaps.push(gap.clone());
            } else {
                self.read_refs.insert(trid.to_string());
                self.read_refs.extend(bp.ctor_callee_rid.iter().cloned());
                self.admitted_bp_ctors.insert(bp.ctor_cid.clone());
            }
            return;
        }
        // Store onto a Blueprint inside factory/helper -> refused!
        if let Some(bp_idx) = self.refers_to_any_bp(trid, tr) {
            let bp_name = self.all_bps[bp_idx].def_name.clone();
            self.gaps.push((Word::FactoryBpMutated, off_at(cx, tr, &bp_name)));
            return;
        }

        // factory rules(3): Plain Assign to a single local Name (not A, not B), RHS obeys factory hygiene
        if x.s(tr, "form") == Some("name") && x.i(tr, "parts") == Some(1) {
            let _ = sid;
            self.check_hygiene(pl, holder_binding, &exempt_rids, &BTreeSet::new());
        } else {
            self.gaps.push((Word::FactoryStatementOutsideList, off_at(cx, tr, x.s(tr, "dotted").unwrap_or("assign"))));
        }
    }

    fn handle_expr(
        &mut self,
        holder_binding: &str,
        scope: &str,
        sid: &str,
        st: &'a Made,
        pl: &Place,
        depth: usize,
        in_cf: bool,
    ) {
        let cx = self.cx;
        let x = &cx.x;
        // Find outermost call if this Expr statement is a standalone call
        let top_call = x
            .of("syn.call")
            .iter()
            .find(|(_, c)| x.s(c, "statement") == Some(sid) && cx.place(c).as_ref() == Some(pl))
            .map(|(i, c)| (i.as_str(), *c));

        let Some((cid, c)) = top_call else {
            // Standalone non-call expression: must satisfy factory hygiene
            self.check_hygiene(pl, holder_binding, &BTreeSet::new(), &BTreeSet::new());
            return;
        };

        let args = cx.args(cid);
        let callee = cx.callee_of(c);

        // Case A: Standalone `holder.route(...)(view_fn)` (callee_form == "call")
        if x.s(c, "callee_form") == Some("call") {
            if let Some((icid, ic)) = x
                .of("syn.call")
                .iter()
                .find(|(i, k)| {
                    i.as_str() != cid
                        && x.s(k, "statement") == Some(sid)
                        && x.s(k, "path") == x.s(c, "path")
                        && x.i(k, "line") == x.i(c, "line")
                        && x.i(k, "col") == x.i(c, "col")
                })
                .map(|(i, k)| (i.as_str(), *k))
                && let Some((irid, ir)) = cx.callee_of(ic)
                && is_holder_ref(cx, irid, holder_binding)
                && x.i(ir, "parts") == Some(2)
                && x.s(ir, "last") == Some("route")
            {
                if in_cf {
                    self.gaps.push((Word::FactoryConditionalRegistration, off_at(cx, c, "route")));
                    return;
                }
                self.handle_direct_route_call(holder_binding, icid, ic, irid, &args);
                return;
            }
        }

        // Case B: Call whose callee root is `holder`
        if let Some((crid, cr)) = callee
            && is_holder_ref(cx, crid, holder_binding)
        {
            let dotted = x.s(cr, "dotted").unwrap_or("");
            let root = x.s(cr, "root").unwrap_or("");
            let rest = dotted.strip_prefix(root).unwrap_or("");
            let last = x.s(cr, "last").unwrap_or("");
            let parts = x.i(cr, "parts").unwrap_or(0);

            // factory rules(7): `holder.register_blueprint(...)`
            if parts == 2 && last == "register_blueprint" {
                if in_cf {
                    self.gaps.push((Word::FactoryConditionalRegistration, off_at(cx, c, dotted)));
                    return;
                }
                self.handle_register_blueprint(scope, cid, c, crid, &args);
                return;
            }
            // factory rules(6c): `holder.add_url_rule(...)`
            if parts == 2 && last == "add_url_rule" {
                if in_cf {
                    self.gaps.push((Word::FactoryConditionalRegistration, off_at(cx, c, dotted)));
                    return;
                }
                self.handle_add_url_rule(cid, c, crid, &args);
                return;
            }
            // factory rules(4): `holder.config.<method>(...)`
            if parts == 3 && rest.starts_with(".config.") {
                self.handle_config_call(holder_binding, cid, c, crid, last, &args, pl);
                return;
            }
            // factory rules(5) non-hook: `holder.cli.add_command(...)`
            if rest == ".cli.add_command" {
                if x.b(c, "has_star") != Some(false) || x.b(c, "has_double_star") != Some(false) {
                    self.gaps.push((Word::FactoryStatementOutsideList, off_at(cx, c, dotted)));
                    return;
                }
                let pos_n = args.iter().filter(|a| matches!(x.v(a, "keyword"), Value::Null)).count();
                let kw_ok = args.iter().filter_map(|a| x.s(a, "keyword")).all(|k| matches!(k, "cmd" | "name"));
                if pos_n <= 2 && kw_ok && !args.is_empty() && args.len() <= 2 {
                    self.read_refs.insert(crid.to_string());
                    let mut ex_r = BTreeSet::new();
                    ex_r.insert(crid.to_string());
                    let mut ex_c = BTreeSet::new();
                    ex_c.insert(cid.to_string());
                    self.check_hygiene(pl, holder_binding, &ex_r, &ex_c);
                } else {
                    self.gaps.push((Word::FactoryStatementOutsideList, off_at(cx, c, dotted)));
                }
                return;
            }
            // factory rules(5) non-hook: `holder.logger.<method>(...)`
            if parts == 3 && rest.starts_with(".logger.") && ADMITTED_LOGGER_METHODS.contains(&last) {
                if x.b(c, "has_star") != Some(false) || x.b(c, "has_double_star") != Some(false) {
                    self.gaps.push((Word::FactoryStatementOutsideList, off_at(cx, c, dotted)));
                    return;
                }
                self.read_refs.insert(crid.to_string());
                let mut ex_r = BTreeSet::new();
                ex_r.insert(crid.to_string());
                // Admit stdlib `logging.{DEBUG,INFO,WARNING,ERROR,CRITICAL,NOTSET}` constants in setLevel(...)
                for &a in &args {
                    if let Some((arid, ar)) = arg_value_ref(cx, a)
                        && cx.resolved(arid, ar).is_some_and(|n| ADMITTED_LOGGING_LEVELS.contains(&n.as_str()))
                    {
                        self.read_refs.insert(arid.to_string());
                    }
                }
                let mut ex_c = BTreeSet::new();
                ex_c.insert(cid.to_string());
                self.check_hygiene(pl, holder_binding, &ex_r, &ex_c);
                return;
            }
            // factory rules(5) non-hook: template / shell context methods
            if parts == 2 && ADMITTED_APP_TEMPLATE_METHODS.contains(&last) {
                if x.b(c, "has_star") != Some(false) || x.b(c, "has_double_star") != Some(false) {
                    self.gaps.push((Word::FactoryStatementOutsideList, off_at(cx, c, dotted)));
                    return;
                }
                self.read_refs.insert(crid.to_string());
                let mut ex_r = BTreeSet::new();
                ex_r.insert(crid.to_string());
                let mut ex_c = BTreeSet::new();
                ex_c.insert(cid.to_string());
                self.check_hygiene(pl, holder_binding, &ex_r, &ex_c);
                return;
            }
            // factory rules(5) M2 hook call: `holder.teardown_appcontext(fn)`, `holder.after_request(fn)`, etc.
            if parts == 2 && ADMITTED_APP_HOOKS.contains(&last) {
                if in_cf {
                    self.gaps.push((Word::FactoryConditionalImportOrHook, off_at(cx, c, dotted)));
                    return;
                }
                if x.b(c, "has_star") != Some(false) || x.b(c, "has_double_star") != Some(false) {
                    self.gaps.push((Word::FactoryStatementOutsideList, off_at(cx, c, dotted)));
                    return;
                }
                self.read_refs.insert(crid.to_string());
                let mut ex_r = BTreeSet::new();
                ex_r.insert(crid.to_string());
                let mut ex_c = BTreeSet::new();
                ex_c.insert(cid.to_string());
                self.check_hygiene(pl, holder_binding, &ex_r, &ex_c);
                return;
            }
            // Any other call on `holder` (e.g., `app.url_map.add(...)`, `app.make_response(...)`)
            self.gaps.push((Word::FactoryAppEscape, off_at(cx, c, dotted)));
            return;
        }

        // Case C: Standalone call passing bare `holder` as an argument -> factory rules helper or factory rules external call
        let holder_arg_rids: Vec<String> = args
            .iter()
            .copied()
            .filter_map(|a| {
                let (arid, ar) = arg_value_ref(cx, a)?;
                (x.i(ar, "parts") == Some(1) && is_holder_ref(cx, arid, holder_binding)).then(|| arid.to_string())
            })
            .collect();
        if !holder_arg_rids.is_empty() {
            if in_cf && passive_init(cx, cid, c) {
                self.read_refs.extend(holder_arg_rids);
                if let Some((rid, _)) = callee { self.read_refs.insert(rid.to_string()); }
                return;
            }
            if in_cf {
                self.gaps.push((Word::FactoryConditionalRegistration, off_at(cx, c, x.s(c, "dotted").unwrap_or("call"))));
                return;
            }
            if x.b(c, "has_star") != Some(false) || x.b(c, "has_double_star") != Some(false) {
                self.gaps.push((Word::FactoryExternalCallUnread, off_at(cx, c, x.s(c, "dotted").unwrap_or("call"))));
                return;
            }
            // factory rules: Repository-internal helper call `H(holder)` or `M.H(holder)`
            if let Some((pb, h_opens, h_def_id, h_mod)) = resolve_repo_helper(cx, c, &args) {
                if depth >= 2 || !self.visited_helpers.insert(h_def_id.clone()) {
                    self.gaps.push((Word::FactoryHelperDiamondOrGlobal, off_at(cx, c, x.s(c, "dotted").unwrap_or("helper"))));
                    return;
                }
                // Check helper module hygiene
                check_repo_module_clean(cx, &h_mod, &mut self.checked_mods, &mut self.gaps);
                // Check zero global/nonlocal in helper scope
                if x.of("pysyn.scope_declaration").iter().any(|(_, sd)| x.s(sd, "scope") == Some(h_opens.as_str())) {
                    self.gaps.push((Word::FactoryHelperDiamondOrGlobal, off_at(cx, c, x.s(c, "dotted").unwrap_or("helper"))));
                    return;
                }
                let mut t_refs = Vec::new();
                if let Some((crid, _)) = callee {
                    t_refs.push(crid.to_string());
                    self.read_refs.insert(crid.to_string());
                }
                for hr in &holder_arg_rids {
                    self.read_refs.insert(hr.clone());
                }
                self.targets.push(Target {
                    binding: pb.clone(),
                    qualified: Vec::new(),
                    prefix: None,
                    owner: Some((h_opens.clone(), h_def_id.clone())),
                    local_blueprint: false,
                    blueprint_name: None,
                    reg_call: None,
                    read_refs: t_refs,
                });
                self.walk_body(&pb, &h_opens, &h_def_id, None, "body", depth + 1, false, None, None);
                return;
            }
            // factory rules: External call passing `holder` — STRICT ORDER known-active -> inert-table -> stated-condition
            self.handle_external_call(holder_binding, cid, c, callee, &holder_arg_rids, pl);
            return;
        }

        // Case D: Pure standalone non-holder expression statement (factory rules, e.g. `names.append(d)`)
        let _ = st;
        self.check_hygiene(pl, holder_binding, &BTreeSet::new(), &BTreeSet::new());
    }

    fn handle_config_call(
        &mut self,
        holder_binding: &str,
        cid: &str,
        c: &'a Made,
        crid: &str,
        last: &str,
        args: &[&'a Made],
        pl: &Place,
    ) {
        let cx = self.cx;
        let x = &cx.x;
        let c_off = off_at(cx, c, x.s(c, "dotted").unwrap_or(last));
        if EXTERNAL_CONFIG_METHODS.contains(&last) {
            self.gaps.push((Word::FactoryExternalConfigUnread, c_off));
            return;
        }
        if x.b(c, "has_star") != Some(false) || x.b(c, "has_double_star") != Some(false) {
            self.gaps.push((Word::FactoryExternalConfigUnread, c_off));
            return;
        }
        let mut ex_r = BTreeSet::new();
        ex_r.insert(crid.to_string());
        let mut ex_c = BTreeSet::new();
        ex_c.insert(cid.to_string());

        match last {
            "setdefault" => {
                if x.i(c, "positional") != Some(2) || x.i(c, "keywords") != Some(0) {
                    self.gaps.push((Word::FactoryExternalConfigUnread, c_off));
                    return;
                }
                let Some(k_arg) = args.iter().copied().find(|a| x.i(a, "position") == Some(0)) else {
                    self.gaps.push((Word::FactoryExternalConfigUnread, c_off));
                    return;
                };
                match cx.str_arg(k_arg) {
                    Some(k) if is_sensitive_config_key(&k) => {
                        self.gaps.push((Word::FactorySensitiveConfigWrite, off_at(cx, k_arg, &k)));
                    }
                    Some(_) => {
                        self.read_refs.insert(crid.to_string());
                        self.check_hygiene(pl, holder_binding, &ex_r, &ex_c);
                    }
                    None => self.gaps.push((Word::FactoryExternalConfigUnread, off_at(cx, k_arg, "setdefault"))),
                }
            }
            "update" | "from_mapping" => {
                let pos: Vec<&'a Made> = args.iter().copied().filter(|a| matches!(x.v(a, "keyword"), Value::Null)).collect();
                if pos.len() > 1 {
                    self.gaps.push((Word::FactoryExternalConfigUnread, c_off));
                    return;
                }
                if let &[dict_arg] = pos.as_slice() {
                    let dict_lit = x.s(dict_arg, "literal").and_then(|id| cx.literal(Some(id))).or_else(|| {
                        let (ap, an) = arg_value_pn(cx, dict_arg)?;
                        x.of("syn.literal").iter().find(|(_, l)| x.s(l, "path") == Some(ap) && x.i(l, "node") == Some(an)).map(|(_, l)| *l)
                    });
                    let Some(dl) = dict_lit else {
                        self.gaps.push((Word::FactoryExternalConfigUnread, off_at(cx, dict_arg, last)));
                        return;
                    };
                    if x.s(dl, "literal_type") != Some("dict") || x.b(dl, "has_spread") == Some(true) {
                        self.gaps.push((Word::FactoryExternalConfigUnread, off_at(cx, dict_arg, last)));
                        return;
                    }
                    let Some(dlid) = x.of("syn.literal").iter().find(|(_, l)| std::ptr::eq(*l, dl)).map(|(i, _)| i.as_str()) else {
                        self.gaps.push((Word::FactoryExternalConfigUnread, off_at(cx, dict_arg, last)));
                        return;
                    };
                    let mut count = 0i64;
                    for (_, item) in x.of("syn.literal") {
                        if x.s(item, "parent") != Some(dlid) {
                            continue;
                        }
                        count += 1;
                        if x.s(item, "key_form") != Some("literal") {
                            self.gaps.push((Word::FactoryExternalConfigUnread, off_at(cx, item, last)));
                            return;
                        }
                        match x.s(item, "key_str") {
                            Some(k) if is_sensitive_config_key(k) => {
                                self.gaps.push((Word::FactorySensitiveConfigWrite, off_at(cx, item, k)));
                                return;
                            }
                            Some(_) => {}
                            None => {
                                self.gaps.push((Word::FactoryExternalConfigUnread, off_at(cx, item, last)));
                                return;
                            }
                        }
                    }
                    if x.i(dl, "items") != Some(count) {
                        self.gaps.push((Word::FactoryExternalConfigUnread, off_at(cx, dict_arg, last)));
                        return;
                    }
                }
                let mut seen = BTreeSet::new();
                for &a in args {
                    let Some(kw) = x.s(a, "keyword") else { continue };
                    if !seen.insert(kw) {
                        self.gaps.push((Word::FactoryExternalConfigUnread, off_at(cx, a, kw)));
                        return;
                    }
                    if !is_sensitive_config_key(kw) {
                        continue;
                    }
                    let read = last == "update" && pos.is_empty() && self.app.factory.is_some()
                        && session_config::reads_session_keyword(cx, self.input, a, c, kw);
                    if !read {
                        self.gaps.push((Word::FactorySensitiveConfigWrite, off_at(cx, a, kw)));
                        return;
                    }
                    if kw == "SECRET_KEY" {
                        self.session_config_calls.insert(cid.to_owned());
                        self.session_key_sites.push(crate::flask::assumed_site_of(
                            x, crate::flask::SHAPE_FACTORY_SESSION_KEY, a,
                        ));
                    }
                }
                self.read_refs.insert(crid.to_string());
                self.check_hygiene(pl, holder_binding, &ex_r, &ex_c);
            }
            "from_object" => {
                if x.i(c, "positional") != Some(1) || x.i(c, "keywords") != Some(0) {
                    self.gaps.push((Word::FactoryExternalConfigUnread, c_off));
                    return;
                }
                let &[arg] = args else {
                    self.gaps.push((Word::FactoryExternalConfigUnread, c_off));
                    return;
                };
                let before = self.gaps.len();
                check_from_object(cx, arg, &mut self.gaps);
                if self.gaps.len() == before {
                    self.read_refs.insert(crid.to_string());
                    self.check_hygiene(pl, holder_binding, &ex_r, &ex_c);
                }
            }
            _ => {
                // `clear`, `pop`, `popitem`, or any other config method -> app escape (`WF-37b`)
                self.gaps.push((Word::FactoryAppEscape, c_off));
            }
        }
    }

    fn handle_add_url_rule(&mut self, cid: &str, c: &'a Made, crid: &str, args: &[&'a Made]) {
        let cx = self.cx;
        let x = &cx.x;
        let c_off = off_at(cx, c, x.s(c, "dotted").unwrap_or("add_url_rule"));
        if x.b(c, "has_star") != Some(false) || x.b(c, "has_double_star") != Some(false) {
            self.gaps.push((Word::FactoryUnadmittedRouteOrBpArg, c_off));
            return;
        }
        let mut pos: Vec<&'a Made> = args.iter().copied().filter(|a| matches!(x.v(a, "keyword"), Value::Null)).collect();
        pos.sort_by_key(|a| x.i(a, "position").unwrap_or(0));
        if pos.len() > 3 {
            self.gaps.push((Word::FactoryUnadmittedRouteOrBpArg, off_at(cx, pos[3], "provide_automatic_options")));
            return;
        }
        let mut rule_arg: Option<&'a Made> = pos.first().copied();
        let mut ep_arg: Option<&'a Made> = pos.get(1).copied();
        let mut vf_arg: Option<&'a Made> = pos.get(2).copied();
        let mut methods_arg: Option<&'a Made> = None;
        let mut kw_seen: BTreeSet<&str> = BTreeSet::new();

        for &a in args {
            let Some(kw) = x.s(a, "keyword") else { continue };
            if !kw_seen.insert(kw) {
                self.gaps.push((Word::FactoryUnadmittedRouteOrBpArg, off_at(cx, a, kw)));
                return;
            }
            match kw {
                "rule" => {
                    if rule_arg.is_some() {
                        self.gaps.push((Word::FactoryUnadmittedRouteOrBpArg, off_at(cx, a, kw)));
                        return;
                    }
                    rule_arg = Some(a);
                }
                "endpoint" => {
                    if ep_arg.is_some() {
                        self.gaps.push((Word::FactoryUnadmittedRouteOrBpArg, off_at(cx, a, kw)));
                        return;
                    }
                    ep_arg = Some(a);
                }
                "view_func" => {
                    if vf_arg.is_some() {
                        self.gaps.push((Word::FactoryUnadmittedRouteOrBpArg, off_at(cx, a, kw)));
                        return;
                    }
                    vf_arg = Some(a);
                }
                "methods" => methods_arg = Some(a),
                _ => {
                    self.gaps.push((Word::FactoryUnadmittedRouteOrBpArg, off_at(cx, a, kw)));
                    return;
                }
            }
        }

        let Some(ra) = rule_arg else {
            self.gaps.push((Word::FactoryUnadmittedRouteOrBpArg, c_off));
            return;
        };
        let Some(rule) = cx.str_arg(ra) else {
            self.gaps.push((Word::FactoryUnadmittedRouteOrBpArg, off_at(cx, ra, "rule")));
            return;
        };
        if !rule.starts_with('/') {
            self.gaps.push((Word::FactoryUnadmittedRouteOrBpArg, off_at(cx, ra, &rule)));
            return;
        }
        let endpoint = match ep_arg {
            None => None,
            Some(a) if is_none_arg(cx, a) => None,
            Some(a) => match cx.str_arg(a) {
                Some(ep) if ep.contains('.') => {
                    self.gaps.push((Word::FactoryDottedNameOrEndpoint, off_at(cx, a, &ep)));
                    return;
                }
                Some(ep) if !ep.is_empty() => Some(ep),
                _ => {
                    self.gaps.push((Word::FactoryUnadmittedRouteOrBpArg, off_at(cx, a, "endpoint")));
                    return;
                }
            },
        };
        let Some(vfa) = vf_arg else {
            self.gaps.push((Word::FactoryAddUrlRuleMissingViewFunc, c_off));
            return;
        };
        if is_none_arg(cx, vfa) {
            self.gaps.push((Word::FactoryAddUrlRuleMissingViewFunc, off_at(cx, vfa, "view_func")));
            return;
        }
        let Some((def_id, def, vrid)) = resolve_view_def(cx, vfa) else {
            self.gaps.push((Word::FactoryUnadmittedRouteOrBpArg, off_at(cx, vfa, "view_func")));
            return;
        };
        if let Some(off) = view_has_attr_write(cx, def) {
            self.gaps.push((Word::FactoryUnadmittedRouteOrBpArg, Some(off)));
            return;
        }
        let methods = match methods_arg {
            None => vec!["GET".to_string()],
            Some(ma) => match parse_methods_arg(cx, ma) {
                Some(ms) => ms,
                None => {
                    self.gaps.push((Word::FactoryUnadmittedRouteOrBpArg, off_at(cx, ma, "methods")));
                    return;
                }
            },
        };
        self.read_refs.insert(crid.to_string());
        self.read_refs.insert(vrid.clone());
        self.direct_view_defs.insert(def_id.clone());
        self.direct_view_refs.insert(vrid.clone());
        self.direct_regs.push(DirectReg {
            call_id: cid.to_string(),
            def,
            def_id,
            rule,
            methods,
            endpoint,
            path: x.s(c, "path").unwrap_or("").to_string(),
            line: x.i(c, "line").unwrap_or(0),
        });
    }

    fn handle_direct_route_call(&mut self, _holder_binding: &str, icid: &str, ic: &'a Made, irid: &str, outer_args: &[&'a Made]) {
        let cx = self.cx;
        let x = &cx.x;
        let c_off = off_at(cx, ic, x.s(ic, "dotted").unwrap_or("route"));
        let &[vfa] = outer_args else {
            self.gaps.push((Word::FactoryUnadmittedRouteOrBpArg, c_off));
            return;
        };
        if !matches!(x.v(vfa, "keyword"), Value::Null) {
            self.gaps.push((Word::FactoryUnadmittedRouteOrBpArg, off_at(cx, vfa, "view_func")));
            return;
        }
        if x.b(ic, "has_star") != Some(false) || x.b(ic, "has_double_star") != Some(false) {
            self.gaps.push((Word::FactoryUnadmittedRouteOrBpArg, c_off));
            return;
        }
        let iargs = cx.args(icid);
        let pos: Vec<&'a Made> = iargs.iter().copied().filter(|a| matches!(x.v(a, "keyword"), Value::Null)).collect();
        let mut rule_kw: Option<&'a Made> = None;
        let mut ep_kw: Option<&'a Made> = None;
        let mut methods_kw: Option<&'a Made> = None;
        let mut kw_seen: BTreeSet<&str> = BTreeSet::new();
        for &a in &iargs {
            let Some(kw) = x.s(a, "keyword") else { continue };
            if !kw_seen.insert(kw) {
                self.gaps.push((Word::FactoryUnadmittedRouteOrBpArg, off_at(cx, a, kw)));
                return;
            }
            match kw {
                "rule" => rule_kw = Some(a),
                "endpoint" => ep_kw = Some(a),
                "methods" => methods_kw = Some(a),
                _ => {
                    self.gaps.push((Word::FactoryUnadmittedRouteOrBpArg, off_at(cx, a, kw)));
                    return;
                }
            }
        }
        let rule_arg = match (pos.as_slice(), rule_kw) {
            ([a], None) => *a,
            ([], Some(a)) => a,
            _ => {
                self.gaps.push((Word::FactoryUnadmittedRouteOrBpArg, c_off));
                return;
            }
        };
        let Some(rule) = cx.str_arg(rule_arg) else {
            self.gaps.push((Word::FactoryUnadmittedRouteOrBpArg, off_at(cx, rule_arg, "rule")));
            return;
        };
        if !rule.starts_with('/') {
            self.gaps.push((Word::FactoryUnadmittedRouteOrBpArg, off_at(cx, rule_arg, &rule)));
            return;
        }
        let endpoint = match ep_kw {
            None => None,
            Some(a) => match cx.str_arg(a) {
                Some(ep) if ep.contains('.') => {
                    self.gaps.push((Word::FactoryDottedNameOrEndpoint, off_at(cx, a, &ep)));
                    return;
                }
                Some(ep) if !ep.is_empty() => Some(ep),
                _ => {
                    self.gaps.push((Word::FactoryUnadmittedRouteOrBpArg, off_at(cx, a, "endpoint")));
                    return;
                }
            },
        };
        let methods = match methods_kw {
            None => vec!["GET".to_string()],
            Some(ma) => match parse_methods_arg(cx, ma) {
                Some(ms) => ms,
                None => {
                    self.gaps.push((Word::FactoryUnadmittedRouteOrBpArg, off_at(cx, ma, "methods")));
                    return;
                }
            },
        };
        let Some((def_id, def, vrid)) = resolve_view_def(cx, vfa) else {
            self.gaps.push((Word::FactoryUnadmittedRouteOrBpArg, off_at(cx, vfa, "view_func")));
            return;
        };
        if let Some(off) = view_has_attr_write(cx, def) {
            self.gaps.push((Word::FactoryUnadmittedRouteOrBpArg, Some(off)));
            return;
        }
        self.read_refs.insert(irid.to_string());
        self.read_refs.insert(vrid.clone());
        self.direct_view_defs.insert(def_id.clone());
        self.direct_view_refs.insert(vrid.clone());
        self.direct_regs.push(DirectReg {
            call_id: icid.to_string(),
            def,
            def_id,
            rule,
            methods,
            endpoint,
            path: x.s(ic, "path").unwrap_or("").to_string(),
            line: x.i(ic, "line").unwrap_or(0),
        });
    }

    fn handle_register_blueprint(&mut self, scope: &str, cid: &str, c: &'a Made, crid: &str, args: &[&'a Made]) {
        let cx = self.cx;
        let x = &cx.x;
        let c_off = off_at(cx, c, x.s(c, "dotted").unwrap_or("register_blueprint"));
        if x.b(c, "has_star") != Some(false) || x.b(c, "has_double_star") != Some(false) {
            self.gaps.push((Word::FactoryUnadmittedRouteOrBpArg, c_off));
            return;
        }
        let pos: Vec<&'a Made> = args.iter().copied().filter(|a| matches!(x.v(a, "keyword"), Value::Null)).collect();
        let &[bp_arg] = pos.as_slice() else {
            self.gaps.push((Word::FactoryUnadmittedRouteOrBpArg, c_off));
            return;
        };
        let mut reg_prefix: Option<String> = None;
        let mut reg_name: Option<String> = None;
        let mut kw_seen: BTreeSet<&str> = BTreeSet::new();
        for &a in args {
            let Some(kw) = x.s(a, "keyword") else { continue };
            if !kw_seen.insert(kw) {
                self.gaps.push((Word::FactoryUnadmittedRouteOrBpArg, off_at(cx, a, kw)));
                return;
            }
            match kw {
                "url_prefix" => {
                    if is_none_arg(cx, a) {
                        reg_prefix = None;
                    } else if let Some(s) = cx.str_arg(a)
                        && s.starts_with('/')
                    {
                        reg_prefix = Some(s);
                    } else {
                        self.gaps.push((Word::FactoryNonLiteralPrefix, off_at(cx, a, kw)));
                        return;
                    }
                }
                "name" => match cx.str_arg(a) {
                    Some(nm) if nm.contains('.') => {
                        self.gaps.push((Word::FactoryDottedNameOrEndpoint, off_at(cx, a, &nm)));
                        return;
                    }
                    Some(nm) if !nm.is_empty() => reg_name = Some(nm),
                    _ => {
                        self.gaps.push((Word::FactoryUnadmittedRouteOrBpArg, off_at(cx, a, kw)));
                        return;
                    }
                },
                _ => {
                    self.gaps.push((Word::FactoryUnadmittedRouteOrBpArg, off_at(cx, a, kw)));
                    return;
                }
            }
        }

        let Some((arg_rid, arg_r)) = arg_value_ref(cx, bp_arg) else {
            self.gaps.push((Word::FactoryUnadmittedRouteOrBpArg, off_at(cx, bp_arg, "blueprint")));
            return;
        };
        let Some(bs) = cx.site(arg_rid) else {
            self.gaps.push((Word::FactoryUnadmittedRouteOrBpArg, off_at(cx, bp_arg, "blueprint")));
            return;
        };
        let local = x.s(bs, "site").and_then(|site| {
            self.all_bps.iter().position(|bp| bp.local && bp.binding == site)
        });
        let (bp_idx, chain) = if let Some(bp_idx) = local {
            let bp = &self.all_bps[bp_idx];
            let before = x.by_id(&bp.ctor_cid).and_then(|ctor| x.i(ctor, "line"))
                .zip(x.i(c, "line")).is_some_and(|(ctor, mount)| ctor < mount);
            if !before || self.app.factory.as_ref().is_none_or(|(fs, _)| fs != scope)
                || x.s(arg_r, "form") != Some("name") || x.i(arg_r, "parts") != Some(1)
            {
                self.gaps.push((Word::FactoryUnadmittedRouteOrBpArg, off_at(cx, bp_arg, "blueprint")));
                return;
            }
            (bp_idx, Vec::new())
        } else {
            let resolved_pair = if matches!(x.s(bs, "target"), Some("attribute_or_submodule") | Some("module_in_input")) {
                if !matches!(x.s(arg_r, "form"), Some("name") | Some("attribute_chain"))
                    || !matches!(x.i(arg_r, "parts"), Some(1) | Some(2))
                {
                    None
                } else {
                    cx.resolved(arg_rid, arg_r).and_then(|q| q.rsplit_once('.').map(|(m, n)| (m.to_string(), n.to_string())))
                }
            } else {
                if x.s(arg_r, "form") != Some("name") || x.i(arg_r, "parts") != Some(1) {
                    None
                } else {
                    x.s(bs, "site").and_then(|b| x.by_id(b)).and_then(|b| {
                        let path = x.s(b, "path")?;
                        let m = x.of("pysyn.module_name").iter().find(|(_, mn)| x.s(mn, "path") == Some(path)).and_then(|(_, mn)| x.s(mn, "module"))?;
                        Some((m.to_string(), x.s(b, "name")?.to_string()))
                    })
                }
            };
            let Some((rmod, rname)) = resolved_pair else {
                self.gaps.push((Word::FactoryUnadmittedRouteOrBpArg, off_at(cx, bp_arg, "blueprint")));
                return;
            };
            let Some(chain) = exported(cx, &rmod, &rname) else {
                self.gaps.push((Word::FactoryUnadmittedRouteOrBpArg, off_at(cx, bp_arg, &rname)));
                return;
            };
            let Some((fm, fname)) = chain.last() else { return };
            let Some(bp_idx) = self.all_bps.iter().position(|b| !b.local && b.def_mod == *fm && b.def_name == *fname) else {
                self.gaps.push((Word::FactoryUnadmittedRouteOrBpArg, off_at(cx, bp_arg, fname)));
                return;
            };
            (bp_idx, chain)
        };
        let blueprint = &self.all_bps[bp_idx];
        let fm = blueprint.def_mod.clone();
        let fname = blueprint.def_name.clone();

        let bp_binding = self.all_bps[bp_idx].binding.clone();
        let bp_ctor_cid = self.all_bps[bp_idx].ctor_cid.clone();
        let bp_ctor_callee_rid = self.all_bps[bp_idx].ctor_callee_rid.clone();
        let bp_def_mod = self.all_bps[bp_idx].def_mod.clone();
        let bp_name = self.all_bps[bp_idx].bp_name.clone();
        let bp_own_prefix = self.all_bps[bp_idx].own_prefix.clone();
        let bp_ctor_gap = self.all_bps[bp_idx].ctor_gap.clone();

        if let Some(g) = bp_ctor_gap {
            self.gaps.push(g);
            return;
        }
        // C10: duplicate blueprint or duplicate effective name
        let eff_name = reg_name.unwrap_or(bp_name);
        if !self.registered_bp_bids.insert(bp_binding.clone()) || !self.registered_bp_names.insert(eff_name.clone()) {
            self.gaps.push((Word::FactoryDuplicateBp, off_at(cx, bp_arg, &fname)));
            return;
        }
        // Check defining module hygiene
        if local.is_none() {
            check_repo_module_clean(cx, &bp_def_mod, &mut self.checked_mods, &mut self.gaps);
        }

        let effective_prefix = reg_prefix.or(bp_own_prefix);
        self.reg_places.push((scope.to_string(), bp_binding.clone(), x.i(c, "line").unwrap_or(0)));
        self.admitted_bp_ctors.insert(bp_ctor_cid);
        self.admitted_reg_bp_calls.insert(cid.to_string());
        if let Some(cr) = bp_ctor_callee_rid {
            self.read_refs.insert(cr);
        }
        self.read_refs.insert(crid.to_string());
        self.read_refs.insert(arg_rid.to_string());

        let mut qualified: Vec<String> = chain.iter().map(|(m, n)| format!("{m}.{n}")).collect();
        let canonical = format!("{fm}.{fname}");
        if local.is_none() && !qualified.contains(&canonical) {
            qualified.push(canonical);
        }
        self.targets.push(Target {
            binding: bp_binding,
            qualified,
            prefix: effective_prefix,
            owner: None,
            local_blueprint: local.is_some(),
            blueprint_name: Some(eff_name),
            reg_call: Some(cid.to_string()),
            read_refs: vec![crid.to_string(), arg_rid.to_string()],
        });
    }

    fn handle_external_call(
        &mut self,
        holder_binding: &str,
        cid: &str,
        c: &'a Made,
        callee: Option<(&str, &'a Made)>,
        holder_arg_rids: &[String],
        pl: &Place,
    ) {
        let cx = self.cx;
        let x = &cx.x;
        let dotted = x.s(c, "dotted").unwrap_or("call");
        let c_off = off_at(cx, c, dotted);

        // Non-A arguments must satisfy factory hygiene
        let mut ex_r: BTreeSet<String> = holder_arg_rids.iter().cloned().collect();
        if let Some((crid, _)) = callee {
            ex_r.insert(crid.to_string());
        }
        let mut ex_c = BTreeSet::new();
        ex_c.insert(cid.to_string());
        let before_gaps = self.gaps.len();
        self.check_hygiene(pl, holder_binding, &ex_r, &ex_c);
        if self.gaps.len() > before_gaps {
            return;
        }

        let Some((pkg, cls, full_q, meth, simple_two_part)) = resolve_external_call(cx, c) else {
            self.gaps.push((Word::FactoryExternalCallUnread, c_off));
            return;
        };

        // 1. Tier 1 (known-active): Known-Active Deny List (never eligible for stated-condition discharge)
        if self.active.packages.contains(&pkg)
            || self.active.classes.contains(&cls)
            || self.active.classes.contains(&full_q)
            || pkg == "werkzeug"
        {
            self.gaps.push((Word::FactoryExtensionActive, c_off));
            return;
        }

        // 2. Tier 2 (inert-table): Audited-Inert Extension Table (never falls through to stated-condition discharge)
        let has_pkg = self.inert.iter().any(|r| r.package == pkg);
        if has_pkg {
            let pinned_ver = pinned_library_version(self.decl, &pkg);
            let matched = simple_two_part
                && pinned_ver.as_ref().is_some_and(|ver| {
                    self.inert.iter().any(|row| {
                        row.package == pkg
                            && row.class == cls
                            && meth.as_deref().is_some_and(|m| row.methods.contains(m))
                            && row.releases.contains(ver)
                    })
                });
            if matched {
                for r in &ex_r {
                    self.read_refs.insert(r.clone());
                }
            } else {
                self.gaps.push((Word::FactoryExtensionVersionUnpinnedOrUnlisted, c_off));
            }
            return;
        }

        // 3. Tier 3 (stated-condition): Unlisted Non-Denied Standalone External Call (Customer-Stated Condition ONLY)
        let (Some(path), Some(line), Some(callee_text)) = (x.s(c, "path"), x.i(c, "line"), x.s(c, "dotted")) else {
            self.gaps.push((Word::FactoryExternalCallUnread, c_off));
            return;
        };
        for r in &ex_r {
            self.read_refs.insert(r.clone());
        }
        self.b3_calls.push(B3Call {
            call: format!("{path}:{line}"),
            callee: callee_text.to_string(),
        });
    }

    /// Check `factory hygiene(2)` and multi-file blueprint rules on every registered blueprint across ALL sent files,
    /// and admit clean unregistered orphan blueprints (`C13`).
    fn validate_all_blueprints(&mut self) {
        if self.all_bps.is_empty() {
            return;
        }
        let cx = self.cx;
        let x = &cx.x;
        let mut reg_target_prefix: BTreeMap<String, Option<String>> = BTreeMap::new();
        for t in &self.targets {
            if t.owner.is_none() {
                reg_target_prefix.insert(t.binding.clone(), t.prefix.clone());
            }
        }
        // Build map of decorator places -> decorator facts
        let mut dec_by_key: BTreeMap<(String, i64, i64, String), &'a Made> = BTreeMap::new();
        for (_, d) in x.of("syn.decorator") {
            if let (Some(p), Some(l), Some(c), Some(dt)) = (x.s(d, "path"), x.i(d, "line"), x.i(d, "col"), x.s(d, "dotted")) {
                dec_by_key.insert((p.to_string(), l, c, dt.to_string()), *d);
            }
        }
        let mut call_by_key: BTreeMap<(String, i64, i64, String), (&'b str, &'a Made)> = BTreeMap::new();
        for (cid, c) in x.of("syn.call") {
            if let (Some(p), Some(l), Some(col), Some(dt)) = (x.s(c, "path"), x.i(c, "line"), x.i(c, "col"), x.s(c, "dotted")) {
                call_by_key.insert((p.to_string(), l, col, dt.to_string()), (cid.as_str(), *c));
            }
        }

        // Resolve each reference once. The buckets retain fact order and are read in blueprint order.
        let mut references_by_blueprint = vec![Vec::new(); self.all_bps.len()];
        for (rid, reference) in x.of("syn.reference") {
            if let Some(bp_idx) = self.refers_to_any_bp(rid, reference) {
                references_by_blueprint[bp_idx].push((rid, *reference));
            }
        }

        for (bp_idx, references) in references_by_blueprint.into_iter().enumerate() {
            let bp_binding = self.all_bps[bp_idx].binding.clone();
            let bp_def_path = self.all_bps[bp_idx].def_path.clone();
            let bp_ctor_cid = self.all_bps[bp_idx].ctor_cid.clone();
            let bp_ctor_callee_rid = self.all_bps[bp_idx].ctor_callee_rid.clone();
            let bp_ctor_gap = self.all_bps[bp_idx].ctor_gap.clone();
            let is_registered = self.registered_bp_bids.contains(&bp_binding);
            let allow_empty_rule = reg_target_prefix.get(&bp_binding).is_some_and(|p| p.is_some());

            // The store node of `bp = Blueprint(...)`
            let bp_store_node = x.by_id(&bp_binding).and_then(|b| Some((x.s(b, "path")?.to_string(), x.i(b, "node")?)));
            let mut orphan_ok = !is_registered && bp_ctor_gap.is_none();
            let mut orphan_refs: Vec<String> = Vec::new();
            if let Some(cr) = &bp_ctor_callee_rid {
                orphan_refs.push(cr.clone());
            }

            for (rid, r) in references {
                let rpath = x.s(r, "path").unwrap_or("");
                let rline = x.i(r, "line").unwrap_or(0);
                let rcol = x.i(r, "col").unwrap_or(0);
                let dotted = x.s(r, "dotted").unwrap_or("");
                let ctx = x.s(r, "context").unwrap_or("load");

                // Skip the Blueprint(...) binding assignment itself
                if bp_store_node.as_ref().is_some_and(|(p, n)| p == rpath && x.i(r, "node") == Some(*n) && ctx == "store") {
                    continue;
                }
                // Skip already-validated register_blueprint argument refs
                if self.read_refs.contains(rid) {
                    continue;
                }

                let same_file = rpath == bp_def_path;
                let parts = x.i(r, "parts").unwrap_or(0);
                let last = x.s(r, "last").unwrap_or("");

                // Check if reference is inside a factory/helper scope (handled in walk_body -> skip duplicate)
                let in_factory_or_helper = self.app.factory.as_ref().is_some_and(|(fs, _)| x.s(r, "scope") == Some(fs.as_str()))
                    || self.targets.iter().any(|t| t.owner.as_ref().is_some_and(|(os, _)| x.s(r, "scope") == Some(os.as_str())));
                if in_factory_or_helper {
                    continue;
                }

                // Check importing module hygiene & single binding of B when imported into another module
                if is_registered && !same_file {
                    if let Some(rmod) = x.of("pysyn.module_name").iter().find(|(_, m)| x.s(m, "path") == Some(rpath)).and_then(|(_, m)| x.s(m, "module")) {
                        check_repo_module_clean(cx, rmod, &mut self.checked_mods, &mut self.gaps);
                        if let Some((_, rsc)) = module_scope(cx, rmod)
                            && let Some(rt) = x.s(r, "root")
                            && cx.binding_count(&rsc, rt) != Some(1)
                        {
                            self.gaps.push((Word::FactoryBlueprintMutated, off_at(cx, r, dotted)));
                            continue;
                        }
                    }
                }

                let key = (rpath.to_string(), rline, rcol, dotted.to_string());

                // C11: nested `B.register_blueprint(...)`
                if ctx == "load" && parts == 2 && last == "register_blueprint" && call_by_key.contains_key(&key) {
                    if is_registered {
                        self.gaps.push((Word::FactoryNestedBp, off_at(cx, r, dotted)));
                    } else {
                        orphan_ok = false;
                    }
                    continue;
                }

                // `B.add_url_rule(...)` is omitted from admitted list -> refused!
                if ctx == "load" && parts == 2 && last == "add_url_rule" && call_by_key.contains_key(&key) {
                    if is_registered {
                        self.gaps.push((Word::FactoryUnadmittedRouteOrBpArg, off_at(cx, r, dotted)));
                    } else {
                        orphan_ok = false;
                    }
                    continue;
                }

                // Admitted module-top-level decorators on B
                if ctx == "load"
                    && let Some(&d) = dec_by_key.get(&key)
                {
                    let def = x.s(d, "definition").and_then(|i| x.by_id(i));
                    let at_mod_top = def.is_some_and(|v| {
                        x.s(v, "written_in").is_some_and(|w| {
                            x.by_id(w).is_some_and(|sc| x.s(sc, "scope_kind") == Some("module")) && cx.view_in(v, w, None)
                        })
                    });
                    if at_mod_top && parts == 2 && SIX.contains(&last) {
                        if is_registered {
                            match validate_route_decorator_call(cx, d, last, allow_empty_rule) {
                                Ok(_) => {
                                    if let Some(v) = def
                                        && let Some(off) = view_has_attr_write(cx, v)
                                    {
                                        self.gaps.push((Word::FactoryUnadmittedRouteOrBpArg, Some(off)));
                                    } else {
                                        self.read_refs.insert(rid.clone());
                                    }
                                }
                                Err(g) => self.gaps.push(g),
                            }
                        } else {
                            orphan_refs.push(rid.clone());
                        }
                        continue;
                    }
                    if at_mod_top
                        && ((parts == 2 && (ADMITTED_BP_HOOKS.contains(&last) || ADMITTED_BP_TEMPLATE_DECS.contains(&last)))
                            || (parts == 3 && dotted.ends_with(".cli.command")))
                    {
                        if is_registered {
                            self.read_refs.insert(rid.clone());
                        } else {
                            orphan_refs.push(rid.clone());
                        }
                        continue;
                    }
                }

                // Any other use of B is off-list (`WF-32`, `WF-33` -> FactoryBpMutated; `WF-46b` -> FactoryBlueprintMutated)
                if is_registered {
                    let word = if same_file { Word::FactoryBpMutated } else { Word::FactoryBlueprintMutated };
                    self.gaps.push((word, off_at(cx, r, dotted)));
                } else {
                    orphan_ok = false;
                }
            }

            // C13: Clean unregistered orphan blueprint (`WF-12`)
            if orphan_ok {
                self.admitted_bp_ctors.insert(bp_ctor_cid);
                for r in orphan_refs {
                    self.read_refs.insert(r);
                }
            }
        }
    }
}

/// Run the full factory analysis on a validated factory `App`.
pub(super) fn analyze_factory<'a>(cx: &Ctx<'a>, p: &PyInput, decl: &[(String, Value)], app: &App, setup_call: Option<&str>) -> FactoryAnalysis<'a> {
    let x = &cx.x;
    let Some((fscope, fdef)) = &app.factory else {
        let malformed = parse_ext_call_conditions(decl).is_err();
        return FactoryAnalysis {
            targets: Vec::new(),
            direct_regs: Vec::new(),
            direct_view_defs: BTreeSet::new(),
            direct_view_refs: BTreeSet::new(),
            read_refs: BTreeSet::new(),
            admitted_bp_ctors: BTreeSet::new(),
            admitted_reg_bp_calls: BTreeSet::new(),
            gaps: Vec::new(),
            conditions_malformed: malformed,
            condition_state: "none_needed",
            stated_calls: String::new(),
            session_key_sites: Vec::new(),
            session_config_calls: BTreeSet::new(),
        };
    };

    let flask_subclasses = collect_subclasses(cx, &FLASK_CLASS);
    let bp_subclasses = collect_subclasses(cx, &BLUEPRINT_CLASS);

    // Discover module-level Blueprints and direct factory-local Blueprints.
    let mut all_bps: Vec<BpInfo> = Vec::new();
    let mut first_bp_by_binding = BTreeMap::new();
    let mut all_bp_qualified: BTreeMap<String, usize> = BTreeMap::new();
    for (bid, b) in x.of("syn.binding") {
        let Some(sc) = x.s(b, "scope") else { continue };
        let local_owner = (sc == fscope).then_some(fdef.as_str());
        if local_owner.is_none() && !x.by_id(sc).is_some_and(|s| x.s(s, "scope_kind") == Some("module")) {
            continue;
        }
        let Some(bp) = x.s(b, "path") else { continue };
        let Some(bmod) = x.of("pysyn.module_name").iter().find(|(_, m)| x.s(m, "path") == Some(bp)).and_then(|(_, m)| x.s(m, "module")) else {
            continue;
        };
        if let Some(info) = inspect_blueprint_binding(cx, bid, b, bmod, local_owner, &bp_subclasses) {
            let idx = all_bps.len();
            first_bp_by_binding.entry(bid.as_str()).or_insert(idx);
            if !info.local {
                all_bp_qualified.insert(format!("{}.{}", info.def_mod, info.def_name), idx);
            }
            all_bps.push(info);
        }
    }

    let mut az = Analyzer {
        input: p,
        cx,
        decl,
        app,
        setup_statement: setup_call.and_then(|id| x.by_id(id)).and_then(|c| x.s(c, "statement")).map(str::to_owned),
        active: active_table(p),
        inert: inert_table(p),
        reserved_attrs: reserved_app_attrs(p),
        sink_names: name_table_sinks(p),
        flask_subclasses,
        all_bps,
        first_bp_by_binding,
        all_bp_qualified,
        checked_mods: BTreeSet::new(),
        visited_helpers: BTreeSet::new(),
        registered_bp_bids: BTreeSet::new(),
        registered_bp_names: BTreeSet::new(),
        reg_places: Vec::new(),
        targets: Vec::new(),
        direct_regs: Vec::new(),
        direct_view_defs: BTreeSet::new(),
        direct_view_refs: BTreeSet::new(),
        read_refs: BTreeSet::new(),
        admitted_bp_ctors: BTreeSet::new(),
        admitted_reg_bp_calls: BTreeSet::new(),
        gaps: Vec::new(),
        b3_calls: Vec::new(),
        session_key_sites: Vec::new(),
        session_config_calls: BTreeSet::new(),
    };

    // Check module-top-level imports of the factory's own module (factory rules, `WF-30b`)
    if let Some(app_path) = x.by_id(&app.module_scope).and_then(|sc| x.s(sc, "path")) {
        for (_, imp) in x.of("syn.import") {
            if x.s(imp, "path") != Some(app_path) || x.s(imp, "scope") != Some(app.module_scope.as_str()) {
                continue;
            }
            if x.s(imp, "form") == Some("star") {
                az.gaps.push((Word::FactoryImportSideEffect, off_at(cx, imp, "*")));
                continue;
            }
            for m in imported_repo_modules(cx, imp) {
                check_repo_module_clean(cx, &m, &mut az.checked_mods, &mut az.gaps);
            }
        }
    }

    let app_ctor_stmt = x.by_id(&app.binding).and_then(|b| x.s(b, "statement"));
    let return_stmt = x
        .of("syn.statement")
        .iter()
        .find(|(_, s)| {
            x.s(s, "owner_definition") == Some(fdef.as_str())
                && matches!(x.v(s, "owner_statement"), Value::Null)
                && x.s(s, "statement_class") == Some("Return")
        })
        .map(|(i, _)| i.as_str());

    az.walk_body(&app.binding, fscope, fdef, None, "body", 0, false, app_ctor_stmt, return_stmt);
    az.validate_all_blueprints();

    az.b3_calls.sort();
    az.b3_calls.dedup();
    let conds = parse_ext_call_conditions(decl);
    let conditions_malformed = conds.is_err();
    let (condition_state, stated_calls) = if az.b3_calls.is_empty() {
        ("none_needed", String::new())
    } else if let Ok(Some(cond_set)) = conds {
        if az.b3_calls.iter().all(|b| cond_set.contains(&(b.call.clone(), b.callee.clone()))) {
            let joined = az
                .b3_calls
                .iter()
                .map(|b| format!("{} {}", b.call, b.callee))
                .collect::<Vec<_>>()
                .join(", ");
            if joined.len() <= STRING_BOUND {
                ("stated", joined)
            } else {
                ("unstated", String::new())
            }
        } else {
            ("unstated", String::new())
        }
    } else {
        ("unstated", String::new())
    };

    FactoryAnalysis {
        targets: az.targets,
        direct_regs: az.direct_regs,
        direct_view_defs: az.direct_view_defs,
        direct_view_refs: az.direct_view_refs,
        read_refs: az.read_refs,
        admitted_bp_ctors: az.admitted_bp_ctors,
        admitted_reg_bp_calls: az.admitted_reg_bp_calls,
        gaps: az.gaps,
        conditions_malformed,
        condition_state,
        stated_calls,
        session_key_sites: az.session_key_sites,
        session_config_calls: az.session_config_calls,
    }
}
