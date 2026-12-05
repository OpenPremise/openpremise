//! A selected, closed stdlib server module. Both constructor and loop must use the
//! same object. The facts describe absence of a declared header at application
//! entry, not validity of a supplied value, service availability or deployment.
use super::{Draft, finish, str_v};
use crate::guard_dominance::{Outcome, Step, chain, same_binding};
use crate::json::{self, Value};
use crate::k2::{NodeId, SourceRows, Tree, source_tree};
use crate::pysyn::runtime_scope::RuntimeScope;
use crate::trunk::step::{Entries, Handed, Returned};

pub const KIND: &str = "stdhttp.selected_entry";
const PUBLIC_DENIAL: &str = "denied_outside_public_path";

fn one(v: &Value) -> Option<&Value> {
    match v {
        Value::Arr(v) if v.len() == 1 => v.first(),
        _ => None,
    }
}
fn field<'a>(v: &'a Value, k: &str) -> Option<&'a str> {
    v.get(k)?.as_str()
}

#[derive(Clone, Copy, PartialEq, Eq)]
enum Family {
    Http,
    Wsgi,
}

struct Read<'a> {
    t: &'a Tree,
}

struct HttpEntry {
    methods: Vec<NodeId>,
    primary: NodeId,
    helper: Option<NodeId>,
    compare_digest: bool,
}

enum Entry {
    Http(HttpEntry),
    Wsgi { application: NodeId, clear: bool },
}

fn http_command(name: &str) -> bool {
    matches!(
        name,
        "do_GET" | "do_POST" | "do_PUT" | "do_PATCH" | "do_DELETE" | "do_HEAD" | "do_OPTIONS"
    )
}

impl Read<'_> {
    fn name(&self, n: NodeId) -> Option<&str> {
        (self.t.ty(n) == "Name")
            .then(|| self.t.str_of(n, "id"))
            .flatten()
    }
    fn literal(&self, n: NodeId) -> Option<&str> {
        (self.t.ty(n) == "Constant")
            .then(|| self.t.str_of(n, "value"))
            .flatten()
    }
    fn integer(&self, n: NodeId) -> Option<u16> {
        if self.t.ty(n) != "Constant" {
            return None;
        }
        match self.t.scalar(n, "value")? {
            Value::Int(s) => s.parse().ok(),
            _ => None,
        }
    }
    fn bind_address(&self, host: NodeId, port: NodeId) -> Option<()> {
        let host = self.literal(host)?;
        let local = host.is_empty()
            || host
                .parse::<std::net::Ipv4Addr>()
                .is_ok_and(|address| address.is_loopback() || address.is_unspecified());
        (local && self.integer(port) == Some(0)).then_some(())
    }
    fn attr(&self, n: NodeId, a: &str) -> Option<NodeId> {
        (self.t.ty(n) == "Attribute" && self.t.str_of(n, "attr") == Some(a))
            .then(|| self.t.node(n, "value"))
            .flatten()
    }
    fn call(&self, n: NodeId) -> Option<(NodeId, Vec<NodeId>)> {
        (self.t.ty(n) == "Call" && self.t.list(n, "keywords").is_empty())
            .then(|| Some((self.t.node(n, "func")?, self.t.list(n, "args"))))
            .flatten()
    }
    fn expr(&self, n: NodeId) -> Option<(NodeId, Vec<NodeId>)> {
        if self.t.ty(n) != "Expr" {
            return None;
        }
        self.call(self.t.node(n, "value")?)
    }
    fn assigned(&self, n: NodeId) -> Option<(NodeId, NodeId)> {
        if self.t.ty(n) != "Assign" {
            return None;
        }
        let targets = self.t.list(n, "targets");
        let [target] = targets.as_slice() else {
            return None;
        };
        Some((*target, self.t.node(n, "value")?))
    }
    fn import(&self, n: NodeId, module: &str, names: &[&str]) -> bool {
        self.t.ty(n) == "ImportFrom"
            && self.t.str_of(n, "module") == Some(module)
            && matches!(self.t.scalar(n, "level"), Some(Value::Int(s)) if s == "0")
            && self
                .t
                .list(n, "names")
                .iter()
                .map(|&a| {
                    if self.t.str_of(a, "asname").is_some() {
                        return None;
                    }
                    self.t.str_of(a, "name")
                })
                .eq(names.iter().copied().map(Some))
    }
    fn plain(&self, n: NodeId, count: usize) -> Option<Vec<&str>> {
        if self.t.ty(n) != "FunctionDef"
            || !self.t.list(n, "decorator_list").is_empty()
            || !self.t.list(n, "type_params").is_empty()
            || self.t.node(n, "returns").is_some()
        {
            return None;
        }
        let a = self.t.node(n, "args")?;
        if ["posonlyargs", "defaults", "kwonlyargs", "kw_defaults"]
            .iter()
            .any(|f| !self.t.list(a, f).is_empty())
            || self.t.node(a, "vararg").is_some()
            || self.t.node(a, "kwarg").is_some()
        {
            return None;
        }
        let args = self.t.list(a, "args");
        if args.len() != count {
            return None;
        }
        args.into_iter()
            .map(|p| {
                if self.t.node(p, "annotation").is_some() {
                    return None;
                }
                self.t.str_of(p, "arg")
            })
            .collect()
    }
    fn class(&self, def: NodeId, base: &str) -> Option<Vec<NodeId>> {
        let bases = self.t.list(def, "bases");
        let [parent] = bases.as_slice() else {
            return None;
        };
        (self.t.ty(def) == "ClassDef"
            && self.name(*parent) == Some(base)
            && ["decorator_list", "keywords", "type_params"]
                .iter()
                .all(|k| self.t.list(def, k).is_empty()))
        .then(|| self.t.list(def, "body"))
    }

    fn selector(&self, obj: &Value) -> Option<Entry> {
        let body = self.t.list(NodeId(0), "body");
        let [imp, middle @ .., bind, serve] = body.as_slice() else {
            return None;
        };
        let http = self.import(
            *imp,
            "http.server",
            &["BaseHTTPRequestHandler", "HTTPServer"],
        ) || self.import(
            *imp,
            "http.server",
            &["HTTPServer", "BaseHTTPRequestHandler"],
        );
        let (family, def, parent, extra) = if http {
            match middle {
                [def] => (Family::Http, *def, None, false),
                [imp, def] if self.import(*imp, "hmac", &["compare_digest"]) => {
                    (Family::Http, *def, None, true)
                }
                [parent, def] => (Family::Http, *def, Some(*parent), false),
                _ => return None,
            }
        } else {
            match middle {
                [def] if self.import(*imp, "wsgiref.simple_server", &["make_server"]) => {
                    (Family::Wsgi, *def, None, false)
                }
                [def, clear]
                    if self.import(
                        *imp,
                        "wsgiref.simple_server",
                        &["make_server", "ServerHandler"],
                    ) || self.import(
                        *imp,
                        "wsgiref.simple_server",
                        &["ServerHandler", "make_server"],
                    ) =>
                {
                    let (target, value) = self.assigned(*clear)?;
                    if self.name(self.attr(target, "os_environ")?) != Some("ServerHandler")
                        || self.t.ty(value) != "Dict"
                        || !self.t.list_holes(value, "keys").is_empty()
                    {
                        return None;
                    }
                    (Family::Wsgi, *def, None, true)
                }
                _ => return None,
            }
        };
        let entry = self.t.str_of(def, "name")?;
        let reserved = [
            "HTTPServer",
            "BaseHTTPRequestHandler",
            "make_server",
            "ServerHandler",
        ];
        let compare_digest = family == Family::Http && extra;
        if field(obj, "name") != Some(entry)
            || reserved.contains(&entry)
            || (compare_digest && entry == "compare_digest")
        {
            return None;
        }
        let (target, value) = self.assigned(*bind)?;
        let server = self.name(target)?;
        if compare_digest && server == "compare_digest" {
            return None;
        }
        let (run, args) = self.expr(*serve)?;
        if !same_binding(Some(server), self.name(self.attr(run, "serve_forever")?))
            || !args.is_empty()
        {
            return None;
        }
        let (ctor, args) = self.call(value)?;
        let handler = match (family, self.name(ctor)?, args.as_slice()) {
            (Family::Http, "HTTPServer", [addr, h]) if self.t.ty(*addr) == "Tuple" => {
                let addr = self.t.list(*addr, "elts");
                let [host, port] = addr.as_slice() else {
                    return None;
                };
                self.bind_address(*host, *port)?;
                *h
            }
            (Family::Wsgi, "make_server", [host, port, h]) => {
                self.bind_address(*host, *port)?;
                *h
            }
            _ => return None,
        };
        if !same_binding(Some(entry), self.name(handler)) {
            return None;
        }
        if family == Family::Wsgi {
            if !matches!(obj.get("func"), None | Some(Value::Null))
                && field(obj, "func") != Some(entry)
            {
                return None;
            }
            return Some(Entry::Wsgi {
                application: def,
                clear: extra,
            });
        }
        let (base, helper) = if let Some(parent) = parent {
            let base = self.t.str_of(parent, "name")?;
            if reserved.contains(&base) || base == entry || base == server {
                return None;
            }
            let body = self.class(parent, "BaseHTTPRequestHandler")?;
            let [helper] = body.as_slice() else {
                return None;
            };
            if self.t.str_of(*helper, "name") != Some("_require_caller") {
                return None;
            }
            (base, Some(*helper))
        } else {
            ("BaseHTTPRequestHandler", None)
        };
        let methods = self.class(def, base)?;
        let selected = field(obj, "func")?;
        let mut names = std::collections::BTreeSet::new();
        let mut primary = None;
        for method in &methods {
            let name = self.t.str_of(*method, "name")?;
            if !http_command(name) || !names.insert(name) || self.plain(*method, 1).is_none() {
                return None;
            }
            if name == selected {
                primary = Some(*method);
            }
        }
        Some(Entry::Http(HttpEntry {
            methods,
            primary: primary?,
            helper,
            compare_digest,
        }))
    }

    fn bytes_result(&self, n: NodeId, empty: bool) -> bool {
        if self.t.ty(n) != "Return" {
            return false;
        }
        let Some(v) = self.t.node(n, "value") else {
            return false;
        };
        if self.t.ty(v) != "List" {
            return false;
        }
        let items = self.t.list(v, "elts");
        if items.is_empty() {
            return true;
        }
        let [item] = items.as_slice() else {
            return false;
        };
        self.t.ty(*item) == "Constant"
            && self
                .t
                .scalar(*item, "value")
                .and_then(|v| v.get("_bytes"))
                .and_then(Value::as_str)
                .is_some_and(|b| !empty || b.is_empty())
    }
    fn answer(&self, body: &[NodeId], family: Family, receiver: &str, deny: bool) -> bool {
        let [first, second] = body else { return false };
        let Some((func, args)) = self.expr(*first) else {
            return false;
        };
        match family {
            Family::Wsgi => {
                let [status, headers] = args.as_slice() else {
                    return false;
                };
                self.name(func) == Some(receiver)
                    && self.t.ty(*headers) == "List"
                    && self.t.list(*headers, "elts").is_empty()
                    && (if deny {
                        matches!(
                            self.literal(*status),
                            Some("401 Unauthorized" | "403 Forbidden")
                        )
                    } else {
                        self.literal(*status) == Some("200 OK")
                    })
                    && self.bytes_result(*second, deny)
            }
            Family::Http => {
                let [status] = args.as_slice() else {
                    return false;
                };
                if deny {
                    self.attr(func, "send_error").and_then(|v| self.name(v)) == Some(receiver)
                        && matches!(self.integer(*status), Some(401 | 403))
                        && self.t.ty(*second) == "Return"
                        && self.t.node(*second, "value").is_none()
                } else {
                    self.attr(func, "send_response").and_then(|v| self.name(v)) == Some(receiver)
                        && self.integer(*status) == Some(200)
                        && self.expr(*second).is_some_and(|(end, args)| {
                            args.is_empty()
                                && self.attr(end, "end_headers").and_then(|v| self.name(v))
                                    == Some(receiver)
                        })
                }
            }
        }
    }
    fn negative_test(&self, guard: NodeId) -> Option<(NodeId, Vec<NodeId>)> {
        if self.t.ty(guard) != "If" || !self.t.list(guard, "orelse").is_empty() {
            return None;
        }
        let test = self.t.node(guard, "test")?;
        if self.t.ty(test) != "UnaryOp" || self.t.ty(self.t.node(test, "op")?) != "Not" {
            return None;
        }
        Some((self.t.node(test, "operand")?, self.t.list(guard, "body")))
    }

    fn header_get(&self, read: NodeId, receiver: &str, carrier: &str) -> Option<()> {
        let (get, args) = self.call(read)?;
        let [key] = args.as_slice() else { return None };
        let headers = self.attr(get, "get")?;
        (self.name(self.attr(headers, "headers")?) == Some(receiver)
            && self.literal(*key)?.eq_ignore_ascii_case(carrier))
        .then_some(())
    }

    fn bare_return(&self, stmt: NodeId) -> bool {
        self.t.ty(stmt) == "Return" && self.t.node(stmt, "value").is_none()
    }

    fn bool_return(&self, stmt: NodeId, expected: bool) -> bool {
        self.t.ty(stmt) == "Return" && self.t.node(stmt, "value").is_some_and(|value| {
            self.t.ty(value) == "Constant"
                && matches!(self.t.scalar(value, "value"), Some(Value::Bool(b)) if *b == expected)
        })
    }

    fn send_error(&self, stmt: NodeId, receiver: &str) -> Option<()> {
        let (send, args) = self.expr(stmt)?;
        let [status] = args.as_slice() else {
            return None;
        };
        (self.name(self.attr(send, "send_error")?) == Some(receiver)
            && matches!(self.integer(*status), Some(401 | 403)))
        .then_some(())
    }

    fn helper_denial(&self, helper: NodeId, carrier: &str) -> Option<i64> {
        let receiver = self.plain(helper, 1)?[0];
        let body = self.t.list(helper, "body");
        let [guard, allow] = body.as_slice() else {
            return None;
        };
        let (test, denied) = self.negative_test(*guard)?;
        self.header_get(test, receiver, carrier)?;
        let [send, reject] = denied.as_slice() else {
            return None;
        };
        self.send_error(*send, receiver)?;
        (self.bool_return(*reject, false) && self.bool_return(*allow, true))
            .then(|| self.t.line(*guard))
    }

    fn path_attribute(&self, node: NodeId, receiver: &str) -> Option<()> {
        (self.name(self.attr(node, "path")?) == Some(receiver)).then_some(())
    }

    fn public_exit(&self, stmt: NodeId, receiver: &str, path: &str) -> Option<()> {
        if self.t.ty(stmt) != "If" || !self.t.list(stmt, "orelse").is_empty() {
            return None;
        }
        let comparison = self.t.node(stmt, "test")?;
        if self.t.ty(comparison) != "Compare" {
            return None;
        }
        let ops = self.t.list(comparison, "ops");
        let values = self.t.list(comparison, "comparators");
        let ([op], [value]) = (ops.as_slice(), values.as_slice()) else {
            return None;
        };
        self.path_attribute(self.t.node(comparison, "left")?, receiver)?;
        let body = self.t.list(stmt, "body");
        let [success @ .., exit] = body.as_slice() else {
            return None;
        };
        (self.t.ty(*op) == "Eq"
            && self.literal(*value) == Some(path)
            && self.answer(success, Family::Http, receiver, false)
            && self.bare_return(*exit))
        .then_some(())
    }

    fn compare_exit(&self, stmt: NodeId, receiver: &str, supplied: &str) -> Option<()> {
        let (test, body) = self.negative_test(stmt)?;
        let (func, args) = self.call(test)?;
        let [encoded, expected] = args.as_slice() else {
            return None;
        };
        let (encode, args) = self.call(*encoded)?;
        let [encoding] = args.as_slice() else {
            return None;
        };
        (self.name(func) == Some("compare_digest")
            && self.name(self.attr(encode, "encode")?) == Some(supplied)
            && self.literal(*encoding) == Some("utf-8")
            && self.t.ty(*expected) == "Constant"
            && self
                .t
                .scalar(*expected, "value")?
                .get("_bytes")?
                .as_str()
                .is_some()
            && self.answer(&body, Family::Http, receiver, true))
        .then_some(())
    }

    fn table_reply(&self, body: &[NodeId], receiver: &str) -> Option<()> {
        let [assign, respond, end] = body else {
            return None;
        };
        let (target, rhs) = self.assigned(*assign)?;
        let status = self.name(target)?;
        if status == receiver {
            return None;
        }
        let (get, args) = self.call(rhs)?;
        let [path, default] = args.as_slice() else {
            return None;
        };
        self.path_attribute(*path, receiver)?;
        let table = self.attr(get, "get")?;
        if self.t.ty(table) != "Dict"
            || self.integer(*default) != Some(404)
            || !self
                .t
                .list_holes(table, "keys")
                .iter()
                .all(|key| key.is_some_and(|k| self.literal(k).is_some()))
            || !self
                .t
                .list(table, "values")
                .iter()
                .all(|value| self.integer(*value) == Some(200))
        {
            return None;
        }
        let (send, args) = self.expr(*respond)?;
        let [sent] = args.as_slice() else { return None };
        let (finish, args) = self.expr(*end)?;
        (self.name(self.attr(send, "send_response")?) == Some(receiver)
            && self.name(*sent) == Some(status)
            && self.name(self.attr(finish, "end_headers")?) == Some(receiver)
            && args.is_empty())
        .then_some(())
    }

    fn http_body(
        &self,
        f: NodeId,
        entry: &HttpEntry,
        carrier: &str,
        public_path: Option<&str>,
    ) -> Option<i64> {
        let receiver = self.plain(f, 1)?[0];
        let body = self.t.list(f, "body");
        let mut rest = body.as_slice();
        if let Some(public_path) = public_path {
            let (public, after) = rest.split_first()?;
            self.public_exit(*public, receiver, public_path)?;
            rest = after;
        }
        if self.answer(rest, Family::Http, receiver, true) {
            return Some(self.t.line(rest[0]));
        }
        let mut supplied = None;
        if let Some((target, read)) = rest.first().and_then(|stmt| self.assigned(*stmt)) {
            let name = self.name(target)?;
            if name == receiver || name == "compare_digest" {
                return None;
            }
            self.header_get(read, receiver, carrier)?;
            supplied = Some(name);
            rest = &rest[1..];
        }
        let (guard, mut rest) = rest.split_first()?;
        let (test, denied) = self.negative_test(*guard)?;
        let line = if let Some(helper) = entry.helper {
            let [exit] = denied.as_slice() else {
                return None;
            };
            let (func, args) = self.call(test)?;
            if supplied.is_some()
                || !self.bare_return(*exit)
                || !args.is_empty()
                || self.name(self.attr(func, "_require_caller")?) != Some(receiver)
            {
                return None;
            }
            self.helper_denial(helper, carrier)?
        } else {
            if let Some(name) = supplied {
                if self.name(test) != Some(name) {
                    return None;
                }
            } else {
                self.header_get(test, receiver, carrier)?;
            }
            if !self.answer(&denied, Family::Http, receiver, true) {
                return None;
            }
            self.t.line(*guard)
        };
        // The missing-header path already returned. Admit this exact continuation
        // without using the comparison as evidence about a supplied value.
        if let Some(name) = supplied.filter(|_| entry.compare_digest) {
            let (check, after) = rest.split_first()?;
            self.compare_exit(*check, receiver, name)?;
            rest = after;
        }
        (self.answer(rest, Family::Http, receiver, false)
            || self.table_reply(rest, receiver).is_some())
        .then_some(line)
    }

    fn http_entry(
        &self,
        entry: &HttpEntry,
        carrier: &str,
        public_path: Option<&str>,
    ) -> Option<i64> {
        // An earlier request can invoke a sibling method on the same handler.
        // Closed sibling bodies preserve the receiver and its response hooks.
        for sibling in entry
            .methods
            .iter()
            .copied()
            .filter(|n| *n != entry.primary)
        {
            let receiver = self.plain(sibling, 1)?[0];
            if self.http_body(sibling, entry, carrier, None).is_none()
                && !self.answer(&self.t.list(sibling, "body"), Family::Http, receiver, false)
            {
                return None;
            }
        }
        self.http_body(entry.primary, entry, carrier, public_path)
    }

    fn wsgi_body(&self, f: NodeId, clear: bool, carrier: &str) -> Option<i64> {
        let params = self.plain(f, 2)?;
        let caller = params[0];
        let respond = params[1];
        let body = self.t.list(f, "body");
        if self.answer(&body, Family::Wsgi, respond, true) {
            return Some(self.t.line(body[0]));
        }
        let (guard, rest) = body.split_first()?;
        if !self.answer(rest, Family::Wsgi, respond, false) {
            return None;
        }
        let (test, denied) = self.negative_test(*guard)?;
        let (get, args) = self.call(test)?;
        let [key] = args.as_slice() else { return None };
        let obj = self.attr(get, "get")?;
        // wsgiref overlays CGI variables on a copy of ServerHandler.os_environ.
        // Headers containing punctuation can collide after CGI normalization.
        if !clear
            || self.name(obj) != Some(caller)
            || !carrier.bytes().all(|b| b.is_ascii_alphanumeric())
            || self.literal(*key)? != format!("HTTP_{}", carrier.to_ascii_uppercase())
        {
            return None;
        }
        let absent_branch = if self.answer(&denied, Family::Wsgi, respond, true) {
            Step::Deny
        } else {
            Step::Unresolved
        };
        (chain([absent_branch], Outcome::Unread) == Outcome::Denied).then(|| self.t.line(*guard))
    }
}

fn selected_joined_tree(sources: &SourceRows, path: &str) -> Option<Tree> {
    let row = sources.rows.iter().find(|row| row.path == path)?;
    if row.in_root || row.skipped || row.error.is_some() {
        return None;
    }
    source_tree(sources, path).ok()?.ok()
}

pub fn make(given: &Handed) -> Returned {
    let p = super::input(given)?;
    let scope = RuntimeScope::from_handed(given);
    let positive = (|| {
        let decl = json::parse_unique(&p.declaration).ok()?;
        if !matches!(
            field(&decl, "interpreter_release"),
            Some("3.11.18" | "3.12.3" | "3.12.16" | "3.13.18" | "3.14.8" | "3.14.10")
        ) {
            return None;
        }
        let obj = one(decl.get("app_objects")?)?;
        let cred = one(decl.get("credentials")?)?;
        if field(obj, "kind") != Some("app")
            || !matches!(obj.get("var"), None | Some(Value::Null))
            || field(cred, "id").is_none_or(str::is_empty)
            || field(cred, "carrier") != Some("header")
            || !matches!(p.loaded.decl.get("app_roots"),Some(Value::Arr(v)) if v.len()==1 && v[0].as_str()==Some("."))
            || !crate::trunk::walk_left_out::all_files_named(&p.walk_left_out)
        {
            return None;
        }
        let carrier = field(cred, "carrier_name")?;
        if carrier.is_empty()
            || !carrier
                .bytes()
                .all(|b| b.is_ascii_alphanumeric() || b == b'-')
        {
            return None;
        }
        let module = field(obj, "module")?;
        if !matches!(
            module,
            "app" | "application" | "main" | "server" | "service" | "wsgi_app"
        ) {
            return None;
        }
        // Only a module which cannot shadow a standard-library dependency may be credited.
        let names: Value =
            json::parse_unique(p.tables.get("interpreter-library-modules.json")?).ok()?;
        if names
            .get("names")
            .and_then(|v| match v {
                Value::Arr(m) => Some(m),
                _ => None,
            })?
            .iter()
            .any(|v| v.as_str() == Some(module))
        {
            return None;
        }
        let path = format!("{module}.py");
        let Entries::Handed(entries) = &p.entries else {
            return None;
        };
        let mut found = 0;
        for e in entries {
            let n = e.path.as_deref()?;
            if n == path {
                found += 1;
            } else if !matches!(
                n,
                "declaration.json"
                    | ".python-version"
                    | "pyproject.toml"
                    | "README.md"
                    | ".gitignore"
            ) {
                if !n.ends_with(".py") || scope.keeps_source_path(n) {
                    return None;
                }
            }
        }
        if found != 1
            || !p
                .files
                .iter()
                .any(|f| f.path.as_deref() == Some(path.as_str()) && f.word == "accepted")
            || p.files.iter().any(|f| {
                f.path
                    .as_deref()
                    .is_none_or(|n| n != path && scope.keeps_source_path(n))
            })
        {
            return None;
        }
        let selected_tree;
        let tree = if let Some(id) = p.loaded.view.trees.get(&path) {
            p.loaded.arenas.get(id)?
        } else {
            // The legacy root index treats "." as a literal component. The
            // exact root and singleton source checks above instead establish
            // which joined snapshot row this selected entry is allowed to read.
            selected_tree = selected_joined_tree(&p.loaded.sources, &path)?;
            &selected_tree
        };
        let read = Read { t: tree };
        let Value::Arr(public) = decl.get("public_routes")? else {
            return None;
        };
        // Older profiles understand an unqualified denial only. They must
        // leave an entry with an explicit public exemption unread.
        if !public.is_empty()
            && !super::kind_decl(given.kinds, KIND)
                .and_then(|kind| {
                    kind.operands
                        .iter()
                        .find(|operand| operand.name == "status_at_entry")
                })
                .and_then(|operand| operand.words.as_ref())
                .is_some_and(|words| words.iter().any(|word| word == PUBLIC_DENIAL))
        {
            return None;
        }
        let line = match read.selector(obj)? {
            Entry::Http(entry) => {
                let public_path = match public.as_slice() {
                    [] => None,
                    [route] => {
                        let method = field(obj, "func")?.strip_prefix("do_")?;
                        let path = field(route, "path")?;
                        if field(route, "method") != Some(method)
                            || !path.starts_with('/')
                            || !path
                                .bytes()
                                .all(|b| b.is_ascii_alphanumeric() || b"/-._~".contains(&b))
                        {
                            return None;
                        }
                        Some(path)
                    }
                    _ => return None,
                };
                read.http_entry(&entry, carrier, public_path)?
            }
            Entry::Wsgi { application, clear } if public.is_empty() => {
                read.wsgi_body(application, clear, carrier)?
            }
            Entry::Wsgi { .. } => return None,
        };
        let status = if public.is_empty() {
            "denied"
        } else {
            PUBLIC_DENIAL
        };
        Some((path, line, status))
    })();
    let (state, path, line, receipt) = match positive {
        Some((path, line, status)) => (
            status,
            Value::Str(path),
            Value::Int(line.to_string()),
            Value::Str(crate::sha256::hex(
                b"stdhttp.selected_entry/status_at_entry=denied/v1",
            )),
        ),
        None => ("unread", Value::Null, Value::Null, Value::Null),
    };
    finish(
        given.kinds,
        vec![Draft::known(
            KIND,
            vec![
                ("obligation", str_v("IDENT-1")),
                ("status_at_entry", str_v(state)),
                ("path", path),
                ("line", line),
                ("guard_receipt", receipt),
            ],
        )],
    )
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::k2::SourceRow;

    const HTTP: &str = include_str!("fixtures/http.json");
    const WSGI: &str = include_str!("fixtures/wsgi.json");

    fn run(form: Value, app: &str, carrier: &str) -> Option<i64> {
        let rows = SourceRows {
            rows: vec![SourceRow {
                path: "server.py".into(),
                sha256: Some("0".repeat(64)),
                in_root: true,
                skipped: false,
                bytes: None,
                tree: Some(form),
                error: None,
                line_starts: None,
            }],
        };
        let tree = source_tree(&rows, "server.py").ok()?.ok()?;
        let read = Read { t: &tree };
        let obj = json::parse_unique(app.as_bytes()).unwrap();
        match read.selector(&obj)? {
            Entry::Http(entry) => read.http_entry(&entry, carrier, None),
            Entry::Wsgi { application, clear } => read.wsgi_body(application, clear, carrier),
        }
    }
    fn module(form: &mut Value) -> &mut Vec<Value> {
        let Value::Obj(fields) = form else {
            panic!("module")
        };
        match &mut fields
            .iter_mut()
            .find(|(name, _)| name == "body")
            .unwrap()
            .1
        {
            Value::Arr(body) => body,
            _ => panic!("module body"),
        }
    }
    const HANDLER: &str = r#"{"name":"Handler","func":"do_GET"}"#;
    const APP: &str = r#"{"name":"application","func":null}"#;
    #[test]
    fn selected_joined_tree_requires_an_available_out_of_root_row() {
        let mut sources = SourceRows {
            rows: vec![SourceRow {
                path: "server.py".into(),
                sha256: Some("0".repeat(64)),
                in_root: false,
                skipped: false,
                bytes: None,
                tree: Some(json::parse_unique(HTTP.as_bytes()).unwrap()),
                error: None,
                line_starts: None,
            }],
        };
        assert!(selected_joined_tree(&sources, "server.py").is_some());
        assert!(selected_joined_tree(&sources, "other.py").is_none());

        sources.rows[0].skipped = true;
        assert!(selected_joined_tree(&sources, "server.py").is_none());

        sources.rows[0].skipped = false;
        sources.rows[0].error = Some(json::parse_unique(br#"{"kind":"SyntaxError"}"#).unwrap());
        assert!(selected_joined_tree(&sources, "server.py").is_none());

        sources.rows[0].error = None;
        sources.rows[0].in_root = true;
        assert!(selected_joined_tree(&sources, "server.py").is_none());
    }

    #[test]
    fn only_the_selected_guard_denies() {
        let parsed = |s: &str| json::parse_unique(s.as_bytes()).unwrap();
        assert_eq!(run(parsed(HTTP), HANDLER, "Authorization"), Some(5));
        assert_eq!(run(parsed(WSGI), APP, "Authorization"), Some(4));
        assert_eq!(run(parsed(HTTP), HANDLER, "X-Api-Key"), None);
        let dead = HTTP.replace(r#""_type":"Not""#, r#""_type":"UAdd""#);
        assert_eq!(run(parsed(&dead), HANDLER, "Authorization"), None);
        let wrong = WSGI.replace(r#""id":"application","ctx""#, r#""id":"other","ctx""#);
        assert_eq!(run(parsed(&wrong), APP, "Authorization"), None);
        let mut interrupted = parsed(HTTP);
        module(&mut interrupted).insert(2,parsed(r#"{"_type":"Raise","exc":null,"cause":null,"lineno":11,"col_offset":0,"end_lineno":11,"end_col_offset":5}"#));
        assert_eq!(run(interrupted, HANDLER, "Authorization"), None);
        let mut never_served = parsed(HTTP);
        module(&mut never_served).pop();
        assert_eq!(run(never_served, HANDLER, "Authorization"), None);
    }
    #[test]
    fn wsgi_headers_require_an_unambiguous_source() {
        let mut inherited = json::parse_unique(WSGI.as_bytes()).unwrap();
        let body = module(&mut inherited);
        body.remove(2);
        let Value::Obj(fields) = &mut body[0] else {
            panic!("import")
        };
        let Value::Arr(names) = &mut fields.iter_mut().find(|(k, _)| k == "names").unwrap().1
        else {
            panic!("names")
        };
        names.pop();
        assert_eq!(run(inherited, APP, "Authorization"), None);
        let collision = WSGI.replace("HTTP_AUTHORIZATION", "HTTP_X_API_KEY");
        assert_eq!(
            run(
                json::parse_unique(collision.as_bytes()).unwrap(),
                APP,
                "X-Api-Key"
            ),
            None
        );
    }
}
