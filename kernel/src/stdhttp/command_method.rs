//! F2, stdhttp.command_method: one fact for each binding of a name that begins `do_` in the body of a handler class
//! or of a class of the read set its written bases reach, for each handler class it is reached from; and one for each
//! do_ method of the T-CLASSES class the bases reach (form `release_inherited`, no place), written only where no base
//! on the way is unread. Every binding is written and none chosen. Its gaps: `command_method_async` at an async def,
//! `command_method_form` at a decorated def and at every binding of form `other`, each field body_form. Stops: those
//! of the folder (mod.rs).

use super::{Draft, Facts, GapOn, Place, finish, gap, handler_class_id, int, node_id, str_v};
use crate::json::Value;
use crate::trunk::step::{Handed, Made, Returned, Stop};

pub const KIND: &str = "stdhttp.command_method";

/// The command prefix.
pub const PREFIX: &str = "do_";

/// The step.
pub fn make(given: &Handed) -> Returned {
    let p = super::input(given)?;
    let rel = super::release(p)?;
    let facts = Facts::new(given);
    let mut out = Vec::new();
    for (d, w) in super::written_handler_classes(&facts, p, &rel)? {
        let class = handler_class_id(&facts, d)?;
        let mut classes: Vec<&Made> = vec![d];
        classes.extend(w.read_bases.iter().copied());
        for c in classes {
            let Some(scope) = facts.s(c, "opens")? else { continue };
            let defined_in = facts.id(c)?;
            for b in super::bindings_in(&facts, scope)? {
                let Some(name) = facts.s(b, "name")? else { continue };
                let Some(command) = name.strip_prefix(PREFIX) else { continue };
                out.extend(binding_fact(&facts, b, &class, command, &defined_in)?);
            }
        }
        if w.unread.is_empty() {
            if let Some((q, _)) = &w.reached {
                for (command, decorators, by) in rel.do_methods.get(q).map_or(&[][..], Vec::as_slice) {
                    let mut values = Place::none().values();
                    values.extend([
                        ("class", str_v(&class)),
                        ("command", str_v(command)),
                        ("release_class", str_v(by)),
                        ("defined_in", Value::Null),
                        ("form", str_v("release_inherited")),
                        ("alias_of", Value::Null),
                        ("decorators", int(*decorators)),
                        ("body_form", Value::Null),
                        ("called", Value::Null),
                    ]);
                    out.push(Draft::known(KIND, values));
                }
            }
        }
    }
    finish(given.kinds, out)
}

/// The fact of one class-body binding, and its gap where it has one.
fn binding_fact(facts: &Facts, b: &Made, class: &str, command: &str, defined_in: &str) -> Result<Vec<Draft>, Stop> {
    let at = Place::of(facts, b)?;
    let path = facts.s(b, "path")?.ok_or(Stop)?;
    let node = facts.i(b, "node")?.ok_or(Stop)?;
    let construct = facts.s(b, "construct")?;
    let def = facts.at("syn.definition", path, node)?;
    let (form, alias_of, decorators, body) = match (construct, def) {
        (Some("function_def"), Some(def)) => {
            let decorators = facts.i(def, "decorators")?.unwrap_or(0);
            if facts.b(def, "is_async")? == Some(true) {
                ("async_def", None, decorators, None)
            } else if decorators > 0 {
                ("def", None, decorators, None)
            } else {
                ("def", None, decorators, Some(body_form(facts, def)?))
            }
        }
        (Some("assign"), _) => match alias(facts, b)? {
            Some(v) => ("alias", Some(v), 0, None),
            None => ("other", None, 0, None),
        },
        _ => ("other", None, 0, None),
    };
    let mut values = at.values();
    values.extend([
        ("class", str_v(class)),
        ("command", str_v(command)),
        ("release_class", Value::Null),
        ("defined_in", str_v(defined_in)),
        ("form", str_v(form)),
        ("alias_of", alias_of.map_or(Value::Null, |a: String| Value::Str(a))),
        ("decorators", int(decorators)),
        ("body_form", body.as_ref().map_or(Value::Null, |(f, _)| str_v(f))),
        ("called", body.as_ref().and_then(|(_, c)| c.as_ref()).map_or(Value::Null, |c| str_v(c))),
    ]);
    let fact = Draft::known(KIND, values);
    let construct = match form {
        "async_def" => Some(("stdhttp.command_method_async", "unsupported")),
        "def" if decorators > 0 => Some(("stdhttp.command_method_form", "unread")),
        "other" => Some(("stdhttp.command_method_form", "unread")),
        _ => None,
    };
    let mut out = Vec::new();
    if let Some((c, reason)) = construct {
        let id = super::draft_id(facts.kinds, &fact)?;
        out.push(gap(
            facts.kinds,
            GapOn {
                construct: c,
                at: at.clone(),
                withholds_kind: KIND,
                withholds_path: str_v(path),
                withholds_fact: id,
                withholds_field: Some("body_form"),
                met_by: None,
                reason,
            },
        )?);
    }
    out.insert(0, fact);
    Ok(out)
}

/// For an assignment binding of one target whose value is a single name: that name as written.
fn alias(facts: &Facts, b: &Made) -> Result<Option<String>, Stop> {
    let Some(st_id) = facts.s(b, "statement")? else { return Ok(None) };
    let Some(st) = facts.by_id("syn.statement", st_id)? else { return Ok(None) };
    if facts.s(st, "statement_class")? != Some("Assign") {
        return Ok(None);
    }
    let path = facts.v(st, "path")?;
    let st_node = node_id(facts, path, facts.i(st, "node")?.ok_or(Stop)?)?;
    let mut targets = 0;
    let mut value: Option<String> = None;
    for e in facts.of("syn.enclosure") {
        if facts.s(e, "ancestor")? == Some(st_node.as_str()) && facts.i(e, "distance")? == Some(1) {
            match facts.s(e, "role")? {
                Some("targets") => targets += 1,
                Some("value") => value = facts.s(e, "inner")?.map(str::to_string),
                _ => {}
            }
        }
    }
    let (Some(inner), 1) = (value, targets) else { return Ok(None) };
    for r in facts.of("syn.reference") {
        if facts.v(r, "path")?.as_str() == path.as_str() {
            let n = facts.i(r, "node")?.ok_or(Stop)?;
            if node_id(facts, path, n)? == inner && facts.s(r, "form")? == Some("name") && facts.i(r, "parts")? == Some(1) {
                return Ok(facts.s(r, "dotted")?.map(str::to_string));
            }
        }
    }
    Ok(None)
}

/// An undecorated def's body form: `call_self_method` where the body, a leading string statement left out, is one
/// expression or return statement whose value is a call with no arguments of `self.<m>`, `self` the def's first
/// parameter; `other` otherwise. With `<m>` for the first.
pub(super) fn body_form(facts: &Facts, def: &Made) -> Result<(&'static str, Option<String>), Stop> {
    let def_id = facts.id(def)?;
    let mut body: Vec<(i64, &Made)> = Vec::new();
    for s in facts.of("syn.statement") {
        if facts.s(s, "owner_definition")? == Some(def_id.as_str()) && matches!(facts.v(s, "owner_statement")?, Value::Null) {
            body.push((facts.i(s, "index")?.unwrap_or(0), *s));
        }
    }
    body.sort_by_key(|(i, _)| *i);
    let path = facts.s(def, "path")?.ok_or(Stop)?;
    if let Some((_, first)) = body.first() {
        if facts.s(first, "statement_class")? == Some("Expr") && body.len() > 1 {
            let n = facts.i(first, "node")?.ok_or(Stop)?;
            // the statement's value, by the trunk's one enclosure of a literal that is no item of a display (its
            // parent alone, pysyn/shape.rs `literal`), not the node after the statement's
            if let Some(l) = statement_value(facts, "syn.literal", path, n)? {
                if facts.s(l, "literal_type")? == Some("str") {
                    body.remove(0);
                }
            }
        }
    }
    let other = Ok(("other", None));
    let [(_, st)] = body.as_slice() else { return other };
    if !matches!(facts.s(st, "statement_class")?, Some("Expr") | Some("Return")) {
        return other;
    }
    let n = facts.i(st, "node")?.ok_or(Stop)?;
    // the statement's value, by the trunk's enclosure of role `value` under the statement's own node (written for
    // every call, pysyn/shape.rs `call`), not the node after the statement's
    let Some(call) = statement_value(facts, "syn.call", path, n)? else { return other };
    let first_param = facts
        .of("syn.parameter")
        .iter()
        .find(|q| facts.s(q, "definition").ok().flatten() == Some(def_id.as_str()) && facts.i(q, "index").ok().flatten() == Some(0))
        .copied();
    let Some(param) = first_param else { return other };
    let ok = facts.s(call, "callee_form")? == Some("attribute_chain")
        && facts.i(call, "parts")? == Some(2)
        && facts.i(call, "positional")? == Some(0)
        && facts.i(call, "keywords")? == Some(0)
        && facts.b(call, "has_star")? != Some(true)
        && facts.b(call, "has_double_star")? != Some(true)
        && facts.s(param, "name")? == Some("self")
        && facts.s(call, "root")? == Some("self");
    if ok { Ok(("call_self_method", facts.s(call, "last")?.map(str::to_string))) } else { other }
}

/// The fact of `kind` (a syn.call or a syn.literal) that is a statement's `value` (an Expr's or a Return's): the one
/// at the inner node of the syn.enclosure of role `value`, at distance 1, whose ancestor is the statement's node.
fn statement_value<'a>(facts: &Facts<'a>, kind: &str, path: &str, st: i64) -> Result<Option<&'a Made>, Stop> {
    let sid = node_id(facts, &Value::Str(path.to_string()), st)?;
    for e in facts.of("syn.enclosure") {
        if facts.s(e, "ancestor")? == Some(sid.as_str())
            && facts.s(e, "role")? == Some("value")
            && facts.i(e, "distance")? == Some(1)
            && let Some(inner) = facts.s(e, "inner")?
            && let Some(nd) = facts.by_id("syn.node", inner)?
            && let Some(at) = facts.i(nd, "node")?
            && let Some(f) = facts.at(kind, path, at)?
        {
            return Ok(Some(f));
        }
    }
    Ok(None)
}
