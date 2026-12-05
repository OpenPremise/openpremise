//! F-GREACH, stdhttp.guard_call_reach: for each guard call of D, the one shared walk at D's own level from D's entry
//! to the statement holding the call: `passed` where every normal path ends by e1, e2 or e3 and no u1 is met;
//! `conditional` where one path ends before the call otherwise (c1: a `return` or a `raise` at D's own level) and
//! no u1 is met. WHEN NOT KNOWN: a u1 member met: `reach` null with the gap `guard-call-reach-unread` (field `reach`)
//! at the first statement of D, in index order, where the walk meets it; where that statement is a compound
//! statement with an F5c fact, the same construct once more withholds that F5c fact whole (written by
//! pre_guard_statement.rs). A PRE-GUARD BRANCH SORTS (p2) by `nx`, its F5's `body_end_form` read as its first word
//! (no trunk kind of paths), and `bp`, its branch answer path: refusing (nx, bp `none`) and exempt (nx, bp `clear`,
//! every pair F-SEL selects named by the declaration's F12 and its list sent) end the path inside the branch as
//! admitted; a branch that can fall through (not nx) or an exempt branch selecting a pair not named is c1; a branch
//! not sorted (nx null, bp `through_unread`, an exempt branch whose pairs F-SEL does not write, an exempt branch
//! where a gap at the input's extent withholds the declared public routes, an `else`) is u1.
//! The walk passes a `try` by p3 and an `if` with no F5 fact by p4 (their statements' `passed_entry_form` is held to
//! the try's and the if's entries); it reads as u1 a loop, a `with`, a `match`, a star-form `try`, a def or a class
//! statement before the call, a `try` holding the call that has a handler or a `finally` that is not `pass` alone,
//! and a statement holding a call not read. `own_level_entry_form`: the order entry's conditions (entry_form.rs),
//! null where `reach` is null under the reach's gap written once more on that field. A refusing end on these walks
//! (p4's sentence) is read after the override (`pre_guard_statement::refusing_after`): where C or a read base binds
//! send_error or a T-RELEASE-AFTER name, no end is a refusing end by it. Stops: those of the folder (mod.rs).

use super::branch_answer_path::Ctx;
use super::dispatch_branch::Branch;
use super::entry_form;
use super::pre_guard_statement;
use super::dispatch_branch::{self, Disp};
use super::pre_guard_helper;
use super::response_write;
use super::{Draft, Facts, GapOn, Place, finish, gap, str_v};
use crate::json::Value;
use crate::trunk::step::{Handed, Made, Returned, Stop};

pub const KIND: &str = "stdhttp.guard_call_reach";
pub const REACH_UNREAD: &str = "stdhttp.guard_call_reach_unread";

/// The walk's answer for one guard call.
pub(super) enum Reach {
    Passed,
    Conditional,
    /// u1 met, at the statement of D of this position.
    Unread(usize),
}

/// How p2 sorts a pre-guard branch.
enum Sort {
    /// A path that ends inside the branch, admitted (b3 refusing, or b5 exempt with every pair named).
    Admitted,
    /// c1: a branch that can fall through, or an exempt branch selecting a pair the declaration does not name.
    NotPassed,
    /// u1: not sorted.
    Unsorted,
}

fn sort(facts: &Facts, x: &GCtx, b: &Branch) -> Result<Sort, Stop> {
    let d = x.d;
    if !d.direct(facts, b.stmt, "orelse")?.is_empty() {
        return Ok(Sort::Unsorted);
    }
    let nx = match b.end_form {
        None => return Ok(Sort::Unsorted),
        Some(w) => w == "simple_statements_last_a_return_or_raise",
    };
    let bp = super::branch_answer_path::walk(facts, x, b)?;
    match bp {
        Some("through_unread") | None => Ok(Sort::Unsorted),
        // p2: "every path that falls through its body go[es] on after it"
        _ if !nx => Ok(Sort::Admitted),
        Some("none") => Ok(Sort::Admitted),
        _ => {
            // exempt: every pair F-SEL selects named by an F12 of the declaration, its list sent
            let Some(pairs) = super::selected_pair::pairs(facts, d, b)? else { return Ok(Sort::Unsorted) };
            if pairs.is_empty() {
                return Ok(Sort::Unsorted);
            }
            if x.sent != "sent" {
                return Ok(Sort::NotPassed);
            }
            // the declared public routes withheld whole by a gap at the input's extent: whether a pair is named is
            // not read, so the branch is not sorted
            for g in facts.of(super::gap_kind(facts.kinds)?) {
                if facts.s(g, "extent")? == Some("input") && facts.s(g, "withholds_kind")? == Some("stdhttp.declared_public_route") {
                    return Ok(Sort::Unsorted);
                }
            }
            for (c, t) in &pairs {
                let mut named = false;
                for f in facts.of("stdhttp.declared_public_route") {
                    named |= facts.s(f, "method")? == Some(c.as_str()) && facts.s(f, "path_template")? == Some(t.as_str());
                }
                if !named {
                    return Ok(Sort::NotPassed);
                }
            }
            Ok(Sort::Admitted)
        }
    }
}

/// A public branch that never falls through (TERM 3 of ring 0, the walk's e2): an F5 the walk admits as exempt.
pub(super) fn public_branch(facts: &Facts, x: &GCtx, b: &Branch) -> Result<bool, Stop> {
    if b.end_form != Some("simple_statements_last_a_return_or_raise") || super::branch_answer_path::walk(facts, x, b)? != Some("clear") {
        return Ok(false);
    }
    Ok(matches!(sort(facts, x, b)?, Sort::Admitted))
}

/// What the walk reads beside the branch walk's context: the declaration's `public_routes` sent or not.
pub(super) struct GCtx<'c, 'a> {
    pub x: Ctx<'c, 'a>,
    pub sent: &'static str,
}

impl<'c, 'a> std::ops::Deref for GCtx<'c, 'a> {
    type Target = Ctx<'c, 'a>;
    fn deref(&self) -> &Ctx<'c, 'a> {
        &self.x
    }
}

/// The walk over a statement list up to the statement holding the call (`target`, a position in D's statements);
/// `passed` gathers the statements p3 and p4 pass.
fn walk_list(facts: &Facts, x: &GCtx, given: &Handed, l: &[usize], target: usize, passed: &mut Vec<usize>) -> Result<Reach, Stop> {
    let d = x.d;
    let mut c1 = false;
    for &i in l {
        let holds = i == target || d.holders(facts, target)?.iter().any(|(h, _)| *h == i);
        let s = &d.stmts[i];
        if holds {
            return Ok(match s.class.as_str() {
                "Try" => {
                    let fin = d.direct(facts, i, "finalbody")?;
                    let pass_alone = fin.is_empty() || (fin.len() == 1 && d.stmts[fin[0]].class == "Pass");
                    if d.direct(facts, i, "handler_body")?.is_empty() && pass_alone && i != target {
                        match walk_list(facts, x, given, &d.direct(facts, i, "body")?, target, passed)? {
                            Reach::Passed if c1 => Reach::Conditional,
                            r => r,
                        }
                    } else {
                        Reach::Unread(i)
                    }
                }
                _ if i == target => {
                    if c1 { Reach::Conditional } else { Reach::Passed }
                }
                // a `with` holding the call is not entered (the nineteenth save), nor any other compound statement
                _ => Reach::Unread(i),
            });
        }
        match s.class.as_str() {
            // c1: a path that ends before the guard call at D's own level
            "Return" | "Raise" => return Ok(Reach::Conditional),
            // p1: a statement with no body of its own that is no end
            // (a def or a class statement before the call is not entered: u1, the nineteenth save)
            "Expr" | "Assign" | "AugAssign" | "AnnAssign" | "Pass" | "Delete" | "Import" | "ImportFrom" | "Global" | "Nonlocal"
            | "Assert" => {}
            // p3: a try not holding the call, no finally and no else, one handler or more, its body p1 statements only,
            // every handler ending every path by a refusing end
            "Try" if p3(facts, x, i)? => passed.push(i),
            // p2: an if with an F5 fact, sorted
            "If" if x.bs.iter().any(|b| b.stmt == i) => {
                let b = x.bs.iter().find(|b| b.stmt == i).ok_or(Stop)?;
                match sort(facts, x, b)? {
                    Sort::Admitted => {}
                    Sort::NotPassed => c1 = true,
                    Sort::Unsorted => return Ok(Reach::Unread(i)),
                }
            }
            // p4: an if with no F5 while VAR is known, no else, its test closed words, its body refusing on every path
            "If" if d.var.is_some() && p4(facts, x, given, i)? => passed.push(i),
            // everything else: u1
            _ => return Ok(Reach::Unread(i)),
        }
    }
    Ok(if c1 { Reach::Conditional } else { Reach::Passed })
}

/// THE ONE SENTENCE: a statement list ends every path by a refusing end, none falling out of it, each end a refusing
/// end as F5c's `refusing_end` names it; no further test of the calls on the path. The walk passes over an `if` with
/// no F5 fact and no `else` whose own body ends every path by this same sentence AND whose own test could not answer
/// by the measure the check holds a statement to: no write fact (F7) and no helper-call fact (F-PGH) at the `if`'s
/// own index (a fact's `index` is the innermost statement of D holding its call, so a call of the test stands at the
/// `if`'s own index and a call of the body at its own statement's). Every other compound statement falls out: a
/// loop, a `try`, a `with`, a `match`, an `if` with an F5 fact or an `else`, an `if` whose body does not end every
/// path so, an `if` with such a fact at its own index.
fn refuses_every_path(facts: &Facts, x: &Ctx, l: &[usize]) -> Result<bool, Stop> {
    let d = x.d;
    for &i in l {
        match d.stmts[i].class.as_str() {
            "Return" | "Raise" => return Ok(pre_guard_statement::refusing_after(facts, d, x.ws, i, x.over)? == Some(true)),
            "If" if x.bs.iter().any(|b| b.stmt == i) => {
                let orelse = d.direct(facts, i, "orelse")?;
                if !refuses_every_path(facts, x, &d.direct(facts, i, "body")?)? || orelse.is_empty() || !refuses_every_path(facts, x, &orelse)? {
                    return Ok(false);
                }
                return Ok(true);
            }
            "Expr" | "Assign" | "AugAssign" | "AnnAssign" | "Pass" => {}
            // an `if` with no F5 fact, no else, no write or helper fact at its own index (its test could not answer),
            // whose own body ends every path by a refusing end: the path into it ends so, and the path that does not
            // enter it goes on in the list
            "If" if d.direct(facts, i, "orelse")?.is_empty()
                && !x.ws.iter().any(|w| w.index == d.stmts[i].index)
                && !x.hs.iter().any(|h| h.index == d.stmts[i].index)
                && refuses_every_path(facts, x, &d.direct(facts, i, "body")?)? => {}
            _ => return Ok(false),
        }
    }
    Ok(false)
}

fn p3(facts: &Facts, x: &GCtx, i: usize) -> Result<bool, Stop> {
    let d = x.d;
    if !d.direct(facts, i, "finalbody")?.is_empty() || !d.direct(facts, i, "orelse")?.is_empty() {
        return Ok(false);
    }
    for k in d.direct(facts, i, "body")? {
        if !matches!(d.stmts[k].class.as_str(), "Expr" | "Assign" | "AugAssign" | "AnnAssign" | "Pass") {
            return Ok(false);
        }
    }
    let mut by: std::collections::BTreeMap<i64, Vec<usize>> = std::collections::BTreeMap::new();
    for k in d.direct(facts, i, "handler_body")? {
        by.entry(facts.i(d.stmts[k].f, "branch")?.unwrap_or(0)).or_default().push(k);
    }
    if by.is_empty() {
        return Ok(false);
    }
    for h in by.values() {
        if !refuses_every_path(facts, x, h)? {
            return Ok(false);
        }
    }
    Ok(true)
}

fn p4(facts: &Facts, x: &GCtx, given: &Handed, i: usize) -> Result<bool, Stop> {
    let d = x.d;
    if !d.direct(facts, i, "orelse")?.is_empty() {
        return Ok(false);
    }
    Ok(super::ring_zero::closed_words_test(facts, given, d, i)? && refuses_every_path(facts, x, &d.direct(facts, i, "body")?)?)
}

/// The reach of each guard call of D, with the statements p3 and p4 pass on the way (the first guard call's walk).
pub(super) fn reaches_and_passed<'a>(facts: &Facts<'a>, given: &Handed, d: &Disp<'a>) -> Result<(Vec<(&'a Made, Reach)>, Vec<usize>), Stop> {
    let bs = dispatch_branch::branches(facts, d)?;
    let ws = response_write::writes(facts, given, d)?;
    let hs = pre_guard_helper::helpers(facts, d)?;
    let over = pre_guard_statement::overriding(facts, given, d)?.is_some();
    let x = GCtx { x: Ctx { d, ws: &ws, hs: &hs, bs: &bs, over }, sent: super::selected_pair::sent(given)? };
    let top: Vec<usize> = (0..d.stmts.len())
        .filter(|k| facts.s(d.stmts[*k].f, "owner_definition").ok().flatten() == Some(d.d_id.as_str()))
        .collect();
    let mut out = Vec::new();
    let mut first_passed = None;
    // A DEF WRITTEN `async def`: the reach not known at D's first statement, from the definition's own fact alone
    // (absent or not known reads as async); else D's OWN SCOPE's yield
    let y = match async_at(facts, d)? {
        Some(k) => Some(k),
        None => yield_at(facts, d)?,
    };
    for c in &d.guard_calls {
        let Some(t) = d.stmt_of(facts.s(c, "statement")?) else { continue };
        let mut passed = Vec::new();
        let mut r = walk_list(facts, &x, given, &top, t, &mut passed)?;
        // D's OWN SCOPE: a yield in it, wherever it stands, makes the reach not known, at the first statement of D's
        // own level that holds it, unless the walk met a u1 earlier (then at that u1's statement); an async D the
        // same, at D's first statement
        if let Some(k) = y {
            r = match r {
                Reach::Unread(i) if own_index(facts, d, i)? <= d.stmts[k].index => Reach::Unread(i),
                _ => Reach::Unread(k),
            };
        }
        out.push((*c, r));
        first_passed.get_or_insert(passed);
    }
    Ok((out, first_passed.unwrap_or_default()))
}

/// The index, in the one numbering, of the statement of D's own level that is or holds the statement at `i`.
fn own_index(facts: &Facts, d: &Disp, i: usize) -> Result<i64, Stop> {
    Ok(d.holders(facts, i)?.last().map_or(d.stmts[i].index, |(h, _)| d.stmts[*h].index))
}

/// A DEF WRITTEN `async def`: where D's own definition fact does not say `is_async` false (true, absent or not
/// known), D's first statement of its own level in index order, the statement the reach's gap stands at. None where
/// the fact says D is not async, or D has no statement of its own level.
fn async_at(facts: &Facts, d: &Disp) -> Result<Option<usize>, Stop> {
    if facts.b(d.d, "is_async")? == Some(false) {
        return Ok(None);
    }
    let mut own = entry_form::own_level(facts, d)?;
    own.sort_by_key(|k| d.stmts[*k].index);
    Ok(own.first().copied())
}

/// A YIELD IN D's OWN SCOPE, WHEREVER IT STANDS (before the guard call, at it or after it). D yields where the
/// definition's own fact says it is a generator, or does not say that it is not (the half counts a yield of D's own
/// scope there, a nested definition's or a lambda's head included and its body not). Where D yields: the statement of
/// D's own level the reach's gap stands at, the first in index order that holds a place the trunk shows a yield of
/// D's scope may stand in: a node under a Yield or YieldFrom (an enclosure of that class); a parameter's default, a
/// decorator or a class base or keyword of a definition whose head is D's scope (written in D's scope), of the form
/// `other`; an expression statement whose value the trunk names by no fact of its own. A statement that is a nested
/// def or class holds its own decorators too (they stand on the lines above the statement's own span, and are D's own
/// nodes). Where none is shown, D's first statement. None where D's own fact says it is no generator.
fn yield_at(facts: &Facts, d: &Disp) -> Result<Option<usize>, Stop> {
    if facts.b(d.d, "is_generator")? == Some(false) {
        return Ok(None);
    }
    let mut own = entry_form::own_level(facts, d)?;
    own.sort_by_key(|k| d.stmts[*k].index);
    let Some(&first) = own.first() else { return Ok(None) };
    let scope = facts.s(d.d, "opens")?;
    // the definitions whose head is D's scope
    let mut heads = Vec::new();
    for f in facts.of("syn.definition") {
        if scope.is_some() && facts.s(f, "written_in")? == scope && facts.s(f, "path")? == Some(d.path.as_str()) {
            heads.push(facts.id(f)?);
        }
    }
    let on_path = |f: &Made| -> Result<bool, Stop> { Ok(facts.s(f, "path")? == Some(d.path.as_str())) };
    let inside = |ss: &[dispatch_branch::Span], f: &Made| -> Result<bool, Stop> {
        Ok(on_path(f)? && dispatch_branch::span_of(facts, f)?.is_some_and(|x| ss.iter().any(|s| s.holds(&x))))
    };
    for &k in &own {
        let s = &d.stmts[k];
        let Some(own_span) = dispatch_branch::span_of(facts, s.f)? else { continue };
        // the statement's own span, and the spans of the decorators of the definition at the statement's node
        let mut ss = vec![own_span];
        let mut defs = Vec::new();
        for f in facts.of("syn.definition") {
            if on_path(f)? && facts.i(f, "node")? == Some(s.node) {
                defs.push(facts.id(f)?);
            }
        }
        for f in facts.of("syn.decorator") {
            if on_path(f)? && facts.s(f, "definition")?.is_some_and(|o| defs.iter().any(|h| h == o)) {
                if let Some(x) = dispatch_branch::span_of(facts, f)? {
                    ss.push(x);
                }
            }
        }
        for e in facts.of("syn.enclosure") {
            if matches!(facts.s(e, "ancestor_class")?, Some("Yield") | Some("YieldFrom")) && inside(&ss, e)? {
                return Ok(Some(k));
            }
        }
        for (kind, owner) in [("syn.parameter", "definition"), ("syn.decorator", "definition"), ("syn.class_base", "class")] {
            for f in facts.of(kind) {
                let other = if kind == "syn.parameter" {
                    facts.b(f, "has_default")? != Some(false) && facts.s(f, "default_form")? == Some("other")
                } else {
                    facts.s(f, "form")? == Some("other")
                };
                if other && facts.s(f, owner)?.is_some_and(|o| heads.iter().any(|h| h == o)) && inside(&ss, f)? {
                    return Ok(Some(k));
                }
            }
        }
        if s.class == "Expr" {
            let mut named = false;
            for kind in ["syn.reference", "syn.call", "syn.literal", "syn.definition", "pysyn.comparison", "pysyn.boolean_operand", "syn.exit"] {
                for f in facts.of(kind) {
                    named |= inside(&ss, f)?;
                }
            }
            if !named {
                return Ok(Some(k));
            }
        }
    }
    Ok(Some(first))
}

/// The statements whose `passed_entry_form` an entry is asked for, by the walk's two sentences that pass them (p3
/// for a `try`, p4 for an `if` with no F5 fact): every `try`
/// (not the star form) and every `if` with no F5 fact of D's own level before the guard that holds no guard call,
/// whether or not an earlier statement stops the walk and whether or not p3 or p4 passes it.
pub(super) fn entry_asked(facts: &Facts, d: &Disp, bs: &[Branch]) -> Result<Vec<usize>, Stop> {
    let Some(g) = d.guard_index else { return Ok(Vec::new()) };
    // a statement that holds a guard call is not one p3 or p4 speaks of
    let mut holding = Vec::new();
    for c in &d.guard_calls {
        if let Some(t) = d.stmt_of(facts.s(c, "statement")?) {
            holding.extend(d.holders(facts, t)?.into_iter().map(|(h, _)| h));
        }
    }
    let mut out = Vec::new();
    for k in entry_form::own_level(facts, d)? {
        let s = &d.stmts[k];
        if s.index < g && !holding.contains(&k) && (s.class == "Try" || (s.class == "If" && bs.iter().all(|b| b.stmt != k))) {
            out.push(k);
        }
    }
    Ok(out)
}

/// The reach of each guard call of D.
pub(super) fn reaches<'a>(facts: &Facts<'a>, given: &Handed, d: &Disp<'a>) -> Result<Vec<(&'a Made, Reach)>, Stop> {
    Ok(reaches_and_passed(facts, given, d)?.0)
}

pub fn make(given: &Handed) -> Returned {
    let facts = Facts::new(given);
    let mut drafts = Vec::new();
    for d in dispatch_branch::dispatchers(&facts, given)? {
        for (c, r) in reaches(&facts, given, &d)? {
            let reach = match r {
                Reach::Passed => str_v("passed"),
                Reach::Conditional => str_v("conditional"),
                Reach::Unread(_) => Value::Null,
            };
            let entry = match r {
                Reach::Unread(_) => None,
                _ => {
                    let g = d.stmt_of(facts.s(c, "statement")?).ok_or(Stop)?;
                    Some(entry_form::own_entry(&facts, &d, g, c)?)
                }
            };
            let own_word = entry.as_ref().and_then(|e| e.word()).map_or(Value::Null, str_v);
            let draft = Draft::known(
                KIND,
                vec![("call", str_v(&facts.id(c)?)), ("function", str_v(&d.d_id)), ("reach", reach), ("own_level_entry_form", own_word)],
            );
            let id = super::draft_id(facts.kinds, &draft)?;
            let mut on = |construct: &'static str, at: Place, field: &'static str| -> Result<(), Stop> {
                drafts.push(gap(
                    facts.kinds,
                    GapOn {
                        construct,
                        at,
                        withholds_kind: KIND,
                        withholds_path: Value::Null,
                        withholds_fact: id.clone(),
                        withholds_field: Some(field),
                        met_by: None,
                        reason: "unread",
                    },
                )?);
                Ok(())
            };
            if let Reach::Unread(i) = r {
                // the reach's gap, and once more on own_level_entry_form, at the same statement
                on(REACH_UNREAD, Place::of(&facts, d.stmts[i].f)?, "own_level_entry_form")?;
                on(REACH_UNREAD, Place::of(&facts, d.stmts[i].f)?, "reach")?;
            }
            if let Some(entry_form::Entry::NotTold(_)) = entry {
                on(entry_form::NOT_TOLD, Place::of(&facts, c)?, "own_level_entry_form")?;
            }
            drafts.push(draft);
        }
    }
    finish(facts.kinds, drafts)
}
