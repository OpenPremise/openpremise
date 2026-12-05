//! F-ENCL, stdhttp.call_enclosure: one fact for each guard call of D, read from the statement facts of D's own nodes
//! around it: `handler_end` (`none` where no `try` whose `try` body holds the call has a handler;
//! `raise_or_refusal_every_path` where every handler of every such `try` ends every path by a `raise` or a refusing
//! end; `other` otherwise), `finally_exit` (a `return`, `break` or `continue` in the `finally` or `else` body of such
//! a `try`) and `with_manager` (`none` where no `with` holds the call; `in_ctxmgr` where every manager of every such
//! `with` is a call of a T-CTXMGR class, by the callee's binding site; `other` otherwise). Stops: those of the
//! folder (mod.rs).

use super::dispatch_branch::{self, Disp};
use super::pre_guard_statement;
use super::response_write::{self, Write};
use super::{Draft, Facts, finish, str_v};
use crate::json::Value;
use crate::trunk::step::{Handed, Returned, Stop};

pub const KIND: &str = "stdhttp.call_enclosure";

/// Whether every path through a list of a handler's statements ends by a raise or a refusing end.
/// A refusing end is read after the override (`pre_guard_statement::refusing_after`, `over`): where C or a read base
/// binds send_error or a T-RELEASE-AFTER name, a return that would be a refusing end is none.
fn ends(facts: &Facts, d: &Disp, ws: &[Write], list: &[usize], over: bool) -> Result<bool, Stop> {
    let Some(&last) = list.last() else { return Ok(false) };
    Ok(match d.stmts[last].class.as_str() {
        "Raise" => true,
        "Return" => pre_guard_statement::refusing_after(facts, d, ws, last, over)? == Some(true),
        "If" => {
            let orelse = d.direct(facts, last, "orelse")?;
            ends(facts, d, ws, &d.direct(facts, last, "body")?, over)? && ends(facts, d, ws, &orelse, over)?
        }
        "With" | "AsyncWith" => ends(facts, d, ws, &d.direct(facts, last, "body")?, over)?,
        _ => false,
    })
}

fn handler_bodies(facts: &Facts, d: &Disp, t: usize) -> Result<Vec<Vec<usize>>, Stop> {
    let mut by: std::collections::BTreeMap<i64, Vec<usize>> = std::collections::BTreeMap::new();
    for k in d.direct(facts, t, "handler_body")? {
        by.entry(facts.i(d.stmts[k].f, "branch")?.unwrap_or(0)).or_default().push(k);
    }
    Ok(by.into_values().collect())
}

pub fn make(given: &Handed) -> Returned {
    let p = dispatch_branch::py(given)?;
    let mut ctx = Vec::new();
    for r in dispatch_branch::dispatch_rows(p, "T-CTXMGR")? {
        ctx.push(r.get("name").and_then(Value::as_str).ok_or(Stop)?.to_string());
    }
    let facts = Facts::new(given);
    let mut drafts = Vec::new();
    for d in dispatch_branch::dispatchers(&facts, given)? {
        let ws = response_write::writes(&facts, given, &d)?;
        let over = pre_guard_statement::overriding(&facts, given, &d)?.is_some();
        for call in &d.guard_calls {
            let Some(si) = d.stmt_of(facts.s(call, "statement")?) else { continue };
            let holders = d.holders(&facts, si)?;
            let mut trys = Vec::new();
            let mut withs = Vec::new();
            for (h, field) in &holders {
                match d.stmts[*h].class.as_str() {
                    "Try" | "TryStar" if field == "body" => trys.push(*h),
                    "With" | "AsyncWith" if field == "body" => withs.push(*h),
                    _ => {}
                }
            }
            let mut any_handler = false;
            let mut all_end = true;
            let mut exits = false;
            for t in &trys {
                for hb in handler_bodies(&facts, &d, *t)? {
                    any_handler = true;
                    if !ends(&facts, &d, &ws, &hb, over)? {
                        all_end = false;
                    }
                }
                for field in ["finalbody", "orelse"] {
                    for k in d.under(&facts, *t, field)? {
                        if matches!(d.stmts[k].class.as_str(), "Return" | "Break" | "Continue") {
                            exits = true;
                        }
                    }
                }
            }
            let handler_end = if !any_handler { "none" } else if all_end { "raise_or_refusal_every_path" } else { "other" };
            let mut with_manager = if withs.is_empty() { "none" } else { "in_ctxmgr" };
            for w in &withs {
                let (_, first_body) = d.test_range(&facts, *w)?;
                let mut managers = 0;
                for c in d.calls(&facts)? {
                    let n = facts.i(c, "node")?.unwrap_or(-1);
                    if facts.s(c, "statement")? != Some(d.stmts[*w].id.as_str()) || n >= first_body {
                        continue;
                    }
                    managers += 1;
                    let root = facts.s(c, "root")?.unwrap_or("");
                    let dotted = facts.s(c, "dotted")?.unwrap_or("");
                    let site = facts.at("syn.binding_site", &d.path, n + 1)?;
                    let q = match site {
                        Some(bs) => super::qualified(&facts, bs, dotted, root)?,
                        None => None,
                    };
                    // a callee that is a chain (`m.C()` through `import m`, `a.b.C()` through `import a.b`) is read
                    // `other`: `in_ctxmgr` is given for a class taken by name from its module, and a class reached
                    // through a module's name has no sentence yet
                    if dotted != root || !q.is_some_and(|q| ctx.iter().any(|x| *x == q)) {
                        with_manager = "other";
                    }
                }
                if managers == 0 {
                    with_manager = "other";
                }
            }
            drafts.push(Draft::known(
                KIND,
                vec![
                    ("call", str_v(&facts.id(call)?)),
                    ("handler_end", str_v(handler_end)),
                    ("finally_exit", str_v(if exits { "exits" } else { "none" })),
                    ("with_manager", str_v(with_manager)),
                ],
            ));
        }
    }
    finish(facts.kinds, drafts)
}
