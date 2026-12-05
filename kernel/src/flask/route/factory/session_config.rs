//! Topology-safe reads of a literal Flask session configuration update.
//! This tracks the source of SECRET_KEY without reading its value or attesting to deployment custody.
use super::{Ctx, Made, PyInput, Value, arg_value_pn, arg_value_ref};
use crate::k2::{NodeId, Tree};

fn source<'p>(p: &'p PyInput, path: &str, node: i64) -> Option<(&'p Tree, NodeId)> {
    let tree = p.loaded.arenas.get(p.loaded.view.trees.get(&path.to_owned())?)?;
    let index = crate::pysyn::node_index::number(tree)?;
    let at = index.iter().find(|(_, n)| i64::from(**n) == node)?.0;
    Some((tree, NodeId(*at)))
}

fn imported_at(cx: &Ctx, path: &str, t: &Tree, id: NodeId, qualified: &str) -> bool {
    let Some([line, column, _, _]) = t.pos(id) else { return false };
    let x = &cx.x;
    x.of("syn.reference").iter().any(|(rid, r)| {
        x.s(r, "path") == Some(path) && x.i(r, "line") == Some(line) && x.i(r, "col") == Some(column)
            && x.s(r, "form") == Some("subscript_on_chain")
            && cx.site(rid).and_then(|s| x.s(s, "target")) == Some("outside_input")
            && cx.resolved(rid, r).as_deref() == Some(qualified)
    })
}

fn environment_binding(cx: &Ctx, p: &PyInput, arg: &Made, call: &Made) -> bool {
    let read = || -> Option<()> {
        let x = &cx.x;
        let (rid, reference) = arg_value_ref(cx, arg)?;
        if x.s(reference, "form") != Some("name") {
            return None;
        }
        let binding = x.by_id(x.s(cx.site(rid)?, "site")?)?;
        let scope = x.s(binding, "scope")?;
        let name = x.s(binding, "name")?;
        let path = x.s(binding, "path")?;
        if !x.by_id(scope).is_some_and(|s| x.s(s, "scope_kind") == Some("module"))
            || cx.binding_count(scope, name) != Some(1)
            || x.s(binding, "construct") != Some("assign")
            || x.s(call, "path") != Some(path)
            || x.i(binding, "line")? >= x.i(call, "line")?
            || x.of("pysyn.module_name").iter().any(|(_, m)| x.s(m, "module") == Some("os"))
        {
            return None;
        }
        let st = x.by_id(x.s(binding, "statement")?)?;
        if !cx.top_level(st) {
            return None;
        }
        let (t, at) = source(p, path, x.i(st, "node")?)?;
        let value = t.node(at, "value")?;
        let target = t.list(at, "targets");
        let [target] = target.as_slice() else { return None };
        if t.ty(*target) != "Name" || t.str_of(*target, "id") != Some(name) || t.ty(value) != "Subscript" {
            return None;
        }
        let environment = t.node(value, "value")?;
        let key = t.node(value, "slice")?;
        (t.ty(environment) == "Attribute" && t.ty(key) == "Constant"
            && t.str_of(key, "value").is_some_and(|k| !k.is_empty())
            && imported_at(cx, path, t, environment, "os.environ")).then_some(())
    };
    read().is_some()
}

fn literal_value(cx: &Ctx, p: &PyInput, arg: &Made, matches: impl Fn(&Value) -> bool) -> bool {
    arg_value_pn(cx, arg).and_then(|(path, node)| source(p, path, node))
        .is_some_and(|(t, at)| t.ty(at) == "Constant" && t.scalar(at, "value").is_some_and(matches))
}

fn lifetime(cx: &Ctx, p: &PyInput, arg: &Made) -> bool {
    let read = || -> Option<()> {
        let (path, node) = arg_value_pn(cx, arg)?;
        let (t, at) = source(p, path, node)?;
        let key = t.list(at, "keywords");
        let [key] = key.as_slice() else { return None };
        let (_, call) = cx.call_at(path, node)?;
        let minutes = t.node(*key, "value")?;
        (t.ty(at) == "Call" && t.list(at, "args").is_empty()
            && t.str_of(*key, "arg") == Some("minutes")
            && cx.callee_outside(call) && cx.callee_resolved(call).as_deref() == Some("datetime.timedelta")
            && !cx.x.of("pysyn.module_name").iter().any(|(_, m)| cx.x.s(m, "module") == Some("datetime"))
            && t.ty(minutes) == "Constant"
            && matches!(t.scalar(minutes, "value"), Some(Value::Int(n)) if n.parse::<u32>().is_ok_and(|n| n <= 1440)))
            .then_some(())
    };
    read().is_some()
}

pub(super) fn reads_session_keyword(cx: &Ctx, p: &PyInput, arg: &Made, call: &Made, name: &str) -> bool {
    match name {
        "SECRET_KEY" => environment_binding(cx, p, arg, call),
        "SESSION_COOKIE_SECURE" | "SESSION_COOKIE_HTTPONLY" | "SESSION_REFRESH_EACH_REQUEST"
            | "REMEMBER_COOKIE_SECURE" | "REMEMBER_COOKIE_HTTPONLY" => {
                literal_value(cx, p, arg, |v| matches!(v, Value::Bool(_)))
            }
        "SESSION_COOKIE_SAMESITE" | "REMEMBER_COOKIE_SAMESITE" => {
            literal_value(cx, p, arg, |v| matches!(v.as_str(), Some("Strict" | "Lax" | "None")))
        }
        "SESSION_COOKIE_DOMAIN" | "SESSION_COOKIE_PATH" | "REMEMBER_COOKIE_PATH" | "REMEMBER_COOKIE_NAME" => {
            literal_value(cx, p, arg, |v| matches!(v, Value::Null) || v.as_str().is_some())
        }
        "PERMANENT_SESSION_LIFETIME" => lifetime(cx, p, arg),
        _ => false,
    }
}
