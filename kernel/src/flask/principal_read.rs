//! Flask IDENT-6 observations from the accepted Python trees and the Flask route listing.

pub(super) mod role_receivers;

use std::collections::{BTreeMap, BTreeSet};

use crate::json::{self, Value};
use crate::k2::{NodeId, tree::Tree};
use crate::pysyn::node_index;
use crate::trunk::step::{Handed, Made, Returned, Status, Stop, fact_id};

use super::{Draft, Facts, declaration, finish, input, route};

const ROUTE: &str = "flask.route";
const SUMMARY: &str = "flask.principal_read";
const SITE: &str = "flask.principal_read_site";
const ASSUMPTION: &str = "flask.principal_read_assumption";

#[derive(Clone, Copy, Debug, Eq, Ord, PartialEq, PartialOrd)]
struct Node<'a> {
    path: &'a str,
    id: NodeId,
}

#[derive(Default)]
struct Sources<'a> {
    trees: BTreeMap<&'a str, &'a Tree>,
    nodes: BTreeMap<&'a str, BTreeMap<i64, NodeId>>,
    sites: BTreeMap<Node<'a>, &'a Made>,
    names: BTreeMap<(&'a str, &'a str), Vec<Node<'a>>>,
    possible_aliases: BTreeSet<(&'a str, &'a str)>,
    exported_aliases: BTreeSet<String>,
}

impl<'a> Sources<'a> {
    fn tree(&self, n: Node<'a>) -> &'a Tree {
        self.trees[n.path]
    }

    fn node(&self, n: Node<'a>, field: &str) -> Option<Node<'a>> {
        self.tree(n).node(n.id, field).map(|id| Node { id, ..n })
    }

    fn list(&self, n: Node<'a>, field: &str) -> Vec<Node<'a>> {
        self.tree(n)
            .list(n.id, field)
            .into_iter()
            .map(|id| Node { id, ..n })
            .collect()
    }

    fn children(&self, n: Node<'a>) -> impl Iterator<Item = Node<'a>> + '_ {
        self.tree(n)
            .kids(n.id)
            .iter()
            .copied()
            .map(move |id| Node { id, ..n })
    }

    fn ty(&self, n: Node<'a>) -> &'a str {
        self.tree(n).ty(n.id)
    }

    fn field(&self, n: Node<'a>, field: &str) -> Option<&'a str> {
        self.tree(n).str_of(n.id, field)
    }

    fn literal(&self, n: Node<'a>) -> Option<&'a Value> {
        (self.ty(n) == "Constant")
            .then(|| self.tree(n).scalar(n.id, "value"))
            .flatten()
    }

    fn binding(&self, x: &Facts<'a>, n: Node<'a>) -> Option<&'a str> {
        let n = self.root(n)?;
        x.s(self.sites.get(&n)?, "site")
    }

    fn root(&self, mut n: Node<'a>) -> Option<Node<'a>> {
        loop {
            match self.ty(n) {
                "Name" => return Some(n),
                "Attribute" => n = self.node(n, "value")?,
                _ => return None,
            }
        }
    }

    fn dotted(&self, mut n: Node<'a>) -> Option<(&'a str, Vec<&'a str>, Node<'a>)> {
        let mut suffix = Vec::new();
        while self.ty(n) == "Attribute" {
            suffix.push(self.field(n, "attr")?);
            n = self.node(n, "value")?;
        }
        suffix.reverse();
        Some((self.field(n, "id")?, suffix, n))
    }

    fn qualified(&self, x: &Facts<'a>, n: Node<'a>, target: &str) -> Option<String> {
        let (root, suffix, n) = self.dotted(n)?;
        let site = self.sites.get(&n)?;
        if x.s(site, "target") != Some(target) {
            return None;
        }
        let q = x.s(site, "qualified")?;
        let dot_head = x
            .s(site, "site")
            .and_then(|id| x.by_id(id))
            .is_some_and(|b| x.s(b, "construct") == Some("import_dotted_head"));
        let q = if dot_head && q.strip_prefix(root).is_some_and(|s| s.starts_with('.')) {
            root
        } else {
            q
        };
        Some(
            std::iter::once(q)
                .chain(suffix)
                .collect::<Vec<_>>()
                .join("."),
        )
    }

    fn outside(&self, x: &Facts<'a>, n: Node<'a>) -> Option<String> {
        self.qualified(x, n, "outside_input")
    }

    fn bare_outside_import(&self, x: &Facts<'a>, n: Node<'a>) -> Option<&'a str> {
        if self.ty(n) != "Name" {
            return None;
        }
        let site = self.sites.get(&n)?;
        if site.status != Status::Known
            || x.s(site, "target") != Some("outside_input")
            || x.i(site, "sites") != Some(1)
            || x.b(site, "falls_through") != Some(false)
        {
            return None;
        }
        let binding = x.by_id(x.s(site, "site")?)?;
        let import = self.from_fact(x, x.by_id(x.s(binding, "statement")?)?)?;
        if binding.status != Status::Known
            || x.s(binding, "construct") != Some("import_from")
            || self.ty(import) != "ImportFrom"
            || self.ty(self.parent(import)?) != "Module"
            || import.path != n.path
            || self.tree(import).pos(import.id)? >= self.tree(n).pos(n.id)?
        {
            return None;
        }
        x.s(site, "qualified")
    }

    fn from_fact(&self, x: &Facts<'a>, f: &'a Made) -> Option<Node<'a>> {
        let path = x.s(f, "path")?;
        let id = *self.nodes.get(path)?.get(&x.i(f, "node")?)?;
        Some(Node { path, id })
    }

    fn parent(&self, n: Node<'a>) -> Option<Node<'a>> {
        self.tree(n).parent(n.id).map(|id| Node { id, ..n })
    }

    fn assigned_value(&self, x: &Facts<'a>, n: Node<'a>) -> Option<Node<'a>> {
        if self.ty(n) != "Name" {
            return None;
        }
        let binding = x.by_id(self.binding(x, n)?)?;
        let name = self.field(n, "id")?;
        let scope = x.s(binding, "scope")?;
        if !x.of("syn.binding_count").iter().any(|(_, c)| {
            x.s(c, "scope") == Some(scope)
                && x.s(c, "name") == Some(name)
                && x.i(c, "count") == Some(1)
        }) {
            return None;
        }
        let st = self.from_fact(x, x.by_id(x.s(binding, "statement")?)?)?;
        if st.path != n.path || self.tree(st).pos(st.id)? >= self.tree(n).pos(n.id)? {
            return None;
        }
        let parent = self.parent(st)?;
        if !matches!(
            self.ty(parent),
            "Module" | "FunctionDef" | "AsyncFunctionDef"
        ) {
            return None;
        }
        let target = match self.ty(st) {
            "Assign" => match self.list(st, "targets").as_slice() {
                [target] => *target,
                _ => return None,
            },
            "AnnAssign" => self.node(st, "target")?,
            _ => return None,
        };
        if self.ty(target) != "Name" || self.field(target, "id") != Some(name) {
            return None;
        }
        self.node(st, "value")
    }

    fn proxy_name(&self, x: &Facts<'a>, mut n: Node<'a>) -> Option<String> {
        for _ in 0..32 {
            if let Some(name) = self.outside(x, n) {
                return Some(name);
            }
            n = self.assigned_value(x, n)?;
        }
        None
    }

    fn is_session(&self, x: &Facts<'a>, n: Node<'a>) -> bool {
        matches!(
            self.proxy_name(x, n).as_deref(),
            Some("flask.session" | "flask.globals.session")
        )
    }

    fn possible_alias(&self, x: &Facts<'a>, n: Node<'a>) -> bool {
        if self.ty(n) == "Name"
            && let Some(reference) = self.sites.get(&n)
            && let (Some(scope), Some(name)) = (x.s(reference, "scope_found"), self.field(n, "id"))
            && self.possible_aliases.contains(&(scope, name))
        {
            return true;
        }
        self.qualified(x, n, "attribute_or_submodule")
            .or_else(|| self.qualified(x, n, "module_in_input"))
            .is_some_and(|name| self.exported_aliases.contains(&name))
    }

    fn carries_proxy(&self, x: &Facts<'a>, value: Node<'a>) -> bool {
        let mut pending = vec![value];
        while let Some(n) = pending.pop() {
            if matches!(self.proxy_name(x, n).as_deref(), Some(
                "flask.session" | "flask.globals.session" |
                "flask_login.current_user" | "flask_login.utils.current_user"
            )) || self.possible_alias(x, n) {
                return true;
            }
            match self.ty(n) {
                "IfExp" => {
                    pending.extend(self.node(n, "body"));
                    pending.extend(self.node(n, "orelse"));
                }
                "Subscript" => {
                    // A known session subscription yields a value, while a container may hold a proxy.
                    pending.extend(self.node(n, "value").filter(|base| !self.is_session(x, *base)));
                }
                "Call" => {
                    let lookup = self.node(n, "func").filter(|method| {
                        self.field(*method, "attr") == Some("get")
                            && self.node(*method, "value").is_some_and(|base| self.is_session(x, base))
                    });
                    // Include argument values, such as an explicit default, even for a lookup.
                    pending.extend(self.children(n).filter(|child| Some(*child) != lookup));
                }
                "NamedExpr" | "Starred" => pending.extend(self.node(n, "value")),
                "Tuple" | "List" | "Set" | "Dict" | "BoolOp" |
                "ListComp" | "SetComp" | "DictComp" | "GeneratorExp" => pending.extend(self.children(n)),
                _ => {}
            }
        }
        false
    }

    fn text_constant(&self, x: &Facts<'a>, n: Node<'a>) -> Option<&'a str> {
        if let Some(value) = self.literal(n) {
            return value.as_str();
        }
        self.literal(self.assigned_value(x, n)?)?.as_str()
    }

    fn helper(&self, x: &Facts<'a>, n: Node<'a>) -> Option<Node<'a>> {
        if self.ty(n) == "Name"
            && let Some(binding) = self.binding(x, n).and_then(|id| x.by_id(id))
            && x.s(binding, "construct") == Some("function_def")
        {
            return self
                .from_fact(x, binding)
                .filter(|d| self.ty(*d) == "FunctionDef");
        }
        let q = self
            .qualified(x, n, "attribute_or_submodule")
            .or_else(|| self.qualified(x, n, "module_in_input"))?;
        let (module, name) = q.rsplit_once('.')?;
        match self.names.get(&(module, name))?.as_slice() {
            [only] => Some(*only),
            _ => None,
        }
    }
}

#[derive(Clone, Debug, Eq, Ord, PartialEq, PartialOrd)]
enum Subject<'a> {
    Principal,
    Session(&'a str),
}

#[derive(Clone, Default)]
struct Flow<'a> {
    present: BTreeSet<Subject<'a>>,
    tested_absent: BTreeSet<Subject<'a>>,
    status_assignments: BTreeSet<Node<'a>>,
    acted: bool,
    terminated: bool,
    uncertain: bool,
}

fn join<'a>(left: Option<Flow<'a>>, right: Option<Flow<'a>>) -> Option<Flow<'a>> {
    match (left, right) {
        (Some(mut a), Some(b)) => {
            a.present.retain(|s| b.present.contains(s));
            a.tested_absent.extend(b.tested_absent);
            a.status_assignments.extend(b.status_assignments);
            a.acted |= b.acted;
            a.uncertain |= b.uncertain;
            Some(a)
        }
        (a, b) => a.or(b),
    }
}

#[derive(Clone, Copy, Eq, PartialEq)]
enum BodyMode {
    View,
    Hook,
    Helper,
}

#[derive(Clone, Copy, Debug, Eq, Ord, PartialEq, PartialOrd)]
enum State {
    Safe,
    Unread,
    Unguarded,
}

impl State {
    fn word(self) -> &'static str {
        match self {
            Self::Safe => "safe",
            Self::Unread => "unread",
            Self::Unguarded => "unguarded",
        }
    }
}

struct Site<'a> {
    at: &'a str,
    view: &'a str,
    path: &'a str,
    line: i64,
    col: i64,
    state: State,
    detail: &'static str,
}

struct Reader<'a, 'b> {
    x: &'b Facts<'a>,
    src: &'b Sources<'a>,
    keys: &'b BTreeSet<&'a str>,
    at: &'a str,
    view: &'a str,
    active: BTreeSet<Node<'a>>,
    read_session_places: BTreeSet<(&'a str, i64, i64)>,
    credential_probes: BTreeSet<Node<'a>>,
    sites: Vec<Site<'a>>,
    subjects_read: BTreeSet<Subject<'a>>,
    absent_returns: Vec<(Node<'a>, Subject<'a>)>,
}

fn read_state(present: bool, uncertain: bool, verified_credential_probe: bool) -> State {
    if present {
        State::Safe
    } else if uncertain || verified_credential_probe {
        State::Unread
    } else {
        State::Unguarded
    }
}

impl<'a> Reader<'a, '_> {
    fn site(&mut self, n: Node<'a>, state: State, detail: &'static str) {
        if let Some([line, col, _, _]) = self.src.tree(n).pos(n.id) {
            self.sites.push(Site {
                at: self.at,
                view: self.view,
                path: n.path,
                line,
                col,
                state,
                detail,
            });
        }
    }

    fn read(&mut self, n: Node<'a>, subject: Subject<'a>, flow: &Flow<'a>) {
        let probe = matches!(subject, Subject::Session(_)) && self.credential_probes.contains(&n);
        let state = read_state(flow.present.contains(&subject), flow.uncertain, probe);
        self.subjects_read.insert(subject.clone());
        let detail = match subject {
            Subject::Principal => "principal read",
            Subject::Session(_) if probe && state == State::Unread => "saved credential probe before denial",
            Subject::Session(_) => "session identity read",
        };
        self.site(n, state, detail);
    }

    fn note_session_read(&mut self, mut n: Node<'a>) {
        let s = self.src;
        while s.ty(n) == "UnaryOp" {
            let Some(operand) = s.node(n, "operand") else {
                return;
            };
            n = operand;
        }
        let mut subjects = vec![n];
        if s.ty(n) == "Compare" {
            subjects.extend(s.node(n, "left"));
            subjects.extend(s.list(n, "comparators"));
        }
        for subject in subjects {
            if s.ty(subject) == "Compare"
                || subject == n
                || self.is_session(subject)
                || self.session_key(subject, true).is_some()
            {
                self.note_session_place(subject);
            }
        }
    }

    fn note_session_place(&mut self, n: Node<'a>) {
        if let Some([line, col, _, _]) = self.src.tree(n).pos(n.id) {
            self.read_session_places.insert((n.path, line, col));
        }
    }

    fn explains_opener(&self, opener: &str) -> bool {
        self.read_session_places
            .iter()
            .any(|(path, line, col)| opener.starts_with(&format!("{path}:{line}:{col} ")))
    }

    fn is_session(&self, n: Node<'a>) -> bool {
        self.src.is_session(self.x, n)
    }

    fn session_key(&self, n: Node<'a>, is_load: bool) -> Option<&'a str> {
        let s = self.src;
        let key = match s.ty(n) {
            "Subscript" if !is_load || s.node(n, "ctx").is_some_and(|c| s.ty(c) == "Load") => {
                if !self.is_session(s.node(n, "value")?) {
                    return None;
                }
                s.text_constant(self.x, s.node(n, "slice")?)?
            }
            "Call" if is_load => {
                let method = s.node(n, "func")?;
                if s.field(method, "attr") != Some("get")
                    || !self.is_session(s.node(method, "value")?)
                {
                    return None;
                }
                let args = s.list(n, "args");
                s.text_constant(self.x, *args.first()?)?
            }
            _ => return None,
        };
        self.keys.contains(key).then_some(key)
    }

    fn is_user(&self, n: Node<'a>) -> bool {
        matches!(
            self.src.proxy_name(self.x, n).as_deref(),
            Some("flask_login.current_user" | "flask_login.utils.current_user")
        )
    }

    /// A test of absence or presence and the arm on which the subject is present.
    fn test(&self, n: Node<'a>) -> Option<(Subject<'a>, bool)> {
        let s = self.src;
        if s.ty(n) == "UnaryOp" && s.node(n, "op").is_some_and(|o| s.ty(o) == "Not") {
            return self
                .test(s.node(n, "operand")?)
                .map(|(subject, yes)| (subject, !yes));
        }
        if s.ty(n) == "Attribute" && self.is_user(s.node(n, "value")?) {
            return match s.field(n, "attr")? {
                "is_authenticated" => Some((Subject::Principal, true)),
                "is_anonymous" => Some((Subject::Principal, false)),
                _ => None,
            };
        }
        if s.ty(n) == "Compare" {
            let [op] = s.list(n, "ops")[..] else {
                return None;
            };
            let [right] = s.list(n, "comparators")[..] else {
                return None;
            };
            let left = s.node(n, "left")?;
            let operator = s.ty(op);
            if matches!(operator, "In" | "NotIn") && self.is_session(right) {
                let key = s.text_constant(self.x, left)?;
                return self
                    .keys
                    .contains(key)
                    .then_some((Subject::Session(key), operator == "In"));
            }
            if matches!(operator, "Is" | "IsNot" | "Eq" | "NotEq") {
                let equality = matches!(operator, "Is" | "Eq");
                for (value, constant) in [(left, right), (right, left)] {
                    match s.literal(constant) {
                        Some(Value::Null) if matches!(operator, "Is" | "IsNot") => {
                            if let Some(key) = self.session_test_key(value) {
                                return Some((Subject::Session(key), !equality));
                            }
                        }
                        Some(Value::Bool(expected)) if s.ty(value) == "Attribute" => {
                            if let Some((Subject::Principal, yes)) = self.test(value) {
                                return Some((Subject::Principal, yes == (*expected == equality)));
                            }
                        }
                        _ => {}
                    }
                }
            }
            return None;
        }
        self.session_test_key(n)
            .map(|key| (Subject::Session(key), true))
    }

    // A saved status describes the principal at assignment time. Only an
    // adjacent test of that exact binding can use it to refine the live principal.
    fn adjacent_status(&self, test: Node<'a>, assignment: Node<'a>) -> Option<(Subject<'a>, bool)> {
        let s = self.src;
        let (name, negate) = if s.ty(test) == "UnaryOp" && s.ty(s.node(test, "op")?) == "Not" {
            (s.node(test, "operand")?, true)
        } else {
            (test, false)
        };
        let rhs = s.assigned_value(self.x, name)?;
        if s.parent(rhs) != Some(assignment) || s.ty(rhs) != "Attribute" {
            return None;
        }
        let (Subject::Principal, yes) = self.test(rhs)? else { return None };
        Some((Subject::Principal, yes != negate))
    }

    fn session_test_key(&self, n: Node<'a>) -> Option<&'a str> {
        let s = self.src;
        if s.ty(n) != "Call" || !s.list(n, "keywords").is_empty() {
            return None;
        }
        match s.list(n, "args").as_slice() {
            [_] => self.session_key(n, true),
            [_, default] if matches!(s.literal(*default), Some(Value::Null)) => {
                self.session_key(n, true)
            }
            _ => None,
        }
    }

    fn code(&self, n: Node<'a>) -> bool {
        let Some(v) = self.src.literal(n) else {
            return false;
        };
        matches!(v, Value::Int(s) if matches!(s.as_str(), "401" | "403"))
    }

    fn denial_call(&self, n: Node<'a>, allow_redirect: bool) -> bool {
        let s = self.src;
        if s.ty(n) != "Call" {
            return false;
        }
        let Some(func) = s.node(n, "func").and_then(|f| s.outside(self.x, f)) else {
            return false;
        };
        let args = s.list(n, "args");
        match func.as_str() {
            "flask.abort" | "flask.helpers.abort" | "werkzeug.exceptions.abort" => {
                matches!(args.as_slice(), [code, rest @ ..] if self.code(*code)
                    && rest.iter().all(|n| s.ty(*n) == "Constant"))
                    && self.constant_keywords(n)
            }
            "flask.redirect" | "flask.helpers.redirect" if allow_redirect => {
                matches!(args.as_slice(), [url] if s.ty(*url) == "Constant" || self.url_for(*url))
                    && s.list(n, "keywords").is_empty()
            }
            "flask.make_response" | "flask.helpers.make_response" if allow_redirect => {
                matches!(args.as_slice(), [_, code] if self.code(*code))
                    && s.list(n, "keywords").is_empty()
            }
            "flask.Response" | "flask.wrappers.Response" if allow_redirect => {
                matches!(args.as_slice(), [_, code] if self.code(*code))
                    || matches!(args.as_slice(), [] | [_])
                        && s.list(n, "keywords").into_iter().any(|kw| {
                            s.field(kw, "arg") == Some("status")
                                && s.node(kw, "value").is_some_and(|v| self.code(v))
                        })
            }
            _ => false,
        }
    }

    fn url_for(&self, n: Node<'a>) -> bool {
        let s = self.src;
        s.ty(n) == "Call"
            && s.node(n, "func")
                .and_then(|f| s.outside(self.x, f))
                .is_some_and(|f| matches!(f.as_str(), "flask.url_for" | "flask.helpers.url_for"))
            && s.list(n, "args").into_iter().all(|a| s.ty(a) == "Constant")
            && self.constant_keywords(n)
    }

    fn constant_keywords(&self, n: Node<'a>) -> bool {
        self.src.list(n, "keywords").into_iter().all(|kw| {
            self.src.field(kw, "arg").is_some()
                && self
                    .src
                    .node(kw, "value")
                    .and_then(|v| self.src.literal(v))
                    .is_some()
        })
    }

    fn denial(&self, n: Node<'a>) -> bool {
        let s = self.src;
        let value = match s.ty(n) {
            "Expr" | "Return" => s.node(n, "value"),
            "Raise" if s.node(n, "cause").is_none() => s.node(n, "exc"),
            _ => None,
        };
        let Some(value) = value else { return false };
        if self.denial_call(value, s.ty(n) == "Return") {
            return true;
        }
        if s.ty(n) == "Return" && s.ty(value) == "Tuple" {
            return matches!(s.list(value, "elts").as_slice(), [body, code]
                if s.ty(*body) != "Starred" && self.code(*code));
        }
        if s.ty(n) == "Raise"
            && s.ty(value) == "Call"
            && s.list(value, "args").iter().all(|n| s.ty(*n) == "Constant")
            && self.constant_keywords(value)
        {
            return s
                .node(value, "func")
                .and_then(|f| s.outside(self.x, f))
                .is_some_and(|f| {
                    matches!(
                        f.as_str(),
                        "werkzeug.exceptions.Unauthorized" | "werkzeug.exceptions.Forbidden"
                    )
                });
        }
        false
    }

    fn body(&mut self, function: Node<'a>, mut flow: Flow<'a>, mode: BodyMode) -> Option<Flow<'a>> {
        if self.active.len() >= 32 || !self.active.insert(function) {
            self.site(function, State::Unread, "recursive helper body");
            flow.uncertain = true;
            flow.present.clear();
            return Some(flow);
        }
        let mut returned = None;
        let continuing = self.block(&self.src.list(function, "body"), flow, mode, &mut returned);
        if mode == BodyMode::View && let Some(exit) = &continuing {
            self.absent_returns.extend(exit.tested_absent.iter().cloned().map(|s| (function, s)));
        }
        self.active.remove(&function);
        join(continuing, returned)
    }

    fn block(
        &mut self,
        block: &[Node<'a>],
        mut flow: Flow<'a>,
        mode: BodyMode,
        returned: &mut Option<Flow<'a>>,
    ) -> Option<Flow<'a>> {
        let s = self.src;
        for (index, &stmt) in block.iter().enumerate() {
            match s.ty(stmt) {
                "If" => {
                    let Some(test) = s.node(stmt, "test") else {
                        continue;
                    };
                    let yes = s.list(stmt, "body");
                    let no = s.list(stmt, "orelse");
                    if let Some(value) = crate::pysyn::control::constant_truth(s.tree(test), test.id) {
                        flow = self.block(if value { &yes } else { &no }, flow, mode, returned)?;
                        continue;
                    }
                    let mut affirmative = flow.clone();
                    let mut negative = flow.clone();
                    let condition = self.test(test).or_else(|| {
                        self.adjacent_status(test, *block.get(index.checked_sub(1)?)?)
                    });
                    if let Some((subject, present_on_yes)) = &condition {
                        if matches!(subject, Subject::Session(_)) {
                            self.note_session_read(test);
                        }
                        self.site(test, State::Safe, "identity condition");
                        let (present, absent) = if *present_on_yes {
                            (&mut affirmative, &mut negative)
                        } else {
                            (&mut negative, &mut affirmative)
                        };
                        // Session key presence alone cannot establish a truthy or non-null value.
                        if matches!(subject, Subject::Principal) && flow.present.contains(subject) {
                            flow = self.block(if *present_on_yes { &yes } else { &no }, flow, mode, returned)?;
                            continue;
                        }
                        present.present.insert(subject.clone());
                        present.tested_absent.remove(subject);
                        absent.tested_absent.insert(subject.clone());
                        absent.present.remove(subject);
                    } else {
                        let was_uncertain = flow.uncertain;
                        let start = self.sites.len();
                        flow.uncertain = true;
                        self.expression(test, &mut flow);
                        if flow.terminated {
                            return None;
                        }
                        if self.sites[start..].iter().any(|site| site.detail == "identity condition") {
                            self.site(test, State::Unread, "principal status condition");
                        }
                        flow.uncertain = was_uncertain
                            || self.sites[start..]
                                .iter()
                                .any(|site| site.state == State::Unread);
                        affirmative = flow.clone();
                        negative = flow;
                    }
                    let a = self.block(&yes, affirmative, mode, returned);
                    let b = self.block(&no, negative, mode, returned);
                    flow = join(a, b)?;
                }
                "Return" | "Raise" => {
                    let denial = self.denial(stmt);
                    let expression_sites = self.sites.len();
                    if let Some(value) = s.node(
                        stmt,
                        if s.ty(stmt) == "Return" {
                            "value"
                        } else {
                            "exc"
                        },
                    ) {
                        self.expression(value, &mut flow);
                    }
                    if flow.terminated {
                        return None;
                    }
                    if s.ty(stmt) == "Return" && mode == BodyMode::Helper {
                        if !s
                            .node(stmt, "value")
                            .is_some_and(|n| self.denial_call(n, false))
                        {
                            *returned = join(returned.take(), Some(flow));
                        }
                    } else if s.ty(stmt) == "Return" && mode == BodyMode::Hook {
                        let value = s.node(stmt, "value");
                        if value.is_none()
                            || matches!(value.and_then(|n| s.literal(n)), Some(Value::Null))
                        {
                            *returned = join(returned.take(), Some(flow));
                        } else if !denial {
                            self.site(stmt, State::Unread, "before-request response");
                            flow.uncertain = true;
                            flow.present.clear();
                            *returned = join(returned.take(), Some(flow));
                        }
                    } else if mode == BodyMode::View
                        && s.ty(stmt) == "Return"
                        && !denial
                        && !self.sites[expression_sites..].iter().any(|site| site.state == State::Unread)
                    {
                        self.absent_returns.extend(flow.tested_absent.into_iter().map(|s| (stmt, s)));
                    } else if s.ty(stmt) == "Raise" && !denial {
                        self.site(stmt, State::Unread, "unread exception exit");
                    }
                    return None;
                }
                "Expr" if self.denial(stmt) => {
                    self.expression(stmt, &mut flow);
                    return None;
                }
                "Pass" | "Global" | "Nonlocal" => {}
                "FunctionDef" | "AsyncFunctionDef" => {
                    // The body runs only when a call reaches this definition. Defaults
                    // and decoration execute here and need their own context.
                    for d in s.list(stmt, "decorator_list") {
                        self.expression(d, &mut flow);
                        self.site(d, State::Unread, "local function decorator");
                    }
                    if let Some(args) = s.node(stmt, "args") {
                        for d in s
                            .list(args, "defaults")
                            .into_iter()
                            .chain(s.list(args, "kw_defaults"))
                        {
                            self.expression(d, &mut flow);
                        }
                    }
                }
                "Assign" | "AnnAssign" => {
                    if let Some(value) = s.node(stmt, "value") {
                        if !self.is_session(value) && !self.is_user(value) {
                            let start = self.sites.len();
                            self.expression(value, &mut flow);
                            if self.sites[start..].iter().any(|site| site.detail == "identity condition") {
                                flow.status_assignments.insert(stmt);
                            }
                        } else if s
                            .list(stmt, "targets")
                            .into_iter()
                            .chain(s.node(stmt, "target"))
                            .any(|target| s.ty(target) != "Name")
                        {
                            self.site(value, State::Unread, "identity proxy assignment");
                            flow.uncertain = true;
                        } else if self.is_session(value) {
                            self.note_session_place(value);
                        }
                    }
                    for target in s
                        .list(stmt, "targets")
                        .into_iter()
                        .chain(s.node(stmt, "target"))
                    {
                        self.expression(target, &mut flow);
                    }
                }
                "AugAssign" => {
                    if let Some(target) = s.node(stmt, "target") {
                        if let Some(key) = self.session_key(target, false) {
                            self.note_session_read(target);
                            self.read(target, Subject::Session(key), &flow);
                        }
                    }
                    self.expression(stmt, &mut flow);
                }
                "For" | "AsyncFor" | "While" | "Try" | "TryStar" | "With" | "AsyncWith"
                | "Match" | "Assert" | "ClassDef" => {
                    self.site(stmt, State::Unread, "body control flow");
                    flow.present.clear();
                    flow.uncertain = true;
                    flow.acted = true;
                    self.expression(stmt, &mut flow);
                }
                _ => self.expression(stmt, &mut flow),
            }
            if flow.terminated {
                return None;
            }
        }
        Some(flow)
    }

    fn expression(&mut self, n: Node<'a>, flow: &mut Flow<'a>) {
        let s = self.src;
        if flow.terminated {
            return;
        }
        if s.ty(n) == "Attribute"
            && matches!(s.field(n, "attr"), Some("is_authenticated" | "is_anonymous"))
            && s.node(n, "value").is_some_and(|base| self.is_user(base))
        {
            self.site(n, State::Safe, "identity condition");
            return;
        }
        if s.ty(n) == "Name" && s.node(n, "ctx").is_some_and(|c| s.ty(c) == "Load")
            && s.binding(self.x, n).and_then(|id| self.x.by_id(id))
                .and_then(|b| self.x.s(b, "statement"))
                .and_then(|id| self.x.by_id(id)).and_then(|b| s.from_fact(self.x, b))
                .is_some_and(|assignment| flow.status_assignments.contains(&assignment))
        {
            self.site(n, State::Safe, "identity condition");
            // A compound assignment may also carry a proxy on another arm.
        }
        if s.ty(n) == "BoolOp" {
            let and = s.node(n, "op").is_some_and(|op| s.ty(op) == "And");
            let mut conditional = false;
            for value in s.list(n, "values") {
                if conditional {
                    let mut branch = flow.clone();
                    branch.uncertain = true;
                    self.expression(value, &mut branch);
                    flow.present.retain(|p| branch.present.contains(p));
                    flow.uncertain |= branch.acted;
                } else {
                    self.expression(value, flow);
                    if flow.terminated {
                        break;
                    }
                }
                match crate::pysyn::control::constant_truth(s.tree(value), value.id) {
                    Some(truth) if truth != and => break,
                    Some(_) => {}
                    None => conditional = true,
                }
            }
            return;
        }
        if s.ty(n) == "IfExp" && let Some(test) = s.node(n, "test")
            && let Some(truth) = crate::pysyn::control::constant_truth(s.tree(test), test.id)
            && let Some(value) = s.node(n, if truth { "body" } else { "orelse" }) {
            self.expression(value, flow);
            return;
        }
        if matches!(
            s.ty(n),
            "IfExp" | "ListComp" | "SetComp" | "DictComp" | "GeneratorExp" | "Lambda"
        ) {
            let mut branch = flow.clone();
            branch.uncertain = true;
            for child in s.children(n) {
                self.expression(child, &mut branch);
            }
            flow.acted |= branch.acted;
            flow.uncertain |= branch.acted;
            flow.present.retain(|p| branch.present.contains(p));
            return;
        }

        if self.is_session(n) {
            // Only a direct subscription or an inspected session method handles its own receiver.
            let explained = s.parent(n).is_some_and(|p| {
                s.node(p, "value") == Some(n)
                    && (s.ty(p) == "Subscript"
                        || (s.ty(p) == "Attribute"
                            && s.parent(p).is_some_and(|c| s.node(c, "func") == Some(p))))
            });
            if !explained {
                self.site(n, State::Unread, "use of the whole session");
                flow.uncertain = true;
            }
            return;
        }
        if let Some(key) = self.session_key(n, true) {
            self.note_session_read(n);
            self.read(n, Subject::Session(key), flow);
        } else if self.is_user(n) {
            self.read(n, Subject::Principal, flow);
            return;
        } else if (s.ty(n) == "Name" && s.node(n, "ctx").is_some_and(|c| s.ty(c) == "Load")
            || s.ty(n) == "Attribute")
            && s.possible_alias(self.x, n)
        {
            self.site(n, State::Unread, "identity proxy alias binding");
            flow.uncertain = true;
            return;
        } else if s.ty(n) == "Subscript"
            && s.node(n, "value").is_some_and(|v| self.is_session(v))
            && s.node(n, "slice")
                .is_some_and(|key| s.text_constant(self.x, key).is_none())
        {
            self.site(n, State::Unread, "computed session key");
            flow.uncertain = true;
        }

        if s.ty(n) == "Subscript"
            && s.node(n, "ctx")
                .is_some_and(|c| matches!(s.ty(c), "Store" | "Del"))
            && let Some(key) = self.session_key(n, false)
        {
            let key = Subject::Session(key);
            flow.present.remove(&key);
            flow.acted = true;
        }

        for child in s.children(n) {
            self.expression(child, flow);
        }
        if s.ty(n) == "Call" {
            self.call(n, flow);
        }
    }

    fn call(&mut self, n: Node<'a>, flow: &mut Flow<'a>) {
        let s = self.src;
        let Some(func) = s.node(n, "func") else {
            return;
        };
        if flow.terminated || self.session_key(n, true).is_some() {
            return;
        }
        if s.node(func, "value").is_some_and(|v| self.is_session(v)) {
            let literal_key = s
                .list(n, "args")
                .first()
                .and_then(|k| s.text_constant(self.x, *k));
            if s.field(func, "attr") == Some("get") && literal_key.is_some() {
                return;
            }
            flow.present.retain(|p| matches!(p, Subject::Principal));
            flow.acted = true;
            flow.uncertain = true;
            self.site(n, State::Unread, "session operation");
            return;
        }
        if let Some(helper) = s.helper(self.x, func)
            && s.list(helper, "decorator_list").is_empty()
            && !s
                .tree(helper)
                .walk(helper.id)
                .into_iter()
                .any(|id| matches!(s.tree(helper).ty(id), "Yield" | "YieldFrom"))
        {
            if let Some(continued) = self.body(helper, flow.clone(), BodyMode::Helper) {
                *flow = continued;
            } else {
                flow.terminated = true;
            }
        } else if s.outside(self.x, func).is_some_and(|q| {
            matches!(
                q.as_str(),
                "flask_login.logout_user" | "flask_login.utils.logout_user"
            )
        }) {
            for subject in [Subject::Principal, Subject::Session("_user_id")] {
                flow.present.remove(&subject);
            }
        } else if self.denial_call(n, false) {
            flow.terminated = true;
        } else if self.denial_call(n, true) || self.known_call(func) {
            return;
        } else {
            flow.present.clear();
            flow.uncertain = true;
            self.site(n, State::Unread, "helper body");
        }
        flow.acted = true;
    }

    fn known_call(&self, func: Node<'a>) -> bool {
        let s = self.src;
        let binding_target = s.sites.get(&func).and_then(|site| self.x.s(site, "target"));
        if binding_target == Some("builtin_name") {
            return matches!(
                s.field(func, "id"),
                Some("bool" | "dict" | "int" | "len" | "list" | "print" | "repr" | "str" | "tuple")
            );
        }
        s.outside(self.x, func).is_some_and(|q| {
            matches!(
                q.as_str(),
                "flask.abort"
                    | "flask.helpers.abort"
                    | "flask.redirect"
                    | "flask.helpers.redirect"
                    | "flask.jsonify"
                    | "flask.json.jsonify"
                    | "flask.render_template"
                    | "flask.templating.render_template"
                    | "flask.make_response"
                    | "flask.helpers.make_response"
                    | "flask.Response"
                    | "flask.wrappers.Response"
                    | "flask.url_for"
                    | "flask.helpers.url_for"
                    | "flask_login.login_user"
                    | "flask_login.utils.login_user"
                    | "werkzeug.exceptions.abort"
                    | "werkzeug.exceptions.Unauthorized"
                    | "werkzeug.exceptions.Forbidden"
            )
        })
    }
}

fn application_receiver<'a>(
    src: &Sources<'a>,
    x: &Facts<'a>,
    receiver: Node<'a>,
    application: (&str, &str),
) -> bool {
    (src.ty(receiver) == "Name" && src.binding(x, receiver) == Some(application.0))
        || src
            .qualified(x, receiver, "attribute_or_submodule")
            .or_else(|| src.qualified(x, receiver, "module_in_input"))
            .is_some_and(|name| name == application.1)
}

fn binding_index<'a>(given: &Handed<'a>, x: &Facts<'a>) -> Result<Sources<'a>, Stop> {
    let p = input(given.input)?;
    let mut src = Sources::default();
    for (path, id) in p.loaded.view.trees.iter() {
        let Some(tree) = p.loaded.arenas.get(id) else {
            continue;
        };
        src.trees.insert(path, tree);
        for (raw, index) in node_index::number(tree).ok_or(Stop)? {
            src.nodes
                .entry(path)
                .or_default()
                .insert(i64::from(index), NodeId(raw));
        }
    }
    let sites: BTreeMap<_, _> = x
        .of("syn.binding_site")
        .iter()
        .filter_map(|(_, site)| Some((x.s(site, "reference")?, *site)))
        .collect();
    for (id, fact) in x.of("syn.reference") {
        if let (Some(mut n), Some(site)) = (src.from_fact(x, fact), sites.get(id.as_str())) {
            if src.ty(n) == "Subscript" {
                let Some(base) = src.node(n, "value") else {
                    continue;
                };
                n = base;
            }
            if let Some(root) = src.root(n) {
                src.sites.insert(root, *site);
            }
        }
    }
    Ok(src)
}

fn source_index<'a>(given: &Handed<'a>, x: &Facts<'a>) -> Result<Sources<'a>, Stop> {
    let mut src = binding_index(given, x)?;
    let modules: BTreeMap<_, _> = x
        .of("pysyn.module_name")
        .iter()
        .filter_map(|(_, f)| Some((x.s(f, "path")?, x.s(f, "module")?)))
        .collect();
    let assignments: Vec<_> = x
        .of("syn.binding")
        .iter()
        .filter_map(|(_, b)| {
            let scope = x.s(b, "scope")?;
            let name = x.s(b, "name")?;
            let stmt = src.from_fact(x, x.by_id(x.s(b, "statement")?)?)?;
            if !matches!(src.ty(stmt), "Assign" | "AnnAssign") {
                return None;
            }
            let value = src.node(stmt, "value")?;
            let module = x
                .by_id(scope)
                .filter(|s| x.s(s, "scope_kind") == Some("module"))
                .and_then(|_| modules.get(stmt.path))
                .copied();
            Some((scope, name, value, module))
        })
        .collect();
    loop {
        let found: Vec<_> = assignments
            .iter()
            .filter(|(scope, name, value, _)| {
                !src.possible_aliases.contains(&(*scope, *name))
                    && src.carries_proxy(x, *value)
            })
            .collect();
        if found.is_empty() {
            break;
        }
        for (scope, name, _, module) in found {
            src.possible_aliases.insert((*scope, *name));
            if let Some(module) = module {
                src.exported_aliases.insert(format!("{module}.{name}"));
            }
        }
    }
    for (_, def) in x.of("syn.definition") {
        let Some(n) = src.from_fact(x, def) else {
            continue;
        };
        if src.ty(n) != "FunctionDef" {
            continue;
        }
        let Some(scope) = x.s(def, "bound_in") else {
            continue;
        };
        let Some(name) = x.s(def, "name") else {
            continue;
        };
        if x.by_id(scope)
            .is_some_and(|s| x.s(s, "scope_kind") == Some("module"))
            && x.of("syn.binding_count").iter().any(|(_, c)| {
                x.s(c, "scope") == Some(scope)
                    && x.s(c, "name") == Some(name)
                    && x.i(c, "count") == Some(1)
            })
            && let Some(module) = modules.get(n.path)
        {
            src.names.entry((module, name)).or_default().push(n);
        }
    }
    Ok(src)
}

fn listing_gap<'a>(x: &Facts<'a>) -> Option<&'a str> {
    let mut gap = None;
    for (_, g) in x.of("syn.gap") {
        if x.s(g, "withholds_kind") != Some(ROUTE) {
            continue;
        }
        let reason = match x.s(g, "construct")? {
            "flask.app_objects_absent" => "route listing is missing an application declaration",
            "flask.app_objects_not_of_type" | "flask.app_objects_several" => {
                "application declaration is unread"
            }
            // A partial factory walk leaves the set of routed principal reads open.
            "flask.factory_declared"
            | "flask.factory_sensitive_config_write"
            | "flask.factory_statement_outside_list"
            | "flask.factory_required_param_unbound"
            | "flask.factory_unadmitted_route_or_bp_arg" => "application factory is unread",
            "flask.module_not_found" => "application module is missing",
            "flask.binding_not_one" | "flask.constructor_not_read" => {
                "application binding is unread"
            }
            "flask.registration_unread" | "flask.route_twice" | "flask.route_over_length" => {
                "route registration is unread"
            }
            "flask.syntax_gap" => "Python syntax facts are unread",
            "flask.static_rule_unknown" => "Flask static route is unread",
            "flask.file_refused"
            | "flask.file_not_decoded"
            | "flask.file_in_no_root"
            | "flask.file_over_bound" => "Python source is unread",
            "flask.application_use_unread"
            | "flask.app_construction_unread"
            | "flask.app_object_undeclared" => "application use is unread",
            "flask.listing_not_closed" => {
                // The per-route reach opener is interpreted with the exact view below.
                if x.s(g, "withholds_field") != Some("footing_reach") {
                    gap = Some("route listing is unread");
                }
                continue;
            }
            _ => continue,
        };
        return Some(reason);
    }
    gap
}

fn recognized_loader<'a>(
    src: &Sources<'a>,
    x: &Facts<'a>,
    decorator: Node<'a>,
    application: Option<(&str, &str)>,
) -> bool {
    if src.ty(decorator) != "Attribute"
        || !matches!(
            src.field(decorator, "attr"),
            Some("user_loader" | "request_loader")
        )
    {
        return false;
    }
    let Some(value) = src.node(decorator, "value") else {
        return false;
    };
    let Some(app) = application else { return false };
    let Some((manager, constructor)) = login_manager(src, x, value) else {
        return false;
    };
    manager_attached(src, x, manager, constructor, app)
}

fn login_manager<'a>(
    src: &Sources<'a>,
    x: &Facts<'a>,
    receiver: Node<'a>,
) -> Option<(&'a str, Node<'a>)> {
    if src.ty(receiver) != "Name" {
        return None;
    }
    let id = src.binding(x, receiver)?;
    let binding = x.by_id(id)?;
    let stmt = src.from_fact(x, x.by_id(x.s(binding, "statement")?)?)?;
    let call = src.node(stmt, "value").filter(|n| src.ty(*n) == "Call")?;
    let constructor = src.outside(x, src.node(call, "func")?)?;
    matches!(
        constructor.as_str(),
        "flask_login.LoginManager" | "flask_login.login_manager.LoginManager"
    )
    .then_some((id, call))
}

fn manager_attached<'a>(
    src: &Sources<'a>,
    x: &Facts<'a>,
    manager: &'a str,
    constructor: Node<'a>,
    application: (&str, &str),
) -> bool {
    let on_application = |call| {
        src.list(call, "args")
            .first()
            .is_some_and(|arg| application_receiver(src, x, *arg, application))
    };
    let on_module = |n: Node<'a>| {
        let tree = src.tree(n);
        tree.parent(n.id)
            .and_then(|parent| tree.parent(parent))
            .is_some_and(|body| tree.ty(body) == "Module")
    };
    if on_module(constructor) && on_application(constructor) {
        return true;
    }
    x.of("syn.call").iter().any(|(_, c)| {
        let Some(call) = src.from_fact(x, c) else {
            return false;
        };
        let Some(callee) = src.node(call, "func") else {
            return false;
        };
        on_module(call)
            && src.field(callee, "attr") == Some("init_app")
            && src.node(callee, "value").and_then(|n| src.binding(x, n)) == Some(manager)
            && on_application(call)
    })
}

#[derive(Clone, Copy)]
enum StockGuard {
    Effective,
    Bypassed,
    Unread,
}

fn guard_member_written(context: Option<&str>, member: Option<&str>) -> bool {
    context != Some("load")
        && matches!(
            member,
            Some(
                "current_user"
                    | "is_authenticated"
                    | "is_anonymous"
                    | "login_required"
                    | "anonymous_user"
                    | "_login_disabled"
                    | "_get_user"
            )
        )
}

#[cfg(test)]
mod guard_member_tests {
    use super::guard_member_written;

    #[test]
    fn legacy_member_fact_disqualifies_the_guard_only_on_possible_writes() {
        assert!(guard_member_written(Some("store"), Some("_login_disabled")));
        assert!(guard_member_written(None, Some("_login_disabled")));
        assert!(!guard_member_written(Some("load"), Some("_login_disabled")));
        assert!(!guard_member_written(Some("store"), Some("page_title")));
    }
}

fn stock_guard<'a>(
    src: &Sources<'a>,
    x: &Facts<'a>,
    application: Option<(&str, &str)>,
) -> StockGuard {
    let config_unclear = src.trees.iter().any(|(&path, tree)| {
        src.nodes.get(path).is_some_and(|nodes| {
            nodes.values().any(|&id| {
                let node = Node { path, id };
                if tree.ty(id) != "Attribute" || src.field(node, "attr") != Some("config") {
                    return false;
                }
                let Some(receiver) = src.node(node, "value") else {
                    return false;
                };
                let selected_app =
                    application.is_some_and(|app| application_receiver(src, x, receiver, app));
                let current_app = src.outside(x, receiver).is_some_and(|name| {
                    matches!(
                        name.as_str(),
                        "flask.current_app" | "flask.globals.current_app"
                    )
                });
                if !selected_app && !current_app {
                    return false;
                }
                match src.parent(node) {
                    Some(parent) if src.node(parent, "value") == Some(node) => {
                        match src.ty(parent) {
                            "Subscript" => {
                                src.node(parent, "ctx").is_some_and(|c| src.ty(c) != "Load")
                                    && src
                                        .node(parent, "slice")
                                        .and_then(|n| src.literal(n))
                                        .and_then(Value::as_str)
                                        .is_none()
                            }
                            "Attribute" => !matches!(
                                src.field(parent, "attr"),
                                Some("get" | "items" | "keys" | "values" | "copy")
                            ),
                            _ => true,
                        }
                    }
                    _ => true,
                }
            })
        })
    });
    if config_unclear {
        return StockGuard::Unread;
    }
    let patch = x.of("syn.reference").iter().any(|(_, r)| {
        let last = x.s(r, "last");
        let writes = x.s(r, "context") != Some("load");
        let resolved = src.from_fact(x, r).and_then(|n| src.outside(x, n));
        let exempt = resolved.as_deref().is_some_and(|q| {
            [
                "flask_login.config.EXEMPT_METHODS",
                "flask_login.utils.EXEMPT_METHODS",
            ]
            .iter()
            .any(|base| {
                q == *base
                    || q.strip_prefix(*base)
                        .is_some_and(|tail| tail.starts_with('.'))
            })
        });
        let config_escape = src.from_fact(x, r).is_some_and(|n| {
            let base = if src.ty(n) == "Subscript" {
                src.node(n, "value")
            } else {
                Some(n)
            };
            let Some(config) = base.filter(|c| src.field(*c, "attr") == Some("config")) else {
                return false;
            };
            if src.ty(n) == "Subscript" {
                return writes
                    && src
                        .node(n, "slice")
                        .and_then(|k| src.literal(k))
                        .and_then(Value::as_str)
                        .is_none();
            }
            !src.parent(config).is_some_and(|p| {
                (src.ty(p) == "Attribute" || src.ty(p) == "Subscript")
                    && src.node(p, "value") == Some(config)
            })
        });
        exempt
            || config_escape
            || matches!(last, Some("EXEMPT_METHODS"))
            || (x
                .s(r, "dotted")
                .is_some_and(|name| name.contains(".config."))
                && matches!(
                    last,
                    Some(
                        "from_envvar"
                            | "from_file"
                            | "from_object"
                            | "from_prefixed_env"
                            | "from_mapping"
                            | "update"
                            | "setdefault"
                            | "clear"
                            | "pop"
                            | "__setitem__"
                    )
                ))
            || guard_member_written(x.s(r, "context"), last)
    }) || x
        .of("syn.literal")
        .iter()
        .any(|(_, l)| x.s(l, "value_str") == Some("EXEMPT_METHODS"));
    if patch {
        return StockGuard::Unread;
    }
    let mut writes = x.of("syn.reference").iter().filter(|(_, r)| {
        x.s(r, "context") == Some("store") && x.s(r, "key_str") == Some("LOGIN_DISABLED")
    });
    if let (Some((_, first)), None) = (writes.next(), writes.next())
        && let Some(app) = application
        && let Some(store) = src.from_fact(x, first)
        && let Some(config) = src.node(store, "value")
        && src.field(config, "attr") == Some("config")
        && src
            .node(config, "value")
            .is_some_and(|r| application_receiver(src, x, r, app))
        && let Some(parent) = src.tree(store).parent(store.id)
    {
        let stmt = Node {
            id: parent,
            ..store
        };
        if src.ty(stmt) == "Assign"
            && src
                .tree(stmt)
                .parent(stmt.id)
                .is_some_and(|module| src.tree(stmt).ty(module) == "Module")
            && let Some(value) = src.node(stmt, "value").and_then(|v| src.literal(v))
        {
            return match value {
                Value::Bool(true) => StockGuard::Bypassed,
                Value::Bool(false) => StockGuard::Effective,
                _ => StockGuard::Unread,
            };
        }
    }
    if x.of("syn.reference")
        .iter()
        .any(|(_, r)| x.s(r, "last") == Some("LOGIN_DISABLED"))
        || x.of("syn.literal")
            .iter()
            .any(|(_, l)| x.s(l, "value_str") == Some("LOGIN_DISABLED"))
    {
        StockGuard::Unread
    } else {
        StockGuard::Effective
    }
}

fn word(text: &str) -> Value {
    Value::Str(text.to_string())
}

fn number(value: i64) -> Value {
    Value::Int(value.to_string())
}

/// The registration is first. The outside decorators wrap the stock guard,
/// which in turn directly wraps a synchronous view with one bound read.
fn external_view_wrappers<'a, 'd>(
    src: &Sources<'a>,
    x: &Facts<'a>,
    function: Node<'a>,
    decorators: &'d [Node<'a>],
) -> Option<&'d [Node<'a>]> {
    let [_, wrappers @ .., guard] = decorators else {
        return None;
    };
    if src.ty(function) != "FunctionDef"
        || wrappers.is_empty()
        || !matches!(
            src.bare_outside_import(x, *guard),
            Some("flask_login.login_required" | "flask_login.utils.login_required")
        )
    {
        return None;
    }
    let body = src.list(function, "body");
    let ret = match body.as_slice() {
        [ret] => ret,
        [doc, ret] if src.ty(*doc) == "Expr"
            && src.node(*doc, "value").is_some_and(|v| matches!(src.literal(v), Some(Value::Str(_)))) => ret,
        _ => return None,
    };
    let value = src.node(*ret, "value")?;
    let base = src.node(value, "value")?;
    if src.ty(*ret) != "Return"
        || src.ty(value) != "Attribute"
        || matches!(src.field(value, "attr"), None | Some("is_anonymous" | "is_authenticated"))
        || !matches!(
            src.bare_outside_import(x, base),
            Some("flask_login.current_user" | "flask_login.utils.current_user")
        )
    {
        return None;
    }
    wrappers
        .iter()
        .all(|&wrapper| {
            src.bare_outside_import(x, wrapper)
                .and_then(|name| name.split_once('.'))
                .is_some_and(|(package, _)| !matches!(package, "flask" | "flask_login" | "werkzeug"))
                && src.tree(wrapper).pos(wrapper.id).is_some_and(|[line, _, _, _]| line > 0)
        })
        .then_some(wrappers)
}

pub(super) fn make(given: &Handed) -> Returned {
    super::with_factory_condition(given, read(given), "flask.principal_read_assumption")
}

fn read(given: &Handed) -> Returned {
    let p = input(given.input)?;
    let x = Facts::from_handed(given)?;
    if x.knows(SUMMARY, &["doc"]).is_err() {
        return Ok(Vec::new());
    }
    let src = source_index(given, &x)?;
    let decl = declaration(p)?;
    let mut keys: BTreeSet<&str> = ["user_id", "_user_id"].into();
    let mut gap = listing_gap(&x);
    match json::get(&decl, "session_identity_key") {
        Some(Value::Str(key)) => {
            keys.insert(key);
        }
        Some(Value::Null) | None => {}
        _ => {
            gap.get_or_insert("session identity declaration is unread");
        }
    }
    let listing = route::principal_listing(given)?;
    let application = listing
        .application
        .as_ref()
        .map(|(binding, name)| (binding.as_str(), name.as_str()));
    let stock_guard = stock_guard(&src, &x, application);
    let may_assume_wrapper = application.is_some()
        && matches!(stock_guard, StockGuard::Effective)
        && x.knows(ASSUMPTION, &["shape", "path", "line", "on_kind", "on"]).is_ok()
        && x.of("pysyn.pinned_package").iter().any(|(_, package)| {
            package.status == Status::Known
                && x.s(package, "package") == Some("flask-login")
                && x.s(package, "release") == Some("0.6.3")
        });
    let mut all_sites = Vec::new();
    let mut wrapper_sites = Vec::new();
    let mut reading = BTreeSet::new();
    let mut hook_conditions = BTreeSet::new();
    let locate = |path: &str, index: i64| {
        let (path, nodes) = src.nodes.get_key_value(path)?;
        Some(Node {
            path,
            id: *nodes.get(&index)?,
        })
    };
    for (_, route) in x.of(ROUTE) {
        let Some(at) = x.s(route, "at") else { continue };
        if x.s(route, "listed") != Some("closed") {
            gap.get_or_insert("route listing is unread");
        }
        let hooks = listing.hooks.get(at).map(Vec::as_slice).unwrap_or_default();
        let hooks_unread = listing.hooks_unread || listing.unread_hook_routes.contains(at);
        let reg = match x.s(route, "view_form") {
            Some("release") => None,
            Some("repository") => {
                let Some(reg) = listing.views.get(at) else {
                    gap.get_or_insert("registered view is unread");
                    continue;
                };
                Some(reg)
            }
            _ => {
                gap.get_or_insert("route body is unread");
                continue;
            }
        };
        let Some((method, _)) = at.split_once(' ') else {
            continue;
        };
        let anchor = if let Some(reg) = reg {
            locate(&reg.path, reg.node)
        } else {
            hooks.first().and_then(|(path, node)| locate(path, *node))
        };
        let Some(function) = anchor else {
            if reg.is_some() {
                gap.get_or_insert("registered view body is unread");
            } else if hooks_unread {
                gap.get_or_insert("before-request hook registration");
            }
            continue;
        };
        let Some(view) = src.field(function, "name") else {
            continue;
        };
        let mut reader = Reader {
            x: &x,
            src: &src,
            keys: &keys,
            at,
            view,
            active: BTreeSet::new(),
            read_session_places: BTreeSet::new(),
            credential_probes: listing.credential_probes.get(at).into_iter().flatten()
                .filter_map(|(path, node)| locate(path, *node)).collect(),
            sites: Vec::new(),
            subjects_read: BTreeSet::new(),
            absent_returns: Vec::new(),
        };

        let mut entry = Flow::default();
        if hooks_unread {
            reader.site(function, State::Unread, "before-request hook registration");
            entry.uncertain = true;
        }
        if x.s(route, "signals") == Some("some") {
            reader.site(function, State::Unread, "request signal");
            entry.uncertain = true;
        }
        let mut continuing = Some(entry);
        for (path, node) in hooks {
            let Some(flow) = continuing.take() else {
                break;
            };
            let Some(hook) = locate(path, *node) else {
                reader.site(function, State::Unread, "before-request hook body");
                continuing = Some(Flow {
                    uncertain: true,
                    ..Flow::default()
                });
                continue;
            };
            reader.view = src.field(hook, "name").unwrap_or(view);
            let start = reader.sites.len();
            continuing = reader.body(hook, flow, BodyMode::Hook);
            let sites = &reader.sites[start..];
            if sites
                .iter()
                .any(|s| matches!(s.detail, "principal read" | "session identity read"))
            {
                reading.insert(hook);
            } else if sites.iter().any(|s| s.detail == "identity condition") {
                hook_conditions.insert(hook);
            }
        }
        let view_start = reader.sites.len();
        if let (Some(reg), Some(mut entry)) = (reg, continuing) {
            reader.view = view;
            let decorators = src.list(function, "decorator_list");
            let external = if may_assume_wrapper
                && !entry.uncertain
                && hooks.is_empty()
                && method != "OPTIONS"
                && x.s(route, "listed") == Some("closed")
                && x.s(route, "signals") == Some("none")
                && x.b(route, "session_interface_stored") == Some(false)
                && reg.registration == 0
                && matches!(reg.registration_indices.as_slice(), [0])
            {
                external_view_wrappers(&src, &x, function, &decorators).unwrap_or(&[])
            } else {
                &[]
            };
            for (index, &d) in decorators.iter().enumerate() {
                let index = index as i64;
                if reg.registration_indices.contains(&index) {
                    continue;
                }
                if external.contains(&d) {
                    // Keep uncertainty for any read the independently read guard does not protect.
                    entry.uncertain = true;
                    continue;
                }
                if recognized_loader(&src, &x, d, application) {
                    // A loader registration returns the callback itself. Independent
                    // HTTP dispatch to the same callable does not invoke it as a loader.
                    continue;
                }
                if src.outside(&x, d).is_some_and(|q| {
                    matches!(
                        q.as_str(),
                        "flask_login.login_required"
                            | "flask_login.utils.login_required"
                            | "flask_login.fresh_login_required"
                            | "flask_login.utils.fresh_login_required"
                    )
                }) {
                    if index > reg.registration && method != "OPTIONS" {
                        match stock_guard {
                            StockGuard::Effective => {
                                entry.present.insert(Subject::Principal);
                            }
                            StockGuard::Bypassed => {}
                            StockGuard::Unread => {
                                reader.site(d, State::Unread, "Flask-Login guard configuration");
                                entry.uncertain = true;
                            }
                        }
                    }
                    continue;
                }
                if index > reg.registration && x.b(route, "decorator_guard") == Some(true) {
                    let guard = src.field(d, "id").and_then(|name| {
                        super::made_guard_tests(p)?
                            .into_iter()
                            .find(|g| g.0 == name)
                    });
                    if let Some((_, Some(key), Some(requires))) = guard
                        && requires == "credential_key_present"
                        && let Some(key) = keys.get(key.as_str())
                    {
                        entry.present.insert(Subject::Session(key));
                        continue;
                    }
                }
                reader.site(d, State::Unread, "view decorator");
                entry.uncertain = true;
            }
            reader.subjects_read.clear();
            reader.body(function, entry, BodyMode::View);
            for (exit, subject) in std::mem::take(&mut reader.absent_returns) {
                if reader.subjects_read.contains(&subject) {
                    reader.site(exit, State::Unread, "absent principal response");
                }
            }
            let wrapper_start = reader.sites.len();
            let subject_safe = reader.subjects_read.contains(&Subject::Principal)
                && reader.sites[view_start..].iter().all(|site| site.state == State::Safe);
            for &wrapper in external {
                reader.site(wrapper, State::Unread, "view decorator");
            }
            if subject_safe {
                wrapper_sites.extend(reader.sites.drain(wrapper_start..));
            }
        }
        if x.s(route, "reach_opener")
            .is_some_and(|opener| !opener.is_empty() && !reader.explains_opener(opener))
        {
            gap.get_or_insert("route listing is unread");
        }
        if reader.sites[view_start..].iter().any(|s| {
            matches!(
                s.detail,
                "principal read" | "session identity read" | "identity condition"
            )
        }) {
            reading.insert(function);
        }
        all_sites.extend(reader.sites);
    }
    if reading.is_empty() {
        reading.extend(hook_conditions);
    }
    let assumptions: BTreeSet<_> = if gap.is_none()
        && !reading.is_empty()
        && all_sites.iter().all(|site| site.state == State::Safe)
    {
        wrapper_sites.into_iter().map(|site| (site.path, site.line)).collect()
    } else {
        all_sites.extend(wrapper_sites);
        BTreeSet::new()
    };

    all_sites.sort_by(|a, b| {
        (a.at, a.path, a.line, a.col, a.state).cmp(&(b.at, b.path, b.line, b.col, b.state))
    });
    all_sites.dedup_by(|next, first| {
        if (next.at, next.path, next.line, next.col)
            != (first.at, first.path, first.line, first.col)
        {
            return false;
        }
        if next.state > first.state {
            first.state = next.state;
            first.detail = next.detail;
        }
        true
    });
    let violation = all_sites.iter().find(|s| s.state == State::Unguarded);
    let unread = all_sites.iter().find(|s| s.state == State::Unread);
    let representative = violation.or(unread).or(all_sites.first());
    let stopping_gap = match (gap, unread) {
        (None | Some("route listing is unread" | "application use is unread"), Some(site)) => {
            Some(site.detail)
        }
        (gap, _) => gap,
    };
    let mut drafts = vec![Draft {
        kind: SUMMARY,
        values: vec![
            ("doc", word("app")),
            ("count", number(reading.len() as i64)),
            ("gap", word(stopping_gap.unwrap_or(""))),
            ("absence_reaches_read", Value::Bool(violation.is_some())),
            ("path", representative.map_or(Value::Null, |s| word(s.path))),
            (
                "line",
                representative.map_or(Value::Null, |s| number(s.line)),
            ),
            ("route", representative.map_or(Value::Null, |s| word(s.at))),
            ("view", representative.map_or(Value::Null, |s| word(s.view))),
        ],
    }];
    for s in all_sites {
        drafts.push(Draft {
            kind: SITE,
            values: vec![
                ("at", word(s.at)),
                ("path", word(s.path)),
                ("line", number(s.line)),
                ("col", number(s.col)),
                ("state", word(s.state.word())),
                ("detail", word(s.detail)),
            ],
        });
    }
    if !assumptions.is_empty() {
        let on = fact_id(given.kinds, SUMMARY, &[word("app")])?;
        for (path, line) in assumptions {
            drafts.push(Draft {
                kind: ASSUMPTION,
                values: vec![
                    ("shape", word("external view wrapper")),
                    ("path", word(path)),
                    ("line", number(line)),
                    ("on_kind", word(SUMMARY)),
                    ("on", word(&on)),
                ],
            });
        }
    }
    finish(given.kinds, drafts)
}

#[cfg(test)]
mod tests {
    use super::{Flow, Subject, join};

    #[test]
    fn presence_must_survive_every_continuing_arm() {
        let mut authenticated = Flow::default();
        authenticated.present.insert(Subject::Principal);
        let one_arm = join(Some(authenticated.clone()), Some(Flow::default())).unwrap();
        assert!(!one_arm.present.contains(&Subject::Principal));

        let absent_exits = join(Some(authenticated), None).unwrap();
        assert!(absent_exits.present.contains(&Subject::Principal));
    }

    #[test]
    fn merging_preserves_actions_and_unread_paths() {
        let action = Flow {
            acted: true,
            ..Flow::default()
        };
        let unknown = Flow {
            uncertain: true,
            ..Flow::default()
        };
        let merged = join(Some(action), Some(unknown)).unwrap();
        assert!(merged.acted);
        assert!(merged.uncertain);
    }
}


#[cfg(test)]
mod verified_credential_probe_tests {
    use super::read_state;

    #[test]
    fn a_saved_credential_probe_does_not_disprove_absent_principal_protection() {
        assert!(read_state(false, false, true) == super::State::Unread);
        assert!(read_state(false, false, false) == super::State::Unguarded);
        assert!(read_state(true, false, true) == super::State::Safe);
    }
}
