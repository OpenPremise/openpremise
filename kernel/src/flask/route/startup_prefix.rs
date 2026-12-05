//! Registration and extension setup require a completed startup prefix. Keep only operations whose
//! successful evaluation follows from an earlier binding and the release model.
mod inert_imports;

use super::Ctx;
use crate::json::Value;
use crate::k2::{NodeId, Tree};
use crate::trunk::step::PyInput;
use std::collections::{BTreeMap, BTreeSet};

#[derive(Clone, Copy, PartialEq, Eq)]
enum Binding {
    Flask,
    BlueprintClass,
    Blueprint(NodeId),
    OperatingSystem,
    EnvironmentString,
    Timedelta,
    ManagerClass,
    Mixin,
    MemberClass,
    App,
    Manager,
    Functools,
    Wraps,
    LoginGuard,
    ExternalWrapper(NodeId),
    Guard(NodeId),
    GuardFactory(NodeId),
    Function(Callable),
    External,
    Ordinary,
}

fn valid_url_rule(rule: &str) -> bool {
    if !rule.starts_with('/') {
        return false;
    }
    let mut in_param = false;
    let mut seg_len = 0usize;
    for b in rule.bytes() {
        if in_param {
            match b {
                b'>' => {
                    if seg_len == 0 {
                        return false;
                    }
                    in_param = false;
                    seg_len = 0;
                }
                b'<' => return false,
                b if b.is_ascii_alphanumeric() || b == b'_' || b == b':' => seg_len += 1,
                _ => return false,
            }
        } else {
            match b {
                b'<' => {
                    in_param = true;
                    seg_len = 0;
                }
                b'>' => return false,
                b if b.is_ascii_alphanumeric() || b"/-._~".contains(&b) => {}
                _ => return false,
            }
        }
    }
    !in_param
}

// The same source definition can produce distinct callable objects as its
// decorators run. Flask checks both the endpoint name and object identity.
#[derive(Clone, Copy, PartialEq, Eq)]
struct Callable {
    definition: i64,
    name_from: NodeId,
    layers: usize,
}

#[derive(Default)]
pub(super) struct Trace {
    pub(super) setups: BTreeSet<i64>,
    pub(super) views: BTreeSet<(i64, i64)>,
    pub(super) complete: bool,
    pub(super) wrappers: BTreeMap<(String, i64), crate::flask::AssumedSite>,
    pub(super) external_imports: BTreeSet<(String, i64)>,
    pub(super) checked_value_refs: BTreeSet<i64>,
}

/// Constructor, config update and mount sites already tied to this factory by its inventory reader.
#[derive(Default)]
pub(super) struct FactorySites {
    pub(super) config_updates: BTreeSet<i64>,
    pub(super) blueprint_constructors: BTreeSet<i64>,
    pub(super) blueprint_mounts: BTreeSet<i64>,
}

struct Blueprint {
    name: String,
    views: Vec<(String, Callable, NodeId)>,
}

struct Prefix<'a, 'facts> {
    cx: &'a Ctx<'facts>,
    input: &'a PyInput,
    allow_external: bool,
    imports: inert_imports::Checked,
    path: &'a str,
    tree: &'a Tree,
    index: BTreeMap<u32, u32>,
    bindings: BTreeMap<String, Binding>,
    constructor: i64,
    static_rule: bool,
    candidates: &'a BTreeSet<i64>,
    endpoints: BTreeMap<String, (i64, usize)>,
    factory_sites: &'a FactorySites,
    blueprints: BTreeMap<NodeId, Blueprint>,
    mounted_blueprints: BTreeSet<NodeId>,
    trace: Trace,
    pending_wrappers: BTreeSet<u32>,
}

impl Prefix<'_, '_> {
    fn binding(&self, node: NodeId) -> Option<Binding> {
        self.bindings.get(self.tree.str_of(node, "id")?).copied()
    }

    fn external_wrapper_import(&self, module: &str, alias: NodeId) -> bool {
        let x = &self.cx.x;
        if module.contains('.') || matches!(module, "flask" | "flask_login" | "werkzeug" | "functools") { return false; }
        let Some(at) = self.index.get(&alias.0) else { return false };
        let mut targets = x.of("syn.import_target").iter().filter(|(_, t)| x.s(t, "site_path") == Some(self.path)
            && x.i(t, "node") == Some(i64::from(*at)));
        let mut bindings = x.of("syn.binding").iter().filter(|(_, b)| x.s(b, "path") == Some(self.path)
            && x.i(b, "node") == Some(i64::from(*at)) && x.s(b, "construct") == Some("import_from"));
        let Some((bid, binding)) = bindings.next() else { return false };
        if bindings.next().is_some() || x.s(binding, "scope").zip(x.s(binding, "name"))
            .and_then(|(scope, name)| self.cx.binding_count(scope, name)) != Some(1) { return false; }
        let uses: Vec<_> = x.of("syn.reference").iter().filter(|(rid, _)| self.cx.site(rid)
            .and_then(|site| x.s(site, "site")) == Some(bid.as_str())).collect();
        if uses.is_empty() || !uses.iter().all(|(_, reference)| x.s(reference, "path") == Some(self.path)
            && x.s(reference, "form") == Some("name") && x.of("syn.decorator").iter().any(|(_, d)|
                x.s(d, "path") == Some(self.path) && x.i(d, "node") == x.i(reference, "node")
                && x.b(d, "is_call") == Some(false))) { return false; }
        matches!((targets.next(), targets.next()), (Some((_, target)), None)
            if target.status == crate::trunk::step::Status::Known && x.b(target, "outside_input") == Some(true)
            && x.s(target, "module") == Some(module))
            && x.of("pysyn.pinned_package").iter().any(|(_, pin)| pin.status == crate::trunk::step::Status::Known
                && x.s(pin, "package") == Some(module) && x.s(pin, "release").is_some())
    }

    fn wrap(&self, callable: &mut Callable, nested: NodeId) -> Option<()> {
        let t = self.tree;
        let decorators = t.list(nested, "decorator_list");
        match decorators.as_slice() {
            [] => callable.name_from = nested,
            [call] => {
                let helper = t.node(*call, "func")?;
                let std_wraps = match t.ty(helper) {
                    "Name" => self.binding(helper) == Some(Binding::Wraps),
                    "Attribute" => {
                        t.str_of(helper, "attr") == Some("wraps")
                            && self.binding(t.node(helper, "value")?) == Some(Binding::Functools)
                    }
                    _ => false,
                };
                if !std_wraps {
                    return None;
                }
            }
            _ => return None,
        }
        callable.layers += 1;
        Some(())
    }

    fn install(&mut self, name: &str, view: Callable, site: NodeId) -> Option<()> {
        let identity = (view.definition, view.layers);
        if self
            .endpoints
            .insert(name.to_string(), identity)
            .is_some_and(|old| old != identity)
        {
            return None;
        }
        self.trace
            .views
            .insert((view.definition, i64::from(*self.index.get(&site.0)?)));
        Some(())
    }

    fn index_of(&self, node: NodeId) -> Option<i64> {
        self.index.get(&node.0).copied().map(i64::from)
    }

    fn builtin(&self, node: NodeId, name: &str) -> bool {
        let t = self.tree;
        t.ty(node) == "Name" && t.str_of(node, "id") == Some(name) && !self.bindings.contains_key(name)
    }

    fn record_value_reference(&mut self, node: NodeId) -> Option<()> {
        let at = self.index_of(node)?;
        self.trace.checked_value_refs.insert(at);
        Some(())
    }

    fn mount(&mut self, call: NodeId, args: &[NodeId], kwargs: &[NodeId]) -> Option<()> {
        let t = self.tree;
        let callee = t.node(call, "func")?;
        if t.str_of(callee, "attr") != Some("register_blueprint")
            || self.binding(t.node(callee, "value")?) != Some(Binding::App) {
            return None;
        }
        let [target] = args else { return None };
        let Binding::Blueprint(id) = self.binding(*target)? else { return None };
        let blueprint = self.blueprints.remove(&id)?;
        let mut mounted_name = blueprint.name;
        for &kw in kwargs {
            match t.str_of(kw, "arg")? {
                "name" => mounted_name = t.str_of(t.node(kw, "value")?, "value")?.to_owned(),
                "url_prefix" => {}
                _ => return None,
            }
        }
        if !self.mounted_blueprints.insert(id) {
            return None;
        }
        for (endpoint, view, site) in blueprint.views {
            self.install(&format!("{mounted_name}.{endpoint}"), view, site)?;
        }
        Some(())
    }

    /// A module startup check can stop with a direct raise. Under the explicit successful
    /// startup premise it has no further effects. A call or store elsewhere stays unread.
    fn key_length_check(&mut self, statement: NodeId) -> Option<()> {
        let t = self.tree;
        let body = t.list(statement, "body");
        let [raise] = body.as_slice() else { return None };
        if t.ty(*raise) != "Raise" || t.node(*raise, "cause").is_some()
            || !t.list(statement, "orelse").is_empty() {
            return None;
        }
        let exception = t.node(*raise, "exc")?;
        let error = t.node(exception, "func")?;
        let error_args = t.list(exception, "args");
        if t.ty(exception) != "Call" || !self.builtin(error, "RuntimeError")
            || !t.list(exception, "keywords").is_empty()
            || !matches!(error_args.as_slice(), [message] if t.ty(*message)=="Constant" && t.str_of(*message,"value").is_some()) {
            return None;
        }
        let test = t.node(statement, "test")?;
        let ops = t.list(test, "ops");
        let rhs = t.list(test, "comparators");
        if t.ty(test) != "Compare" || !matches!(ops.as_slice(), [op] if t.ty(*op)=="Lt")
            || !matches!(rhs.as_slice(), [limit] if t.ty(*limit)=="Constant" && matches!(t.scalar(*limit,"value"),Some(Value::Int(n)) if n.parse::<u16>().is_ok())) {
            return None;
        }
        let length = t.node(test, "left")?;
        let len = t.node(length, "func")?;
        let len_args = t.list(length, "args");
        let [encode] = len_args.as_slice() else { return None };
        if t.ty(length)!="Call" || !self.builtin(len,"len") || !t.list(length,"keywords").is_empty() {
            return None;
        }
        let encode_method = t.node(*encode,"func")?;
        let encode_args = t.list(*encode,"args");
        if t.ty(*encode)!="Call" || t.ty(encode_method)!="Attribute" || t.str_of(encode_method,"attr")!=Some("encode")
            || self.binding(t.node(encode_method,"value")?)!=Some(Binding::EnvironmentString)
            || !t.list(*encode,"keywords").is_empty()
            || !matches!(encode_args.as_slice(), [codec] if t.ty(*codec)=="Constant" && t.str_of(*codec,"value")==Some("utf-8")) {
            return None;
        }
        for n in [error, len, encode_method] {
            self.record_value_reference(n)?;
        }
        Some(())
    }

    fn recognizes_session_startup(&self) -> bool {
        !self.factory_sites.config_updates.is_empty()
    }

    fn route_args(&self, call: NodeId, direct: bool) -> Option<Option<&str>> {
        let t = self.tree;
        let callee = t.node(call, "func")?;
        let method = t.str_of(callee, "attr")?;
        let receiver = self.binding(t.node(callee, "value")?)?;
        let installed = receiver == Binding::App || (!direct && matches!(receiver, Binding::Blueprint(_)));
        if t.ty(call) != "Call" || !installed
            || !(super::SIX.contains(&method) || (direct && method == "add_url_rule"))
        {
            return None;
        }
        let args = t.list(call, "args");
        let &[rule] = args.as_slice() else {
            return None;
        };
        let rule = t.str_of(rule, "value")?;
        if self.allow_external {
            if !valid_url_rule(rule) {
                return None;
            }
        } else if !rule.starts_with('/')
            || !rule
                .bytes()
                .all(|b| b.is_ascii_alphanumeric() || b"/-._~".contains(&b))
        {
            return None;
        }
        let mut endpoint = None;
        for kw in t.list(call, "keywords") {
            let v = t.node(kw, "value")?;
            match t.str_of(kw, "arg")? {
                "endpoint" => endpoint = Some(t.str_of(v, "value")?),
                "methods" if method == "route" || method == "add_url_rule" => {
                    let methods = t.list(v, "elts");
                    if !t.is(v, &["List", "Tuple"])
                        || methods.is_empty()
                        || !methods.iter().all(|&n| {
                            t.str_of(n, "value").is_some_and(|s| {
                                !s.is_empty() && s.bytes().all(|b| b.is_ascii_alphabetic())
                            })
                        })
                    {
                        return None;
                    }
                }
                "view_func" if method == "add_url_rule" && direct => {}
                _ => return None,
            }
        }
        Some(endpoint)
    }

    fn value(&mut self, node: NodeId) -> Option<Binding> {
        use Binding::*;
        let t = self.tree;
        match t.ty(node) {
            "Constant" => Some(Ordinary),
            "Name" => self.binding(node),
            "Subscript" if self.recognizes_session_startup() => {
                let environ = t.node(node, "value")?;
                let name = t.node(node, "slice")?;
                if t.ty(environ) != "Attribute" || t.str_of(environ, "attr") != Some("environ")
                    || self.binding(t.node(environ, "value")?) != Some(OperatingSystem)
                    || t.ty(name) != "Constant" || !t.str_of(name, "value").is_some_and(|s| !s.is_empty()) {
                    return None;
                }
                self.record_value_reference(node)?;
                Some(EnvironmentString)
            }
            "Dict" => {
                let keys = t.list_holes(node, "keys");
                if !keys.iter().all(|k| {
                    k.is_some_and(|k| t.ty(k) == "Constant" && t.str_of(k, "value").is_some())
                }) {
                    return None;
                }
                for v in t.list(node, "values") {
                    self.value(v)?;
                }
                Some(Ordinary)
            }
            "Call" => {
                let at = i64::from(*self.index.get(&node.0)?);
                let callee = t.node(node, "func")?;
                let args = t.list(node, "args");
                let kwargs = t.list(node, "keywords");
                if self.factory_sites.blueprint_mounts.contains(&at) {
                    self.mount(node, &args, &kwargs)?;
                    return Some(Ordinary);
                }
                if self.factory_sites.config_updates.contains(&at) {
                    let config = t.node(callee, "value")?;
                    if t.str_of(callee, "attr") != Some("update") || t.ty(config) != "Attribute"
                        || t.str_of(config, "attr") != Some("config")
                        || self.binding(t.node(config, "value")?) != Some(App) || !args.is_empty() {
                        return None;
                    }
                    for keyword in kwargs {
                        let name = t.str_of(keyword, "arg")?;
                        let value = self.value(t.node(keyword,"value")?)?;
                        match (name, value) {
                            ("SECRET_KEY", EnvironmentString) => {}
                            ("SECRET_KEY", _) => return None,
                            (_, Ordinary | Function(_)) => {}
                            _ => return None,
                        }
                    }
                    return Some(Ordinary);
                }
                if self.recognizes_session_startup() && self.builtin(callee, "frozenset") {
                    let [items] = args.as_slice() else { return None };
                    if !kwargs.is_empty() || !t.is(*items, &["Set", "List", "Tuple"])
                        || t.list(*items, "elts").iter().any(|&item| t.ty(item) != "Constant" || t.str_of(item,"value").is_none()) {
                        return None;
                    }
                    self.record_value_reference(callee)?;
                    return Some(Ordinary);
                }
                if self.candidates.contains(&at) {
                    // The caller already checked direct statement ownership, its exact
                    // receiver, argument and release. Both names must now be available.
                    if self.binding(*args.first()?) != Some(App) {
                        return None;
                    }
                    let result = match t.ty(callee) {
                        "Name" if self.binding(callee) == Some(ManagerClass) => Manager,
                        "Attribute" if self.binding(t.node(callee, "value")?) == Some(Manager) => {
                            Ordinary
                        }
                        _ => return None,
                    };
                    self.trace.setups.insert(at);
                    return Some(result);
                }
                // Direct registration also needs a previously evaluated function.
                let view = if t.str_of(callee, "attr") == Some("add_url_rule") {
                    t.list(node, "keywords")
                        .into_iter()
                        .find(|&k| t.str_of(k, "arg") == Some("view_func"))
                        .and_then(|k| t.node(k, "value"))
                        .map(|v| (node, v))
                } else if t.ty(callee) == "Call" && args.len() == 1 && kwargs.is_empty() {
                    Some((callee, args[0]))
                } else {
                    None
                };
                if let Some((register, view)) = view {
                    let Function(id) = self.binding(view)? else {
                        return None;
                    };
                    let name = self
                        .route_args(register, true)?
                        .unwrap_or(t.str_of(id.name_from, "name")?)
                        .to_string();
                    self.install(&name, id, register)?;
                    return Some(Ordinary);
                }
                match self.binding(callee)? {
                    Flask if at == self.constructor && !self.bindings.contains_key("__name__") => {
                        if self.static_rule {
                            self.endpoints.insert("static".into(), (-1, 0));
                        }
                        Some(App)
                    }
                    BlueprintClass if self.factory_sites.blueprint_constructors.contains(&at)
                        && !self.bindings.contains_key("__name__") => {
                        let name = t.str_of(*args.first()?, "value")?.to_owned();
                        self.blueprints.insert(node, self::Blueprint { name, views: Vec::new() });
                        Some(Blueprint(node))
                    }
                    Timedelta if args.is_empty() && matches!(kwargs.as_slice(), [kw]
                        if t.str_of(*kw,"arg")==Some("minutes") && t.node(*kw,"value").is_some_and(|value|
                            matches!(t.scalar(value,"value"),Some(Value::Int(n)) if n.parse::<u32>().is_ok_and(|n| n<=1440)))) => {
                        self.record_value_reference(callee)?;
                        Some(Ordinary)
                    }
                    ManagerClass if args.is_empty() && kwargs.is_empty() => Some(Manager),
                    MemberClass if args.is_empty() && kwargs.is_empty() => Some(Ordinary),
                    _ => None,
                }
            }
            _ => None,
        }
    }

    fn statement(&mut self, st: NodeId) -> Option<()> {
        use Binding::*;
        let t = self.tree;
        match t.ty(st) {
            "Pass" => {}
            "If" if self.recognizes_session_startup() => self.key_length_check(st)?,
            "Expr" => {
                self.value(t.node(st, "value")?)?;
            }
            "Assign" => {
                let targets = t.list(st, "targets");
                let &[target] = targets.as_slice() else {
                    return None;
                };
                let value = self.value(t.node(st, "value")?)?;
                match t.ty(target) {
                    "Name" => {
                        let name = t.str_of(target, "id")?;
                        if name.starts_with("__") {
                            return None;
                        }
                        self.bindings.insert(name.into(), value);
                    }
                    "Attribute"
                        if t.str_of(target, "attr") == Some("secret_key")
                            && self.binding(t.node(target, "value")?) == Some(App) => {}
                    _ => return None,
                }
            }
            "Import" => {
                for alias in t.list(st, "names") {
                    let name = t.str_of(alias, "name")?;
                    let binding = if name == "functools" {
                        Functools
                    } else if self.allow_external && name == "flask" {
                        Ordinary
                    } else if name == "os" && self.recognizes_session_startup() {
                        OperatingSystem
                    } else {
                        self.imports.imported(
                            self.cx,
                            self.input,
                            self.path,
                            i64::from(*self.index.get(&alias.0)?),
                            name,
                            None,
                        )?;
                        Ordinary
                    };
                    self.bindings
                        .insert(t.str_of(alias, "asname").unwrap_or(name).into(), binding);
                }
            }
            "ImportFrom" => {
                if !matches!(t.scalar(st, "level"), Some(crate::json::Value::Int(n)) if n == "0") {
                    return None;
                }
                let module = t.str_of(st, "module")?;
                for alias in t.list(st, "names") {
                    let name = t.str_of(alias, "name")?;
                    let kind = match (module, name) {
                        ("__future__", "annotations") => Ordinary,
                        ("functools", "wraps") => Wraps,
                        ("flask", "Flask") => Flask,
                        ("flask", "Blueprint") => BlueprintClass,
                        ("datetime", "timedelta") if self.recognizes_session_startup() => Timedelta,
                        ("flask_login", "LoginManager") => ManagerClass,
                        ("flask_login", "UserMixin") => Mixin,
                        ("flask_login", "login_required" | "fresh_login_required") => LoginGuard,
                        (
                            "flask",
                            "session" | "abort" | "request" | "redirect" | "url_for"
                            | "current_app",
                        )
                        | ("flask_login", "current_user" | "login_user" | "logout_user") => {
                            Ordinary
                        }
                        ("werkzeug.exceptions", "abort") if self.allow_external => Ordinary,
                        _ if name != "*" && self.external_wrapper_import(module, alias) => {
                            self.pending_wrappers.insert(alias.0);
                            ExternalWrapper(alias)
                        }
                        _ => {
                            let at = i64::from(*self.index.get(&alias.0)?);
                            if self
                                .imports
                                .imported(self.cx, self.input, self.path, at, module, Some(name))
                                .is_some()
                            {
                                Ordinary
                            } else if self.allow_external
                                && !self.bindings.values().any(|b| matches!(b, App))
                                && !matches!(module, "flask" | "flask_login" | "functools" | "werkzeug")
                                && !module.starts_with("flask.")
                                && !module.starts_with("flask_login.")
                                && !module.starts_with("werkzeug.")
                                && Self::known_external_import(self.cx, self.path, at, module)
                            {
                                self.trace.external_imports.insert((self.path.to_owned(), at));
                                External
                            } else {
                                return None;
                            }
                        }
                    };
                    self.bindings
                        .insert(t.str_of(alias, "asname").unwrap_or(name).into(), kind);
                }
            }
            "ClassDef" => {
                let bases = t.list(st, "bases");
                let is_mixin = matches!(bases.as_slice(), [b] if self.binding(*b) == Some(Mixin));
                let is_plain = self.allow_external && bases.is_empty();
                if (!is_mixin && !is_plain)
                    || !t.list(st, "decorator_list").is_empty()
                    || !t.list(st, "keywords").is_empty()
                    || !t.list(st, "type_params").is_empty()
                {
                    return None;
                }
                for line in t.list(st, "body") {
                    if t.ty(line) == "Pass" {
                        continue;
                    }
                    if is_plain && t.ty(line) == "FunctionDef" {
                        let decs = t.list(line, "decorator_list");
                        let decs_ok = decs.is_empty()
                            || matches!(
                                decs.as_slice(),
                                [d] if t.ty(*d) == "Name"
                                    && t.str_of(*d, "id") == Some("staticmethod")
                                    && !self.bindings.contains_key("staticmethod")
                            );
                        let fparams = t.node(line, "args")?;
                        let defs_ok = t.list(line, "type_params").is_empty()
                            && t.list(fparams, "defaults")
                                .iter()
                                .chain(t.list(fparams, "kw_defaults").iter())
                                .all(|v| t.ty(*v) == "Constant");
                        if decs_ok && defs_ok {
                            continue;
                        }
                        return None;
                    }
                    let targets = t.list(line, "targets");
                    if t.ty(line) != "Assign"
                        || t.ty(t.node(line, "value")?) != "Constant"
                        || !matches!(targets.as_slice(), [a] if t.ty(*a) == "Name" && t.str_of(*a,"id").is_some_and(|s| !s.starts_with("__")))
                    {
                        return None;
                    }
                }
                self.bindings
                    .insert(t.str_of(st, "name")?.into(), MemberClass);
            }
            "FunctionDef" => {
                let params = t.node(st, "args")?;
                if !t.list(st, "type_params").is_empty()
                    || t.list(params, "defaults")
                        .iter()
                        .chain(t.list(params, "kw_defaults").iter())
                        .any(|v| t.ty(*v) != "Constant")
                {
                    return None;
                }
                let name = t.str_of(st, "name")?;
                let id = i64::from(*self.index.get(&st.0)?);
                let decorators = t.list(st, "decorator_list");
                let mut callable = Callable {
                    definition: id,
                    name_from: st,
                    layers: 0,
                };
                if decorators.is_empty()
                    && super::factory::wrapper_construction(self.cx, t, self.path, &self.index, st)
                        .is_some()
                {
                    let nested = *t.list(st, "body").first()?;
                    if t.list(nested, "decorator_list").len() <= 1
                        && t.list(nested, "type_params").is_empty()
                    {
                        let binding = if t.list(nested, "decorator_list").is_empty()
                            && super::factory::wrapper_construction(
                                self.cx,
                                t,
                                self.path,
                                &self.index,
                                nested,
                            )
                            .is_some()
                        {
                            let wrapper = *t.list(nested, "body").first()?;
                            if !t.list(wrapper, "type_params").is_empty() {
                                return None;
                            }
                            GuardFactory(wrapper)
                        } else {
                            Guard(nested)
                        };
                        self.bindings.insert(name.into(), binding);
                        return Some(());
                    }
                }
                let external = decorators.iter().filter(|d| t.ty(**d) == "Name" && matches!(self.binding(**d), Some(ExternalWrapper(_)))).count();
                if external > 0 {
                    if decorators.len() != 3 || external != 1 || self.route_args(decorators[0], false).is_none()
                        || !decorators[1..].iter().any(|d| matches!(self.binding(*d), Some(Guard(_) | LoginGuard)))
                    { return None; }
                }
                let mut routed = false;
                for decorator in decorators.into_iter().rev() {
                    match t.ty(decorator) {
                        "Call" => {
                            if let Some(GuardFactory(wrapper)) =
                                self.binding(t.node(decorator, "func")?)
                            {
                                let args = t.list(decorator, "args");
                                if !matches!(args.as_slice(), [arg] if t.ty(*arg) == "Constant")
                                    || !t.list(decorator, "keywords").is_empty()
                                {
                                    return None;
                                }
                                self.wrap(&mut callable, wrapper)?;
                                continue;
                            }
                            let endpoint = self
                                .route_args(decorator, false)?
                                .unwrap_or(t.str_of(callable.name_from, "name")?)
                                .to_string();
                            let receiver = t.node(t.node(decorator,"func")?, "value")?;
                            match self.binding(receiver)? {
                                App => self.install(&endpoint, callable, decorator)?,
                                Blueprint(id) => self.blueprints.get_mut(&id)?.views.push((endpoint, callable, decorator)),
                                _ => return None,
                            }
                            routed = true;
                        }
                        "Name" => match self.binding(decorator)? {
                            LoginGuard => callable.layers += 1,
                            ExternalWrapper(alias) => {
                                self.pending_wrappers.remove(&alias.0);
                                let number = i64::from(*self.index.get(&decorator.0)?);
                                let x = &self.cx.x;
                                let mut rows = x.of("syn.decorator").iter().filter(|(_, d)| x.s(d, "path") == Some(self.path)
                                    && x.i(d, "node") == Some(number));
                                let (_, d) = rows.next()?;
                                if rows.next().is_some() { return None; }
                                let site = crate::flask::AssumedSite { shape: crate::flask::SHAPE_REGISTERED_WRAPPER, path: self.path.into(), line: x.i(d, "line")? };
                                self.trace.wrappers.insert((x.s(d, "definition")?.into(), x.i(d, "index")?), site);
                                callable.layers += 1;
                            }
                            Guard(nested) => self.wrap(&mut callable, nested)?,
                            External if self.allow_external && !routed => callable.layers += 1,
                            _ => return None,
                        },
                        "Attribute"
                            if self.recognizes_session_startup() && t.str_of(decorator, "attr")==Some("before_request")
                                && matches!(self.binding(t.node(decorator,"value")?), Some(App | Blueprint(_))) => {
                            if !t.list(params,"args").is_empty() || !t.list(params,"posonlyargs").is_empty()
                                || !t.list(params,"kwonlyargs").is_empty() || t.node(params,"vararg").is_some() || t.node(params,"kwarg").is_some() {
                                return None;
                            }
                        }
                        "Attribute"
                            if t.str_of(decorator, "attr") == Some("user_loader")
                                && self.binding(t.node(decorator, "value")?) == Some(Manager) => {}
                        _ => return None,
                    }
                }
                self.bindings.insert(name.into(), Function(callable));
            }
            _ => return None,
        }
        Some(())
    }
}

impl Prefix<'_, '_> {
    fn known_external_import(cx: &Ctx, site: &str, at: i64, module: &str) -> bool {
        let x = &cx.x;
        let mut rows = x
            .of("syn.import_target")
            .iter()
            .filter(|(_, r)| x.s(r, "site_path") == Some(site) && x.i(r, "node") == Some(at));
        let Some((_, r)) = rows.next() else {
            return false;
        };
        rows.next().is_none()
            && r.status == crate::trunk::step::Status::Known
            && x.s(r, "module") == Some(module)
            && x.b(r, "outside_input") == Some(true)
    }
}

/// Visit the actual module body and (for a declared factory) its direct body.
/// A statement whose completion is unknown ends the evidence for later sites.
pub(super) fn trace(cx: &Ctx, p: &PyInput, candidates: &BTreeSet<i64>) -> Trace {
    trace_with(cx, p, candidates, false, &FactorySites::default())
}

pub(super) fn trace_with_factory_sites(
    cx: &Ctx,
    p: &PyInput,
    candidates: &BTreeSet<i64>,
    factory_sites: &FactorySites,
) -> Trace {
    trace_with(cx, p, candidates, false, factory_sites)
}

/// Variant for elevation analysis, which carries an explicit wrapper-preservation
/// or unresolved-receiver withholding for external unread imports.
pub(super) fn trace_for_elevation(cx: &Ctx, p: &PyInput, candidates: &BTreeSet<i64>) -> Trace {
    trace_with(cx, p, candidates, true, &FactorySites::default())
}

/// Variant for elevation analysis with explicit factory-local startup sites.
pub(super) fn trace_for_elevation_with_factory_sites(
    cx: &Ctx,
    p: &PyInput,
    candidates: &BTreeSet<i64>,
    factory_sites: &FactorySites,
) -> Trace {
    trace_with(cx, p, candidates, true, factory_sites)
}

fn trace_with(
    cx: &Ctx,
    p: &PyInput,
    candidates: &BTreeSet<i64>,
    allow_external: bool,
    factory_sites: &FactorySites,
) -> Trace {
    let read = || -> Option<Trace> {
        let x = &cx.x;
        let app = cx.app.as_ref()?;
        let ctor = x.by_id(&app.constructor)?;
        let path = x.s(ctor, "path")?;
        let tree = p
            .loaded
            .arenas
            .get(p.loaded.view.trees.get(&path.to_string())?)?;
        if x.of("pysyn.module_name").iter().any(|(_, m)| {
            matches!(
                x.s(m, "module"),
                Some("flask" | "flask_login" | "functools")
            ) || (allow_external && x.s(m, "module") == Some("werkzeug"))
                || (!factory_sites.config_updates.is_empty()
                    && matches!(x.s(m, "module"), Some("os" | "datetime")))
        }) {
            return None;
        }
        let mut prefix = Prefix {
            cx,
            input: p,
            allow_external,
            imports: inert_imports::Checked::default(),
            path,
            tree,
            index: crate::pysyn::node_index::number(tree)?,
            bindings: BTreeMap::new(),
            constructor: x.i(ctor, "node")?,
            static_rule: app.static_rule,
            candidates,
            endpoints: BTreeMap::new(),
            factory_sites,
            blueprints: BTreeMap::new(),
            mounted_blueprints: BTreeSet::new(),
            trace: Trace::default(),
            pending_wrappers: BTreeSet::new(),
        };
        let module = tree.list(NodeId(0), "body");
        if let Some((_, def_id)) = &app.factory {
            let at = x.i(x.by_id(def_id)?, "node")?;
            let def = *module
                .iter()
                .find(|d| prefix.index.get(&d.0).copied().map(i64::from) == Some(at))?;
            for st in module {
                // A source-proven export invokes the factory at this statement. Later
                // bindings cannot initialize globals for this invocation.
                if app.startup.as_ref().is_some_and(|s| {
                    s.path == path
                        && tree.list(st, "targets").iter().any(|n| {
                            prefix.index.get(&n.0).map(|i| i64::from(*i)) == Some(s.target)
                        })
                }) {
                    break;
                }
                prefix.statement(st)?;
            }
            let body = tree.list(def, "body");
            for &st in &body {
                if tree.ty(st) == "Return" {
                    prefix.trace.complete = Some(&st) == body.last()
                        && tree.node(st, "value").and_then(|v| prefix.binding(v))
                            == Some(Binding::App);
                    break;
                }
                if prefix.statement(st).is_none() {
                    break;
                }
            }
        } else {
            prefix.trace.complete = module.into_iter().all(|st| prefix.statement(st).is_some());
        }
        prefix.pending_wrappers.is_empty().then_some(prefix.trace)
    };
    read().unwrap_or_default()
}
