//! F-LOOKUP, stdhttp.route_table_lookup_binding: one fact for each statement of D that binds one name by a plain
//! one-target `Assign` whose value is exactly `<R>[<VAR>]`, R the declared router's name (the one F11 of kind_word
//! router, its module D's module, R bound nowhere in D's own nodes), written only where the literal table is read
//! whole from the module's own nodes: (a) R has exactly one binding in the module (every scope), a top-level
//! one-target `Assign`; (b) its value a `Dict` display with no `**` part, every key a constant text, every value a
//! tuple of constant texts; (c) every other occurrence of R in the module is a lookup of this form or a membership
//! comparator (`in`, `not in`). `sole_binding`: the bound name has that one binding in D's own scope (no parameter
//! of that name). `table_statement`: R's one binding statement. Stops: those of the folder (mod.rs).

use super::dispatch_branch::{self, Disp, span_of};
use super::{Draft, Facts, Place, finish, int, str_v};
use crate::trunk::step::{Handed, Made, Returned, Status, Stop};

pub const KIND: &str = "stdhttp.route_table_lookup_binding";

/// The declared router's name and its one top-level binding statement, where the literal table is read whole.
fn table<'a>(facts: &Facts<'a>, d: &Disp<'a>) -> Result<Option<(String, &'a Made)>, Stop> {
    let mut routers = Vec::new();
    for a in facts.of("stdhttp.declared_app") {
        if facts.s(a, "kind_word")? == Some("router") {
            routers.push(*a);
        }
    }
    let [r] = routers.as_slice() else { return Ok(None) };
    if r.status != Status::Known {
        return Ok(None);
    }
    let (Some(module), Some(name)) = (facts.s(r, "module")?, facts.s(r, "name")?) else { return Ok(None) };
    if super::module_of(facts, &d.path)? != Some(module) {
        return Ok(None);
    }
    // (a) one binding in the module, every scope counted, top-level one-target Assign
    let mut bs = Vec::new();
    for b in facts.of("syn.binding") {
        if facts.s(b, "path")? == Some(d.path.as_str()) && facts.s(b, "name")? == Some(name) {
            bs.push(*b);
        }
    }
    let [b] = bs.as_slice() else { return Ok(None) };
    let Some(st) = facts.by_id("syn.statement", facts.s(b, "statement")?.unwrap_or(""))? else { return Ok(None) };
    if facts.s(b, "construct")? != Some("assign")
        || facts.s(st, "statement_class")? != Some("Assign")
        || facts.s(st, "body_field")? != Some("module")
    {
        return Ok(None);
    }
    let mut targets = 0;
    for b2 in facts.of("syn.binding") {
        if facts.s(b2, "statement")? == facts.s(b, "statement")? {
            targets += 1;
        }
    }
    if targets != 1 {
        return Ok(None);
    }
    // (b) the value a dict display of constant-text keys and tuple-of-texts values, the whole value
    let Some(ssp) = span_of(facts, st)? else { return Ok(None) };
    let mut dict = None;
    for l in facts.of("syn.literal") {
        if facts.s(l, "path")? == Some(d.path.as_str()) && facts.s(l, "literal_type")? == Some("dict") && facts.s(l, "parent")?.is_none() {
            if let Some(ls) = span_of(facts, l)? {
                if ssp.holds(&ls) && (ls.2, ls.3) == (ssp.2, ssp.3) {
                    dict = Some(*l);
                }
            }
        }
    }
    let Some(dict) = dict else { return Ok(None) };
    if facts.b(dict, "has_spread")? != Some(false) {
        return Ok(None);
    }
    let did = facts.id(dict)?;
    let mut values = 0;
    let mut keys = 0;
    for e in facts.of("syn.literal") {
        if facts.s(e, "parent")? != Some(did.as_str()) {
            continue;
        }
        if facts.i(e, "index")?.is_some() {
            values += 1;
            if facts.s(e, "literal_type")? != Some("tuple") || facts.s(e, "key_form")? != Some("literal") || facts.s(e, "key_str")?.is_none() {
                return Ok(None);
            }
            let eid = facts.id(e)?;
            let mut n = 0;
            for x in facts.of("syn.literal") {
                if facts.s(x, "parent")? == Some(eid.as_str()) {
                    if facts.s(x, "literal_type")? != Some("str") {
                        return Ok(None);
                    }
                    n += 1;
                }
            }
            if facts.i(e, "items")? != Some(n) {
                return Ok(None);
            }
        } else {
            keys += 1;
            if facts.s(e, "literal_type")? != Some("str") {
                return Ok(None);
            }
        }
    }
    if facts.i(dict, "items")? != Some(values) || keys != values {
        return Ok(None);
    }
    // (c) every other occurrence a lookup in D or a membership comparator
    for rf in facts.of("syn.reference") {
        if facts.s(rf, "path")? != Some(d.path.as_str()) || facts.s(rf, "root")? != Some(name) || facts.s(rf, "root_form")? != Some("name") {
            continue;
        }
        let node = facts.i(rf, "node")?.unwrap_or(-1);
        if Some(node) == facts.i(b, "node")? {
            continue;
        }
        if facts.s(rf, "context")? != Some("load") {
            return Ok(None);
        }
        let lookup = facts.s(rf, "form")? == Some("subscript_on_chain") && lookup_stmt(facts, d, rf, name)?.is_some();
        let mut member = false;
        if facts.s(rf, "form")? == Some("name") {
            for c in facts.of("pysyn.comparison") {
                if facts.s(c, "path")? == Some(d.path.as_str()) && matches!(facts.s(c, "first_operator")?, Some("In") | Some("NotIn")) && facts.i(c, "operators")? == Some(1) {
                    if let Some(r) = facts.s(c, "right")? {
                        if super::header_read::node_of_id(facts, &d.path, r)? == Some(node) {
                            member = true;
                        }
                    }
                }
            }
        }
        if !lookup && !member {
            return Ok(None);
        }
    }
    Ok(Some((name.to_string(), st)))
}

/// The statement of D whose whole value is the lookup `<R>[<VAR>]` at this reference, a plain one-target Assign.
fn lookup_stmt(facts: &Facts, d: &Disp, rf: &Made, _r: &str) -> Result<Option<usize>, Stop> {
    let Some(v) = d.var.as_deref() else { return Ok(None) };
    let node = facts.i(rf, "node")?.unwrap_or(-1);
    let Some(i) = d.stmts.iter().rposition(|s| s.node < node) else { return Ok(None) };
    let st = d.stmts[i].f;
    if d.stmts[i].class != "Assign" || facts.i(rf, "parts")? != Some(1) {
        return Ok(None);
    }
    let Some(ssp) = span_of(facts, st)? else { return Ok(None) };
    let Some(rs) = span_of(facts, rf)? else { return Ok(None) };
    if !ssp.holds(&rs) {
        return Ok(None);
    }
    // the slice: a load of the name VAR, closed by the subscript's bracket at the statement's end
    let mut slice = false;
    let mut others = 0;
    for (n, fs) in d.ix.at.range(node + 1..) {
        let Some(sp) = d.ix.span(facts, *n)? else { continue };
        if !ssp.holds(&sp) {
            break;
        }
        for f in fs {
            if f.kind == "syn.reference" && facts.s(f, "form")? == Some("name") && facts.s(f, "dotted")? == Some(v) && facts.s(f, "context")? == Some("load") && sp.2 == ssp.2 && sp.3 + 1 == ssp.3 {
                slice = true;
            } else if matches!(f.kind.as_str(), "syn.call" | "syn.literal" | "pysyn.comparison" | "syn.reference") {
                others += 1;
            }
        }
    }
    let mut targets = 0;
    for b in facts.of("syn.binding") {
        if facts.s(b, "statement")? == Some(d.stmts[i].id.as_str()) {
            targets += 1;
        }
    }
    Ok(if slice && others == 0 && targets == 1 && rs.0 == ssp.0 { Some(i) } else { None })
}

pub fn make(given: &Handed) -> Returned {
    let facts = Facts::new(given);
    let mut drafts = Vec::new();
    for d in dispatch_branch::dispatchers(&facts, given)? {
        if d.var.is_none() {
            continue;
        }
        let Some((r, tst)) = table(&facts, &d)? else { continue };
        let scope = facts.s(d.d, "opens")?;
        // R bound in D's own nodes: no fact
        if facts.of("syn.binding").iter().any(|b| scope.is_some() && facts.s(b, "scope").ok().flatten() == scope && facts.s(b, "name").ok().flatten() == Some(r.as_str())) {
            continue;
        }
        for rf in facts.of("syn.reference") {
            if facts.s(rf, "path")? != Some(d.path.as_str()) || facts.s(rf, "root")? != Some(r.as_str()) || facts.s(rf, "form")? != Some("subscript_on_chain") {
                continue;
            }
            let Some(i) = lookup_stmt(&facts, &d, rf, &r)? else { continue };
            let s = &d.stmts[i];
            let Some(b) = facts.of("syn.binding").iter().copied().find(|b| facts.s(b, "statement").ok().flatten() == Some(s.id.as_str())) else { continue };
            let Some(name) = facts.s(b, "name")? else { continue };
            let n_bind = facts.of("syn.binding").iter().filter(|x| scope.is_some() && facts.s(x, "scope").ok().flatten() == scope && facts.s(x, "name").ok().flatten() == Some(name)).count();
            let param = facts.of("syn.parameter").iter().any(|p| facts.s(p, "definition").ok().flatten() == Some(d.d_id.as_str()) && facts.s(p, "name").ok().flatten() == Some(name));
            let mut values = Place::of(&facts, s.f)?.values();
            values.extend([
                ("function", str_v(&d.d_id)),
                ("index", int(s.index)),
                ("statement", str_v(&s.id)),
                ("name", str_v(name)),
                ("sole_binding", crate::json::Value::Bool(n_bind == 1 && !param)),
                ("table_statement", str_v(&facts.id(tst)?)),
            ]);
            drafts.push(Draft::known(KIND, values));
        }
    }
    finish(facts.kinds, drafts)
}
