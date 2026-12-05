//! F-BPATH, stdhttp.branch_answer_path: for each pre-guard F5, the shared walk over the branch's body statements:
//! `clear` where some path reaches a non-refusing end (e1 a `return`, e3 a raise that leaves, e2 the body's end)
//! passing only p1 (a statement whose calls are each an F7 with no F9 for its name), p2 (a call of a known, plain
//! F-PGH, one call deep) and statements with no call; `through_unread` where no path does so clearly and one meets
//! u1 (a call not read, any statement of another class); `none` where every path ends by a refusing end and none
//! meets u1. E2, THE BODY'S END, is the F5's `body_end_form` `simple_statements_none_an_exit`; where that operand is
//! null (a body of neither form, a compound statement in it among them) the walk is `through_unread`, the walk
//! unread there: it enters no compound statement (p3 struck). A refusing end is read AFTER THE OVERRIDE
//! (`pre_guard_statement::refusing_after`): where C or a read base binds send_error or a T-RELEASE-AFTER name, an end
//! that would be a refusing end is not read, a u1 member, so that by such an end no walk is `none` and none `clear`.
//! No trunk kind of paths is read, and the maker computes no reach of its own. Stops: those of the folder (mod.rs).

use std::collections::BTreeSet;

use super::dispatch_branch::{self, Branch, Disp, Form};
use super::pre_guard_helper::{self, Helper};
use super::pre_guard_statement;
use super::response_write::{self, Write};
use super::{Draft, Facts, finish, str_v};
use crate::trunk::step::{Handed, Returned, Stop};

pub const KIND: &str = "stdhttp.branch_answer_path";

/// An outcome of a path through a statement list.
#[derive(Clone, Copy, Debug, PartialEq, Eq, PartialOrd, Ord)]
pub(super) enum Out {
    /// A non-refusing end (e1, e3).
    Clear,
    /// A refusing end.
    Refusing,
    /// A u1 member met.
    Unread,
    /// The path goes on past the list's end.
    Falls,
}

/// What the walk reads of D's facts.
pub(super) struct Ctx<'c, 'a> {
    pub d: &'c Disp<'a>,
    pub ws: &'c [Write<'a>],
    pub hs: &'c [Helper<'a>],
    pub bs: &'c [Branch],
    /// C or a read base binds send_error or a T-RELEASE-AFTER name (`pre_guard_statement::overriding`).
    pub over: bool,
}

/// Whether every call whose innermost statement is the statement at `i` is read (p1, p2, or the guard call).
pub(super) fn calls_read(facts: &Facts, x: &Ctx, i: usize) -> Result<bool, Stop> {
    for c in x.d.calls(facts)? {
        if x.d.stmt_of(facts.s(c, "statement")?) != Some(i) {
            continue;
        }
        let node = facts.i(c, "node")?.unwrap_or(-1);
        let p1 = x.ws.iter().any(|w| w.node == node && w.f9.is_none() && !w.owner_not_told);
        let p2 = x.hs.iter().any(|h| std::ptr::eq(h.call, c) && pre_guard_helper::plain(facts, h).unwrap_or(false));
        let g = x.d.guard_calls.iter().any(|g| std::ptr::eq(*g, c));
        if !(p1 || p2 || g) {
            return Ok(false);
        }
    }
    Ok(true)
}

fn outcomes_of(facts: &Facts, x: &Ctx, i: usize) -> Result<BTreeSet<Out>, Stop> {
    let d = x.d;
    let s = &d.stmts[i];
    Ok(match s.class.as_str() {
        "Return" => {
            // a call not read (an F7 a release-method gap withholds among them) is u1 before any end is read
            if !calls_read(facts, x, i)? {
                [Out::Unread].into()
            } else {
                match pre_guard_statement::refusing_after(facts, d, x.ws, i, x.over)? {
                    Some(true) => [Out::Refusing].into(),
                    Some(false) => [Out::Clear].into(),
                    None => [Out::Unread].into(),
                }
            }
        }
        "Raise" => {
            if !calls_read(facts, x, i)? {
                [Out::Unread].into()
            } else if pre_guard_statement::refusing_after(facts, d, x.ws, i, x.over)? == Some(true) {
                [Out::Refusing].into()
            } else {
                [Out::Unread].into()
            }
        }
        "If" => match x.bs.iter().find(|b| b.stmt == i) {
            Some(b) if b.form != Form::Other && calls_read(facts, x, i)? => {
                let mut o = list(facts, x, &d.direct(facts, i, "body")?)?;
                let orelse = d.direct(facts, i, "orelse")?;
                if orelse.is_empty() {
                    o.insert(Out::Falls);
                } else {
                    o.extend(list(facts, x, &orelse)?);
                }
                o
            }
            _ => [Out::Unread].into(),
        },
        "Expr" | "Assign" | "AugAssign" | "AnnAssign" | "Pass" => {
            if calls_read(facts, x, i)? { [Out::Falls].into() } else { [Out::Unread].into() }
        }
        _ => [Out::Unread].into(),
    })
}

/// The outcomes of the paths through a statement list.
pub(super) fn list(facts: &Facts, x: &Ctx, l: &[usize]) -> Result<BTreeSet<Out>, Stop> {
    let mut out = BTreeSet::new();
    for &i in l {
        let mut o = outcomes_of(facts, x, i)?;
        let falls = o.remove(&Out::Falls);
        out.extend(o);
        if !falls {
            return Ok(out);
        }
    }
    out.insert(Out::Falls);
    Ok(out)
}

/// The walk's value for a branch: `through_unread` where its `body_end_form` is null; the body's end (e2) read from
/// that operand's second word.
pub(super) fn walk(facts: &Facts, x: &Ctx, b: &Branch) -> Result<Option<&'static str>, Stop> {
    if b.end_form.is_none() {
        return Ok(Some("through_unread"));
    }
    let o = list(facts, x, &x.d.direct(facts, b.stmt, "body")?)?;
    Ok(if o.contains(&Out::Clear) {
        Some("clear")
    } else if o.contains(&Out::Falls) && b.end_form == Some("simple_statements_none_an_exit") {
        // e2, the body's end: a non-refusing end, reached passing only read statements
        Some("clear")
    } else if o.contains(&Out::Unread) {
        Some("through_unread")
    } else {
        Some("none")
    })
}

pub fn make(given: &Handed) -> Returned {
    let facts = Facts::new(given);
    let mut drafts = Vec::new();
    for d in dispatch_branch::dispatchers(&facts, given)? {
        let bs = dispatch_branch::branches(&facts, &d)?;
        let ws = response_write::writes(&facts, given, &d)?;
        let hs = pre_guard_helper::helpers(&facts, &d)?;
        let over = pre_guard_statement::overriding(&facts, given, &d)?.is_some();
        let x = Ctx { d: &d, ws: &ws, hs: &hs, bs: &bs, over };
        for b in bs.iter().filter(|b| b.pre_guard) {
            if let Some(w) = walk(&facts, &x, b)? {
                drafts.push(Draft::known(KIND, vec![("branch", str_v(&b.id)), ("walk", str_v(w))]));
            }
        }
    }
    finish(facts.kinds, drafts)
}
