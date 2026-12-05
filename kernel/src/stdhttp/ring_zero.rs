//! RING 0, the closed list of forms a statement of D before the guard may hold (the paper's S1 to S5 and N1 to N7),
//! read from the trunk's facts of each statement's own nodes; the reading the pre-guard statement and helper makers
//! share for the gap `pre-guard-form-unlisted`. No fact of its own. As built here: S1 a one-target `Assign` to a
//! `Name`; S2 an `Expr` whose value is a call of N7; S3 a `return` with no value or of the error call (status a
//! literal 400 to 599, every other argument a constant), a bare `raise`; S4 an `if` (its test read by the nodes) and
//! a plain `try`; S5 `pass`. N1 a constant; N2 a loaded name of the four kinds (D's first parameter with no other
//! binding, VAR where its one binding is shown, a name whose one binding in D before the statement is a literal or a
//! lookup fact, THE CHECK met where that binding stands inside a body, the router's name in the lookup); N3 a one-deep attribute of the first parameter
//! whose name is on F9-HANDLER-NAMES and left the release's (no override or store fact for it, no computed-name gap,
//! no gap overriding the class's attribute machinery); N4 the lookup at a statement with a lookup fact; N5 a compare
//! of one operator `==`, `!=`, `in`, `not in`; N6 `and`, `or` over N5 and `not` over N5; N7 a call on the read list
//! (an F7, a call with a helper fact, the guard call) whose every argument is a constant, no starred argument.
//! A node with a place and no fact that names its class is not on the list. TERM 3: a statement inside a public
//! branch that never falls through (a pre-guard F5 with no else, its `body_end_form` the first word, its walk
//! `clear`, every pair it selects named by the declaration and the member sent: the reach's e2) is read by term 3
//! alone: off the list only where it stores to anything but a plain local name of D (an attribute, a subscript, a
//! name D declares `global` or `nonlocal`). Stops: those of the folder (mod.rs).

use super::dispatch_branch::{self, Disp, span_of};
use super::response_write::Write;
use super::pre_guard_helper::Helper;
use super::{Facts, Release};
use crate::trunk::step::{Handed, Made, Stop};

/// The statements before the guard ring 0 puts off the closed list, by position, each with whether it holds a call.
pub(super) fn off_list<'a>(facts: &Facts<'a>, given: &Handed, d: &Disp<'a>, ws: &[Write<'a>], hs: &[Helper<'a>]) -> Result<Vec<usize>, Stop> {
    let Some(g) = d.guard_index else { return Ok(Vec::new()) };
    let rel = super::release(dispatch_branch::py(given)?)?;
    let first = dispatch_branch::first_param_name(facts, &d.d_id)?;
    let var_shown = match &d.var {
        Some(v) => dispatch_branch::var_binding_shown(facts, d, v)?,
        None => false,
    };
    let written_var = facts.s(d.app, "var")?.map(str::to_string);
    let scope = facts.s(d.d, "opens")?;
    let count = |name: &str| -> usize {
        facts.of("syn.binding").iter().filter(|b| scope.is_some() && facts.s(b, "scope").ok().flatten() == scope && facts.s(b, "name").ok().flatten() == Some(name)).count()
    };
    let first_ok = first.as_deref().is_some_and(|f| count(f) == 1);
    let machinery = machinery_release(facts, d)?;
    let lookups: Vec<&Made> = facts.of("stdhttp.route_table_lookup_binding").to_vec();
    // TERM 3's public branches: the pre-guard F5s the reach's walk admits as exempt
    let bs = dispatch_branch::branches(facts, d)?;
    let x = super::guard_call_reach::GCtx {
        x: super::branch_answer_path::Ctx { d, ws, hs, bs: &bs, over: super::pre_guard_statement::overriding(facts, given, d)?.is_some() },
        sent: super::selected_pair::sent(given)?,
    };
    let mut public = Vec::new();
    for b in bs.iter().filter(|b| b.pre_guard) {
        if super::guard_call_reach::public_branch(facts, &x, b)? {
            public.push(b.stmt);
        }
    }
    // THE CHECK reads the statements before the one asked, in the one numbering, as this loop has already put them
    let out: std::cell::RefCell<Vec<usize>> = std::cell::RefCell::new(Vec::new());
    let unread: Vec<usize> = super::pre_guard_helper::unread_callees(facts, given, d)?.into_iter().map(|(s, _)| s).collect();
    let over = super::pre_guard_statement::overriding(facts, given, d)?.is_some();
    let chk = |bi: usize, name: &str| -> Result<bool, Stop> { check_met(facts, d, bi, name, ws, hs, &out.borrow(), &unread, over) };
    for (i, s) in d.stmts.iter().enumerate() {
        if s.index >= g {
            continue;
        }
        // (the first parameter's own count of bindings still reads there: TERM 3 takes nothing from N2)
        if first_ok && d.holders(facts, i)?.iter().any(|(h, field)| field == "body" && public.contains(h)) {
            if !term_3(facts, d, i)? {
                out.borrow_mut().push(i);
            }
            continue;
        }
        let ok = statement_ok(facts, d, ws, hs, i, &rel, first.as_deref(), first_ok, var_shown, written_var.as_deref(), machinery, &lookups, &count, &chk)?;
        if !ok {
            out.borrow_mut().push(i);
        }
    }
    Ok(out.into_inner())
}

/// THE CHECK (the paper's N2 (iii), a term-b name whose one binding stands inside a body; the fourteenth save's
/// ruling, and the fifteenth's for the refusing end): such a name is admitted only where, in the ruling's words,
/// "between the skipped binding and the first use no statement on the list could answer": every statement of D after
/// the binding up to the name's first use (the one numbering, bodies entered; the first use's own statement left
/// out) is one ring 0 holds (`off` is ring 0's reading of the statements before) and could not answer. A statement
/// with an F7 or a helper fact at its index could, but where F5c's `refusing_end` is true as read after ring 0
/// withholds it (no gap of ring 0 or of the unread callee at the statement, no override of the error call). A
/// binding at D's own level is not asked. A use before the binding, or no use, is not shown: not met.
/// FIRST, WHAT HOLDS THE BINDING: every statement that holds it, read from the binding's statement fact and its
/// owner chain, is an `if` or a plain `try` (ring 0's S4); else the check is not met, whatever stands in the range:
/// a loop, a `with`, a `match`, a `try` of the star form, a def or a class that holds it (a statement that may run
/// its body again runs a statement of lower index between the binding and a later pass's first use).
#[allow(clippy::too_many_arguments)]
fn check_met(facts: &Facts, d: &Disp, bi: usize, name: &str, ws: &[Write], hs: &[Helper], off: &[usize], unread: &[usize], over: bool) -> Result<bool, Stop> {
    let held = d.holders(facts, bi)?;
    if held.is_empty() {
        return Ok(true);
    }
    if held.iter().any(|(h, _)| !matches!(d.stmts[*h].class.as_str(), "If" | "Try")) {
        return Ok(false);
    }
    let b = d.stmts[bi].index;
    // THE CHECK's range ends before the guard call: where the name's first use after the binding stands at or after
    // the statement that holds the guard call (the one numbering), or no use is found, the check is not met; tested
    // after the holders' test and before any statement of the range is read
    let Some(g) = d.guard_index else { return Ok(false) };
    let mut first_use = None;
    for (k, s) in d.stmts.iter().enumerate() {
        if s.index > b && loads(facts, d, k, name)? && first_use.is_none_or(|u| s.index < u) {
            first_use = Some(s.index);
        }
    }
    if !first_use.is_some_and(|u| u < g) {
        return Ok(false);
    }
    for (k, s) in d.stmts.iter().enumerate() {
        if k != bi && s.index < b && loads(facts, d, k, name)? {
            return Ok(false);
        }
        if s.index <= b {
            continue;
        }
        if loads(facts, d, k, name)? {
            return Ok(true);
        }
        // off the list: ring 0's own reading of the statement, or the unread callee's gap standing in its place (a
        // statement in an exempt branch's body is not read by ring 0's test, and its unread callee puts it off all
        // the same)
        if off.contains(&k) || unread.contains(&k) {
            return Ok(false);
        }
        if ws.iter().any(|w| w.index == s.index) || hs.iter().any(|h| h.index == s.index) {
            let refusing_end = !over && super::pre_guard_statement::refusing(facts, d, ws, k)?;
            if !refusing_end {
                return Ok(false);
            }
        }
    }
    Ok(false)
}

/// Whether a statement's own nodes (after its node, before its first held statement or the next statement) load the
/// name, by the trunk's reference facts.
fn loads(facts: &Facts, d: &Disp, k: usize, name: &str) -> Result<bool, Stop> {
    let s = &d.stmts[k];
    let lo = s.node + 1;
    let hi = d.stmts.iter().map(|t| t.node).filter(|n| *n > s.node).min().unwrap_or(i64::MAX);
    let Some(ssp) = span_of(facts, s.f)? else { return Ok(false) };
    for (_, fs) in d.ix.at.range(lo..hi) {
        for f in fs {
            if f.kind == "syn.reference" && facts.s(f, "form")? == Some("name") && facts.s(f, "context")? == Some("load") && facts.s(f, "dotted")? == Some(name) {
                if span_of(facts, f)?.is_some_and(|rs| ssp.holds(&rs)) {
                    return Ok(true);
                }
            }
        }
    }
    Ok(false)
}

/// TERM 3: a statement inside a public branch stores only to plain local names of D: each binding it makes is of
/// D's own scope and made directly (not by `global` or `nonlocal`), and no attribute or subscript of its own nodes is
/// stored to or deleted.
fn term_3(facts: &Facts, d: &Disp, i: usize) -> Result<bool, Stop> {
    let s = &d.stmts[i];
    for b in facts.of("syn.binding") {
        if facts.s(b, "statement")? == Some(s.id.as_str())
            && (facts.s(b, "scope")? != facts.s(d.d, "opens")? || facts.s(b, "via")? != Some("direct"))
        {
            return Ok(false);
        }
    }
    let lo = s.node + 1;
    let hi = d.stmts.iter().map(|t| t.node).filter(|n| *n > s.node).min().unwrap_or(i64::MAX);
    let Some(ssp) = span_of(facts, s.f)? else { return Ok(false) };
    for (_, fs) in d.ix.at.range(lo..hi) {
        for f in fs {
            if f.kind != "syn.reference" || !matches!(facts.s(f, "context")?, Some("store" | "delete" | "update")) {
                continue;
            }
            let Some(rs) = span_of(facts, f)? else { continue };
            if ssp.holds(&rs) && facts.s(f, "form")? != Some("name") {
                return Ok(false);
            }
        }
    }
    Ok(true)
}

/// TERM 1: the class's own attribute machinery is the release's.
fn machinery_release(facts: &Facts, d: &Disp) -> Result<bool, Stop> {
    for c in ["stdhttp.attribute_lookup_overridden", "stdhttp.attribute_store_overridden", "stdhttp.release_name_set_computed"] {
        if !super::gaps_of(facts, c)?.is_empty() {
            return Ok(false);
        }
    }
    for f in facts.of("stdhttp.release_name_store") {
        if matches!(facts.s(f, "attribute")?, Some("__getattr__") | Some("__getattribute__") | Some("__setattr__") | Some("__delattr__")) {
            return Ok(false);
        }
    }
    let _ = d;
    Ok(true)
}

/// Term a: a closed-list name left the release's.
fn left_release(facts: &Facts, rel: &Release, name: &str) -> Result<bool, Stop> {
    if !rel.handler_names.contains(name) {
        return Ok(false);
    }
    for f in facts.of("stdhttp.release_name_override") {
        if facts.s(f, "owner")? == Some("handler") && facts.s(f, "name")? == Some(name) {
            return Ok(false);
        }
    }
    for f in facts.of("stdhttp.release_name_store") {
        if facts.s(f, "attribute")? == Some(name) {
            return Ok(false);
        }
    }
    Ok(super::gaps_of(facts, "stdhttp.release_name_set_computed")?.is_empty())
}

fn scalar(facts: &Facts, l: &Made) -> Result<bool, Stop> {
    Ok(matches!(facts.s(l, "literal_type")?, Some("str") | Some("int") | Some("float") | Some("bytes") | Some("bool") | Some("none") | Some("complex") | Some("ellipsis")))
}

#[allow(clippy::too_many_arguments)]
fn statement_ok(
    facts: &Facts,
    d: &Disp,
    ws: &[Write],
    hs: &[Helper],
    i: usize,
    rel: &Release,
    first: Option<&str>,
    first_ok: bool,
    var_shown: bool,
    written_var: Option<&str>,
    machinery: bool,
    lookups: &[&Made],
    count: &dyn Fn(&str) -> usize,
    chk: &dyn Fn(usize, &str) -> Result<bool, Stop>,
) -> Result<bool, Stop> {
    let s = &d.stmts[i];
    let st = s.f;
    // the statement's own nodes: after its node, before its first held statement or the next statement
    let lo = s.node + 1;
    let hi = d.stmts.iter().map(|t| t.node).filter(|n| *n > s.node).min().unwrap_or(i64::MAX);
    let Some(ssp) = span_of(facts, st)? else { return Ok(false) };
    let has_lookup = lookups.iter().any(|l| facts.s(l, "statement").ok().flatten() == Some(s.id.as_str()));
    match s.class.as_str() {
        "Assign" => {
            let ts: Vec<&&Made> = facts.of("syn.binding").iter().filter(|b| facts.s(b, "statement").ok().flatten() == Some(s.id.as_str())).collect();
            // S1: one target, a Name not declared `global` or `nonlocal` in D (its binding in D's own scope)
            if ts.len() != 1 || facts.s(ts[0], "scope")? != facts.s(d.d, "opens")? {
                return Ok(false);
            }
        }
        "Expr" => {
            if d.ix.of(lo, "syn.call").is_none() {
                return Ok(false);
            }
        }
        "Return" => {
            if d.ix.span(facts, lo)?.is_some_and(|x| ssp.holds(&x)) && lo < hi {
                // a value: only the error call
                let Some(w) = ws.iter().find(|w| w.node == lo) else { return Ok(false) };
                if w.writer != "send_error" || !w.status.is_some_and(|x| (400..=599).contains(&x)) {
                    return Ok(false);
                }
            }
        }
        "Raise" => {
            if d.ix.span(facts, lo)?.is_some_and(|x| ssp.holds(&x)) && lo < hi {
                return Ok(false);
            }
        }
        "If" | "Try" => {
            if s.class == "Try" {
                return Ok(true);
            }
        }
        "Pass" => return Ok(true),
        _ => return Ok(false),
    }
    // every node of the statement's own nodes, by the class of its parent (the trunk's enclosure at distance 1):
    // a parent of a class the list names no form of puts the statement off it (a binary operator, a formatted text,
    // a conditional expression, a comprehension, a lambda, a starred form, an assignment expression, an await, a
    // yield, a display other than a tuple, a subscript other than the lookup, a unary operator other than `not`)
    for e in facts.of("syn.enclosure") {
        if facts.s(e, "path")? != Some(d.path.as_str()) || facts.i(e, "distance")? != Some(1) {
            continue;
        }
        let Some(n) = facts.i(e, "node")? else { continue };
        if n < lo || n >= hi {
            continue;
        }
        let Some(es) = span_of(facts, e)? else { continue };
        if !ssp.holds(&es) {
            continue;
        }
        match facts.s(e, "ancestor_class")?.unwrap_or("") {
            "Assign" | "Expr" | "Return" | "If" | "Compare" | "BoolOp" | "Call" | "Attribute" | "Name" | "Tuple" | "keyword" | "Constant" => {}
            "Subscript" if has_lookup => {}
            "UnaryOp" => {
                let Some(a) = facts.s(e, "ancestor")? else { return Ok(false) };
                let Some(an) = super::header_read::node_of_id(facts, &d.path, a)? else { return Ok(false) };
                if d.ix.of(an, "pysyn.comparison").map(|x| facts.s(x, "test_form")).transpose()?.flatten() != Some("not") {
                    return Ok(false);
                }
            }
            _ => return Ok(false),
        }
    }
    let mut consumed: Vec<dispatch_branch::Span> = Vec::new();
    for (n, fs) in d.ix.at.range(lo..hi) {
        let Some(sp) = d.ix.span(facts, *n)? else { continue };
        if !ssp.holds(&sp) {
            continue;
        }
        if consumed.iter().any(|c| c.holds(&sp)) {
            continue;
        }
        let kinds: Vec<&str> = fs.iter().map(|f| f.kind.as_str()).collect();
        if let Some(c) = fs.iter().find(|f| f.kind == "syn.call") {
            // N7
            let on_list = ws.iter().any(|w| w.node == *n)
                || hs.iter().any(|h| std::ptr::eq(h.call, *c))
                || d.guard_calls.iter().any(|g| std::ptr::eq(*g, *c));
            if !on_list || facts.b(c, "has_star")? == Some(true) || facts.b(c, "has_double_star")? == Some(true) {
                return Ok(false);
            }
            // (D): a callee on the first parameter where that name has another binding in D
            if facts.s(c, "root")?.is_some() && facts.s(c, "root")? == first && !first_ok {
                return Ok(false);
            }
            if let Some(cs) = d.ix.span(facts, n + 1)? {
                consumed.push(cs);
            }
            let cid = facts.id(c)?;
            for a in facts.of("syn.call_argument") {
                if facts.s(a, "call")? == Some(cid.as_str()) {
                    let an = facts.i(a, "node")?.unwrap_or(-1);
                    match d.ix.of(an, "syn.literal") {
                        Some(l) if scalar(facts, l)? => {}
                        _ => return Ok(false),
                    }
                    if facts.b(a, "is_star")? == Some(true) || facts.b(a, "is_double_star")? == Some(true) {
                        return Ok(false);
                    }
                }
            }
            continue;
        }
        if let Some(c) = fs.iter().find(|f| f.kind == "pysyn.comparison") {
            match facts.s(c, "test_form")? {
                Some("compare") => {
                    if facts.i(c, "operators")? != Some(1) || !matches!(facts.s(c, "first_operator")?, Some("Eq") | Some("NotEq") | Some("In") | Some("NotIn")) {
                        return Ok(false);
                    }
                }
                Some("bool_and") | Some("bool_or") => {
                    let Some(ops) = d.ix.bool_operands(facts, *n)? else { return Ok(false) };
                    for o in ops {
                        if d.ix.of(o, "pysyn.comparison").map(|x| facts.s(x, "test_form")).transpose()?.flatten() != Some("compare") {
                            return Ok(false);
                        }
                    }
                }
                Some("not") => {
                    if d.ix.of(n + 2, "pysyn.comparison").map(|x| facts.s(x, "test_form")).transpose()?.flatten() != Some("compare") {
                        return Ok(false);
                    }
                }
                _ => return Ok(false),
            }
            continue;
        }
        if let Some(r) = fs.iter().find(|f| f.kind == "syn.reference") {
            let form = facts.s(r, "form")?;
            let ctx = facts.s(r, "context")?;
            let root = facts.s(r, "root")?;
            // (D) and (D2): a statement holding the first parameter rebound, or VAR not shown
            if root.is_some() && root == first && !first_ok {
                return Ok(false);
            }
            if root.is_some() && root == written_var && !var_shown {
                return Ok(false);
            }
            match (form, ctx) {
                (Some("name"), Some("store")) => {
                    if s.class != "Assign" {
                        return Ok(false);
                    }
                }
                (Some("name"), Some("load")) => {
                    let name = facts.s(r, "dotted")?.unwrap_or("");
                    let ok = (Some(name) == first && first_ok)
                        || (Some(name) == written_var && var_shown)
                        || term_b(facts, d, i, name, lookups, count, chk)?;
                    if !ok {
                        return Ok(false);
                    }
                }
                (Some("attribute_chain"), Some("load")) => {
                    if facts.i(r, "parts")? != Some(2) || root != first || !first_ok || !machinery || !left_release(facts, rel, facts.s(r, "last")?.unwrap_or(""))? {
                        return Ok(false);
                    }
                    consumed.push(sp);
                }
                (Some("subscript_on_chain"), Some("load")) => {
                    if !has_lookup {
                        return Ok(false);
                    }
                }
                _ => return Ok(false),
            }
            continue;
        }
        if let Some(l) = fs.iter().find(|f| f.kind == "syn.literal") {
            if scalar(facts, l)? {
                continue;
            }
            if facts.s(l, "literal_type")? == Some("tuple") && facts.b(l, "all_items_literal")? == Some(true) {
                consumed.push(sp);
                continue;
            }
            return Ok(false);
        }
        if kinds.iter().all(|k| *k == "syn.node" || *k == "syn.call_argument") {
            // the Subscript node of the lookup; a keyword node of an argument
            if has_lookup && d.ix.of(n + 1, "syn.reference").map(|x| facts.s(x, "form")).transpose()?.flatten() == Some("subscript_on_chain") {
                continue;
            }
            if d.ix.of(n + 1, "syn.call_argument").map(|x| facts.s(x, "keyword")).transpose()?.flatten().is_some() {
                continue;
            }
            return Ok(false);
        }
    }
    Ok(true)
}

/// TERM b: a name whose one binding in D, before the statement, is a literal or a lookup fact's; where that binding
/// stands inside a body, THE CHECK (`chk`, `check_met`) must be met as well.
fn term_b(facts: &Facts, d: &Disp, i: usize, name: &str, lookups: &[&Made], count: &dyn Fn(&str) -> usize, chk: &dyn Fn(usize, &str) -> Result<bool, Stop>) -> Result<bool, Stop> {
    if count(name) != 1 {
        return Ok(false);
    }
    let scope = facts.s(d.d, "opens")?;
    let Some(b) = facts.of("syn.binding").iter().copied().find(|b| scope.is_some() && facts.s(b, "scope").ok().flatten() == scope && facts.s(b, "name").ok().flatten() == Some(name)) else {
        return Ok(false);
    };
    let Some(bi) = d.stmt_of(facts.s(b, "statement")?) else { return Ok(false) };
    if d.stmts[bi].index >= d.stmts[i].index || d.stmts[bi].class != "Assign" {
        return Ok(false);
    }
    if lookups.iter().any(|l| facts.s(l, "statement").ok().flatten() == Some(d.stmts[bi].id.as_str()) && facts.b(l, "sole_binding").ok().flatten() == Some(true)) {
        return chk(bi, name);
    }
    // a literal: the statement's value a constant or a tuple of constants ending where the statement ends
    let Some(ssp) = span_of(facts, d.stmts[bi].f)? else { return Ok(false) };
    for l in facts.of("syn.literal") {
        if facts.s(l, "path")? != Some(d.path.as_str()) || facts.s(l, "parent")?.is_some() {
            continue;
        }
        if let Some(ls) = span_of(facts, l)? {
            if ssp.holds(&ls) && (ls.2, ls.3) == (ssp.2, ssp.3) {
                let literal = scalar(facts, l)? || (facts.s(l, "literal_type")? == Some("tuple") && facts.b(l, "all_items_literal")? == Some(true));
                return Ok(literal && chk(bi, name)?);
            }
        }
    }
    Ok(false)
}

/// F-GWALK's closed words for an `if`'s test (p4): every node of the test is a `BoolOp`, a `UnaryOp` `not`, a
/// `Compare` (any of its ten operators), a `Name` admitted by term b (or the instance as an admitted attribute's
/// value), an `Attribute` one deep on the first parameter admitted by term a (and term 1), a `Constant`, or a tuple of
/// constants; anything else is not.
pub(super) fn closed_words_test(facts: &Facts, given: &Handed, d: &Disp, i: usize) -> Result<bool, Stop> {
    let rel = super::release(dispatch_branch::py(given)?)?;
    let first = dispatch_branch::first_param_name(facts, &d.d_id)?;
    let scope = facts.s(d.d, "opens")?;
    let count = |name: &str| -> usize {
        facts.of("syn.binding").iter().filter(|b| scope.is_some() && facts.s(b, "scope").ok().flatten() == scope && facts.s(b, "name").ok().flatten() == Some(name)).count()
    };
    let first_ok = first.as_deref().is_some_and(|f| count(f) == 1);
    let machinery = machinery_release(facts, d)?;
    let lookups: Vec<&Made> = facts.of("stdhttp.route_table_lookup_binding").to_vec();
    // THE CHECK, as ring 0 reads it (the walk's p4 does not pass an `if` whose test loads a name it does not meet)
    let ws = super::response_write::writes(facts, given, d)?;
    let hs = super::pre_guard_helper::helpers(facts, d)?;
    let off = off_list(facts, given, d, &ws, &hs)?;
    let unread: Vec<usize> = super::pre_guard_helper::unread_callees(facts, given, d)?.into_iter().map(|(s, _)| s).collect();
    let over = super::pre_guard_statement::overriding(facts, given, d)?.is_some();
    let chk = |bi: usize, name: &str| -> Result<bool, Stop> { check_met(facts, d, bi, name, &ws, &hs, &off, &unread, over) };
    let (lo, hi) = d.test_range(facts, i)?;
    let mut consumed: Vec<dispatch_branch::Span> = Vec::new();
    for (n, fs) in d.ix.at.range(lo..hi) {
        let Some(sp) = d.ix.span(facts, *n)? else { continue };
        if consumed.iter().any(|c| c.holds(&sp)) {
            continue;
        }
        if fs.iter().any(|f| f.kind == "syn.call") {
            return Ok(false);
        }
        if let Some(c) = fs.iter().find(|f| f.kind == "pysyn.comparison") {
            if !matches!(facts.s(c, "test_form")?, Some("compare") | Some("bool_and") | Some("bool_or") | Some("not")) {
                return Ok(false);
            }
            continue;
        }
        if let Some(r) = fs.iter().find(|f| f.kind == "syn.reference") {
            if facts.s(r, "context")? != Some("load") {
                return Ok(false);
            }
            match facts.s(r, "form")? {
                Some("name") => {
                    let name = facts.s(r, "dotted")?.unwrap_or("");
                    if !term_b(facts, d, i, name, &lookups, &count, &chk)? {
                        return Ok(false);
                    }
                }
                Some("attribute_chain") => {
                    if facts.i(r, "parts")? != Some(2) || facts.s(r, "root")? != first.as_deref() || !first_ok || !machinery
                        || !left_release(facts, &rel, facts.s(r, "last")?.unwrap_or(""))?
                    {
                        return Ok(false);
                    }
                    consumed.push(sp);
                }
                _ => return Ok(false),
            }
            continue;
        }
        if let Some(l) = fs.iter().find(|f| f.kind == "syn.literal") {
            if scalar(facts, l)? {
                continue;
            }
            if facts.s(l, "literal_type")? == Some("tuple") && facts.b(l, "all_items_literal")? == Some(true) {
                consumed.push(sp);
                continue;
            }
            return Ok(false);
        }
        return Ok(false);
    }
    Ok(true)
}
