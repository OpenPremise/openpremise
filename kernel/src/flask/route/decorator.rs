//! THE THIRD GROUP: a view that stands under a GUARD DECORATOR of one written form (the kinds list's group 3B,
//! section 1, sentences (f1) to (f14) and (v1) to (v3)), and the five operands that say so: `decorator_guard`,
//! `decorator_count`, `decorator_key_declared`, `decorator_ends` and `decorator_ending`. The form is read from the
//! Python half's facts alone and no wider one: a decorator of any other writing reads not known under its named
//! construct, never false and never true by resemblance. No source is opened and no callee followed.
//!
//! The reads by node: a decorator's reference, a comparison's sides, an argument's value and a starred name are the
//! facts at the node the Python half names (`syn.node`, `syn.enclosure`). Two ties are by place, both the folder's:
//! THE TEST's TIE (`Ctx::test_comparison`, the bridge) and THE STATEMENT's VALUE LITERAL (`Module::value_literal`).

use super::*;

/// A guard decorator's def that is of the written form: its wrapper's key, and the ending of its wrapper's guard.
struct Gate {
    key: String,
    /// none for a library row's guard or an unread custom guard ending
    ending: Option<&'static str>,
    /// true only for a library row's guard (controls EXEMPT_METHODS on OPTIONS)
    is_library: bool,
}

/// The (path, node) a `syn.node` id names.
fn node_pn<'a>(cx: &Ctx<'a>, id: Option<&str>) -> Option<(&'a str, i64)> {
    let n = cx.x.by_id(id?)?;
    if n.kind != "syn.node" {
        return None;
    }
    Some((cx.x.s(n, "path")?, cx.x.i(n, "node")?))
}

/// The facts of a kind at a node of a file.
pub(super) fn at<'a, 'b>(cx: &'b Ctx<'a>, kind: &str, path: &str, node: i64) -> Vec<(&'b str, &'a Made)> {
    cx.x
        .of(kind)
        .iter()
        .filter(|(_, f)| cx.x.s(f, "path") == Some(path) && cx.x.i(f, "node") == Some(node))
        .map(|(i, f)| (i.as_str(), *f))
        .collect()
}

/// The one fact of a kind at the node a `syn.node` id names.
pub(super) fn one_at_node<'a, 'b>(cx: &'b Ctx<'a>, kind: &str, id: Option<&str>) -> Option<(&'b str, &'a Made)> {
    let (p, n) = node_pn(cx, id)?;
    match at(cx, kind, p, n).as_slice() {
        [one] => Some(*one),
        _ => None,
    }
}

/// The inner nodes of the enclosures of an ancestor at a node, of a class and a role.
fn enclosed<'a, 'b>(cx: &'b Ctx<'a>, path: &str, node: i64, class: &str, role: &str) -> Vec<&'a str> {
    let Some((anc, _)) = at(cx, "syn.node", path, node).first().copied() else { return Vec::new() };
    cx.x
        .of("syn.enclosure")
        .iter()
        .filter(|(_, e)| cx.x.s(e, "ancestor") == Some(anc) && cx.x.s(e, "ancestor_class") == Some(class) && cx.x.s(e, "role") == Some(role))
        .filter_map(|(_, e)| cx.x.s(e, "inner"))
        .collect()
}

/// The syn.binding a reference resolves to by its binding site, with the site.
fn bound<'a>(cx: &Ctx<'a>, rid: &str) -> Option<(&'a Made, &'a Made)> {
    let bs = cx.site(rid)?;
    let b = cx.x.by_id(cx.x.s(bs, "site")?)?;
    (b.kind == "syn.binding").then_some((bs, b))
}

fn id_of<'a, 'b>(cx: &'b Ctx<'a>, kind: &str, f: &'a Made) -> Option<&'b str> {
    cx.x.of(kind).iter().find(|(_, g)| std::ptr::eq(*g, f)).map(|(i, _)| i.as_str())
}

/// A def's statements of one body field, in their order, by owner_definition (owner_statement null).
fn def_body<'a, 'b>(cx: &'b Ctx<'a>, def_id: &str) -> Vec<(&'b str, &'a Made)> {
    let x = &cx.x;
    let mut b: Vec<(&'b str, &'a Made)> = x
        .of("syn.statement")
        .iter()
        .filter(|(_, s)| {
            x.s(s, "owner_definition") == Some(def_id) && matches!(x.v(s, "owner_statement"), Value::Null) && x.s(s, "body_field") == Some("body")
        })
        .map(|(i, s)| (i.as_str(), *s))
        .collect();
    b.sort_by_key(|(_, s)| x.i(s, "index").unwrap_or(-1));
    b
}

fn children<'a, 'b>(cx: &'b Ctx<'a>, sid: &str, field: &str) -> Vec<(&'b str, &'a Made)> {
    let x = &cx.x;
    let mut b: Vec<(&'b str, &'a Made)> = x
        .of("syn.statement")
        .iter()
        .filter(|(_, s)| x.s(s, "owner_statement") == Some(sid) && x.s(s, "body_field") == Some(field))
        .map(|(i, s)| (i.as_str(), *s))
        .collect();
    b.sort_by_key(|(_, s)| x.i(s, "index").unwrap_or(-1));
    b
}

fn params<'a, 'b>(cx: &'b Ctx<'a>, def_id: &str) -> Vec<&'a Made> {
    let x = &cx.x;
    let mut p: Vec<&'a Made> = x.of("syn.parameter").iter().filter(|(_, p)| x.s(p, "definition") == Some(def_id)).map(|(_, p)| *p).collect();
    p.sort_by_key(|p| x.i(p, "index").unwrap_or(-1));
    p
}

fn calls_of<'a, 'b>(cx: &'b Ctx<'a>, sid: &str) -> Vec<(&'b str, &'a Made)> {
    cx.x.of("syn.call").iter().filter(|(_, c)| cx.x.s(c, "statement") == Some(sid)).map(|(i, c)| (i.as_str(), *c)).collect()
}

fn exit_of<'a, 'b>(cx: &'b Ctx<'a>, sid: &str) -> Option<&'a Made> {
    let mut e = cx.x.of("syn.exit").iter().filter(|(_, e)| cx.x.s(e, "statement") == Some(sid));
    match (e.next(), e.next()) {
        (Some((_, one)), None) => Some(*one),
        _ => None,
    }
}

/// The value of a reference's binding site is a parameter's binding of `name` in the scope `opens`.
fn is_param_of(cx: &Ctx, rid: &str, opens: &str, name: &str) -> bool {
    let x = &cx.x;
    bound(cx, rid).is_some_and(|(bs, b)| {
        x.s(bs, "scope_found") == Some(opens)
            && x.s(bs, "target") == Some("binding_in_input")
            && x.s(b, "construct") == Some("parameter")
            && x.s(b, "name") == Some(name)
            && x.s(b, "scope") == Some(opens)
    })
}

/// (f2) and (f7) of a def: `Ok(true)` where its return annotation is known to be absent (`returns_annotated` false);
/// `Ok(false)` otherwise; `Err` where the checked list does not declare the operand (before the vocabulary unit).
fn no_return_annotation(cx: &Ctx, d: &Made, known: bool) -> Result<bool, ()> {
    if !known {
        return Err(());
    }
    Ok(cx.x.b(d, "returns_annotated") == Some(false))
}

/// The session name of the written form (f9): a one-part reference resolved `flask.session` by one unrenamed
/// `from flask import session` bound once in the module scope; never a module alias of flask.
fn session_of_form(cx: &Ctx, rid: &str, r: &Made) -> bool {
    let x = &cx.x;
    x.i(r, "parts") == Some(1)
        && x.s(r, "dotted") == Some("session")
        && cx.site(rid).is_some_and(|bs| x.s(bs, "qualified") == Some("flask.session") && x.s(bs, "target") == Some("outside_input"))
        && cx.from_import_once(rid)
        && bound(cx, rid).is_some_and(|(_, b)| {
            let (Some(p), Some(n)) = (x.s(b, "path"), x.i(b, "node")) else { return false };
            at(cx, "syn.import", p, n).iter().any(|(_, i)| x.s(i, "module") == Some("flask") && x.s(i, "imported") == Some("session"))
        })
}

/// `session.get(K)` of the written form (f9), the call with `statement` S_W: K's text.
fn session_get_of_form(cx: &Ctx, cid: &str, c: &Made, sw: &str) -> Option<String> {
    let x = &cx.x;
    if x.s(c, "dotted") != Some("session.get") || x.i(c, "parts") != Some(2) || x.s(c, "attr") != Some("get") {
        return None;
    }
    if x.i(c, "positional") != Some(1) || x.i(c, "keywords") != Some(0) || x.b(c, "has_star") != Some(false) || x.b(c, "has_double_star") != Some(false) {
        return None;
    }
    if x.s(c, "statement") != Some(sw) {
        return None;
    }
    let (rid, r) = cx.callee_of(c)?;
    if x.s(r, "root") != Some("session") || x.i(r, "parts") != Some(2) {
        return None;
    }
    let bs = cx.site(rid)?;
    if x.s(bs, "qualified") != Some("flask.session") || x.s(bs, "target") != Some("outside_input") || !cx.from_import_once(rid) {
        return None;
    }
    let (_, b) = bound(cx, rid)?;
    let (p, n) = (x.s(b, "path")?, x.i(b, "node")?);
    if !at(cx, "syn.import", p, n).iter().any(|(_, i)| x.s(i, "module") == Some("flask") && x.s(i, "imported") == Some("session")) {
        return None;
    }
    let args = cx.args(cid);
    let [a] = args.as_slice() else { return None };
    if x.i(a, "position") != Some(0) || !matches!(x.v(a, "keyword"), Value::Null) {
        return None;
    }
    cx.str_arg(a)
}

/// (f9) THE WRAPPER's TEST, by the bridge's tie and with its POLARITY: `Ok(Some(K))` where the test is one of the
/// three forms; `Ok(None)` where it is none of them (another form, the other polarity of one, a root `and` or `or`);
/// `Err(NotRead)` where the bridge picks none (a comparison of the file not known or with no place, or a gap of the
/// half that withholds one, or the widest not one) or the `not`'s operand fact is not there.
fn wrapper_test(cx: &Ctx, sw_id: &str, sw: &Made, first_body: &Made) -> Result<Option<String>, NotRead> {
    let x = &cx.x;
    let pl = cx.place(sw).ok_or(NotRead)?;
    let start = (x.i(first_body, "line").ok_or(NotRead)?, x.i(first_body, "col").ok_or(NotRead)?);
    let in_test = |f: &Made| -> bool {
        cx.inside(f, &pl)
            && match (x.i(f, "end_line"), x.i(f, "end_col")) {
                (Some(el), Some(ec)) => (el, ec) <= start,
                _ => false,
            }
    };
    let Some((_, cmp)) = cx.test_comparison(&pl.0, &in_test)? else { return Ok(None) };
    let test_calls: Vec<(&str, &Made)> = x.of("syn.call").iter().filter(|(_, c)| in_test(c)).map(|(i, c)| (i.as_str(), *c)).collect();
    let test_refs: Vec<(&str, &Made)> = x.of("syn.reference").iter().filter(|(_, r)| in_test(r)).map(|(i, r)| (i.as_str(), *r)).collect();
    let polarity = x.b(cmp, "polarity");
    match (x.s(cmp, "test_form"), x.i(cmp, "operators"), x.s(cmp, "first_operator"), polarity) {
        // not_get: `not` over the call, polarity false
        (Some("not"), Some(0), _, Some(false)) => {
            let Some((cid, c)) = cx.not_operand_call(cmp)? else { return Ok(None) };
            if test_calls.len() != 1 || test_refs.len() != 1 {
                return Ok(None);
            }
            Ok(session_get_of_form(cx, cid, c, sw_id))
        }
        // get_is_none: `is None`, polarity true; each side by its node
        (Some("compare"), Some(1), Some("Is"), Some(true)) => {
            let Some((cid, c)) = one_at_node(cx, "syn.call", x.s(cmp, "left")) else { return Ok(None) };
            let Some((_, none)) = one_at_node(cx, "syn.literal", x.s(cmp, "right")) else { return Ok(None) };
            if x.s(none, "literal_type") != Some("none") || test_calls.len() != 1 || test_refs.len() != 1 {
                return Ok(None);
            }
            Ok(session_get_of_form(cx, cid, c, sw_id))
        }
        // not_in: K `not in` session, polarity true; each side by its node
        (Some("compare"), Some(1), Some("NotIn"), Some(true)) => {
            let Some((_, k)) = one_at_node(cx, "syn.literal", x.s(cmp, "left")) else { return Ok(None) };
            let Some((rid, r)) = one_at_node(cx, "syn.reference", x.s(cmp, "right")) else { return Ok(None) };
            if x.s(k, "literal_type") != Some("str") || !test_calls.is_empty() || test_refs.len() != 1 {
                return Ok(None);
            }
            if x.s(r, "form") != Some("name") || x.s(r, "context") != Some("load") || !session_of_form(cx, rid, r) {
                return Ok(None);
            }
            Ok(x.s(k, "value_str").map(str::to_string))
        }
        _ => Ok(None),
    }
}

/// (f10) THE WRAPPER's ENDING, the one statement of S_W's body, NARROWED by the statement's form.
fn wrapper_ending(cx: &Ctx, m: &form::Module, bid: &str, b: &Made) -> Option<&'static str> {
    let x = &cx.x;
    let code = |l: &Made| x.s(l, "literal_type") == Some("int") && matches!(x.i(l, "value_int"), Some(401) | Some(403));
    let calls = calls_of(cx, bid);
    match x.s(b, "statement_class") {
        Some("Expr") => {
            let [(cid, c)] = calls.as_slice() else { return None };
            // THE STATEMENT IS THE CALL: the Expr's value, the one node directly under its `value` field by the Python
            // half's enclosures, is the call's own node. An expression that only holds the call (`False and
            // abort(401)`, `True or abort(401)`, `abort(401) if False else None`) puts no call there, and is not read
            let (Some(sp), Some(sn)) = (x.s(b, "path"), x.i(b, "node")) else { return None };
            let value = enclosed_next(cx, sp, sn, "Expr", "value");
            let [value] = value.as_slice() else { return None };
            if x.s(c, "path") != Some(sp) || node_pn(cx, Some(*value)) != Some((sp, x.i(c, "node")?)) {
                return None;
            }
            if x.s(c, "dotted") != Some("abort") || x.i(c, "parts") != Some(1) || x.i(c, "positional") != Some(1) || x.i(c, "keywords") != Some(0) {
                return None;
            }
            if x.b(c, "has_star") != Some(false) || x.b(c, "has_double_star") != Some(false) || !cx.flask_call(c, &["flask.abort"]) {
                return None;
            }
            let args = cx.args(cid);
            let [a] = args.as_slice() else { return None };
            let l = cx.literal(x.s(a, "literal"))?;
            (matches!(x.v(a, "keyword"), Value::Null) && x.s(a, "form") == Some("literal") && code(l)).then_some("abort")
        }
        Some("Return") => {
            let e = exit_of(cx, bid)?;
            if x.s(e, "exit_kind") != Some("return") {
                return None;
            }
            match x.s(e, "value_form") {
                Some("call") => {
                    let [(cid, c)] = calls.as_slice() else { return None };
                    if x.s(c, "dotted") != Some("redirect") || x.i(c, "parts") != Some(1) || x.i(c, "positional") != Some(1) || x.i(c, "keywords") != Some(0) {
                        return None;
                    }
                    if x.b(c, "has_star") != Some(false) || x.b(c, "has_double_star") != Some(false) || !cx.flask_call(c, &["flask.redirect"]) {
                        return None;
                    }
                    let args = cx.args(cid);
                    let [a] = args.as_slice() else { return None };
                    if !matches!(x.v(a, "keyword"), Value::Null) {
                        return None;
                    }
                    let loc = cx.str_arg(a)?;
                    let rest = loc.strip_prefix('/')?;
                    (!rest.is_empty() && rest.bytes().all(|c| c.is_ascii_alphanumeric() || c == b'-' || c == b'_' || c == b'/'))
                        .then_some("return_redirect")
                }
                Some("container_literal") => {
                    // THE TUPLE IS THE RETURN's VALUE LITERAL (the folder's tie by end place, `Module::value_literal`),
                    // and THE ENDING OPENS IT: its items are the literals whose `parent` is its id, by `index`
                    if !calls.is_empty() {
                        return None;
                    }
                    let pl = cx.place(b)?;
                    if x.of("syn.reference").iter().any(|(_, r)| cx.inside(r, &pl)) {
                        return None;
                    }
                    let t = m.value_literal(b)?;
                    if x.s(t, "literal_type") != Some("tuple") || x.b(t, "all_items_literal") != Some(true) || x.i(t, "items") != Some(2) {
                        return None;
                    }
                    let tid = id_of(cx, "syn.literal", t)?;
                    let mut items: Vec<&Made> = x.of("syn.literal").iter().filter(|(_, l)| x.s(l, "parent") == Some(tid)).map(|(_, l)| *l).collect();
                    items.sort_by_key(|l| x.i(l, "index").unwrap_or(-1));
                    let [text, status] = items.as_slice() else { return None };
                    let text_ok = x.i(text, "index") == Some(0)
                        && x.s(text, "literal_type") == Some("str")
                        && x.s(text, "value_str").is_some_and(|t| (1..=32).contains(&t.len()) && t.bytes().all(|c| c.is_ascii_alphanumeric()));
                    (text_ok && x.i(status, "index") == Some(1) && code(status)).then_some("return_literal")
                }
                _ => None,
            }
        }
        _ => None,
    }
}

/// (f1) to (f13) of a def bound by the syn.binding `gb`: `Ok(Gate)` where it is a guard decorator of the written form;
/// `Err(word)` where it is not, or cannot be read: `DecoratorFormUnread` for every other writing, `SyntaxGap` where
/// the bridge picks none, `DecoratorFactMissing` where every other condition holds and the return annotation's
/// operand is not declared.
fn guard_def(cx: &Ctx, m: &form::Module, gb: &Made, view: &Made, annotation_known: bool, assumed: &mut Vec<AssumedSite>) -> Result<Gate, Word> {
    let x = &cx.x;
    let un = Word::DecoratorFormUnread;
    let mut local_assumed: Vec<AssumedSite> = Vec::new();
    let app = cx.app.as_ref().ok_or(un)?;
    // (f1), (f12): D at the binding's place, a module-level FunctionDef of the application's module (or, for a
    // factory application, of the guard's own module); G there
    let guard_scope = if app.factory.is_some() {
        let sc = x.s(gb, "scope").ok_or(un)?;
        if !x.by_id(sc).is_some_and(|s| x.s(s, "scope_kind") == Some("module")) {
            return Err(un);
        }
        sc
    } else {
        app.module_scope.as_str()
    };
    if x.s(gb, "construct") != Some("function_def") || x.s(gb, "scope") != Some(guard_scope) {
        return Err(un);
    }
    let (path, node, gname) = (x.s(gb, "path").ok_or(un)?, x.i(gb, "node").ok_or(un)?, x.s(gb, "name").ok_or(un)?);
    let d_id = x.s(gb, "statement").ok_or(un)?;
    let d = x.by_id(d_id).ok_or(un)?;
    if x.s(d, "statement_class") != Some("FunctionDef") || x.s(d, "body_field") != Some("module") || !cx.top_level(d) {
        return Err(un);
    }
    if x.s(d, "path") != Some(path) || x.i(d, "node") != Some(node) || x.by_id(guard_scope).and_then(|s| x.s(s, "path")) != Some(path) {
        return Err(un);
    }
    let gs = at(cx, "syn.definition", path, node);
    let [(g_id, g)] = gs.as_slice() else { return Err(un) };
    let (g_id, g) = (*g_id, *g);
    // the tie of (f12), M3: the binding's node, name and scope are G's node, name and bound_in
    if x.s(g, "name") != Some(gname) || x.s(g, "bound_in") != Some(guard_scope) {
        return Err(un);
    }
    // a def with PEP 695 type parameters: assumed guard_form if the rest of the guard passes
    if x.s(g, "definition_kind") != Some("function")
        || x.s(g, "written_in") != Some(guard_scope)
        || x.b(g, "is_async") != Some(false)
        || x.b(g, "is_generator") != Some(false)
    {
        return Err(un);
    }
    match x.i(g, "type_params") {
        Some(0) => {}
        Some(n) if n > 0 => local_assumed.push(assumed_site_of(x, SHAPE_GUARD_FORM, g)),
        _ => return Err(un),
    }
    if x.of("syn.decorator").iter().any(|(_, dd)| x.s(dd, "definition") == Some(g_id)) {
        return Err(un);
    }
    let g_opens = x.s(g, "opens").ok_or(un)?;
    // (f2): one parameter `view`
    let gp = params(cx, g_id);
    let [p] = gp.as_slice() else { return Err(un) };
    if x.s(p, "name") != Some("view")
        || x.s(p, "parameter_kind") != Some("positional_or_keyword")
        || x.i(p, "index") != Some(0)
        || x.b(p, "has_default") != Some(false)
        || x.b(p, "has_annotation") != Some(false)
    {
        return Err(un);
    }
    // (f3): two statements, the wrapper's statement and `return`
    let gbody = def_body(cx, g_id);
    let [(ws_id, ws), (gr_id, gr)] = gbody.as_slice() else { return Err(un) };
    let (ws_id, ws, gr_id, gr) = (*ws_id, *ws, *gr_id, *gr);
    if x.i(ws, "index") != Some(0) || x.s(ws, "statement_class") != Some("FunctionDef") {
        return Err(un);
    }
    if x.i(gr, "index") != Some(1) || x.s(gr, "statement_class") != Some("Return") || x.b(gr, "is_last") != Some(true) {
        return Err(un);
    }
    // (f5): W at the wrapper's statement's place, and the binding it makes
    let wsd = at(cx, "syn.definition", path, x.i(ws, "node").ok_or(un)?);
    let [(w_id, w)] = wsd.as_slice() else { return Err(un) };
    let (w_id, w) = (*w_id, *w);
    if x.s(w, "name") != Some("wrapper")
        || x.s(w, "definition_kind") != Some("function")
        || x.s(w, "written_in") != Some(g_opens)
        || x.b(w, "is_async") != Some(false)
        || x.b(w, "is_generator") != Some(false)
    {
        return Err(un);
    }
    match x.i(w, "type_params") {
        Some(0) => {}
        Some(n) if n > 0 => local_assumed.push(assumed_site_of(x, SHAPE_GUARD_FORM, w)),
        _ => return Err(un),
    }
    let w_opens = x.s(w, "opens").ok_or(un)?;
    let wb: Vec<&str> = x
        .of("syn.binding")
        .iter()
        .filter(|(_, b)| x.s(b, "statement") == Some(ws_id) && x.s(b, "construct") == Some("function_def"))
        .filter(|(_, b)| x.s(b, "name") == Some("wrapper") && x.s(b, "scope") == Some(g_opens))
        .map(|(i, _)| i.as_str())
        .collect();
    let [w_binding] = wb.as_slice() else { return Err(un) };
    // (f4): `return wrapper`, the value by the return's `value` enclosure
    let e = exit_of(cx, gr_id).ok_or(un)?;
    if x.s(e, "exit_kind") != Some("return") || x.s(e, "value_form") != Some("name") || !calls_of(cx, gr_id).is_empty() {
        return Err(un);
    }
    let inner = enclosed(cx, path, x.i(gr, "node").ok_or(un)?, "Return", "value");
    let [inner] = inner.as_slice() else { return Err(un) };
    let (rid, r) = one_at_node(cx, "syn.reference", Some(inner)).ok_or(un)?;
    if x.s(r, "form") != Some("name") || x.i(r, "parts") != Some(1) || x.s(r, "dotted") != Some("wrapper") {
        return Err(un);
    }
    let (bs, _) = bound(cx, rid).ok_or(un)?;
    if x.s(bs, "scope_found") != Some(g_opens) || x.s(bs, "target") != Some("binding_in_input") || x.s(bs, "site") != Some(*w_binding) {
        return Err(un);
    }
    // (f6): one decorator on W, `functools.wraps(view)`
    let wd: Vec<&Made> = x.of("syn.decorator").iter().filter(|(_, dd)| x.s(dd, "definition") == Some(w_id)).map(|(_, dd)| *dd).collect();
    let [wd] = wd.as_slice() else { return Err(un) };
    if x.i(wd, "index") != Some(0)
        || x.b(wd, "is_call") != Some(true)
        || x.s(wd, "form") != Some("call")
        || x.i(wd, "parts") != Some(2)
        || x.s(wd, "dotted") != Some("functools.wraps")
        || x.s(wd, "root") != Some("functools")
        || x.s(wd, "last") != Some("wraps")
    {
        return Err(un);
    }
    let (wcid, wc) = cx.call_at(path, x.i(wd, "node").ok_or(un)?).ok_or(un)?;
    if x.i(wc, "positional") != Some(1) || x.i(wc, "keywords") != Some(0) || x.b(wc, "has_star") != Some(false) || x.b(wc, "has_double_star") != Some(false) {
        return Err(un);
    }
    let (frid, _) = cx.callee_of(wc).ok_or(un)?;
    let (fbs, fb) = bound(cx, frid).ok_or(un)?;
    if x.s(fbs, "name") != Some("functools") || x.s(fbs, "target") != Some("outside_input") || x.s(fbs, "qualified") != Some("functools") {
        return Err(un);
    }
    let (fp, fnode) = (x.s(fb, "path").ok_or(un)?, x.i(fb, "node").ok_or(un)?);
    let imp_ok = at(cx, "syn.import", fp, fnode).iter().any(|(_, i)| {
        x.s(i, "form") == Some("import") && x.s(i, "module") == Some("functools") && x.s(i, "local") == Some("functools")
    });
    if !imp_ok || !cx.registration_binding_ready(fb, view) || cx.binding_count(guard_scope, "functools") != Some(1) || x.s(fb, "scope") != Some(guard_scope) {
        return Err(un);
    }
    let wargs = cx.args(wcid);
    let [wa] = wargs.as_slice() else { return Err(un) };
    if x.i(wa, "position") != Some(0) || x.s(wa, "form") != Some("name") || !matches!(x.v(wa, "keyword"), Value::Null) {
        return Err(un);
    }
    let (vrid, vr) = one_at_node(cx, "syn.reference", x.s(wa, "value")).ok_or(un)?;
    if x.s(vr, "form") != Some("name") || x.i(vr, "parts") != Some(1) || x.s(vr, "dotted") != Some("view") || !is_param_of(cx, vrid, g_opens, "view") {
        return Err(un);
    }
    // (f7): `*args, **kwargs`
    let wp = params(cx, w_id);
    let [pa, pk] = wp.as_slice() else { return Err(un) };
    if x.s(pa, "name") != Some("args")
        || x.s(pa, "parameter_kind") != Some("var_positional")
        || x.b(pa, "has_annotation") != Some(false)
        || x.s(pk, "name") != Some("kwargs")
        || x.s(pk, "parameter_kind") != Some("var_keyword")
        || x.b(pk, "has_annotation") != Some(false)
    {
        return Err(un);
    }
    // (f8): the wrapper's guard S_W and `return view(*args, **kwargs)`
    let wbody = def_body(cx, w_id);
    let [(sw_id, sw), (wr_id, wr)] = wbody.as_slice() else { return Err(un) };
    let (sw_id, sw, wr_id, wr) = (*sw_id, *sw, *wr_id, *wr);
    if x.i(sw, "index") != Some(0) || x.s(sw, "statement_class") != Some("If") || x.i(wr, "index") != Some(1) || x.s(wr, "statement_class") != Some("Return") {
        return Err(un);
    }
    if !children(cx, sw_id, "orelse").is_empty() {
        return Err(un);
    }
    // (f10): S_W's body is exactly one statement, the ending
    let swb = children(cx, sw_id, "body");
    let [(b_id, b)] = swb.as_slice() else { return Err(un) };
    if x.i(b, "index") != Some(0) || x.b(b, "is_last") != Some(true) || !matches!(x.v(b, "owner_definition"), Value::Null) {
        return Err(un);
    }
    // (f9): the test, by the bridge, with its polarity
    let key = match wrapper_test(cx, sw_id, sw, b) {
        Err(NotRead) => return Err(Word::SyntaxGap),
        Ok(None) => return Err(un),
        Ok(Some(k)) => k,
    };
    // The refusal is the branch's own ending. A call nested in an expression can be
    // unreachable, deferred or rebound even when its spelling is exactly `abort`.
    let ending = wrapper_ending(cx, m, b_id, b).ok_or(un)?;
    // (f11): `return view(*args, **kwargs)`
    let e = exit_of(cx, wr_id).ok_or(un)?;
    if x.s(e, "exit_kind") != Some("return") || x.s(e, "value_form") != Some("call") || x.i(e, "parts") != Some(0) {
        return Err(un);
    }
    let rc = calls_of(cx, wr_id);
    let [(vcid, vc)] = rc.as_slice() else { return Err(un) };
    if x.s(vc, "dotted") != Some("view")
        || x.i(vc, "parts") != Some(1)
        || x.i(vc, "positional") != Some(0)
        || x.i(vc, "keywords") != Some(0)
        || x.b(vc, "has_star") != Some(true)
        || x.b(vc, "has_double_star") != Some(true)
    {
        return Err(un);
    }
    let inner = enclosed(cx, path, x.i(wr, "node").ok_or(un)?, "Return", "value");
    let at_value = inner.as_slice() == [at(cx, "syn.node", path, x.i(vc, "node").ok_or(un)?).first().map(|(i, _)| *i).ok_or(un)?];
    let (crid, _) = cx.callee_of(vc).ok_or(un)?;
    if !at_value || !is_param_of(cx, crid, g_opens, "view") {
        return Err(un);
    }
    let va = cx.args(vcid);
    let [star, dstar] = va.as_slice() else { return Err(un) };
    let (star, dstar) = if x.b(star, "is_star") == Some(true) { (star, dstar) } else { (dstar, star) };
    if x.b(star, "is_star") != Some(true) || x.s(star, "form") != Some("starred") || x.i(star, "parts") != Some(0) {
        return Err(un);
    }
    let (sp, sn) = node_pn(cx, x.s(star, "value")).ok_or(un)?;
    let under = enclosed(cx, sp, sn, "Starred", "value");
    let [under] = under.as_slice() else { return Err(un) };
    let (arid, ar) = one_at_node(cx, "syn.reference", Some(under)).ok_or(un)?;
    if x.s(ar, "dotted") != Some("args") || x.s(ar, "form") != Some("name") || !is_param_of(cx, arid, w_opens, "args") {
        return Err(un);
    }
    if x.b(dstar, "is_double_star") != Some(true) || x.s(dstar, "form") != Some("name") || x.i(dstar, "parts") != Some(1) || x.s(dstar, "dotted") != Some("kwargs") {
        return Err(un);
    }
    let (krid, kr) = one_at_node(cx, "syn.reference", x.s(dstar, "value")).ok_or(un)?;
    if x.s(kr, "dotted") != Some("kwargs") || !is_param_of(cx, krid, w_opens, "kwargs") {
        return Err(un);
    }
    // (f2) and (f7), the return annotations: from the vocabulary unit on; before it, not known
    match (no_return_annotation(cx, g, annotation_known), no_return_annotation(cx, w, annotation_known)) {
        (Ok(true), Ok(true)) => {}
        (Ok(_), Ok(_)) => return Err(un),
        _ => return Err(Word::DecoratorFactMissing),
    }
    assumed.extend(local_assumed);
    Ok(Gate { key, ending: Some(ending), is_library: false })
}

/// The five operands of a view, each with its word where it is written null because it is not known (the four that
/// follow `decorator_guard` have no not-known null of their own but where the view is gapped: then all five are null
/// under the syntax gap, `decorator_guard` too where the registrations are the only decorators read), and whether the view is under guard decorators of
/// the written form (`Some(true)`), under registrations alone (`Some(false)`), or not known (`None`).
#[allow(clippy::too_many_arguments)]
pub(super) fn decorator_values(
    cx: &Ctx,
    m: Option<&form::Module>,
    v: &Made,
    def_id: &str,
    reg_decorators: &BTreeSet<(String, i64)>,
    direct_views: &BTreeSet<String>,
    views: &BTreeMap<String, i64>,
    keys: &super::SessionKeys,
    tested: &mut Option<Vec<(String, String)>>,
    preserving: &BTreeSet<(String, i64)>,
    lib: &LibGuards,
    lib_out: &mut LibOut,
) -> (Option<bool>, Vec<(&'static str, Value, Option<Word>)>) {
    let x = &cx.x;
    let mut out: Vec<(&'static str, Value, Option<Word>)> = Vec::new();
    let mut decs: Vec<&Made> = x.of("syn.decorator").iter().filter(|(_, d)| x.s(d, "definition") == Some(def_id)).map(|(_, d)| *d).collect();
    decs.retain(|d| !preserving.contains(&(def_id.to_string(), x.i(d, "index").unwrap_or(-1))));
    decs.sort_by_key(|d| x.i(d, "index").unwrap_or(-1));
    let is_reg = |d: &Made| reg_decorators.contains(&(def_id.to_string(), x.i(d, "index").unwrap_or(-1)));
    // a gap of the Python half over the view's file or scope: nothing of it is read, so the absence of a decorator
    // fact there says nothing; tested before the registrations alone are read as the view's only decorators
    let path = x.s(v, "path").unwrap_or("");
    let opens = x.s(v, "opens").unwrap_or("");
    let gapped = x.of("syn.gap").iter().any(|(_, g)| {
        (x.s(g, "withholds_path") == Some(path) && matches!(x.s(g, "extent"), Some("file") | Some("module"))) || x.s(g, "withholds_scope") == Some(opens)
    });
    if gapped {
        for n in ["decorator_count", "decorator_key_declared", "decorator_ends", "decorator_ending"] {
            out.push((n, Value::Null, Some(Word::SyntaxGap)));
        }
    }
    if decs.iter().all(|d| is_reg(d)) {
        if gapped {
            out.push(("decorator_guard", Value::Null, Some(Word::SyntaxGap)));
            return (None, out);
        }
        out.push(("decorator_guard", Value::Bool(false), None));
        return (Some(false), out);
    }
    let annotation_known = x.knows("syn.definition", &["returns_annotated"]).is_ok();
    let mut words: BTreeSet<Word> = BTreeSet::new();
    // before the vocabulary unit, every view that holds a decorator other than a read registration's (GROUP-3B.md)
    if !annotation_known {
        words.insert(Word::DecoratorFactMissing);
    }
    if gapped {
        words.insert(Word::SyntaxGap);
    }
    // (v1): one read registration, at index 0 (or a direct `add_url_rule` / `route(...)(fn)` registration,
    // which registers after every decorator on the view has run, so `top = -1`)
    let regs: Vec<i64> = decs.iter().filter(|d| is_reg(d)).filter_map(|d| x.i(d, "index")).collect();
    let is_direct = regs.is_empty() && direct_views.contains(def_id);
    let top = if is_direct { -1 } else { regs.iter().copied().min().unwrap_or(i64::MAX) };
    // two or more read registrations stand only where they are the stack's first decorators, in a run (one view under
    // two routes); registrations apart from each other are not read
    let mut sorted_regs = regs.clone();
    sorted_regs.sort();
    if regs.len() >= 2 && !sorted_regs.iter().enumerate().all(|(i, r)| i64::try_from(i).is_ok_and(|i| i == *r)) {
        words.insert(Word::DecoratorStackUnread);
    }
    let above = decs.iter().any(|d| x.i(d, "index").is_some_and(|i| i < top));
    if above {
        words.insert(Word::DecoratorAboveRegistration);
    }
    if regs.len() == 1 && top != 0 && !above {
        words.insert(Word::DecoratorStackUnread);
    }
    // (v2): one or two bare names of guard decorators below it, and no other decorator
    let below: Vec<&Made> = decs.iter().filter(|d| !is_reg(d) && x.i(d, "index").is_some_and(|i| i > top)).copied().collect();
    if below.len() >= 3 {
        words.insert(Word::DecoratorCountOver);
    }
    let mut gates: Vec<(i64, String, Gate)> = Vec::new();
    let mut dec_assumed: Vec<AssumedSite> = Vec::new();
    // every decorator that is no read registration, above it or below, is read for its words; only those below can be
    // a guard decorator the route stands under
    let others: Vec<&Made> = decs.iter().filter(|d| !is_reg(d)).copied().collect();
    for d in &others {
        let index = x.i(d, "index").unwrap_or(-1);
        if x.b(d, "is_call") != Some(false) {
            words.insert(Word::DecoratorCalled);
            continue;
        }
        let (Some(dp), Some(dn)) = (x.s(d, "path"), x.i(d, "node")) else {
            words.insert(Word::DecoratorFormUnread);
            continue;
        };
        let refs = at(cx, "syn.reference", dp, dn);
        let [(rid, _)] = refs.as_slice() else {
            words.insert(Word::DecoratorFormUnread);
            continue;
        };
        // Read-contradicts first: repeated binding or direct store through the module stays hard-refused;
        // indirect module aliasing alone emits guard_indirect_store.
        let mut hard_rebound = false;
        let mut alias_sites: Vec<(String, i64)> = Vec::new();
        if let Some(bs) = cx.site(rid)
            && let (Some(sc), Some(nm)) = (x.s(bs, "scope_found"), x.s(bs, "name"))
        {
            if cx.binding_count(sc, nm).is_some_and(|c| c > 1) || cx.direct_written_through_module(sc, nm) {
                hard_rebound = true;
            } else {
                alias_sites = cx.module_alias_places(sc);
            }
        }
        if hard_rebound {
            words.insert(Word::DecoratorNameRebound);
            continue;
        }
        for (path, line) in alias_sites {
            dec_assumed.push(AssumedSite { shape: SHAPE_GUARD_INDIRECT_STORE, path, line });
        }
        let Some((_, b)) = bound(cx, rid) else {
            words.insert(Word::DecoratorFormUnread);
            continue;
        };
        if !cx.registration_binding_ready(b, v) {
            words.insert(Word::DecoratorFormUnread);
            continue;
        }
        if matches!(x.s(b, "construct"), Some("import") | Some("import_dotted_head") | Some("import_from") | Some("import_submodule_side")) {
            // A ROW OF THE LIBRARY GUARDS' TABLE: a guard of that row where every condition it names reads safe;
            // otherwise null under the word, its gap naming the first condition not safe
            if let Some(row) = library_row(cx, lib, d, rid, refs[0].1, b) {
                let mut blocked = false;
                if let Some(off) = &lib.check.hard {
                    words.insert(Word::DecoratorDefElsewhere);
                    lib_out.off = Some(off.clone());
                    blocked = true;
                }
                if let Some((sw, off)) = &lib.setup_off {
                    words.insert(*sw);
                    if *sw == Word::DecoratorDefElsewhere {
                        if lib_out.off.is_none() {
                            lib_out.off = Some(off.clone());
                        }
                    } else {
                        lib_out.setup_off = Some(off.clone());
                    }
                    blocked = true;
                }
                if !blocked && index > top {
                    let dotted = x.s(d, "dotted").unwrap_or("").to_string();
                    lib_out.names.push((dotted.clone(), row.name.clone()));
                    dec_assumed.extend(lib.check.assumed.iter().cloned());
                    gates.push((index, dotted, Gate { key: row.key.clone(), ending: None, is_library: true }));
                }
                continue;
            }
            words.insert(Word::DecoratorDefElsewhere);
            continue;
        }
        if x.s(d, "form") != Some("name") || x.i(d, "parts") != Some(1) {
            words.insert(Word::DecoratorFormUnread);
            continue;
        }
        let (Some(scope), Some(name)) = (x.s(b, "scope"), x.s(b, "name")) else {
            words.insert(Word::DecoratorFormUnread);
            continue;
        };
        if cx.binding_count(scope, name).is_some_and(|c| c > 1) {
            words.insert(Word::DecoratorNameRebound);
            continue;
        }
        if cx.binding_count(scope, name) != Some(1) {
            words.insert(Word::DecoratorFormUnread);
            continue;
        }
        let Some(m) = m else {
            words.insert(Word::DecoratorFormUnread);
            continue;
        };
        // (f14): every reference to G's binding is a bare-name decorator below a read registration of a view, and
        // D stands above every view's def statement that names it
        let Some(gb_id) = id_of(cx, "syn.binding", b) else {
            words.insert(Word::DecoratorFormUnread);
            continue;
        };
        // (8c) made whole, (v2): a reference to G's binding other than as the bare name of a decorator of a def: the
        // guard decorator's object handed on or written; `decorator_guard` and the four under it are null
        let bare_decorator = |r| {
            let (Some(rp), Some(rn)) = (x.s(r, "path"), x.i(r, "node")) else { return false };
            at(cx, "syn.decorator", rp, rn)
                .iter()
                .any(|(_, dd)| x.b(dd, "is_call") == Some(false) && x.s(dd, "form") == Some("name") && x.i(dd, "parts") == Some(1))
        };
        // and read through its module from another place, by the resolved name (`Ctx::through_module`);
        // bare module aliasing is handled above under guard_indirect_store
        let handed = x.of("syn.reference").iter().filter(|(rid, _)| cx.site(rid).and_then(|bs| x.s(bs, "site")) == Some(gb_id)).any(|(_, r)| !bare_decorator(*r))
            || cx.through_module(scope, name).iter().any(|(_, r, _)| !bare_decorator(*r));
        if handed {
            words.insert(Word::ViewObjectWritten);
        }
        let d_stmt = x.s(b, "statement").and_then(|s| x.by_id(s));
        let d_index = d_stmt.and_then(|s| x.i(s, "index"));
        let d_path = d_stmt.and_then(|s| x.s(s, "path"));
        let d_line = d_stmt.and_then(|s| x.i(s, "line"));
        let is_factory = cx.app.as_ref().is_some_and(|a| a.factory.is_some());
        let uses_ok = x.of("syn.reference").iter().filter(|(rid, _)| cx.site(rid).and_then(|bs| x.s(bs, "site")) == Some(gb_id)).all(|(_, r)| {
            let (Some(rp), Some(rn)) = (x.s(r, "path"), x.i(r, "node")) else { return false };
            at(cx, "syn.decorator", rp, rn).iter().any(|(_, dd)| {
                let on = x.s(dd, "definition").unwrap_or("");
                x.b(dd, "is_call") == Some(false)
                    && x.s(dd, "form") == Some("name")
                    && x.i(dd, "parts") == Some(1)
                    && views.contains_key(on)
                    && x.i(dd, "index").is_some_and(|i| {
                        reg_decorators.iter().filter(|(vd, _)| vd == on).all(|(_, ri)| i > *ri)
                    })
                    && {
                        let vst = x.by_id(on).and_then(|vf| x.s(vf, "path").zip(x.i(vf, "node"))).and_then(|(p, n)| cx.statement_at(p, n)).map(|(_, s)| s);
                        if is_factory {
                            let vp = vst.and_then(|s| x.s(s, "path"));
                            let vl = vst.and_then(|s| x.i(s, "line"));
                            d_path.is_some() && d_path == vp && matches!((d_line, vl), (Some(a), Some(b)) if a < b)
                        } else {
                            let vi = vst.and_then(|s| x.i(s, "index"));
                            matches!((d_index, vi), (Some(a), Some(b)) if a < b)
                        }
                    }
            })
        });
        if !uses_ok {
            words.insert(Word::DecoratorFormUnread);
            continue;
        }
        match guard_def(cx, m, b, v, annotation_known, &mut dec_assumed) {
            Ok(g) if index > top => gates.push((index, x.s(d, "dotted").unwrap_or("").to_string(), g)),
            Ok(_) => {}
            Err(w) => {
                words.insert(w);
            }
        }
    }
    // (v3): the view a plain function; where it is not, the word is printed whatever else is (it is never true)
    let plain = x.b(v, "is_async") == Some(false) && x.b(v, "is_generator") == Some(false);
    if !plain {
        words.insert(Word::ViewNotPlainFunction);
    }
    if !words.is_empty() {
        for w in [Word::ViewObjectWritten, Word::ViewNotPlainFunction] {
            if words.contains(&w) {
                for n in ["decorator_count", "decorator_key_declared", "decorator_ends", "decorator_ending"] {
                    out.push((n, Value::Null, Some(w)));
                }
            }
        }
        for w in words {
            out.push(("decorator_guard", Value::Null, Some(w)));
        }
        return (None, out);
    }
    gates.sort_by_key(|(i, _, _)| *i);
    let Some((_, _, upper)) = gates.first() else {
        out.push(("decorator_guard", Value::Null, Some(Word::DecoratorFormUnread)));
        return (None, out);
    };
    // the three-valued OR over the two session members (correction 11b): null where a member not read could hold it
    let (declared, word) = keys.declared(&upper.key);
    // each gate's own tested key, by its decorator's name: the lower of two is held to its own declared guard
    *tested = Some(gates.iter().map(|(_, n, g)| (n.clone(), g.key.clone())).collect());
    out.push(("decorator_guard", Value::Bool(true), None));
    out.push(("decorator_count", s(if gates.len() == 2 { "two" } else { "one" }), None));
    out.push(("decorator_key_declared", declared, word));
    // every ending the written form admits is a read ending: `decorator_ends` is true wherever the guard is
    out.push(("decorator_ends", Value::Bool(true), None));
    match upper.ending {
        Some(e) => out.push(("decorator_ending", s(e), None)),
        // the library's ending: the release's own, not read in the input
        None if upper.is_library => out.push(("decorator_ending", Value::Null, Some(Word::DecoratorDefElsewhere))),
        // unread custom guard ending: covered by flask.guard_form assumption
        None => out.push(("decorator_ending", Value::Null, None)),
    }
    lib_out.only = gates.iter().all(|(_, _, g)| g.is_library);
    // THE EXEMPT METHODS UNDER A STACKED GUARD: on an OPTIONS route the release's guard does not run its check, so
    // where a row's guard stands with a guard of the input, the route reads the input's guard alone: its count, its
    // key and its ending, never the row's
    let own: Vec<&(i64, String, Gate)> = gates.iter().filter(|(_, _, g)| !g.is_library).collect();
    if let (Some((_, _, lower)), false) = (own.first(), own.len() == gates.len()) {
        let (declared, word) = keys.declared(&lower.key);
        let lower_ending = match lower.ending {
            Some(e) => ("decorator_ending", s(e), None),
            None => ("decorator_ending", Value::Null, None),
        };
        lib_out.options = Some(vec![
            ("decorator_count", s(if own.len() == 2 { "two" } else { "one" }), None),
            ("decorator_key_declared", declared, word),
            lower_ending,
        ]);
    }
    lib_out.assumed = dec_assumed;
    (Some(true), out)
}

/// THE DECLARATION's GUARDS READ (`decorator_declared`): whether each decorator of the view's def other than its read
/// registrations is a guard the declaration names, as the served reader's filter keeps a decorator as a guard only
/// where its name is a declared guard's and refuses the whole application for one that is not (`unknown_decorator`).
/// The names are the made form's (`super::super::made_guards`), never the handed bytes. `none` where the def
/// holds no other decorator; `not_all` where one of them is a bare name (no call, one part) that is the name of no
/// made guard, a call or a dotted name whose callee's dotted text is the name of no made guard (the served reader
/// names a called or dotted decorator by that text and refuses the application where no declared guard carries it),
/// any call (a call of a made guard's name is named with its arguments, never the guard), or a decorator with no
/// dotted text (a subscript, a call of a call: named by its node); `all` where every one is a bare name that is a
/// made guard's; null otherwise: the view's file or scope under a gap of the Python half (the syntax gap), the made
/// guards not read (`flask.guards_not_read`), or a dotted decorator that is no call and whose text is a made guard's
/// name, and none that reads `not_all` (`flask.decorator_name_unread`). Its gap names the route's fact.
pub(super) fn declared_values(
    cx: &Ctx,
    v: &Made,
    def_id: &str,
    reg_decorators: &BTreeSet<(String, i64)>,
    guards: Option<&[String]>,
) -> (Value, Option<Word>, Option<Off>) {
    let x = &cx.x;
    let path = x.s(v, "path").unwrap_or("");
    let opens = x.s(v, "opens").unwrap_or("");
    let gapped = x.of("syn.gap").iter().any(|(_, g)| {
        (x.s(g, "withholds_path") == Some(path) && matches!(x.s(g, "extent"), Some("file") | Some("module"))) || x.s(g, "withholds_scope") == Some(opens)
    });
    if gapped {
        return (Value::Null, Some(Word::SyntaxGap), None);
    }
    let others: Vec<&Made> = x
        .of("syn.decorator")
        .iter()
        .filter(|(_, d)| x.s(d, "definition") == Some(def_id) && !reg_decorators.contains(&(def_id.to_string(), x.i(d, "index").unwrap_or(-1))))
        .map(|(_, d)| *d)
        .collect();
    if others.is_empty() {
        return (s("none"), None, None);
    }
    let Some(guards) = guards else { return (Value::Null, Some(Word::GuardsNotRead), None) };
    let mut unread = false;
    for d in &others {
        let bare = x.b(d, "is_call") == Some(false) && x.s(d, "form") == Some("name") && x.i(d, "parts") == Some(1);
        match x.s(d, "dotted") {
            Some(name) if bare => {
                if !guards.iter().any(|g| g == name) {
                    return (s("not_all"), None, off_at(cx, d, name));
                }
            }
            // a called or dotted decorator is named by its callee's dotted text, as the served reader names it: no
            // declared guard of that text is `not_all`; a call of a declared guard's name is `not_all` too (the
            // served reader names it with its arguments, never the declared guard); a dotted name of that text
            // leaves the name not read
            Some(name) => {
                if !guards.iter().any(|g| g == name) || x.b(d, "is_call") == Some(true) {
                    return (s("not_all"), None, off_at(cx, d, name));
                }
                unread = true;
            }
            // no dotted text (a subscript, a call of a call): the served reader names it by its node, which is no
            // declared guard's name
            None => return (s("not_all"), None, off_at(cx, d, "decorator")),
        }
    }
    if unread { (Value::Null, Some(Word::DecoratorNameUnread), None) } else { (s("all"), None, None) }
}

/// THE DECLARED GUARD's DEFINITION HELD (`flask.guard_definition_differs`): of a view the third group credits, whether
/// a decorator of its def other than its read registrations is a bare name some made guard of which places its
/// `definition` other than at the view's own module and that name (the def a credit reads is bound in that module),
/// or holds no definition read. False where the guards are not read (that is `flask.guards_not_read`'s) or the
/// view's module is not named.
pub(super) fn definition_differs(
    cx: &Ctx,
    v: &Made,
    def_id: &str,
    reg_decorators: &BTreeSet<(String, i64)>,
    guards: Option<&[(String, Option<String>)]>,
    library: &[(String, String)],
) -> bool {
    let x = &cx.x;
    let Some(guards) = guards else { return false };
    let path = x.s(v, "path").unwrap_or("");
    let Some(module) = x.of("pysyn.module_name").iter().find(|(_, m)| x.s(m, "path") == Some(path)).and_then(|(_, m)| x.s(m, "module"))
    else {
        return false;
    };
    let is_factory = cx.app.as_ref().is_some_and(|a| a.factory.is_some());
    x.of("syn.decorator")
        .iter()
        .filter(|(_, d)| x.s(d, "definition") == Some(def_id) && !reg_decorators.contains(&(def_id.to_string(), x.i(d, "index").unwrap_or(-1))))
        .filter_map(|(_, d)| x.s(d, "dotted"))
        .any(|name| {
            let at = format!("{module}.{name}");
            // a guard read as a library row's is held to that row's name as its definition
            let row = library.iter().find(|(n, _)| n == name).map(|(_, r)| r.as_str());
            let expected = row.unwrap_or(at.as_str());
            if is_factory {
                let has_exact = guards.iter().any(|(g, def)| g == name && def.as_deref() == Some(expected));
                let bad_same_mod = guards.iter().any(|(g, def)| {
                    g == name
                        && match def.as_deref() {
                            None => true,
                            Some(d) => d != expected && d.rsplit_once('.').map(|(m, _)| m) == Some(module),
                        }
                });
                !has_exact || bad_same_mod
            } else {
                guards.iter().any(|(g, def)| g == name && def.as_deref() != Some(expected))
            }
        })
}

/// The made word of a guard's `requires` for the one form the written-form credit reads: a session key present.
const KEY_PRESENT: &str = "credential_key_present";

/// THE DECLARED GUARD's KEY AND REQUIRES HELD: of a view the third group credits, whether a decorator of its def other
/// than its read registrations is a name some made guard of which does not require a session key present
/// (`requires` other than the made word of that form, or none) or does not hold, as its own `key`, the key its own
/// def tests (`tested`: each gate's decorator name and the key its def tests; the lower of two stacked gates is held
/// to its own declared guard, never the upper's), or holds no key read. The served reader holds the def's test to
/// the declared guard's own key and form and refuses the guard otherwise. False where the made guards are not read
/// (that is `flask.guards_not_read`'s).
pub(super) fn key_differs(
    cx: &Ctx,
    def_id: &str,
    reg_decorators: &BTreeSet<(String, i64)>,
    guards: Option<&[(String, Option<String>, Option<String>)]>,
    tested: Option<&[(String, String)]>,
) -> bool {
    let x = &cx.x;
    let Some(guards) = guards else { return false };
    x.of("syn.decorator")
        .iter()
        .filter(|(_, d)| x.s(d, "definition") == Some(def_id) && !reg_decorators.contains(&(def_id.to_string(), x.i(d, "index").unwrap_or(-1))))
        .filter_map(|(_, d)| x.s(d, "dotted"))
        .any(|name| {
            guards.iter().any(|(g, key, req)| {
                let own: Vec<&str> =
                    tested.unwrap_or(&[]).iter().filter(|(n, _)| n == name).map(|(_, k)| k.as_str()).collect();
                g == name
                    && (req.as_deref() != Some(KEY_PRESENT)
                        || own.is_empty()
                        || own.iter().any(|k| key.as_deref() != Some(*k)))
            })
        })
}

/// A ROW OF THE LIBRARY GUARDS' TABLE (`library-guards-table.json`): the resolved name of a guard decorator a
/// library defines, the library the declaration must name among its libraries, and the session key the guard's
/// check rests on. Its conditions are read by `library_unsafe`, in the table's order.
pub(super) struct LibRow {
    pub name: String,
    pub library: String,
    pub key: String,
}

/// THE LIBRARY GUARDS read once for the application: the table's rows, the made form's library names, and the first
/// condition a read file leaves unsafe (its file, line, column and the row's condition with the guard's name), or
/// none where every condition the rows name reads safe.
/// read-contradicts-first classification of library guard conditions: any hard read-contradicts/unread
/// refusal wins over assumptions; Outcome-(3) assumption sites are emitted only when `hard` is none.
#[derive(Default, Clone)]
pub(super) struct LibCheck {
    pub hard: Option<(String, i64, i64, String)>,
    pub assumed: Vec<AssumedSite>,
}

pub(super) struct LibGuards {
    pub rows: Vec<LibRow>,
    pub libraries: BTreeSet<String>,
    pub check: LibCheck,
    pub setup_off: Option<(Word, (String, i64, i64, String))>,
}

/// What the third group read of one view's library guards: each credited decorator's name with its row's name, the
/// unsafe condition that left one null, whether every gate read is a library row's, and any assumed sites.
#[derive(Default, Clone)]
pub(super) struct LibOut {
    pub names: Vec<(String, String)>,
    pub off: Option<(String, i64, i64, String)>,
    pub setup_off: Option<(String, i64, i64, String)>,
    pub only: bool,
    /// on an OPTIONS route, where a row's guard stands with a guard of the input: the operands read from the input's
    /// guard alone
    pub options: Option<Vec<(&'static str, Value, Option<Word>)>>,
    /// Assumed-shape sites collected on this view's decorators (empty on any hard refusal).
    pub assumed: Vec<AssumedSite>,
}

/// The rows of the table: none where it is not handed, is not one object, or any row is not an object with a text
/// `name`, `library` and `key` (never a guess).
pub(super) fn library_rows(p: &crate::trunk::step::PyInput) -> Vec<LibRow> {
    let Some(m) = table(p, "library-guards-table.json") else { return Vec::new() };
    let Some(Value::Arr(rows)) = json::get(&m, "rows") else { return Vec::new() };
    let mut out = Vec::new();
    for r in rows {
        let Value::Obj(o) = r else { return Vec::new() };
        let t = |k: &str| match json::get(o, k) {
            Some(Value::Str(v)) => Some(v.clone()),
            _ => None,
        };
        let (Some(name), Some(library), Some(key)) = (t("name"), t("library"), t("key")) else { return Vec::new() };
        out.push(LibRow { name, library, key });
    }
    out
}

/// The texts a read file may not hold, in any name, attribute, import or string, for the library guard's check to
/// read as it is written in the release: each with the condition it touches.
const LIB_TEXTS: [(&str, &str); 9] = [
    ("LOGIN_DISABLED", "LOGIN_DISABLED"),
    ("EXEMPT_METHODS", "EXEMPT_METHODS"),
    ("_login_user", "_login_user"),
    ("anonymous_user", "anonymous_user"),
    ("request_loader", "request_loader"),
    ("header_loader", "header_loader"),
    ("_user_callback", "user_loader"),
    ("_request_callback", "request_loader"),
    ("_header_callback", "header_loader"),
];

/// EVERY OTHER PATH OF THE RELEASE that sets the switch the check reads or the user it tests (the table's conditions
/// after `_login_user`, read at the release's lines): each text a read file may not name, on any receiver, as a
/// reference, a call, a binding, an import, a keyword or within a text, with the condition its gap names: the path,
/// and the release's file and lines. `_get_user` is looked up at each call of `current_user`, so a store on its
/// module changes the user of every guard. The sign-in (`login_user`, the session key `_user_id`), the user's
/// signed-in property and `current_user` are read by their form and place (`signin_unsafe`); `logout_user` and
/// `confirm_login` can take a sign-in away or mark it fresh and never give one: they are not named here.
const LIB_PATHS: [(&str, &str); 12] = [
    ("_login_disabled", "_login_disabled (login_manager.py:514-543)"),
    ("_update_request_context_with_user", "_update_request_context_with_user (login_manager.py:335-341)"),
    ("_load_user", "_load_user (login_manager.py:343-383)"),
    ("_load_user_from_remember_cookie", "_load_user_from_remember_cookie (login_manager.py:413-425)"),
    ("_load_user_from_header", "_load_user_from_header (login_manager.py:427-437)"),
    ("_load_user_from_request", "_load_user_from_request (login_manager.py:439-446)"),
    ("_session_protection_failed", "_session_protection_failed (login_manager.py:385-411)"),
    ("user_callback", "user_callback (login_manager.py:98,212-215)"),
    ("request_callback", "request_callback (login_manager.py:102,229-232)"),
    ("id_attribute", "id_attribute (login_manager.py:96; utils.py:183)"),
    ("ID_ATTRIBUTE", "ID_ATTRIBUTE (config.py:32; login_manager.py:96)"),
    ("_get_user", "_get_user (utils.py:25,367-372)"),
];

/// The path a dotted text names by one of its parts, and the path a text holds anywhere within it.
fn path_named(t: &str) -> Option<&'static str> {
    LIB_PATHS.iter().find(|(n, _)| t.split('.').any(|p| p == *n)).map(|(_, c)| *c)
}

fn path_within(t: &str) -> Option<&'static str> {
    LIB_PATHS.iter().find(|(n, _)| t.contains(n)).map(|(_, c)| *c)
}

/// THE PATHS OF THE RELEASE named by a read file (`LIB_PATHS`): each place and the condition its gap names.
fn paths_named<'a>(cx: &Ctx<'a>) -> Vec<(&'a Made, &'static str)> {
    let x = &cx.x;
    let mut out: Vec<(&'a Made, &'static str)> = Vec::new();
    for (_, l) in x.of("syn.literal") {
        if let Some(c) = x.s(l, "value_str").and_then(path_within) {
            out.push((*l, c));
        }
    }
    for (_, r) in x.of("syn.reference") {
        for t in [x.s(r, "dotted"), x.s(r, "key_str"), x.s(r, "last")].into_iter().flatten() {
            if let Some(c) = path_named(t) {
                out.push((*r, c));
                break;
            }
        }
    }
    for (_, c) in x.of("syn.call") {
        if let Some(w) = x.s(c, "dotted").and_then(path_named) {
            out.push((*c, w));
        }
    }
    for (_, b) in x.of("syn.binding") {
        if let Some(c) = x.s(b, "name").and_then(path_named) {
            out.push((*b, c));
        }
    }
    for (_, a) in x.of("syn.call_argument") {
        if let Some(c) = x.s(a, "keyword").and_then(path_named) {
            out.push((*a, c));
        }
    }
    for (_, i) in x.of("syn.import") {
        for t in [x.s(i, "imported"), x.s(i, "local"), x.s(i, "module")].into_iter().flatten() {
            if let Some(c) = path_named(t) {
                out.push((*i, c));
            }
        }
    }
    out
}

const LOGIN_USER: &str = "login_user (utils.py:156-204)";
const USER_ID: &str = "_user_id (utils.py:184; login_manager.py:362,416)";
const IS_AUTHENTICATED: &str = "is_authenticated (mixins.py:15-17,52-54)";
const IS_ACTIVE: &str = "is_active (mixins.py:11-13,56-58; utils.py:180)";
const CURRENT_USER: &str = "current_user (utils.py:25)";

/// THE SIGN-IN's PLACE: where code that runs in a scope may sign a user in and the guard still reads the declared
/// credential. A route's own function body (the scope a read registration's def opens) is a sign-in of the request
/// that view answers. So is the body of a def bound once in a module's scope that is never handed on as a value and
/// that at least one call calls, where every call that resolves to it stands in a route's own function body. Any
/// other place (a def no call reaches, one handed on as a value, a wrapper over a route, a hook, a def any other def
/// calls, a nested scope) is not read: the text that names it, or none where it is read.
fn signin_place(cx: &Ctx, scope: Option<&str>, views: &BTreeSet<&str>, callees: &BTreeSet<&str>) -> Option<String> {
    let x = &cx.x;
    let Some(scope) = scope else { return Some("not in a def".into()) };
    if views.contains(scope) {
        return None;
    }
    let Some((did, d)) = x.of("syn.definition").iter().find(|(_, d)| x.s(d, "opens") == Some(scope)).map(|(i, d)| (i.as_str(), *d)) else {
        return Some("not in a route's own function".into());
    };
    let name = x.s(d, "name").unwrap_or("(no name)");
    let off = |why: &str| Some(format!("in {name}, {why}"));
    let module_once = x.s(d, "definition_kind") == Some("function")
        && x.s(d, "bound_in").is_some_and(|b| {
            x.by_id(b).and_then(|s| x.s(s, "scope_kind")) == Some("module") && cx.binding_count(b, name) == Some(1)
        });
    if !module_once || x.of("syn.decorator").iter().any(|(_, dd)| x.s(dd, "definition") == Some(did)) {
        return off("not a def bound once in a module's scope with no decorator");
    }
    let (dp, dn) = (x.s(d, "path"), x.i(d, "node"));
    // a reference to the def through its module from another file (`from app import NAME`, `app.NAME`), by the
    // resolved name (`Ctx::through_module`), is a reference to it as its own name is
    if x.s(d, "bound_in").is_some_and(|b| cx.module_aliased(b)) {
        return off("its module bound to another name or handed on");
    }
    let via: BTreeSet<&str> = x
        .s(d, "bound_in")
        .map(|b| cx.through_module(b, name))
        .unwrap_or_default()
        .into_iter()
        .filter(|(_, _, whole)| *whole)
        .map(|(rid, _, _)| rid)
        .collect();
    let is_d = |rid: &str| {
        via.contains(rid) || bound(cx, rid).is_some_and(|(bs, b)| {
            x.s(bs, "target") == Some("binding_in_input") && x.s(b, "construct") == Some("function_def") && x.s(b, "path") == dp && x.i(b, "node") == dn
        })
    };
    // handed on as a value: a reference that resolves to the def and is no call's callee
    if x.of("syn.reference").iter().any(|(rid, _)| is_d(rid) && !callees.contains(rid.as_str())) {
        return off("handed on as a value");
    }
    let mut callers = 0;
    for (_, c) in x.of("syn.call") {
        let Some((rid, _)) = cx.callee_of(c) else { continue };
        if !is_d(rid) {
            continue;
        }
        callers += 1;
        if !x.s(c, "scope").is_some_and(|s| views.contains(s)) {
            return off(&format!("called at line {} not in a route's own function", x.i(c, "line").unwrap_or(0)));
        }
    }
    if callers == 0 {
        return off("called by no call");
    }
    None
}

/// THE RELEASE's OWN MODULES, by their dotted names: the package and each module of it (the archive's src/flask_login).
const LIB_MODULES: [&str; 7] = [
    "flask_login",
    "flask_login.config",
    "flask_login.login_manager",
    "flask_login.mixins",
    "flask_login.signals",
    "flask_login.test_client",
    "flask_login.utils",
];

/// THE RELEASE's MANAGER CLASS, by its two resolved names, one class (flask_login/__init__.py:12).
const MANAGER_CLASS: [&str; 2] = ["flask_login.LoginManager", "flask_login.login_manager.LoginManager"];

/// THE MANAGER AND THE MODULES BY AN ALLOW-LIST: a store or a call that could change what the guard rests on is read by
/// its SHAPE, and only the set-ups the profile's premises read are credited; a list of names may only widen what is
/// withheld. A MANAGER is a binding of the input made in a statement that constructs the release's LoginManager. Of a
/// reference to a manager, two uses are read: the bare decorator `<manager>.user_loader` on a def (the user lookup
/// callback, P-LIB-FLASK-LOGIN-GUARDS-0-6-3 C3 and C4, read whole by `user_loader_unsafe`), and the call
/// `<manager>.init_app(...)` (the set-up the set-up premise reads, with the construction itself: its C1). Every other
/// reference to it (an attribute stored or read, an item, a call of any other method, the name handed to a call,
/// bound to another name, put in a display or returned) is not read, and nor is a manager's name bound twice or
/// written through its module. An attribute named `login_manager` on any receiver (the manager init_app gives the
/// application, its E1) is not read in any use. Of the release's modules: a store, update or delete of a value of one,
/// and a call whose callee is a method of a value of one (anything but `current_user`, the user the guard tests,
/// read only), are not read. The release's paths named above (`LIB_PATHS`) stay withheld by name as well. And by
/// shape: a manager made anywhere but at its module's top level (under a branch, in a def), a class of the input whose
/// base is the release's manager class, the release's manager class read other than as a construction's callee (bound
/// to another name, a base written through such a name, handed on), and a `user_loader` (any use) on anything that is
/// no manager, are not read. A class derived from the release's through classes of the input is refused at its first
/// link, the class whose base is the release's.
fn manager_unsafe<'a>(cx: &Ctx<'a>) -> (Vec<(&'a Made, String)>, Vec<AssumedSite>) {
    let x = &cx.x;
    let mut hard: Vec<(&'a Made, String)> = Vec::new();
    let mut assumed: Vec<AssumedSite> = Vec::new();
    let made_in: BTreeSet<&str> = x
        .of("syn.call")
        .iter()
        .filter(|(_, c)| cx.callee_resolved(c).is_some_and(|n| MANAGER_CLASS.contains(&n.as_str())))
        .filter_map(|(_, c)| x.s(c, "statement"))
        .collect();
    // the scopes that construct the application (a factory's body among them): a manager made there is set up with it
    let app_scopes: BTreeSet<&str> = x
        .of("syn.call")
        .iter()
        .filter(|(_, c)| cx.callee_resolved(c).is_some_and(|n| n == "flask.Flask" || n == "flask.app.Flask"))
        .filter_map(|(_, c)| x.s(c, "scope"))
        .collect();
    let imported = |b: &'a Made| matches!(x.s(b, "construct"), Some("import") | Some("import_from") | Some("import_dotted_head") | Some("import_submodule_side"));
    let mut managers: BTreeSet<&str> = BTreeSet::new();
    // each manager made at a module's top level, by its qualified name: a reference in any file that resolves to it (an
    // import of it in another file, `module.manager`) reaches the same manager
    let mut qualified: Vec<String> = Vec::new();
    for (bid, b) in x.of("syn.binding") {
        if !x.s(b, "statement").is_some_and(|s| made_in.contains(s)) || imported(*b) {
            continue;
        }
        managers.insert(bid.as_str());
        let top = x.s(b, "statement").and_then(|s| x.by_id(s)).is_some_and(|s| cx.top_level(s));
        // in a factory's body (a def's scope that constructs the application); a module's top level is `top` alone
        let in_app_scope = x
            .s(b, "scope")
            .is_some_and(|sc| app_scopes.contains(sc) && x.by_id(sc).and_then(|s| x.s(s, "scope_kind")) == Some("function"));
        if !top && !in_app_scope {
            assumed.push(assumed_site_of(x, SHAPE_LOGIN_MANAGER_UNREAD, b));
        }
        let (Some(sc), Some(nm)) = (x.s(b, "scope"), x.s(b, "name")) else { continue };
        if cx.binding_count(sc, nm).is_some_and(|n| n > 1) || cx.direct_written_through_module(sc, nm) {
            hard.push((*b, format!("login manager {nm}: bound more than once or reassigned through its module")));
        } else {
            for (path, line) in cx.module_alias_places(sc) {
                assumed.push(AssumedSite { shape: SHAPE_LOGIN_MANAGER_UNREAD, path, line });
            }
        }
        if let Some(m) = top.then(|| cx.module_named(sc)).flatten() {
            qualified.push(format!("{m}.{nm}"));
        }
    }
    // a class of the input whose base is the release's manager class: its methods are not the release's
    for (_, cb) in x.of("syn.class_base") {
        let (Some(p), Some(n)) = (x.s(cb, "path"), x.i(cb, "node")) else { continue };
        if at(cx, "syn.reference", p, n).iter().any(|(rid, r)| cx.resolved(rid, r).is_some_and(|q| MANAGER_CLASS.contains(&q.as_str()))) {
            assumed.push(assumed_site_of(x, SHAPE_LOGIN_MANAGER_UNREAD, cb));
        }
    }
    for (rid, r) in x.of("syn.reference") {
        let dotted = x.s(r, "dotted").unwrap_or("");
        let ctx = x.s(r, "context").unwrap_or("load");
        let role = x.s(r, "parent_role").and_then(|e| x.by_id(e)).and_then(|e| x.s(e, "role"));
        let resolved = cx.resolved(rid, r);
        // Registering or replacing the refusal procedure changes the response in the
        // source itself. A manager assumption about access to the view cannot read
        // that response. A method can be registered through a bound alias as well.
        if matches!(x.s(r, "last"), Some("unauthorized_handler" | "needs_refresh_handler"))
            || (ctx != "load" && matches!(x.s(r, "last"), Some("login_view" | "blueprint_login_views" | "unauthorized_callback" | "needs_refresh_callback")))
        {
            hard.push((*r, format!("login manager: unread refusal handler or response setting {dotted}")));
            continue;
        }
        // the manager this reference reaches, and the parts after it: by its own binding, or by its qualified name
        let rest: Option<Vec<String>> = if cx.site(rid).and_then(|bs| x.s(bs, "site")).is_some_and(|s| managers.contains(s)) {
            Some(dotted.split('.').skip(1).map(str::to_string).collect())
        } else {
            resolved.as_deref().and_then(|n| {
                qualified.iter().find_map(|q| {
                    if n == q {
                        Some(Vec::new())
                    } else {
                        n.strip_prefix(&format!("{q}.")).map(|t| t.split('.').map(str::to_string).collect())
                    }
                })
            })
        };
        if x.s(r, "last") == Some("user_loader") && rest.is_none() {
            assumed.push(assumed_site_of(x, SHAPE_LOGIN_MANAGER_UNREAD, r));
            continue;
        }
        if ctx == "load" && role != Some("func") && resolved.as_deref().is_some_and(|q| MANAGER_CLASS.contains(&q)) {
            assumed.push(assumed_site_of(x, SHAPE_LOGIN_MANAGER_UNREAD, r));
            continue;
        }
        if let Some(rest) = rest {
            // the construction's own store of the name
            if x.s(r, "form") == Some("name") && ctx != "load" {
                continue;
            }
            let attr = if rest.len() == 1 { rest[0].as_str() } else { "" };
            let decorator = attr == "user_loader"
                && ctx == "load"
                && x.s(r, "path").zip(x.i(r, "node")).is_some_and(|(p, n)| at(cx, "syn.decorator", p, n).iter().any(|(_, d)| x.b(d, "is_call") == Some(false)));
            let init_app = attr == "init_app" && ctx == "load" && role == Some("func");
            // the set-ups the release reads only where no identity is given: the message flashed in unauthorized(), the
            // session protection that can only take an identity away, and the view fresh_login_required sends to
            let setting = ctx == "store" && matches!(attr, "login_message" | "login_message_category" | "session_protection" | "refresh_view");
            if !(decorator || init_app || setting) {
                if ctx != "load" && matches!(attr, "unauthorized" | "unauthorized_callback") {
                    hard.push((*r, format!("login manager: {dotted}, direct write replaces refusal callback")));
                } else {
                    assumed.push(assumed_site_of(x, SHAPE_LOGIN_MANAGER_UNREAD, r));
                }
            }
            continue;
        }
        // the manager init_app gives the application, reached by its attribute on the application object
        if dotted.split('.').skip(1).any(|p| p == "login_manager")
            && (cx.is_app_ref(rid, r) || resolved.as_deref().is_some_and(|n| n.starts_with("flask.current_app.") || n.starts_with("flask.globals.current_app.")))
        {
            if ctx != "load" {
                hard.push((*r, format!("login_manager: {dotted}, direct write through .login_manager attribute")));
            } else {
                assumed.push(assumed_site_of(x, SHAPE_LOGIN_MANAGER_UNREAD, r));
            }
            continue;
        }
        let Some(n) = resolved else { continue };
        let Some(m) = LIB_MODULES.iter().filter(|m| n == **m || n.starts_with(&format!("{m}."))).max_by_key(|m| m.len()) else { continue };
        let rest: Vec<&str> = n[m.len()..].split('.').filter(|p| !p.is_empty()).collect();
        if ctx != "load" {
            // Read-contradicts first: direct store/delete on a flask_login module attribute
            hard.push((*r, format!("{n}: library module attribute assigned or deleted")));
        } else if rest.is_empty() {
            // Keep the unclassified module use visible at its source location on both floors.
            hard.push((*r, "The reader could not determine how this code uses the library module.".to_string()));
            assumed.push(assumed_site_of(x, SHAPE_GUARD_INDIRECT_STORE, r));
        } else if role == Some("func") && rest.len() >= 2 && rest[0] != "current_user" {
            // Read-contradicts first: direct mutating method call on flask_login module object (e.g. EXEMPT_METHODS.add)
            hard.push((*r, format!("{n}: method called on a library module object")));
        }
    }
    (hard, assumed)
}

/// THE SIGN-IN AND THE USER's SIGNED-IN PROPERTY, BY THEIR FORM (the release's utils.py:156-204, mixins.py:11-17):
/// - `login_user`, on any receiver, is read only as a call in a sign-in's place (`signin_place`); its name imported
///   from the release under its own name is read; a reference to it that is no call's callee, a binding of it that
///   is no such import, a keyword or a text that names it are not.
/// - a store under the session key text `_user_id`, on any receiver, is a sign-in by another spelling: read in a
///   sign-in's place, and not elsewhere.
/// - `is_authenticated`: a def in a class body is read, whatever its body (the guard admits only users the callback
///   loads); any other binding, a store, a call, an import, a keyword or a text of it is not. A load reads.
/// - `is_active`: an attribute store, on any receiver, is not read (no store stands in a class body).
/// - `current_user`: an attribute store, on any receiver, is not read; a plain name bound in a file is no such store.
fn signin_unsafe<'a>(cx: &Ctx<'a>, views: &BTreeSet<&str>) -> (Vec<(&'a Made, String)>, Vec<AssumedSite>) {
    let x = &cx.x;
    let mut hard: Vec<(&'a Made, String)> = Vec::new();
    let mut assumed: Vec<AssumedSite> = Vec::new();
    let names = |t: &str, n: &str| t.split('.').any(|p| p == n);
    // an attribute store: on a chain of names (`a.b.c = v`) or on any other receiver (`f().c = v`, `d[k].c = v`)
    let attr_store = |r: &Made| x.s(r, "context") != Some("load") && matches!(x.s(r, "form"), Some("attribute_chain") | Some("other_root"));
    let class_def = |b: &Made| {
        x.s(b, "construct") == Some("function_def") && x.s(b, "scope").and_then(|s| x.by_id(s)).and_then(|s| x.s(s, "scope_kind")) == Some("class")
    };
    let mut callees: BTreeSet<&str> = BTreeSet::new();
    for (_, c) in x.of("syn.call") {
        if let Some((rid, _)) = cx.callee_of(c) {
            callees.insert(rid);
        }
    }
    let mut signin_callees: BTreeSet<&str> = BTreeSet::new();
    for (_, c) in x.of("syn.call") {
        let Some(d) = x.s(c, "dotted") else { continue };
        if names(d, "is_authenticated") {
            hard.push((*c, format!("{IS_AUTHENTICATED}: called")));
        }
        if !names(d, "login_user") {
            continue;
        }
        match signin_place(cx, x.s(c, "scope"), views, &callees) {
            None => {
                if let Some((rid, _)) = cx.callee_of(c) {
                    signin_callees.insert(rid);
                }
            }
            Some(_why) => assumed.push(assumed_site_of(x, SHAPE_SIGNIN_HELPER_UNREAD, c)),
        }
    }
    for (rid, r) in x.of("syn.reference") {
        let dotted = x.s(r, "dotted").unwrap_or("");
        let key = x.s(r, "key_str").unwrap_or("");
        let last = x.s(r, "last").unwrap_or("");
        if (names(dotted, "login_user") || key == "login_user" || last == "login_user") && !signin_callees.contains(rid.as_str()) {
            assumed.push(assumed_site_of(x, SHAPE_SIGNIN_HELPER_UNREAD, r));
        }
        if key == "_user_id" && x.s(r, "context") == Some("store") {
            if let Some(why) = signin_place(cx, x.s(r, "scope"), views, &callees) {
                hard.push((*r, format!("{USER_ID}: stored {why}")));
            }
        }
        if (names(dotted, "is_authenticated") || key == "is_authenticated" || last == "is_authenticated") && x.s(r, "context") != Some("load") {
            hard.push((*r, format!("{IS_AUTHENTICATED}: stored")));
        }
        if x.s(r, "last") == Some("is_active") && attr_store(r) {
            hard.push((*r, format!("{IS_ACTIVE}: stored outside a class body")));
        }
        if x.s(r, "last") == Some("current_user") && attr_store(r) {
            hard.push((*r, format!("{CURRENT_USER}: an attribute stored")));
        }
    }
    let release_import = |i: &Made| {
        x.i(i, "level") == Some(0)
            && x.s(i, "module").is_some_and(|m| m == "flask_login" || m.starts_with("flask_login."))
            && x.s(i, "imported") == x.s(i, "local")
    };
    for (_, i) in x.of("syn.import") {
        let t = [x.s(i, "imported"), x.s(i, "local")];
        if t.iter().flatten().any(|t| names(t, "login_user")) && !release_import(i) {
            hard.push((*i, format!("{LOGIN_USER}: imported not as the release's own name")));
        }
        if t.iter().chain([x.s(i, "module")].iter()).flatten().any(|t| names(t, "is_authenticated")) {
            hard.push((*i, format!("{IS_AUTHENTICATED}: imported")));
        }
    }
    for (_, b) in x.of("syn.binding") {
        let n = x.s(b, "name").unwrap_or("");
        if n == "login_user" && !matches!(x.s(b, "construct"), Some("import_from")) {
            hard.push((*b, format!("{LOGIN_USER}: bound in the input")));
        }
        if n == "is_authenticated" && !class_def(b) {
            hard.push((*b, format!("{IS_AUTHENTICATED}: bound not as a def in a class body")));
        }
    }
    for (_, a) in x.of("syn.call_argument") {
        let k = x.s(a, "keyword").unwrap_or("");
        if names(k, "login_user") || names(k, "is_authenticated") {
            hard.push((*a, format!("{k}: a keyword")));
        }
    }
    for (_, l) in x.of("syn.literal") {
        let v = x.s(l, "value_str").unwrap_or("");
        if v.contains("login_user") {
            hard.push((*l, format!("{LOGIN_USER}: within a text")));
        } else if v.contains("is_authenticated") {
            hard.push((*l, format!("{IS_AUTHENTICATED}: within a text")));
        }
    }
    (hard, assumed)
}

/// The calls that load the application's configuration from outside the input (a file, the environment, a mapping
/// or a module named by a text): a setting of the switch may reach through any of them.
const CONFIG_LOADS: [&str; 10] = [
    "from_envvar",
    "from_pyfile",
    "from_file",
    "from_prefixed_env",
    "from_mapping",
    "update",
    "setdefault",
    "__setitem__",
    "__ior__",
    "__init__",
];

/// THE LIBRARY GUARD's CONDITIONS (the table's rows, from Flask-Login 0.6.3): the first that a read file leaves
/// unsafe, with its place, or none. The configuration switch: no read file names `LOGIN_DISABLED` (in a string, a
/// reference, a binding, an import or a keyword), no call loads the configuration from outside the input or by a key
/// not written (`CONFIG_LOADS` on any receiver, `setattr` or `delattr`, or `from_object` of anything but one name
/// bound in the input), and nothing stores `config` itself or an item of any value by a key that is not a constant
/// text.
/// The exempt methods' set, the request context's user, the anonymous user's class and the two other lookup
/// callbacks: no read file names them (`LIB_TEXTS`). THE USER LOOKUP CALLBACK: exactly one reference anywhere names
/// `user_loader`, and it is the bare decorator `<name>.user_loader` of a def of the input read whole (no gap of the
/// Python half over its file or scope) whose one parameter `k` has no default and whose body is one statement,
/// `return D.get(k)`: one call of two parts, one positional argument that is the parameter and no other, where `D`
/// is a name bound once, in the module's scope, by an assignment whose value is a dict display. `dict.get` with no
/// default returns None for a key the dict does not hold, so the user is None where the key has no user. Anything
/// else is unsafe. And before all of these: no Python file is left unread (no root reads it, or a gap of the Python
/// half withholds it) and no dynamic site stands, for any of them may set what the scans read.
fn is_app_config_ref(cx: &Ctx, rid: &str, r: &Made) -> bool {
    let x = &cx.x;
    x.s(r, "dotted").is_some_and(|d| d.split('.').skip(1).any(|p| p == "config"))
        && (cx.is_app_ref(rid, r)
            || cx.resolved(rid, r).is_some_and(|n| n.starts_with("flask.current_app.") || n.starts_with("flask.globals.current_app.")))
}

pub(super) fn library_unsafe(cx: &Ctx, guard: &str, unread: bool, views: &BTreeSet<&str>) -> LibCheck {
    let x = &cx.x;
    let place = |f: &Made, cond: &str| {
        (
            x.s(f, "path").unwrap_or("").to_string(),
            x.i(f, "line").unwrap_or(0),
            x.i(f, "col").unwrap_or(0),
            format!("{guard}: {cond}"),
        )
    };
    if unread {
        let first = x.of("pysyn.module_name").iter().filter_map(|(_, m)| x.s(m, "path")).min().unwrap_or("").to_string();
        return LibCheck { hard: Some((first, 0, 0, format!("{guard}: unread_file"))), assumed: Vec::new() };
    }
    let holds = |t: &str| LIB_TEXTS.iter().find(|(n, _)| t.split('.').any(|p| p == *n) || t.contains(n)).map(|(_, c)| *c);
    let mut hard: Vec<(String, i64, i64, String)> = Vec::new();
    let mut assumed: Vec<AssumedSite> = Vec::new();

    for (_, l) in x.of("syn.literal") {
        if let Some(c) = x.s(l, "value_str").and_then(holds) {
            hard.push(place(l, c));
        }
    }
    for (_, r) in x.of("syn.reference") {
        for t in [x.s(r, "dotted"), x.s(r, "key_str"), x.s(r, "last")].into_iter().flatten() {
            if let Some(c) = holds(t) {
                hard.push(place(r, c));
            }
        }
    }
    for (_, b) in x.of("syn.binding") {
        if let Some(c) = x.s(b, "name").and_then(holds) {
            hard.push(place(b, c));
        }
    }
    for (_, a) in x.of("syn.call_argument") {
        if let Some(c) = x.s(a, "keyword").and_then(holds) {
            hard.push(place(a, c));
        }
    }
    for (rid, r) in x.of("syn.reference") {
        if !is_app_config_ref(cx, rid, r) {
            continue;
        }
        let store = x.s(r, "context") != Some("load");
        let item = x.s(r, "form").is_some_and(|f| f.starts_with("subscript"));
        let role = x.s(r, "parent_role").and_then(|e| x.by_id(e)).and_then(|e| x.s(e, "role"));
        let handed = !store
            && !item
            && x.s(r, "form") == Some("attribute_chain")
            && role != Some("func")
            && !role.is_some_and(|ro| matches!(ro, "comparators" | "left" | "right" | "operand" | "test"));
        // An alias can carry a determinate write (including |= and computed keys).
        // Neither handing out the mapping nor a write with an unread key establishes
        // that the observed code is compatible with the configuration premise.
        let replaced = store && !item && x.s(r, "last") == Some("config");
        let computed_store = store && item && x.s(r, "key_str").is_none();
        if handed || replaced || computed_store {
            hard.push(place(r, "configuration replacement, mapping escape or subscript write"));
        }
    }
    for (_, i) in x.of("syn.import") {
        for t in [x.s(i, "imported"), x.s(i, "local"), x.s(i, "module")].into_iter().flatten() {
            if let Some(c) = holds(t) {
                hard.push(place(i, c));
            }
        }
    }
    for (f, c) in paths_named(cx) {
        hard.push(place(f, c));
    }
    let (sh, sa) = signin_unsafe(cx, views);
    for (f, c) in sh {
        hard.push(place(f, &c));
    }
    assumed.extend(sa);
    let (mh, ma) = manager_unsafe(cx);
    for (f, c) in mh {
        hard.push(place(f, &c));
    }
    assumed.extend(ma);
    for (cid, c) in x.of("syn.call") {
        let Some(d) = x.s(c, "dotted") else { continue };
        let parts: Vec<&str> = d.split('.').collect();
        if matches!(d, "setattr" | "delattr") {
            assumed.push(assumed_site_of(x, SHAPE_CONFIG_UNREAD, c));
        }
        let [.., _, last] = parts.as_slice() else { continue };
        if CONFIG_LOADS.contains(last) {
            if cx.callee_of(c).is_some_and(|(rid, r)| is_app_config_ref(cx, rid, r))
                && !matches!(*last, "from_envvar" | "from_prefixed_env")
            {
                hard.push(place(c, "configuration write or file load with unread contents"));
            } else {
                assumed.push(assumed_site_of(x, SHAPE_CONFIG_UNREAD, c));
            }
        }
        if *last == "from_object" {
            let args = cx.args(cid);
            let site = match args.as_slice() {
                [a] if x.s(a, "form") == Some("name") => {
                    one_at_node(cx, "syn.reference", x.s(a, "value")).and_then(|(rid, _)| cx.site(rid).map(|bs| (rid, bs)))
                }
                _ => None,
            };
            match site {
                Some((rid, bs)) if x.s(bs, "target") == Some("binding_in_input") => {
                    if !class_read(cx, rid) {
                        // Read-contradicts first: if the class binding itself is bound twice or directly replaced through its module (r2-05), hard-refuse
                        let direct_rebound = bound(cx, rid).is_some_and(|(_, b)| {
                            x.s(b, "scope").zip(x.s(b, "name")).is_some_and(|(sc, nm)| {
                                cx.binding_count(sc, nm).is_some_and(|n| n > 1) || cx.direct_written_through_module(sc, nm)
                            })
                        });
                        if direct_rebound {
                            let name = x.s(bs, "name").unwrap_or("");
                            let what = bound(cx, rid).and_then(|(_, b)| x.s(b, "construct")).unwrap_or("binding not read");
                            hard.push(place(c, &format!("LOGIN_DISABLED: from_object({name}), bound by {what}, not a class of the input")));
                        } else {
                            assumed.push(assumed_site_of(x, SHAPE_CONFIG_UNREAD, c));
                        }
                    }
                }
                _ => assumed.push(assumed_site_of(x, SHAPE_CONFIG_UNREAD, c)),
            }
        }
    }
    hard.sort();
    if let Some(f) = hard.into_iter().next() {
        return LibCheck { hard: Some(f), assumed: Vec::new() };
    }
    if let Some((p, l, c, w)) = user_loader_unsafe(cx) {
        return LibCheck { hard: Some((p, l, c, format!("{guard}: {w}"))), assumed: Vec::new() };
    }
    assumed.sort();
    assumed.dedup();
    LibCheck { hard: None, assumed }
}

/// Application-object references covered by Outcome-(3) library-guard assumptions
/// (configuration loaded from the environment or by from_object, read-only `app.login_manager`,
/// and `LoginManager.init_app(..., app)`). Used in route.rs ONLY when a route uses a library guard
/// and `lib.check.hard.is_none()`.
pub(super) fn assumed_app_reads(cx: &Ctx) -> BTreeSet<String> {
    let x = &cx.x;
    let mut out: BTreeSet<String> = BTreeSet::new();
    for (rid, r) in x.of("syn.reference") {
        if !cx.is_app_ref(rid, r) {
            continue;
        }
        let dotted = x.s(r, "dotted").unwrap_or("");
        if dotted.split('.').skip(1).any(|p| p == "login_manager") && x.s(r, "context") == Some("load") {
            out.insert(rid.clone());
            continue;
        }
        if is_app_config_ref(cx, rid, r) {
            let store = x.s(r, "context") != Some("load");
            let role = x.s(r, "parent_role").and_then(|e| x.by_id(e)).and_then(|e| x.s(e, "role"));
            if !store && role == Some("func") && matches!(x.s(r, "last"), Some("from_envvar" | "from_prefixed_env" | "from_object")) {
                out.insert(rid.clone());
            }
        }
    }
    // `LoginManager.init_app(lm, app)`: exempt the `app` argument reference when LoginManager.init_app is called
    for (cid, c) in x.of("syn.call") {
        let Some((crid, cr)) = cx.callee_of(c) else { continue };
        let is_unbound_init = x.s(cr, "last") == Some("init_app")
            && cx.resolved(crid, cr).is_some_and(|n| {
                n == "flask_login.LoginManager.init_app" || n == "flask_login.login_manager.LoginManager.init_app"
            });
        if !is_unbound_init {
            continue;
        }
        for a in cx.args(cid) {
            if let Some((arid, ar)) = one_at_node(cx, "syn.reference", x.s(a, "value"))
                && cx.is_app_ref(arid, ar)
                && x.i(ar, "parts") == Some(1)
            {
                out.insert(arid.to_string());
            }
        }
    }
    out
}

/// Whether any registered view carries a decorator matching a configured library guard row.
pub(super) fn has_library_guard(cx: &Ctx, lib: &LibGuards, regs: &[Reg], reg_decorators: &BTreeSet<(String, i64)>) -> bool {
    let x = &cx.x;
    if lib.rows.is_empty() {
        return false;
    }
    for r in regs {
        for (_, d) in x.of("syn.decorator") {
            if x.s(d, "definition") != Some(r.def_id.as_str()) {
                continue;
            }
            if reg_decorators.contains(&(r.def_id.clone(), x.i(d, "index").unwrap_or(-1))) {
                continue;
            }
            let (Some(dp), Some(dn)) = (x.s(d, "path"), x.i(d, "node")) else { continue };
            let refs = at(cx, "syn.reference", dp, dn);
            let [(rid, rf)] = refs.as_slice() else { continue };
            let (rid, rf) = (*rid, *rf);
            let Some((_, b)) = bound(cx, rid) else { continue };
            if library_row(cx, lib, d, rid, rf, b).is_some() {
                return true;
            }
        }
    }
    false
}

/// A CONFIGURATION CLASS READ WHOLE: the reference's binding is a class of the input bound once at a module's top level,
/// undecorated, whose bases are read (`bases_read`) and whose name is not written through its module from another place.
fn class_read(cx: &Ctx, rid: &str) -> bool {
    let x = &cx.x;
    bound(cx, rid).is_some_and(|(_, b)| {
        x.s(b, "construct") == Some("class_def")
            && x.b(b, "decorated") == Some(false)
            && x.s(b, "scope").is_some_and(|sc| {
                x.by_id(sc).and_then(|s| x.s(s, "scope_kind")) == Some("module") && cx.binding_count(sc, x.s(b, "name").unwrap_or("")) == Some(1)
            })
            && bases_read(cx, b, 0)
            && !x.s(b, "scope").zip(x.s(b, "name")).is_some_and(|(sc, nm)| cx.written_through_module(sc, nm))
    })
}

/// THE APPLICATION's USES THIS READING READS, for the census (route.rs): where the application object is made at a
/// module's top level, each reference to it that reads or tests a key of its configuration (`app.config["X"]` by a
/// constant key, `"X" in app.config`), the callee of `app.config.from_object(C)` where `C` is a configuration class
/// read whole (`class_read`), and the application handed alone to `<manager>.init_app(app)` on a manager this reading
/// tracks (made by the release's LoginManager at a module's top level, reached by its binding or its qualified name),
/// with that call's callee. A call through the configuration (`get`, `update`, ...), a store into it and a factory's
/// application are not read here.
pub(super) fn set_up_reads(cx: &Ctx) -> BTreeSet<String> {
    let x = &cx.x;
    let mut out: BTreeSet<String> = BTreeSet::new();
    let Some(app) = &cx.app else { return out };
    let module_made = x.by_id(&app.binding).and_then(|b| x.s(b, "scope")).and_then(|sc| x.by_id(sc)).and_then(|s| x.s(s, "scope_kind")) == Some("module");
    if !module_made {
        return out;
    }
    let rest_of = |r: &Made| x.s(r, "dotted").zip(x.s(r, "root")).and_then(|(d, root)| d.strip_prefix(root)).map(str::to_string);
    for (rid, r) in x.of("syn.reference") {
        if !cx.is_app_ref(rid, r) || x.s(r, "context") != Some("load") || rest_of(r).as_deref() != Some(".config") {
            continue;
        }
        let role = x.s(r, "parent_role").and_then(|e| x.by_id(e)).and_then(|e| x.s(e, "role"));
        let item = x.s(r, "form").is_some_and(|f| f.starts_with("subscript"));
        let read = if item {
            x.s(r, "key_str").is_some()
        } else {
            x.s(r, "form") == Some("attribute_chain") && role.is_some_and(|ro| matches!(ro, "comparators" | "left" | "right" | "operand" | "test"))
        };
        if read {
            out.insert(rid.clone());
        }
    }
    for (cid, c) in x.of("syn.call") {
        let Some((rid, r)) = cx.callee_of(c) else { continue };
        let callee = rest_of(r).as_deref() == Some(".config.from_object") && cx.is_app_ref(rid, r);
        if !callee {
            continue;
        }
        let args = cx.args(cid);
        let [a] = args.as_slice() else { continue };
        if x.s(a, "form") != Some("name") || x.s(a, "keyword").is_some() {
            continue;
        }
        let Some((arid, _)) = one_at_node(cx, "syn.reference", x.s(a, "value")) else { continue };
        if cx.site(arid).is_some_and(|bs| x.s(bs, "target") == Some("binding_in_input")) && class_read(cx, arid) {
            out.insert(rid.to_string());
        }
    }
    out
}

/// THE SET-UP AND JOIN GATE FOR LIBRARY GUARDS (`route/setup.rs`): verifies that the application has exactly one
/// table-admitted, release-pinned Flask-Login set-up (`init_app(app)` or `LoginManager(app)`) and that the one
/// `@<manager>.user_loader` decorator binds its callback on that same attached manager.
pub(super) fn setup_unsafe(
    cx: &Ctx,
    guard: &str,
    report: &setup::SetupReport,
) -> Option<(Word, (String, i64, i64, String))> {
    let x = &cx.x;
    if x.knows("flask.guard_basis", &["doc", "mode", "flask_release"]).is_err() {
        return Some((Word::DecoratorDefElsewhere, (
            String::new(), 0, 0,
            format!("{guard}: the pinned profile cannot carry the Flask-Login setup footing"),
        )));
    }
    if let Some(issue) = &report.issue {
        let w = match issue.kind {
            setup::SetupRefusalKind::ReleaseUnlisted => Word::ExtensionReleaseUnlisted,
            setup::SetupRefusalKind::SetupTwice => Word::ExtensionSetupTwice,
            setup::SetupRefusalKind::SetupUnread | setup::SetupRefusalKind::TableAbsent => {
                Word::ExtensionSetupUnread
            }
        };
        return Some((
            w,
            (issue.path.clone(), issue.line, issue.col, format!("{guard}: {}", issue.detail)),
        ));
    }
    let Some(matched) = &report.matched else {
        let first = x
            .of("pysyn.module_name")
            .iter()
            .filter_map(|(_, m)| x.s(m, "path"))
            .min()
            .unwrap_or("")
            .to_string();
        return Some((
            Word::LoginManagerNotTheApps,
            (
                first,
                0,
                0,
                format!("{guard}: no manager attachment to this application was established. With no login_manager attribute, current_app.login_manager raises AttributeError. On Enterprise: trace the startup call attaching the manager to this application"),
            ),
        ));
    };
    let decs: Vec<&Made> = x
        .of("syn.decorator")
        .iter()
        .filter(|(_, d)| x.s(d, "last") == Some("user_loader"))
        .map(|(_, d)| *d)
        .collect();
    if decs.is_empty() {
        let call = x.by_id(&matched.call_id);
        return Some((
            Word::LoginManagerNotTheApps,
            (
                call.and_then(|c| x.s(c, "path")).unwrap_or("").to_string(),
                call.and_then(|c| x.i(c, "line")).unwrap_or(0),
                call.and_then(|c| x.i(c, "col")).unwrap_or(0),
                format!("{guard}: the manager is attached, but no user_loader decorator was found. When both loading callbacks are absent, _load_user raises the missing-loader exception. On Enterprise: trace callback registration on the attached manager"),
            ),
        ));
    }
    if let [d] = decs.as_slice()
        && let (Some(dp), Some(dn)) = (x.s(d, "path"), x.i(d, "node"))
    {
        let refs = at(cx, "syn.reference", dp, dn);
        let joined = matches!(refs.as_slice(), [(rid, r)] if setup::decorator_matches_manager(cx, rid, r, matched));
        if !joined {
            return Some((
                Word::LoginManagerNotTheApps,
                (
                    dp.to_string(),
                    x.i(d, "line").unwrap_or(0),
                    x.i(d, "col").unwrap_or(0),
                    format!("{guard}: the user_loader belongs to a different manager. When the attached manager has neither a user_loader nor a request_loader, its _load_user raises the missing-loader exception. On Enterprise: trace callback registration on the attached manager"),
                ),
            ));
        }
    }
    None
}

/// A CLASS WHOSE BASES ARE READ: every `syn.class_base` of the class's definition (the one at the binding's node) is a
/// positional base that resolves to the builtin `object`, or to a class of the input bound once at a module's top
/// level, undecorated, whose own bases are read so (to a depth of eight). Every read file is read whole where this is
/// asked and none holds the switch's name, so such a class holds no value of it. A keyword of the class statement (a
/// metaclass), or a base outside the input, may hold any value, the switch's among them.
fn bases_read(cx: &Ctx, b: &Made, depth: u8) -> bool {
    let x = &cx.x;
    if depth > 8 {
        return false;
    }
    let (Some(p), Some(n)) = (x.s(b, "path"), x.i(b, "node")) else { return false };
    let defs = at(cx, "syn.definition", p, n);
    let [(d_id, _)] = defs.as_slice() else { return false };
    x.of("syn.class_base").iter().filter(|(_, cb)| x.s(cb, "class") == Some(*d_id)).all(|(_, cb)| {
        if x.b(cb, "is_keyword") != Some(false) {
            return false;
        }
        let (Some(bp), Some(bn)) = (x.s(cb, "path"), x.i(cb, "node")) else { return false };
        let refs = at(cx, "syn.reference", bp, bn);
        let [(rid, _)] = refs.as_slice() else { return false };
        if cx.site(rid).is_some_and(|bs| x.s(bs, "target") == Some("builtin_name") && x.s(bs, "name") == Some("object")) {
            return true;
        }
        bound(cx, rid).is_some_and(|(bs, bb)| {
            x.s(bs, "target") == Some("binding_in_input")
                && x.s(bb, "construct") == Some("class_def")
                && x.b(bb, "decorated") == Some(false)
                && x.s(bb, "scope").is_some_and(|sc| {
                    let Some(name) = x.s(bb, "name") else { return false };
                    x.by_id(sc).and_then(|s| x.s(s, "scope_kind")) == Some("module")
                        && cx.binding_count(sc, name) == Some(1)
                        && !cx.written_through_module(sc, name)
                })
                && bases_read(cx, bb, depth + 1)
        })
    })
}

/// A decorator of the user lookup callback's def other than its registration: none where it is a bare name bound once,
/// in a module's scope, by a def of the input read whole (no gap of the Python half over its file or scope) that holds
/// no decorator, takes one parameter with no default and whose one statement returns that parameter unchanged: then
/// the def the registration receives is the callback's. Otherwise its place and the condition that names it.
fn identity_decorator_unsafe(cx: &Ctx, d: &Made) -> Option<(String, i64, i64, String)> {
    let x = &cx.x;
    let named = x.s(d, "dotted").unwrap_or("(no name)");
    let off = Some((
        x.s(d, "path").unwrap_or("").to_string(),
        x.i(d, "line").unwrap_or(0),
        x.i(d, "col").unwrap_or(0),
        format!("user_loader: decorator {named}, not a def of the input that returns its argument unchanged"),
    ));
    if x.b(d, "is_call") != Some(false) || x.s(d, "form") != Some("name") || x.i(d, "parts") != Some(1) {
        return off;
    }
    let (Some(dp), Some(dn)) = (x.s(d, "path"), x.i(d, "node")) else { return off };
    let refs = at(cx, "syn.reference", dp, dn);
    let [(rid, _)] = refs.as_slice() else { return off };
    let Some((bs, b)) = bound(cx, rid) else { return off };
    if x.s(bs, "target") != Some("binding_in_input") || x.s(b, "construct") != Some("function_def") {
        return off;
    }
    let (Some(bscope), Some(bname)) = (x.s(b, "scope"), x.s(b, "name")) else { return off };
    if x.by_id(bscope).and_then(|s| x.s(s, "scope_kind")) != Some("module")
        || cx.binding_count(bscope, bname) != Some(1)
        || cx.written_through_module(bscope, bname)
    {
        return off;
    }
    let (Some(gp), Some(gn)) = (x.s(b, "path"), x.i(b, "node")) else { return off };
    let gs = at(cx, "syn.definition", gp, gn);
    let [(g_id, g)] = gs.as_slice() else { return off };
    let (g_id, g) = (*g_id, *g);
    let Some(opens) = x.s(g, "opens") else { return off };
    let gapped = x.of("syn.gap").iter().any(|(_, gg)| {
        (x.s(gg, "withholds_path") == Some(gp) && matches!(x.s(gg, "extent"), Some("file") | Some("module"))) || x.s(gg, "withholds_scope") == Some(opens)
    });
    if gapped
        || x.s(g, "definition_kind") != Some("function")
        || x.b(g, "is_async") != Some(false)
        || x.b(g, "is_generator") != Some(false)
        || x.of("syn.decorator").iter().any(|(_, dd)| x.s(dd, "definition") == Some(g_id))
    {
        return off;
    }
    let ps = params(cx, g_id);
    let [p] = ps.as_slice() else { return off };
    let Some(pname) = x.s(p, "name") else { return off };
    if x.s(p, "parameter_kind") != Some("positional_or_keyword") || x.b(p, "has_default") != Some(false) {
        return off;
    }
    let body = def_body(cx, g_id);
    let [(sid, st)] = body.as_slice() else { return off };
    if x.s(st, "statement_class") != Some("Return") || !calls_of(cx, sid).is_empty() {
        return off;
    }
    let Some(e) = exit_of(cx, sid) else { return off };
    if x.s(e, "exit_kind") != Some("return") || x.s(e, "value_form") != Some("name") {
        return off;
    }
    let Some(rn) = x.i(st, "node") else { return off };
    let inner = enclosed_next(cx, gp, rn, "Return", "value");
    let [inner] = inner.as_slice() else { return off };
    let Some((vrid, vr)) = one_at_node(cx, "syn.reference", Some(inner)) else { return off };
    if x.s(vr, "form") != Some("name") || x.s(vr, "dotted") != Some(pname) || !is_param_of(cx, vrid, opens, pname) {
        return off;
    }
    None
}

/// The user lookup callback not of the read form (`library_unsafe`): its place, or the input's first module where
/// none is set. None where it is of the form.
fn user_loader_unsafe(cx: &Ctx) -> Option<(String, i64, i64, String)> {
    let w = |(p, l, c): (String, i64, i64)| (p, l, c, "user_loader".to_string());
    user_loader_form(cx).map(w).or_else(|| user_loader_decorators(cx))
}

/// THE USER LOOKUP CALLBACK's OTHER DECORATORS: where the registration is not the def's one decorator, the function
/// it registers is what the decorators below it return; each must be read as returning its argument unchanged
/// (`identity_decorator_unsafe`). The first that is not, by index.
fn user_loader_decorators(cx: &Ctx) -> Option<(String, i64, i64, String)> {
    let x = &cx.x;
    let decs: Vec<&Made> = x.of("syn.decorator").iter().filter(|(_, d)| x.s(d, "last") == Some("user_loader")).map(|(_, d)| *d).collect();
    let [d] = decs.as_slice() else { return None };
    let def_id = x.s(d, "definition")?;
    let mut others: Vec<&Made> =
        x.of("syn.decorator").iter().filter(|(_, o)| x.s(o, "definition") == Some(def_id) && !std::ptr::eq(*o, *d)).map(|(_, o)| *o).collect();
    others.sort_by_key(|o| x.i(o, "index").unwrap_or(-1));
    others.iter().find_map(|o| identity_decorator_unsafe(cx, o))
}

/// The user lookup callback's def not of the read form: its place, or the input's first module where none is set.
fn user_loader_form(cx: &Ctx) -> Option<(String, i64, i64)> {
    let x = &cx.x;
    let refs: Vec<&Made> = x.of("syn.reference").iter().filter(|(_, r)| x.s(r, "last") == Some("user_loader")).map(|(_, r)| *r).collect();
    let decs: Vec<&Made> = x.of("syn.decorator").iter().filter(|(_, d)| x.s(d, "last") == Some("user_loader")).map(|(_, d)| *d).collect();
    let none_at = || {
        let p = x.of("pysyn.module_name").iter().filter_map(|(_, m)| x.s(m, "path")).min().unwrap_or("").to_string();
        Some((p, 0, 0))
    };
    let [d] = decs.as_slice() else { return if decs.is_empty() { none_at() } else { decs.first().map(|d| (x.s(d, "path").unwrap_or("").to_string(), x.i(d, "line").unwrap_or(0), x.i(d, "col").unwrap_or(0))) } };
    let at_d = Some((x.s(d, "path").unwrap_or("").to_string(), x.i(d, "line").unwrap_or(0), x.i(d, "col").unwrap_or(0)));
    if refs.len() != 1 || x.b(d, "is_call") != Some(false) || x.i(d, "parts") != Some(2) {
        return at_d;
    }
    let Some(def_id) = x.s(d, "definition") else { return at_d };
    let Some(def) = x.by_id(def_id) else { return at_d };
    let (Some(path), Some(opens)) = (x.s(def, "path"), x.s(def, "opens")) else { return at_d };
    let gapped = x.of("syn.gap").iter().any(|(_, g)| {
        (x.s(g, "withholds_path") == Some(path) && matches!(x.s(g, "extent"), Some("file") | Some("module"))) || x.s(g, "withholds_scope") == Some(opens)
    });
    if gapped || x.b(def, "is_async") != Some(false) || x.b(def, "is_generator") != Some(false) {
        return at_d;
    }
    let ps = params(cx, def_id);
    let [p] = ps.as_slice() else { return at_d };
    let Some(pname) = x.s(p, "name") else { return at_d };
    if x.s(p, "parameter_kind") != Some("positional_or_keyword") || x.b(p, "has_default") != Some(false) {
        return at_d;
    }
    let body = def_body(cx, def_id);
    let [(sid, st)] = body.as_slice() else { return at_d };
    if x.s(st, "statement_class") != Some("Return") || !children(cx, sid, "body").is_empty() {
        return at_d;
    }
    let Some(e) = exit_of(cx, sid) else { return at_d };
    if x.s(e, "exit_kind") != Some("return") || x.s(e, "value_form") != Some("call") {
        return at_d;
    }
    let calls = calls_of(cx, sid);
    let [(cid, c)] = calls.as_slice() else { return at_d };
    if x.i(c, "parts") != Some(2)
        || x.i(c, "positional") != Some(1)
        || x.i(c, "keywords") != Some(0)
        || x.b(c, "has_star") != Some(false)
        || x.b(c, "has_double_star") != Some(false)
        || !x.s(c, "dotted").is_some_and(|t| t.ends_with(".get"))
    {
        return at_d;
    }
    // the call is the returned value itself
    let Some(rn) = x.i(st, "node") else { return at_d };
    let inner = enclosed_next(cx, path, rn, "Return", "value");
    let Some(cn) = x.i(c, "node") else { return at_d };
    let Some((cnid, _)) = at(cx, "syn.node", path, cn).first().copied() else { return at_d };
    if inner.as_slice() != [cnid] {
        return at_d;
    }
    // its one argument: the parameter
    let args = cx.args(cid);
    let [a] = args.as_slice() else { return at_d };
    if x.s(a, "form") != Some("name") || x.b(a, "is_star") != Some(false) || x.b(a, "is_double_star") != Some(false) || !matches!(x.v(a, "keyword"), Value::Null) {
        return at_d;
    }
    let Some((arid, ar)) = one_at_node(cx, "syn.reference", x.s(a, "value")) else { return at_d };
    if x.s(ar, "dotted") != Some(pname) || !is_param_of(cx, arid, opens, pname) {
        return at_d;
    }
    // its receiver: a module's name bound once by an assignment of a dict display
    let Some((crid, _)) = cx.callee_of(c) else { return at_d };
    let Some((bs, b)) = bound(cx, crid) else { return at_d };
    if x.s(bs, "target") != Some("binding_in_input") || x.s(b, "construct") != Some("assign") {
        return at_d;
    }
    let (Some(bscope), Some(bname)) = (x.s(b, "scope"), x.s(b, "name")) else { return at_d };
    if x.by_id(bscope).and_then(|s| x.s(s, "scope_kind")) != Some("module") || cx.binding_count(bscope, bname) != Some(1) || cx.written_through_module(bscope, bname) {
        return at_d;
    }
    let Some(bst) = x.s(b, "statement").and_then(|s| x.by_id(s)) else { return at_d };
    let (Some(bpath), Some(bnode)) = (x.s(bst, "path"), x.i(bst, "node")) else { return at_d };
    if x.s(bst, "statement_class") != Some("Assign") {
        return at_d;
    }
    let value = enclosed_next(cx, bpath, bnode, "Assign", "value");
    let [vid] = value.as_slice() else { return at_d };
    let Some((vp, vn)) = node_pn(cx, Some(vid)) else { return at_d };
    let dict = at(cx, "syn.literal", vp, vn).iter().any(|(_, l)| x.s(l, "literal_type") == Some("dict") && matches!(x.v(l, "parent"), Value::Null));
    if !dict {
        return at_d;
    }
    None
}

/// The nodes directly under a node's field (distance one), by the Python half's enclosures.
pub(super) fn enclosed_next<'a, 'b>(cx: &'b Ctx<'a>, path: &str, node: i64, class: &str, role: &str) -> Vec<&'a str> {
    let Some((anc, _)) = at(cx, "syn.node", path, node).first().copied() else { return Vec::new() };
    cx.x
        .of("syn.enclosure")
        .iter()
        .filter(|(_, e)| {
            cx.x.s(e, "ancestor") == Some(anc)
                && cx.x.s(e, "ancestor_class") == Some(class)
                && cx.x.s(e, "role") == Some(role)
                && cx.x.i(e, "distance") == Some(1)
        })
        .filter_map(|(_, e)| cx.x.s(e, "inner"))
        .collect()
}

/// The library row a guard decorator of the view resolves to: a bare name (no call, one part) bound by a `from`
/// import whose resolved name is a row's, the made form naming the row's library among its libraries.
fn library_row<'l>(cx: &Ctx, lib: &'l LibGuards, d: &Made, rid: &str, r: &Made, b: &Made) -> Option<&'l LibRow> {
    let x = &cx.x;
    if x.s(b, "construct") != Some("import_from") || x.b(d, "is_call") != Some(false) || x.s(d, "form") != Some("name") || x.i(d, "parts") != Some(1) {
        return None;
    }
    // THE NAME RESOLVES OUTSIDE THE INPUT, to the declared library: a module of the input under the row's library's
    // name (or a module below it) is the input's own, and its decorator is read as any decorator of the input is
    if cx.site(rid).and_then(|bs| x.s(bs, "target")) != Some("outside_input") {
        return None;
    }
    let name = cx.resolved(rid, r)?;
    lib.rows.iter().find(|row| {
        let own = x.of("pysyn.module_name").iter().filter_map(|(_, m)| x.s(m, "module")).any(|m| {
            m == row.library || m.strip_prefix(row.library.as_str()).is_some_and(|rest| rest.starts_with('.'))
        });
        row.name == name && lib.libraries.contains(&row.library) && !own
    })
}
