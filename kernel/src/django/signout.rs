//! Read sign-out routes from the Django URL-list facts and the Python facts they point to.
//! Findings contain source positions, without source expressions or session values.

use std::collections::{BTreeMap, BTreeSet};

use crate::json::{self, Value};
use crate::trunk::step::{Handed, Made, PyInput, Returned, Status, Stop};

use super::{Draft, Facts, declaration, finish, gap_kind, input, kind_decl, str_v};

const KIND: &str = "django.signout";
const LOGIN: &str = "django.contrib.auth.login";
const LOGOUT: &str = "django.contrib.auth.logout";
const LOGIN_VIEW: &str = "django.contrib.auth.views.LoginView";
const LOGOUT_VIEW: &str = "django.contrib.auth.views.LogoutView";
const LOGIN_REQUIRED: &str = "django.contrib.auth.decorators.login_required";
const PERMISSION: &str = "django.contrib.auth.decorators.permission_required";
const STAFF: &str = "django.contrib.admin.views.decorators.staff_member_required";
const USER_TEST: &str = "django.contrib.auth.decorators.user_passes_test";
const METHODS: &[&str] = &[
    "GET", "HEAD", "POST", "PUT", "PATCH", "DELETE", "OPTIONS", "TRACE", "CONNECT",
];
// One additional bit represents every other verb. Keep that path until a bound guard excludes it.
const ALL_METHODS: u16 = (1 << 10) - 1;

fn method_bit(method: &str) -> Option<u16> {
    METHODS.iter().position(|m| *m == method).map(|n| 1 << n)
}

const SIMPLE_JWT: &str = "rest_framework_simplejwt";
const BLACKLIST: &str = "rest_framework_simplejwt.token_blacklist";
const JWT_VIEWS: &[&str] = &[
    "rest_framework_simplejwt.views.TokenObtainPairView",
    "rest_framework_simplejwt.views.TokenObtainSlidingView",
    "rest_framework_simplejwt.views.TokenRefreshView",
    "rest_framework_simplejwt.views.TokenRefreshSlidingView",
    "rest_framework_simplejwt.views.token_obtain_pair",
    "rest_framework_simplejwt.views.token_obtain_sliding",
    "rest_framework_simplejwt.views.token_refresh",
    "rest_framework_simplejwt.views.token_refresh_sliding",
];

type F<'a> = &'a Made;

struct Reader<'a> {
    facts: Facts<'a>,
    by_id: BTreeMap<String, F<'a>>,
    by_node: BTreeMap<(&'a str, i64, &'a str), F<'a>>,
    sites: BTreeMap<&'a str, F<'a>>,
    children: BTreeMap<(&'a str, &'a str), Vec<F<'a>>>,
    arguments: BTreeMap<&'a str, Vec<F<'a>>>,
}

#[derive(Clone)]
enum Target<'a> {
    Definition(F<'a>),
    Expression(F<'a>),
    Foreign(String),
}

#[derive(Clone, Copy, PartialEq, Eq)]
enum Effect {
    Clear,
    SignIn,
    SessionEdit,
    OtherEffect,
    Passive,
    Unknown,
}

#[derive(Clone, Copy, PartialEq, Eq)]
enum Backend {
    Stock,
    Unread,
    Withheld,
}

#[derive(Clone, Copy)]
struct Path<'a> {
    clear: Option<F<'a>>,
    unread: Option<F<'a>>,
    stopped: Option<F<'a>>,
    saw_clear: bool,
    saw_signin: bool,
    methods: u16,
    rejected: bool,
    forbidden: bool,
    branch: Option<F<'a>>,
}

#[derive(Clone, Copy)]
enum Verdict<'a> {
    Holds(F<'a>),
    Uncleared(F<'a>),
    Guarded(F<'a>),
    Unread(F<'a>),
}

struct View<'a> {
    candidate: bool,
    signin: bool,
    verdict: Verdict<'a>,
}

impl<'a> Reader<'a> {
    fn new(given: &'a Handed) -> Result<Self, Stop> {
        let facts = Facts::new(given);
        let (mut by_id, mut by_node) = (BTreeMap::new(), BTreeMap::new());
        for k in [
            "syn.node",
            "syn.literal",
            "syn.definition",
            "syn.statement",
            "syn.reference",
            "syn.call",
            "syn.binding",
            "pysyn.comparison",
            "pysyn.import_link",
            "django.settings_binding",
        ] {
            for &f in facts.of(k) {
                if f.status != Status::Known {
                    continue;
                }
                by_id.insert(facts.id(f)?, f);
                if !matches!(k, "pysyn.import_link" | "django.settings_binding")
                    && let Some((p, n)) = facts.s(f, "path")?.zip(facts.i(f, "node")?)
                {
                    by_node.insert((p, n, k), f);
                }
            }
        }
        let sites = facts
            .of("syn.binding_site")
            .iter()
            .filter_map(|&f| {
                (f.status == Status::Known).then_some((facts.s(f, "reference").ok().flatten()?, f))
            })
            .collect();
        let mut children: BTreeMap<_, Vec<_>> = BTreeMap::new();
        for &f in facts.of("syn.enclosure") {
            if f.status == Status::Known
                && facts.i(f, "distance")? == Some(1)
                && let Some(k) = facts.s(f, "ancestor")?.zip(facts.s(f, "role")?)
            {
                children.entry(k).or_default().push(f);
            }
        }
        let mut arguments: BTreeMap<_, Vec<_>> = BTreeMap::new();
        for &f in facts.of("syn.call_argument") {
            if f.status == Status::Known
                && let Some(id) = facts.s(f, "call")?
            {
                arguments.entry(id).or_default().push(f);
            }
        }
        Ok(Self {
            facts,
            by_id,
            by_node,
            sites,
            children,
            arguments,
        })
    }

    fn s(&self, f: F<'a>, n: &str) -> Option<&'a str> {
        self.facts.s(f, n).ok().flatten()
    }

    fn i(&self, f: F<'a>, n: &str) -> Option<i64> {
        self.facts.i(f, n).ok().flatten()
    }

    fn b(&self, f: F<'a>, n: &str) -> Option<bool> {
        self.facts.b(f, n).ok().flatten()
    }

    fn id(&self, f: F<'a>) -> Option<String> {
        self.facts.id(f).ok()
    }

    fn at(&self, f: F<'a>, kind: &str) -> Option<F<'a>> {
        self.by_node
            .get(&(self.s(f, "path")?, self.i(f, "node")?, kind))
            .copied()
    }

    fn own(&self, f: F<'a>, name: &str) -> Option<F<'a>> {
        self.by_id.get(self.s(f, name)?).copied()
    }

    fn children(&self, f: F<'a>, role: &str) -> Vec<F<'a>> {
        let Some(id) = self.at(f, "syn.node").and_then(|n| self.id(n)) else {
            return Vec::new();
        };
        let Some(es) = self.children.get(&(id.as_str(), role)) else {
            return Vec::new();
        };
        let mut es = es.clone();
        es.sort_by_key(|&e| self.i(e, "field_index"));
        es.into_iter()
            .filter_map(|e| self.own(e, "inner"))
            .collect()
    }

    fn child(&self, f: F<'a>, role: &str) -> Option<F<'a>> {
        let xs = self.children(f, role);
        let [one] = xs.as_slice() else { return None };
        Some(*one)
    }

    fn args(&self, call: F<'a>) -> &[F<'a>] {
        self.id(call)
            .and_then(|id| self.arguments.get(id.as_str()))
            .map_or(&[], Vec::as_slice)
    }

    fn arg(&self, call: F<'a>, n: i64) -> Option<F<'a>> {
        self.args(call)
            .iter()
            .find_map(|&a| (self.i(a, "position") == Some(n)).then_some(a))
    }

    fn site(&self, reference: F<'a>) -> Option<F<'a>> {
        self.sites.get(self.id(reference)?.as_str()).copied()
    }

    fn qualified(&self, reference: F<'a>, site: F<'a>) -> Option<String> {
        let dotted = self.s(reference, "dotted")?;
        let root = self.s(reference, "root")?;
        if self
            .own(site, "site")
            .is_some_and(|b| self.s(b, "construct") == Some("import_dotted_head"))
        {
            return Some(dotted.to_owned());
        }
        Some(format!(
            "{}{}",
            self.s(site, "qualified")?,
            dotted.strip_prefix(root)?
        ))
    }

    fn definition_by_name(&self, qualified: &str) -> Option<F<'a>> {
        let (module, name) = qualified.rsplit_once('.')?;
        let mut modules = self
            .facts
            .of("pysyn.module_name")
            .iter()
            .copied()
            .filter(|&m| self.s(m, "module") == Some(module));
        let m = modules.next()?;
        if modules.next().is_some() {
            return None;
        }
        let path = self.s(m, "path")?;
        let scope = super::module_scope(&self.facts, path).ok().flatten()?;
        let mut binds = self.facts.of("syn.binding").iter().copied().filter(|&b| {
            self.s(b, "scope") == Some(scope.as_str()) && self.s(b, "name") == Some(name)
        });
        let binding = binds.next()?;
        if binds.next().is_some() {
            return None;
        }
        Some(binding)
    }

    fn target_binding(&self, binding: F<'a>, depth: u8) -> Option<Target<'a>> {
        let statement = self.own(binding, "statement")?;
        if self.s(statement, "owner_statement").is_some() {
            return None;
        }
        match self.s(binding, "construct")? {
            "function_def" | "class_def" => {
                self.at(binding, "syn.definition").map(Target::Definition)
            }
            "assign" | "annotated_assign" => {
                let value = self.child(statement, "value")?;
                if self.at(value, "syn.call").is_some() {
                    return Some(Target::Expression(value));
                }
                self.target(value, depth)
            }
            _ => None,
        }
    }

    fn target(&self, value: F<'a>, depth: u8) -> Option<Target<'a>> {
        if depth == 0 {
            return None;
        }
        let reference = self.at(value, "syn.reference")?;
        let site = self.site(reference)?;
        let qualified = self.qualified(reference, site);
        if self.s(site, "target") == Some("outside_input") {
            return qualified.map(Target::Foreign);
        }
        if let Some(q) = qualified
            && let Some(binding) = self.definition_by_name(&q)
            && let Some(target) = self.target_binding(binding, depth - 1)
        {
            return Some(target);
        }
        if self.s(reference, "form") != Some("name") {
            return None;
        }
        let mut link = self.own(site, "link");
        for _ in 0..depth {
            let Some(current) = link else { break };
            if self.s(current, "next").is_none()
                && let Some(b) = self.own(current, "site")
            {
                if let Some(t) = self.target_binding(b, depth - 1) {
                    return Some(t);
                }
                break;
            }
            link = self.own(current, "next");
        }
        let b = self.own(site, "site")?;
        self.target_binding(b, depth - 1)
    }

    fn external(&self, value: F<'a>) -> Option<String> {
        match self.target(value, 10)? {
            Target::Foreign(q) => Some(q),
            Target::Definition(_) | Target::Expression(_) => None,
        }
    }

    fn callee(&self, call: F<'a>) -> Option<F<'a>> {
        self.child(call, "func")
    }

    fn signout_name(s: &str) -> bool {
        matches!(
            s,
            "logout" | "log_out" | "log-out" | "signout" | "sign_out" | "sign-out"
        )
    }

    fn signin_name(s: &str) -> bool {
        matches!(
            s,
            "login" | "log_in" | "log-in" | "signin" | "sign_in" | "sign-in"
        )
    }

    fn route_name(s: &str) -> Option<&str> {
        s.trim_matches('/').rsplit('/').next()
    }

    fn literal_str(&self, f: F<'a>) -> Option<&'a str> {
        let literal = self.at(f, "syn.literal")?;
        if self.s(literal, "literal_type") == Some("str") {
            self.s(literal, "value_str")
        } else {
            None
        }
    }

    fn position(&self, f: F<'a>) -> Option<String> {
        Some(format!(
            "{}:{}:{}",
            self.s(f, "path")?,
            self.i(f, "line")?,
            self.i(f, "col")?
        ))
    }

    fn entries_target(&self, entry: F<'a>) -> Option<(F<'a>, Option<&'a str>)> {
        let path = self.s(entry, "path")?;
        let call = self.facts.of("syn.call").iter().copied().find(|&c| {
            self.s(c, "path") == Some(path)
                && self.i(c, "line") == self.i(entry, "line")
                && self.i(c, "col") == self.i(entry, "col")
                && self.i(c, "end_col") == self.i(entry, "end_col")
                && self.i(c, "end_line") == self.i(entry, "end_line")
        })?;
        let arg = self.arg(call, 1)?;
        let name = self.args(call).iter().find_map(|&a| {
            (self.s(a, "keyword") == Some("name"))
                .then(|| self.own(a, "value"))
                .flatten()
                .and_then(|v| self.literal_str(v))
        });
        Some((self.own(arg, "value")?, name))
    }

    fn statements(&self, owner: F<'a>, field: &str) -> Vec<F<'a>> {
        let Some(id) = self.id(owner) else {
            return Vec::new();
        };
        let kind = if owner.kind == "syn.definition" {
            "owner_definition"
        } else {
            "owner_statement"
        };
        let mut out: Vec<_> = self
            .facts
            .of("syn.statement")
            .iter()
            .copied()
            .filter(|&s| {
                self.s(s, kind) == Some(id.as_str()) && self.s(s, "body_field") == Some(field)
            })
            .collect();
        out.sort_by_key(|&s| self.i(s, "index"));
        out
    }

    fn takes_request(&self, def: F<'a>, method: bool) -> Option<&'a str> {
        let id = self.id(def)?;
        self.facts.of("syn.parameter").iter().find_map(|&p| {
            (self.s(p, "definition") == Some(id.as_str())
                && self.i(p, "index") == Some(i64::from(method))
                && matches!(
                    self.s(p, "parameter_kind"),
                    Some("positional_only" | "positional_or_keyword")
                ))
            .then(|| self.s(p, "name"))
            .flatten()
        })
    }

    fn parameter_reference(&self, reference: F<'a>, name: &str) -> bool {
        self.s(reference, "root") == Some(name)
            && self
                .site(reference)
                .and_then(|site| self.own(site, "site"))
                .is_some_and(|b| self.s(b, "construct") == Some("parameter"))
    }

    fn is_request(&self, value: F<'a>, name: &str) -> bool {
        self.at(value, "syn.reference")
            .is_some_and(|r| self.s(r, "form") == Some("name") && self.parameter_reference(r, name))
    }

    fn root_session(&self, callee: F<'a>, request: &str) -> Option<&'a str> {
        let r = self.at(callee, "syn.reference")?;
        if !self.parameter_reference(r, request) {
            return None;
        }
        self.s(r, "dotted")?
            .strip_prefix(request)?
            .strip_prefix(".session.")
    }

    fn super_member(&self, call: F<'a>) -> Option<&'a str> {
        if self.s(call, "receiver_form") != Some("call") {
            return None;
        }
        let id = self.id(self.at(call, "syn.node")?)?;
        let mut nodes = self
            .facts
            .of("syn.enclosure")
            .iter()
            .copied()
            .filter(|&e| {
                self.s(e, "ancestor") == Some(id.as_str())
                    && self.s(e, "role") == Some("func")
                    && self.i(e, "distance") == Some(2)
            })
            .filter_map(|e| {
                self.own(e, "inner")
                    .and_then(|node| self.at(node, "syn.call"))
            });
        let receiver = nodes.next()?;
        if nodes.next().is_some() {
            return None;
        }
        let base = self.at(self.callee(receiver)?, "syn.reference")?;
        (self.s(base, "root") == Some("super")
            && self.site(base).and_then(|b| self.s(b, "target")) == Some("builtin_name")
            && self.args(receiver).is_empty())
        .then(|| self.s(call, "attr"))
        .flatten()
    }

    fn effect(&self, call: F<'a>, request: &str, method: Option<&str>) -> Effect {
        let request_arg = self
            .arg(call, 0)
            .or_else(|| {
                self.args(call)
                    .iter()
                    .copied()
                    .find(|&a| self.s(a, "keyword") == Some("request"))
            })
            .and_then(|a| self.own(a, "value"));
        let with_request = request_arg.is_some_and(|v| self.is_request(v, request));
        if self.super_member(call) == method && method.is_some() && with_request {
            return Effect::Clear;
        }
        let Some(callee) = self.callee(call) else {
            return Effect::Unknown;
        };
        if self.b(call, "has_star") != Some(false) || self.b(call, "has_double_star") != Some(false)
        {
            return Effect::Unknown;
        }
        if let Some(m) = self.root_session(callee, request) {
            return if m == "flush" && self.args(call).is_empty() {
                Effect::Clear
            } else if matches!(
                m,
                "clear" | "pop" | "update" | "setdefault" | "cycle_key" | "save" | "delete"
            ) {
                Effect::SessionEdit
            } else {
                Effect::Unknown
            };
        }
        match self.external(callee).as_deref() {
            Some(LOGOUT) if with_request && self.args(call).len() == 1 => Effect::Clear,
            Some(LOGIN) if with_request => Effect::SignIn,
            Some(
                "django.contrib.auth.authenticate"
                | "django.core.mail.send_mail"
                | "django.core.mail.send_mass_mail"
                | "django.contrib.messages.add_message",
            ) => Effect::OtherEffect,
            Some(
                "django.shortcuts.redirect"
                | "django.urls.reverse"
                | "django.http.HttpResponse"
                | "django.http.response.HttpResponse"
                | "django.http.JsonResponse"
                | "django.http.response.JsonResponse"
                | "django.http.HttpResponseRedirect"
                | "django.http.response.HttpResponseRedirect",
            ) => Effect::Passive,
            _ if self.at(callee, "syn.reference").is_some_and(|r| {
                matches!(self.s(r, "dotted"), Some("print" | "open"))
                    && self.site(r).and_then(|s| self.s(s, "target")) == Some("builtin_name")
            }) =>
            {
                Effect::OtherEffect
            }
            _ => Effect::Unknown,
        }
    }

    fn request_member(&self, value: F<'a>, request: &str, member: &str) -> bool {
        self.at(value, "syn.reference").is_some_and(|r| {
            self.parameter_reference(r, request)
                && self.s(r, "dotted").and_then(|s| s.strip_prefix(request)) == Some(member)
        })
    }

    fn method_test(&self, test: F<'a>, request: &str) -> Option<u16> {
        let cmp = self.at(test, "pysyn.comparison")?;
        if self.i(cmp, "operators") != Some(1) {
            return None;
        }
        let left = self.own(cmp, "left")?;
        let right = self.own(cmp, "right")?;
        let operator = self.s(cmp, "first_operator")?;
        if matches!(operator, "In" | "NotIn") && self.request_member(left, request, ".method") {
            let allowed = self.method_list(right)?;
            return Some(if operator == "In" {
                allowed
            } else {
                ALL_METHODS ^ allowed
            });
        }
        let verb = if self.request_member(left, request, ".method") {
            self.literal_str(right)?
        } else if self.request_member(right, request, ".method") {
            self.literal_str(left)?
        } else {
            return None;
        };
        let bit = method_bit(verb)?;
        match operator {
            "Eq" => Some(bit),
            "NotEq" => Some(ALL_METHODS ^ bit),
            _ => None,
        }
    }

    fn signed_in_test(&self, test: F<'a>, request: &str) -> Option<bool> {
        if self.request_member(test, request, ".user.is_authenticated") {
            return Some(true);
        }
        if self.request_member(test, request, ".user.is_anonymous") {
            return Some(false);
        }
        let cmp = self.at(test, "pysyn.comparison")?;
        if self.s(cmp, "test_form") == Some("not") {
            let operand = self.own(cmp, "left")?;
            if self.request_member(operand, request, ".user.is_authenticated") {
                return Some(false);
            }
            if self.request_member(operand, request, ".user.is_anonymous") {
                return Some(true);
            }
        }
        None
    }

    fn allowed_methods(&self, decorator: F<'a>) -> Option<u16> {
        let call = self.at(decorator, "syn.call")?;
        if self.args(call).len() != 1 {
            return None;
        }
        let arg = self.own(self.arg(call, 0)?, "value")?;
        self.method_list(arg)
    }

    fn method_list(&self, arg: F<'a>) -> Option<u16> {
        let list = self.at(arg, "syn.literal")?;
        if !matches!(self.s(list, "literal_type"), Some("list" | "tuple")) {
            return None;
        }
        super::display_items(&self.facts, list)
            .ok()??
            .into_iter()
            .try_fold(0, |mask, item| {
                let verb = self.literal_str(item)?;
                if verb.is_empty() || verb.bytes().any(|b| b.is_ascii_lowercase()) {
                    Some(mask)
                } else {
                    Some(mask | method_bit(verb)?)
                }
            })
    }

    fn guard(&self, def: F<'a>) -> (u16, Option<Verdict<'a>>) {
        let Some(id) = self.id(def) else {
            return (ALL_METHODS, Some(Verdict::Unread(def)));
        };
        let mut methods = ALL_METHODS;
        let mut unread = None;
        for &d in self.facts.of("syn.decorator") {
            if self.s(d, "definition") != Some(id.as_str()) {
                continue;
            }
            let callee = if self.b(d, "is_call") == Some(true) {
                self.child(d, "func")
            } else {
                Some(d)
            };
            let name = callee.and_then(|v| self.external(v));
            match name.as_deref() {
                Some(PERMISSION | STAFF) => return (methods, Some(Verdict::Guarded(d))),
                Some(USER_TEST) => {
                    let restricted = self
                        .at(d, "syn.call")
                        .and_then(|c| self.arg(c, 0))
                        .and_then(|a| self.own(a, "value"))
                        .is_some_and(|expr| {
                            self.children(expr, "body").into_iter().any(|v| {
                                self.at(v, "syn.reference").is_some_and(|r| {
                                    matches!(self.s(r, "last"), Some("is_staff" | "is_superuser"))
                                })
                            })
                        });
                    if restricted {
                        return (methods, Some(Verdict::Guarded(d)));
                    }
                    unread = Some(Verdict::Unread(d));
                }
                Some(LOGIN_REQUIRED) => {}
                Some("django.views.decorators.http.require_POST")
                    if self.b(d, "is_call") == Some(false) =>
                {
                    methods &= method_bit("POST").unwrap()
                }
                Some("django.views.decorators.http.require_GET")
                    if self.b(d, "is_call") == Some(false) =>
                {
                    methods &= method_bit("GET").unwrap()
                }
                Some("django.views.decorators.http.require_safe")
                    if self.b(d, "is_call") == Some(false) =>
                {
                    methods &= method_bit("GET").unwrap() | method_bit("HEAD").unwrap()
                }
                Some("django.views.decorators.http.require_http_methods") => {
                    match self.allowed_methods(d) {
                        Some(mask) => methods &= mask,
                        None => unread = Some(Verdict::Unread(d)),
                    }
                }
                Some(
                    "django.views.decorators.csrf.csrf_protect"
                    | "django.views.decorators.cache.never_cache",
                ) => {}
                _ => unread = Some(Verdict::Unread(d)),
            }
        }
        if methods == 0 {
            return (methods, Some(Verdict::Uncleared(def)));
        }
        (methods, unread)
    }

    fn under_statement(&self, f: F<'a>, statement: F<'a>) -> bool {
        let parent = self.at(statement, "syn.node").and_then(|n| self.id(n));
        let inner = self.at(f, "syn.node").and_then(|n| self.id(n));
        parent.is_some()
            && inner.is_some()
            && self.facts.of("syn.enclosure").iter().any(|&e| {
                self.s(e, "ancestor") == parent.as_deref() && self.s(e, "inner") == inner.as_deref()
            })
    }

    fn passive_test_call(&self, call: F<'a>, request: &str) -> bool {
        let Some(reference) = self.callee(call).and_then(|c| self.at(c, "syn.reference")) else {
            return false;
        };
        self.parameter_reference(reference, request)
            && (self.request_member(reference, request, ".GET.get")
                || (self.request_member(reference, request, ".session.get")
                    && self
                        .arg(call, 0)
                        .and_then(|a| self.own(a, "value"))
                        .and_then(|v| self.literal_str(v))
                        == Some("_auth_user_id")))
            && self.b(call, "has_star") == Some(false)
            && self.b(call, "has_double_star") == Some(false)
            && self.args(call).iter().all(|&a| {
                self.own(a, "value")
                    .is_some_and(|v| self.at(v, "syn.literal").is_some())
            })
    }

    fn body(
        &self,
        def: F<'a>,
        request: &str,
        method: Option<&str>,
        methods: u16,
    ) -> (bool, bool, Verdict<'a>) {
        let start = Path {
            methods,
            rejected: false,
            forbidden: false,
            clear: None,
            unread: None,
            stopped: None,
            saw_clear: false,
            saw_signin: false,
            branch: None,
        };
        let mut paths = vec![start];
        if !self.paths(
            &self.statements(def, "body"),
            &mut paths,
            request,
            method,
            12,
        ) {
            return (false, false, Verdict::Unread(def));
        }
        let signin = paths.iter().any(|p| p.saw_signin);
        let clear = paths.iter().any(|p| p.saw_clear);
        let mut good = None;
        let mut unread = None;
        let mut refused = None;
        for p in paths {
            if p.forbidden {
                return (clear, signin, Verdict::Guarded(p.stopped.unwrap_or(def)));
            }
            if p.rejected {
                refused = p.stopped;
                continue;
            }
            match (p.clear, p.unread) {
                (_, Some(at)) => {
                    unread.get_or_insert(at);
                }
                (Some(at), None) => {
                    good.get_or_insert(at);
                }
                (None, None) => {
                    let inner_exit = p.stopped.filter(|&s| {
                        self.s(s, "statement_class") != Some("Return")
                            || self.s(s, "owner_statement").is_some()
                    });
                    let at = inner_exit.or(p.branch).or(p.stopped).unwrap_or(def);
                    return (clear, signin, Verdict::Uncleared(at));
                }
            }
        }
        let verdict = match (unread, good) {
            (Some(at), _) => Verdict::Unread(at),
            (None, Some(at)) => Verdict::Holds(at),
            _ => refused.map_or(Verdict::Unread(def), Verdict::Uncleared),
        };
        (clear, signin, verdict)
    }

    /// An adjacent plain local binding and zero-argument flush of that exact binding.
    /// The obligation still requires stock middleware and session backend.
    fn session_alias_flush(&self, assignment: F<'a>, next: F<'a>, request: &str) -> Option<F<'a>> {
        if self.s(assignment, "statement_class") != Some("Assign")
            || self.s(next, "statement_class") != Some("Expr")
            || self.i(assignment, "index")?.checked_add(1) != self.i(next, "index")
        {
            return None;
        }
        let value = self.child(assignment, "value")?;
        if self.s(self.at(value, "syn.reference")?, "form") != Some("attribute_chain")
            || !self.request_member(value, request, ".session")
        {
            return None;
        }

        let target = self.at(self.child(assignment, "targets")?, "syn.reference")?;
        if self.s(target, "form") != Some("name")
            || self.s(target, "context") != Some("store")
            || self.s(target, "root") == Some(request)
        {
            return None;
        }
        let call = self.at(self.child(next, "value")?, "syn.call")?;
        if self.i(call, "positional") != Some(0)
            || self.i(call, "keywords") != Some(0)
            || self.b(call, "has_star") != Some(false)
            || self.b(call, "has_double_star") != Some(false)
            || self.s(call, "attr") != Some("flush")
            || self.s(call, "receiver_form") != Some("name")
        {
            return None;
        }
        let callee = self.at(self.callee(call)?, "syn.reference")?;
        let binding = self.own(self.site(callee)?, "site")?;
        let scope = self.s(assignment, "scope")?;
        let assignment_id = self.id(assignment)?;
        if self.s(binding, "construct") != Some("assign")
            || self.s(binding, "scope") != Some(scope)
            || self.s(binding, "written_in") != Some(scope)
            || self.s(binding, "statement") != Some(assignment_id.as_str())
            || self.i(binding, "node") != self.i(target, "node")
            || self.s(binding, "name") != self.s(target, "root")
        {
            return None;
        }
        Some(call)
    }

    fn paths(
        &self,
        stmts: &[F<'a>],
        paths: &mut Vec<Path<'a>>,
        request: &str,
        method: Option<&str>,
        depth: u8,
    ) -> bool {
        if depth == 0 {
            return false;
        }
        let mut statements = stmts.iter().copied().peekable();
        while let Some(st) = statements.next() {
            if let Some(call) = statements
                .peek()
                .and_then(|&next| self.session_alias_flush(st, next, request))
            {
                statements.next();
                for path in paths.iter_mut().filter(|p| p.stopped.is_none()) {
                    path.saw_clear = true;
                    if path.unread.is_none() {
                        path.clear = Some(call);
                    }
                }
                continue;
            }
            if self.s(st, "statement_class") == Some("If") {
                let constant = self
                    .child(st, "test")
                    .and_then(|v| self.at(v, "syn.literal"))
                    .and_then(|l| self.b(l, "value_bool"));
                let test_unknown = self.child(st, "test").is_none_or(|v| {
                    let direct = self.at(v, "syn.call");
                    self.facts.of("syn.call").iter().copied().any(|c| {
                        (direct.is_some_and(|top| std::ptr::eq(top, c))
                            || self.under_statement(c, v))
                            && !self.passive_test_call(c, request)
                    })
                });
                let test = self.child(st, "test");
                let signed_in = test.and_then(|v| self.signed_in_test(v, request));
                let session_test = test.is_some_and(|v| {
                    self.at(v, "pysyn.comparison").is_some_and(|c| {
                        matches!(self.s(c, "first_operator"), Some("In" | "NotIn"))
                            && self.own(c, "left").and_then(|x| self.literal_str(x))
                                == Some("_auth_user_id")
                            && self
                                .own(c, "right")
                                .is_some_and(|r| self.request_member(r, request, ".session"))
                    }) || self.at(v, "syn.call").is_some_and(|c| {
                        self.passive_test_call(c, request)
                            && self.callee(c).and_then(|x| self.root_session(x, request))
                                == Some("get")
                    })
                });
                let verbs = test.and_then(|v| self.method_test(v, request));
                let mut next = Vec::new();
                for p in paths.drain(..) {
                    if p.stopped.is_some() {
                        next.push(p);
                        continue;
                    }
                    for (field, live) in [
                        ("body", constant != Some(false)),
                        ("orelse", constant != Some(true)),
                    ] {
                        let positive = field == "body";
                        let methods = p.methods
                            & verbs.map_or(
                                ALL_METHODS,
                                |v| if positive { v } else { ALL_METHODS ^ v },
                            );
                        if !live
                            || methods == 0
                            || (p.clear.is_none()
                                && p.unread.is_none()
                                && signed_in.is_some_and(|b| b != positive))
                        {
                            continue;
                        }
                        let mut branch = vec![Path {
                            methods,
                            branch: Some(st),
                            saw_signin: p.saw_signin
                                || (p.unread.is_none() && (signed_in.is_some() || session_test)),
                            unread: p.unread.or(test_unknown.then_some(st)),
                            ..p
                        }];
                        if !self.paths(
                            &self.statements(st, field),
                            &mut branch,
                            request,
                            method,
                            depth - 1,
                        ) {
                            return false;
                        }
                        next.extend(branch);
                        if next.len() > 32 {
                            return false;
                        }
                    }
                }
                *paths = next;
                continue;
            }
            for path in paths.iter_mut().filter(|p| p.stopped.is_none()) {
                self.statement(st, path, request, method);
            }
        }
        true
    }

    fn statement(&self, st: F<'a>, path: &mut Path<'a>, request: &str, method: Option<&str>) {
        let form = self.s(st, "statement_class").unwrap_or("");
        let statement_id = self.id(st);
        let expr = self.child(st, "value");
        let direct_call = expr.and_then(|v| self.at(v, "syn.call"));
        let calls: Vec<_> = self
            .facts
            .of("syn.call")
            .iter()
            .copied()
            .filter(|&c| {
                statement_id.is_some() && self.s(c, "statement") == statement_id.as_deref()
            })
            .collect();
        if form == "Raise" {
            let exc = self.child(st, "exc");
            let name = exc
                .and_then(|v| {
                    self.at(v, "syn.call")
                        .and_then(|c| self.callee(c))
                        .or(Some(v))
                })
                .and_then(|v| self.external(v));
            path.forbidden = name.as_deref() == Some("django.core.exceptions.PermissionDenied");
            // Raising, including a bare re-raise, never returns a successful sign-out response.
            path.clear = None;
            path.unread = None;
            path.stopped = Some(st);
            return;
        }
        if form == "Return"
            && calls.len() == 1
            && let Some(c) = direct_call
        {
            let name = self.callee(c).and_then(|f| self.external(f));
            let status = self
                .args(c)
                .iter()
                .copied()
                .find(|&a| self.s(a, "keyword") == Some("status"))
                .and_then(|a| self.own(a, "value"))
                .and_then(|v| self.at(v, "syn.literal"))
                .and_then(|l| self.i(l, "value_int"));
            let response = matches!(
                name.as_deref(),
                Some("django.http.HttpResponse" | "django.http.response.HttpResponse")
            );
            let literal_args = self.args(c).iter().all(|&a| {
                self.own(a, "value")
                    .and_then(|v| self.at(v, "syn.literal"))
                    .is_some_and(|l| {
                        matches!(self.s(l, "literal_type"), Some("int" | "str"))
                            || self.b(l, "all_items_literal") == Some(true)
                    })
            });
            let denied = matches!(
                name.as_deref(),
                Some(
                    "django.http.HttpResponseForbidden"
                        | "django.http.response.HttpResponseForbidden"
                )
            ) || response && status == Some(403);
            let method_refused = matches!(
                name.as_deref(),
                Some(
                    "django.http.HttpResponseNotAllowed"
                        | "django.http.response.HttpResponseNotAllowed"
                )
            ) || response && status == Some(405);
            if literal_args && (denied || method_refused) {
                path.forbidden = denied;
                path.rejected = method_refused
                    && path.unread.is_none()
                    && path
                        .branch
                        .and_then(|b| self.child(b, "test"))
                        .and_then(|t| self.method_test(t, request))
                        .is_some();
                path.clear = None;
                path.stopped = Some(st);
                return;
            }
        }
        // Only an outer call with no evaluated nested call gets an effect. The one supported exception
        // is the bound stock method returned by super().
        let effect = match direct_call {
            Some(c) if calls.len() == 1 => self.effect(c, request, method),
            Some(c) if calls.len() == 2 && self.super_member(c).is_some() => {
                self.effect(c, request, method)
            }
            _ if !calls.is_empty() => Effect::Unknown,
            _ => Effect::Passive,
        };
        path.saw_signin |= path.unread.is_none() && effect == Effect::SignIn;
        let session_store = self.facts.of("syn.reference").iter().copied().find(|&r| {
            matches!(self.s(r, "context"), Some("store" | "delete" | "update"))
                && self.parameter_reference(r, request)
                && self.s(r, "dotted").is_some_and(|d| {
                    d.strip_prefix(request)
                        .is_some_and(|x| x == ".session" || x.starts_with(".session."))
                })
                && self.under_statement(r, st)
        });
        if let Some(write) = session_store {
            if path.clear.is_none()
                || self.s(write, "key_str").is_some_and(|k| {
                    matches!(
                        k,
                        "_auth_user_id" | "_auth_user_backend" | "_auth_user_hash"
                    )
                })
            {
                path.clear = None;
                path.unread = None;
                path.stopped = Some(write);
            } else {
                path.unread = Some(write);
            }
            return;
        }
        let assignment = matches!(form, "Assign" | "AnnAssign");
        let local_target = |target| {
            self.at(target, "syn.reference").is_some_and(|r| {
                self.s(r, "form") == Some("name")
                    && self.s(r, "context") == Some("store")
                    && self.s(r, "root") != Some(request)
                    && self.facts.of("syn.binding").iter().any(|&b| {
                        self.s(b, "scope") == self.s(st, "scope")
                            && self.s(b, "statement") == statement_id.as_deref()
                            && self.s(b, "name") == self.s(r, "root")
                    })
            })
        };
        if assignment {
            let targets = self.children(
                st,
                if form == "Assign" {
                    "targets"
                } else {
                    "target"
                },
            );
            if targets.is_empty() || !targets.iter().copied().all(local_target) {
                // A descriptor, subscript store or unpack may call application code.
                if path.clear.is_none() && effect != Effect::Clear && effect != Effect::Unknown {
                    path.stopped = Some(st);
                } else {
                    path.unread = Some(st);
                }
                return;
            }
        }
        path.saw_clear |= effect == Effect::Clear;
        match (form, effect) {
            ("Expr" | "Return" | "Assign" | "AnnAssign", Effect::Clear)
                if path.unread.is_none() =>
            {
                path.clear = direct_call
            }
            (_, Effect::SignIn) | (_, Effect::OtherEffect) if path.clear.is_none() => {
                path.stopped = direct_call.or(Some(st));
            }
            (_, Effect::SignIn) => {
                path.clear = None;
                path.unread = None;
                path.stopped = direct_call.or(Some(st));
            }
            (_, Effect::SessionEdit) if path.clear.is_none() => {
                path.stopped = direct_call.or(Some(st))
            }
            (_, Effect::SessionEdit | Effect::Unknown | Effect::Clear) => {
                path.unread.get_or_insert(direct_call.unwrap_or(st));
            }
            ("Return" | "Raise" | "Pass", _) => {}
            ("Expr", _) if expr.and_then(|v| self.literal_str(v)).is_some() => {}
            ("Assign" | "AnnAssign", Effect::Passive)
                if expr.is_some_and(|v| {
                    self.at(v, "syn.literal").is_some_and(|l| {
                        matches!(
                            self.s(l, "literal_type"),
                            Some("int" | "str" | "none" | "bool")
                        ) || self.b(l, "all_items_literal") == Some(true)
                    }) || self.at(v, "syn.call").is_some()
                }) => {}
            _ => {
                path.unread.get_or_insert(st);
            }
        }
        if matches!(form, "Return" | "Raise") {
            path.stopped.get_or_insert(st);
        }
    }

    /// Read the stock credential writer independently of sign-out body effects.
    /// The returned principal must be both tested and passed to login, with no intervening work.
    fn stock_issuer(&self, def: F<'a>, request: &str) -> Option<()> {
        let statements = self.statements(def, "body");
        let [assign, branch, ..] = statements.as_slice() else { return None };
        if self.s(assign, "statement_class") != Some("Assign")
            || self.s(branch, "statement_class") != Some("If")
            || self.i(assign, "index") != Some(0)
            || self.i(branch, "index") != Some(1)
        {
            return None;
        }

        let target = self.at(self.child(assign, "targets")?, "syn.reference")?;
        if self.s(target, "form") != Some("name") || self.s(target, "root") == Some(request) {
            return None;
        }
        let call = self.at(self.child(assign, "value")?, "syn.call")?;
        let authentication = self.external(self.callee(call)?)?;
        if authentication != "django.contrib.auth.authenticate"
            || self.b(call, "has_star") != Some(false)
            || self.b(call, "has_double_star") != Some(false)
            || self.i(call, "positional") != Some(1)
            || self.i(call, "keywords") != Some(2)
            || !self.is_request(self.own(self.arg(call, 0)?, "value")?, request)
        {
            return None;
        }
        let [a, b] = self.args(call).iter().copied()
            .filter(|&arg| self.s(arg, "keyword").is_some())
            .collect::<Vec<_>>()
            .try_into().ok()?;
        let reads_post = |arg| {
            let key = self.s(arg, "keyword")?;
            let value = self.own(arg, "value")?;
            let reference = self.at(value, "syn.reference")?;
            (matches!(key, "username" | "password")
                && self.s(reference, "form") == Some("subscript_on_chain")
                && self.s(reference, "key_str") == Some(key)
                && self.request_member(value, request, ".POST"))
                .then_some(())
        };
        reads_post(a)?;
        reads_post(b)?;
        if self.s(a, "keyword") == self.s(b, "keyword") {
            return None;
        }

        let scope = self.s(assign, "scope")?;
        let assignment_id = self.id(assign)?;
        let reads_principal = |value| {
            let reference = self.at(value, "syn.reference")?;
            let bound = self.own(self.site(reference)?, "site")?;
            (self.s(reference, "form") == Some("name")
                && self.s(bound, "construct") == Some("assign")
                && self.s(bound, "scope") == Some(scope)
                && self.s(bound, "written_in") == Some(scope)
                && self.s(bound, "statement") == Some(assignment_id.as_str())
                && self.i(bound, "node") == self.i(target, "node"))
                .then_some(())
        };
        let test = self.at(self.child(branch, "test")?, "pysyn.comparison")?;
        if self.i(test, "operators") != Some(1)
            || self.s(test, "first_operator") != Some("IsNot")
            || self.s(self.at(self.own(test, "right")?, "syn.literal")?, "literal_type") != Some("none")
        {
            return None;
        }
        reads_principal(self.own(test, "left")?)?;

        let success = self.statements(branch, "body");
        let step = *success.first()?;
        if self.s(step, "statement_class") != Some("Expr") || self.i(step, "index") != Some(0) {
            return None;
        }
        let login = self.at(self.child(step, "value")?, "syn.call")?;
        if self.external(self.callee(login)?)?.as_str() != LOGIN
            || self.b(login, "has_star") != Some(false)
            || self.b(login, "has_double_star") != Some(false)
            || self.i(login, "positional") != Some(2)
            || self.i(login, "keywords") != Some(0)
            || !self.is_request(self.own(self.arg(login, 0)?, "value")?, request)
        {
            return None;
        }
        reads_principal(self.own(self.arg(login, 1)?, "value")?)
    }

    fn function(
        &self,
        def: F<'a>,
        method: Option<&str>,
        selected: bool,
        stock_super: bool,
    ) -> View<'a> {
        let (methods, guard) = self.guard(def);
        let candidate_name = self.s(def, "name").is_some_and(Self::signout_name);
        let mut view = View {
            candidate: selected || candidate_name,
            // A view decorator or name alone does not show an available sign-in.
            signin: false,
            verdict: Verdict::Unread(def),
        };
        if self.b(def, "is_async") != Some(false) || self.b(def, "is_generator") != Some(false) {
            return view;
        }
        let Some(request) = self.takes_request(def, method.is_some()) else {
            return view;
        };
        let (clear, signin, verdict) =
            self.body(def, request, method.filter(|_| stock_super), methods);
        view.candidate |= clear;
        view.signin = signin
            || (guard.is_none() && methods != 0 && self.stock_issuer(def, request).is_some());
        view.verdict = guard.map_or(verdict, |g| worse(g, verdict));
        view
    }

    fn class_base(&self, def: F<'a>) -> Option<Target<'a>> {
        if self.s(def, "definition_kind") != Some("class") {
            return None;
        }
        let id = self.id(def)?;
        let mut bases = self
            .facts
            .of("syn.class_base")
            .iter()
            .copied()
            .filter(|&b| self.s(b, "class") == Some(id.as_str()));
        let b = bases.next()?;
        if bases.next().is_some() || self.b(b, "is_keyword") != Some(false) {
            return None;
        }
        self.target(b, 10)
    }

    fn class(&self, def: F<'a>, anchor: F<'a>, selected: bool) -> View<'a> {
        const METHODS: &[&str] = &[
            "dispatch", "post", "get", "put", "patch", "delete", "head", "options", "trace",
        ];
        const UNREAD_OVERRIDES: &[&str] = &[
            "as_view",
            "setup",
            "http_method_names",
            "__init__",
            "__getattribute__",
            "__getattr__",
        ];
        let (_, guard) = self.guard(def);
        let mut lineage = vec![def];
        let mut stock = false;
        let mut ordinary = false;
        for _ in 0..8 {
            match self.class_base(*lineage.last().expect("one class")) {
                Some(Target::Definition(base)) => lineage.push(base),
                Some(Target::Foreign(base)) => {
                    stock = base == LOGOUT_VIEW;
                    ordinary = matches!(
                        base.as_str(),
                        "django.views.View"
                            | "django.views.generic.View"
                            | "django.views.generic.base.View"
                    );
                    break;
                }
                _ => break,
            }
        }
        let mut v = View {
            candidate: selected
                || stock
                || self
                    .s(def, "name")
                    .is_some_and(|name| name.ends_with("LogoutView")),
            signin: false,
            verdict: if stock || ordinary {
                Verdict::Holds(anchor)
            } else {
                Verdict::Unread(anchor)
            },
        };
        let mut read = BTreeSet::new();
        let mut handlers = 0;
        for (index, class) in lineage.iter().copied().enumerate() {
            let Some(scope) = self.s(class, "opens") else {
                continue;
            };
            // An altered entry point, method list, object setup or constructor can change the route.
            if let Some(override_at) = self.facts.of("syn.binding").iter().copied().find(|&b| {
                self.s(b, "scope") == Some(scope)
                    && self
                        .s(b, "name")
                        .is_some_and(|n| UNREAD_OVERRIDES.contains(&n))
            }) {
                v.verdict = worse(v.verdict, Verdict::Unread(override_at));
            }
            if index > 0 {
                let (_, base_guard) = self.guard(class);
                if let Some(g) = base_guard {
                    v.verdict = worse(v.verdict, g);
                }
            }
            for &m in self.facts.of("syn.definition") {
                if self.s(m, "bound_in") != Some(scope) {
                    continue;
                }
                let Some(method) = self.s(m, "name").filter(|name| METHODS.contains(name)) else {
                    continue;
                };
                if stock && !matches!(method, "dispatch" | "post" | "options") {
                    continue;
                }
                if !read.insert(method) {
                    continue;
                }
                handlers += 1;
                let child =
                    self.function(m, Some(method), false, stock && index + 1 == lineage.len());
                v.candidate |= child.candidate;
                v.signin |= child.signin;
                v.verdict = worse(v.verdict, child.verdict);
            }
        }
        if ordinary && handlers == 0 {
            v.verdict = worse(v.verdict, Verdict::Unread(def));
        }
        if let Some(g) = guard {
            v.verdict = worse(v.verdict, g);
        }
        v
    }

    /// The root's binding stands on the whole attribute-chain reference. The shape facts
    /// need not write a second independent reference for the chain's receiver.
    fn view_class(&self, callee: F<'a>) -> Option<Target<'a>> {
        let reference = self.at(callee, "syn.reference")?;
        let site = self.site(reference)?;
        if let Some(q) = self.qualified(reference, site) {
            let class = q.strip_suffix(".as_view")?;
            if self.s(site, "target") == Some("outside_input") {
                return Some(Target::Foreign(class.to_owned()));
            }
            if let Some(binding) = self.definition_by_name(class) {
                return self.target_binding(binding, 10);
            }
        }
        let root = self.s(reference, "root")?;
        if self.s(reference, "dotted")?.strip_prefix(root)? != ".as_view" {
            return None;
        }
        let binding = self.own(site, "site")?;
        self.target_binding(binding, 10)
    }

    fn view(&self, value: F<'a>, selected: bool, depth: u8) -> Option<View<'a>> {
        if depth == 0 {
            return None;
        }
        if let Some(call) = self.at(value, "syn.call") {
            let callee = self.callee(call)?;
            let r = self.at(callee, "syn.reference")?;
            if self.s(r, "last") == Some("as_view") {
                if self.b(call, "has_star") != Some(false)
                    || self.b(call, "has_double_star") != Some(false)
                    || self.args(call).iter().any(|&a| {
                        self.s(a, "keyword").is_none_or(|n| {
                            !matches!(n, "next_page" | "redirect_field_name" | "template_name")
                        })
                    })
                {
                    return None;
                }
                return match self.view_class(callee)? {
                    Target::Foreign(q) if q == LOGOUT_VIEW => Some(View {
                        candidate: true,
                        signin: false,
                        verdict: Verdict::Holds(call),
                    }),
                    Target::Foreign(q) if q == LOGIN_VIEW || JWT_VIEWS.contains(&q.as_str()) => {
                        Some(View {
                            candidate: selected,
                            signin: true,
                            verdict: if selected {
                                Verdict::Unread(call)
                            } else {
                                Verdict::Uncleared(call)
                            },
                        })
                    }
                    Target::Definition(d) if self.s(d, "definition_kind") == Some("class") => {
                        Some(self.class(d, call, selected))
                    }
                    _ => None,
                };
            }
            return None;
        }
        match self.target(value, 12)? {
            Target::Definition(d) if self.s(d, "definition_kind") == Some("function") => {
                Some(self.function(d, None, selected, false))
            }
            Target::Expression(expr) => self.view(expr, selected, depth - 1),
            Target::Foreign(q) if JWT_VIEWS.contains(&q.as_str()) => Some(View {
                candidate: selected,
                signin: true,
                verdict: if selected {
                    Verdict::Unread(value)
                } else {
                    Verdict::Uncleared(value)
                },
            }),
            _ => None,
        }
    }

    /// Django passes named captures as keyword arguments after the request.
    fn accepts_captures(&self, entry: F<'a>, path: &str) -> bool {
        let Some((value, _)) = self.entries_target(entry) else {
            return true;
        };
        let Some(Target::Definition(def)) = self.target(value, 12) else {
            return true;
        };
        if self.s(def, "definition_kind") != Some("function") {
            return true;
        }
        let captures: BTreeSet<_> = path
            .split('/')
            .filter_map(|s| {
                let capture = s.strip_prefix('<')?.strip_suffix('>')?;
                Some(capture.split_once(':')?.1)
            })
            .collect();
        let id = self.id(def);
        let mut accepted = BTreeSet::new();
        let mut variadic = false;
        for &param in self.facts.of("syn.parameter") {
            if self.s(param, "definition") != id.as_deref() {
                continue;
            }
            let name = self.s(param, "name").unwrap_or("");
            match self.s(param, "parameter_kind") {
                Some("var_keyword") => variadic = true,
                Some("positional_or_keyword" | "keyword_only" | "positional_only") => {
                    if self.i(param, "index") == Some(0) {
                        if captures.contains(name)
                            && self.s(param, "parameter_kind") != Some("positional_only")
                        {
                            return false;
                        }
                    } else {
                        let keyword = self.s(param, "parameter_kind") != Some("positional_only");
                        if self.b(param, "has_default") == Some(false)
                            && !(keyword && captures.contains(name))
                        {
                            return false;
                        }
                        if keyword {
                            accepted.insert(name);
                        }
                    }
                }
                _ => {}
            }
        }
        variadic || captures.is_subset(&accepted)
    }

    /// Expand include() prefixes in resolution order before comparing endpoints. An include
    /// is a prefix, never a destination. The same module may be mounted at distinct prefixes.
    fn collect_urls(
        &self,
        module: &'a str,
        prefix: &str,
        stack: &mut Vec<&'a str>,
        seen: &mut Vec<String>,
        relevant: &BTreeSet<String>,
        steps: &mut usize,
    ) -> Result<(), (&'static str, Option<F<'a>>)> {
        if stack.len() >= 32 || stack.contains(&module) {
            return Err(("cyclic or deeply nested URL list", None));
        }
        stack.push(module);
        let mut entries: Vec<_> = self
            .facts
            .of(super::url_entry::KIND)
            .iter()
            .copied()
            .filter(|&e| self.s(e, "module") == Some(module))
            .collect();
        entries.sort_by_key(|&e| self.i(e, "index"));
        for e in entries {
            *steps += 1;
            if *steps > 4096 {
                return Err(("URL list expansion limit", Some(e)));
            }
            let included = self.s(e, "target") == Some("include");
            let variants = self
                .s(e, "route_value")
                .and_then(|route| {
                    url_variants(route, self.s(e, "route_form") == Some("regex"), included)
                })
                .ok_or(("unread URL pattern", Some(e)))?;
            for suffix in variants {
                let full = format!("{prefix}{suffix}");
                if included {
                    let id = self.id(e);
                    let child = self
                        .facts
                        .of(super::include_edge::KIND)
                        .iter()
                        .copied()
                        .find(|&edge| self.s(edge, "entry") == id.as_deref())
                        .and_then(|edge| self.s(edge, "child_module"))
                        .ok_or(("unread URL include", Some(e)))?;
                    self.collect_urls(child, &full, stack, seen, relevant, steps)?;
                } else {
                    let matters = self.id(e).is_some_and(|id| relevant.contains(&id));
                    if matters && !self.accepts_captures(e, &full) {
                        return Err(("URL arguments do not bind the view", Some(e)));
                    }
                    if matters && seen.iter().any(|earlier| urls_intersect(earlier, &full)) {
                        return Err(("overlapping URL entries", Some(e)));
                    }
                    seen.push(full);
                }
            }
        }
        stack.pop();
        Ok(())
    }

    fn read_listing(
        &self,
        relevant: &BTreeSet<String>,
    ) -> Result<Option<(&'a str, Option<F<'a>>)>, Stop> {
        let setting = super::derived_read::the_one(&self.facts, super::settings_state::KIND)?;
        let listing = super::derived_read::the_one(&self.facts, super::listing_state::KIND)?;
        let kinds = [
            "django.urlconf_list",
            "django.url_entry",
            "django.include_edge",
        ];
        for &g in self.facts.of(gap_kind(self.facts.kinds)?) {
            if self
                .s(g, "withholds_kind")
                .is_some_and(|k| kinds.contains(&k))
            {
                return Ok(Some((
                    self.s(g, "construct").unwrap_or("route list unread"),
                    Some(g),
                )));
            }
        }
        if self.s(setting, "settings_read") != Some("complete") {
            return Ok(Some(("Django settings unread", None)));
        }
        if self.i(listing, "files_not_read") != Some(0)
            || self.i(listing, "imports_not_modelled") != Some(0)
        {
            return Ok(Some((
                "a file or import needed for the route list is unread",
                None,
            )));
        }
        let mut roots = self
            .facts
            .of(super::settings_binding::KIND)
            .iter()
            .copied()
            .filter(|&f| self.s(f, "name") == Some("ROOT_URLCONF"))
            .filter_map(|f| self.s(f, "value_str"));
        let Some(root) = roots.next() else {
            return Ok(Some(("unread root URL list", None)));
        };
        if roots.next().is_some() {
            return Ok(Some(("multiple root URL lists", None)));
        }
        if let Err(gap) =
            self.collect_urls(root, "", &mut Vec::new(), &mut Vec::new(), relevant, &mut 0)
        {
            return Ok(Some(gap));
        }
        Ok(None)
    }

    fn declared_signout(&self, decl: &[(String, Value)], route: &str, name: Option<&str>) -> bool {
        ["signout_views", "signout_routes", "sign_out_routes"]
            .iter()
            .any(|key| {
                let Some(Value::Arr(items)) = json::get(decl, key) else {
                    return false;
                };
                items.iter().any(|item| {
                    item.as_str()
                        .or_else(|| item.get("route").and_then(Value::as_str))
                        .is_some_and(|value| {
                            value.trim_matches('/') == route.trim_matches('/')
                                || Some(value) == name
                        })
                })
            })
    }

    fn jwt_route(&self, value: F<'a>) -> bool {
        if let Some(call) = self.at(value, "syn.call") {
            return match self.callee(call).and_then(|c| self.view_class(c)) {
                Some(Target::Foreign(q)) => JWT_VIEWS.contains(&q.as_str()),
                _ => false,
            };
        }
        self.external(value)
            .is_some_and(|q| JWT_VIEWS.contains(&q.as_str()))
    }

    /// The derived forms include dynamic writes, withheld names and the defaults for this release.
    fn read_backend(&self, p: &PyInput, decl: &[(String, Value)]) -> Result<Backend, Stop> {
        let fact = super::derived_read::the_one(&self.facts, super::settings_state::KIND)?;
        let mut bindings = self
            .facts
            .of(super::settings_binding::KIND)
            .iter()
            .copied()
            .filter(|&b| self.s(b, "name") == Some("MIDDLEWARE"));
        let Some(binding) = bindings.next() else {
            let gk = gap_kind(self.facts.kinds)?;
            let gap = self.facts.of(gk).iter().any(|&g| {
                self.s(g, "withholds_name") == Some("MIDDLEWARE")
                    || self.s(g, "extent") == Some("input")
            });
            return Ok(if gap {
                Backend::Unread
            } else {
                Backend::Withheld
            });
        };
        if bindings.next().is_some() || binding.status != Status::Known {
            return Ok(Backend::Unread);
        }
        let Some(chain) = super::derived_read::sequence_strings(&self.facts, Some(binding))? else {
            return Ok(Backend::Unread);
        };
        let Some(stock) = super::derived_read::stock_rows(&self.facts, p)? else {
            return Ok(Backend::Unread);
        };
        let declared_guard_middleware = |class: &str| -> bool {
            let Some(Value::Arr(gs)) = json::get(decl, "guards") else {
                return false;
            };
            gs.iter().any(|g| {
                let Value::Obj(gm) = g else {
                    return false;
                };
                if matches!(
                    json::get(gm, "kind").or_else(|| json::get(gm, "form")).and_then(Value::as_str),
                    Some("middleware")
                ) {
                    return true;
                }
                ["id", "name", "definition", "target", "middleware", "class", "locator"]
                    .iter()
                    .any(|k| json::get(gm, k).and_then(Value::as_str) == Some(class))
                    || json::get(gm, "source")
                        .and_then(|s| s.get("locator"))
                        .and_then(Value::as_str)
                        == Some(class)
            })
        };
        let mut installed = BTreeSet::new();
        let mut custom = false;
        let mut guarded_or_inrepo = false;
        for class in &chain {
            let in_repo = self.definition_by_name(class).is_some();
            if in_repo || declared_guard_middleware(class) {
                guarded_or_inrepo = true;
            }
            if !installed.insert(*class)
                || !stock.iter().any(|(name, _)| name.as_str() == *class)
                || in_repo
            {
                custom = true;
            }
        }
        if guarded_or_inrepo {
            return Ok(Backend::Withheld);
        }
        if custom {
            return Ok(Backend::Unread);
        }
        let session = chain
            .iter()
            .position(|c| *c == "django.contrib.sessions.middleware.SessionMiddleware");
        let user = chain
            .iter()
            .position(|c| *c == "django.contrib.auth.middleware.AuthenticationMiddleware");
        if !matches!((session, user), (Some(s), Some(a)) if s < a) {
            return Ok(Backend::Withheld);
        }
        if self.s(fact, "session_engine_form") != Some("default")
            || self.s(fact, "backends_form") != Some("default")
        {
            return Ok(Backend::Unread);
        }
        Ok(Backend::Stock)
    }

    fn withheld_source(&self, read_paths: &BTreeSet<&str>) -> Result<Option<F<'a>>, Stop> {
        let kinds = [
            "syn.binding",
            "syn.statement",
            "syn.call",
            "syn.enclosure",
            "syn.reference",
            "syn.binding_site",
        ];
        let gk = gap_kind(self.facts.kinds)?;
        for &module in self.facts.of("pysyn.module_name") {
            let Some(path) = self.s(module, "path") else {
                continue;
            };
            if !read_paths.contains(path) {
                continue;
            }
            let Some(scope) = super::module_scope(&self.facts, path)? else {
                continue;
            };
            if super::namespace_written(&self.facts, path, &scope)?
                || super::module_dunder_bound(&self.facts, path, &scope)?
                || super::settings_binding::star_import(&self.facts, path, &scope)?
                || self.facts.of(gk).iter().any(|&g| {
                    self.s(g, "withholds_kind")
                        .is_some_and(|k| kinds.contains(&k))
                        && (self.s(g, "extent") == Some("input")
                            || self.s(g, "withholds_path") == Some(path))
                })
            {
                return Ok(Some(module));
            }
        }
        Ok(self.signout_monkey_patched())
    }

    /// Whether any module in the repository mutates Django's stock sign-out view, logout helper, session backend,
    /// session/auth middleware, or `View` base class via attribute assignment (`LogoutView.post = ...`,
    /// `django.contrib.auth.logout = ...`, `SessionBase.flush = ...`, `SessionMiddleware.process_response = ...`,
    /// `AuthenticationMiddleware.process_request = ...`, `View.dispatch = ...`) or `setattr`/`delattr`.
    fn signout_monkey_patched(&self) -> Option<F<'a>> {
        let patched_target = |q: &str| {
            q == LOGOUT
                || q == LOGOUT_VIEW
                || q.starts_with("django.contrib.auth.views.LogoutView.")
                || q.starts_with("django.contrib.sessions.backends.")
                || q == "django.contrib.sessions.middleware.SessionMiddleware"
                || q.starts_with("django.contrib.sessions.middleware.SessionMiddleware.")
                || q == "django.contrib.auth.middleware.AuthenticationMiddleware"
                || q.starts_with("django.contrib.auth.middleware.AuthenticationMiddleware.")
                || q == "django.views.generic.base.View"
                || q.starts_with("django.views.generic.base.View.")
                || q == "django.views.generic.View"
                || q.starts_with("django.views.generic.View.")
                || q == "django.views.View"
                || q.starts_with("django.views.View.")
        };
        let patched_object = |q: &str| {
            q == "django.contrib.auth"
                || q == "django.contrib.auth.views"
                || q == LOGOUT_VIEW
                || q.starts_with("django.contrib.sessions.backends.")
                || q == "django.contrib.sessions.middleware"
                || q == "django.contrib.sessions.middleware.SessionMiddleware"
                || q == "django.contrib.auth.middleware"
                || q == "django.contrib.auth.middleware.AuthenticationMiddleware"
                || q == "django.views.generic.base"
                || q == "django.views.generic.base.View"
                || q == "django.views.generic"
                || q == "django.views.generic.View"
                || q == "django.views"
                || q == "django.views.View"
        };
        for &r in self.facts.of("syn.reference") {
            if self.s(r, "form") != Some("attribute_chain")
                || self.s(r, "context") == Some("load")
            {
                continue;
            }
            if self.external(r).as_deref().is_some_and(patched_target) {
                return Some(r);
            }
        }
        for &call in self.facts.of("syn.call") {
            let Some(callee) = self.callee(call).and_then(|c| self.at(c, "syn.reference")) else {
                continue;
            };
            if !matches!(self.s(callee, "root"), Some("setattr" | "delattr"))
                || self.site(callee).and_then(|s| self.s(s, "target")) != Some("builtin_name")
            {
                continue;
            }
            let Some(obj) = self.arg(call, 0).and_then(|a| self.own(a, "value")) else {
                continue;
            };
            if self.external(obj).as_deref().is_some_and(patched_object) {
                return Some(call);
            }
        }
        None
    }

    fn backend_subject(&self, p: &PyInput) -> Result<Option<F<'a>>, Stop> {
        let state = super::derived_read::the_one(&self.facts, super::settings_state::KIND)?;
        let mut subjects = Vec::new();
        let bindings = self.facts.of(super::settings_binding::KIND);
        let binding = |name| {
            bindings
                .iter()
                .copied()
                .find(|&b| self.s(b, "name") == Some(name))
        };
        for (form, name) in [
            ("session_engine_form", "SESSION_ENGINE"),
            ("backends_form", "AUTHENTICATION_BACKENDS"),
        ] {
            if self.s(state, form) != Some("default") {
                subjects.push(binding(name));
            }
        }
        let middleware = binding("MIDDLEWARE");
        let stock = super::derived_read::stock_rows(&self.facts, p)?;
        let chain = super::derived_read::sequence_strings(&self.facts, middleware)?;
        let mut seen = BTreeSet::new();
        if !matches!((stock,chain), (Some(stock),Some(chain)) if chain.iter().all(|c|
            seen.insert((*c).to_owned()) && stock.iter().any(|(word,_)| word.as_str()==*c) && self.definition_by_name(c).is_none()))
        {
            subjects.push(middleware);
        }
        Ok(match subjects.as_slice() {
            [Some(at)] => Some(*at),
            _ => None,
        })
    }

    fn registered_revocation(&self, view: F<'a>, decl: &[(String, Value)]) -> Option<F<'a>> {
        let Value::Arr(rows) = json::get(decl, "credentials")? else {
            return None;
        };
        let mut independent = rows
            .iter()
            .filter(|c| c.get("kind").and_then(Value::as_str) != Some("session"));
        let row = independent.next()?;
        if independent.next().is_some()
            || row.get("revocation").and_then(Value::as_str) != Some("server")
        {
            return None;
        }
        let named = row.get("revocation_source")?.get("locator")?.as_str()?;
        let Target::Definition(def) = self.target(view, 12)? else {
            return None;
        };
        if self.s(def, "definition_kind") != Some("function")
            || self.i(def, "decorators") != Some(0)
            || self.b(def, "is_generator") != Some(false)
            || self.b(def, "is_async") != Some(false)
        {
            return None;
        }
        let req = self.takes_request(def, false)?;
        let body = self.statements(def, "body");
        let [clear, revoke, send] = body.as_slice() else {
            return None;
        };
        let call = |st| self.at(self.child(st, "value")?, "syn.call");
        let (clear_call, revoke_call, response) = (call(clear)?, call(revoke)?, call(send)?);
        if self.s(clear, "statement_class") != Some("Expr")
            || self.s(revoke, "statement_class") != Some("Expr")
            || self.s(send, "statement_class") != Some("Return")
            || self.effect(clear_call, req, None) != Effect::Clear
            || self.effect(response, req, None) != Effect::Passive
            || self.args(response).iter().any(|a| {
                self.own(a, "value")
                    .is_none_or(|v| self.at(v, "syn.literal").is_none())
            })
            || self.args(revoke_call).len() != 1
            || self.b(revoke_call, "has_star") != Some(false)
            || self.b(revoke_call, "has_double_star") != Some(false)
            || !self.is_request(self.own(self.arg(revoke_call, 0)?, "value")?, req)
            || self.external(self.callee(revoke_call)?)?.as_str() != named
        {
            return None;
        }
        Some(revoke_call)
    }

    /// Read the effective DRF default on the selected settings module. A nested display is
    /// interpreted only as the value of DEFAULT_AUTHENTICATION_CLASSES in that binding.
    fn configured_token_verifier(&self) -> Result<Option<bool>, Stop> {
        let facts = &self.facts;
        let mut bindings = facts.of(super::settings_binding::KIND).iter().copied()
            .filter(|&b| self.s(b, "name") == Some("REST_FRAMEWORK"));
        let Some(binding) = bindings.next() else {
            let unread = facts.of(gap_kind(facts.kinds)?).iter().any(|&gap| {
                self.s(gap, "withholds_kind") == Some(super::settings_binding::KIND)
                    && self.s(gap, "withholds_name") == Some("REST_FRAMEWORK")
            });
            return Ok((!unread).then_some(false));
        };
        if bindings.next().is_some() || self.s(binding, "form") != Some("dict") {
            return Ok(None);
        }
        let Some(statement) = super::binding_statement(facts, binding)? else { return Ok(None) };
        let Some(config) = super::value_literal(facts, statement)? else { return Ok(None) };
        let Some(entries) = super::display_items(facts, config)? else { return Ok(None) };
        // A later literal dictionary key replaces the earlier value in Python.
        let Some(classes) = entries.into_iter().rev()
            .find(|&item| self.s(item, "key_str") == Some("DEFAULT_AUTHENTICATION_CLASSES"))
        else { return Ok(Some(false)) };
        if !matches!(self.s(classes, "literal_type"), Some("list" | "tuple")) {
            return Ok(None);
        }
        let Some(items) = super::display_items(facts, classes)? else { return Ok(None) };
        let mut known = true;
        for item in items {
            match self.s(item, "value_str") {
                Some("rest_framework_simplejwt.authentication.JWTAuthentication"
                    | "rest_framework_simplejwt.authentication.JWTStatelessUserAuthentication"
                    | "rest_framework.authentication.TokenAuthentication") => return Ok(Some(true)),
                Some("rest_framework.authentication.SessionAuthentication") => {}
                _ => known = false,
            }
        }
        Ok(known.then_some(false))
    }

    /// Whether the registered view runs DRF's default authentication. Unknown wrappers
    /// and overrides leave consumption open even when a verifier is listed in settings.
    fn consumes_drf_default(&self, value: F<'a>, depth: u8) -> Option<bool> {
        if depth == 0 { return None; }
        if let Some(call) = self.at(value, "syn.call") {
            let class = self.view_class(self.callee(call)?)?;
            match class {
                Target::Foreign(q) if q == LOGOUT_VIEW || q == LOGIN_VIEW => return Some(false),
                Target::Definition(def) if self.args(call).is_empty() => {
                    let Target::Foreign(base) = self.class_base(def)? else { return None };
                    if matches!(base.as_str(), "django.views.View" | "django.views.generic.View"
                        | "django.views.generic.base.View" | LOGIN_VIEW | LOGOUT_VIEW) {
                        return Some(false);
                    }
                    if base != "rest_framework.views.APIView" { return None; }
                    let scope = self.s(def, "opens")?;
                    let id = self.id(def)?;
                    if self.facts.of("syn.decorator").iter().any(|d| self.s(d, "definition") == Some(id.as_str()))
                        || self.facts.of("syn.binding").iter().any(|b| self.s(b, "scope") == Some(scope)
                            && !matches!(self.s(b, "name"), Some("get" | "post" | "put" | "patch"
                                | "delete" | "head" | "options" | "trace"))) {
                        return None;
                    }
                    return Some(true);
                }
                _ => return None,
            }
        }
        let def = match self.target(value, depth)? {
            Target::Definition(def) if self.s(def, "definition_kind") == Some("function") => def,
            Target::Expression(expr) => return self.consumes_drf_default(expr, depth - 1),
            _ => return None,
        };
        let id = self.id(def)?;
        let ds: Vec<_> = self.facts.of("syn.decorator").iter().copied()
            .filter(|&d| self.s(d, "definition") == Some(id.as_str())).collect();
        let mut api_view = false;
        for &d in &ds {
            let callee = if self.b(d, "is_call") == Some(true) { self.child(d, "func")? } else { d };
            match self.external(callee)?.as_str() {
                "rest_framework.decorators.api_view" if ds.len() == 1
                    && self.allowed_methods(d).is_some_and(|mask| mask != 0) => api_view = true,
                LOGIN_REQUIRED | PERMISSION | STAFF | USER_TEST | "django.views.decorators.http.require_POST"
                | "django.views.decorators.http.require_GET" | "django.views.decorators.http.require_safe"
                | "django.views.decorators.http.require_http_methods" | "django.views.decorators.csrf.csrf_protect"
                | "django.views.decorators.cache.never_cache" => {}
                _ => return None,
            }
        }
        Some(api_view)
    }

    fn revocation(&self, decl: &[(String, Value)], route_jwt: bool, configured_token: bool) -> Option<String> {
        if let Some(value) = json::get(decl, "credentials")
            && let Some(lifetime) = no_revocation(value)
        {
            return Some(format!(
                "No sign-out revocation. Credential lifetime: {lifetime}."
            ));
        }
        let installed: BTreeSet<_> = self
            .facts
            .of(super::settings_item::KIND)
            .iter()
            .copied()
            .filter(|&f| {
                self.own(f, "binding")
                    .is_some_and(|b| self.s(b, "name") == Some("INSTALLED_APPS"))
            })
            .filter_map(|f| self.s(f, "value_str"))
            .collect();
        let declaration_gap = match json::get(decl, "credentials") {
            None | Some(Value::Null) => false,
            Some(Value::Str(s)) => s != "none",
            Some(Value::Arr(rows)) => rows
                .iter()
                .any(|row| row.get("kind").and_then(Value::as_str) != Some("session")),
            _ => true,
        };
        if declaration_gap || route_jwt || configured_token {
            return Some("Clearing the session does not establish revocation of the independent credential. On Enterprise: trace the sign-out handler to that credential's revocation and its next verifier.".to_owned());
        }
        (installed.contains(SIMPLE_JWT) || installed.contains(BLACKLIST)).then(|| {
            "Simple JWT is installed. Its active verifier and sign-out revocation are unread. On Enterprise: identify the configured verifier and trace its revocation check.".to_owned()
        })
    }
}

/// The actual arguments of a straight-line call from a configured application entry.
/// These values are compared internally and never copied to a report.
pub(super) type ConsumerCalls = BTreeMap<String, Vec<BTreeMap<String, String>>>;

pub(super) fn consumer_calls(given: &Handed) -> Result<ConsumerCalls, Stop> {
    let r = Reader::new(given)?;
    let mut calls = BTreeMap::new();
    let states = r.facts.of(super::settings_state::KIND);
    if !matches!(states, [one] if r.s(one,"settings_read")==Some("complete")) {
        return Ok(calls);
    }
    let active = r
        .facts
        .of(super::settings_binding::KIND)
        .iter()
        .copied()
        .filter(|&b| r.s(b, "name") == Some("INSTALLED_APPS"))
        .collect::<Vec<_>>();
    if let [binding] = active.as_slice()
        && let Some(names) = super::derived_read::sequence_strings(&r.facts, Some(binding))?
        && let [name] = names.as_slice()
        && let Some((scope, args)) = r.app_ready_invocation(name)
    {
        calls.entry(scope).or_insert_with(Vec::new).push(args);
    }
    if !r.standard_dispatch(given)? {
        return Ok(calls);
    }
    let mut settings = r
        .facts
        .of(super::settings_binding::KIND)
        .iter()
        .copied()
        .filter(|&b| r.s(b, "name") == Some("ROOT_URLCONF"))
        .filter_map(|b| r.s(b, "value_str"));
    let root = settings.next();
    if root.is_none() || settings.next().is_some() {
        return Ok(calls);
    }
    // This bounded URL subset accepts direct children of the declared root. Listing
    // completeness and first-match intersection are tested separately for each entry.
    for &entry in r.facts.of(super::url_entry::KIND) {
        if r.s(entry, "module") != root
            || r.s(entry, "target") != Some("view")
            || r.s(entry, "constructor") != Some("path")
            || r.s(entry, "route_value")
                .is_none_or(|route| route.contains('<'))
        {
            continue;
        }
        let Some(id) = r.id(entry) else { continue };
        let Some((value, _)) = r.entries_target(entry) else {
            continue;
        };
        let Some(Target::Definition(view)) = r.target(value, 12) else {
            continue;
        };
        if let Some((scope, args)) = r.consumer_invocation(view, 1, true)
            && r.read_listing(&BTreeSet::from([id]))?.is_none()
        {
            calls.entry(scope).or_insert_with(Vec::new).push(args);
        }
    }
    Ok(calls)
}

impl<'a> Reader<'a> {
    /// A URL registration witnesses an invocation only on the stock dispatch path.
    /// A custom application object or middleware can consume every request first.
    fn standard_dispatch(&self, given: &Handed) -> Result<bool, Stop> {
        let fields = [
            "WSGI_APPLICATION",
            "ASGI_APPLICATION",
            "MIDDLEWARE",
            "ROOT_URLCONF",
        ];
        let gap = gap_kind(self.facts.kinds)?;
        if self.facts.of(gap).iter().any(|&g| {
            self.s(g, "withholds_kind") == Some(super::settings_binding::KIND)
                && (self.s(g, "extent") == Some("input")
                    || self
                        .s(g, "withholds_name")
                        .is_none_or(|n| fields.contains(&n)))
        }) {
            return Ok(false);
        }
        let mut chain = None;
        for &b in self.facts.of(super::settings_binding::KIND) {
            match self.s(b, "name") {
                Some("WSGI_APPLICATION" | "ASGI_APPLICATION")
                    if self.s(b, "form") != Some("none") =>
                {
                    return Ok(false);
                }
                Some("MIDDLEWARE") if chain.is_some() => return Ok(false),
                Some("MIDDLEWARE") => {
                    let Some(items) = super::derived_read::sequence_strings(&self.facts, Some(b))?
                    else {
                        return Ok(false);
                    };
                    chain = Some(items);
                }
                _ => (),
            }
        }
        let mut seen = BTreeSet::new();
        let mut session = false;
        for name in chain.unwrap_or_default() {
            if !seen.insert(name) || self.definition_by_name(name).is_some() {
                return Ok(false);
            }
            match name {
                "django.middleware.security.SecurityMiddleware" => (),
                "django.contrib.sessions.middleware.SessionMiddleware" => session = true,
                "django.contrib.auth.middleware.AuthenticationMiddleware" if session => (),
                _ => return Ok(false),
            }
        }
        if session {
            let state = super::derived_read::the_one(&self.facts, super::settings_state::KIND)?;
            if self.s(state, "session_engine_form") != Some("default")
                || self.s(state, "backends_form") != Some("default")
            {
                return Ok(false);
            }
        }
        Ok(!super::library_shadowed(
            &self.facts,
            input(given)?,
            "django",
        )?)
    }

    /// An explicitly configured Django AppConfig invokes ready while populating its
    /// registry, including in a management process. Only the sole configured app
    /// with a plain name assignment and ready method is recognized here.
    fn app_ready_invocation(&self, qualified: &str) -> Option<(String, BTreeMap<String, String>)> {
        let Target::Definition(class) =
            self.target_binding(self.definition_by_name(qualified)?, 8)?
        else {
            return None;
        };
        if self.i(class, "decorators") != Some(0)
            || !matches!(self.class_base(class), Some(Target::Foreign(q)) if matches!(&*q,"django.apps.AppConfig"|"django.apps.config.AppConfig"))
        {
            return None;
        }
        let body = self.statements(class, "body");
        if body.len() != 2
            || !body.iter().all(|st| {
                matches!(
                    self.s(st, "statement_class"),
                    Some("Assign" | "FunctionDef")
                )
            })
        {
            return None;
        }
        let class_scope = self.s(class, "opens")?;
        let mut app = None;
        let mut ready = None;
        for &binding in self.facts.of("syn.binding") {
            if self.s(binding, "scope") != Some(class_scope) {
                continue;
            }
            match (self.s(binding, "name")?, self.s(binding, "construct")?) {
                ("name", "assign") if app.is_none() => {
                    app = Some(
                        self.literal_str(self.child(self.own(binding, "statement")?, "value")?)?,
                    );
                }
                ("ready", "function_def") if ready.is_none() => {
                    ready = self
                        .facts
                        .of("syn.definition")
                        .iter()
                        .copied()
                        .find(|&def| {
                            self.s(def, "name") == Some("ready")
                                && self.s(def, "bound_in") == Some(class_scope)
                        });
                }
                _ => return None,
            }
        }
        let owner = qualified.rsplit_once('.')?.0.rsplit_once('.')?.0;
        let module = self.facts.of("pysyn.module_name").iter().copied().any(|m| {
            self.s(m, "module") == app
                && self
                    .s(m, "path")
                    .is_some_and(|p| p.ends_with("/__init__.py"))
        });
        if app != Some(owner) || !module {
            return None;
        }
        self.consumer_invocation(ready?, 1, false)
    }

    fn consumer_invocation(
        &self,
        entry: F<'a>,
        arity: usize,
        http: bool,
    ) -> Option<(String, BTreeMap<String, String>)> {
        if self.s(entry, "definition_kind") != Some("function")
            || self.i(entry, "decorators") != Some(0)
            || self.b(entry, "is_async") != Some(false)
            || self.b(entry, "is_generator") != Some(false)
        {
            return None;
        }
        let entry_id = self.id(entry)?;
        let params: Vec<_> = self
            .facts
            .of("syn.parameter")
            .iter()
            .copied()
            .filter(|&p| self.s(p, "definition") == Some(entry_id.as_str()))
            .collect();
        if params.len() != arity
            || params.iter().any(|p| {
                !matches!(
                    self.s(p, "parameter_kind"),
                    Some("positional_only" | "positional_or_keyword")
                ) || self.b(p, "has_default") != Some(false)
            })
        {
            return None;
        }
        let request = self.takes_request(entry, false)?;
        let body = self.statements(entry, "body");
        let [stmt] = body.as_slice() else { return None };
        if self.s(stmt, "statement_class") != Some("Return") {
            return None;
        }
        let call = self.at(self.child(stmt, "value")?, "syn.call")?;
        if self.i(call, "keywords") != Some(0)
            || self.b(call, "has_star") != Some(false)
            || self.b(call, "has_double_star") != Some(false)
        {
            return None;
        }
        let Target::Definition(callee) = self.target(self.callee(call)?, 12)? else {
            return None;
        };
        let paths = BTreeSet::from([self.s(entry, "path")?, self.s(callee, "path")?]);
        if self.withheld_source(&paths).ok()?.is_some() {
            return None;
        }
        let callee_id = self.id(callee)?;
        let mut names = BTreeMap::new();
        for &param in self.facts.of("syn.parameter") {
            if self.s(param, "definition") != Some(callee_id.as_str()) {
                continue;
            }
            if !matches!(
                self.s(param, "parameter_kind"),
                Some("positional_only" | "positional_or_keyword")
            ) || self.b(param, "has_default") != Some(false)
            {
                return None;
            }
            let arg = self.own(self.arg(call, self.i(param, "index")?)?, "value")?;
            let value = if let Some(lit) = self.at(arg, "syn.literal") {
                match self.s(lit, "literal_type")? {
                    "bool" => format!("bool:{}", self.b(lit, "value_bool")?),
                    "int" => format!("int:{}", self.i(lit, "value_int")?),
                    "str" => format!("str:{}", self.s(lit, "value_str")?),
                    _ => return None,
                }
            } else if http && self.request_member(arg, request, ".user") {
                "request.user".to_owned()
            } else {
                return None;
            };
            names.insert(self.s(param, "name")?.to_owned(), value);
        }
        if names.len() != self.args(call).len() {
            return None;
        }
        Some((self.s(callee, "opens")?.to_owned(), names))
    }
}

/// Canonical segment patterns for path() and the anchored re_path() forms read here.
/// Capture names change the arguments handed to a view, but do not distinguish routes.
fn url_variants(route: &str, regex: bool, is_include: bool) -> Option<Vec<String>> {
    let mut text = route;
    let mut optional_slash = false;
    let mut prefix_match = false;
    if regex {
        let anchored = text.starts_with('^');
        if !anchored && (is_include || !text.ends_with('$')) {
            return None;
        }
        text = text.strip_prefix('^').unwrap_or(text);
        if !is_include {
            if let Some(whole) = text.strip_suffix('$').or_else(|| text.strip_suffix(r"\Z")) {
                text = whole;
                if let Some(short) = text.strip_suffix("/?") {
                    text = short;
                    optional_slash = true;
                }
            } else if text.ends_with('/') {
                prefix_match = true;
            } else {
                return None;
            }
        }
    }
    let mut parts = Vec::new();
    for segment in text.split('/') {
        let canonical = if !regex && segment.starts_with('<') && segment.ends_with('>') {
            let typed = &segment[1..segment.len() - 1];
            let (converter, name) = typed.split_once(':').unwrap_or(("str", typed));
            if name.is_empty() || !name.bytes().all(|c| c.is_ascii_alphanumeric() || c == b'_') {
                return None;
            }
            if !matches!(converter, "int" | "str" | "slug" | "path")
                || converter == "path" && !text.ends_with(segment)
            {
                return None;
            }
            format!("<{converter}:{name}>")
        } else if regex && segment.starts_with("(?P<") && segment.ends_with(')') {
            let (name, pattern) = segment[4..segment.len() - 1].split_once('>')?;
            if name.is_empty() {
                return None;
            }
            let converter = match pattern {
                r"\d+" | "[0-9]+" => "int",
                "[-a-zA-Z0-9_]+" => "slug",
                ".+" if text.ends_with(segment) => "path",
                _ => return None,
            };
            format!("<{converter}:{name}>")
        } else if regex && segment == ".*" && text.ends_with(segment) {
            "<tail>".to_owned()
        } else if segment
            .bytes()
            .all(|c| c.is_ascii_alphanumeric() || c == b'_' || c == b'-' || !regex && c == b'.')
        {
            segment.to_string()
        } else {
            return None;
        };
        parts.push(canonical);
    }
    let path = parts.join("/");
    if is_include && !path.is_empty() && !path.ends_with('/') {
        return None;
    }
    if prefix_match {
        Some(vec![format!("{path}<tail>")])
    } else if optional_slash {
        Some(vec![format!("{path}/"), path])
    } else {
        Some(vec![path])
    }
}

fn urls_intersect(left: &str, right: &str) -> bool {
    fn accepts(pattern: &str, value: &str) -> bool {
        match pattern.split_once(':').map(|(kind, _)| kind) {
            Some("<str") => !value.is_empty(),
            Some("<int") => !value.is_empty() && value.bytes().all(|b| b.is_ascii_digit()),
            Some("<slug") => {
                !value.is_empty()
                    && value
                        .bytes()
                        .all(|b| b.is_ascii_alphanumeric() || matches!(b, b'-' | b'_'))
            }
            _ => pattern == value,
        }
    }
    let mut a = left.split('/');
    let mut b = right.split('/');
    loop {
        match (a.next(), b.next()) {
            (None, None) => return true,
            (Some("<tail>"), Some(_)) | (Some(_), Some("<tail>")) => return true,
            (Some(x), Some(y)) if x.starts_with("<path:") => {
                return !y.is_empty() || b.next().is_some();
            }
            (Some(x), Some(y)) if y.starts_with("<path:") => {
                return !x.is_empty() || a.next().is_some();
            }
            (Some(x), Some(y))
                if x.starts_with('<') && y.starts_with('<') || accepts(x, y) || accepts(y, x) =>
            {
                ()
            }
            _ => return false,
        }
    }
}

fn worse<'a>(old: Verdict<'a>, new: Verdict<'a>) -> Verdict<'a> {
    match (old, new) {
        (Verdict::Guarded(_), _) | (_, Verdict::Holds(_)) => old,
        (_, Verdict::Guarded(_))
        | (Verdict::Holds(_), _)
        | (Verdict::Unread(_), Verdict::Uncleared(_)) => new,
        _ => old,
    }
}

fn amount(text: &str) -> bool {
    !text.is_empty() && text.len() <= 8 && text.bytes().all(|b| b.is_ascii_digit())
}

fn readable_duration(text: &str) -> Option<String> {
    if text.len() > 80 {
        return None;
    }
    let terms: Vec<_> = text.split_ascii_whitespace().collect();
    if terms.is_empty() || !terms.len().is_multiple_of(2) || terms.len() > 8 {
        return None;
    }
    for pair in terms.chunks_exact(2) {
        if !amount(pair[0])
            || !matches!(
                pair[1],
                "second"
                    | "seconds"
                    | "minute"
                    | "minutes"
                    | "hour"
                    | "hours"
                    | "day"
                    | "days"
                    | "week"
                    | "weeks"
            )
        {
            return None;
        }
    }
    Some(terms.join(" "))
}

fn no_revocation(value: &Value) -> Option<String> {
    let Value::Arr(rows) = value else { return None };
    let row = rows.iter().find(|r| {
        matches!(
            r.get("kind").and_then(Value::as_str),
            Some("jwt" | "bearer" | "api_key" | "token" | "bearer_token")
        ) && r.get("revocation").and_then(Value::as_str) == Some("none")
    })?;
    let lifetime = row
        .get("lifetime")
        .or_else(|| row.get("lifetime_seconds"))
        .or_else(|| row.get("expiry_source").and_then(|s| s.get("value")));
    Some(match lifetime {
        Some(Value::Str(s)) if amount(s) => format!("{s} seconds"),
        Some(Value::Str(s)) => readable_duration(s).unwrap_or_else(|| "unstated".to_owned()),
        Some(Value::Int(n)) if amount(n) => format!("{n} seconds"),
        _ if row.get("expiry").and_then(Value::as_str) == Some("none") => {
            "no expiry declared".to_owned()
        }
        _ => "unstated".to_owned(),
    })
}

pub fn make(given: &Handed) -> Returned {
    if kind_decl(given.kinds, KIND).is_none() {
        return Ok(Vec::new());
    }
    let p = input(given)?;
    let r = Reader::new(given)?;
    let decl = declaration(p).unwrap_or_default();
    let mut relevant_entries = BTreeSet::new();
    let mut read_paths: BTreeSet<_> = r
        .facts
        .of(super::settings_binding::KIND)
        .iter()
        .chain(r.facts.of(super::urlconf_list::KIND))
        .filter_map(|&f| r.s(f, "path"))
        .collect();
    let mut complete = true;
    let mut signin = None;
    let mut unread = None;
    let mut jwt = false;
    let mut jwt_reach_gap = None;
    let configured = r.configured_token_verifier()?;
    let dispatch = super::route_order::effective(&r.facts)?;
    let mut default_used = false;
    let mut consumer_gaps = Vec::new();

    let mut candidate = None;
    let mut named_signout = false;
    let mut candidate_count = 0;
    let mut revokes = None;
    for &entry in r.facts.of(super::url_entry::KIND) {
        if r.s(entry, "target") != Some("view") {
            continue;
        }
        let route = r.s(entry, "route_value").unwrap_or("");
        let route_end = Reader::route_name(route);
        let reach = r.s(entry, "module").zip(r.i(entry, "index").and_then(|i| usize::try_from(i).ok()))
            .and_then(|key| dispatch.get(&key)).copied();
        let Some((value, name)) = r.entries_target(entry) else {
            if reach != Some(super::route_order::Dispatch::Shadowed) {
                consumer_gaps.push(entry);
            }
            complete = false;
            unread.get_or_insert(entry);
            continue;
        };
        let selected = r.declared_signout(&decl, route, name)
            || name.is_some_and(Reader::signout_name)
            || route_end.is_some_and(Reader::signout_name);
        if (selected
            || name.is_some_and(Reader::signin_name)
            || route_end.is_some_and(Reader::signin_name))
            && let Some(id) = r.id(entry)
        {
            relevant_entries.insert(id);
        }
        named_signout |= selected;
        let token_route = r.jwt_route(value);
        if reach != Some(super::route_order::Dispatch::Shadowed) {
            let reached = reach == Some(super::route_order::Dispatch::Reached);
            if token_route {
                if reached { jwt = true; } else { jwt_reach_gap.get_or_insert(entry); }
            }
            if configured != Some(false) {
                match r.consumes_drf_default(value, 12) {
                    Some(true) if reached => default_used = true,
                    Some(false) => {}
                    _ => { consumer_gaps.push(entry); }
                }
            }
        }
        let Some(v) = r.view(value, selected, 12) else {
            if selected {
                candidate = Some(worse(
                    candidate.unwrap_or(Verdict::Holds(entry)),
                    Verdict::Unread(value),
                ));
            } else {
                complete = false;
                unread.get_or_insert(value);
            }
            continue;
        };
        let at = match v.verdict {
            Verdict::Holds(at)
            | Verdict::Unread(at)
            | Verdict::Guarded(at)
            | Verdict::Uncleared(at) => at,
        };
        if let Some(path) = r.s(at, "path") {
            read_paths.insert(path);
        }
        if selected || v.signin || v.candidate || token_route {
            if let Some(id) = r.id(entry) {
                relevant_entries.insert(id);
            }
        }
        if v.signin {
            signin.get_or_insert(entry);
        }
        if v.candidate {
            candidate_count += 1;
            if selected {
                revokes = r.registered_revocation(value, &decl);
            }
            candidate = Some(candidate.map_or(v.verdict, |old| worse(old, v.verdict)));
        } else if let Verdict::Unread(at) = v.verdict {
            unread.get_or_insert(at);
        }
    }

    let list_gap = r.read_listing(&relevant_entries)?;
    // The sign-out listing also resolves bounded converters and regex routes.
    // Its overlap check covers every relevant token entry under mounted prefixes.
    if jwt_reach_gap.is_some() && list_gap.is_none() {
        jwt = true;
    }
    complete &= list_gap.is_none();
    let first = r.facts.of(super::urlconf_list::KIND).first().copied();
    let entry_found = if candidate.is_some() {
        "yes"
    } else if complete && unread.is_none() {
        "no"
    } else {
        "unread"
    };
    let declared_identity = match json::get(&decl, "credentials") {
        None | Some(Value::Null) => false,
        Some(Value::Str(word)) => word != "none",
        Some(Value::Arr(items)) => !items.is_empty(),
        _ => true,
    };
    let backend = r.read_backend(p, &decl)?;
    let housekeeping = !named_signout
        && !declared_identity
        && !jwt
        && signin.is_none()
        && unread.is_none()
        && matches!(candidate, Some(Verdict::Holds(_)))
        && backend == Backend::Stock;
    let source_gap = r.withheld_source(&read_paths)?;
    let configured_token = if default_used { configured } else { Some(false) };
    let (state, place, detail) = if let Some(detail) = r.revocation(&decl, jwt, configured_token == Some(true)) {
        if complete
            && backend == Backend::Stock
            && source_gap.is_none()
            && candidate_count == 1
            && configured_token.is_some()
            && let Some(hook) = revokes
            && let Some(Verdict::Unread(at)) = candidate
            && std::ptr::eq(at, hook)
        {
            ("signout_token_condition", Some(hook), detail)
        } else {
            ("signout_revocation_unread", first.or(signin), detail)
        }
    } else if configured != Some(false) && !default_used && let [consumer] = consumer_gaps.as_slice()
        && complete && candidate_count == 1 && named_signout && backend == Backend::Stock
        && source_gap.is_none() && matches!(candidate, Some(Verdict::Holds(_))) {
        ("signout_consumer_condition", Some(*consumer),
         "Whether the registered callable accepts an independent credential using the selected REST_FRAMEWORK defaults is unread.".to_owned())
    } else if configured != Some(false) && !default_used && (!consumer_gaps.is_empty() || list_gap.is_some())
        && !matches!(candidate, Some(Verdict::Guarded(_) | Verdict::Uncleared(_))) {
        ("signout_withheld", consumer_gaps.first().copied().or(first), "The registered view and its use of the REST_FRAMEWORK authentication defaults are unresolved alongside the session transition.".to_owned())
    } else if let Some(at) = jwt_reach_gap.filter(|_| !jwt)
        && !matches!(candidate, Some(Verdict::Guarded(_) | Verdict::Uncleared(_))) {
        ("signout_withheld", Some(at), "The registered token handler's reach and sign-out revocation are unread.".to_owned())
    } else if configured_token.is_none() {
        ("signout_withheld", first, "The selected REST_FRAMEWORK authentication settings do not identify which credentials its verifiers accept.".to_owned())
    } else if let Some(at) = source_gap {
        ("signout_withheld", Some(at), "A dynamic binding or withheld source fact can change the registered handler or session transition.".to_owned())
    } else if let Some((
        why @ ("overlapping URL entries" | "URL arguments do not bind the view"),
        at,
    )) = list_gap
    {
        (
            "signout_withheld",
            at,
            format!("The registered URL cannot establish sign-out: {why}."),
        )
    } else if let Some(Verdict::Guarded(at)) = candidate {
        (
            "signout_role_guarded",
            Some(at),
            "A signed-in request can be refused at the sign-out route.".to_owned(),
        )
    } else if let Some(Verdict::Uncleared(at)) = candidate {
        (
            "signout_uncleared",
            Some(at),
            "A sign-out path reaches an effect or exits without completing the session transition."
                .to_owned(),
        )
    } else if backend == Backend::Withheld {
        ("signout_withheld", first, "The configured middleware does not supply the stock session and signed-in user in order.".to_owned())
    } else if (!complete
        && (backend == Backend::Unread || matches!(candidate, Some(Verdict::Unread(_)))))
        || (backend == Backend::Unread && matches!(candidate, Some(Verdict::Unread(_))))
    {
        ("signout_withheld", first, "More than one part of registration, handler behavior or session configuration is unread.".to_owned())
    } else if !complete && !matches!(candidate, Some(Verdict::Holds(_))) {
        (
            "signout_withheld",
            first,
            "The submitted routing table does not establish a session-clearing transition."
                .to_owned(),
        )
    } else if !complete {
        let (why, at) = list_gap.unwrap_or(("a URL entry's view is unread", unread));
        (
            "signout_listing_unread",
            at.filter(|&f| r.position(f).is_some())
                .or_else(|| match candidate {
                    Some(Verdict::Holds(f)) => Some(f),
                    _ => None,
                }),
            format!("The route listing is unread at {why}."),
        )
    } else if housekeeping {
        ("signout_no_case", first, String::new())
    } else if let Some(Verdict::Unread(at)) = candidate {
        (
            "signout_form_unread",
            Some(at),
            "The sign-out handler or its guard is unread.".to_owned(),
        )
    } else if candidate.is_none()
        && unread.is_none()
        && let Some(at) = signin
    {
        (
            "signout_missing",
            Some(at),
            "The complete route list has sign-in and no sign-out route.".to_owned(),
        )
    } else if candidate.is_none() && backend == Backend::Unread {
        ("signout_withheld", first, "The application supplies no readable sign-out route and uses unread session or sign-in settings.".to_owned())
    } else if backend == Backend::Unread {
        let at = r.backend_subject(p)?;
        (
            if at.is_some() {
                "signout_backend_unread"
            } else {
                "signout_withheld"
            },
            at,
            "The application middleware, session store or authentication backend is unread."
                .to_owned(),
        )
    } else if let Some(Verdict::Holds(at)) = candidate {
        ("signout_holds", Some(at), String::new())
    } else if let Some(at) = unread {
        (
            "signout_withheld",
            Some(at),
            "A handler that may change session state is unread.".to_owned(),
        )
    } else {
        ("signout_no_case", first, String::new())
    };
    let places = Value::Arr(
        place
            .and_then(|f| r.position(f))
            .into_iter()
            .map(Value::Str)
            .collect(),
    );
    let places = String::from_utf8(json::ordered(&places)).map_err(|_| Stop)?;
    let shape = match state {
        "signout_consumer_condition" => Some("django.signout_consumer"),
        "signout_token_condition" => Some("django.signout_token_revocation"),
        "signout_backend_unread" => Some("django.signout_backend"),
        "signout_listing_unread" => Some("django.signout_listing"),
        _ => None,
    };
    let assumption = shape
        .zip(place)
        .and_then(|(shape, at)| Some((shape, r.s(at, "path")?, r.i(at, "line")?)));
    let state = match (assumption, state) {
        (Some(_), _) => "signout_holds",
        (None, "signout_consumer_condition") => "signout_withheld",
        (None, "signout_token_condition") => "signout_revocation_unread",
        (None, raw) => raw,
    };
    let summary = Draft::known(
        KIND,
        vec![
            ("state", str_v(state)),
            ("places", Value::Str(places)),
            ("detail", Value::Str(detail)),
            ("entry_found", str_v(entry_found)),
        ],
    );
    let mut rows = Vec::new();
    if let Some((shape, path, line)) = assumption {
        rows.push(Draft::known(
            "django.signout_assumption",
            vec![
                ("shape", str_v(shape)),
                ("path", str_v(path)),
                ("line", super::int(line)),
                ("on_kind", str_v(KIND)),
                ("on", Value::Str(super::draft_id(given.kinds, &summary)?)),
            ],
        ));
    }
    rows.push(summary);
    finish(given.kinds, rows)
}
