//! F-PGH, stdhttp.pre_guard_helper: one fact for each call of D's own nodes before the guard's index that the
//! method-call join (qualifier class C) resolves true to a definition other than G: D, the call's index, the
//! join's target. A helper's own body (nested defs, classes and lambdas left out) that holds a call on `self` or on
//! `super()`, or a call handing the name `self` on, is past the cap of one call: the gap `before-call-unread` at
//! that inner Call node withholds the whole fact. THE UNREAD CALLEE: in each statement before the guard, a call
//! whose innermost statement it is and that is on no entry of the read list (an F7 of this group, a call of a fact
//! of this kind, the guard call) gives the gap `pre-guard-callee-unread` at the statement, withholding the fact of
//! this kind whose identity is the statement's first such call, written with its identity only. Stops: those of the
//! folder (mod.rs).

use super::dispatch_branch::{self, Disp};
use super::response_write;
use super::{Draft, Facts, GapOn, Place, finish, gap, int, not_known, str_v};
use crate::json::Value;
use crate::trunk::step::{Handed, Made, Returned, Status, Stop};

pub const KIND: &str = "stdhttp.pre_guard_helper";
pub const PAST_CAP: &str = "stdhttp.before_call_unread";
pub const CALLEE_UNREAD: &str = "stdhttp.pre_guard_callee_unread";
pub const FORM_UNLISTED: &str = "stdhttp.pre_guard_form_unlisted";

/// One helper call of D before the guard.
pub(super) struct Helper<'a> {
    pub call: &'a Made,
    pub index: i64,
    pub def: &'a Made,
    /// The inner call past the cap, where there is one.
    pub past_cap: Option<&'a Made>,
}

/// The calls of a definition's own nodes, in source order.
pub(super) fn calls_of<'a>(facts: &Facts<'a>, def: &Made) -> Result<Vec<&'a Made>, Stop> {
    let id = facts.id(def)?;
    let path = facts.s(def, "path")?;
    let mut out = Vec::new();
    for c in facts.of("syn.call") {
        if facts.s(c, "path")? != path {
            continue;
        }
        let Some(f) = super::header_read::function_of(facts, facts.s(c, "scope")?)? else { continue };
        if facts.id(f)? == id {
            out.push(*c);
        }
    }
    out.sort_by_key(|c| facts.i(c, "node").ok().flatten().unwrap_or(0));
    Ok(out)
}

/// Whether a call is on `self` or `super()`, or hands the name `self` on in an argument.
fn on_self(facts: &Facts, c: &Made) -> Result<bool, Stop> {
    if facts.s(c, "receiver")? == Some("self") || facts.s(c, "root")? == Some("super") {
        return Ok(true);
    }
    let cid = facts.id(c)?;
    for a in facts.of("syn.call_argument") {
        if facts.s(a, "call")? == Some(cid.as_str()) && facts.s(a, "dotted")? == Some("self") && facts.i(a, "parts")? == Some(1) {
            return Ok(true);
        }
    }
    Ok(false)
}

/// The helper calls of D before the guard, in source order.
pub(super) fn helpers<'a>(facts: &Facts<'a>, d: &Disp<'a>) -> Result<Vec<Helper<'a>>, Stop> {
    let Some(g) = d.guard_index else { return Ok(Vec::new()) };
    let mut out = Vec::new();
    for c in d.calls(facts)? {
        let Some(index) = d.index_of_call(facts, c)? else { continue };
        if index >= g || d.guard_calls.iter().any(|x| std::ptr::eq(*x, c)) {
            continue;
        }
        let cid = facts.id(c)?;
        let Some(j) = d.join(facts, &cid)? else { continue };
        if j.status != Status::Known || facts.b(j, "resolved")? != Some(true) {
            continue;
        }
        let Some(t) = facts.s(j, "target")? else { continue };
        if d.g_id.as_deref() == Some(t) {
            continue;
        }
        let Some(def) = facts.by_id("syn.definition", t)? else { continue };
        let mut past_cap = None;
        for inner in calls_of(facts, def)? {
            if on_self(facts, inner)? {
                past_cap = Some(inner);
                break;
            }
        }
        out.push(Helper { call: c, index, def, past_cap });
    }
    Ok(out)
}

/// Whether a helper is known and plain by the trunk's two flags.
pub(super) fn plain(facts: &Facts, h: &Helper) -> Result<bool, Stop> {
    Ok(h.past_cap.is_none() && facts.b(h.def, "is_async")? == Some(false) && facts.b(h.def, "is_generator")? == Some(false))
}

/// The first call of each statement before the guard that is on no entry of the read list, by statement.
pub(super) fn unread_callees<'a>(facts: &Facts<'a>, given: &Handed, d: &Disp<'a>) -> Result<Vec<(usize, &'a Made)>, Stop> {
    let Some(g) = d.guard_index else { return Ok(Vec::new()) };
    let ws = response_write::writes(facts, given, d)?;
    let hs = helpers(facts, d)?;
    let mut out: Vec<(usize, &Made)> = Vec::new();
    for c in d.calls(facts)? {
        let Some(si) = d.stmt_of(facts.s(c, "statement")?) else { continue };
        if d.stmts[si].index >= g {
            continue;
        }
        let node = facts.i(c, "node")?.unwrap_or(-1);
        let read = ws.iter().any(|w| w.node == node)
            || hs.iter().any(|h| std::ptr::eq(h.call, c))
            || d.guard_calls.iter().any(|x| std::ptr::eq(*x, c));
        if !read && !out.iter().any(|(s, _)| *s == si) {
            out.push((si, c));
        }
    }
    Ok(out)
}

/// The first call (pre-order) whose innermost statement is the statement at `si` and that has no helper fact.
pub(super) fn first_unhelped_call<'a>(facts: &Facts<'a>, d: &Disp<'a>, hs: &[Helper], si: usize) -> Result<Option<&'a Made>, Stop> {
    for c in d.calls(facts)? {
        if d.stmt_of(facts.s(c, "statement")?) == Some(si) && !hs.iter().any(|h| std::ptr::eq(h.call, c)) {
            return Ok(Some(c));
        }
    }
    Ok(None)
}

pub fn make(given: &Handed) -> Returned {
    let _ = dispatch_branch::py(given)?;
    let facts = Facts::new(given);
    let mut drafts = Vec::new();
    for d in dispatch_branch::dispatchers(&facts, given)? {
        for h in helpers(&facts, &d)? {
            let mut draft = Draft::known(
                KIND,
                vec![
                    ("call", str_v(&facts.id(h.call)?)),
                    ("dispatcher", str_v(&d.d_id)),
                    ("index", int(h.index)),
                    ("definition", str_v(&facts.id(h.def)?)),
                ],
            );
            if let Some(inner) = h.past_cap {
                let id = super::draft_id(facts.kinds, &draft)?;
                not_known(facts.kinds, &mut draft, "unread")?;
                drafts.push(gap(
                    facts.kinds,
                    GapOn {
                        construct: PAST_CAP,
                        at: Place::of(&facts, inner)?,
                        withholds_kind: KIND,
                        withholds_path: Value::Null,
                        withholds_fact: id,
                        withholds_field: None,
                        met_by: None,
                        reason: "unread",
                    },
                )?);
            }
            drafts.push(draft);
        }
        // RING 0: a statement off the closed list, with no unread-callee gap, that holds a call with no fact of this
        // kind: the gap at the statement withholds a fact of this kind at that first call
        let unread = unread_callees(&facts, given, &d)?;
        let ws = response_write::writes(&facts, given, &d)?;
        let hs = helpers(&facts, &d)?;
        for si in super::ring_zero::off_list(&facts, given, &d, &ws, &hs)? {
            if unread.iter().any(|(s, _)| *s == si) {
                continue;
            }
            let Some(c) = first_unhelped_call(&facts, &d, &hs, si)? else { continue };
            let mut draft = Draft::known(
                KIND,
                vec![("call", str_v(&facts.id(c)?)), ("dispatcher", Value::Null), ("index", Value::Null), ("definition", Value::Null)],
            );
            let id = super::draft_id(facts.kinds, &draft)?;
            not_known(facts.kinds, &mut draft, "unread")?;
            drafts.push(gap(
                facts.kinds,
                GapOn {
                    construct: FORM_UNLISTED,
                    at: Place::of(&facts, d.stmts[si].f)?,
                    withholds_kind: KIND,
                    withholds_path: Value::Null,
                    withholds_fact: id,
                    withholds_field: None,
                    met_by: None,
                    reason: "unread",
                },
            )?);
            drafts.push(draft);
        }
        for (si, c) in unread {
            let mut draft = Draft::known(
                KIND,
                vec![("call", str_v(&facts.id(c)?)), ("dispatcher", Value::Null), ("index", Value::Null), ("definition", Value::Null)],
            );
            let id = super::draft_id(facts.kinds, &draft)?;
            not_known(facts.kinds, &mut draft, "unread")?;
            drafts.push(gap(
                facts.kinds,
                GapOn {
                    construct: CALLEE_UNREAD,
                    at: Place::of(&facts, d.stmts[si].f)?,
                    withholds_kind: KIND,
                    withholds_path: Value::Null,
                    withholds_fact: id,
                    withholds_field: None,
                    met_by: None,
                    reason: "unread",
                },
            )?);
            drafts.push(draft);
        }
    }
    finish(facts.kinds, drafts)
}
