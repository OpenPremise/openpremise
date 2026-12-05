//! Read sign-out effects in views that belong to the declared application's closed route listing.

use std::collections::{BTreeMap, BTreeSet};

use crate::json::{self, Value};
use crate::trunk::step::{Handed, Made, Returned, Stop};

use super::{Draft, Facts, declaration, finish, input, made_guard_tests};

const KIND: &str = "flask.signout";
const ASSUMPTION: &str = "flask.signout_assumption";
const LOGIN_KEY: &str = "_user_id";
const READS: &[(&str, &[&str])] = &[
    ("flask.machinery", &["census", "listing"]),
    (
        "flask.route",
        &[
            "at",
            "implicit",
            "view_form",
            "listed",
            "pre_view",
            "signals",
            "session_interface_stored",
            "reach_opener",
            "decorator_guard",
            "inbody_guard",
        ],
    ),
    ("flask.route_reach", &["at", "blueprint"]),
    (
        "flask.sink",
        &[
            "path",
            "line",
            "machinery",
            "form",
            "class",
            "name",
            "value",
            "receiver",
            "blueprint",
            "exception",
        ],
    ),
    (
        "syn.gap",
        &[
            "construct",
            "path",
            "line",
            "col",
            "withholds_kind",
            "withholds_field",
            "extent",
        ],
    ),
    ("syn.node", &["path", "node", "line", "col", "end_line", "end_col"]),
    (
        "syn.definition",
        &[
            "path",
            "node",
            "line",
            "col",
            "end_line",
            "end_col",
            "name",
            "opens",
            "written_in",
            "definition_kind",
            "is_async",
            "is_generator",
        ],
    ),
    ("pysyn.pinned_package", &["package", "release"]),
    ("pysyn.module_name", &["module", "path"]),
    (
        "syn.statement",
        &[
            "path",
            "node",
            "line",
            "col",
            "end_line",
            "end_col",
            "scope",
            "owner_statement",
            "owner_definition",
            "statement_class",
            "body_field",
            "index",
        ],
    ),
    ("syn.control_reach", &["statement", "reached"]),
    ("pysyn.comparison", &["path", "node", "operators", "first_operator", "left", "right"]),
    (
        "syn.reference",
        &[
            "path", "node", "line", "col", "end_line", "end_col", "scope", "form", "context", "key_str", "dotted",
            "root", "last",
        ],
    ),
    ("syn.binding_site", &["reference", "site", "qualified", "target"]),
    (
        "syn.binding",
        &["name", "construct", "statement", "scope", "path", "node"],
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
            "scope",
            "statement",
            "dotted",
            "has_star",
            "has_double_star",
        ],
    ),
    (
        "syn.call_argument",
        &["call", "position", "keyword", "literal", "value"],
    ),
    (
        "syn.decorator",
        &["path", "node", "line", "col", "definition", "last", "dotted", "is_call"],
    ),
    (
        "syn.enclosure",
        &["inner", "ancestor", "ancestor_class", "distance", "role", "field_index"],
    ),
    (
        "syn.literal",
        &[
            "path",
            "node",
            "line",
            "col",
            "literal_type",
            "value_str",
            "value_bool",
            "parent",
            "index",
            "has_spread",
            "items",
        ],
    ),
];

type Fact<'a> = (&'a str, &'a Made);
type Point<'a> = (&'a str, i64, i64);
type Position = (i64, i64);

#[derive(Clone, Copy, PartialEq, Eq, PartialOrd, Ord)]
enum State {
    Holds,
    NoCase,
    FormUnread,
    BackendUnread,
    HookUnread,
    WriterUnread,
    ListingUnread,
    RevocationUnread,
    Withheld,
    Missing,
    Uncleared,
    RoleGuarded,
}

impl State {
    fn word(self) -> &'static str {
        match self {
            Self::Holds => "signout_holds",
            Self::NoCase => "signout_no_case",
            Self::FormUnread => "signout_form_unread",
            Self::BackendUnread => "signout_backend_unread",
            Self::HookUnread => "signout_hook_unread",
            Self::WriterUnread => "signout_writer_unread",
            Self::ListingUnread => "signout_listing_unread",
            Self::RevocationUnread => "signout_revocation_unread",
            Self::Withheld => "signout_withheld",
            Self::Missing => "signout_missing",
            Self::Uncleared => "signout_uncleared",
            Self::RoleGuarded => "signout_role_guarded",
        }
    }
}

struct Answer<'a> {
    state: State,
    points: Vec<Point<'a>>,
    detail: String,
    entry_found: &'static str,
    assumption: Option<&'static str>,
}

impl Answer<'_> {
    fn entry(mut self, found: &'static str) -> Self {
        self.entry_found = found;
        self
    }
}

#[derive(Clone, Copy, PartialEq, Eq)]
enum Effect {
    Clear,
    Login,
    OtherRemoval,
    Continue,
    Abort,
    Withhold,
    Unread,
}

#[derive(Clone, Copy, PartialEq, Eq, PartialOrd, Ord)]
enum Session {
    SignedIn,
    SignedOut,
    Withheld,
    Unread,
}

#[derive(Clone, Copy)]
struct Path<'a> {
    session: Session,
    place: &'a Made,
    prefer_place: bool,
}

struct Flow<'a> {
    live: Vec<Path<'a>>,
    exits: Vec<Path<'a>>,
    role: Vec<&'a Made>,
}

struct Registration<'a> {
    decorator: &'a Made,
    definition: Fact<'a>,
    qualified: &'a str,
    blueprint: &'a str,
    rule: &'a str,
    methods: BTreeSet<&'a str>,
}

struct View<'a> {
    definition: Fact<'a>,
    qualified: &'a str,
    routes: Vec<&'a Made>,
    registrations: BTreeSet<Point<'a>>,
}

struct Body<'a> {
    definition: &'a Made,
    statements: BTreeMap<(Option<&'a str>, &'a str), Vec<Fact<'a>>>,
    calls: BTreeMap<&'a str, Vec<Fact<'a>>>,
    stores: BTreeMap<&'a str, Vec<Fact<'a>>>,
}

struct Identity<'a> {
    declared: Option<&'a str>,
    login_api: bool,
    manager: bool,
    remember: bool,
    keys: BTreeSet<&'a str>,
    // One pass per key keeps successive partial removals and writes path-sensitive.
    watching: Option<&'a str>,
}

impl<'a> Identity<'a> {
    fn knows(&self, key: &str) -> bool {
        key == LOGIN_KEY || Some(key) == self.declared || self.keys.contains(key)
    }

    fn tracks(&self, key: &str) -> bool {
        self.watching.map_or_else(|| self.knows(key), |tracked| tracked == key)
    }
}

struct StockInstall<'a> {
    app_use: &'a str,
    call: &'a Made,
}

struct Reader<'a> {
    x: &'a Facts<'a>,
    registered: BTreeMap<String, (String, i64)>,
    nodes: BTreeMap<(&'a str, i64, &'static str), Fact<'a>>,
    sites: BTreeMap<&'a str, &'a Made>,
    children: BTreeMap<&'a str, Vec<&'a Made>>,
    ancestors: BTreeMap<&'a str, Vec<&'a Made>>,
    args: BTreeMap<&'a str, Vec<&'a Made>>,
    flask_pin: bool,
    werkzeug_pin: bool,
    login_pin: bool,
}

impl<'a> Reader<'a> {
    fn new(x: &'a Facts<'a>, registered: BTreeMap<String, (String, i64)>) -> Self {
        let mut nodes = BTreeMap::new();
        for kind in [
            "syn.node",
            "syn.definition",
            "syn.statement",
            "syn.call",
            "syn.reference",
            "syn.literal",
            "pysyn.comparison",
        ] {
            for (id, f) in x.of(kind) {
                if let Some((path, node)) = x.s(f, "path").zip(x.i(f, "node")) {
                    nodes.insert((path, node, kind), (id.as_str(), *f));
                }
            }
        }
        let sites = x
            .of("syn.binding_site")
            .iter()
            .filter_map(|(_, s)| Some((x.s(s, "reference")?, *s)))
            .collect();
        let mut children: BTreeMap<_, Vec<_>> = BTreeMap::new();
        let mut ancestors: BTreeMap<_, Vec<_>> = BTreeMap::new();
        for (_, e) in x.of("syn.enclosure") {
            if let Some(id) = x.s(e, "inner") {
                ancestors.entry(id).or_default().push(*e);
            }
            if let Some(id) = x.s(e, "ancestor") {
                children.entry(id).or_default().push(*e);
            }
        }
        let mut args: BTreeMap<_, Vec<_>> = BTreeMap::new();
        for (_, arg) in x.of("syn.call_argument") {
            if let Some(id) = x.s(arg, "call") {
                args.entry(id).or_default().push(*arg);
            }
        }
        let pinned = |package, release| {
            x.of("pysyn.pinned_package")
                .iter()
                .any(|(_, p)| x.s(p, "package") == Some(package) && x.s(p, "release") == Some(release))
        };
        let flask_pin = pinned("flask", "3.1.2");
        let login_pin = pinned("flask-login", "0.6.3");
        Self {
            x,
            registered,
            nodes,
            sites,
            children,
            ancestors,
            args,
            flask_pin,
            werkzeug_pin: pinned("werkzeug", "3.1.5"),
            login_pin,
        }
    }

    fn fact(&self, f: &'a Made, kind: &'static str) -> Option<Fact<'a>> {
        self.nodes
            .get(&(self.x.s(f, "path")?, self.x.i(f, "node")?, kind))
            .copied()
    }

    fn point(&self, f: &'a Made) -> Option<Point<'a>> {
        let col = if f.kind == "flask.sink" { 0 } else { self.x.i(f, "col")? };
        Some((self.x.s(f, "path")?, self.x.i(f, "line")?, col))
    }

    fn end(&self, f: &'a Made) -> Option<Position> {
        self.x.i(f, "end_line").zip(self.x.i(f, "end_col"))
    }

    fn inside(&self, inner: &'a Made, outer: &'a Made) -> bool {
        let (Some((ip, il, ic)), Some((op, ol, oc))) = (self.point(inner), self.point(outer)) else {
            return false;
        };
        ip == op && (il, ic) >= (ol, oc) && self.end(inner).zip(self.end(outer)).is_some_and(|(ie, oe)| ie <= oe)
    }

    fn enclosures(&self, f: &'a Made) -> &[&'a Made] {
        self.fact(f, "syn.node")
            .and_then(|(id, _)| self.children.get(id))
            .map_or(&[], Vec::as_slice)
    }

    fn child(&self, f: &'a Made, role: &str) -> Option<&'a Made> {
        let e = self
            .enclosures(f)
            .iter()
            .find(|e| self.x.i(e, "distance") == Some(1) && self.x.s(e, "role") == Some(role))?;
        self.x.by_id(self.x.s(e, "inner")?)
    }

    fn call_args(&self, id: &str) -> &[&'a Made] {
        self.args.get(id).map_or(&[], Vec::as_slice)
    }

    fn arg(&self, id: &str, pos: i64, name: &str) -> Option<&'a Made> {
        let arg = self
            .call_args(id)
            .iter()
            .find(|a| self.x.i(a, "position") == Some(pos) || self.x.s(a, "keyword") == Some(name))?;
        self.x.by_id(self.x.s(arg, "value")?)
    }

    fn text(&self, expr: &'a Made) -> Option<&'a str> {
        let (_, lit) = self.fact(expr, "syn.literal")?;
        (self.x.s(lit, "literal_type") == Some("str"))
            .then(|| self.x.s(lit, "value_str"))
            .flatten()
    }

    fn callee(&self, call: &'a Made) -> Option<Fact<'a>> {
        self.fact(self.child(call, "func")?, "syn.reference")
    }

    fn decorator_ref(&self, d: &'a Made) -> Option<Fact<'a>> {
        if self.x.b(d, "is_call") == Some(true) {
            self.callee(self.fact(d, "syn.call")?.1)
        } else {
            self.fact(d, "syn.reference")
        }
    }

    fn outside_name(&self, (id, r): Fact<'a>) -> Option<String> {
        let site = *self.sites.get(id)?;
        if self.x.s(site, "target") != Some("outside_input") {
            return None;
        }
        let q = self.x.s(site, "qualified")?;
        let root = self.x.s(r, "root")?;
        let dotted = self.x.s(r, "dotted")?;
        let binding = self.x.s(site, "site").and_then(|id| self.x.by_id(id));
        if binding.is_some_and(|b| self.x.s(b, "construct") == Some("import_dotted_head")) {
            return Some(dotted.to_owned());
        }
        Some(format!("{q}{}", dotted.strip_prefix(root)?))
    }

    fn binding(&self, (id, _): Fact<'a>) -> Option<&'a Made> {
        let site = self.sites.get(id)?;
        self.x.by_id(self.x.s(site, "site")?)
    }

    fn bound_value(&self, r: Fact<'a>) -> Option<&'a Made> {
        let b = self.binding(r)?;
        let s = self.x.by_id(self.x.s(b, "statement")?)?;
        if !matches!(self.x.s(s, "statement_class"), Some("Assign" | "AnnAssign"))
            || (self.x.s(b, "scope") == self.x.s(r.1, "scope") && self.point(s)? >= self.point(r.1)?)
        {
            return None;
        }
        // A unique nested assignment can supply an alias within its own suite.
        if let Some(owner) = self.x.s(s, "owner_statement") {
            let suite = self.x.s(s, "body_field")?;
            if !self.x.of("syn.statement").iter().any(|(_, use_stmt)| {
                self.x.s(use_stmt, "owner_statement") == Some(owner)
                    && self.x.s(use_stmt, "body_field") == Some(suite)
                    && self.inside(r.1, use_stmt)
            }) {
                return None;
            }
        }
        let value = self.child(s, "value")?;
        let target = self.fact(b, "syn.node")?.0;
        if self.enclosures(s).iter().any(|e| {
            self.x.s(e, "inner") == Some(target)
                && self.x.i(e, "distance") == Some(1)
                && matches!(self.x.s(e, "role"), Some("target" | "targets"))
        }) {
            return Some(value);
        }
        // Match a fixed-width unpacking by element position. Never credit the whole RHS
        // as the binding of an individual target (including a starred target).
        let slot = self.ancestors.get(target)?.iter().find_map(|e| {
            (self.x.i(e, "distance") == Some(1)
                && matches!(self.x.s(e, "ancestor_class"), Some("Tuple" | "List"))
                && self.x.s(e, "role") == Some("elts"))
            .then_some(*e)
        })?;
        let group = self.x.by_id(self.x.s(slot, "ancestor")?)?;
        let lhs = self.fact(group, "syn.literal")?.1;
        let (rhs_id, rhs) = self.fact(value, "syn.literal")?;
        if !self.inside(group, s)
            || !matches!(self.x.s(rhs, "literal_type"), Some("tuple" | "list"))
            || self.x.b(lhs, "has_spread") != Some(false)
            || self.x.b(rhs, "has_spread") != Some(false)
            || self.x.i(lhs, "items") != self.x.i(rhs, "items")
            || !self.enclosures(s).iter().any(|e| {
                self.x.i(e, "distance") == Some(1)
                    && self.x.s(e, "inner") == self.x.s(slot, "ancestor")
                    && self.x.s(e, "role") == Some("targets")
            })
        {
            return None;
        }
        let index = self.x.i(slot, "field_index")?;
        self.enclosures(value)
            .iter()
            .find_map(|e| {
                (self.x.i(e, "distance") == Some(1)
                    && self.x.s(e, "role") == Some("elts")
                    && self.x.i(e, "field_index") == Some(index))
                .then(|| self.x.by_id(self.x.s(e, "inner")?))
                .flatten()
            })
            .or_else(|| {
                self.x.of("syn.literal").iter().find_map(|(_, item)| {
                    (self.x.s(item, "parent") == Some(rhs_id) && self.x.i(item, "index") == Some(index))
                        .then_some(*item)
                })
            })
    }

    fn session_member(&self, reference: Fact<'a>, depth: u8) -> Option<String> {
        let (_, r) = reference;
        let q = self.outside_name(reference);
        if let Some(member) = q
            .as_deref()
            .and_then(|q| {
                q.strip_prefix("flask.session")
                    .or_else(|| q.strip_prefix("flask.globals.session"))
            })
            .filter(|s| s.is_empty() || s.starts_with('.'))
        {
            return Some(member.to_owned());
        }
        if depth == 0 {
            return None;
        }
        let member = self.x.s(r, "dotted")?.strip_prefix(self.x.s(r, "root")?)?;
        let alias = self.fact(self.bound_value(reference)?, "syn.reference")?;
        if !matches!(self.x.s(alias.1, "form"), Some("name" | "attribute_chain")) {
            return None;
        }
        self.session_member(alias, depth - 1).filter(String::is_empty)?;
        Some(member.to_owned())
    }

    fn constant_text(&self, expression: &'a Made) -> Option<&'a str> {
        self.text(expression).or_else(|| {
            let reference = self.fact(expression, "syn.reference")?;
            (self.x.s(reference.1, "form") == Some("name")).then_some(())?;
            self.text(self.bound_value(reference)?)
        })
    }

    fn subscript_key(&self, reference: &'a Made) -> Option<&'a str> {
        self.x
            .s(reference, "key_str")
            .or_else(|| self.constant_text(self.child(reference, "slice")?))
    }

    fn registrations(&self) -> Vec<Registration<'a>> {
        let mut out = Vec::new();
        for (_, sink) in self.x.of("flask.sink") {
            if self.x.s(sink, "machinery") != Some("routing")
                || self.x.s(sink, "form") != Some("registration")
                || self.x.s(sink, "class") != Some("change_read")
                || !matches!(self.x.s(sink, "receiver"), Some("application" | "blueprint"))
            {
                continue;
            }
            let Some(verb) = self.x.s(sink, "name") else { continue };
            if !matches!(verb, "route" | "get" | "post" | "put" | "patch" | "delete") {
                continue;
            }
            let Some((path, line)) = self.x.s(sink, "path").zip(self.x.i(sink, "line")) else {
                continue;
            };
            let Some((_, d)) = self.x.of("syn.decorator").iter().find(|(_, d)| {
                self.x.s(d, "path") == Some(path)
                    && self.x.i(d, "line") == Some(line)
                    && self.x.s(d, "last") == Some(verb)
            }) else {
                continue;
            };
            let Some(def_id) = self.x.s(d, "definition") else {
                continue;
            };
            let Some(def) = self.x.by_id(def_id) else { continue };
            let Some((cid, _)) = self.fact(d, "syn.call") else {
                continue;
            };
            let Some(rule) = self.arg(cid, 0, "rule").and_then(|arg| self.text(arg)) else {
                continue;
            };
            let Some(qualified) = self.x.s(sink, "value").filter(|s| !s.is_empty()) else {
                continue;
            };
            let blueprint = self.x.s(sink, "blueprint").unwrap_or("");
            let mut methods = BTreeSet::new();
            match verb {
                "route" => {
                    if let Some(value) = self.arg(cid, -1, "methods") {
                        let Some((lit_id, container)) = self.fact(value, "syn.literal") else {
                            continue;
                        };
                        if !matches!(self.x.s(container, "literal_type"), Some("list" | "tuple" | "set"))
                            || self.x.b(container, "has_spread") != Some(false)
                        {
                            continue;
                        }
                        methods.extend(self.x.of("syn.literal").iter().filter_map(|(_, lit)| {
                            (self.x.s(lit, "parent") == Some(lit_id) && self.x.i(lit, "index").is_some())
                                .then(|| self.text(lit))
                                .flatten()
                        }));
                    } else {
                        methods.insert("GET");
                    }
                }
                _ => {
                    let method = match verb {
                        "get" => "GET",
                        "post" => "POST",
                        "put" => "PUT",
                        "patch" => "PATCH",
                        _ => "DELETE",
                    };
                    methods.insert(method);
                }
            }
            out.push(Registration {
                decorator: *d,
                definition: (def_id, def),
                qualified,
                rule,
                blueprint,
                methods,
            });
        }
        out
    }

    fn binding_id(&self, (id, _): Fact<'a>) -> Option<&'a str> {
        self.x.s(self.sites.get(id)?, "site")
    }

    fn call_statement(&self, call: &'a Made) -> Option<&'a Made> {
        self.x.by_id(self.x.s(call, "statement")?)
    }

    fn binding_call(&self, binding: &'a Made) -> Option<Fact<'a>> {
        let st = self.x.by_id(self.x.s(binding, "statement")?)?;
        self.fact(self.child(st, "value")?, "syn.call")
    }

    fn is_manager_constructor(&self, call: &'a Made) -> bool {
        self.callee(call)
            .and_then(|ref_| self.outside_name(ref_))
            .is_some_and(|name| {
                matches!(
                    name.as_str(),
                    "flask_login.LoginManager" | "flask_login.login_manager.LoginManager"
                )
            })
    }

    fn stock_install(&self, registrations: &[Registration<'a>]) -> Option<StockInstall<'a>> {
        if !self.flask_pin || !self.login_pin {
            return None;
        }
        let applications = registrations
            .iter()
            .filter(|reg| reg.blueprint.is_empty())
            .filter_map(|reg| self.binding_id(self.decorator_ref(reg.decorator)?))
            .collect::<BTreeSet<_>>();
        let mut ids = applications.into_iter();
        let application = ids.next()?;
        if ids.next().is_some() {
            return None;
        }
        let app = self.x.by_id(application)?;
        let constructor = self.binding_call(app)?.1;
        let is_flask = self
            .callee(constructor)
            .and_then(|r| self.outside_name(r))
            .is_some_and(|q| matches!(q.as_str(), "flask.Flask" | "flask.app.Flask"));
        if !is_flask {
            return None;
        }
        let app_scope = self.x.s(app, "scope")?;
        let mut installs = Vec::new();
        for (id, call) in self.x.of("syn.call") {
            if self.x.s(call, "scope") != Some(app_scope)
                || self.point(call) <= self.point(constructor)
                || self.x.b(call, "has_star") != Some(false)
                || self.x.b(call, "has_double_star") != Some(false)
                || self.call_args(id).len() != 1
            {
                continue;
            }
            let Some(st) = self.call_statement(call) else { continue };
            if self.x.s(st, "owner_statement").is_some() || !self.call_is_value(st, call) {
                continue;
            }
            let Some(a) = self.arg(id, 0, "app").and_then(|arg| self.fact(arg, "syn.reference")) else {
                continue;
            };
            if self.x.s(a.1, "form") != Some("name") || self.binding_id(a) != Some(application) {
                continue;
            }
            let manager = if self.is_manager_constructor(call) {
                let mut bindings = self.x.of("syn.binding").iter().filter(|(_, binding)| {
                    self.x.s(binding, "statement") == self.x.s(call, "statement")
                        && self.x.s(binding, "construct") == Some("assign")
                });
                let Some((binding, _)) = bindings.next() else { continue };
                if bindings.next().is_some() {
                    continue;
                }
                (binding.as_str(), None)
            } else {
                let Some(callee) = self.callee(call) else { continue };
                let (_, r) = callee;
                if self
                    .x
                    .s(r, "root")
                    .zip(self.x.s(r, "dotted"))
                    .is_none_or(|(root, dotted)| dotted.strip_prefix(root) != Some(".init_app"))
                {
                    continue;
                }
                let Some(binding) = self.binding_id(callee) else {
                    continue;
                };
                let Some((new_id, initializer)) = self.bound_value(callee).and_then(|v| self.fact(v, "syn.call"))
                else {
                    continue;
                };
                if !self.is_manager_constructor(initializer)
                    || !self.call_args(new_id).is_empty()
                    || self.x.b(initializer, "has_star") != Some(false)
                    || self.x.b(initializer, "has_double_star") != Some(false)
                {
                    continue;
                }
                (binding, Some(callee.0))
            };
            if self.stock_loader(manager.0, manager.1) {
                installs.push(StockInstall {
                    app_use: a.0,
                    call: *call,
                });
            }
        }
        let [install] = installs.as_slice() else { return None };
        Some(StockInstall { ..*install })
    }

    fn stock_loader(&self, manager: &str, initializing: Option<&str>) -> bool {
        let Some(binding) = self.x.by_id(manager) else {
            return false;
        };
        let mut loaders = BTreeSet::new();
        for (_, d) in self.x.of("syn.decorator") {
            if self.x.s(d, "last") != Some("user_loader") || self.x.b(d, "is_call") != Some(false) {
                continue;
            }
            let Some(r) = self.decorator_ref(d) else { continue };
            if self.binding_id(r) != Some(manager)
                || self
                    .x
                    .s(r.1, "root")
                    .zip(self.x.s(r.1, "dotted"))
                    .is_none_or(|(root, dotted)| dotted.strip_prefix(root) != Some(".user_loader"))
            {
                continue;
            }
            let loader = self.x.s(d, "definition").and_then(|id| self.x.by_id(id));
            if loader.is_some_and(|def| {
                self.x.s(def, "definition_kind") == Some("function")
                    && self.x.b(def, "is_async") == Some(false)
                    && self.x.b(def, "is_generator") == Some(false)
            }) {
                loaders.insert(r.0);
            }
        }
        loaders.len() == 1
            && self.x.of("syn.reference").iter().all(|(id, r)| {
                let id = id.as_str();
                self.binding_id((id, *r)) != Some(manager)
                    || initializing == Some(id)
                    || loaders.contains(id)
                    || (self.x.s(r, "context") == Some("store")
                        && self.x.s(r, "path") == self.x.s(binding, "path")
                        && self.x.i(r, "node") == self.x.i(binding, "node"))
            })
    }

    fn accounts_for_listing_gaps(
        &self,
        install: Option<&StockInstall<'a>>,
        registrations: &[Registration<'a>],
        routes: &[&'a Made],
    ) -> bool {
        let applications = registrations
            .iter()
            .filter(|reg| reg.blueprint.is_empty())
            .filter_map(|reg| self.binding_id(self.decorator_ref(reg.decorator)?))
            .collect::<BTreeSet<_>>();
        if applications.len() != 1 {
            return false;
        }
        let Some(&application) = applications.first() else {
            return false;
        };
        let Some(app) = self.x.by_id(application) else {
            return false;
        };
        let Some(path) = self.x.s(app, "path") else {
            return false;
        };
        let qualified = self
            .x
            .of("pysyn.module_name")
            .iter()
            .find_map(|(_, m)| {
                (self.x.s(m, "path") == Some(path))
                    .then(|| self.x.s(m, "module"))
                    .flatten()
            })
            .zip(self.x.s(app, "name"))
            .map(|(module, name)| format!("{module}.{name}"));
        let mut allowed = registrations
            .iter()
            .filter_map(|reg| self.decorator_ref(reg.decorator).map(|r| r.0))
            .collect::<BTreeSet<_>>();
        // These two uses do not register a URL. Their effects on the saved
        // session are checked independently, before the answer is served.
        let mut session_places = BTreeSet::new();
        for (_, sink) in self.x.of("flask.sink") {
            if self.x.s(sink, "receiver") != Some("application") {
                continue;
            }
            if self.x.s(sink, "name") == Some("after_request") && self.x.s(sink, "form") == Some("registration") {
                for (_, d) in self.x.of("syn.decorator") {
                    if self.x.s(d, "path") == self.x.s(sink, "path")
                        && self.x.i(d, "line") == self.x.i(sink, "line")
                        && self.x.s(d, "last") == Some("after_request")
                        && let Some(r) = self.decorator_ref(d)
                        && self.binding_id(r) == Some(application)
                    {
                        allowed.insert(r.0);
                        session_places.extend(self.point(r.1));
                    }
                }
            }
            if self.x.s(sink, "name") == Some("session_interface") && self.x.s(sink, "form") == Some("store") {
                for (id, r) in self.x.of("syn.reference") {
                    if self.x.s(r, "path") == self.x.s(sink, "path")
                        && self.x.i(r, "line") == self.x.i(sink, "line")
                        && self.x.s(r, "context") == Some("store")
                        && self
                            .x
                            .s(r, "dotted")
                            .zip(self.x.s(r, "root"))
                            .is_some_and(|(d, root)| d.strip_prefix(root) == Some(".session_interface"))
                        && self.binding_id((id, r)) == Some(application)
                    {
                        allowed.insert(id.as_str());
                        session_places.extend(self.point(r));
                    }
                }
            }
        }
        if self.x.of("syn.reference").iter().any(|(id, r)| {
            let id = id.as_str();
            if self.binding_id((id, r)) != Some(application) {
                // Refuse a second spelling of the object, even if it appears to be an import alias.
                return self
                    .sites
                    .get(id)
                    .and_then(|s| self.x.s(s, "qualified"))
                    .is_some_and(|q| {
                        qualified.as_deref().is_some_and(|app| {
                            q == app || q.strip_prefix(app).is_some_and(|tail| tail.starts_with('.'))
                        })
                    });
            }
            if install.is_some_and(|install| id == install.app_use)
                || allowed.contains(id)
                || (self.x.s(r, "context") == Some("store")
                    && self.x.s(r, "path") == self.x.s(app, "path")
                    && self.x.i(r, "node") == self.x.i(app, "node"))
            {
                return false;
            }
            !self.ordinary_key_assignment(r)
        }) {
            return false;
        }
        if self.x.of("flask.sink").iter().any(|(_, sink)| {
            (matches!(self.x.s(sink, "machinery"), Some("pre_view" | "signal"))
                && !matches!(self.x.s(sink, "name"), Some("after_request" | "after_app_request")))
                || self.x.s(sink, "exception") == Some("e6_view_replaced")
        }) {
            return false;
        }
        let (call_place, app_place) = (
            install.and_then(|i| self.point(i.call)),
            install
                .and_then(|i| self.x.by_id(i.app_use))
                .and_then(|r| self.point(r)),
        );
        let mentioned_here = |place: Option<Point<'_>>, opener: &str| {
            place.is_some_and(|(path, line, col)| opener.starts_with(&format!("{path}:{line}:{col} ")))
        };
        let gaps = self
            .x
            .of("syn.gap")
            .iter()
            .filter(|(_, g)| {
                self.x.s(g, "withholds_kind") == Some("flask.route") && self.x.s(g, "withholds_field") == Some("listed")
            })
            .map(|(_, g)| *g)
            .collect::<Vec<_>>();
        let in_view = |opener: &str| {
            registrations.iter().any(|reg| {
                let Some((path, line, col)) = self.point(reg.definition.1) else {
                    return false;
                };
                let location = opener
                    .strip_prefix(path)
                    .and_then(|rest| rest.strip_prefix(':'))
                    .and_then(|rest| rest.split_once(' '))
                    .and_then(|(location, _)| location.split_once(':'))
                    .and_then(|(line, col)| Some((line.parse::<i64>().ok()?, col.parse::<i64>().ok()?)));
                location.is_some_and(|location| {
                    (line, col) <= location && self.end(reg.definition.1).is_some_and(|end| location <= end)
                })
            })
        };
        gaps.iter().any(|g| {
            matches!(
                self.x.s(g, "construct"),
                Some("flask.application_use_unread" | "flask.listing_not_closed")
            )
        }) && gaps.iter().all(|g| match self.x.s(g, "construct") {
            Some("flask.application_use_unread") => true,
            Some("flask.listing_not_closed") => self.point(g).is_none_or(|p| {
                Some(p) == call_place
                    || Some(p) == app_place
                    || session_places.contains(&p)
                    || registrations.iter().any(|reg| {
                        self.point(reg.definition.1)
                            .is_some_and(|start| start.0 == p.0 && start <= p)
                            && self.end(reg.definition.1).is_some_and(|end| (p.1, p.2) <= end)
                    })
            }),
            _ => false,
        }) && routes.iter().all(|route| {
            self.x.s(route, "reach_opener").is_none_or(|opener| {
                opener.is_empty()
                    || mentioned_here(call_place, opener)
                    || mentioned_here(app_place, opener)
                    || session_places.iter().any(|p| mentioned_here(Some(*p), opener))
                    || in_view(opener)
            })
        })
    }

    fn ordinary_key_assignment(&self, r: &'a Made) -> bool {
        if self.x.s(r, "context") != Some("store")
            || self
                .x
                .s(r, "root")
                .zip(self.x.s(r, "dotted"))
                .is_none_or(|(root, dotted)| dotted.strip_prefix(root) != Some(".secret_key"))
        {
            return false;
        }
        let Some((node, _)) = self.fact(r, "syn.node") else {
            return false;
        };
        self.ancestors.get(node).into_iter().flatten().any(|e| {
            self.x.i(e, "distance") == Some(1)
                && self.x.s(e, "role") == Some("targets")
                && self.x.s(e, "ancestor_class") == Some("Assign")
                && self
                    .x
                    .s(e, "ancestor")
                    .and_then(|id| self.x.by_id(id))
                    .and_then(|n| self.fact(n, "syn.statement"))
                    .is_some_and(|(_, st)| {
                        self.x.s(st, "owner_statement").is_none()
                            && self
                                .child(st, "value")
                                .and_then(|value| self.text(value))
                                .is_some_and(|txt| !txt.is_empty())
                    })
        })
    }

    fn views(&self, route_facts: &[&'a Made], registrations: &[Registration<'a>]) -> Result<Vec<View<'a>>, &'a Made> {
        let mut views: BTreeMap<&str, View<'a>> = BTreeMap::new();
        for &route in route_facts {
            let at = self.x.s(route, "at").ok_or(route)?;
            let (method, rule) = at.split_once(' ').ok_or(route)?;
            let blueprint = self
                .x
                .of("flask.route_reach")
                .iter()
                .find(|(_, reach)| self.x.s(reach, "at") == Some(at))
                .and_then(|(_, r)| self.x.s(r, "blueprint"));
            let (definition, decorator) = self.registered.get(at).ok_or(route)?;
            let mut matched = registrations.iter().filter(|r| {
                r.definition.0 == definition.as_str()
                    && self.x.i(r.decorator, "index") == Some(*decorator)
                    && r.methods.iter().any(|m| m.eq_ignore_ascii_case(method)
                    || (method == "HEAD" && self.x.s(route, "implicit") == Some("head") && m.eq_ignore_ascii_case("GET")))
                    && match blueprint {
                        Some("") | None => r.blueprint.is_empty() && r.rule == rule,
                        Some(blueprint) => {
                            r.blueprint == blueprint
                                && (r.rule == rule
                                    || rule
                                        .strip_suffix(r.rule.trim_start_matches('/'))
                                        .is_some_and(|prefix| prefix.ends_with('/')))
                        }
                    }
            });
            let first = matched.next().ok_or(route)?;
            if matched.any(|candidate| candidate.definition.0 != first.definition.0) {
                return Err(route);
            }
            let entry = views.entry(first.definition.0).or_insert_with(|| View {
                definition: first.definition,
                qualified: first.qualified,
                routes: Vec::new(),
                registrations: registrations
                    .iter()
                    .filter(|reg| reg.definition.0 == first.definition.0)
                    .filter_map(|reg| self.point(reg.decorator))
                    .collect(),
            });
            entry.routes.push(route);
        }
        Ok(views.into_values().collect())
    }

    fn body(&self, definition: Fact<'a>) -> Option<Body<'a>> {
        let (id, def) = definition;
        if self.x.s(def, "definition_kind") != Some("function")
            || self.x.b(def, "is_async") != Some(false)
            || self.x.b(def, "is_generator") != Some(false)
        {
            return None;
        }
        let scope = self.x.s(def, "opens")?;
        let mut statements: BTreeMap<_, Vec<_>> = BTreeMap::new();
        let mut by_node = BTreeMap::new();
        for (sid, statement) in self.x.of("syn.statement") {
            if self.x.s(statement, "scope") != Some(scope) {
                continue;
            }
            let owner = self.x.s(statement, "owner_statement");
            if owner.is_none() && self.x.s(statement, "owner_definition") != Some(id) {
                continue;
            }
            let role = self.x.s(statement, "body_field")?;
            by_node.insert(self.x.i(statement, "node")?, sid.as_str());
            statements
                .entry((owner, role))
                .or_default()
                .push((sid.as_str(), *statement));
        }
        for list in statements.values_mut() {
            list.sort_by_key(|(_, st)| self.x.i(st, "index"));
        }
        if !statements.contains_key(&(None, "body")) {
            return None;
        }
        let mut calls: BTreeMap<_, Vec<_>> = BTreeMap::new();
        for (cid, call) in self.x.of("syn.call") {
            if self.x.s(call, "scope") != Some(scope) {
                continue;
            }
            if let Some(sid) = self.x.s(call, "statement") {
                calls.entry(sid).or_default().push((cid.as_str(), *call));
            }
        }
        let mut stores: BTreeMap<_, Vec<_>> = BTreeMap::new();
        for (rid, r) in self.x.of("syn.reference") {
            if self.x.s(r, "scope") != Some(scope)
                || self.x.s(r, "context") == Some("load")
                || self.x.s(r, "form") != Some("subscript_on_chain")
            {
                continue;
            }
            let (node, _) = self.fact(r, "syn.node")?;
            let nearest = self
                .ancestors
                .get(node)?
                .iter()
                .filter_map(|e| {
                    let ancestor = self.x.by_id(self.x.s(e, "ancestor")?)?;
                    Some((self.x.i(e, "distance")?, *by_node.get(&self.x.i(ancestor, "node")?)?))
                })
                .min_by_key(|(distance, _)| *distance);
            let (_, sid) = nearest?;
            stores.entry(sid).or_default().push((rid.as_str(), *r));
        }
        Some(Body {
            definition: def,
            statements,
            calls,
            stores,
        })
    }

    fn store_effect(&self, reference: Fact<'a>, identity: &Identity) -> Effect {
        let (_, r) = reference;
        if self.x.s(r, "form") != Some("subscript_on_chain") {
            return Effect::Continue;
        }
        if self.session_member(reference, 8).as_deref() != Some("") {
            // An unresolved write through a local name could restore a session key.
            // A literal non-session mapping cannot.
            if self.subscript_key(r).is_none_or(|key| identity.tracks(key))
                && self.outside_name(reference).is_none()
                && self
                    .bound_value(reference)
                    .and_then(|v| self.fact(v, "syn.literal"))
                    .is_none()
            {
                return Effect::Withhold;
            }
            return Effect::Continue;
        }
        let Some(key) = self.subscript_key(r) else {
            return Effect::Withhold;
        };
        if self.x.s(r, "context") == Some("delete") {
            if !identity.tracks(key) {
                return Effect::OtherRemoval;
            }
            return if self.flask_pin && self.werkzeug_pin && !identity.remember {
                Effect::Clear
            } else {
                Effect::Withhold
            };
        }
        if identity.tracks(key) {
            Effect::Login
        } else {
            Effect::Continue
        }
    }

    fn call_effect(&self, id: &str, call: &'a Made, identity: &Identity) -> Effect {
        let Some(r) = self.callee(call) else {
            return Effect::Unread;
        };
        let name = self.outside_name(r);
        let plain_args = self.x.b(call, "has_star") == Some(false) && self.x.b(call, "has_double_star") == Some(false);
        match name.as_deref() {
            Some("flask_login.logout_user" | "flask_login.utils.logout_user")
                if plain_args && self.call_args(id).is_empty() =>
            {
                return if !self.login_pin || !self.flask_pin || !self.werkzeug_pin || !identity.manager {
                    Effect::Withhold
                } else if identity
                    .watching
                    .is_none_or(|key| matches!(key, "_user_id" | "_fresh" | "_id"))
                {
                    Effect::Clear
                } else {
                    Effect::OtherRemoval
                };
            }
            Some("flask_login.login_user" | "flask_login.utils.login_user") => {
                return if identity
                    .watching
                    .is_none_or(|key| matches!(key, "_user_id" | "_fresh" | "_id"))
                {
                    Effect::Login
                } else {
                    Effect::Continue
                };
            }
            Some("flask.abort" | "flask.helpers.abort" | "werkzeug.exceptions.abort") => return Effect::Abort,
            Some(
                "flask.redirect"
                | "flask.helpers.redirect"
                | "werkzeug.utils.redirect"
                | "flask.url_for"
                | "flask.helpers.url_for"
                | "flask.flash"
                | "flask.helpers.flash"
                | "flask.make_response"
                | "flask.helpers.make_response"
                | "flask.jsonify"
                | "flask.json.jsonify",
            ) => {
                return Effect::Continue;
            }
            _ => {}
        }
        if self.login_pin
            && matches!(
                name.as_deref(),
                Some(
                    "flask_login.current_user._get_current_object"
                        | "flask_login.utils.current_user._get_current_object"
                )
            )
        {
            return Effect::Continue;
        }
        if name.as_deref().is_some_and(|name| {
            name.strip_prefix("flask.request.")
                .or_else(|| name.strip_prefix("flask.globals.request."))
                .is_some_and(|part| {
                    matches!(
                        part,
                        "form.get" | "args.get" | "values.get" | "headers.get" | "cookies.get"
                    )
                })
        }) {
            return Effect::Continue;
        }
        if let Some(member) = self.session_member(r, 8) {
            return match member.as_str() {
                ".clear" if plain_args && self.call_args(id).is_empty() => {
                    if self.flask_pin && self.werkzeug_pin && !identity.remember {
                        Effect::Clear
                    } else {
                        Effect::Withhold
                    }
                }
                ".pop"
                    if plain_args
                        && (1..=2).contains(&self.call_args(id).len())
                        && self.call_args(id).iter().all(|arg| self.x.s(arg, "keyword").is_none()) =>
                {
                    match self.arg(id, 0, "").and_then(|value| self.constant_text(value)) {
                        Some(key) if identity.tracks(key) => {
                            if self.flask_pin && self.werkzeug_pin && !identity.remember {
                                Effect::Clear
                            } else {
                                Effect::Withhold
                            }
                        }
                        Some(_) => Effect::OtherRemoval,
                        None => Effect::Withhold,
                    }
                }
                ".get" | ".keys" | ".values" | ".items" | ".copy" => Effect::Continue,
                _ => Effect::Unread,
            };
        }
        Effect::Unread
    }

    fn call_is_value(&self, statement: &'a Made, call: &'a Made) -> bool {
        self.child(statement, "value")
            .and_then(|v| self.fact(v, "syn.call"))
            .is_some_and(|(_, root)| std::ptr::eq(root, call))
    }

    fn noninitial(&self, body: &Body<'a>, identity: &mut Identity<'a>) {
        for (sid, calls) in &body.calls {
            if self.reached(sid) == Some(false) {
                continue;
            }
            for &(cid, call) in calls {
                if self
                    .callee(call)
                    .and_then(|r| self.outside_name(r))
                    .is_some_and(|name| {
                        matches!(name.as_str(), "flask_login.login_user" | "flask_login.utils.login_user")
                    })
                {
                    identity.login_api = true;
                    let remember = self.arg(cid, 1, "remember");
                    identity.remember |= self.x.b(call, "has_star") != Some(false)
                        || self.x.b(call, "has_double_star") != Some(false)
                        || remember.is_some_and(|value| {
                            self.fact(value, "syn.literal")
                                .and_then(|(_, lit)| self.x.b(lit, "value_bool"))
                                != Some(false)
                        });
                }
            }
        }
        for (sid, stores) in &body.stores {
            if self.reached(sid) == Some(false) {
                continue;
            }
            for &r in stores {
                if self.store_effect(r, identity) == Effect::Login
                    && let Some(key) = self.subscript_key(r.1)
                {
                    identity.keys.insert(key);
                }
            }
        }
    }

    fn reached(&self, sid: &str) -> Option<bool> {
        self.x
            .of("syn.control_reach")
            .iter()
            .find(|(_, reach)| self.x.s(reach, "statement") == Some(sid))
            .and_then(|(_, reach)| self.x.b(reach, "reached"))
    }

    fn role_condition(&self, expression: &'a Made, elevated: &BTreeSet<&str>) -> bool {
        self.x.of("syn.reference").iter().any(|(id, r)| {
            if !self.inside(r, expression) {
                return false;
            }
            let reference = (id.as_str(), *r);
            let role_member = r.kind == "syn.reference"
                && self.x.s(r, "last").is_some_and(|last| {
                    matches!(
                        last,
                        "roles"
                            | "role"
                            | "is_admin"
                            | "is_staff"
                            | "is_superuser"
                            | "has_role"
                            | "has_roles"
                            | "has_perm"
                            | "has_permission"
                    )
                });
            if role_member
                && self.outside_name(reference).is_some_and(|q| {
                    q.starts_with("flask_login.current_user.")
                        || q.starts_with("flask_login.utils.current_user.")
                        || q.starts_with("flask_security.current_user.")
                })
            {
                return true;
            }
            let is_role_key = |key: &str| {
                elevated.contains(key)
                    || matches!(
                        key,
                        "role" | "roles" | "is_admin" | "admin" | "is_staff" | "permissions"
                    )
            };
            if self.session_member(reference, 8).as_deref() == Some("") {
                return self.subscript_key(r).is_some_and(is_role_key);
            }
            self.session_member(reference, 8).as_deref() == Some(".get")
                && self.x.of("syn.call").iter().any(|(cid, c)| {
                    self.inside(c, expression)
                        && self.callee(c).is_some_and(|callee| callee.0 == id)
                        && self
                            .arg(cid, 0, "key")
                            .and_then(|key| self.constant_text(key))
                            .is_some_and(is_role_key)
                })
        })
    }

    fn blocking_decorator(
        &self,
        view: &View<'a>,
        guards: &[(String, Option<String>, Option<String>)],
        identity: &Identity,
        elevated: &BTreeSet<&str>,
    ) -> Option<(State, &'a Made)> {
        let mut unread = None;
        for (_, d) in self.x.of("syn.decorator") {
            if self.x.s(d, "definition") != Some(view.definition.0) {
                continue;
            }
            let point = self.point(d)?;
            // A decorator above the route runs after Flask captures the function. One
            // below any listed registration is part of that route's callable.
            if view.registrations.contains(&point) || !view.registrations.iter().any(|p| *p < point) {
                continue;
            }
            let reference = self.decorator_ref(d);
            let resolved = reference.and_then(|r| self.outside_name(r));
            if self.login_pin
                && identity.manager
                && matches!(
                    resolved.as_deref(),
                    Some("flask_login.login_required" | "flask_login.utils.login_required")
                )
            {
                continue;
            }
            if resolved.as_deref().is_some_and(|q| {
                let Some((module, name)) = q.rsplit_once('.') else {
                    return false;
                };
                (self.login_pin
                    && matches!(module, "flask_login" | "flask_login.utils")
                    && name == "fresh_login_required")
                    || (matches!(
                        module,
                        "flask_security" | "flask_security.decorators" | "flask_user" | "flask_user.decorators"
                    ) && matches!(
                        name,
                        "roles_required" | "roles_accepted" | "permissions_required" | "permissions_accepted"
                    ))
            }) {
                return Some((State::RoleGuarded, d));
            }
            let guard = self.x.s(d, "last").and_then(|name| guards.iter().find(|g| g.0 == name));
            let trusted_guard = view.routes.iter().any(|r| self.x.b(r, "decorator_guard") == Some(true));
            if let Some((_, key, _)) = guard {
                if trusted_guard && key.as_deref().is_some_and(|k| elevated.contains(k)) {
                    return Some((State::RoleGuarded, d));
                }
                if trusted_guard
                    && key
                        .as_deref()
                        .is_some_and(|k| k == LOGIN_KEY || Some(k) == identity.declared)
                {
                    continue;
                }
            }
            let guard_def = reference
                .and_then(|r| self.binding(r))
                .and_then(|b| self.fact(b, "syn.definition"))
                .map(|(_, d)| d);
            if guard_def.is_some_and(|definition| {
                self.x.of("syn.statement").iter().any(|(_, s)| {
                    self.x.s(s, "statement_class") == Some("If")
                        && self.inside(s, definition)
                        && self
                            .child(s, "test")
                            .is_some_and(|test| self.role_condition(test, elevated))
                        && self.x.of("syn.statement").iter().any(|(_, inner)| {
                            self.inside(inner, s) && self.x.s(inner, "statement_class") == Some("Return")
                        })
                })
            }) {
                return Some((State::RoleGuarded, d));
            }
            unread.get_or_insert((State::FormUnread, *d));
        }
        unread
    }

    fn transition_shape(&self, body: &Body<'a>, identity: &Identity) -> (bool, bool, Option<(State, &'a Made)>) {
        let mut sign_in = false;
        let mut sign_out = false;
        let mut unread = None;
        for (sid, calls) in &body.calls {
            if self.reached(sid) == Some(false) {
                continue;
            }
            for &(cid, c) in calls {
                let effect = self.call_effect(cid, c, identity);
                if effect == Effect::Withhold {
                    unread = Some((State::Withheld, c));
                } else if effect == Effect::Unread {
                    unread.get_or_insert((State::WriterUnread, c));
                }
                sign_in |= effect == Effect::Login;
                sign_out |= effect == Effect::Clear
                    || self.callee(c).is_some_and(|r| {
                        matches!(
                            self.outside_name(r).as_deref(),
                            Some("flask_login.logout_user" | "flask_login.utils.logout_user")
                        ) || self.session_member(r, 8).as_deref() == Some(".clear")
                    });
            }
        }
        for (sid, stores) in &body.stores {
            if self.reached(sid) == Some(false) {
                continue;
            }
            for &r in stores {
                let effect = self.store_effect(r, identity);
                if effect == Effect::Withhold {
                    unread = Some((State::Withheld, r.1));
                }
                sign_in |= effect == Effect::Login;
                sign_out |= effect == Effect::Clear;
            }
        }
        (sign_in, sign_out, unread)
    }

    fn apply(&self, flow: &mut Flow<'a>, effect: Effect, place: &'a Made, unconditional: bool) {
        if effect == Effect::Continue {
            return;
        }
        if effect == Effect::Abort && unconditional {
            flow.exits.extend(flow.live.drain(..).map(|mut path| {
                if !path.prefer_place {
                    path.place = place;
                }
                path
            }));
            return;
        }
        let mut changed = Vec::new();
        for mut path in flow.live.iter().copied() {
            match effect {
                Effect::Clear if !matches!(path.session, Session::Unread | Session::Withheld) => {
                    path = Path {
                        session: Session::SignedOut,
                        place,
                        prefer_place: true,
                    };
                }
                Effect::Login => {
                    path = Path {
                        session: Session::SignedIn,
                        place,
                        prefer_place: true,
                    };
                }
                Effect::OtherRemoval if path.session == Session::SignedIn => {
                    path.place = place;
                    path.prefer_place = true;
                }
                Effect::Withhold => {
                    path = Path {
                        session: Session::Withheld,
                        place,
                        prefer_place: true,
                    };
                }
                Effect::Unread | Effect::Abort if path.session != Session::Withheld => {
                    path = Path {
                        session: Session::Unread,
                        place,
                        prefer_place: true,
                    };
                }
                _ => {}
            }
            changed.push(path);
        }
        if unconditional || matches!(effect, Effect::Unread | Effect::Withhold) {
            flow.live = changed;
        } else {
            flow.live.extend(changed);
        }
        compact(&mut flow.live);
    }

    /// Only the imported request proxy and an exact string comparison constrain dispatch.
    fn method_test(&self, test: &'a Made, method: &str) -> Option<bool> {
        let (_, cmp) = self.fact(test, "pysyn.comparison")?;
        if self.x.i(cmp, "operators") != Some(1) {
            return None;
        }
        let left = self.x.by_id(self.x.s(cmp, "left")?)?;
        let right = self.x.by_id(self.x.s(cmp, "right")?)?;
        let request_method = |node| self.fact(node, "syn.reference")
            .and_then(|r| self.outside_name(r))
            .is_some_and(|name| matches!(&name[..], "flask.request.method" | "flask.globals.request.method"));
        let expected = if request_method(left) {
            self.text(right)?
        } else if request_method(right) {
            self.text(left)?
        } else {
            return None;
        };
        match self.x.s(cmp, "first_operator") {
            Some("Eq") => Some(method == expected),
            Some("NotEq") => Some(method != expected),
            _ => None,
        }
    }

    fn follow(
        &self,
        body: &Body<'a>,
        key: (Option<&str>, &str),
        live: Vec<Path<'a>>,
        identity: &Identity,
        elevated: &BTreeSet<&str>,
        method: &str,
        depth: u8,
    ) -> Flow<'a> {
        let mut flow = Flow {
            live,
            exits: Vec::new(),
            role: Vec::new(),
        };
        if depth == 0 {
            self.apply(&mut flow, Effect::Unread, body.definition, true);
            return flow;
        }
        let Some(statements) = body.statements.get(&key) else {
            return flow;
        };
        for &(sid, st) in statements {
            if flow.live.is_empty() {
                break;
            }
            if self.reached(sid) == Some(false) {
                continue;
            }
            let form = self.x.s(st, "statement_class").unwrap_or("");
            if matches!(form, "FunctionDef" | "AsyncFunctionDef")
                && self.fact(st, "syn.definition").is_some_and(|(id, _)| {
                    !self
                        .x
                        .of("syn.decorator")
                        .iter()
                        .any(|(_, d)| self.x.s(d, "definition") == Some(id))
                })
                && !body.calls.contains_key(sid)
            {
                // Defining an undecorated function does not execute its body. Calls
                // evaluated in its header are attributed to the defining statement.
                continue;
            }
            let test = (form == "If").then(|| self.child(st, "test")).flatten();
            let role_test = test.is_some_and(|test| self.role_condition(test, elevated));
            if !matches!(
                form,
                "Expr" | "Assign" | "AnnAssign" | "AugAssign" | "Delete" | "Return" | "Raise" | "If" | "Pass"
            ) {
                self.apply(&mut flow, Effect::Unread, st, true);
                continue;
            }
            if let Some(calls) = body.calls.get(sid) {
                for &(cid, call) in calls {
                    let effect = self.call_effect(cid, call, identity);
                    if !(role_test && effect == Effect::Unread && test.is_some_and(|test| self.inside(call, test))) {
                        self.apply(&mut flow, effect, call, self.call_is_value(st, call));
                    }
                }
            }
            if let Some(stores) = body.stores.get(sid) {
                for &r in stores {
                    self.apply(&mut flow, self.store_effect(r, identity), r.1, true);
                }
            }
            match form {
                "Return" | "Raise" => {
                    flow.exits.extend(flow.live.drain(..).map(|mut path| {
                        if !path.prefer_place {
                            path.place = st;
                        }
                        path
                    }));
                }
                "If" => {
                    let mut truth = test
                        .and_then(|t| self.fact(t, "syn.literal"))
                        .and_then(|(_, lit)| self.x.b(lit, "value_bool"))
                        .or_else(|| test.and_then(|t| self.method_test(t, method)));
                    if identity.manager
                        && self.login_pin
                        && identity.declared.is_none_or(|key| key == LOGIN_KEY)
                        && flow
                            .live
                            .iter()
                            .all(|path| path.session == Session::SignedIn && !path.prefer_place)
                        && test
                            .and_then(|t| self.fact(t, "syn.reference"))
                            .and_then(|r| self.outside_name(r))
                            .is_some_and(|q| {
                                matches!(
                                    q.as_str(),
                                    "flask_login.current_user.is_authenticated"
                                        | "flask_login.utils.current_user.is_authenticated"
                                )
                            })
                    {
                        truth = Some(true);
                    }
                    let mut next = Vec::new();
                    let mut reaches_clear = false;
                    for (field, taken) in [("body", true), ("orelse", false)] {
                        if truth.is_some_and(|value| value != taken) {
                            continue;
                        }
                        let branch = self.follow(
                            body,
                            (Some(sid), field),
                            flow.live.clone(),
                            identity,
                            elevated,
                            method,
                            depth - 1,
                        );
                        let block = role_test && branch.exits.iter().any(|path| path.session == Session::SignedIn);
                        if block {
                            flow.role.push(test.unwrap_or(st));
                        }
                        reaches_clear |= branch
                            .live
                            .iter()
                            .chain(&branch.exits)
                            .any(|path| path.session == Session::SignedOut);
                        flow.exits.extend(branch.exits);
                        flow.role.extend(branch.role);
                        next.extend(branch.live);
                    }
                    if reaches_clear && truth.is_none() {
                        for path in &mut next {
                            if path.session == Session::SignedIn && !path.prefer_place {
                                path.place = st;
                                path.prefer_place = true;
                            }
                        }
                    }
                    compact(&mut next);
                    flow.live = next;
                }
                _ => {}
            }
            compact(&mut flow.exits);
        }
        flow
    }
}

fn compact(paths: &mut Vec<Path<'_>>) {
    paths.sort_by_key(|path| (path.session, !path.prefer_place));
    paths.dedup_by_key(|path| path.session);
}

fn strings<'a>(decl: &'a [(String, Value)], name: &str) -> BTreeSet<&'a str> {
    match json::get(decl, name) {
        Some(Value::Arr(items)) => items.iter().filter_map(Value::as_str).collect(),
        _ => BTreeSet::new(),
    }
}

fn revocation_lifetime(form: &Value) -> Option<&str> {
    let Some(Value::Arr(items)) = form.get("issued_tokens") else {
        return None;
    };
    let active = items
        .iter()
        .find(|c| c.get("revocation").and_then(Value::as_str) == Some("none"))?;
    let lifetime = active.get("lifetime").and_then(Value::as_str).filter(|lifetime| {
        let Some((amount, unit)) = lifetime.split_once(' ') else {
            return false;
        };
        (1..=8).contains(&amount.len())
            && amount.bytes().all(|c| c.is_ascii_digit())
            && matches!(
                unit,
                "second" | "seconds" | "minute" | "minutes" | "hour" | "hours" | "day" | "days" | "week" | "weeks"
            )
    });
    Some(lifetime.unwrap_or("lifetime not stated"))
}

fn answer<'a>(state: State, points: Vec<Point<'a>>, detail: impl Into<String>) -> Answer<'a> {
    let entry_found = match state {
        State::Holds | State::Uncleared | State::RoleGuarded => "yes",
        State::Missing | State::NoCase => "no",
        _ => "unread",
    };
    Answer {
        state,
        points,
        detail: detail.into(),
        entry_found,
        assumption: None,
    }
}

fn listing_gap<'a>(r: &Reader<'a>) -> Answer<'a> {
    let gaps = r.x.of("syn.gap").iter().filter(|(_, g)| {
        r.x.s(g, "withholds_kind") == Some("flask.route")
            && (r.x.s(g, "withholds_field") == Some("listed")
                || (r.x.s(g, "withholds_field").is_none() && matches!(r.x.s(g, "extent"), Some("input" | "module"))))
    });
    let words = gaps
        .clone()
        .filter_map(|(_, g)| r.x.s(g, "construct"))
        .collect::<BTreeSet<_>>();
    let detail = if words.is_empty() {
        "flask.listing_not_closed".to_owned()
    } else {
        words.into_iter().collect::<Vec<_>>().join(", ")
    };
    answer(
        State::ListingUnread,
        gaps.filter_map(|(_, g)| r.point(g)).collect(),
        detail,
    )
}

// A general-floor subject premise must cover every unresolved part of the decision.
// Facts that contradict the claim take priority over recoverable missing context.
fn combine<'a>(mut current: Answer<'a>, other: Answer<'a>) -> Answer<'a> {
    if current.state == other.state {
        current.points.extend(other.points);
        return current;
    }
    let needs_premise = |state| {
        matches!(
            state,
            State::ListingUnread | State::BackendUnread | State::WriterUnread | State::HookUnread | State::FormUnread
        )
    };
    if needs_premise(current.state) && needs_premise(other.state) {
        current.points.extend(other.points);
        return answer(
            State::Withheld,
            current.points,
            format!("{}; {}", current.detail, other.detail),
        );
    }
    if other.state > current.state { other } else { current }
}

fn inspect<'a>(r: &Reader<'a>, p: &super::PyInput, decl: &'a [(String, Value)]) -> Answer<'a> {
    let routes: Vec<&Made> = r.x.of("flask.route").iter().map(|(_, f)| *f).collect();
    let repository: Vec<&Made> = routes
        .iter()
        .copied()
        .filter(|route| r.x.s(route, "view_form") == Some("repository") && matches!(r.x.s(route, "implicit"), Some("no" | "head")))
        .collect();
    let registrations = r.registrations();
    // An issued credential can contribute evidence only through a view the actual
    // startup reached. Method/rule spelling in an uncalled factory is insufficient.
    let selected: BTreeSet<_> = r.registered.values().map(|(id, i)| (id.as_str(), *i)).collect();
    let registrations: Vec<_> = registrations.into_iter().filter(|reg| {
        r.x.i(reg.decorator, "index").is_some_and(|i| selected.contains(&(reg.definition.0, i)))
    }).collect();
    let stock = r.stock_install(&registrations);
    let accounted_listing = r.accounts_for_listing_gaps(stock.as_ref(), &registrations, &routes);
    let declared_out = strings(decl, "signout_views");
    let views = r.views(&repository, &registrations);
    let entry_hint = if views
        .as_ref()
        .is_ok_and(|views| views.iter().any(|view| declared_out.contains(view.qualified)))
    {
        "yes"
    } else {
        "unread"
    };
    let issued = r.x.of("syn.call").iter().find_map(|(_, c)| {
        let st = r.x.s(c, "statement")?;
        if r.reached(st) == Some(false)
            || !registrations
                .iter()
                .any(|reg| r.x.s(reg.definition.1, "opens") == r.x.s(c, "scope"))
        {
            return None;
        }
        let name = r.outside_name(r.callee(c)?)?;
        matches!(
            name.as_str(),
            "flask_jwt_extended.create_access_token"
                | "flask_jwt_extended.utils.create_access_token"
                | "flask_jwt_extended.create_refresh_token"
                | "flask_jwt_extended.utils.create_refresh_token"
                | "jwt.encode"
                | "jwt.api_jwt.encode"
                | "jose.jwt.encode"
        )
        .then(|| r.point(c))
        .flatten()
    });
    let form = json::parse_unique(&p.declaration_made).ok();
    if let Some(lifetime) = form.as_ref().and_then(revocation_lifetime) {
        return answer(
            State::RevocationUnread,
            issued.into_iter().collect(),
            format!("credential without revocation, lifetime {lifetime}"),
        )
        .entry(entry_hint);
    }
    if let Some(place) = issued {
        return answer(
            State::RevocationUnread,
            vec![place],
            "bearer token lifetime or revocation not read",
        )
        .entry(entry_hint);
    }

    let mut limits = answer(
        State::Holds,
        Vec::new(),
        "session identity is cleared on every returned path",
    );
    let incomplete = matches!(json::get(decl, "registrations_complete"), Some(Value::Bool(false)));
    if incomplete {
        limits = answer(State::ListingUnread, Vec::new(), "route listing declared incomplete");
    }
    let custom = r.x.of("flask.sink").iter().filter(|(_, s)| {
        matches!(r.x.s(s, "exception"), Some("e1_session" | "e4_library_session"))
            || (r.x.s(s, "receiver") == Some("application")
                && r.x.s(s, "name") == Some("session_interface")
                && r.x.s(s, "form") == Some("store"))
    });
    if routes
        .iter()
        .any(|route| r.x.b(route, "session_interface_stored") == Some(true))
        || custom.clone().next().is_some()
    {
        let places = custom
            .filter_map(|(_, s)| Some((r.x.s(s, "path")?, r.x.i(s, "line")?, 0)))
            .collect();
        limits = combine(limits, answer(State::BackendUnread, places, "custom session interface"));
    }
    let closed =
        r.x.of("flask.machinery")
            .iter()
            .any(|(_, m)| r.x.s(m, "census") == Some("read") && r.x.s(m, "listing") == Some("closed"))
            && (routes.iter().all(|route| r.x.s(route, "listed") == Some("closed")) || accounted_listing);
    if !closed {
        limits = combine(limits, listing_gap(r));
    }
    let Ok(views) = views else {
        return combine(
            limits,
            answer(
                State::ListingUnread,
                Vec::new(),
                "listed route's view registration not read",
            ),
        )
        .entry(entry_hint);
    };
    let declared_in = strings(decl, "identity_writers");
    let elevated = strings(decl, "session_elevation_keys")
        .into_iter()
        .chain(strings(decl, "second_factor_keys"))
        .collect::<BTreeSet<_>>();
    let guards = made_guard_tests(p).unwrap_or_default();
    let mut identity = Identity {
        declared: json::get(decl, "session_identity_key").and_then(Value::as_str),
        login_api: false,
        manager: stock.is_some(),
        remember: false,
        keys: strings(decl, "session_state_keys")
            .into_iter()
            .chain(elevated.iter().copied())
            .collect(),
        watching: None,
    };
    let mut bodies = Vec::new();
    let mut body_not_read = Vec::new();
    let mut possible_unread_entry = false;
    for view in &views {
        let Some(body) = r.body(view.definition) else {
            body_not_read.extend(r.point(view.definition.1));
            possible_unread_entry = true;
            continue;
        };
        r.noninitial(&body, &mut identity);
        bodies.push((view, body));
    }
    let all_bodies_read = body_not_read.is_empty();
    if !all_bodies_read {
        limits = combine(
            limits,
            answer(State::FormUnread, body_not_read, "registered view body not read"),
        );
    }
    identity.keys.extend(identity.declared);
    if identity.login_api || identity.keys.is_empty() {
        identity.keys.insert(LOGIN_KEY);
    }
    let mut sign_in_places = Vec::new();
    let mut candidates = Vec::new();
    let mut unread_views = Vec::new();
    let mut seen_out = BTreeSet::new();

    for (view, body) in &bodies {
        let (sign_in, clears, unread) = r.transition_shape(body, &identity);

        if sign_in
            || declared_in.contains(view.qualified)
            || view
                .routes
                .iter()
                .any(|rt| r.x.b(rt, "decorator_guard") == Some(true) || r.x.b(rt, "inbody_guard") == Some(true))
        {
            sign_in_places.extend(r.point(view.definition.1));
        }
        let named =
            r.x.s(view.definition.1, "name")
                .is_some_and(|name| matches!(name, "logout" | "signout" | "sign_out" | "log_out"));
        let explicit = declared_out.contains(view.qualified);
        if explicit || (clears && (!sign_in || named)) || (named && unread.is_some()) {
            seen_out.insert(view.qualified);
            candidates.push((view, body));
        } else if let Some((state, at)) = unread {
            possible_unread_entry |= !sign_in && !declared_in.contains(view.qualified);
            unread_views.extend(r.point(at));
            limits = combine(
                limits,
                answer(
                    state,
                    r.point(at).into_iter().collect(),
                    "other route session effect not read",
                ),
            );
        }
    }
    let entry_found = if !candidates.is_empty() {
        "yes"
    } else if unread_views.is_empty() {
        "no"
    } else {
        "unread"
    };
    if sign_in_places.is_empty() && identity.declared.is_none() && unread_views.is_empty() {
        if limits.state != State::Holds {
            return limits.entry(entry_found);
        }
        return answer(
            State::NoCase,
            Vec::new(),
            "no sign-in or signed-in state in the closed listing",
        )
        .entry(entry_found);
    }
    if candidates.is_empty() || !declared_out.is_subset(&seen_out) {
        if incomplete || !closed {
            return limits.entry(if candidates.is_empty() { "unread" } else { entry_found });
        }
        if possible_unread_entry {
            return answer(
                State::Withheld,
                limits.points,
                "no identified sign-out entry; a registered handler could not be read",
            )
            .entry("unread");
        }
        return answer(State::Missing, sign_in_places, "no listed sign-out transition")
            .entry(if candidates.is_empty() { "no" } else { "yes" });
    }
    let mut cleared = BTreeSet::new();
    let mut every_exit_clears = all_bodies_read;
    let mut wrapper_gap = false;
    for (view, body) in candidates {
        identity.watching = None;
        let mut notes: Vec<(State, &Made, &str)> = Vec::new();
        if let Some((state, decorator)) = r.blocking_decorator(view, &guards, &identity, &elevated) {
            wrapper_gap |= state == State::FormUnread;
            let reason = if state == State::RoleGuarded {
                "a subset guard can block sign-out"
            } else {
                "sign-out decorator not read"
            };
            notes.push((state, decorator, reason));
        }
        if !accounted_listing
            && view.routes.iter().any(|route| {
                !matches!(r.x.s(route, "pre_view"), Some("none" | "hooks_clear"))
                    || r.x.s(route, "signals") != Some("none")
            })
        {
            notes.push((
                State::HookUnread,
                view.definition.1,
                "request hook or signal effect not read",
            ));
        }
        for (_, sink) in r.x.of("flask.sink") {
            if !matches!(r.x.s(sink, "name"), Some("after_request" | "after_app_request"))
                || !matches!(r.x.s(sink, "receiver"), Some("application" | "blueprint"))
            {
                continue;
            }
            if let Some(blueprint) = r.x.s(sink, "blueprint").filter(|bp| !bp.is_empty())
                && !registrations
                    .iter()
                    .any(|reg| reg.definition.0 == view.definition.0 && reg.blueprint == blueprint)
            {
                continue;
            }
            let hook = r.x.of("syn.decorator").iter().find_map(|(_, d)| {
                if r.x.s(d, "path") != r.x.s(sink, "path")
                    || r.x.i(d, "line") != r.x.i(sink, "line")
                    || r.x.s(d, "last") != r.x.s(sink, "name")
                {
                    return None;
                }
                let id = r.x.s(d, "definition")?;
                r.body((id, r.x.by_id(id)?))
            });
            if r.x.s(sink, "exception") == Some("e2a_credential_key")
                || hook.as_ref().is_some_and(|hook| r.transition_shape(hook, &identity).0)
            {
                notes.push((
                    State::Withheld,
                    *sink,
                    "response hook writes signed-in state after the view",
                ));
            } else if hook
                .as_ref()
                .is_none_or(|hook| r.transition_shape(hook, &identity).2.is_some())
            {
                notes.push((
                    State::HookUnread,
                    *sink,
                    "response hook effect before session save not read",
                ));
            }
        }
        let first = Path {
            session: Session::SignedIn,
            place: body.definition,
            prefer_place: false,
        };
        let methods: BTreeSet<_> = view.routes.iter()
            .filter_map(|route| r.x.s(route, "at")?.split_once(' ').map(|(method, _)| method))
            .collect();
        every_exit_clears &= !methods.is_empty();
        for method in methods {
            for key in identity.keys.clone() {
                identity.watching = Some(key);
                let result = r.follow(body, (None, "body"), vec![first], &identity, &elevated, method, 64);
                notes.extend(
                    result
                        .role
                        .into_iter()
                        .map(|at| (State::RoleGuarded, at, "a subset guard can block sign-out")),
                );
                every_exit_clears &= !(result.exits.is_empty() && result.live.is_empty());
                for path in result.exits.into_iter().chain(result.live) {
                    every_exit_clears &= path.session == Session::SignedOut;
                    if path.session == Session::SignedOut && let Some(place) = r.point(path.place) {
                        cleared.insert(place);
                    }
                    let note = match path.session {
                        Session::SignedIn => (State::Uncleared, path.place, "a path leaves the session signed in"),
                        Session::Withheld => (
                            State::Withheld,
                            path.place,
                            "session operation or required release not established",
                        ),
                        Session::Unread => (State::FormUnread, path.place, "sign-out helper or transition not read"),
                        Session::SignedOut => (
                            State::Holds,
                            path.place,
                            "session identity is cleared on every returned path",
                        ),
                    };
                    notes.push(note);
                }
            }
        }
        if notes.is_empty() {
            notes.push((State::FormUnread, view.definition.1, "sign-out return not read"));
        }
        for (state, at, reason) in notes {
            limits = combine(limits, answer(state, r.point(at).into_iter().collect(), reason));
        }
    }
    if every_exit_clears && !cleared.is_empty() {
        limits.assumption = match limits.state {
            State::ListingUnread => Some("signout_listing"),
            State::FormUnread if wrapper_gap => Some("signout_handler"),
            State::BackendUnread => Some("signout_backend"),
            State::HookUnread => Some("signout_hook"),
            State::WriterUnread => Some("signout_writer"),
            _ => None,
        };
        if limits.assumption.is_some() {
            limits.points.extend(cleared);
        }
    }
    limits.entry("yes")
}

pub(super) fn make(given: &Handed) -> Returned {
    super::with_factory_condition(given, read(given), "flask.signout_assumption")
}

fn read(given: &Handed) -> Returned {
    let p = input(given.input)?;
    if !given.kinds.files.iter().flat_map(|f| &f.kinds).any(|k| k.id == KIND) {
        return Ok(Vec::new());
    }
    let decl = declaration(p)?;
    let facts = Facts::from_handed(given)?;
    for (kind, operands) in READS {
        facts.knows(kind, operands)?;
    }
    let reader = Reader::new(&facts, super::route::registered_views(given)?);
    let result = inspect(&reader, p, &decl);
    let places = result.points.into_iter().collect::<BTreeSet<_>>();
    let rendered = Value::Arr(places.iter().map(|(path, line, col)|
        Value::Str(format!("{path}:{line}:{col}"))).collect());
    let places_json = String::from_utf8(json::ordered(&rendered)).map_err(|_| Stop)?;
    let assumption = result.assumption.filter(|_| given.kinds.files.iter().flat_map(|f| &f.kinds)
        .any(|k| k.id == ASSUMPTION));
    let state = if assumption.is_some() { State::Holds } else { result.state };
    let mut drafts = vec![Draft {
        kind: KIND,
        values: vec![
            ("state", Value::Str(state.word().to_owned())),
            ("places", Value::Str(places_json)),
            ("detail", Value::Str(result.detail)),
            ("entry_found", Value::Str(result.entry_found.to_owned())),
        ],
    }];
    if let Some(shape) = assumption {
        let on = crate::trunk::step::fact_id(given.kinds, KIND, &[])?;
        let lines: BTreeSet<_> = places.into_iter().map(|(path, line, _)| (path, line)).collect();
        for (path, line) in lines {
            drafts.push(Draft {
                kind: ASSUMPTION,
                values: vec![
                    ("shape", Value::Str(shape.to_owned())),
                    ("path", Value::Str(path.to_owned())),
                    ("line", Value::Int(line.to_string())),
                    ("on_kind", Value::Str(KIND.to_owned())),
                    ("on", Value::Str(on.clone())),
                ],
            });
        }
    }
    finish(given.kinds, drafts)
}
