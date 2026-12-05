//! Read a closed leading session denial. The positive leaf must end in Flask's abort.
use super::{Ctx, Made, Value};
use crate::trunk::step::PyInput;
use crate::k2::{NodeId, Tree};
use std::collections::BTreeMap;

pub(super) struct Gate {
    pub(super) key: String,
    pub(super) path: String,
    pub(super) start: (i64, i64),
    pub(super) end: (i64, i64),
    pub(super) exempt_endpoints: Vec<String>,
    pub(super) endpoint_reference: Option<(i64, i64)>,
    pub(super) credential_probe_node: i64,
    pub(super) checked_related: Vec<[i64; 4]>,
}

struct Read<'a, 'b> {
    cx: &'a Ctx<'b>,
    path: &'a str,
    tree: &'a Tree,
    index: BTreeMap<u32, u32>,
}

impl<'a> Read<'a, '_> {
    fn name(&self, node: NodeId) -> Option<&'a str> {
        (self.tree.ty(node) == "Name").then(|| self.tree.str_of(node, "id")).flatten()
    }

    fn text(&self, node: NodeId) -> Option<&'a str> {
        (self.tree.ty(node) == "Constant").then(|| self.tree.str_of(node, "value")).flatten()
    }

    fn reference(&self, node: NodeId) -> Option<(&str, &Made)> {
        let number = i64::from(*self.index.get(&node.0)?);
        let x = &self.cx.x;
        let mut rows = x.of("syn.reference").iter()
            .filter(|(_, r)| x.s(r, "path") == Some(self.path) && x.i(r, "node") == Some(number));
        let (rid, reference) = rows.next()?;
        rows.next().is_none().then_some((rid.as_str(), *reference))
    }

    fn local_binding(&self, node: NodeId) -> Option<&Made> {
        let x = &self.cx.x;
        let (rid, _) = self.reference(node)?;
        let site = self.cx.site(rid)?;
        if x.s(site, "target") != Some("binding_in_input") {
            return None;
        }
        let binding = x.by_id(x.s(site, "site")?)?;
        let scope = x.s(binding, "scope")?;
        let name = x.s(binding, "name")?;
        (x.s(binding, "path") == Some(self.path) && self.cx.binding_count(scope, name) == Some(1)
            && !self.cx.written_through_module(scope, name)
            && x.by_id(scope).is_some_and(|s| x.s(s, "scope_kind") == Some("module")))
            .then_some(binding)
    }

    fn node_at(&self, node: i64) -> Option<NodeId> {
        self.index.iter().find(|(_, index)| i64::from(**index) == node).map(|(id, _)| NodeId(*id))
    }

    fn binding_stmt(&self, node: NodeId, construct: &str) -> Option<NodeId> {
        let x = &self.cx.x;
        let binding = self.local_binding(node)?;
        if x.s(binding, "construct") != Some(construct) {
            return None;
        }
        let st = x.by_id(x.s(binding, "statement")?)?;
        if !self.cx.top_level(st) {
            return None;
        }
        self.node_at(x.i(st, "node")?)
    }

    fn builtin(&self, node: NodeId, name: &str) -> bool {
        let x = &self.cx.x;
        self.name(node) == Some(name) && self.reference(node).is_some_and(|(rid, _)| {
            self.cx.site(rid).is_some_and(|site| x.s(site, "target") == Some("builtin_name"))
        })
    }

    fn call(&self, n: NodeId, count: usize) -> Option<(NodeId, Vec<NodeId>)> {
        let t = self.tree;
        let args = t.list(n, "args");
        (t.ty(n) == "Call" && args.len() == count && t.list(n, "keywords").is_empty())
            .then(|| Some((t.node(n, "func")?, args))).flatten()
    }

    fn outside_call(&self, node: NodeId, name: &str) -> bool {
        let Some(number) = self.index.get(&node.0) else { return false };
        self.cx.call_at(self.path, i64::from(*number)).is_some_and(|(_, call)| {
            self.cx.callee_outside(call) && self.cx.callee_resolved(call).as_deref() == Some(name)
        })
    }

    fn session_key(&self, arg: NodeId) -> Option<&'a str> {
        let (_, args) = self.call(arg, 1)?;
        if !self.outside_call(arg, "flask.session.get") {
            return None;
        }
        self.text(args[0]).filter(|key| !key.is_empty())
    }

    fn one_assignment(&self, node: NodeId) -> Option<(NodeId, NodeId)> {
        let t = self.tree;
        let targets = t.list(node, "targets");
        let [name] = targets.as_slice() else { return None };
        (t.ty(node) == "Assign").then(|| Some((*name, t.node(node, "value")?))).flatten()
    }

    fn frozen_texts(&self, name: NodeId) -> Option<Vec<&'a str>> {
        let t = self.tree;
        let assign = self.binding_stmt(name, "assign")?;
        let (target, value) = self.one_assignment(assign)?;
        if self.name(target) != self.name(name) {
            return None;
        }
        let (ctor, args) = self.call(value, 1)?;
        let items = args[0];
        if !self.builtin(ctor, "frozenset") || !t.is(items, &["Set", "Tuple", "List"]) {
            return None;
        }
        t.list(items, "elts").into_iter().map(|item| self.text(item)).collect()
    }

    fn directory(&self, expression: NodeId, seat: &str) -> Option<[i64; 4]> {
        let t = self.tree;
        let (name, args) = self.call(expression, 1)?;
        if self.name(args[0]) != Some(seat) {
            return None;
        }
        let def = self.binding_stmt(name, "function_def")?;
        if t.ty(def) != "FunctionDef" || t.node(def, "returns").is_some()
            || !t.list(def, "decorator_list").is_empty() || !t.list(def, "type_params").is_empty()
        {
            return None;
        }
        let args = t.node(def, "args")?;
        let one = t.list(args, "args");
        let [formal] = one.as_slice() else { return None };
        if ["posonlyargs", "kwonlyargs", "defaults", "kw_defaults"].iter().any(|field| !t.list(args, field).is_empty())
            || ["vararg", "kwarg"].iter().any(|field| t.node(args, field).is_some())
            || t.node(*formal, "annotation").is_some()
        {
            return None;
        }
        let body = t.list(def, "body");
        let [ret] = body.as_slice() else { return None };
        let value = t.node(*ret, "value")?;
        let lhs = t.node(value, "left")?;
        let ops = t.list(value, "ops");
        let [op] = ops.as_slice() else { return None };
        let rhs = t.list(value, "comparators");
        let [allowed] = rhs.as_slice() else { return None };
        if t.ty(*ret) != "Return" || t.ty(value) != "Compare" || t.ty(*op) != "In"
            || self.name(lhs) != t.str_of(*formal, "arg")
        {
            return None;
        }
        self.frozen_texts(*allowed)?;
        t.pos(value)
    }

    fn terminal_abort(&self, statement: NodeId) -> bool {
        let t = self.tree;
        let Some(call) = t.node(statement, "value") else { return false };
        let Some((_, args)) = self.call(call, 1) else { return false };
        t.ty(statement) == "Expr" && self.outside_call(call, "flask.abort")
            && t.ty(args[0]) == "Constant"
            && matches!(t.scalar(args[0], "value"), Some(Value::Int(s)) if matches!(s.as_str(), "401" | "403"))
    }

    fn negation(&self, node: NodeId) -> Option<NodeId> {
        let t = self.tree;
        (t.ty(node) == "UnaryOp" && t.node(node, "op").is_some_and(|n| t.ty(n) == "Not"))
            .then(|| t.node(node, "operand")).flatten()
    }

    fn deny_test(&self, test: NodeId, seat: &str) -> Option<[i64; 4]> {
        let t = self.tree;
        let arms = t.list(test, "values");
        let &[typed, empty, active] = arms.as_slice() else { return None };
        if t.ty(test) != "BoolOp" || t.node(test, "op").is_none_or(|n| t.ty(n) != "Or") {
            return None;
        }
        let (isinstance, args) = self.call(self.negation(typed)?, 2)?;
        if !self.builtin(isinstance, "isinstance") || self.name(args[0]) != Some(seat)
            || !self.builtin(args[1], "str") || self.name(self.negation(empty)?) != Some(seat)
        {
            return None;
        }
        let ops = t.list(active, "ops");
        let [op] = ops.as_slice() else { return None };
        let rhs = t.list(active, "comparators");
        let [expected] = rhs.as_slice() else { return None };
        if t.ty(active) != "Compare" || t.ty(*op) != "IsNot" || t.ty(*expected) != "Constant"
            || !matches!(t.scalar(*expected, "value"), Some(Value::Bool(true)))
        {
            return None;
        }
        self.directory(t.node(active, "left")?, seat)
    }

    fn endpoint_exemption(&self, statement: NodeId) -> Option<(Vec<String>, (i64, i64))> {
        let t = self.tree;
        let body = t.list(statement, "body");
        let [ret] = body.as_slice() else { return None };
        if t.ty(statement) != "If" || !t.list(statement, "orelse").is_empty() || t.ty(*ret) != "Return" {
            return None;
        }
        if let Some(value) = t.node(*ret, "value") {
            if t.ty(value) != "Constant" || !matches!(t.scalar(value, "value"), Some(Value::Null)) {
                return None;
            }
        }
        let test = t.node(statement, "test")?;
        let subject = t.node(test, "left")?;
        let (rid, reference) = self.reference(subject)?;
        if t.ty(test) != "Compare" || self.cx.resolved(rid, reference).as_deref() != Some("flask.request.endpoint")
            || self.cx.site(rid).and_then(|s| self.cx.x.s(s, "target")) != Some("outside_input")
        {
            return None;
        }
        let ops = t.list(test, "ops");
        let [op] = ops.as_slice() else { return None };
        let comparators = t.list(test, "comparators");
        let [value] = comparators.as_slice() else { return None };
        let names = match t.ty(*op) {
            "Eq" => vec![self.text(*value)?],
            "In" => self.frozen_texts(*value)?,
            _ => return None,
        };
        // Dotted names are endpoints of a Blueprint and include the installed owner.
        let names = names.into_iter().map(|name| {
            name.split('.').all(|part| !part.is_empty() && part.bytes().all(|b| b.is_ascii_alphanumeric() || b == b'_'))
                .then(|| name.to_owned())
        }).collect::<Option<_>>()?;
        let [line, col, _, _] = t.pos(subject)?;
        Some((names, (line, col)))
    }

    // Stock Flask's flag modifies session lifetime metadata. It is safe to read here
    // only in this fixed post-guard shape and never as the checked identity key.
    fn permanence_assignment(&self, statement: NodeId) -> Option<[i64; 4]> {
        let t = self.tree;
        let (target, value) = self.one_assignment(statement)?;
        let (rid, reference) = self.reference(target)?;
        if t.ty(target) != "Attribute" || t.str_of(target, "attr") != Some("permanent")
            || self.cx.resolved(rid, reference).as_deref() != Some("flask.session.permanent")
            || self.cx.site(rid).and_then(|r| self.cx.x.s(r, "target")) != Some("outside_input")
            || t.ty(value) != "Constant" || !matches!(t.scalar(value,"value"), Some(Value::Bool(true)))
        {
            return None;
        }
        t.pos(target)
    }

    fn guard(&self, function: NodeId, hook: bool) -> Option<Gate> {
        let t = self.tree;
        let body = t.list(function, "body");
        let (first, shape, exempt_endpoints, endpoint_reference) = match body.as_slice() {
            [first, rest @ ..] if hook && t.ty(*first) == "If" => {
                let (endpoints, reference) = self.endpoint_exemption(*first)?;
                (*first, rest, endpoints, Some(reference))
            }
            [first, ..] => (*first, body.as_slice(), Vec::new(), None),
            [] => return None,
        };
        let [assign, check, rest @ ..] = shape else { return None };
        if hook && !rest.is_empty() {
            return None;
        }
        let (local, value) = self.one_assignment(*assign)?;
        let seat = self.name(local)?;
        let key = self.session_key(value)?;
        let then = t.list(*check, "body");
        let &[deny] = then.as_slice() else { return None };
        if t.ty(*check) != "If" || !t.list(*check, "orelse").is_empty() || !self.terminal_abort(deny) {
            return None;
        }
        let mut checked_related = vec![self.deny_test(t.node(*check, "test")?, seat)?];
        if !hook && key != "_permanent"
            && let Some(permanence) = rest.first().and_then(|s| self.permanence_assignment(*s)) {
            checked_related.push(permanence);
        }
        let [line, col, _, _] = t.pos(first)?;
        let [_, _, end_line, end_col] = t.pos(*check)?;
        Some(Gate {
            key: key.to_owned(), path: self.path.to_owned(), start: (line, col), end: (end_line, end_col),
            exempt_endpoints, endpoint_reference, checked_related,
            credential_probe_node: i64::from(*self.index.get(&value.0)?),
        })
    }
}

fn inert_signature(tree: &Tree, definition: NodeId, takes_no_arguments: bool) -> Option<()> {
    if tree.ty(definition) != "FunctionDef" || tree.node(definition, "returns").is_some()
        || !tree.list(definition, "type_params").is_empty() {
        return None;
    }
    let args = tree.node(definition, "args")?;
    if ["defaults", "kwonlyargs"].iter().any(|field| !tree.list(args, field).is_empty())
        || ["vararg", "kwarg"].iter().any(|field| tree.node(args, field).is_some())
    {
        return None;
    }
    let positional = tree.list(args, "posonlyargs").into_iter().chain(tree.list(args, "args"));
    for param in positional {
        if takes_no_arguments || tree.node(param, "annotation").is_some() {
            return None;
        }
    }
    Some(())
}

pub(super) fn definition_has_inert_signature(cx: &Ctx, input: &PyInput, definition: &Made, hook: bool) -> bool {
    let read = || {
        let x = &cx.x;
        let path = x.s(definition, "path")?;
        let tree = input.loaded.arenas.get(input.loaded.view.trees.get(&path.to_owned())?)?;
        let index = crate::pysyn::node_index::number(tree)?;
        let number = x.i(definition, "node")?;
        let id = index.iter().find(|(_, index)| i64::from(**index) == number).map(|(id, _)| NodeId(*id))?;
        inert_signature(tree, id, hook)
    };
    read().is_some()
}

pub(super) fn read<'a>(cx: &Ctx, input: &'a PyInput, definition: &Made, hook: bool) -> Option<Gate> {
    let x = &cx.x;
    let path = x.s(definition, "path")?;
    let tree = input.loaded.arenas.get(input.loaded.view.trees.get(&path.to_owned())?)?;
    let reader = Read { cx, path, tree, index: crate::pysyn::node_index::number(tree)? };
    if x.b(definition, "is_async") != Some(false) || x.b(definition, "is_generator") != Some(false) {
        return None;
    }
    let node = reader.node_at(x.i(definition, "node")?)?;
    inert_signature(tree, node, hook)?;
    reader.guard(node, hook)
}
