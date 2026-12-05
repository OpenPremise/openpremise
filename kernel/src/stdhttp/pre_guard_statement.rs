//! F5c, stdhttp.pre_guard_statement: one fact for each statement of D whose index is before the guard's index: its
//! place, its index, the F5 whose body most closely holds it (null at D's own level), its syn.statement, and whether
//! it is a refusing end: a `raise` that leaves D (no `try` of D around it with a handler, no `finally` around it
//! holding a `return`); an F7 `send_error` statement with a literal status 400 to 599 followed by a `return` in the
//! same body, or the last statement of D's body at its own level, and that `return`; a `return` whose value is
//! exactly that call. Where C or a read base binds `send_error` (an F9) or a T-RELEASE-AFTER name (an F9 or a
//! binding in C's body), `refusing_end` is withheld where it would be true (`release-method-overridden`).
//! `passed_entry_form`: on a `try` the guard call's walk passes by p3, the try's entry; on an `if` with no F5 fact
//! it passes by p4, the if's entry (entry_form.rs: the second word where a told condition fails; withheld under
//! `stdhttp.dispatch_entry_condition_not_told` where none fails and one is not told, never the second word there);
//! `no_entry_asked` on every other statement; null only on a fact withheld whole. No fact is written where D holds
//! no guard call. Stops: those of the folder (mod.rs).

use super::dispatch_branch::{self, Branch, Disp, OVERRIDDEN};
use super::response_write::{self, Write};
use super::{Draft, Facts, GapOn, Place, finish, gap, int, not_known, str_v};
use crate::json::Value;
use crate::trunk::step::{Handed, Made, Returned, Status, Stop};

pub const KIND: &str = "stdhttp.pre_guard_statement";

/// The F9 or binding that withholds a refusal's reading: send_error's F9, or a T-RELEASE-AFTER name C binds.
pub(super) fn overriding<'a>(facts: &Facts<'a>, given: &Handed, d: &Disp<'a>) -> Result<Option<&'a Made>, Stop> {
    if let Some(f) = response_write::f9_of(facts, d, "send_error")? {
        return Ok(Some(f));
    }
    let p = dispatch_branch::py(given)?;
    let mut names = Vec::new();
    for r in dispatch_branch::dispatch_rows(p, "T-RELEASE-AFTER")? {
        names.push(r.get("name").and_then(Value::as_str).ok_or(Stop)?.to_string());
    }
    for n in &names {
        if let Some(f) = response_write::f9_of(facts, d, n)? {
            return Ok(Some(f));
        }
    }
    if let Some(c) = d.c {
        let scope = facts.s(c, "opens")?;
        for b in facts.of("syn.binding") {
            if scope.is_some() && facts.s(b, "scope")? == scope && b.status == Status::Known {
                if facts.s(b, "name")?.is_some_and(|x| names.iter().any(|n| n == x)) {
                    return Ok(Some(*b));
                }
            }
        }
    }
    Ok(None)
}

fn error_write<'w, 'a>(ws: &'w [Write<'a>], node: i64) -> Option<&'w Write<'a>> {
    ws.iter().find(|w| w.node == node && w.writer == "send_error" && w.via == "method" && w.status.is_some_and(|s| (400..=599).contains(&s)))
}

/// The statement after one in the same body, where there is one.
fn next_in_body(facts: &Facts, d: &Disp, i: usize) -> Result<Option<usize>, Stop> {
    let s = d.stmts[i].f;
    let (os, od, bf, br, ix) = (facts.s(s, "owner_statement")?, facts.s(s, "owner_definition")?, facts.s(s, "body_field")?, facts.i(s, "branch")?, facts.i(s, "index")?);
    for (k, t) in d.stmts.iter().enumerate() {
        let f = t.f;
        if facts.s(f, "owner_statement")? == os
            && facts.s(f, "owner_definition")? == od
            && facts.s(f, "body_field")? == bf
            && facts.i(f, "branch")? == br
            && facts.i(f, "index")? == ix.map(|x| x + 1)
        {
            return Ok(Some(k));
        }
    }
    Ok(None)
}

/// The previous statement in the same body.
fn prev_in_body(facts: &Facts, d: &Disp, i: usize) -> Result<Option<usize>, Stop> {
    for k in 0..d.stmts.len() {
        if next_in_body(facts, d, k)? == Some(i) {
            return Ok(Some(k));
        }
    }
    Ok(None)
}

/// An Expr statement that is exactly an F7 send_error with status 400 to 599 ending by a return or the function's end.
fn error_end(facts: &Facts, d: &Disp, ws: &[Write], i: usize) -> Result<bool, Stop> {
    let s = &d.stmts[i];
    if s.class != "Expr" || error_write(ws, s.node + 1).is_none() {
        return Ok(false);
    }
    if let Some(n) = next_in_body(facts, d, i)? {
        if d.stmts[n].class == "Return" {
            return Ok(true);
        }
    }
    Ok(facts.s(s.f, "owner_definition")? == Some(d.d_id.as_str()) && facts.b(s.f, "is_last")? == Some(true))
}

/// Whether the statement at `i` is a refusing end, before any override is read.
pub(super) fn refusing(facts: &Facts, d: &Disp, ws: &[Write], i: usize) -> Result<bool, Stop> {
    let s = &d.stmts[i];
    match s.class.as_str() {
        "Raise" => raise_leaves(facts, d, i),
        "Expr" => error_end(facts, d, ws, i),
        "Return" => {
            if let Some(p) = prev_in_body(facts, d, i)? {
                if error_end(facts, d, ws, p)? && next_in_body(facts, d, p)? == Some(i) {
                    return Ok(true);
                }
            }
            // a return whose value is exactly the error call on the instance (not awaited)
            match error_write(ws, s.node + 1) {
                Some(w) => Ok(facts.b(w.call, "awaited")? != Some(true)),
                None => Ok(false),
            }
        }
        _ => Ok(false),
    }
}

/// Whether the statement at `i` is a refusing end, READ AFTER THE OVERRIDE, as this kind's `refusing_end` reads it:
/// Some(false) where it is no refusing end before any override is read; None, not read, where it would be one and
/// `over` holds (C or a read base binds send_error or a T-RELEASE-AFTER name, `overriding`); Some(true) otherwise.
/// Every reader of a refusing end on a path of D reads it by this function, so that a release-after name the class
/// binds is never read as a refusing end.
pub(super) fn refusing_after(facts: &Facts, d: &Disp, ws: &[Write], i: usize, over: bool) -> Result<Option<bool>, Stop> {
    let r = refusing(facts, d, ws, i)?;
    Ok(if r && over { None } else { Some(r) })
}

/// A raise that leaves D: no try of D around it whose body holds it and that has a handler, and no try around it
/// whose finally holds a return.
pub(super) fn raise_leaves(facts: &Facts, d: &Disp, i: usize) -> Result<bool, Stop> {
    for (h, field) in d.holders(facts, i)? {
        if !matches!(d.stmts[h].class.as_str(), "Try" | "TryStar") {
            continue;
        }
        if field == "body" && !d.direct(facts, h, "handler_body")?.is_empty() {
            return Ok(false);
        }
        if field != "finalbody" {
            for k in d.under(facts, h, "finalbody")? {
                if d.stmts[k].class == "Return" {
                    return Ok(false);
                }
            }
        }
    }
    Ok(true)
}

/// The F5 whose body most closely holds the statement at `i`.
pub(super) fn branch_of<'b>(facts: &Facts, d: &Disp, bs: &'b [Branch], i: usize) -> Result<Option<&'b Branch>, Stop> {
    for (h, field) in d.holders(facts, i)? {
        if field == "body" {
            if let Some(b) = bs.iter().find(|b| b.stmt == h) {
                return Ok(Some(b));
            }
        }
    }
    Ok(None)
}

pub fn make(given: &Handed) -> Returned {
    let facts = Facts::new(given);
    let mut drafts = Vec::new();
    for d in dispatch_branch::dispatchers(&facts, given)? {
        let Some(g) = d.guard_index else { continue };
        let bs = dispatch_branch::branches(&facts, &d)?;
        let ws = response_write::writes(&facts, given, &d)?;
        let over = overriding(&facts, given, &d)?;
        // the statement of D where the guard call's reach gap stands, where it is a compound statement
        let hs = super::pre_guard_helper::helpers(&facts, &d)?;
        let off = super::ring_zero::off_list(&facts, given, &d, &ws, &hs)?;
        let unread: Vec<usize> = super::pre_guard_helper::unread_callees(&facts, given, &d)?.into_iter().map(|(s, _)| s).collect();
        let mut reach_gap_at = Vec::new();
        let (reaches, _) = super::guard_call_reach::reaches_and_passed(&facts, given, &d)?;
        let passed = super::guard_call_reach::entry_asked(&facts, &d, &bs)?;
        for (_, r) in reaches {
            if let super::guard_call_reach::Reach::Unread(i) = r {
                if matches!(
                    d.stmts[i].class.as_str(),
                    "If" | "For" | "AsyncFor" | "While" | "Try" | "TryStar" | "With" | "AsyncWith" | "Match" | "FunctionDef" | "AsyncFunctionDef" | "ClassDef"
                ) {
                    reach_gap_at.push(i);
                }
            }
        }
        for (i, s) in d.stmts.iter().enumerate() {
            if s.index >= g {
                continue;
            }
            let branch = branch_of(&facts, &d, &bs, i)?;
            let refuses = refusing(&facts, &d, &ws, i)?;
            let entry = if !passed.contains(&i) {
                None
            } else if s.class == "Try" {
                Some(super::entry_form::try_entry(&facts, &d, i)?)
            } else {
                Some(super::entry_form::if_entry(&facts, &d, i)?)
            };
            let entry_word = match &entry {
                None => str_v("no_entry_asked"),
                Some(e) => e.word().map_or(Value::Null, str_v),
            };
            let mut values = Place::of(&facts, s.f)?.values();
            values.extend([
                ("function", str_v(&d.d_id)),
                ("index", int(s.index)),
                ("branch", branch.map_or(Value::Null, |b| str_v(&b.id))),
                ("statement", str_v(&s.id)),
                ("at_d_level", Value::Bool(branch.is_none())),
                ("refusing_end", if refuses && over.is_some() { Value::Null } else { Value::Bool(refuses) }),
                ("passed_entry_form", entry_word),
            ]);
            let mut draft = Draft::known(KIND, values);
            let not_told = matches!(entry, Some(super::entry_form::Entry::NotTold(_)));
            let form_whole = off.contains(&i) && !unread.contains(&i) && super::pre_guard_helper::first_unhelped_call(&facts, &d, &hs, i)?.is_none();
            if form_whole {
                drafts.push(gap(
                    facts.kinds,
                    GapOn {
                        construct: super::pre_guard_helper::FORM_UNLISTED,
                        at: Place::of(&facts, s.f)?,
                        withholds_kind: KIND,
                        withholds_path: str_v(&d.path),
                        withholds_fact: super::draft_id(facts.kinds, &draft)?,
                        withholds_field: None,
                        met_by: None,
                        reason: "unread",
                    },
                )?);
            }
            let is_end = matches!(s.class.as_str(), "Return" | "Raise") || refuses;
            if !form_whole && is_end && (off.contains(&i) || unread.contains(&i)) {
                draft.set("refusing_end", Value::Null);
                drafts.push(gap(
                    facts.kinds,
                    GapOn {
                        construct: super::pre_guard_helper::FORM_UNLISTED,
                        at: Place::of(&facts, s.f)?,
                        withholds_kind: KIND,
                        withholds_path: str_v(&d.path),
                        withholds_fact: super::draft_id(facts.kinds, &draft)?,
                        withholds_field: Some("refusing_end"),
                        met_by: None,
                        reason: "unread",
                    },
                )?);
                drafts.push(draft);
                continue;
            }
            if form_whole && !reach_gap_at.contains(&i) {
                not_known(facts.kinds, &mut draft, "unread")?;
                drafts.push(draft);
                continue;
            }
            if reach_gap_at.contains(&i) {
                let id = super::draft_id(facts.kinds, &draft)?;
                not_known(facts.kinds, &mut draft, "unread")?;
                drafts.push(gap(
                    facts.kinds,
                    GapOn {
                        construct: super::guard_call_reach::REACH_UNREAD,
                        at: Place::of(&facts, s.f)?,
                        withholds_kind: KIND,
                        withholds_path: str_v(&d.path),
                        withholds_fact: id,
                        withholds_field: None,
                        met_by: None,
                        reason: "unread",
                    },
                )?);
                drafts.push(draft);
                continue;
            }
            if not_told {
                drafts.push(gap(
                    facts.kinds,
                    GapOn {
                        construct: super::entry_form::NOT_TOLD,
                        at: Place::of(&facts, s.f)?,
                        withholds_kind: KIND,
                        withholds_path: str_v(&d.path),
                        withholds_fact: super::draft_id(facts.kinds, &draft)?,
                        withholds_field: Some("passed_entry_form"),
                        met_by: None,
                        reason: "unread",
                    },
                )?);
            }
            if refuses {
                if let Some(f9) = over {
                    let met_kind: &'static str = if f9.kind == "syn.binding" { "syn.binding" } else { "stdhttp.release_name_override" };
                    drafts.push(gap(
                        facts.kinds,
                        GapOn {
                            construct: OVERRIDDEN,
                            at: Place::of(&facts, f9)?,
                            withholds_kind: KIND,
                            withholds_path: str_v(&d.path),
                            withholds_fact: super::draft_id(facts.kinds, &draft)?,
                            withholds_field: Some("refusing_end"),
                            met_by: Some((met_kind, facts.id(f9)?)),
                            reason: "unsupported",
                        },
                    )?);
                }
            }
            drafts.push(draft);
        }
    }
    finish(facts.kinds, drafts)
}
