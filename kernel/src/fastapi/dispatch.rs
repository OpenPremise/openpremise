//! One completely enumerated module, one application and one protected endpoint.
//! Resolve bindings in execution order. A bearer extractor supplies a value, never
//! a successful identity check. Only a reached comparison and terminal refusal do.
use crate::guard_dominance::{Outcome, Step, denial_under_premise};
use crate::json::{self, Value};
use crate::k2::{NodeId, Tree};
use crate::pysyn::node_index;
use crate::trunk::step::PyInput;
use std::collections::{BTreeMap, BTreeSet};

#[derive(Clone, Copy, PartialEq, Eq)]
enum Framework {
    App,
    Router,
    Depends,
    Security,
    Error,
    OAuth,
    Http,
    HttpValue,
    ApiKey,
    Annotated,
    Header,
    Request,
    Environ,
}

#[derive(Clone, Copy, PartialEq, Eq)]
enum Decision {
    Denies,
    Forwards,
    Configured(i64),
    External { call: i64, marker: i64 },
    Hook { import: i64, marker: i64 },
}

#[derive(Clone, Copy)]
enum Bound {
    Library(Framework),
    App,
    Router,
    Scheme { http: bool, required: bool },
    ApiKey { required: bool },
    Predicate(Decision),
    Guard(Decision),
    ExternalGuard(i64),
    ImportedHook(i64),
    LegacyDependency(Option<Decision>),
    Endpoint,
}

pub(super) struct Read {
    pub path: String,
    pub node: i64,
    pub word: &'static str,
    pub condition: Option<(&'static str, Vec<i64>)>,
}

fn name(t: &Tree, n: NodeId) -> Option<&str> {
    (t.ty(n) == "Name").then(|| t.str_of(n, "id")).flatten()
}

fn route_text(value: &str) -> bool {
    value.starts_with('/')
        && value
            .bytes()
            .all(|b| b == b'/' || b.is_ascii_alphanumeric() || b == b'-' || b == b'_')
}

/// Literals whose construction neither evaluates a call nor reads another binding.
fn inert_literal(t: &Tree, value: NodeId) -> bool {
    let mut pending = vec![value];
    while let Some(node) = pending.pop() {
        match t.ty(node) {
            "Constant" => {}
            "List" => pending.extend(t.list(node, "elts")),
            "Dict" => {
                let keys = t.list_holes(node, "keys");
                let values = t.list(node, "values");
                if keys.len() != values.len()
                    || !keys
                        .iter()
                        .all(|key| key.and_then(|key| string(t, key)).is_some())
                {
                    return false;
                }
                pending.extend(values);
            }
            _ => return false,
        }
    }
    true
}

fn valid_header_name(value: &str) -> bool {
    !value.is_empty()
        && value
            .bytes()
            .all(|b| b.is_ascii_alphanumeric() || b == b'-')
}

fn string(t: &Tree, n: NodeId) -> Option<&str> {
    (t.ty(n) == "Constant")
        .then(|| t.str_of(n, "value"))
        .flatten()
}

/// A single absolute from-import and its actual local binding, including an explicit alias.
fn external_import(t: &Tree, stmt: NodeId) -> Option<(&str, &str)> {
    let public = |s: &str| {
        s.as_bytes().first().is_some_and(u8::is_ascii_alphabetic)
            && s.bytes().all(|b| b == b'_' || b.is_ascii_alphanumeric())
    };
    if t.ty(stmt) != "ImportFrom"
        || !matches!(t.scalar(stmt, "level"), Some(Value::Int(n)) if n == "0")
    {
        return None;
    }
    let module = t.str_of(stmt, "module")?;
    let aliases = t.list(stmt, "names");
    let [alias] = aliases.as_slice() else {
        return None;
    };
    let symbol = t.str_of(*alias, "name")?;
    let local = t.str_of(*alias, "asname").unwrap_or(symbol);
    (public(module) && public(symbol) && public(local)).then_some((module, local))
}

fn framework(module: &str, symbol: &str) -> Option<Framework> {
    use Framework::*;
    Some(match (module, symbol) {
        ("fastapi", "FastAPI") => App,
        ("fastapi", "APIRouter") => Router,
        ("fastapi", "Depends") => Depends,
        ("fastapi", "Security") => Security,
        ("fastapi", "HTTPException") => Error,
        ("fastapi", "Request") => Request,
        ("fastapi", "Header") => Header,
        ("fastapi.security", "OAuth2PasswordBearer") => OAuth,
        ("fastapi.security", "HTTPBearer") => Http,
        ("fastapi.security", "HTTPAuthorizationCredentials") => HttpValue,
        ("fastapi.security", "APIKeyHeader") => ApiKey,
        ("typing", "Annotated") => Annotated,
        ("os", "environ") => Environ,
        _ => return None,
    })
}

struct Carrier {
    name: String,
    prefix: Option<String>,
}

impl Carrier {
    fn bearer(&self) -> bool {
        self.name.eq_ignore_ascii_case("Authorization")
            && self
                .prefix
                .as_deref()
                .is_some_and(|p| p.eq_ignore_ascii_case("Bearer"))
    }

    fn plain_header(&self, name: &str) -> bool {
        self.prefix.is_none() && self.name.eq_ignore_ascii_case(name)
    }
}

struct Module<'a> {
    t: &'a Tree,
    names: BTreeMap<String, Bound>,
    app: Option<String>,
    external_module: Option<String>,
    carrier: Option<Carrier>,
    app_guards: Vec<Decision>,
    router_guards: Option<Vec<Decision>>,
    router_prefixed: bool,
    include_guards: Option<Vec<Decision>>,
    endpoint: Option<(NodeId, bool, Vec<Decision>)>,
}

impl<'tree> Module<'tree> {
    fn new(t: &'tree Tree) -> Self {
        Self {
            t,
            names: BTreeMap::new(),
            app: None,
            external_module: None,
            carrier: None,
            app_guards: Vec::new(),
            router_guards: None,
            router_prefixed: false,
            include_guards: None,
            endpoint: None,
        }
    }

    fn register_external(&mut self, module: &str) -> Option<()> {
        if self.external_module.is_some() {
            return None;
        }
        self.external_module = Some(module.to_owned());
        Some(())
    }

    fn bind(&mut self, key: &str, value: Bound) -> Option<()> {
        if key == "str" || key.starts_with("__") || self.names.contains_key(key) {
            return None;
        }
        self.names.insert(key.to_string(), value);
        Some(())
    }

    fn binding(&self, n: NodeId) -> Option<Bound> {
        self.names.get(name(self.t, n)?).copied()
    }

    fn library(&self, n: NodeId) -> Option<Framework> {
        match self.binding(n)? {
            Bound::Library(f) => Some(f),
            _ => None,
        }
    }

    fn keywords(&self, call: NodeId) -> Option<BTreeMap<&'tree str, NodeId>> {
        let mut words = BTreeMap::new();
        for kw in self.t.list(call, "keywords") {
            let k = self.t.str_of(kw, "arg")?;
            if words.insert(k, self.t.node(kw, "value")?).is_some() {
                return None;
            }
        }
        Some(words)
    }

    fn marker(&self, call: NodeId) -> Option<Bound> {
        let t = self.t;
        if t.ty(call) != "Call" || !t.list(call, "keywords").is_empty() {
            return None;
        }
        if !matches!(
            self.library(t.node(call, "func")?),
            Some(Framework::Depends | Framework::Security)
        ) {
            return None;
        }
        let args = t.list(call, "args");
        let [arg] = args.as_slice() else { return None };
        self.binding(*arg)
    }

    /// A closed dependency may decline the request or explicitly supply an absent value.
    /// OAuth2 extractors still require a supported dependent, as before.
    fn dependency(&self, marker: NodeId) -> Option<Decision> {
        match self.marker(marker)? {
            Bound::Guard(decision) => Some(decision),
            Bound::ExternalGuard(call) => Some(Decision::External {
                call,
                marker: self.t.line(marker),
            }),
            Bound::Scheme {
                http: true,
                required,
            }
            | Bound::ApiKey { required } => Some(if required {
                Decision::Denies
            } else {
                Decision::Forwards
            }),
            _ => None,
        }
    }

    fn guard_list(&self, node: Option<NodeId>) -> Option<Vec<Decision>> {
        let Some(list) = node else {
            return Some(Vec::new());
        };
        if self.t.ty(list) != "List" {
            return None;
        }
        let markers = self.t.list(list, "elts");
        if let [first, second] = markers.as_slice()
            && let Some(Bound::ImportedHook(import)) = self.marker(*first)
            && self.library(self.t.node(*first, "func")?) == Some(Framework::Depends)
            && self.library(self.t.node(*second, "func")?) == Some(Framework::Depends)
            && matches!(
                self.marker(*second),
                Some(Bound::Scheme {
                    http: true,
                    required: true
                })
            )
        {
            return Some(vec![
                Decision::Hook {
                    import,
                    marker: self.t.line(*first),
                },
                Decision::Denies,
            ]);
        }
        markers
            .into_iter()
            .map(|n| match self.dependency(n)? {
                Decision::External { .. } => None,
                decision => Some(decision),
            })
            .collect()
    }

    fn assignment(&mut self, stmt: NodeId) -> Option<()> {
        let t = self.t;
        let targets = t.list(stmt, "targets");
        let [target] = targets.as_slice() else {
            return None;
        };
        let key = name(t, *target)?;
        let call = t.node(stmt, "value")?;
        if t.ty(call) != "Call" || !t.list(call, "args").is_empty() {
            return None;
        }
        let constructor = self.library(t.node(call, "func")?)?;
        let mut kw = self.keywords(call)?;
        let bound = match constructor {
            Framework::App if self.app.is_none() => {
                // Disable the framework's generated documentation and OpenAPI routes.
                let openapi = kw.remove("openapi_url")?;
                if t.ty(openapi) != "Constant"
                    || !matches!(t.scalar(openapi, "value"), Some(Value::Null))
                {
                    return None;
                }
                let guards = self.guard_list(kw.remove("dependencies"))?;
                if !kw.is_empty() {
                    return None;
                }
                self.app_guards = guards;
                self.app = Some(key.to_owned());
                Bound::App
            }
            Framework::Router if self.router_guards.is_none() => {
                let guards = self.guard_list(kw.remove("dependencies"))?;
                if let Some(prefix) = kw.remove("prefix") {
                    let prefix = string(t, prefix)?;
                    if !prefix.is_empty() {
                        if !route_text(prefix) || prefix.ends_with('/') {
                            return None;
                        }
                        self.router_prefixed = true;
                    }
                }
                if !kw.is_empty() {
                    return None;
                }
                self.router_guards = Some(guards);
                Bound::Router
            }
            Framework::OAuth | Framework::Http | Framework::ApiKey => {
                let carrier = self.carrier.as_ref()?;
                match constructor {
                    Framework::OAuth
                        if carrier.bearer() && !string(t, kw.remove("tokenUrl")?)?.is_empty() => {}
                    Framework::Http if carrier.bearer() => {}
                    Framework::ApiKey if carrier.plain_header(string(t, kw.remove("name")?)?) => {}
                    _ => return None,
                }
                let required = match kw.remove("auto_error") {
                    None => true,
                    Some(v) if t.ty(v) == "Constant" => match t.scalar(v, "value")? {
                        Value::Bool(b) => *b,
                        _ => return None,
                    },
                    _ => return None,
                };
                if !kw.is_empty() {
                    return None;
                }
                if constructor == Framework::ApiKey {
                    Bound::ApiKey { required }
                } else {
                    Bound::Scheme {
                        http: constructor == Framework::Http,
                        required,
                    }
                }
            }
            _ => return None,
        };
        self.bind(key, bound)
    }

    /// A direct Annotated type with exactly one metadata item that resolves to Depends.
    /// Requiring the whole form prevents a nested marker or competing metadata from
    /// acquiring dispatch meaning.
    fn annotated_marker(&self, ann: NodeId, annotation: Framework) -> Option<NodeId> {
        let t = self.t;
        if t.ty(ann) != "Subscript"
            || self.library(t.node(ann, "value")?) != Some(Framework::Annotated)
        {
            return None;
        }
        let slice = t.node(ann, "slice")?;
        if t.ty(slice) != "Tuple" {
            return None;
        }
        let items = t.list(slice, "elts");
        let [ty, marker] = items.as_slice() else {
            return None;
        };
        if (name(t, *ty) != Some("str") && self.library(*ty) != Some(annotation))
            || self.library(t.node(*marker, "func")?) != Some(Framework::Depends)
        {
            return None;
        }
        self.marker(*marker)?;
        Some(*marker)
    }

    fn params(&self, f: NodeId, annotation: Framework) -> Option<(Vec<NodeId>, Vec<NodeId>)> {
        let t = self.t;
        let args = t.node(f, "args")?;
        if t.node(f, "returns").is_some()
            || !t.list(f, "type_params").is_empty()
            || t.node(args, "vararg").is_some()
            || t.node(args, "kwarg").is_some()
            || !t.list(args, "posonlyargs").is_empty()
            || !t.list(args, "kwonlyargs").is_empty()
        {
            return None;
        }
        let params = t.list(args, "args");
        let mut spellings = BTreeSet::new();
        for p in &params {
            let n = t.str_of(*p, "arg")?;
            if self.names.contains_key(n) || !spellings.insert(n) || n == "str" {
                return None;
            }
            if let Some(a) = t.node(*p, "annotation") {
                if name(t, a) != Some("str")
                    && self.library(a) != Some(annotation)
                    && self.annotated_marker(a, annotation).is_none()
                {
                    return None;
                }
            }
        }
        Some((params, t.list(args, "defaults")))
    }

    fn predicate(&self, f: NodeId, param: &str) -> Option<Decision> {
        let t = self.t;
        let body = t.list(f, "body");
        let [ret] = body.as_slice() else { return None };
        if t.ty(*ret) != "Return" {
            return None;
        }
        let cmp = t.node(*ret, "value")?;
        let ops = t.list(cmp, "ops");
        let rights = t.list(cmp, "comparators");
        let ([op], [right]) = (ops.as_slice(), rights.as_slice()) else {
            return None;
        };
        if t.ty(cmp) != "Compare"
            || t.ty(*op) != "Eq"
            || name(t, t.node(cmp, "left")?) != Some(param)
        {
            return None;
        }
        if let Some(key) = string(t, *right) {
            return (!key.is_empty()).then_some(Decision::Denies);
        }
        if t.ty(*right) != "Call" || !t.list(*right, "keywords").is_empty() {
            return None;
        }
        let callee = t.node(*right, "func")?;
        let args = t.list(*right, "args");
        let [key] = args.as_slice() else { return None };
        if t.ty(callee) == "Attribute"
            && t.str_of(callee, "attr") == Some("get")
            && self.library(t.node(callee, "value")?) == Some(Framework::Environ)
            && !string(t, *key)?.is_empty()
        {
            return Some(Decision::Configured(t.line(*right)));
        }
        None
    }

    fn denial(&self, stmt: NodeId) -> Option<()> {
        let t = self.t;
        if t.ty(stmt) != "Raise" || t.node(stmt, "cause").is_some() {
            return None;
        }
        let call = t.node(stmt, "exc")?;
        if t.ty(call) != "Call"
            || self.library(t.node(call, "func")?) != Some(Framework::Error)
            || !t.list(call, "args").is_empty()
        {
            return None;
        }
        let mut kw = self.keywords(call)?;
        let code = kw.remove("status_code")?;
        if t.ty(code) != "Constant"
            || !matches!(t.scalar(code,"value"),Some(Value::Int(s)) if s=="401" || s=="403")
        {
            return None;
        }
        if let Some(detail) = kw.remove("detail") {
            string(t, detail)?;
        }
        kw.is_empty().then_some(())
    }

    fn guard(&self, f: NodeId, param: &str, http: bool) -> Option<Decision> {
        let t = self.t;
        let body = t.list(f, "body");
        let (first, tail) = body.split_first()?;
        if t.ty(*first) != "If" || !t.list(*first, "orelse").is_empty() {
            return None;
        }
        if let [last] = tail {
            if t.ty(*last) != "Return" {
                return None;
            }
            if let Some(v) = t.node(*last, "value") {
                if name(t, v) != Some(param) && t.ty(v) != "Constant" {
                    return None;
                }
            }
        } else if !tail.is_empty() {
            return None;
        }
        let inside = t.list(*first, "body");
        let [raise] = inside.as_slice() else {
            return None;
        };
        self.denial(*raise)?;
        let test = t.node(*first, "test")?;
        if t.ty(test) != "UnaryOp" || t.ty(t.node(test, "op")?) != "Not" {
            return None;
        }
        let call = t.node(test, "operand")?;
        if t.ty(call) != "Call" || !t.list(call, "keywords").is_empty() {
            return None;
        }
        let Bound::Predicate(policy) = self.binding(t.node(call, "func")?)? else {
            return None;
        };
        let args = t.list(call, "args");
        let [value] = args.as_slice() else {
            return None;
        };
        let origin = if http {
            if t.ty(*value) != "Attribute" || t.str_of(*value, "attr")? != "credentials" {
                return None;
            }
            t.node(*value, "value")?
        } else {
            *value
        };
        (name(t, origin) == Some(param)).then_some(policy)
    }

    /// The outside binding is reached only for missing input. The productive path never imports it.
    fn external_guard(&self, f: NodeId, param: &str) -> Option<(&'tree str, i64)> {
        let t = self.t;
        let body = t.list(f, "body");
        let [outer, ret] = body.as_slice() else {
            return None;
        };
        if t.ty(*ret) != "Return" || name(t, t.node(*ret, "value")?) != Some(param) {
            return None;
        }
        let negated = |branch| {
            let test = t.node(branch, "test")?;
            (t.ty(branch) == "If"
                && t.list(branch, "orelse").is_empty()
                && t.ty(test) == "UnaryOp"
                && t.ty(t.node(test, "op")?) == "Not")
                .then(|| t.node(test, "operand"))
                .flatten()
        };
        if name(t, negated(*outer)?) != Some(param) {
            return None;
        }
        let nested = t.list(*outer, "body");
        let [import, branch] = nested.as_slice() else {
            return None;
        };
        let (module, binding) = external_import(t, *import)?;
        if param == binding || self.names.contains_key(binding) {
            return None;
        }
        let call = negated(*branch)?;
        let args = t.list(call, "args");
        let [arg] = args.as_slice() else { return None };
        if t.ty(call) != "Call"
            || name(t, t.node(call, "func")?) != Some(binding)
            || !t.list(call, "keywords").is_empty()
            || name(t, *arg) != Some(param)
        {
            return None;
        }
        let refusal = t.list(*branch, "body");
        let [raise] = refusal.as_slice() else {
            return None;
        };
        self.denial(*raise)?;
        Some((module, t.line(call)))
    }

    /// The enclosing dependency consists solely of returning its already solved prerequisite.
    fn forwarding_guard(&self, f: NodeId, param: &str, dependency: Bound) -> Option<Decision> {
        let t = self.t;
        let body = t.list(f, "body");
        let [ret] = body.as_slice() else { return None };
        if t.ty(*ret) != "Return" || name(t, t.node(*ret, "value")?) != Some(param) {
            return None;
        }
        match dependency {
            Bound::Guard(d) => Some(d),
            Bound::Scheme {
                http: true,
                required: true,
            }
            | Bound::ApiKey { required: true } => Some(Decision::Denies),
            _ => None,
        }
    }

    fn function(&mut self, f: NodeId) -> Option<()> {
        let t = self.t;
        let key = t.str_of(f, "name")?;
        let (params, defaults) = self.params(f, Framework::HttpValue)?;
        let decorators = t.list(f, "decorator_list");
        let bound = match decorators.as_slice() {
            [] => {
                let [p] = params.as_slice() else { return None };
                let param = t.str_of(*p, "arg")?;
                if t.node(*p, "annotation")
                    .is_some_and(|a| t.ty(a) == "Subscript")
                {
                    return None;
                }
                match defaults.as_slice() {
                    [] if t.ty(f) == "FunctionDef" => Bound::Predicate(self.predicate(f, param)?),
                    [def] => {
                        let marker = self.marker(*def)?;
                        if let Some(decision) = self.forwarding_guard(f, param, marker) {
                            Bound::Guard(decision)
                        } else if let Bound::Scheme { http, required } = marker {
                            if let Some(policy) = self.guard(f, param, http) {
                                if http && !required {
                                    return None;
                                }
                                Bound::Guard(if http { Decision::Denies } else { policy })
                            } else if !http
                                && !required
                                && t.node(*p, "annotation").is_none()
                                && t.ty(f) == "AsyncFunctionDef"
                            {
                                let (module, call) = self.external_guard(f, param)?;
                                self.register_external(module)?;
                                Bound::ExternalGuard(call)
                            } else {
                                return None;
                            }
                        } else {
                            return None;
                        }
                    }
                    _ => return None,
                }
            }
            [call] if self.endpoint.is_none() => {
                let attr = t.node(*call, "func")?;
                if t.ty(*call) != "Call"
                    || t.ty(attr) != "Attribute"
                    || !super::FIVE.contains(&t.str_of(attr, "attr")?)
                {
                    return None;
                }
                let router = match self.binding(t.node(attr, "value")?)? {
                    Bound::Router => true,
                    Bound::App => false,
                    _ => return None,
                };
                let args = t.list(*call, "args");
                let [arg] = args.as_slice() else { return None };
                let path = string(t, *arg)?;
                if !route_text(path) {
                    return None;
                }
                let mut kw = self.keywords(*call)?;
                let mut chain = self.guard_list(kw.remove("dependencies"))?;
                if !kw.is_empty() {
                    return None;
                }
                let first_default = params.len().checked_sub(defaults.len())?;
                for (position, param) in params.into_iter().enumerate() {
                    let default = position
                        .checked_sub(first_default)
                        .and_then(|i| defaults.get(i))
                        .copied();
                    let annotated = t
                        .node(param, "annotation")
                        .and_then(|ann| self.annotated_marker(ann, Framework::HttpValue));
                    let marker = match (default, annotated) {
                        (Some(d), None) | (None, Some(d)) => d,
                        _ => return None,
                    };
                    chain.push(self.dependency(marker)?);
                }
                let body = t.list(f, "body");
                let [ret] = body.as_slice() else { return None };
                if t.ty(*ret) != "Return" || t.ty(t.node(*ret, "value")?) != "Constant" {
                    return None;
                }
                self.endpoint = Some((*call, router, chain));
                Bound::Endpoint
            }
            _ => return None,
        };
        self.bind(key, bound)
    }

    fn include_stmt(&mut self, stmt: NodeId) -> Option<()> {
        let t = self.t;
        if self.include_guards.is_some() || !self.endpoint.as_ref()?.1 {
            return None;
        }
        let call = t.node(stmt, "value")?;
        let attr = t.node(call, "func")?;
        if t.ty(call) != "Call"
            || t.ty(attr) != "Attribute"
            || t.str_of(attr, "attr")? != "include_router"
            || !matches!(self.binding(t.node(attr, "value")?), Some(Bound::App))
        {
            return None;
        }
        let args = t.list(call, "args");
        let [router] = args.as_slice() else {
            return None;
        };
        if !matches!(self.binding(*router), Some(Bound::Router)) {
            return None;
        }
        let mut kw = self.keywords(call)?;
        let guards = self.guard_list(kw.remove("dependencies"))?;
        if !kw.is_empty() {
            return None;
        }
        self.include_guards = Some(guards);
        Some(())
    }

    fn visit(&mut self, stmt: NodeId) -> Option<()> {
        let t = self.t;
        match t.ty(stmt) {
            "ImportFrom" => {
                if !matches!(t.scalar(stmt,"level"),Some(Value::Int(s)) if s=="0") {
                    return None;
                }
                let module = t.str_of(stmt, "module")?;
                if !matches!(module, "fastapi" | "fastapi.security" | "typing" | "os") {
                    if !self.names.values().all(|b| matches!(b, Bound::Library(_))) {
                        return None;
                    }
                    let (external, local) = external_import(t, stmt)?;
                    self.register_external(external)?;
                    return self.bind(local, Bound::ImportedHook(t.line(stmt)));
                }
                for alias in t.list(stmt, "names") {
                    let symbol = t.str_of(alias, "name")?;
                    let bound = framework(module, symbol)?;
                    self.bind(
                        t.str_of(alias, "asname").unwrap_or(symbol),
                        Bound::Library(bound),
                    )?;
                }
                Some(())
            }
            "Assign" => self.assignment(stmt),
            "FunctionDef" | "AsyncFunctionDef" => self.function(stmt),
            "Expr" => self.include_stmt(stmt),
            _ => None,
        }
    }

    /// Exact missing-header behavior of a legacy Request parameter and its closed body.
    /// The inner None retains the inherited route rules for a literal-return dependency.
    fn legacy_request_guard(
        &self,
        parameter: NodeId,
        param: &str,
        header: &str,
        preceding: &[NodeId],
    ) -> Option<Option<Decision>> {
        let t = self.t;
        if self.library(t.node(parameter, "annotation")?) != Some(Framework::Request) {
            return None;
        }
        let [test] = preceding else {
            return preceding.is_empty().then_some(None);
        };
        let body = t.list(*test, "body");
        let [refusal] = body.as_slice() else {
            return None;
        };
        self.denial(*refusal)?;
        if t.ty(*test) != "If" || !t.list(*test, "orelse").is_empty() {
            return None;
        }
        let cond = t.node(*test, "test")?;
        if t.ty(cond) != "UnaryOp" || t.ty(t.node(cond, "op")?) != "Not" {
            return None;
        }
        let get = t.node(cond, "operand")?;
        let attr = t.node(get, "func")?;
        let container = t.node(attr, "value")?;
        let args = t.list(get, "args");
        let [key] = args.as_slice() else { return None };
        if t.ty(get) != "Call"
            || !t.list(get, "keywords").is_empty()
            || t.ty(attr) != "Attribute"
            || t.str_of(attr, "attr")? != "get"
            || t.ty(container) != "Attribute"
            || t.str_of(container, "attr")? != "headers"
            || name(t, t.node(container, "value")?) != Some(param)
            || !string(t, *key)?.eq_ignore_ascii_case(header)
        {
            return None;
        }
        Some(valid_header_name(header).then_some(Decision::Denies))
    }

    /// An unannotated Header(default=None) whose guard returns normally for missing input.
    fn legacy_optional_header(
        &self,
        parameter: NodeId,
        param: &str,
        header: &str,
        default: NodeId,
        preceding: &[NodeId],
    ) -> Option<Decision> {
        let t = self.t;
        if t.node(parameter, "annotation").is_some()
            || !valid_header_name(header)
            || !param.replace('_', "-").eq_ignore_ascii_case(header)
            || t.ty(default) != "Call"
            || self.library(t.node(default, "func")?) != Some(Framework::Header)
            || !t.list(default, "args").is_empty()
        {
            return None;
        }
        let kw = self.keywords(default)?;
        let none = |n| t.ty(n) == "Constant" && matches!(t.scalar(n, "value"), Some(Value::Null));
        if kw.len() != 1 || !none(*kw.get("default")?) {
            return None;
        }
        let [branch] = preceding else { return None };
        if t.ty(*branch) != "If" || !t.list(*branch, "orelse").is_empty() {
            return None;
        }
        let body = t.list(*branch, "body");
        let [returned] = body.as_slice() else {
            return None;
        };
        if t.ty(*returned) != "Return" || !none(t.node(*returned, "value")?) {
            return None;
        }
        let test = t.node(*branch, "test")?;
        let ops = t.list(test, "ops");
        let comparators = t.list(test, "comparators");
        let ([op], [right]) = (ops.as_slice(), comparators.as_slice()) else {
            return None;
        };
        (t.ty(test) == "Compare"
            && t.ty(*op) == "NotEq"
            && name(t, t.node(test, "left")?) == Some(param)
            && !string(t, *right)?.is_empty())
        .then_some(Decision::Forwards)
    }

    // The inherited request-header rows read a different family of programs. Top-level
    // construction, parameter defaults and decorators still execute in source order.
    fn legacy_definition(&mut self, f: NodeId, header: &str) -> Option<()> {
        let t = self.t;
        let (params, defaults) = self.params(f, Framework::Request)?;
        let body = t.list(f, "body");
        let (ret, preceding) = body.split_last()?;
        let value = t.node(*ret, "value")?;
        if t.ty(*ret) != "Return" || !inert_literal(t, value) {
            return None;
        }
        let decorators = t.list(f, "decorator_list");
        let binding = match decorators.as_slice() {
            [] => {
                let [parameter] = params.as_slice() else {
                    return None;
                };
                let param = t.str_of(*parameter, "arg")?;
                let decision =
                    match defaults.as_slice() {
                        [] => self.legacy_request_guard(*parameter, param, header, preceding)?,
                        [default] => Some(self.legacy_optional_header(
                            *parameter, param, header, *default, preceding,
                        )?),
                        _ => return None,
                    };
                Bound::LegacyDependency(decision)
            }
            [call] if self.endpoint.is_none() && preceding.is_empty() => {
                let receiver = t.node(*call, "func")?;
                let args = t.list(*call, "args");
                let [route] = args.as_slice() else {
                    return None;
                };
                let route = string(t, *route)?;
                if t.ty(*call) != "Call"
                    || !t.list(*call, "keywords").is_empty()
                    || t.ty(receiver) != "Attribute"
                    || !super::FIVE.contains(&t.str_of(receiver, "attr")?)
                    || !matches!(self.binding(t.node(receiver, "value")?), Some(Bound::App))
                    || !route.starts_with('/')
                    || params.len() != defaults.len()
                {
                    return None;
                }
                // FastAPI() installs its documentation routes before the application's route.
                let mut exact = route_text(route)
                    && !matches!(route, "/docs" | "/docs/oauth2-redirect" | "/redoc");
                let mut chain = Vec::new();
                for (param, default) in params.iter().zip(defaults) {
                    if t.node(*param, "annotation").is_some() {
                        return None;
                    }
                    let Bound::LegacyDependency(decision) = self.marker(default)? else {
                        return None;
                    };
                    exact &= self.library(t.node(default, "func")?) == Some(Framework::Depends);
                    chain.extend(decision);
                }
                if !exact {
                    chain.clear();
                }
                self.endpoint = Some((*call, false, chain));
                Bound::Endpoint
            }
            _ => return None,
        };
        self.bind(t.str_of(f, "name")?, binding)
    }
}

pub(super) fn legacy_startup(
    input: &PyInput,
    facts: &super::Facts,
    path: &String,
) -> Option<Option<Read>> {
    let carrier = header(input)?;
    // A presence test of the entire header cannot establish presence of a token after a scheme prefix.
    if carrier.prefix.is_some() {
        return None;
    }
    let tree = input
        .loaded
        .arenas
        .get(input.loaded.view.trees.get(path)?)?;
    let mut module = Module::new(tree);
    for stmt in tree.list(NodeId(0), "body") {
        match tree.ty(stmt) {
            "ImportFrom" if tree.str_of(stmt, "module") == Some("fastapi") => module.visit(stmt)?,
            "Assign" if module.app.is_none() => {
                let targets = tree.list(stmt, "targets");
                let [target] = targets.as_slice() else {
                    return None;
                };
                let call = tree.node(stmt, "value")?;
                if tree.ty(call) != "Call"
                    || !tree.list(call, "args").is_empty()
                    || !tree.list(call, "keywords").is_empty()
                    || module.library(tree.node(call, "func")?) != Some(Framework::App)
                {
                    return None;
                }
                let key = name(tree, *target)?;
                module.bind(key, Bound::App)?;
                module.app = Some(key.to_owned());
            }
            "AsyncFunctionDef" => module.legacy_definition(stmt, &carrier.name)?,
            _ => return None,
        }
    }
    selected_app(input, facts, path, &module)?;
    let (call, _, chain) = module.endpoint?;
    let word = if chain.contains(&Decision::Denies) {
        "denies"
    } else if chain.contains(&Decision::Forwards) {
        "reaches"
    } else {
        return Some(None);
    };
    Some(Some(Read {
        path: path.clone(),
        node: i64::from(*node_index::number(tree)?.get(&call.0)?),
        word,
        condition: None,
    }))
}

/// Source import identity and module startup must describe the same repository.
pub(super) fn entry_path(input: &PyInput) -> Option<&String> {
    use crate::trunk::step::{Entries, Member};
    if !crate::trunk::walk_left_out::all_files_named(&input.walk_left_out) {
        return None;
    }
    let Member::Handed(counts) = &input.walk_left_out else {
        return None;
    };
    if !matches!(counts.get("folders_with_no_listed_file"), Some(Value::Int(n)) if n == "0") {
        return None;
    }
    let Entries::Handed(entries) = &input.entries else {
        return None;
    };
    let mut source = None;
    for entry in entries {
        let path = entry.path.as_ref()?;
        entry.sha256.as_ref()?;
        entry.byte_count?;
        match path.as_str() {
            "main.py" | "app.py" | "app/main.py" | "src/main.py" | "src/app.py" => {
                if source.replace(path).is_some() {
                    return None;
                }
            }
            ".python-version" | "requirements.txt" | "requirements.md" | "README.md"
            | "LICENSE" | "declaration.json" => {}
            _ => return None,
        }
    }
    let source = source?;
    let files: Vec<_> = input
        .files
        .iter()
        .filter(|f| f.path.as_deref().is_none_or(|p| p.ends_with(".py")))
        .collect();
    let [file] = files.as_slice() else {
        return None;
    };
    (file.word == "accepted" && file.path.as_ref() == Some(source)).then_some(source)
}

fn selected_app(input: &PyInput, facts: &super::Facts, path: &str, module: &Module) -> Option<()> {
    let decl = super::declaration(input)?;
    let app = module.app.as_deref()?;
    let module_fact = super::module_of(facts, path).ok()??;
    let module_name = facts.s(module_fact, "module").ok()??;
    if let Some(objects) = json::get(&decl, "app_objects") {
        let Value::Arr(objects) = objects else {
            return None;
        };
        let mut seen = BTreeSet::new();
        let mut selected = false;
        for object in objects {
            let Value::Obj(obj) = object else { return None };
            let name = json::get(obj, "name")?.as_str()?;
            if obj.len() != 3
                || json::get(obj, "module")?.as_str()? != module_name
                || !seen.insert(name)
            {
                return None;
            }
            match (json::get(obj, "kind")?.as_str()?, module.names.get(name)?) {
                ("app", Bound::App) if name == app => selected = true,
                ("router", Bound::Router) => {}
                _ => return None,
            }
        }
        if !selected {
            return None;
        }
    } else if app != "app" {
        return None;
    }
    Some(())
}

fn header(input: &PyInput) -> Option<Carrier> {
    let decl = super::declaration(input)?;
    let Value::Arr(carriers) = json::get(&decl, "credentials")? else {
        return None;
    };
    let [Value::Obj(carrier)] = carriers.as_slice() else {
        return None;
    };
    let text = |key| json::get(carrier, key).and_then(Value::as_str);
    let name = text("carrier_name")?;
    if text("carrier")? != "header" || name.is_empty() || text("id")?.is_empty() {
        return None;
    }
    let prefix = match json::get(carrier, "scheme_prefix")? {
        Value::Null => None,
        Value::Str(s) => Some(s.clone()),
        _ => return None,
    };
    Some(Carrier {
        name: name.to_owned(),
        prefix,
    })
}

/// Bind the declared external policy to the exact local lock line. The deployment's selected
/// Python module and the policy's behavior remain the two questions in the customer assumption.
fn policy_pinned(input: &PyInput, module: &str) -> Option<()> {
    use crate::pysyn::{pinned_package::normal, release_stores::library_names};
    let expected = normal(module)?;
    let runtime_names = library_names(input.tables.get("interpreter-library-names.json")?).ok()?;
    if matches!(
        expected.as_str(),
        "fastapi" | "starlette" | "app" | "main" | "src"
    ) || runtime_names
        .iter()
        .any(|name| name.eq_ignore_ascii_case(module))
    {
        return None;
    }
    let decl = super::declaration(input)?;
    let Value::Arr(libs) = json::get(&decl, "libraries")? else {
        return None;
    };
    let file = input
        .loaded
        .sources
        .rows
        .iter()
        .find(|r| r.path == "requirements.txt")?;
    let files = std::str::from_utf8(file.bytes.as_deref()?).ok()?;
    let lines: Vec<_> = files.lines().collect();
    if libs.len() != 3 || lines.len() != libs.len() {
        return None;
    }
    let mut seen = BTreeSet::new();
    for lib in libs {
        let Value::Obj(m) = lib else { return None };
        let name = json::get(m, "name")?.as_str()?;
        let version = json::get(m, "version")?.as_str()?;
        let locator = json::get(m, "lock_locator")?.as_str()?;
        let normalized = normal(name)?;
        if m.len() != 3
            || !(matches!(normalized.as_str(), "fastapi" | "starlette") || normalized == expected)
            || !seen.insert(normalized.clone())
        {
            return None;
        }
        let components: Vec<_> = version.split('.').collect();
        if components.len() != 3
            || !components
                .iter()
                .all(|s| !s.is_empty() && s.bytes().all(|b| b.is_ascii_digit()))
        {
            return None;
        }
        let number: usize = locator.strip_prefix("requirements.txt:")?.parse().ok()?;
        let line = lines.get(number.checked_sub(1)?)?;
        let (locked_name, locked_version) = line.split_once("==")?;
        if locator != format!("requirements.txt:{number}")
            || normal(locked_name)? != normalized
            || locked_version != version
        {
            return None;
        }
    }
    Some(())
}

pub(super) fn read(input: &PyInput, facts: &super::Facts, path: &String) -> Option<Read> {
    let carrier = header(input)?;
    if carrier.prefix.is_some() && !carrier.bearer() {
        return None;
    }
    let tree = input
        .loaded
        .arenas
        .get(input.loaded.view.trees.get(path)?)?;
    let mut module = Module::new(tree);
    module.carrier = Some(carrier);
    for stmt in tree.list(NodeId(0), "body") {
        module.visit(stmt)?;
    }
    selected_app(input, facts, path, &module)?;
    // Existing public-route labels describe the route at its decorator.
    // With a prefix, keep the decision open if those labels would affect it.
    if module.router_prefixed && json::get(&super::declaration(input)?, "public_routes").is_some() {
        return None;
    }
    if module
        .carrier
        .as_ref()
        .is_some_and(|carrier| !carrier.bearer())
        && !module
            .names
            .values()
            .any(|bound| matches!(bound, Bound::ApiKey { .. }))
    {
        return None;
    }
    let (call, router, local) = module.endpoint?;
    if module
        .names
        .values()
        .any(|b| matches!(b, Bound::ImportedHook(_)))
    {
        if router
            || !module.app_guards.is_empty()
            || !matches!(local.as_slice(), [Decision::Hook { .. }, Decision::Denies])
            || !module.names.values().all(|b| {
                matches!(
                    b,
                    Bound::Library(_)
                        | Bound::App
                        | Bound::Endpoint
                        | Bound::Scheme {
                            http: true,
                            required: true
                        }
                        | Bound::ImportedHook(_)
                )
            })
            || module
                .names
                .values()
                .filter(|b| matches!(b, Bound::Scheme { .. }))
                .count()
                != 1
        {
            return None;
        }
        policy_pinned(input, module.external_module.as_deref()?)?;
    }
    let mut guards = module.app_guards;
    if router {
        guards.extend(module.include_guards?);
        guards.extend(module.router_guards?);
    } else if module.router_guards.is_some() || module.include_guards.is_some() {
        return None;
    }
    guards.extend(local);
    if guards
        .iter()
        .any(|d| matches!(d, Decision::External { .. }))
    {
        if router || guards.len() != 1 {
            return None;
        }
        policy_pinned(input, module.external_module.as_deref()?)?;
    }
    // These exact predicates can only deny or forward. A read denial closes
    // the chain even when an earlier conditional predicate might pass. When
    // all are conditional, one named configuration is sufficient.
    let first_condition = guards
        .iter()
        .find(|d| !matches!(d, Decision::Denies | Decision::Forwards))
        .copied();
    let steps = guards.iter().map(|d| match d {
        Decision::Denies => (Step::Deny, Step::Deny),
        Decision::Forwards => (Step::Forward, Step::Forward),
        Decision::Configured(_) if Some(*d) == first_condition => (Step::DenyOrForward, Step::Deny),
        Decision::Configured(_) => (Step::DenyOrForward, Step::DenyOrForward),
        Decision::External { .. } => (Step::Unresolved, Step::Deny),
        Decision::Hook { .. } => (Step::Unresolved, Step::Forward),
    });
    let (outcome, assumed) = denial_under_premise(steps, Outcome::Reaches);
    let word = match (outcome, assumed) {
        (Outcome::Denied, true) => "conditional_denial",
        (Outcome::Denied, false) => "denies",
        (Outcome::Reaches, false) => "reaches",
        _ => return None,
    };
    Some(Read {
        path: path.clone(),
        node: i64::from(*node_index::number(tree)?.get(&call.0)?),
        word,
        condition: match (assumed, first_condition) {
            (true, Some(Decision::Configured(line))) => {
                Some(("fastapi.deployment_bearer_value", vec![line]))
            }
            (true, Some(Decision::External { call, marker })) => {
                Some(("fastapi.external_missing_bearer_policy", vec![call, marker]))
            }
            (true, Some(Decision::Hook { import, marker })) => Some((
                "fastapi.external_bearer_hook_preserves_dispatch",
                vec![import, marker],
            )),
            _ => None,
        },
    })
}
