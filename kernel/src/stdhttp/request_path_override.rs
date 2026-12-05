//! F3, stdhttp.request_path_override: one fact for each def (or async def) whose name is a T-HOOKS name in the body
//! of a handler class or of a read base, for each handler class it is reached from; the place its def node. Its
//! super call: the first syn.call in the def's own scope whose callee is the attribute `hook` of a call of the name
//! `super` with no arguments. The reach, syn.control_reach, is made by no unit yet: wherever the super call is not
//! null, `super_call_reach` is null with its gap `super_call_reach_unmade` at the statement holding the call, field
//! super_call_reach. Stops: those of the folder (mod.rs).

use super::{Draft, Facts, GapOn, Place, finish, gap, handler_class_id, node_id, str_v};
use crate::json::Value;
use crate::trunk::step::{Handed, Made, Returned, Stop};

pub const KIND: &str = "stdhttp.request_path_override";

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
            for def in facts.of("syn.definition") {
                if facts.s(def, "bound_in")? != Some(scope) || facts.s(def, "definition_kind")? != Some("function") {
                    continue;
                }
                let Some(hook) = facts.s(def, "name")? else { continue };
                if !rel.hooks.contains(hook) {
                    continue;
                }
                let found = super_call(&facts, def, hook)?;
                let call = found.as_ref().map_or(Value::Null, |(c, _)| Value::Str(c.clone()));
                let mut values = Place::of(&facts, def)?.values();
                values.extend([
                    ("class", str_v(&class)),
                    ("hook", str_v(hook)),
                    ("super_call", call),
                    ("super_call_reach", Value::Null),
                ]);
                let fact = Draft::known(KIND, values);
                let gap_on = match found {
                    Some((_, statement)) => Some(gap(
                        facts.kinds,
                        GapOn {
                            construct: "stdhttp.super_call_reach_unmade",
                            at: Place::of(&facts, statement)?,
                            withholds_kind: KIND,
                            withholds_path: fact.get("path").clone(),
                            withholds_fact: super::draft_id(facts.kinds, &fact)?,
                            withholds_field: Some("super_call_reach"),
                            met_by: None,
                            reason: "unsupported",
                        },
                    )?),
                    None => None,
                };
                out.push(fact);
                out.extend(gap_on);
            }
        }
    }
    finish(given.kinds, out)
}

/// The call that is the receiver of a call's callee attribute (`R().hook(...)`: the call `R()`), by the trunk's
/// enclosure facts of that inner call (written for every call, pysyn/shape.rs `call`), not the node two after the
/// call's: the syn.call whose enclosure at distance 2 is the role `func` of a `Call` at the call's own node and whose
/// enclosure at distance 1 is the role `value` of an `Attribute`. None found: none.
fn receiver_call<'a>(facts: &Facts<'a>, path: &str, n: i64) -> Result<Option<&'a Made>, Stop> {
    let call_node = node_id(facts, &Value::Str(path.to_string()), n)?;
    for e in facts.of("syn.enclosure") {
        if facts.s(e, "ancestor")? != Some(call_node.as_str())
            || facts.i(e, "distance")? != Some(2)
            || facts.s(e, "role")? != Some("func")
            || facts.s(e, "ancestor_class")? != Some("Call")
        {
            continue;
        }
        let Some(inner) = facts.s(e, "inner")? else { continue };
        let Some(nd) = facts.by_id("syn.node", inner)? else { continue };
        let Some(at) = facts.i(nd, "node")? else { continue };
        let Some(d) = facts.at("syn.call", path, at)? else { continue };
        for e1 in facts.of("syn.enclosure") {
            if facts.s(e1, "inner")? == Some(inner)
                && facts.i(e1, "distance")? == Some(1)
                && facts.s(e1, "role")? == Some("value")
                && facts.s(e1, "ancestor_class")? == Some("Attribute")
            {
                return Ok(Some(d));
            }
        }
    }
    Ok(None)
}

/// The def's first super call of its hook, by node: its id and the statement that holds it.
fn super_call<'a>(facts: &Facts<'a>, def: &Made, hook: &str) -> Result<Option<(String, &'a Made)>, Stop> {
    let Some(own) = facts.s(def, "opens")? else { return Ok(None) };
    let path = facts.s(def, "path")?.ok_or(Stop)?;
    let mut best: Option<(i64, &Made)> = None;
    for c in facts.of("syn.call") {
        if facts.s(c, "path")? != Some(path)
            || facts.s(c, "scope")? != Some(own)
            || facts.s(c, "attr")? != Some(hook)
            || facts.s(c, "receiver_form")? != Some("call")
        {
            continue;
        }
        let n = facts.i(c, "node")?.ok_or(Stop)?;
        let Some(inner) = receiver_call(facts, path, n)? else { continue };
        let is_super = facts.s(inner, "callee_form")? == Some("name")
            && facts.s(inner, "dotted")? == Some("super")
            && facts.i(inner, "positional")? == Some(0)
            && facts.i(inner, "keywords")? == Some(0);
        if is_super && best.is_none_or(|(b, _)| n < b) {
            best = Some((n, c));
        }
    }
    let Some((_, call)) = best else { return Ok(None) };
    let st_id = facts.s(call, "statement")?.ok_or(Stop)?;
    let st = facts.by_id("syn.statement", st_id)?.ok_or(Stop)?;
    Ok(Some((facts.id(call)?, st)))
}
