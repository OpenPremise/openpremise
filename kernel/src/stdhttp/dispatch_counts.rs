//! The reading the group's counts share (F-CNT): which calls of D's own nodes are read, by the method-call join, a
//! known F7 or a chain of the instance through a closed-list name (TERM b); and the count's draft. No fact of its own.
//! Stops: those of the folder (mod.rs).

use super::dispatch_branch::Disp;
use super::response_write::Write;
use super::{Draft, Facts};
use crate::json::Value;
use crate::trunk::step::{Handed, Made, Status, Stop};

/// What the counts read of one call of D.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub(super) enum Read {
    /// A join fact resolved true to G.
    Guard,
    /// A join fact resolved true to another definition.
    Other,
    /// Read and not counted: a join resolved false, a known F7, or a TERM b chain.
    Plain,
    /// A call on `self.<m>` whose join fact is not known.
    NotSingle,
    /// Not read.
    Unread,
}

/// TERM b: a call on a chain of the instance whose first attribute is a name of F9-HANDLER-NAMES that no
/// stdhttp.release_name_override (owner handler) or stdhttp.release_name_store fact names, while no gap
/// `release_name_set_computed` stands. A chain through `headers` is not read as plain where an override fact of the
/// handler's way names `MessageClass` (the class the headers are parsed into), or such a fact is not known: the call
/// is then unread.
fn term_b(facts: &Facts, given: &Handed, c: &Made) -> Result<bool, Stop> {
    if facts.s(c, "root")? != Some("self") || facts.i(c, "parts")?.unwrap_or(0) < 3 {
        return Ok(false);
    }
    let Some(dotted) = facts.s(c, "dotted")? else { return Ok(false) };
    let Some(first) = dotted.split('.').nth(1) else { return Ok(false) };
    let rel = super::release(super::dispatch_branch::py(given)?)?;
    if !rel.handler_names.contains(first) {
        return Ok(false);
    }
    for f in facts.of("stdhttp.release_name_override") {
        if facts.s(f, "owner")? == Some("handler") && facts.s(f, "name")? == Some(first) {
            return Ok(false);
        }
        if first == "headers"
            && (!matches!(f.status, Status::Known)
                || (facts.s(f, "owner")? == Some("handler") && facts.s(f, "name")? == Some("MessageClass")))
        {
            return Ok(false);
        }
    }
    for f in facts.of("stdhttp.release_name_store") {
        if facts.s(f, "attribute")? == Some(first) {
            return Ok(false);
        }
    }
    if !super::gaps_of(facts, "stdhttp.release_name_set_computed")?.is_empty() {
        return Ok(false);
    }
    Ok(true)
}

/// The reading of every call of D's own nodes, in source order.
pub(super) fn reads<'a>(facts: &Facts<'a>, given: &Handed, d: &Disp<'a>, ws: &[Write]) -> Result<Vec<(&'a Made, Read)>, Stop> {
    let mut out = Vec::new();
    for c in d.calls(facts)? {
        let node = facts.i(c, "node")?.unwrap_or(-1);
        let cid = facts.id(c)?;
        let j = d.join(facts, &cid)?;
        let not_single = match j {
            Some(j) if j.status != Status::Known => {
                let jid = facts.id(j)?;
                super::gaps_of(facts, "stdhttp.declared_callee_not_single")?.iter().any(|g| facts.s(g, "withholds_fact").ok().flatten() == Some(jid.as_str()))
                    && facts.s(c, "receiver")? == Some("self")
                    && facts.i(c, "parts")? == Some(2)
            }
            _ => false,
        };
        let r = if not_single {
            Read::NotSingle
        } else if let Some(w) = ws.iter().find(|w| w.node == node) {
            if w.f9.is_some() || w.owner_not_told { Read::Unread } else { Read::Plain }
        } else {
            match d.join(facts, &cid)? {
                Some(j) if j.status == Status::Known => match facts.b(j, "resolved")? {
                    Some(true) => {
                        let target = facts.s(j, "target").ok().flatten();
                        if d.g_id.as_deref().is_some_and(|g| target == Some(g)) {
                            Read::Guard
                        } else if target.is_some_and(|t| d.declared_guards.iter().any(|x| x.as_str() == t)) {
                            // another declared guard's definition: never a plain or other call
                            Read::Unread
                        } else {
                            Read::Other
                        }
                    }
                    Some(false) => Read::Plain,
                    None => Read::Unread,
                },
                Some(_) => {
                    if term_b(facts, given, c)? { Read::Plain } else { Read::Unread }
                }
                None => {
                    if term_b(facts, given, c)? { Read::Plain } else { Read::Unread }
                }
            }
        };
        out.push((c, r));
    }
    Ok(out)
}

/// The guard call count's reading of D, the one the count writes and the dispatcher's reading takes its road by:
/// null where a call on `self.<m>` has no single target by the join; the number of calls read as the guard where
/// one is; with none, zero where every call of D's own nodes is read and null where one is not.
pub(super) fn guard_count<'a>(facts: &Facts<'a>, given: &Handed, d: &Disp<'a>) -> Result<Option<i64>, Stop> {
    let ws = super::response_write::writes(facts, given, d)?;
    let rs = reads(facts, given, d, &ws)?;
    let guards = rs.iter().filter(|(_, r)| *r == Read::Guard).count() as i64;
    Ok(if rs.iter().any(|(_, r)| *r == Read::NotSingle) {
        None
    } else if guards > 0 {
        Some(guards)
    } else if rs.iter().any(|(_, r)| *r == Read::Unread) {
        None
    } else {
        Some(0)
    })
}

/// A count's draft: identity the function, value n.
pub(super) fn count(kind: &str, d: &Disp, n: Option<i64>) -> Draft {
    Draft::known(
        kind,
        vec![("function", Value::Str(d.d_id.clone())), ("n", n.map_or(Value::Null, |x| Value::Int(x.to_string())))],
    )
}
