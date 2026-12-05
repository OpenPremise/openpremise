//! Read the declared application's signing-key writes and the objects those writes load.
//! A finding retains only the source coordinates, never the expression's text.

use std::collections::{BTreeMap, BTreeSet};

use crate::json::{self, Value};
use crate::trunk::step::{Entries, Handed, Made, PyInput, Returned, fact_id};

use super::{Draft, Facts, declaration, finish, input};

const KIND: &str = "flask.signing_key";
const ASSUMPTION: &str = "flask.signing_key_assumption";
const KEY: &str = "SECRET_KEY";
const FALLBACKS: &str = "SECRET_KEY_FALLBACKS";
const READS: &[(&str, &[&str])] = &[
    ("pysyn.module_name", &["path", "module"]),
    ("syn.node", &["path", "node", "line", "col"]),
    ("syn.scope", &["path", "scope_kind"]),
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
            "body_field",
            "statement_class",
        ],
    ),
    (
        "syn.definition",
        &[
            "path",
            "node",
            "line",
            "col",
            "name",
            "definition_kind",
            "opens",
            "is_async",
            "is_generator",
            "bound_in",
        ],
    ),
    (
        "syn.binding",
        &["path", "node", "name", "statement", "scope", "construct", "decorated"],
    ),
    (
        "syn.binding_site",
        &["reference", "site", "target", "qualified", "link"],
    ),
    ("pysyn.import_link", &["site", "next"]),
    ("syn.decorator", &["definition"]),
    ("syn.import", &["scope"]),
    ("syn.import_target", &["site_path", "path", "import", "outside_input"]),
    (
        "syn.reference",
        &[
            "path", "node", "line", "col", "scope", "form", "context", "key_str", "dotted", "root", "last",
        ],
    ),
    (
        "syn.call",
        &[
            "path",
            "node",
            "line",
            "col",
            "scope",
            "dotted",
            "statement",
            "has_star",
            "has_double_star",
        ],
    ),
    (
        "syn.call_argument",
        &["path", "node", "line", "col", "call", "keyword", "position", "value"],
    ),
    (
        "syn.enclosure",
        &["inner", "ancestor", "ancestor_class", "role", "distance", "field_index"],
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
            "value_int",
            "text",
            "all_items_literal",
            "has_spread",
            "parent",
            "index",
            "items",
            "key_str",
        ],
    ),
    ("syn.class_base", &["path", "node", "class", "index", "is_keyword"]),
    (
        "syn.parameter",
        &["definition", "name", "index", "parameter_kind", "default"],
    ),
    (
        "pysyn.boolean_operand",
        &["path", "operation", "index", "operand", "operator"],
    ),
    (
        "syn.gap",
        &[
            "path",
            "node",
            "line",
            "col",
            "withholds_path",
            "withholds_scope",
            "withholds_kind",
            "extent",
        ],
    ),
];

type Fact<'a> = (&'a str, &'a Made);
type Place<'a> = (&'a str, i64, i64);

#[derive(Clone, Copy, PartialEq, Eq, PartialOrd, Ord)]
enum State {
    Missing,
    OptionalEnvironment,
    Environment,
    Unread,
    Choice,
    InactiveLiteral,
    Literal,
}

impl State {
    fn is_literal(self) -> bool {
        matches!(self, Self::Literal | Self::InactiveLiteral)
    }

    fn word(self) -> &'static str {
        match self {
            Self::Missing => "ident8_missing",
            Self::Environment => "ident8_environment",
            Self::Unread | Self::OptionalEnvironment => "ident8_unread",
            Self::Choice => "ident8_choice",
            Self::InactiveLiteral | Self::Literal => "ident8_literal",
        }
    }
}

#[derive(Clone, Copy)]
struct Slot<'a> {
    state: State,
    place: &'a Made,
}

struct Write<'a> {
    at: &'a Made,
    ordered: bool,
    replaces: bool,
    slots: Vec<Slot<'a>>,
}

#[derive(Clone, Copy, PartialEq, Eq)]
enum Execution {
    AtStartup,
    Conditional,
    Unread,
    Excluded,
}

impl Execution {
    fn limit(self, state: State) -> State {
        match (self, state) {
            (Self::Conditional | Self::Unread, State::Environment) => State::OptionalEnvironment,
            (Self::Unread, State::InactiveLiteral | State::Literal) => State::Choice,
            _ => state,
        }
    }
}

#[derive(Clone, Copy)]
struct App<'a> {
    constructor: &'a Made,
    factory_return: Option<&'a Made>,
    binding: Fact<'a>,
    qualified: Option<(&'a str, &'a str)>,
}

#[derive(Clone, Copy)]
enum Object<'a> {
    Class(Fact<'a>),
    Module(&'a str, &'a str),
}

struct Reader<'a> {
    x: &'a Facts<'a>,
    modules: BTreeMap<&'a str, Option<(&'a str, &'a str)>>,
    nodes: BTreeMap<(&'a str, i64, &'a str), Fact<'a>>,
    children: BTreeMap<(&'a str, &'a str), Vec<&'a Made>>,
    parents: BTreeMap<&'a str, &'a Made>,
    sites: BTreeMap<&'a str, &'a Made>,
    bindings: BTreeMap<(&'a str, &'a str), Vec<Fact<'a>>>,
    args: BTreeMap<&'a str, Vec<&'a Made>>,
}

impl<'a> Reader<'a> {
    fn new(x: &'a Facts<'a>) -> Self {
        let mut scopes = BTreeMap::new();
        for (id, scope) in x.of("syn.scope") {
            if x.s(scope, "scope_kind") == Some("module")
                && let Some(path) = x.s(scope, "path")
            {
                scopes.entry(path).or_insert(id.as_str());
            }
        }
        // Resolving an imported alias can ask for the same module at many references.
        // Keep duplicate module names unresolved even when only one path has a scope.
        let mut modules = BTreeMap::new();
        for (_, module) in x.of("pysyn.module_name") {
            if let Some((name, path)) = x.s(module, "module").zip(x.s(module, "path")) {
                let target = scopes.get(path).map(|scope| (path, *scope));
                modules.entry(name).and_modify(|entry| *entry = None).or_insert(target);
            }
        }
        let mut nodes = BTreeMap::new();
        for kind in [
            "syn.node",
            "syn.statement",
            "syn.definition",
            "syn.reference",
            "syn.call",
            "syn.literal",
        ] {
            for (id, fact) in x.of(kind) {
                if let Some((path, node)) = x.s(fact, "path").zip(x.i(fact, "node")) {
                    nodes.insert((path, node, kind), (id.as_str(), *fact));
                }
            }
        }
        let mut children: BTreeMap<_, Vec<_>> = BTreeMap::new();
        let mut parents = BTreeMap::new();
        for (_, e) in x.of("syn.enclosure") {
            if x.i(e, "distance") == Some(1)
                && let Some(key) = x.s(e, "ancestor").zip(x.s(e, "role"))
            {
                children.entry(key).or_default().push(*e);
                if let Some(inner) = x.s(e, "inner") {
                    parents.insert(inner, *e);
                }
            }
        }
        let sites = x
            .of("syn.binding_site")
            .iter()
            .filter_map(|(_, s)| Some((x.s(s, "reference")?, *s)))
            .collect();
        let mut bindings: BTreeMap<_, Vec<_>> = BTreeMap::new();
        for (id, b) in x.of("syn.binding") {
            if let Some(key) = x.s(b, "scope").zip(x.s(b, "name")) {
                bindings.entry(key).or_default().push((id.as_str(), *b));
            }
        }
        let mut args: BTreeMap<_, Vec<_>> = BTreeMap::new();
        for (_, arg) in x.of("syn.call_argument") {
            if let Some(call) = x.s(arg, "call") {
                args.entry(call).or_default().push(*arg);
            }
        }
        Self {
            x,
            modules,
            nodes,
            children,
            parents,
            sites,
            bindings,
            args,
        }
    }

    fn place(&self, fact: &'a Made) -> Option<Place<'a>> {
        Some((self.x.s(fact, "path")?, self.x.i(fact, "line")?, self.x.i(fact, "col")?))
    }

    fn fact(&self, fact: &'a Made, kind: &str) -> Option<Fact<'a>> {
        self.nodes
            .get(&(self.x.s(fact, "path")?, self.x.i(fact, "node")?, kind))
            .copied()
    }

    fn children(&self, parent: &'a Made, role: &'static str) -> &[&'a Made] {
        self.fact(parent, "syn.node")
            .and_then(|(id, _)| self.children.get(&(id, role)))
            .map_or(&[], Vec::as_slice)
    }

    fn child(&self, parent: &'a Made, role: &'static str, index: Option<i64>) -> Option<&'a Made> {
        self.children(parent, role)
            .iter()
            .find(|e| self.x.i(e, "field_index") == index)
            .and_then(|e| self.x.by_id(self.x.s(e, "inner")?))
    }

    fn binding(&self, scope: &str, name: &str) -> Option<Fact<'a>> {
        let [one] = self.bindings.get(&(scope, name))?.as_slice() else {
            return None;
        };
        Some(*one)
    }

    fn binding_value(&self, binding: &'a Made) -> Option<&'a Made> {
        let st = self.x.by_id(self.x.s(binding, "statement")?)?;
        if !matches!(self.x.s(st, "statement_class"), Some("Assign" | "AnnAssign")) {
            return None;
        }
        self.child(st, "value", None)
    }

    fn module(&self, module: &str) -> Option<(&'a str, &'a str)> {
        self.modules.get(module).copied().flatten()
    }

    fn ref_name(&self, reference: Fact<'a>) -> Option<String> {
        let (id, r) = reference;
        let site = self.sites.get(id)?;
        let qualified = self.x.s(site, "qualified")?;
        let root = self.x.s(r, "root")?;
        let dotted = self.x.s(r, "dotted")?;
        if self
            .x
            .s(site, "site")
            .and_then(|id| self.x.by_id(id))
            .is_some_and(|b| self.x.s(b, "construct") == Some("import_dotted_head"))
        {
            return Some(dotted.to_owned());
        }
        Some(format!("{qualified}{}", dotted.strip_prefix(root)?))
    }

    fn reference_binding(&self, id: &str) -> Option<&'a Made> {
        let site = self.sites.get(id)?;
        self.x.by_id(self.x.s(site, "site")?)
    }

    fn callee(&self, call: &'a Made) -> Option<Fact<'a>> {
        self.fact(self.child(call, "func", None)?, "syn.reference")
    }

    fn outside(&self, reference: Fact<'a>, qualified: &str) -> bool {
        self.sites
            .get(reference.0)
            .is_some_and(|s| self.x.s(s, "target") == Some("outside_input"))
            && self.ref_name(reference).as_deref() == Some(qualified)
    }

    fn arguments(&self, call: &str) -> &[&'a Made] {
        self.args.get(call).map_or(&[], Vec::as_slice)
    }

    fn arg_value(&self, arg: &'a Made) -> Option<&'a Made> {
        self.x.s(arg, "value").and_then(|id| self.x.by_id(id))
    }

    fn literal(&self, expression: &'a Made) -> bool {
        self.fact(expression, "syn.literal")
            .is_some_and(|(_, l)| match self.x.s(l, "literal_type") {
                Some("dict" | "list" | "tuple" | "set") => {
                    self.x.b(l, "all_items_literal") == Some(true) && self.x.b(l, "has_spread") == Some(false)
                }
                Some("none") | None => false,
                Some(_) => true,
            })
    }

    fn text(&self, expression: &'a Made) -> Option<&'a str> {
        let (_, l) = self.fact(expression, "syn.literal")?;
        (self.x.s(l, "literal_type") == Some("str"))
            .then(|| self.x.s(l, "value_str"))
            .flatten()
    }

    fn prior_binding(&self, id: &str, reference: &'a Made) -> Option<&'a Made> {
        let b = self.reference_binding(id)?;
        let (unique, _) = self.binding(self.x.s(b, "scope")?, self.x.s(b, "name")?)?;
        if self.sites.get(id).and_then(|site| self.x.s(site, "site")) != Some(unique) {
            return None;
        }
        let st = self.x.by_id(self.x.s(b, "statement")?)?;
        if self.x.s(st, "owner_statement").is_some() {
            return None;
        }
        if self.x.s(b, "scope") == self.x.s(reference, "scope") && self.place(st)? >= self.place(reference)? {
            return None;
        }
        Some(b)
    }

    fn environment_alias(&self, reference: Fact<'a>, tail: &str, depth: u8) -> bool {
        let (id, r) = reference;
        if depth == 0
            || self
                .x
                .s(r, "root")
                .zip(self.x.s(r, "dotted"))
                .is_none_or(|(root, dotted)| dotted.strip_prefix(root) != Some(tail))
        {
            return false;
        }
        self.prior_binding(id, r)
            .and_then(|b| self.binding_value(b))
            .and_then(|expr| self.fact(expr, "syn.reference"))
            .is_some_and(|inner| self.outside(inner, "os.environ") || self.environment_alias(inner, "", depth - 1))
    }

    fn environment_get(&self, call_id: &str, call: &'a Made, depth: u8, primary: bool) -> Option<Slot<'a>> {
        let callee = self.callee(call)?;
        let getenv = self.outside(callee, "os.getenv");
        let environ = self.outside(callee, "os.environ.get") || self.environment_alias(callee, ".get", 12);
        if (!getenv && !environ)
            || self.x.b(call, "has_star") != Some(false)
            || self.x.b(call, "has_double_star") != Some(false)
        {
            return None;
        }
        let mut key = false;
        let mut default = None;
        for arg in self.arguments(call_id) {
            match (self.x.i(arg, "position"), self.x.s(arg, "keyword")) {
                (Some(0), None) | (None, Some("key")) if !key => key = true,
                (Some(1), None) | (None, Some("default")) if default.is_none() => default = Some(*arg),
                _ => return None,
            }
        }
        if !key {
            return None;
        }
        Some(match default {
            None => Slot {
                state: State::Environment,
                place: call,
            },
            Some(arg) => match self.arg_value(arg) {
                Some(v)
                    if self
                        .fact(v, "syn.literal")
                        .is_some_and(|(_, l)| self.x.s(l, "literal_type") == Some("none")) =>
                {
                    Slot {
                        state: State::Environment,
                        place: call,
                    }
                }
                Some(v) => {
                    let slot = self.classify(v, depth, primary);
                    if slot.state == State::Missing {
                        Slot {
                            state: State::Environment,
                            place: call,
                        }
                    } else if slot.state == State::InactiveLiteral {
                        // The default is literal, but the environment can enable the serializer.
                        Slot {
                            state: State::Literal,
                            place: slot.place,
                        }
                    } else {
                        slot
                    }
                }
                None => Slot {
                    state: State::Unread,
                    place: arg,
                },
            },
        })
    }

    fn classify(&self, value: &'a Made, depth: u8, primary: bool) -> Slot<'a> {
        let unread = Slot {
            state: State::Unread,
            place: value,
        };
        if depth == 0 {
            return unread;
        }
        if primary
            && self
                .fact(value, "syn.literal")
                .is_some_and(|(_, l)| self.x.s(l, "literal_type") == Some("none"))
        {
            return Slot {
                state: State::Missing,
                place: value,
            };
        }
        if self.literal(value) {
            return Slot {
                state: if primary && self.inactive_primary(value) {
                    State::InactiveLiteral
                } else {
                    State::Literal
                },
                place: value,
            };
        }
        if let Some((id, call)) = self.fact(value, "syn.call")
            && let Some(slot) = self.environment_get(id, call, depth - 1, primary)
        {
            return slot;
        }
        if let Some((id, r)) = self.fact(value, "syn.reference") {
            match self.x.s(r, "form") {
                Some("subscript_on_chain") => {
                    if self.outside((id, r), "os.environ") || self.environment_alias((id, r), "", 12) {
                        return Slot {
                            state: State::Environment,
                            place: value,
                        };
                    }
                }
                Some("name") => {
                    if let Some(v) = self.prior_binding(id, r).and_then(|b| self.binding_value(b)) {
                        return self.classify(v, depth - 1, primary);
                    }
                }
                _ => {}
            }
        }
        let path = self.x.s(value, "path");
        let node = self.x.i(value, "node");
        let mut alternatives = self
            .x
            .of("pysyn.boolean_operand")
            .iter()
            .filter(|(_, op)| {
                self.x.s(op, "path") == path
                    && self.x.i(op, "operation") == node
                    && self.x.s(op, "operator") == Some("or")
            })
            .filter_map(|(_, op)| self.x.by_id(self.x.s(op, "operand")?))
            .map(|operand| self.classify(operand, depth - 1, primary))
            .collect::<Vec<_>>();
        // The arms of a conditional expression can also be its value. Its test cannot.
        for role in ["body", "orelse"] {
            if let Some(v) = self
                .children(value, role)
                .iter()
                .find(|e| self.x.s(e, "ancestor_class") == Some("IfExp"))
                .and_then(|e| self.x.by_id(self.x.s(e, "inner")?))
            {
                alternatives.push(self.classify(v, depth - 1, primary));
            }
        }
        let may_activate = alternatives
            .iter()
            .any(|slot| !matches!(slot.state, State::InactiveLiteral | State::Missing));
        let mut result = alternatives.into_iter().max_by_key(|slot| slot.state).unwrap_or(unread);
        if may_activate && result.state == State::InactiveLiteral {
            result.state = State::Literal;
        }
        result
    }

    fn inactive_primary(&self, value: &'a Made) -> bool {
        self.fact(value, "syn.literal")
            .is_some_and(|(_, l)| match self.x.s(l, "literal_type") {
                Some("none") => true,
                Some("bool") => self.x.b(l, "value_bool") == Some(false),
                Some("str") => self.x.s(l, "value_str") == Some(""),
                Some("bytes") => self.x.s(l, "text") == Some(""),
                Some("int") => self.x.i(l, "value_int") == Some(0),
                Some("float") => self.x.s(l, "text").and_then(|s| s.parse::<f64>().ok()) == Some(0.0),
                Some("dict" | "list" | "tuple" | "set") => self.x.i(l, "items") == Some(0),
                _ => false,
            })
    }

    fn key_value(&self, key: &str, value: &'a Made, depth: u8) -> Slot<'a> {
        if key == KEY {
            return self.classify(value, depth, true);
        }
        let unread = Slot {
            state: State::Unread,
            place: value,
        };
        let Some((id, display)) = self.fact(value, "syn.literal") else {
            return unread;
        };
        match self.x.s(display, "literal_type") {
            Some("none") => {
                return Slot {
                    state: State::Missing,
                    place: value,
                };
            }
            Some("list" | "tuple") => {}
            _ => return unread,
        }
        let Some(count) = self.x.i(display, "items") else {
            return unread;
        };
        // Literal children carry their index on the literal fact. Expressions carry
        // it on their enclosure. An absent child leaves the verification key unread.
        let mut items = BTreeMap::new();
        for (_, literal) in self.x.of("syn.literal") {
            if self.x.s(literal, "parent") == Some(id)
                && let Some(index) = self.x.i(literal, "index")
            {
                items.insert(index, *literal);
            }
        }
        for enclosure in self.children(display, "elts") {
            if let Some(index) = self.x.i(enclosure, "field_index")
                && let Some(inner) = self.x.s(enclosure, "inner").and_then(|id| self.x.by_id(id))
            {
                items.entry(index).or_insert(inner);
            }
        }
        let mut result = Slot {
            state: State::Missing,
            place: value,
        };
        for index in 0..count {
            let slot = items.get(&index).map_or(unread, |item| {
                let slot = self.classify(item, depth, false);
                if slot.state.is_literal()
                    && !self
                        .fact(slot.place, "syn.literal")
                        .is_some_and(|(_, l)| matches!(self.x.s(l, "literal_type"), Some("str" | "bytes")))
                {
                    Slot {
                        state: State::Unread,
                        place: slot.place,
                    }
                } else {
                    slot
                }
            });
            if slot.state > result.state {
                result = slot;
            }
        }
        result
    }

    fn application(&self, item: &'a Value) -> Option<App<'a>> {
        let module = item.get("module")?.as_str()?;
        let (_, module_scope) = self.module(module)?;
        let (binding, qualified, factory_return) = if let Some(name) = item.get("factory").and_then(Value::as_str) {
            let (_, f) = self.binding(module_scope, name)?;
            let (_, def) = self.fact(f, "syn.definition")?;
            if self.x.s(def, "definition_kind") != Some("function")
                || self.x.b(def, "is_async") != Some(false)
                || self.x.b(def, "is_generator") != Some(false)
                || self.x.b(f, "decorated") != Some(false)
            {
                return None;
            }
            let scope = self.x.s(def, "opens")?;
            let mut returns = self.x.of("syn.statement").iter().filter(|(_, s)| {
                self.x.s(s, "scope") == Some(scope) && self.x.s(s, "statement_class") == Some("Return")
            });
            let (_, ret) = returns.next()?;
            if returns.next().is_some() || self.x.s(ret, "owner_statement").is_some() {
                return None;
            }
            let (_, reference) = self.fact(self.child(ret, "value", None)?, "syn.reference")?;
            if self.x.s(reference, "form") != Some("name") {
                return None;
            }
            (self.binding(scope, self.x.s(reference, "root")?)?, None, Some(*ret))
        } else {
            let name = item.get("name")?.as_str()?;
            (self.binding(module_scope, name)?, Some((module, name)), None)
        };
        let statement = self.x.by_id(self.x.s(binding.1, "statement")?)?;
        if self.x.s(statement, "owner_statement").is_some() {
            return None;
        }
        let (_, constructor) = self.fact(self.binding_value(binding.1)?, "syn.call")?;
        let callee = self.callee(constructor)?;
        if !self.outside(callee, "flask.Flask") && !self.outside(callee, "flask.app.Flask") {
            return None;
        }
        if let Some(ret) = factory_return {
            if self.place(constructor)? >= self.place(ret)? { return None; }
        }
        Some(App {
            constructor,
            factory_return,
            binding,
            qualified,
        })
    }

    fn declared_binding(&self, item: &Value) -> Option<&'a Made> {
        let (_, scope) = self.module(item.get("module")?.as_str()?)?;
        let name = item.get("factory").or_else(|| item.get("name"))?.as_str()?;
        self.binding(scope, name).map(|(_, binding)| binding)
    }

    fn declared_blueprint(&self, item: &Value) -> bool {
        if item.get("factory").is_some() {
            return false;
        }
        self.declared_binding(item)
            .and_then(|binding| self.binding_value(binding))
            .and_then(|value| self.fact(value, "syn.call"))
            .and_then(|(_, call)| self.callee(call))
            .is_some_and(|callee| {
                self.outside(callee, "flask.Blueprint") || self.outside(callee, "flask.blueprints.Blueprint")
            })
    }

    fn imported_by_application(&self, app: App<'a>, path: &str) -> bool {
        let Some(main) = self.x.s(app.constructor, "path") else {
            return false;
        };
        let mut pending = vec![main];
        let mut seen = BTreeSet::new();
        while let Some(source) = pending.pop() {
            if !seen.insert(source) {
                continue;
            }
            for (_, target) in self.x.of("syn.import_target") {
                if self.x.s(target, "site_path") != Some(source) || self.x.b(target, "outside_input") != Some(false) {
                    continue;
                }
                let Some(scope) = self
                    .x
                    .s(target, "import")
                    .and_then(|id| self.x.by_id(id))
                    .and_then(|import| self.x.s(import, "scope"))
                else {
                    continue;
                };
                let in_startup = (source == main && Some(scope) == self.x.s(app.constructor, "scope"))
                    || self.x.by_id(scope).and_then(|s| self.x.s(s, "scope_kind")) == Some("module");
                if !in_startup {
                    continue;
                }
                if let Some(next) = self.x.s(target, "path") {
                    if next == path {
                        return true;
                    }
                    pending.push(next);
                }
            }
        }
        false
    }

    fn app_member(&self, app: App<'a>, reference: Fact<'a>, member: &str) -> bool {
        let (id, r) = reference;
        let path = self.x.s(r, "path").unwrap_or("");
        if test_path(path)
            && self.x.s(app.constructor, "path") != Some(path)
            && !self.imported_by_application(app, path)
        {
            return false;
        }
        if self.x.s(r, "path") == self.x.s(app.constructor, "path")
            && self.x.s(r, "scope") == self.x.s(app.constructor, "scope")
            && self.place(r) <= self.place(app.constructor)
        {
            return false;
        }
        let mut reference = (id, r);
        let mut remaining = member;
        let mut seen = BTreeSet::new();
        while seen.insert(reference.0) {
            let (id, r) = reference;
            let Some(suffix) = self
                .x
                .s(r, "root")
                .zip(self.x.s(r, "dotted"))
                .and_then(|(root, dotted)| dotted.strip_prefix(root))
            else {
                break;
            };
            if self.sites.get(id).and_then(|s| self.x.s(s, "site")) == Some(app.binding.0) {
                return suffix == remaining;
            }
            if app.qualified.is_some_and(|(module, name)| {
                self.ref_name(reference)
                    .is_some_and(|q| q == format!("{module}.{name}{remaining}"))
            }) {
                return true;
            }
            let next = remaining
                .strip_suffix(suffix)
                .and_then(|prefix| {
                    let alias = self.prior_binding(id, r)?;
                    Some((self.alias_source(alias)?, prefix))
                })
                .or_else(|| self.imported_alias(reference, remaining));
            let Some((inner, prefix)) = next else { break };
            remaining = prefix;
            reference = inner;
        }
        false
    }

    fn alias_source(&self, binding: &'a Made) -> Option<Fact<'a>> {
        let value = self.binding_value(binding)?;
        let inner = self.fact(value, "syn.reference")?;
        (matches!(self.x.s(inner.1, "form"), Some("name" | "attribute_chain"))
            && self
                .simple_alias_target(value)
                .is_some_and(|name| Some(name) == self.x.s(binding, "name")))
        .then_some(inner)
    }

    fn imported_alias<'m>(&self, reference: Fact<'a>, member: &'m str) -> Option<(Fact<'a>, &'m str)> {
        let site = self.sites.get(reference.0)?;
        if self.x.s(site, "target") == Some("outside_input") {
            return None;
        }
        let qualified = self.ref_name(reference)?;
        let mut head = qualified.as_str();
        while let Some((module, name)) = head.rsplit_once('.') {
            if let Some(prefix) = member.strip_suffix(&qualified[head.len()..])
                && let Some((_, scope)) = self.module(module)
                && let Some((_, binding)) = self.binding(scope, name)
                && let Some(inner) = self.alias_source(binding)
            {
                return Some((inner, prefix));
            }
            head = module;
        }
        None
    }

    fn parent_edge(&self, node: &'a Made) -> Option<&'a Made> {
        self.parents.get(self.fact(node, "syn.node")?.0).copied()
    }

    // A plain assignment to one unconditionally bound local can be followed at its uses.
    fn simple_alias_target(&self, value: &'a Made) -> Option<&'a str> {
        let edge = self.parent_edge(value)?;
        if self.x.s(edge, "role") != Some("value") {
            return None;
        }
        let statement = self
            .fact(self.x.by_id(self.x.s(edge, "ancestor")?)?, "syn.statement")?
            .1;
        if self.x.s(statement, "owner_statement").is_some() {
            return None;
        }
        let target = match self.x.s(statement, "statement_class")? {
            "Assign" if self.children(statement, "targets").len() == 1 => self.child(statement, "targets", Some(0))?,
            "AnnAssign" => self.child(statement, "target", None)?,
            _ => return None,
        };
        let (_, target) = self.fact(target, "syn.reference")?;
        if self.x.s(target, "form") != Some("name") {
            return None;
        }
        let name = self.x.s(target, "root")?;
        self.binding(self.x.s(statement, "scope")?, name)?;
        Some(name)
    }

    fn named_object(&self, name: &str, depth: u8) -> Option<Object<'a>> {
        if let Some((path, scope)) = self.module(name) {
            return Some(Object::Module(path, scope));
        }
        let (module, item) = name.rsplit_once('.')?;
        let (_, scope) = self.module(module)?;
        self.binding_object(self.binding(scope, item)?.1, depth)
    }

    fn binding_object(&self, binding: &'a Made, depth: u8) -> Option<Object<'a>> {
        if depth == 0 {
            return None;
        }
        let statement = self.x.by_id(self.x.s(binding, "statement")?)?;
        if self.binding_execution(statement) != Execution::AtStartup {
            return None;
        }
        if self.x.s(binding, "construct") == Some("class_def") && self.x.b(binding, "decorated") == Some(false) {
            return self.fact(binding, "syn.definition").map(Object::Class);
        }
        self.binding_value(binding)
            .and_then(|value| self.object(value, depth - 1))
    }

    fn object(&self, expression: &'a Made, depth: u8) -> Option<Object<'a>> {
        if depth == 0 {
            return None;
        }
        if let Some(name) = self.text(expression) {
            return self.named_object(name, depth - 1);
        }
        let (id, reference) = self.fact(expression, "syn.reference")?;
        if self.x.s(reference, "form") == Some("subscript_on_chain") {
            let map = self.prior_binding(id, reference).and_then(|b| self.binding_value(b))?;
            let key = self.subscript_key(reference)?;
            let (values, complete) = self.dict_values(map, key);
            let [value] = values.as_slice() else {
                return None;
            };
            return complete.then(|| self.object(*value, depth - 1)).flatten();
        }
        if let Some(name) = self.ref_name((id, reference))
            && let Some(object) = self.named_object(&name, depth - 1)
        {
            return Some(object);
        }
        if self.x.s(reference, "form") != Some("name") {
            return None;
        }
        if let Some(binding) = self.prior_binding(id, reference)
            && let Some(object) = self.binding_object(binding, depth - 1)
        {
            return Some(object);
        }
        // A parameter default describes what the declared factory loads without an override.
        let binding = self.reference_binding(id)?;
        if self.x.s(binding, "construct") == Some("parameter") {
            let name = self.x.s(binding, "name")?;
            let scope = self.x.s(binding, "scope")?;
            let (def_id, def) = self
                .x
                .of("syn.definition")
                .iter()
                .find(|(_, d)| self.x.s(d, "opens") == Some(scope))?;
            let (_, parameter) = self
                .x
                .of("syn.parameter")
                .iter()
                .find(|(_, p)| self.x.s(p, "definition") == Some(def_id) && self.x.s(p, "name") == Some(name))?;
            if self.has_argument_override(def, parameter) {
                return None;
            }
            let default = self.x.by_id(self.x.s(parameter, "default")?)?;
            return self.object(default, depth - 1);
        }
        if !matches!(
            self.x.s(binding, "construct"),
            Some("import" | "import_from" | "import_dotted_head")
        ) {
            return None;
        }
        let mut link = self.x.s(self.sites.get(id)?, "link")?;
        for _ in 0..depth {
            let fact = self.x.by_id(link)?;
            if let Some(next) = self.x.s(fact, "next") {
                link = next;
                continue;
            }
            return self.binding_object(self.x.by_id(self.x.s(fact, "site")?)?, depth - 1);
        }
        None
    }

    fn qualified_definition(&self, definition: &'a Made) -> Option<String> {
        let outer = self.x.by_id(self.x.s(definition, "bound_in")?)?;
        if self.x.s(outer, "scope_kind") != Some("module") {
            return None;
        }
        let path = self.x.s(definition, "path")?;
        let (_, module) = self
            .x
            .of("pysyn.module_name")
            .iter()
            .find(|(_, m)| self.x.s(m, "path") == Some(path))?;
        Some(format!(
            "{}.{}",
            self.x.s(module, "module")?,
            self.x.s(definition, "name")?
        ))
    }

    fn has_argument_override(&self, definition: &'a Made, parameter: &'a Made) -> bool {
        let binding = self
            .x
            .s(definition, "bound_in")
            .zip(self.x.s(definition, "name"))
            .and_then(|(scope, name)| self.binding(scope, name));
        let Some((binding, _)) = binding else { return true };
        let qualified = self.qualified_definition(definition);
        let name = self.x.s(parameter, "name");
        let permits_positional = matches!(
            self.x.s(parameter, "parameter_kind"),
            Some("positional_only" | "positional_or_keyword")
        );
        self.x.of("syn.call").iter().any(|(id, call)| {
            let is_call = self.callee(call).is_some_and(|reference| {
                (self.x.s(reference.1, "form") == Some("name")
                    && self.sites.get(reference.0).and_then(|site| self.x.s(site, "site")) == Some(binding))
                    || qualified
                        .as_deref()
                        .is_some_and(|name| self.ref_name(reference).as_deref() == Some(name))
            });
            is_call
                && (self.x.b(call, "has_star") != Some(false)
                    || self.x.b(call, "has_double_star") != Some(false)
                    || self.arguments(id).iter().any(|arg| {
                        self.x.s(arg, "keyword").is_some_and(|keyword| Some(keyword) == name)
                            || (permits_positional
                                && self
                                    .x
                                    .i(arg, "position")
                                    .is_some_and(|index| Some(index) == self.x.i(parameter, "index")))
                    }))
        })
    }

    fn subscript_key(&self, reference: &'a Made) -> Option<&'a str> {
        if let Some(key) = self.x.s(reference, "key_str") {
            return Some(key);
        }
        let (id, name) = self.fact(self.child(reference, "slice", None)?, "syn.reference")?;
        if self.x.s(name, "form") != Some("name") {
            return None;
        }
        self.prior_binding(id, name)
            .and_then(|b| self.binding_value(b))
            .and_then(|v| self.text(v))
    }

    fn dict_values(&self, expression: &'a Made, key: &str) -> (Vec<&'a Made>, bool) {
        let Some((id, dict)) = self.fact(expression, "syn.literal") else {
            return (Vec::new(), false);
        };
        if self.x.s(dict, "literal_type") != Some("dict") {
            return (Vec::new(), false);
        }
        let members = self
            .x
            .of("syn.literal")
            .iter()
            .map(|(_, l)| *l)
            .filter(|l| self.x.s(l, "parent") == Some(id))
            .collect::<Vec<_>>();
        let mut keys = members
            .iter()
            .copied()
            .filter(|l| self.x.i(l, "index").is_none())
            .collect::<Vec<_>>();
        keys.sort_by_key(|l| self.place(l));
        let complete = i64::try_from(keys.len()).ok() == self.x.i(dict, "items")
            && keys.iter().all(|k| self.text(k).is_some())
            && self.x.b(dict, "has_spread") == Some(false);
        let mut values = Vec::new();
        if complete {
            if let Some(index) = keys
                .iter()
                .rposition(|k| self.text(k) == Some(key))
                .and_then(|i| i64::try_from(i).ok())
            {
                if let Some(v) = members
                    .iter()
                    .copied()
                    .find(|l| self.x.i(l, "index") == Some(index))
                    .or_else(|| self.child(dict, "values", Some(index)))
                {
                    values.push(v);
                } else {
                    return (values, false);
                }
            }
        } else {
            // Even with a computed key or spread, an explicit literal entry still has a place.
            values.extend(
                members
                    .iter()
                    .copied()
                    .filter(|l| self.x.i(l, "index").is_some() && self.x.s(l, "key_str") == Some(key)),
            );
        }
        (values, complete)
    }

    fn binding_execution(&self, mut statement: &'a Made) -> Execution {
        let mut execution = Execution::AtStartup;
        while let Some(owner) = self.x.s(statement, "owner_statement") {
            let Some(parent) = self.x.by_id(owner) else {
                return Execution::Unread;
            };
            let field = self.x.s(statement, "body_field");
            let condition = self
                .child(parent, "test", None)
                .and_then(|test| self.fact(test, "syn.literal"))
                .and_then(|(_, literal)| self.x.b(literal, "value_bool"));
            match (self.x.s(parent, "statement_class"), field, condition) {
                (Some("If" | "While"), Some("body"), Some(false)) | (Some("If"), Some("orelse"), Some(true)) => {
                    return Execution::Excluded;
                }
                (Some("If"), Some("body"), Some(true)) | (Some("If"), Some("orelse"), Some(false)) => {}
                _ => execution = Execution::Conditional,
            }
            statement = parent;
        }
        execution
    }

    fn key_bindings(&self, scope: &str, key: &str) -> (Vec<Slot<'a>>, bool) {
        let mut bindings: Vec<_> = self
            .bindings
            .get(&(scope, key))
            .into_iter()
            .flatten()
            .filter_map(|(_, b)| Some((self.x.by_id(self.x.s(b, "statement")?)?, *b)))
            .collect();
        bindings.sort_by_key(|(st, _)| self.place(st));
        let mut slots = Vec::new();
        let mut deferred = Vec::new();
        let mut definite = false;
        for (st, binding) in bindings {
            let mut execution = self.binding_execution(st);
            if execution == Execution::Excluded {
                continue;
            }
            // A global store inside a function does not run at its definition site.
            let same_scope = self.x.s(st, "scope") == Some(scope);
            if !same_scope {
                if self
                    .x
                    .s(st, "scope")
                    .is_some_and(|inner| self.unreferenced_function(inner))
                {
                    continue;
                }
                execution = Execution::Unread;
            }
            if self.x.s(binding, "construct") == Some("for_target") && execution == Execution::AtStartup {
                execution = Execution::Conditional;
            }
            if execution == Execution::AtStartup {
                slots.clear();
                definite = true;
            }
            if self.x.s(binding, "construct") == Some("delete") {
                definite = false;
                if execution != Execution::AtStartup {
                    deferred.push(Slot {
                        state: State::Unread,
                        place: st,
                    });
                }
                continue;
            }
            let mut slot = self.binding_value(binding).map_or(
                Slot {
                    state: State::Unread,
                    place: st,
                },
                |value| self.key_value(key, value, 12),
            );
            slot.state = execution.limit(slot.state);
            if same_scope {
                slots.push(slot);
            } else {
                deferred.push(slot);
            }
        }
        slots.extend(deferred);
        (slots, definite)
    }

    fn scope_gapped(&self, path: &str, scope: &str) -> bool {
        self.x
            .of("syn.gap")
            .iter()
            .any(|(_, gap)| self.write_gap(gap, path, scope))
    }

    fn write_gap(&self, gap: &'a Made, path: &str, scope: &str) -> bool {
        matches!(
            self.x.s(gap, "withholds_kind"),
            Some(
                "syn.statement"
                    | "syn.binding"
                    | "syn.binding_site"
                    | "syn.enclosure"
                    | "syn.call"
                    | "syn.reference"
                    | "syn.class_base"
            )
        ) && (self.x.s(gap, "withholds_scope") == Some(scope)
            || matches!(self.x.s(gap, "extent"), Some("input" | "global"))
            || (self.x.s(gap, "withholds_path") == Some(path)
                && matches!(self.x.s(gap, "extent"), Some("file" | "module"))))
    }

    fn object_slots(&self, object: Object<'a>, at: &'a Made, depth: u8, key: &str) -> (Vec<Slot<'a>>, bool) {
        let unread = Slot {
            state: State::Unread,
            place: at,
        };
        if depth == 0 {
            return (vec![unread], false);
        }
        if let Object::Module(path, scope) = object {
            let (mut slots, definite) = self.key_bindings(scope, key);
            if self.scope_gapped(path, scope) {
                slots.push(unread);
                return (slots, false);
            }
            return (slots, definite);
        }
        let Object::Class((id, d)) = object else {
            return (vec![unread], false);
        };
        let Some((path, scope)) = self.x.s(d, "path").zip(self.x.s(d, "opens")) else {
            return (vec![unread], false);
        };
        let (mut slots, definite) = self.key_bindings(scope, key);
        let gapped = self.scope_gapped(path, scope);
        if gapped {
            slots.push(unread);
        }
        if definite {
            return (slots, !gapped);
        }
        let mut bases = self
            .x
            .of("syn.class_base")
            .iter()
            .filter(|(_, b)| self.x.s(b, "class") == Some(id))
            .map(|(_, b)| *b)
            .collect::<Vec<_>>();
        bases.sort_by_key(|base| self.x.i(base, "index"));
        let mut inherited = Vec::new();
        for base in bases {
            if self.x.b(base, "is_keyword") != Some(false) {
                slots.push(unread);
                continue;
            }
            if let Some(Object::Class(parent)) = self.object(base, depth - 1) {
                let read = self.object_slots(Object::Class(parent), at, depth - 1, key);
                if !read.0.is_empty() {
                    inherited.push(read);
                }
            } else if !self.fact(base, "syn.reference").is_some_and(|(rid, r)| {
                self.x.s(r, "dotted") == Some("object")
                    && self
                        .sites
                        .get(rid)
                        .is_some_and(|s| self.x.s(s, "target") == Some("builtin_name"))
            }) {
                inherited.push((vec![unread], false));
            }
        }
        let mut base_writes = false;
        if inherited.len() == 1 {
            let (values, writes) = inherited.pop().unwrap_or_default();
            slots.extend(values);
            base_writes = writes;
        } else if inherited.len() > 1 {
            slots.push(Slot {
                state: State::Choice,
                place: at,
            });
            slots.extend(
                inherited
                    .into_iter()
                    .flat_map(|(values, _)| values)
                    .filter(|s| s.state.is_literal())
                    .map(|s| Slot {
                        state: State::Choice,
                        place: s.place,
                    }),
            );
        }
        (slots, base_writes && !gapped)
    }

    fn candidate_literals(&self, source: &'a Made, key: &str) -> Vec<Slot<'a>> {
        if let Some((id, r)) = self.fact(source, "syn.reference")
            && self.x.s(r, "form") == Some("subscript_on_chain")
            && let Some((dict_id, dict)) = self
                .prior_binding(id, r)
                .and_then(|b| self.binding_value(b))
                .and_then(|v| self.fact(v, "syn.literal"))
            && self.x.s(dict, "literal_type") == Some("dict")
        {
            let children = self
                .children(dict, "values")
                .iter()
                .filter_map(|e| self.x.by_id(self.x.s(e, "inner")?));
            let literals = self
                .x
                .of("syn.literal")
                .iter()
                .map(|(_, l)| *l)
                .filter(|l| self.x.s(l, "parent") == Some(dict_id) && self.x.i(l, "index").is_some());
            return self.selected_literals(source, children.chain(literals), key);
        }
        let conditional = ["body", "orelse"]
            .into_iter()
            .flat_map(|role| self.children(source, role))
            .filter(|e| self.x.s(e, "ancestor_class") == Some("IfExp"))
            .filter_map(|e| self.x.by_id(self.x.s(e, "inner")?))
            .collect::<Vec<_>>();
        if !conditional.is_empty() {
            return self.selected_literals(source, conditional.into_iter(), key);
        }

        let mut candidates = Vec::new();
        for &(scope, name) in self.bindings.keys() {
            if name != key {
                continue;
            }
            let Some(sc) = self.x.by_id(scope) else {
                continue;
            };
            let Some(path) = self.x.s(sc, "path") else {
                continue;
            };
            if test_path(path) || !matches!(self.x.s(sc, "scope_kind"), Some("module" | "class")) {
                continue;
            }
            if self
                .x
                .of("syn.definition")
                .iter()
                .any(|(_, d)| self.x.s(d, "opens") == Some(scope) && self.x.s(d, "name").is_some_and(test_class))
            {
                continue;
            }
            for slot in self.key_bindings(scope, key).0 {
                if slot.state.is_literal() {
                    candidates.push(Slot {
                        state: State::Choice,
                        place: slot.place,
                    });
                }
            }
        }
        candidates
    }

    fn selected_literals(&self, source: &'a Made, values: impl Iterator<Item = &'a Made>, key: &str) -> Vec<Slot<'a>> {
        values
            .filter_map(|value| self.object(value, 16))
            .flat_map(|object| self.object_slots(object, source, 16, key).0)
            .filter(|slot| slot.state.is_literal() || slot.state == State::Choice)
            .map(|slot| Slot {
                state: State::Choice,
                place: slot.place,
            })
            .collect()
    }

    fn unreferenced_function(&self, scope: &str) -> bool {
        let Some((id, def)) = self.x.of("syn.definition").iter().find(|(_, def)| {
            self.x.s(def, "opens") == Some(scope) && self.x.s(def, "definition_kind") == Some("function")
        }) else {
            return false;
        };
        let Some((outer, name)) = self.x.s(def, "bound_in").zip(self.x.s(def, "name")) else {
            return false;
        };
        if !self
            .x
            .by_id(outer)
            .and_then(|s| self.x.s(s, "scope_kind"))
            .is_some_and(|k| matches!(k, "module" | "function"))
            || self
                .x
                .of("syn.decorator")
                .iter()
                .any(|(_, d)| self.x.s(d, "definition") == Some(id))
        {
            return false;
        }
        let Some((binding, _)) = self.binding(outer, name) else {
            return false;
        };
        let full = self.qualified_definition(def);
        !self.x.of("syn.reference").iter().any(|(id, reference)| {
            self.sites.get(id.as_str()).and_then(|s| self.x.s(s, "site")) == Some(binding)
                || full
                    .as_deref()
                    .is_some_and(|full| self.ref_name((id, reference)).as_deref() == Some(full))
        })
    }

    fn assignment(&self, target: &'a Made) -> Option<&'a Made> {
        let edge = self.parent_edge(target)?;
        if !matches!(
            self.x.s(edge, "ancestor_class"),
            Some("Assign" | "AnnAssign" | "AugAssign")
        ) {
            return None;
        }
        self.fact(self.x.by_id(self.x.s(edge, "ancestor")?)?, "syn.statement")
            .map(|(_, s)| s)
    }

    fn escapes(&self, app: App<'a>, reference: Fact<'a>) -> bool {
        let (_, r) = reference;
        if self.x.s(r, "context") != Some("load") || !matches!(self.x.s(r, "form"), Some("name" | "attribute_chain")) {
            return false;
        }
        let parent = self.parent_edge(r);
        if self.x.s(r, "last").is_some_and(|method| {
            config_mutator(method) && self.app_member(app, reference, &format!(".config.{method}"))
        }) {
            // A direct method call is read by loaders. A detached bound method
            // keeps its receiver even when no later reference names the config.
            return !parent.is_some_and(|e| self.x.s(e, "role") == Some("func"));
        }
        if !(self.app_member(app, reference, "") || self.app_member(app, reference, ".config"))
            || self.simple_alias_target(r).is_some()
        {
            return false;
        }
        let class = parent.and_then(|e| self.x.s(e, "ancestor_class"));
        // Returning the selected factory product is the declaration's own use.
        if class == Some("Return")
            && app.qualified.is_none()
            && self.x.s(r, "scope") == self.x.s(app.constructor, "scope")
        {
            return false;
        }
        !matches!(class, Some("Compare" | "Expr")) && !parent.is_some_and(|e| self.x.s(e, "role") == Some("test"))
    }

    fn enclosing_statement(&self, mut node: &'a Made) -> Option<&'a Made> {
        while let Some(edge) = self.parent_edge(node) {
            node = self.x.by_id(self.x.s(edge, "ancestor")?)?;
            if let Some((_, statement)) = self.fact(node, "syn.statement") {
                return Some(statement);
            }
        }
        None
    }

    fn fallback_collection_use(&self, app: App<'a>, reference: Fact<'a>) -> bool {
        let (_, r) = reference;
        self.x.s(r, "form") == Some("subscript_on_chain")
            && self.subscript_key(r).is_none_or(|name| name == FALLBACKS)
            && self.app_member(app, reference, ".config")
            && !self.parent_edge(r).is_some_and(|e| {
                self.x.s(e, "role") == Some("test") || matches!(self.x.s(e, "ancestor_class"), Some("Compare" | "Expr"))
            })
    }

    fn collection_statement(&self, reference: &'a Made) -> Option<&'a Made> {
        if let Some(statement) = self.enclosing_statement(reference) {
            return Some(statement);
        }
        // The attribute above a subscript receiver may have no reference fact.
        // In that case locate the innermost source statement in the same scope.
        let (path, line, col) = self.place(reference)?;
        self.x
            .of("syn.statement")
            .iter()
            .filter_map(|(_, st)| {
                let (start_path, start_line, start_col) = self.place(st)?;
                let end = (self.x.i(st, "end_line")?, self.x.i(st, "end_col")?);
                (path == start_path
                    && self.x.s(reference, "scope") == self.x.s(st, "scope")
                    && (start_line, start_col) <= (line, col)
                    && (line, col) < end)
                    .then_some((*st, (start_line, start_col)))
            })
            .max_by_key(|(_, start)| *start)
            .map(|(st, _)| st)
    }

    fn unread_receivers(&self, app: App<'a>) -> Vec<Slot<'a>> {
        let mut slots = Vec::new();
        for (id, r) in self.x.of("syn.reference") {
            if self.escapes(app, (id, r)) && self.execution(app, self.enclosing_statement(r)) != Execution::Excluded {
                slots.push(Slot {
                    state: State::Unread,
                    place: *r,
                });
            }
        }
        if let Some((path, scope)) = self
            .x
            .s(app.constructor, "path")
            .zip(self.x.s(app.constructor, "scope"))
        {
            for (_, gap) in self.x.of("syn.gap") {
                if self.write_gap(gap, path, scope) {
                    if let Some(ret) = app.factory_return {
                        if let (Some(site), Some(exit)) = (self.place(gap), self.place(ret)) {
                            if site > exit { continue; }
                        }
                    }
                    let place = if self.place(gap).is_some() {
                        *gap
                    } else {
                        app.constructor
                    };
                    slots.push(Slot {
                        state: State::Unread,
                        place,
                    });
                }
            }
        }
        slots
    }

    fn testing_at(&self, app: App<'a>, test: &'a Made) -> Option<bool> {
        let scope = self.x.s(test, "scope")?;
        let path = self.x.s(test, "path")?;
        if self.scope_gapped(path, scope) {
            return None;
        }
        let mut changes = Vec::new();
        for (id, r) in self.x.of("syn.reference") {
            if self.x.s(r, "scope") == Some(scope) && self.place(r) >= self.place(test) {
                continue;
            }
            let store = self.x.s(r, "context") != Some("load");
            let config = self.app_member(app, (id, r), ".config");
            let testing = store
                && (self.app_member(app, (id, r), ".testing")
                    || (config && self.subscript_key(r).is_none_or(|key| key == "TESTING")));
            let config_call = self.x.s(r, "last").is_some_and(|method| {
                config_mutator(method)
                    && self.parent_edge(r).is_some_and(|e| self.x.s(e, "role") == Some("func"))
                    && self.app_member(app, (id, r), &format!(".config.{method}"))
            });
            if !testing && !config_call && !self.escapes(app, (id, r)) {
                continue;
            }
            if self.x.s(r, "scope") != Some(scope) {
                return None;
            }
            let value = if testing
                && self.x.s(r, "context") == Some("store")
                && (!config || self.subscript_key(r) == Some("TESTING"))
            {
                self.assignment(r)
                    .filter(|s| self.binding_execution(s) == Execution::AtStartup)
                    .and_then(|s| self.child(s, "value", None))
                    .and_then(|v| self.fact(v, "syn.literal"))
                    .and_then(|(_, l)| self.x.b(l, "value_bool"))
            } else {
                None
            };
            changes.push((self.place(r)?, value));
        }
        changes
            .into_iter()
            .max_by_key(|(place, _)| *place)
            .map_or(Some(false), |(_, value)| value)
    }

    fn execution(&self, app: App<'a>, statement: Option<&'a Made>) -> Execution {
        let Some(mut st) = statement else {
            return Execution::Unread;
        };
        let scope = self.x.s(st, "scope");
        if scope != self.x.s(app.constructor, "scope") {
            return if scope.is_some_and(|scope| self.unreferenced_function(scope)) {
                Execution::Excluded
            } else {
                Execution::Unread
            };
        }
        // The selected factory has exactly one unconditional top-level return.
        // No subsequent sibling (or nested statement beneath it) configures this app.
        if let Some(ret) = app.factory_return {
            match (self.place(st), self.place(ret)) {
                (Some(at), Some(exit)) if at > exit => return Execution::Excluded,
                (None, _) | (_, None) => return Execution::Unread,
                _ => {}
            }
        }
        let mut execution = Execution::AtStartup;
        while let Some(parent) = self.x.s(st, "owner_statement").and_then(|id| self.x.by_id(id)) {
            let field = self.x.s(st, "body_field");
            let test = self.child(parent, "test", None);
            let testing = test
                .and_then(|t| self.fact(t, "syn.reference"))
                .filter(|r| self.app_member(app, *r, ".testing"));
            let condition = if let Some((_, test)) = testing {
                self.testing_at(app, test)
            } else {
                test.and_then(|t| self.fact(t, "syn.literal"))
                    .and_then(|(_, l)| self.x.b(l, "value_bool"))
            };
            match (self.x.s(parent, "statement_class"), field, condition) {
                (Some("If" | "While"), Some("body"), Some(false)) | (Some("If"), Some("orelse"), Some(true)) => {
                    return Execution::Excluded;
                }
                (Some("If"), Some("body"), Some(true)) | (Some("If"), Some("orelse"), Some(false)) => {}
                _ if testing.is_some() => execution = Execution::Unread,
                _ if execution == Execution::AtStartup => execution = Execution::Conditional,
                _ => {}
            }
            st = parent;
        }
        execution
    }

    fn direct(&self, app: App<'a>, key: &str) -> Vec<Write<'a>> {
        let mut writes = Vec::new();
        for (id, r) in self.x.of("syn.reference") {
            if self.x.s(r, "context") == Some("load") {
                if key == FALLBACKS && self.fallback_collection_use(app, (id, r)) {
                    // Mutation or escape concerns this collection. A later new list
                    // replaces it independently of the primary key or old aliases.
                    let execution = self.execution(app, self.collection_statement(r));
                    if execution != Execution::Excluded {
                        writes.push(Write {
                            at: *r,
                            ordered: execution != Execution::Unread,
                            replaces: execution == Execution::AtStartup,
                            slots: vec![Slot {
                                state: State::Unread,
                                place: *r,
                            }],
                        });
                    }
                }
                continue;
            }
            let attribute = key == KEY && self.app_member(app, (id, r), ".secret_key");
            let config = self.app_member(app, (id, r), ".config");
            if !attribute && !config {
                continue;
            }
            if config
                && self.x.s(r, "form") == Some("subscript_on_chain")
                && self.subscript_key(r).is_some_and(|name| name != key)
            {
                continue;
            }
            let st = self.assignment(r);
            let key_slot = attribute || self.subscript_key(r) == Some(key);
            let value = st.and_then(|s| self.child(s, "value", None));
            let slot = if key_slot && self.x.s(r, "context") == Some("store") {
                value.map(|v| self.key_value(key, v, 12))
            } else {
                None
            };
            let execution = self.execution(app, st);
            if execution != Execution::Excluded {
                let replaces = execution == Execution::AtStartup && slot.is_some();
                let mut slot = slot.unwrap_or(Slot {
                    state: State::Unread,
                    place: *r,
                });
                slot.state = execution.limit(slot.state);
                writes.push(Write {
                    at: *r,
                    ordered: execution != Execution::Unread,
                    replaces,
                    slots: vec![slot],
                });
            }
        }
        writes
    }

    fn application_root(&self, app: App<'a>) -> Option<&'a str> {
        let (id, constructor) = self.fact(app.constructor, "syn.call")?;
        if self.x.b(constructor, "has_star") != Some(false) || self.x.b(constructor, "has_double_star") != Some(false) {
            return None;
        }
        let args = self.arguments(id);
        let keyword = |name| args.iter().copied().find(|arg| self.x.s(arg, "keyword") == Some(name));
        if keyword("root_path").is_some()
            || keyword("instance_relative_config").is_some_and(|arg| {
                self.arg_value(arg)
                    .and_then(|value| self.fact(value, "syn.literal"))
                    .and_then(|(_, literal)| self.x.b(literal, "value_bool"))
                    != Some(false)
            })
        {
            return None;
        }
        let import_name =
            keyword("import_name").or_else(|| args.iter().copied().find(|arg| self.x.i(arg, "position") == Some(0)))?;
        let (_, reference) = self.fact(self.arg_value(import_name)?, "syn.reference")?;
        if self.x.s(reference, "dotted") != Some("__name__") {
            return None;
        }
        let path = self.x.s(constructor, "path")?;
        Some(path.rsplit_once('/').map_or("", |(root, _)| root))
    }

    fn loaders(&self, app: App<'a>, p: &'a PyInput, key: &str) -> Vec<Write<'a>> {
        let mut writes = Vec::new();
        for (id, call) in self.x.of("syn.call") {
            let Some(reference) = self.callee(call) else {
                continue;
            };
            let Some(method) = self.x.s(reference.1, "last") else {
                continue;
            };
            if !config_mutator(method) || !self.app_member(app, reference, &format!(".config.{method}")) {
                continue;
            }
            let statement = self.x.s(call, "statement").and_then(|id| self.x.by_id(id));
            let mut execution = self.execution(app, statement);
            if execution == Execution::Excluded {
                continue;
            }
            if execution == Execution::AtStartup
                && !statement.is_some_and(|s| {
                    self.x.s(s, "statement_class") == Some("Expr")
                        && self
                            .child(s, "value", None)
                            .and_then(|v| self.fact(v, "syn.call"))
                            .map(|(id, _)| id)
                            == Some(id)
                })
            {
                execution = Execution::Conditional;
            }
            let mut slots = Vec::new();
            let mut replaces = false;
            let unread = Slot {
                state: State::Unread,
                place: *call,
            };
            let args = self.arguments(id);
            let positional = |index| args.iter().copied().find(|a| self.x.i(a, "position") == Some(index));
            let keyword = |name| args.iter().copied().find(|a| self.x.s(a, "keyword") == Some(name));
            let rest = self.x.b(call, "has_star") != Some(false) || self.x.b(call, "has_double_star") != Some(false);
            if rest {
                slots.push(unread);
            }
            match method {
                "update" | "from_mapping" => {
                    let key_arg = keyword(key);
                    if let Some(arg) = key_arg {
                        slots.push(self.arg_value(arg).map_or(unread, |v| self.key_value(key, v, 12)));
                        replaces = true;
                    }
                    let mapping =
                        positional(0).or_else(|| (method == "from_mapping").then(|| keyword("mapping")).flatten());
                    if let Some(arg) = mapping.filter(|_| key_arg.is_none()) {
                        let (values, complete) = self
                            .arg_value(arg)
                            .map_or((Vec::new(), false), |v| self.dict_values(v, key));
                        replaces = complete && !values.is_empty();
                        slots.extend(values.into_iter().map(|v| self.key_value(key, v, 12)));
                        if !complete {
                            slots.push(unread);
                        }
                    }
                }
                "from_object" => {
                    let arg = positional(0).or_else(|| keyword("obj"));
                    if let Some(value) = arg.and_then(|a| self.arg_value(a)) {
                        if let Some(object) = self.object(value, 16) {
                            let (object_slots, definite) = self.object_slots(object, value, 16, key);
                            replaces = definite;
                            slots.extend(object_slots);
                        } else {
                            let candidates = self.candidate_literals(value, key);
                            let choice = !candidates.is_empty();
                            slots.push(Slot {
                                state: if choice { State::Choice } else { State::Unread },
                                place: value,
                            });
                            slots.extend(candidates);
                        }
                    } else {
                        slots.push(unread);
                    }
                }
                "from_envvar" | "from_prefixed_env" => {
                    let name = positional(0).or_else(|| {
                        keyword(if method == "from_envvar" {
                            "variable_name"
                        } else {
                            "prefix"
                        })
                    });
                    let static_name = name
                        .and_then(|a| self.arg_value(a))
                        .and_then(|v| self.text(v))
                        .is_some();
                    let known = if method == "from_prefixed_env" {
                        (static_name || name.is_none()) && keyword("loads").is_none() && positional(1).is_none()
                    } else {
                        static_name
                    };
                    if !rest {
                        slots.push(Slot {
                            state: if known { State::Environment } else { State::Unread },
                            place: *call,
                        });
                    }
                }
                "from_pyfile" => {
                    let file = positional(0)
                        .or_else(|| keyword("filename"))
                        .and_then(|a| self.arg_value(a))
                        .and_then(|v| self.text(v));
                    let file = file.map_or(ConfigFile::Unread, |path| {
                        repository_file(p, path, self.application_root(app))
                    });
                    match file {
                        ConfigFile::Listed(path) => {
                            let scope = self.x.of("syn.scope").iter().find(|(_, s)| {
                                self.x.s(s, "scope_kind") == Some("module") && self.x.s(s, "path") == Some(path)
                            });
                            if let Some((scope, _)) = scope {
                                let (object_slots, definite) =
                                    self.object_slots(Object::Module(path, scope), call, 16, key);
                                replaces = definite;
                                slots.extend(object_slots);
                            } else {
                                slots.push(unread);
                            }
                        }
                        ConfigFile::Outside if !rest => slots.push(Slot {
                            state: State::Environment,
                            place: *call,
                        }),
                        _ => slots.push(unread),
                    }
                }
                _ => slots.push(unread),
            }
            if execution != Execution::AtStartup {
                let conditional_choice = method == "from_object" && slots.iter().any(|slot| slot.state.is_literal());
                for slot in &mut slots {
                    slot.state = if conditional_choice && slot.state.is_literal() {
                        State::Choice
                    } else {
                        execution.limit(slot.state)
                    };
                }
                if conditional_choice {
                    slots.push(Slot {
                        state: State::Choice,
                        place: *call,
                    });
                }
            }
            if !slots.is_empty() {
                writes.push(Write {
                    at: *call,
                    ordered: execution != Execution::Unread,
                    replaces: replaces && !rest && execution == Execution::AtStartup,
                    slots,
                });
            }
        }
        writes
    }

    fn effective(&self, app: App<'a>, p: &'a PyInput, key: &str) -> Vec<Slot<'a>> {
        let mut writes = self.direct(app, key);
        writes.extend(self.loaders(app, p, key));
        writes.sort_by_key(|write| (!write.ordered, self.place(write.at)));
        let mut current = Vec::new();
        for write in writes {
            if write.replaces {
                current.clear();
            }
            current.extend(write.slots);
        }
        current
    }
}

fn config_mutator(method: &str) -> bool {
    matches!(
        method,
        "update"
            | "from_mapping"
            | "from_object"
            | "from_envvar"
            | "from_prefixed_env"
            | "from_pyfile"
            | "from_file"
            | "setdefault"
            | "__setitem__"
            | "__delitem__"
            | "pop"
            | "popitem"
            | "clear"
            | "__ior__"
            | "__init__"
    )
}

fn test_path(path: &str) -> bool {
    let mut parts = path.split('/');
    let Some(file) = parts.next_back() else {
        return false;
    };
    parts.any(|part| matches!(part, "test" | "tests" | "testing"))
        || file == "conftest.py"
        || file == "test.py"
        || file == "testing.py"
        || file.starts_with("test_")
        || file.ends_with("_test.py")
        || file.ends_with("_testing.py")
}

fn test_class(name: &str) -> bool {
    let name = name.to_ascii_lowercase();
    matches!(name.as_str(), "test" | "testing")
        || [
            "testconfig",
            "testingconfig",
            "configtest",
            "configtesting",
            "testsettings",
            "testingsettings",
        ]
        .iter()
        .any(|pattern| name.starts_with(pattern) || name.ends_with(pattern))
}

enum ConfigFile<'a> {
    Listed(&'a str),
    Outside,
    Unread,
}

fn repository_file<'a>(p: &'a PyInput, path: &str, root: Option<&str>) -> ConfigFile<'a> {
    let Entries::Handed(entries) = &p.entries else {
        return ConfigFile::Unread;
    };
    if path.split('/').any(|part| part == "..") {
        return ConfigFile::Unread;
    }
    let absolute = path.starts_with('/');
    let name = path
        .split('/')
        .filter(|part| !matches!(*part, "" | "."))
        .collect::<Vec<_>>()
        .join("/");
    if name.is_empty() {
        return ConfigFile::Unread;
    }
    let rooted = if absolute {
        format!("/{name}")
    } else if let Some(root) = root {
        if root.is_empty() {
            name
        } else {
            format!("{root}/{name}")
        }
    } else {
        return ConfigFile::Unread;
    };
    let mut matches = entries
        .iter()
        .filter_map(|entry| entry.path.as_deref())
        .filter(|entry| {
            if absolute {
                rooted.ends_with(&format!("/{entry}"))
            } else {
                *entry == rooted
            }
        });
    match (matches.next(), matches.next()) {
        (Some(path), None) => ConfigFile::Listed(path),
        (None, _) if absolute => ConfigFile::Outside,
        _ => ConfigFile::Unread,
    }
}

pub(super) fn make(given: &Handed) -> Returned {
    super::with_factory_condition(given, read(given), "flask.signing_key_assumption")
}

fn read(given: &Handed) -> Returned {
    let p = input(given.input)?;
    if !given.kinds.files.iter().flat_map(|f| &f.kinds).any(|k| k.id == KIND) {
        // Earlier pinned Flask groups have no signing-key question.
        return Ok(Vec::new());
    }
    let facts = Facts::from_handed(given)?;
    for (kind, operands) in READS {
        facts.knows(kind, operands)?;
    }
    let reader = Reader::new(&facts);
    let decl = declaration(p)?;
    let mut slots = Vec::new();
    let mut selected = false;
    if let Some(Value::Arr(items)) = json::get(&decl, "app_objects") {
        let mut apps = Vec::new();
        let mut unresolved = Vec::new();
        for item in items {
            if let Some(app) = reader.application(item) {
                apps.push(app);
            } else if !reader.declared_blueprint(item) {
                unresolved.push(item);
            }
        }
        for item in &unresolved {
            let at = reader
                .declared_binding(item)
                .and_then(|binding| reader.x.s(binding, "statement"))
                .and_then(|id| reader.x.by_id(id))
                .or_else(|| apps.first().map(|app| app.constructor));
            if let Some(place) = at {
                slots.push(Slot {
                    state: State::Unread,
                    place,
                });
            }
        }
        let multiple = apps.len() + unresolved.len() > 1;
        selected = apps.len() == 1 && unresolved.is_empty();
        for app in apps {
            // A consumer can retain the entire receiver and later change either key.
            let unread = reader.unread_receivers(app);
            if !unread.is_empty() {
                slots.extend(unread);
                continue;
            }
            let mut primary = reader.effective(app, p, KEY);
            if primary.is_empty() {
                primary.push(Slot {
                    state: State::Missing,
                    place: app.constructor,
                });
            }
            let state = primary.iter().map(|s| s.state).max().unwrap_or(State::Missing);
            if state == State::Missing && multiple {
                for slot in &mut primary {
                    slot.state = State::Unread;
                }
            }
            let inactive = state == State::Missing
                || primary
                    .iter()
                    .all(|s| matches!(s.state, State::Missing | State::InactiveLiteral));
            slots.extend(primary);
            // Flask creates no serializer while the primary key is absent or false.
            if !inactive {
                for mut old in reader.effective(app, p, FALLBACKS) {
                    if old.state == State::Literal && !matches!(state, State::Literal | State::Environment) {
                        old.state = State::Choice;
                    }
                    if matches!(old.state, State::Unread | State::Choice | State::Literal) {
                        slots.push(old);
                    }
                }
            }
        }
    }
    let state = slots.iter().map(|slot| slot.state).max().unwrap_or(State::Unread);
    let places = slots
        .iter()
        .filter(|slot| slot.state == state || (slot.state.is_literal() && state.is_literal()))
        .filter_map(|slot| reader.place(slot.place))
        .collect::<BTreeSet<_>>();
    let has_shapes = facts.knows(ASSUMPTION, &["shape", "path", "line", "on_kind", "on"]).is_ok()
        && facts.knows(KIND, &["subject_condition"]).is_ok();
    let shape = match state {
        State::Missing => Some("startup_key_missing"),
        State::Unread | State::OptionalEnvironment => Some("startup_key_source"),
        State::Choice => Some("startup_key_choice"),
        _ => None,
    }.filter(|_| selected && has_shapes && !places.is_empty());
    let mut drafts = Vec::new();
    if let Some(shape) = shape {
        let on = fact_id(given.kinds, KIND, &[])?;
        for (path, line) in places.iter().map(|(path, line, _)| (*path, *line)).collect::<BTreeSet<_>>() {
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
    let places = Value::Arr(places.into_iter()
        .map(|(path, line, col)| Value::Str(format!("{path}:{line}:{col}")))
        .collect());
    let places = String::from_utf8(json::ordered(&places)).map_err(|_| crate::trunk::step::Stop)?;
    let mut values = vec![
        ("state", Value::Str(state.word().to_owned())),
        ("places", Value::Str(places)),
    ];
    if facts.knows(KIND, &["subject_condition"]).is_ok() {
        values.push(("subject_condition", Value::Str(if shape.is_some() { "assumed" } else { "none" }.to_owned())));
    }
    drafts.push(Draft { kind: KIND, values });
    finish(given.kinds, drafts)
}
