//! Read one registered callable. A positive body certificate specifies the order of
//! four top-level statements, the exact operands of the verifier and its exception edge.
//! Sites elsewhere in the syntax tree cannot contribute to this certificate.

use super::{Ctx, Reg};
use crate::flask::bearer_token::{Reading, Verdict};
use crate::guard_dominance::{Outcome, Step, chain, same_binding};
use crate::json::Value;
use crate::k2::{NodeId, Tree};
use crate::pysyn::node_index;
use crate::trunk::step::PyInput;
use std::collections::{BTreeMap, BTreeSet};

pub(super) fn inspect(cx: &Ctx, p: &PyInput, reg: &Reg) -> (Reading, BTreeSet<(String, i64, i64)>) {
    let mut accounted = BTreeSet::new();
    let path = cx.x.s(reg.def, "path").unwrap_or("");
    let line = cx.x.i(reg.def, "line").unwrap_or(0);
    let result = (|| {
        if cx.x.b(reg.def, "is_generator") != Some(false)
            || cx.x.b(reg.def, "is_async") != Some(false)
        {
            return None;
        }
        let id = p.loaded.view.trees.get(&path.to_string())?;
        let t = p.loaded.arenas.get(id)?;
        let indexes = node_index::number(t)?;
        let def_index = u32::try_from(cx.x.i(reg.def, "node")?).ok()?;
        let def = indexes
            .iter()
            .find_map(|(id, i)| (*i == def_index).then_some(NodeId(*id)))?;
        let reader = Reader {
            cx,
            t,
            path,
            indexes,
        };
        reader.inspect(
            def,
            usize::try_from(reg.decorator_index).ok()?,
            &mut accounted,
        )
    })();
    (
        Reading {
            location: format!("{path}:{line}"),
            verdict: result.unwrap_or(Verdict::Unread(
                "registered callable or its guard binding is unresolved",
            )),
        },
        accounted,
    )
}

struct Reader<'a, 'b> {
    cx: &'a Ctx<'b>,
    t: &'a Tree,
    path: &'a str,
    indexes: BTreeMap<u32, u32>,
}

impl Reader<'_, '_> {
    fn name(&self, n: NodeId) -> Option<&str> {
        (self.t.ty(n) == "Name")
            .then(|| self.t.str_of(n, "id"))
            .flatten()
    }

    fn outside(&self, n: NodeId) -> Option<String> {
        let index = i64::from(*self.indexes.get(&n.0)?);
        let x = &self.cx.x;
        let mut refs = x.of("syn.reference").iter().filter(|(_, r)| {
            x.s(r, "path") == Some(self.path)
                && x.i(r, "node") == Some(index)
                && x.s(r, "context") == Some("load")
        });
        let (rid, r) = refs.next()?;
        if refs.next().is_some() {
            return None;
        }
        let site = self.cx.site(rid)?;
        let scope = x.s(site, "scope_found")?;
        let root = x.s(site, "name")?;
        if x.s(site, "target") != Some("outside_input")
            || self.cx.binding_count(scope, root) != Some(1)
        {
            return None;
        }
        self.cx.resolved(rid, r)
    }

    fn call(&self, n: NodeId, argc: usize) -> Option<(NodeId, Vec<NodeId>)> {
        let t = self.t;
        let args = t.list(n, "args");
        if t.ty(n) != "Call" || args.len() != argc || !t.list(n, "keywords").is_empty() {
            return None;
        }
        Some((t.node(n, "func")?, args))
    }

    fn string(&self, n: NodeId) -> Option<&str> {
        (self.t.ty(n) == "Constant")
            .then(|| self.t.str_of(n, "value"))
            .flatten()
    }

    fn integer(&self, n: NodeId, text: &str) -> bool {
        self.t.ty(n) == "Constant"
            && matches!(self.t.scalar(n, "value"), Some(Value::Int(i)) if i == text)
    }

    fn assignment(&self, n: NodeId) -> Option<(&str, NodeId)> {
        if self.t.ty(n) != "Assign" {
            return None;
        }
        let targets = self.t.list(n, "targets");
        let [target] = targets.as_slice() else {
            return None;
        };
        Some((self.name(*target)?, self.t.node(n, "value")?))
    }

    fn header(&self, n: NodeId) -> bool {
        let t = self.t;
        let args = t.list(n, "args");
        let Some((f, args)) = self.call(n, args.len()) else {
            return false;
        };
        self.outside(f).as_deref() == Some("flask.request.headers.get")
            && matches!(args.as_slice(), [key] | [key, _] if self.string(*key).is_some_and(|k| k.eq_ignore_ascii_case("authorization")))
            && args.get(1).is_none_or(|v| self.string(*v) == Some(""))
    }

    fn method(&self, n: NodeId, receiver: &str, attr: &str, argc: usize) -> Option<Vec<NodeId>> {
        let (f, args) = self.call(n, argc)?;
        if self.t.ty(f) != "Attribute"
            || self.t.str_of(f, "attr") != Some(attr)
            || self.name(self.t.node(f, "value")?) != Some(receiver)
        {
            return None;
        }
        Some(args)
    }

    fn denial(&self, stmts: &[NodeId]) -> bool {
        let [s] = stmts else { return false };
        let t = self.t;
        let Some(v) = t.node(*s, "value") else {
            return false;
        };
        if t.ty(*s) == "Return" && t.ty(v) == "Tuple" {
            let parts = t.list(v, "elts");
            return matches!(parts.as_slice(), [body, status] if self.string(*body).is_some() && (self.integer(*status,"401") || self.integer(*status,"403")));
        }
        if t.ty(*s) != "Expr" {
            return false;
        }
        let Some((callee, args)) = self.call(v, 1) else {
            return false;
        };
        self.outside(callee).as_deref() == Some("flask.abort")
            && (self.integer(args[0], "401") || self.integer(args[0], "403"))
    }

    fn module_receiver(&self, reference_node: NodeId, name: &str) -> Option<()> {
        let x = &self.cx.x;
        let module_scope = &self.cx.app.as_ref()?.module_scope;
        let node = i64::from(*self.indexes.get(&reference_node.0)?);
        let mut sites = x.of("syn.reference").iter().filter(|(_, r)| {
            x.s(r, "path") == Some(self.path)
                && x.i(r, "node") == Some(node)
                && x.s(r, "root") == Some(name)
                && x.s(r, "context") == Some("load")
        });
        let (reference, _) = sites.next()?;
        let site = self.cx.site(reference)?;
        if sites.next().is_some()
            || x.s(site, "scope_found") != Some(module_scope.as_str())
            || x.s(site, "target") != Some("binding_in_input")
        {
            return None;
        }
        Some(())
    }

    fn key_constant(&self, key: NodeId, def: NodeId) -> bool {
        if self.string(key).is_some_and(|s| !s.is_empty()) {
            return true;
        }
        let Some(name) = self.name(key) else {
            return false;
        };
        let x = &self.cx.x;
        let Some(index) = self.indexes.get(&key.0) else {
            return false;
        };
        let Some((rid, _)) = x.of("syn.reference").iter().find(|(_, r)| {
            x.s(r, "path") == Some(self.path)
                && x.i(r, "node") == Some(i64::from(*index))
                && x.s(r, "context") == Some("load")
        }) else {
            return false;
        };
        let Some(site) = self.cx.site(rid) else {
            return false;
        };
        let Some(scope) = x.s(site, "scope_found") else {
            return false;
        };
        if self.cx.binding_count(scope, name) != Some(1)
            || x.by_id(scope).and_then(|s| x.s(s, "scope_kind")) != Some("module")
        {
            return false;
        }
        self.t.list(NodeId(0), "body").into_iter().any(|s| {
            self.t.line(s) < self.t.line(def)
                && self.assignment(s).is_some_and(|(v, e)| {
                    v == name && self.string(e).is_some_and(|text| !text.is_empty())
                })
        })
    }

    fn verified_body(&self, def: NodeId, body: &[NodeId]) -> Option<&'static str> {
        let t = self.t;
        let [load, guard, extract, check, _rest @ ..] = body else {
            return None;
        };
        let (header, incoming) = self.assignment(*load)?;
        let (token, sliced) = self.assignment(*extract)?;
        if header == token
            || !self.header(incoming)
            || t.list(incoming, "args").len() != 2
            || t.ty(*guard) != "If"
            || !t.list(*guard, "orelse").is_empty()
            || !self.denial(&t.list(*guard, "body"))
        {
            return None;
        }
        let test = t.node(*guard, "test")?;
        if t.ty(test) != "UnaryOp" || t.ty(t.node(test, "op")?) != "Not" {
            return None;
        }
        let prefix = self.method(t.node(test, "operand")?, header, "startswith", 1)?;
        if self.string(prefix[0]) != Some("Bearer ")
            || t.ty(sliced) != "Subscript"
            || !self.integer(t.node(sliced, "slice")?, "1")
        {
            return None;
        }
        let split = self.method(t.node(sliced, "value")?, header, "split", 2)?;
        if self.string(split[0]) != Some(" ")
            || !self.integer(split[1], "1")
            || t.ty(*check) != "Try"
            || !t.list(*check, "finalbody").is_empty()
            || !t.list(*check, "orelse").is_empty()
        {
            return None;
        }
        let guarded = t.list(*check, "body");
        let handlers = t.list(*check, "handlers");
        let ([verify], [handler]) = (guarded.as_slice(), handlers.as_slice()) else {
            return None;
        };
        let (_, decode) = self.assignment(*verify)?;
        if t.ty(decode) != "Call" || !self.denial(&t.list(*handler, "body")) {
            return None;
        }
        let callee = t.node(decode, "func")?;
        let exception = self.outside(t.node(*handler, "type")?)?;
        let args = t.list(decode, "args");
        let kw = t.list(decode, "keywords");
        let [option] = kw.as_slice() else { return None };
        let value = t.node(*option, "value")?;
        if !same_binding(Some(token), self.name(*args.first()?)) {
            return None;
        }
        if self.outside(callee).as_deref() == Some("jwt.decode")
            && exception == "jwt.InvalidTokenError"
        {
            let [_, key] = args.as_slice() else {
                return None;
            };
            if !self.key_constant(*key, def) || t.str_of(*option, "arg") != Some("algorithms") {
                return None;
            }
            let items = t.list(value, "elts");
            return (t.ty(value) == "List"
                && matches!(items.as_slice(), [a] if self.string(*a) == Some("HS256")))
            .then_some("pyjwt");
        }
        if (
            args.len(),
            t.ty(callee),
            t.str_of(callee, "attr"),
            t.str_of(*option, "arg"),
        ) != (1, "Attribute", Some("loads"), Some("max_age"))
            || exception != "itsdangerous.BadSignature"
            || !matches!(t.scalar(value,"value"), Some(Value::Int(i)) if i.parse::<u64>().is_ok_and(|n| n > 0))
        {
            return None;
        }
        let receiver = t.node(callee, "value")?;
        let name = self.name(receiver)?;
        self.module_receiver(callee, name)?;
        let mut seen = None;
        for at in t.list(NodeId(0), "body") {
            let Some((lhs, rhs)) = self.assignment(at) else {
                continue;
            };
            if lhs != name {
                continue;
            }
            let (constructor, args) = self.call(rhs, 1)?;
            if seen.is_some()
                || t.line(at) >= t.line(def)
                || self.outside(constructor).as_deref()
                    != Some("itsdangerous.URLSafeTimedSerializer")
                || !self.string(args[0]).is_some_and(|v| !v.is_empty())
            {
                return None;
            }
            seen = t.list(at, "targets").first().copied();
        }
        let store = seen?;
        let scope = &self.cx.app.as_ref()?.module_scope;
        if self.cx.binding_count(scope, name) != Some(1)
            || self
                .cx
                .x
                .of("syn.file_outcome")
                .iter()
                .filter(|(_, f)| self.cx.x.s(f, "path").is_some_and(|p| p.ends_with(".py")))
                .count()
                != 1
        {
            return None;
        }
        let params = t.node(def, "args")?;
        if ["args", "posonlyargs", "kwonlyargs"]
            .iter()
            .flat_map(|f| t.list(params, f))
            .any(|a| t.str_of(a, "arg") == Some(name))
            || ["vararg", "kwarg"]
                .iter()
                .filter_map(|f| t.node(params, f))
                .any(|a| t.str_of(a, "arg") == Some(name))
        {
            return None;
        }
        for i in 0..t.nodes.len() {
            let n = NodeId(u32::try_from(i).ok()?);
            if self.name(n) == Some(name) && n != store && n != receiver {
                return None;
            }
        }
        Some("itsdangerous")
    }

    fn literal_response(&self, stmt: NodeId) -> bool {
        let t = self.t;
        if t.ty(stmt) != "Return" {
            return false;
        }
        let Some(v) = t.node(stmt, "value") else {
            return false;
        };
        if self.string(v).is_some() {
            return true;
        }
        t.ty(v) == "Dict"
            && t.list_holes(v, "keys")
                .iter()
                .all(|k| k.is_some_and(|n| self.string(n).is_some()))
            && t.list(v, "values").iter().all(|n| {
                t.ty(*n) == "Constant"
                    && matches!(
                        t.scalar(*n, "value"),
                        Some(Value::Null | Value::Str(_) | Value::Bool(_))
                    )
            })
    }

    fn header_response(&self, stmt: NodeId, header: &str) -> bool {
        if self.literal_response(stmt) {
            return true;
        }
        let t = self.t;
        if t.ty(stmt) != "Return" {
            return false;
        }
        let Some(dict) = t.node(stmt, "value") else {
            return false;
        };
        let vals = t.list(dict, "values");
        if t.ty(dict) != "Dict"
            || vals.is_empty()
            || !t
                .list_holes(dict, "keys")
                .iter()
                .all(|k| k.is_some_and(|v| self.string(v).is_some()))
        {
            return false;
        }
        vals.into_iter().all(|v| {
            let Some((callee, args)) = self.call(v, 1) else {
                return false;
            };
            let Some(idx) = self.indexes.get(&callee.0) else {
                return false;
            };
            self.name(callee) == Some("bool")
                && self.name(args[0]) == Some(header)
                && self.cx.x.of("syn.reference").iter().any(|(rid, r)| {
                    self.cx.x.s(r, "path") == Some(self.path)
                        && self.cx.x.i(r, "node") == Some(i64::from(*idx))
                        && self.cx.site(rid).and_then(|b| self.cx.x.s(b, "target"))
                            == Some("builtin_name")
                })
        })
    }

    fn session_only(&self, body: &[NodeId]) -> bool {
        let [guard, end] = body else { return false };
        let t = self.t;
        if !self.literal_response(*end)
            || t.ty(*guard) != "If"
            || !t.list(*guard, "orelse").is_empty()
            || !self.denial(&t.list(*guard, "body"))
        {
            return false;
        }
        let Some(test) = t.node(*guard, "test") else {
            return false;
        };
        let Some(call) = t.node(test, "operand") else {
            return false;
        };
        let Some((f, args)) = self.call(call, 1) else {
            return false;
        };
        t.ty(test) == "UnaryOp"
            && t.node(test, "op").is_some_and(|n| t.ty(n) == "Not")
            && self.outside(f).as_deref() == Some("flask.session.get")
            && self.string(args[0]).is_some()
    }

    /// The package footing describes the dispatch to a registered callback. Bind the
    /// instance and the callback to one closed module. Its nonempty literal token map is
    /// written once, read only by that callback, and never emitted in evidence.
    fn httpauth_step(&self, decorator: NodeId, view: NodeId) -> Option<()> {
        let t = self.t;
        let x = &self.cx.x;
        if x.of("syn.file_outcome")
            .iter()
            .filter(|(_, f)| x.s(f, "path").is_some_and(|p| p.ends_with(".py")))
            .count()
            != 1
        {
            return None;
        }
        if t.ty(decorator) != "Attribute" || t.str_of(decorator, "attr") != Some("login_required") {
            return None;
        }
        let instance_node = t.node(decorator, "value")?;
        let instance = self.name(instance_node)?;
        // The use in the registered decorator must resolve to the instance in this
        // module. A factory parameter can shadow an identically spelled constructor.
        self.module_receiver(decorator, instance)?;
        let mut ctor = None;
        let mut callback = None;
        for s in t.list(NodeId(0), "body") {
            if let Some((name, rhs)) = self.assignment(s) {
                if name == instance {
                    if ctor.is_some()
                        || self.outside(t.node(rhs, "func")?).as_deref()
                            != Some("flask_httpauth.HTTPTokenAuth")
                    {
                        return None;
                    }
                    let kw = t.list(rhs, "keywords");
                    let [scheme] = kw.as_slice() else { return None };
                    if t.ty(rhs) != "Call"
                        || !t.list(rhs, "args").is_empty()
                        || t.str_of(*scheme, "arg") != Some("scheme")
                        || self.string(t.node(*scheme, "value")?) != Some("Bearer")
                    {
                        return None;
                    }
                    ctor = Some(s);
                }
            }
            if t.ty(s) != "FunctionDef" {
                continue;
            }
            let stack = t.list(s, "decorator_list");
            if let [d] = stack.as_slice()
                && t.ty(*d) == "Attribute"
                && t.str_of(*d, "attr") == Some("verify_token")
                && t.node(*d, "value").and_then(|n| self.name(n)) == Some(instance)
            {
                if callback.is_some() {
                    return None;
                }
                callback = Some((s, t.node(*d, "value")?));
            }
        }
        let constructor = ctor?;
        let (cb, callback_receiver) = callback?;
        if !(t.line(constructor) < t.line(cb) && t.line(cb) < t.line(view)) {
            return None;
        }
        let params = t.node(cb, "args")?;
        let argv = t.list(params, "args");
        let [param] = argv.as_slice() else {
            return None;
        };
        if !t.list(params, "posonlyargs").is_empty()
            || !t.list(params, "kwonlyargs").is_empty()
            || !t.list(params, "defaults").is_empty()
            || t.node(params, "vararg").is_some()
            || t.node(params, "kwarg").is_some()
            || t.node(*param, "annotation").is_some()
        {
            return None;
        }
        let body = t.list(cb, "body");
        let [ret] = body.as_slice() else { return None };
        if t.ty(*ret) != "Return" {
            return None;
        }
        let (method, args) = self.call(t.node(*ret, "value")?, 1)?;
        let map_node = t.node(method, "value")?;
        let map = self.name(map_node)?;
        if t.ty(method) != "Attribute"
            || t.str_of(method, "attr") != Some("get")
            || !same_binding(self.name(args[0]), t.str_of(*param, "arg"))
            || Some(map) == self.name(args[0])
            || map == instance
        {
            return None;
        }
        let mut source = None;
        for s in t.list(NodeId(0), "body") {
            let Some((name, value)) = self.assignment(s) else {
                continue;
            };
            if name != map {
                continue;
            }
            let keys = t.list_holes(value, "keys");
            if t.ty(value) != "Dict"
                || source.is_some()
                || t.line(s) >= t.line(cb)
                || keys.is_empty()
                || !keys
                    .iter()
                    .all(|k| k.is_some_and(|n| self.string(n).is_some_and(|v| !v.is_empty())))
                || !t
                    .list(value, "values")
                    .into_iter()
                    .all(|n| self.string(n).is_some_and(|v| !v.is_empty()))
            {
                return None;
            }
            source = Some(s);
        }
        let mapping = source?;
        let map_store = t.list(mapping, "targets")[0];
        let ctor_store = t.list(constructor, "targets")[0];
        for i in 0..t.nodes.len() {
            let n = NodeId(u32::try_from(i).ok()?);
            match self.name(n) {
                Some(s) if s == map && n != map_store && n != map_node => return None,
                Some(s)
                    if s == instance
                        && n != ctor_store
                        && n != instance_node
                        && n != callback_receiver =>
                {
                    // The read-only user query may occur in the guarded handler after dispatch.
                    let attr = t.parent(n)?;
                    let call = t.parent(attr)?;
                    if t.ty(attr) != "Attribute"
                        || t.str_of(attr, "attr") != Some("current_user")
                        || self.call(call, 0)?.0 != attr
                    {
                        return None;
                    }
                }
                _ => {}
            }
        }
        // Import aliases and definitions bind names without a Name store in the arena.
        let module = x.s(
            self.cx
                .app
                .as_ref()
                .and_then(|a| x.by_id(&a.module_scope))?,
            "scope_kind",
        )?;
        if module != "module" {
            return None;
        }
        let scope = &self.cx.app.as_ref()?.module_scope;
        (self.cx.binding_count(scope, map) == Some(1)
            && self.cx.binding_count(scope, instance) == Some(1))
        .then_some(())
    }

    fn inspect(
        &self,
        def: NodeId,
        index: usize,
        accounted: &mut BTreeSet<(String, i64, i64)>,
    ) -> Option<Verdict> {
        let t = self.t;
        if t.ty(def) != "FunctionDef" {
            return None;
        }
        let stack = t.list(def, "decorator_list");
        stack.get(index)?;
        let below = &stack[index + 1..];
        let body = t.list(def, "body");
        let neutral =
            matches!(body.as_slice(), [s] if self.literal_response(*s)) || self.session_only(&body);
        // The general reach census sees even operations on plain strings as possible callouts.
        // Account only for expressions whose receiver and operation this reader has fully read.
        let mut account = |s: NodeId| {
            for n in t.walk(s) {
                if let Some([line, col, _, _]) = t.pos(n) {
                    accounted.insert((self.path.to_string(), line, col));
                }
            }
        };
        if below.is_empty() && neutral {
            for s in body {
                account(s);
            }
            return Some(Verdict::Neutral);
        }
        let body_lib = self.verified_body(def, &body);
        let body_outcome = if let Some(lib) = body_lib {
            for &s in &body[..4] {
                account(s);
            }
            // JSON payload data is safe to return directly. PyJWT's documented decoded
            // mapping also supports one literal-key lookup. Other tail expressions stay open.
            if let [ret] = &body[4..] {
                let payload = t
                    .list(body[3], "body")
                    .first()
                    .and_then(|v| self.assignment(*v))
                    .map(|(n, _)| n);
                let dict = t.node(*ret, "value");
                if self.literal_response(*ret)
                    || (t.ty(*ret) == "Return"
                        && dict.is_some_and(|d| {
                            t.ty(d) == "Dict"
                                && t.list_holes(d, "keys")
                                    .iter()
                                    .all(|k| k.is_some_and(|n| self.string(n).is_some()))
                                && t.list(d, "values").iter().all(|v| {
                                    payload.is_some_and(|name| {
                                        self.name(*v) == Some(name)
                                            || (lib == "pyjwt"
                                                && self.method(*v, name, "get", 1).is_some_and(
                                                    |args| self.string(args[0]).is_some(),
                                                ))
                                    })
                                })
                        }))
                {
                    account(*ret);
                }
            }
            Outcome::Denied
        } else if matches!(body.as_slice(), [load, ret] if self.assignment(*load).is_some_and(|(name, v)| self.header(v) && self.header_response(*ret, name)))
        {
            for &s in &body {
                account(s);
            }
            Outcome::Reaches
        } else {
            Outcome::Unread
        };
        // A decorator whose implementation cannot be tied to this registration can replace the view.
        // Decorators above the registration change the later name binding, not the installed callable.
        // The source must already establish the full in-body verifier. A
        // bound, pinned external decorator can leave only non-interference
        // open; an unread validator supplying the entire check cannot.
        if let ([decorator], Some(lib)) = (below, body_lib) {
            if matches!(t.ty(*decorator), "Name" | "Attribute") {
                if let Some(qualified) = self.outside(*decorator) {
                    let module = qualified.split('.').next()?;
                    let packages: Vec<_> = self
                        .cx
                        .x
                        .of("pysyn.pinned_package")
                        .iter()
                        .filter(|(_, fact)| {
                            fact.status == crate::trunk::step::Status::Known
                                && self.cx.x.s(fact, "package").is_some_and(|p| {
                                    p.replace('-', "_").eq_ignore_ascii_case(module)
                                })
                        })
                        .collect();
                    if let [(_, package)] = packages.as_slice() {
                        if self
                            .cx
                            .x
                            .s(package, "release")
                            .is_some_and(|release| !release.is_empty())
                        {
                            let [line, _, _, _] = t.pos(*decorator)?;
                            account(*decorator);
                            return Some(Verdict::ConditionalDenied(
                                lib,
                                self.path.to_string(),
                                line,
                            ));
                        }
                    }
                }
            }
        }
        let mut component_lib = None;
        let mut steps = Vec::new();
        for &d in below {
            if self.httpauth_step(d, def).is_some() {
                steps.push(Step::Deny);
                component_lib = Some("flask-httpauth");
            } else {
                steps.push(Step::Unresolved);
            }
        }
        Some(match chain(steps, body_outcome) {
            Outcome::Denied => Verdict::Denied(component_lib.or(body_lib)?),
            Outcome::Reaches => Verdict::Reaches,
            Outcome::Unread => {
                Verdict::Unread("verifier, callback or protected-path dominance is unresolved")
            }
        })
    }
}
