//! F-GSHAPE, stdhttp.guard_shape: one fact for each G, a def or async def of the read set whose qualified name (its
//! file's module name, the module-level class whose body holds it, if any, and its name, joined by `.`) is the
//! `definition` text of a stdhttp.declared_guard fact. Its values are of the carrier read R (the first header_read in
//! G's own nodes of a carrier name and receiver self_headers or param_headers; else the read at the call site in D,
//! the declared app's dispatcher, that is the whole argument of D's one guard call), the name v it is bound to, and
//! the first test T of v after it; each as the paper's sentences say. The value Q-ABSENT gives a test is stated here
//! over the paper's closed list (`not v`, `v is None`, `v is not None`, `v == None`, `v != None`, and `or`/`and` of
//! these by short circuit), for None and for the empty text: no unit makes the trunk's field. D's one guard call is
//! the method-call join's answer for a callee `self.<m>` and the trunk's syn.definition_edge (call by name) for a
//! callee that is one name. test_place_form (list B) and test_body_form (list A) are closed written forms, read from
//! the syn.statement facts of G and of T's body (class, body field, order written) and from no fact of paths; where T
//! is an `if` outside its form, each is null under the gap `stdhttp.test_form_outside_list` at T. raise_leaves is
//! never `leaves` where T's body holds, at any depth, a way out that is no raise (a return, a break, a continue): where
//! the word would be `leaves` it is null there under the same gap at T; a word that says the raise does not leave
//! (handled_in_try, finally_returns, under_with) is written as before. Where T is no `if`, test_place_form, test_body_form and raise_leaves are null
//! by form: there is no such if, and no gap is owed; first_test_on_empty is null by form wherever first_test is
//! other_test (T no `if`, or an `if` whose test is not the absent test). Where there is no R and G holds an unread name, a read of another form or a call that hands on `self` or a
//! parameter, carrier_read is null with that gap (and the count's n with one of its own); a T-AFTER override
//! withholds raise_leaves. entry_shape_form, where both list operands are non-null, runs the paper's c1 to c21 in its
//! order as tests from facts (places, the tree's own node order, no fact of paths): a told condition failed gives
//! the second word; where every told condition holds, a condition the trunk's facts do not tell stands between the
//! fact and the first word, and the operand is null under the gap `stdhttp.guard_entry_condition_not_told` at T.
//! Two conditions are read from an operand of a fact: c8's part on the return annotation (`return_annotation_absent`,
//! the def's own `returns_annotated`, which the half writes on every def) and c20's last check
//! (`raise_first_on_its_line`, the raise statement's `first_on_line`, which is null on every statement until the
//! snapshot says where each logical line begins: not told until then). WHAT IS NOT READ OUTSIDE THE ENTRY: the fact is
//! not known whole under `stdhttp.guard_call_not_read` where D was not read (an app fact not known, an app of the word
//! app with no dispatcher, two or more dispatchers, the one not found, or the declared app kind withheld) or
//! where a call of D that could be G's has a
//! join fact or a call-by-name edge not known, or neither under a gap of wider extent on those kinds, or where a
//! statement or comparison fact at the guard call's place that says whether the call is an `if`'s test stands not
//! known (form_b is not nullable); a read of G's own
//! not known, or with its name not read, before the chosen carrier read, and such a read at an argument of the guard
//! call, give carrier_read null under that read's gap; before_read is null under `stdhttp.yield_not_placed` where G is
//! a generator (or that is not told), no told exit stands before R, and a statement does: a yield with no operand has
//! no fact that places it. c18's write test also reads every other file of the input, a write rooted at the guard's
//! own module by the root's binding site, and is not told where that file's facts are withheld. Stops: those of the
//! folder (mod.rs).

use std::collections::{BTreeMap, BTreeSet};

use super::header_read::{self, OVERRIDDEN, READ_FORM, NAME_UNREAD, STORED};
use super::{Draft, Facts, GapOn, Place, finish, gap, str_v};
use crate::json::Value;
use crate::trunk::step::{Handed, Made, PyInput, Returned, Status, Stop};

pub const KIND: &str = "stdhttp.guard_shape";
pub const PAST_CAP: &str = "stdhttp.callee_body_past_cap";
pub const FORM_OUTSIDE: &str = "stdhttp.test_form_outside_list";
pub const NOT_TOLD: &str = "stdhttp.guard_entry_condition_not_told";
pub const CALL_NOT_READ: &str = "stdhttp.guard_call_not_read";
pub const YIELD_NOT_PLACED: &str = "stdhttp.yield_not_placed";
const JOIN: &str = "stdhttp.method_call_join";
const EDGE: &str = "syn.definition_edge";
const F9: &str = "stdhttp.release_name_override";

/// A written span: line, col, end_line, end_col.
#[derive(Clone, Copy, Debug, PartialEq, Eq, PartialOrd, Ord)]
pub(super) struct Span(i64, i64, i64, i64);

impl Span {
    fn holds(&self, o: &Span) -> bool {
        (self.0, self.1) <= (o.0, o.1) && (o.2, o.3) <= (self.2, self.3)
    }
}

fn span_of(facts: &Facts, f: &Made) -> Result<Option<Span>, Stop> {
    Ok(match (facts.i(f, "line")?, facts.i(f, "col")?, facts.i(f, "end_line")?, facts.i(f, "end_col")?) {
        (Some(a), Some(b), Some(c), Some(d)) => Some(Span(a, b, c, d)),
        _ => None,
    })
}

/// A gap that withholds a field of G's facts: its construct, place, ground and reason.
#[derive(Clone)]
pub(super) struct Withheld {
    /// The construct: one of the folder's constants, or, for a read not known under a gap no constant names, that
    /// gap's own construct.
    pub construct: std::borrow::Cow<'static, str>,
    pub at: Place,
    /// The ground: its kind and its fact id.
    pub met_by: Option<(String, String)>,
    pub reason: &'static str,
}

/// What this group says of one G.
pub(super) struct Shape<'a> {
    pub def: &'a Made,
    pub values: Vec<(&'static str, Value)>,
    /// The gap on carrier_read (and on the count's n).
    pub carrier_gap: Option<Withheld>,
    /// The gaps on test_place_form and test_body_form (T an `if` outside its written form), each with its field.
    pub form_gaps: Vec<(&'static str, Withheld)>,
    /// The gap on raise_leaves (a T-AFTER override).
    pub after_gap: Option<Withheld>,
    /// The gap on entry_shape_form (a condition of the entry the trunk's facts do not tell).
    pub entry_gap: Option<Withheld>,
    /// The count of G's statements before T; null where there is no T.
    pub n: Value,
    /// The gap that withholds the whole fact (the guard call, or the dispatcher, not read); it wins over every other.
    pub call_gap: Option<Withheld>,
    /// The gap on before_read (G a generator whose yield no fact places may stand before R).
    pub yield_gap: Option<Withheld>,
}

/// The facts of one path that have a place, by node: the trunk's kinds this group reads for expressions.
struct Index<'a> {
    at: BTreeMap<i64, Vec<&'a Made>>,
}

impl<'a> Index<'a> {
    fn new(facts: &Facts<'a>, path: &str) -> Result<Index<'a>, Stop> {
        let mut at: BTreeMap<i64, Vec<&Made>> = BTreeMap::new();
        for k in ["pysyn.comparison", "syn.reference", "syn.literal", "syn.call", "syn.node"] {
            for f in facts.of(k) {
                if facts.s(f, "path")? == Some(path) {
                    if let Some(n) = facts.i(f, "node")? {
                        at.entry(n).or_default().push(*f);
                    }
                }
            }
        }
        Ok(Index { at })
    }

    fn of(&self, facts: &Facts, node: i64, kind: &str) -> Option<&'a Made> {
        let _ = facts;
        self.at.get(&node).and_then(|v| v.iter().find(|f| f.kind == kind).copied())
    }

    fn span(&self, facts: &Facts, node: i64) -> Result<Option<Span>, Stop> {
        if let Some(v) = self.at.get(&node) {
            for f in v {
                if let Some(s) = span_of(facts, f)? {
                    return Ok(Some(s));
                }
            }
        }
        Ok(None)
    }
}

/// Whether a node is a load of the Name v.
fn is_v(facts: &Facts, ix: &Index, node: i64, v: &str) -> Result<bool, Stop> {
    match ix.of(facts, node, "syn.reference") {
        Some(r) => Ok(facts.s(r, "form")? == Some("name") && facts.s(r, "context")? == Some("load") && facts.s(r, "dotted")? == Some(v)),
        None => Ok(false),
    }
}

/// Q-ABSENT over the expression at a node, with v None (`empty` false) or the empty text (`empty` true): Some(value)
/// for a form of the closed list, None where an operand reached is outside it.
fn q_absent(facts: &Facts, ix: &Index, path: &str, node: i64, v: &str, empty: bool) -> Result<Option<bool>, Stop> {
    let Some(c) = ix.of(facts, node, "pysyn.comparison") else { return Ok(None) };
    match facts.s(c, "test_form")? {
        Some("not") => Ok(if is_v(facts, ix, node + 2, v)? { Some(true) } else { None }),
        Some("compare") => {
            if facts.i(c, "operators")? != Some(1) {
                return Ok(None);
            }
            let (Some(l), Some(r)) = (facts.s(c, "left")?, facts.s(c, "right")?) else { return Ok(None) };
            let (Some(ln), Some(rn)) = (header_read::node_of_id(facts, path, l)?, header_read::node_of_id(facts, path, r)?) else {
                return Ok(None);
            };
            let none = ix.of(facts, rn, "syn.literal").map(|lit| facts.s(lit, "literal_type")).transpose()?.flatten() == Some("none");
            if !is_v(facts, ix, ln, v)? || !none {
                return Ok(None);
            }
            Ok(match facts.s(c, "first_operator")? {
                Some("Is") | Some("Eq") => Some(!empty),
                Some("IsNot") | Some("NotEq") => Some(empty),
                _ => None,
            })
        }
        Some(form @ ("bool_or" | "bool_and")) => {
            let or = form == "bool_or";
            let Some(whole) = span_of(facts, c)? else { return Ok(None) };
            let mut cur = node + 2;
            loop {
                let val = q_absent(facts, ix, path, cur, v, empty)?;
                let Some(b) = val else { return Ok(None) };
                if b == or {
                    return Ok(Some(or));
                }
                let Some(sp) = ix.span(facts, cur)? else { return Ok(None) };
                // the next operand: the first node after this one that starts past its end, inside the whole
                let mut next = None;
                for (n, fs) in ix.at.range(cur + 1..) {
                    let mut s = None;
                    for f in fs {
                        if let Some(x) = span_of(facts, f)? {
                            s = Some(x);
                            break;
                        }
                    }
                    let Some(s) = s else { continue };
                    if !whole.holds(&s) {
                        break;
                    }
                    if (s.0, s.1) >= (sp.2, sp.3) {
                        next = Some(*n);
                        break;
                    }
                }
                match next {
                    Some(n) => cur = n,
                    None => return Ok(Some(!or)),
                }
            }
        }
        _ => Ok(None),
    }
}

/// G's statements and their holding.
struct Body<'a> {
    stmts: Vec<&'a Made>,
    by_id: BTreeMap<String, &'a Made>,
}

impl<'a> Body<'a> {
    /// G's statements: those whose scope is the one G opens (bodies entered; an inner def or class one statement).
    fn new(facts: &Facts<'a>, g: &Made) -> Result<Body<'a>, Stop> {
        let mut stmts = Vec::new();
        let mut by_id = BTreeMap::new();
        let scope = facts.s(g, "opens")?;
        for s in facts.of("syn.statement") {
            if scope.is_some() && facts.s(s, "scope")? == scope {
                stmts.push(*s);
                by_id.insert(facts.id(s)?, *s);
            }
        }
        stmts.sort_by_key(|s| facts.i(s, "node").ok().flatten().unwrap_or(0));
        Ok(Body { stmts, by_id })
    }

    fn node(facts: &Facts, s: &Made) -> i64 {
        facts.i(s, "node").ok().flatten().unwrap_or(-1)
    }

    /// The statements that hold `s`, innermost first, each with the body field of the one it holds.
    fn holders(&self, facts: &Facts<'a>, s: &'a Made) -> Result<Vec<(&'a Made, Option<&'a str>)>, Stop> {
        let mut out = Vec::new();
        let mut cur = s;
        while let Some(o) = facts.s(cur, "owner_statement")? {
            let Some(h) = self.by_id.get(o).copied() else { break };
            out.push((h, facts.s(cur, "body_field")?));
            cur = h;
        }
        Ok(out)
    }

    fn holds(&self, facts: &Facts, x: &Made, y: &'a Made) -> Result<bool, Stop> {
        let xn = Body::node(facts, x);
        Ok(self.holders(facts, y)?.iter().any(|(h, _)| Body::node(facts, h) == xn))
    }

    /// The innermost statement of G whose span holds a node's span.
    fn of_node(&self, facts: &Facts<'a>, node: i64, sp: Span) -> Result<Option<&'a Made>, Stop> {
        let mut best = None;
        for s in &self.stmts {
            if Body::node(facts, s) > node {
                break;
            }
            if span_of(facts, s)?.is_some_and(|x| x.holds(&sp)) {
                best = Some(*s);
            }
        }
        Ok(best)
    }

    /// The statements held in a statement's body field (any depth), in pre-order.
    fn under(&self, facts: &Facts<'a>, x: &Made, field: &str) -> Result<Vec<&'a Made>, Stop> {
        let xn = Body::node(facts, x);
        let mut out = Vec::new();
        for s in &self.stmts {
            let hs = self.holders(facts, s)?;
            if let Some(i) = hs.iter().position(|(h, _)| Body::node(facts, h) == xn) {
                let f = if i == 0 { facts.s(s, "body_field")? } else { facts.s(hs[i - 1].0, "body_field")? };
                if f == Some(field) {
                    out.push(*s);
                }
            }
        }
        Ok(out)
    }

    /// The statements directly in a statement's body field, in order.
    fn direct(&self, facts: &Facts<'a>, x: &Made, field: &str) -> Result<Vec<&'a Made>, Stop> {
        let xid = facts.id(x)?;
        let mut out = Vec::new();
        for s in &self.stmts {
            if facts.s(s, "owner_statement")? == Some(xid.as_str()) && facts.s(s, "body_field")? == Some(field) {
                out.push(*s);
            }
        }
        Ok(out)
    }
}

fn class(facts: &Facts, s: &Made) -> Result<String, Stop> {
    Ok(facts.s(s, "statement_class")?.unwrap_or("").to_string())
}

/// The sixteen simple statement classes: a statement with no body of statements.
const SIMPLE: [&str; 16] = ["Expr", "Assign", "AugAssign", "AnnAssign", "TypeAlias", "Return", "Delete", "Pass", "Break",
    "Continue", "Raise", "Global", "Nonlocal", "Import", "ImportFrom", "Assert"];

/// LIST A, test_body_form of an `if` T: only simple statements in T's body, the last a raise and no raise, return,
/// break or continue before it; or only simple statements, the last not a raise; else none (the form not met).
fn body_form(facts: &Facts, body: &Body, t: &Made) -> Result<Option<&'static str>, Stop> {
    let tb = body.direct(facts, t, "body")?;
    let classes = tb.iter().map(|s| class(facts, s)).collect::<Result<Vec<_>, _>>()?;
    let Some(last) = classes.last() else { return Ok(None) };
    if !classes.iter().all(|c| SIMPLE.contains(&c.as_str())) {
        return Ok(None);
    }
    if last != "Raise" {
        return Ok(Some("simple_statements_last_not_a_raise"));
    }
    let early = classes[..classes.len() - 1].iter().any(|c| matches!(c.as_str(), "Raise" | "Return" | "Break" | "Continue"));
    Ok(if early { None } else { Some("simple_statements_last_a_raise") })
}

/// LIST B, test_place_form of an `if` T: T a statement of G's body at its own level, every statement before it there
/// an assignment or an expression statement (none before included).
fn place_form(facts: &Facts, body: &Body, t: &Made) -> Result<bool, Stop> {
    if facts.s(t, "owner_statement")?.is_some() || facts.s(t, "body_field")? != Some("body") {
        return Ok(false);
    }
    let tn = Body::node(facts, t);
    for s in &body.stmts {
        if Body::node(facts, s) >= tn {
            break;
        }
        if facts.s(s, "owner_statement")?.is_some() {
            continue;
        }
        if !matches!(class(facts, s)?.as_str(), "Assign" | "AnnAssign" | "AugAssign" | "Expr") {
            return Ok(false);
        }
    }
    Ok(true)
}

/// Each handler's body of a try, by branch.
fn handler_bodies<'a>(facts: &Facts<'a>, body: &Body<'a>, t: &Made) -> Result<Vec<Vec<&'a Made>>, Stop> {
    let mut by: BTreeMap<i64, Vec<&Made>> = BTreeMap::new();
    for s in body.direct(facts, t, "handler_body")? {
        by.entry(facts.i(s, "branch")?.unwrap_or(0)).or_default().push(s);
    }
    Ok(by.into_values().collect())
}

/// G's definitions: each def or async def whose qualified name is a declared guard's definition text.
pub(super) fn guards<'a>(facts: &Facts<'a>) -> Result<Vec<&'a Made>, Stop> {
    let mut texts = BTreeSet::new();
    for g in facts.of("stdhttp.declared_guard") {
        if let Some(t) = facts.s(g, "definition")? {
            texts.insert(t.to_string());
        }
    }
    let mut out = Vec::new();
    for d in facts.of("syn.definition") {
        if facts.s(d, "definition_kind")? != Some("function") {
            continue;
        }
        let (Some(path), Some(name), Some(scope)) = (facts.s(d, "path")?, facts.s(d, "name")?, facts.s(d, "bound_in")?) else { continue };
        let Some(module) = super::module_of(facts, path)? else { continue };
        let Some(s) = facts.by_id("syn.scope", scope)? else { continue };
        let q = match facts.s(s, "scope_kind")? {
            Some("module") => format!("{module}.{name}"),
            Some("class") => {
                let Some(owner) = facts.s(s, "owner")? else { continue };
                let Some(c) = facts.by_id("syn.definition", owner)? else { continue };
                if !super::module_level(facts, c)? {
                    continue;
                }
                format!("{module}.{}.{name}", facts.s(c, "name")?.unwrap_or(""))
            }
            _ => continue,
        };
        if texts.contains(&q) {
            out.push(*d);
        }
    }
    Ok(out)
}

/// The first parameter of a definition (index 0), its name.
fn first_param<'a>(facts: &Facts<'a>, def_id: &str) -> Result<Option<&'a Made>, Stop> {
    for p in facts.of("syn.parameter") {
        if facts.s(p, "definition")? == Some(def_id) && facts.i(p, "index")? == Some(0) {
            return Ok(Some(*p));
        }
    }
    Ok(None)
}

/// D's one guard call to G, with whether its callee is `self.<m>` (the join's): none where there are zero or more.
fn guard_call<'a>(facts: &Facts<'a>, d: &Made, g_id: &str) -> Result<Option<(&'a Made, bool)>, Stop> {
    let d_id = facts.id(d)?;
    let mut calls: BTreeMap<String, (&Made, bool)> = BTreeMap::new();
    for c in facts.of("syn.call") {
        let Some(f) = header_read::function_of(facts, facts.s(c, "scope")?)? else { continue };
        if facts.id(f)? != d_id {
            continue;
        }
        let cid = facts.id(c)?;
        for j in facts.of("stdhttp.method_call_join") {
            if facts.s(j, "call")? == Some(cid.as_str()) && facts.s(j, "target")? == Some(g_id) {
                calls.insert(cid.clone(), (*c, true));
            }
        }
        for e in facts.of("syn.definition_edge") {
            if facts.s(e, "edge_kind")? == Some("call_by_name")
                && facts.s(e, "via_call")? == Some(cid.as_str())
                && facts.s(e, "to")? == Some(g_id)
            {
                calls.entry(cid.clone()).or_insert((*c, false));
            }
        }
    }
    let v: Vec<(&Made, bool)> = calls.into_values().collect();
    Ok(match v.as_slice() {
        [one] => Some(*one),
        _ => None,
    })
}

/// Whether the guard call is not read: a call of D whose callee could be G's (`<p>.<m>` of two parts whose receiver is
/// exactly D's first parameter, whatever the name `<m>`; or G's name alone) whose method-call join fact (any
/// qualifier) or call-by-name edge is not known, or that has neither while a gap of an extent wider than one fact
/// withholds the join's kind or the edge's for the input, D's file or a scope of it. The join is read by the call and
/// its status asked; a join not known of any other call of D withholds nothing of the guard's shape. Where D's first
/// parameter is not read (no known parameter of index 0), every call of two parts is read as one that could be G's.
/// The gap at that call; none where every such call was read.
fn call_unread(facts: &Facts, d: &Made, g: &Made) -> Result<Option<Withheld>, Stop> {
    let Some(g_name) = facts.s(g, "name")? else {
        return Ok(Some(Withheld { construct: CALL_NOT_READ.into(), at: Place::of(facts, g)?, met_by: None, reason: "unread" }));
    };
    let d_id = facts.id(d)?;
    let d_path = facts.s(d, "path")?.ok_or(Stop)?;
    let first = first_parameter(facts, &d_id)?;
    for c in facts.of("syn.call") {
        let Some(f) = header_read::function_of(facts, facts.s(c, "scope")?)? else { continue };
        if facts.id(f)? != d_id {
            continue;
        }
        let could = match facts.s(c, "callee_form")? {
            Some("attribute_chain") => {
                facts.i(c, "parts")? == Some(2)
                    && match first {
                        Some(p) => facts.s(c, "receiver")? == Some(p),
                        None => true,
                    }
            }
            Some("name") => facts.s(c, "last")? == Some(g_name) || facts.s(c, "dotted")? == Some(g_name),
            _ => false,
        };
        if !could {
            continue;
        }
        let cid = facts.id(c)?;
        let (cp, cn) = (facts.s(c, "path")?, facts.i(c, "node")?);
        let mut any = false;
        let mut unread = false;
        for j in facts.of(JOIN) {
            if facts.s(j, "call")? == Some(cid.as_str()) {
                any = true;
                unread |= !matches!(j.status, Status::Known);
            }
        }
        for e in facts.of(EDGE) {
            let at = facts.s(e, "path")? == cp && facts.i(e, "node")? == cn;
            if at || facts.s(e, "via_call")? == Some(cid.as_str()) {
                any = true;
                unread |= !matches!(e.status, Status::Known);
            }
        }
        if !any && (kind_withheld_past_fact(facts, d_path, JOIN)? || kind_withheld_past_fact(facts, d_path, EDGE)?) {
            unread = true;
        }
        if unread {
            return Ok(Some(Withheld { construct: CALL_NOT_READ.into(), at: Place::of(facts, c)?, met_by: None, reason: "unread" }));
        }
    }
    Ok(None)
}

/// Whether the guard call count's own reading of D (`dispatch_counts::guard_count`) is null: a call of D's own nodes
/// that it does not read, whatever its shape. Where D is not among the dispatchers that reading is made for, no
/// reading of D stands and this is false.
fn count_not_known(facts: &Facts, given: &Handed, d: &Made) -> Result<bool, Stop> {
    let d_id = facts.id(d)?;
    for x in super::dispatch_branch::dispatchers(facts, given)? {
        if x.d_id == d_id {
            return Ok(super::dispatch_counts::guard_count(facts, given, &x)?.is_none());
        }
    }
    Ok(false)
}

/// The name of D's first parameter (index 0), where one known parameter fact of that index stands for D; none where
/// none stands, or one of D's parameters is not known.
fn first_parameter<'a>(facts: &Facts<'a>, d_id: &str) -> Result<Option<&'a str>, Stop> {
    let mut name = None;
    for p in facts.of("syn.parameter") {
        if !matches!(p.status, Status::Known) {
            if facts.s(p, "definition")?.is_none_or(|x| x == d_id) {
                return Ok(None);
            }
            continue;
        }
        if facts.s(p, "definition")? == Some(d_id) && facts.i(p, "index")? == Some(0) {
            name = facts.s(p, "name")?;
        }
    }
    Ok(name)
}

/// Whether a header read at an argument of the guard call (at the argument's node or under it, by place) is not
/// known, or known with its name not read: the gap that carrier_read then stands under.
fn call_site_unread(facts: &Facts, c: &Made) -> Result<Option<Withheld>, Stop> {
    let cid = facts.id(c)?;
    let path = facts.s(c, "path")?.ok_or(Stop)?;
    let ix = Index::new(facts, path)?;
    for a in facts.of("syn.call_argument") {
        if facts.s(a, "call")? != Some(cid.as_str()) {
            continue;
        }
        let Some(an) = facts.i(a, "node")? else { continue };
        let asp = span_of(facts, a)?;
        for r in facts.of(header_read::KIND) {
            if facts.s(r, "path")? != Some(path) {
                continue;
            }
            let Some(rn) = facts.i(r, "node")? else { continue };
            let under = rn == an
                || (rn > an && match (asp, ix.span(facts, rn)?) {
                    (Some(x), Some(y)) => x.holds(&y),
                    _ => false,
                });
            if !under {
                continue;
            }
            let rid = facts.id(r)?;
            if !matches!(r.status, Status::Known) {
                return Ok(Some(read_not_known_gap(facts, r)?));
            }
            if facts.s(r, "name_casefold")?.is_none() && facts.s(r, "receiver")? != Some("other_headers") {
                if let Some(gp) = gap_on(facts, NAME_UNREAD, &rid)? {
                    return Ok(Some(withheld_from(facts, gp, NAME_UNREAD, "unread")?));
                }
            }
        }
    }
    Ok(None)
}

/// The parameter of G an argument of the guard call binds: positional at its position (plus one for `self.<m>`),
/// keyword by its name.
fn bound_param<'a>(facts: &Facts<'a>, g_id: &str, arg: &Made, joined: bool) -> Result<Option<&'a Made>, Stop> {
    let kw = facts.s(arg, "keyword")?;
    let pos = facts.i(arg, "position")?;
    for p in facts.of("syn.parameter") {
        if facts.s(p, "definition")? != Some(g_id) {
            continue;
        }
        match (kw, pos) {
            (Some(k), _) => {
                if facts.s(p, "name")? == Some(k) {
                    return Ok(Some(*p));
                }
            }
            (None, Some(i)) => {
                if facts.i(p, "index")? == Some(i + i64::from(joined))
                    && matches!(facts.s(p, "parameter_kind")?, Some("positional_only") | Some("positional_or_keyword"))
                {
                    return Ok(Some(*p));
                }
            }
            _ => {}
        }
    }
    Ok(None)
}

/// The gap of a construct already made that withholds a fact (and the field, where given).
fn gap_on<'a>(facts: &Facts<'a>, construct: &str, fact: &str) -> Result<Option<&'a Made>, Stop> {
    for g in super::gaps_of(facts, construct)? {
        if facts.s(g, "withholds_fact")? == Some(fact) {
            return Ok(Some(g));
        }
    }
    Ok(None)
}

/// The carrier's gap for a header read that is not known: the gap of one of the folder's constructs that withholds it
/// (the override's, the stored block's, the file's, the form's, in that order); else the first gap of any construct
/// that withholds it, under its own construct; else the file's construct at the read's place. A read not known is
/// never passed over.
fn read_not_known_gap(facts: &Facts, r: &Made) -> Result<Withheld, Stop> {
    let rid = facts.id(r)?;
    for (k, why) in [(OVERRIDDEN, "unsupported"), (STORED, "unsupported"), (super::LISTING_NOT_READ, "unread"), (READ_FORM, "unread")] {
        if let Some(gp) = gap_on(facts, k, &rid)? {
            return withheld_from(facts, gp, k, why);
        }
    }
    for g in facts.of(super::gap_kind(facts.kinds)?) {
        if facts.s(g, "withholds_fact")? == Some(rid.as_str()) {
            let mut w = withheld_from(facts, g, "", "unread")?;
            w.construct = std::borrow::Cow::Owned(facts.s(g, "construct")?.ok_or(Stop)?.to_string());
            return Ok(w);
        }
    }
    Ok(Withheld { construct: super::LISTING_NOT_READ.into(), at: Place::of(facts, r)?, met_by: None, reason: "unread" })
}

fn withheld_from(facts: &Facts, g: &Made, construct: &'static str, reason: &'static str) -> Result<Withheld, Stop> {
    // the gap's ground is carried with its own kind, as the gap names it
    let met_by = match (facts.s(g, "met_by_kind")?, facts.s(g, "met_by")?) {
        (Some(k), Some(id)) => Some((k.to_string(), id.to_string())),
        _ => None,
    };
    Ok(Withheld { construct: construct.into(), at: Place::of(facts, g)?, met_by, reason })
}

/// What this group says of every G, in the order made.
pub(super) fn shapes<'a>(facts: &Facts<'a>, given: &Handed, p: &PyInput) -> Result<Vec<Shape<'a>>, Stop> {
    let mut carriers = BTreeSet::new();
    // the declared carriers' list not whole (a gap withholding the kind at a wider extent than one fact, or a carrier
    // fact not known): which header carries the credential is not read, so carrier_read is null under one gap of the
    // folder's listing construct, never not_found
    let mut carriers_unread = false;
    for g in facts.of(super::gap_kind(facts.kinds)?) {
        if facts.s(g, "withholds_kind")? == Some("stdhttp.declared_carrier") && facts.s(g, "extent")? != Some("fact") {
            carriers_unread = true;
        }
    }
    for c in facts.of("stdhttp.declared_carrier") {
        if !matches!(c.status, Status::Known) {
            carriers_unread = true;
        }
    }
    for c in facts.of("stdhttp.declared_carrier") {
        if facts.s(c, "carrier")? == Some("header") {
            if let Some(n) = facts.s(c, "carrier_name_casefold")? {
                carriers.insert(n.to_string());
            }
        }
    }
    // D, the one dispatcher; `d_unread` where D was not read: an app fact not known (its word not read), an app of
    // the word app known with no dispatcher definition, two or more dispatcher definitions, or the one not found.
    // No app of the word app declared, every app fact known and the kind not withheld, is read: there is no D.
    let mut ds = BTreeSet::new();
    let mut d_unread = false;
    for a in facts.of("stdhttp.declared_app") {
        if !matches!(a.status, Status::Known) {
            d_unread = true;
            continue;
        }
        if facts.s(a, "kind_word")? == Some("app") {
            match facts.s(a, "dispatcher_definition")? {
                Some(d) => {
                    ds.insert(d.to_string());
                }
                None => d_unread = true,
            }
        }
    }
    let d: Option<&Made> = match ds.iter().collect::<Vec<_>>().as_slice() {
        [one] => facts.by_id("syn.definition", one)?,
        _ => None,
    };
    if ds.len() > 1 || (ds.len() == 1 && d.is_none()) {
        d_unread = true;
    }
    let classes = header_read::app_classes(facts, p)?;
    let after = header_read::overrides(facts, &classes, &header_read::release_names(p, "T-AFTER")?)?;
    let after_gap = match after.first() {
        Some(f9) => Some(Withheld { construct: OVERRIDDEN.into(), at: Place::of(facts, f9)?, met_by: Some((F9.to_string(), facts.id(f9)?)), reason: "unsupported" }),
        None => None,
    };
    let mut out = Vec::new();
    for g in guards(facts)? {
        let g_id = facts.id(g)?;
        let path = facts.s(g, "path")?.ok_or(Stop)?.to_string();
        let ix = Index::new(facts, &path)?;
        let body = Body::new(facts, g)?;
        let g_scope = facts.s(g, "opens")?;
        let call = match d {
            Some(d) => guard_call(facts, d, &g_id)?,
            None => None,
        };
        // the guard call not read (or D not read): the fact is written not known whole, and nothing else of it
        let call_gap = match d {
            // D not read, or the declared app kind withheld (no app fact need stand for it): no D is read
            _ if d_unread || kind_withheld_past_fact(facts, &path, "stdhttp.declared_app")? => {
                Some(Withheld { construct: CALL_NOT_READ.into(), at: Place::none(), met_by: None, reason: "unread" })
            }
            Some(d) => call_unread(facts, d, g)?,
            None => None,
        };
        // no call of G found in D, and the guard call count's own reading of D null (a call of D's own nodes it does
        // not read, whatever its shape, may be G's): the guard call is not read, at D
        let call_gap = match (call_gap, d, call) {
            (None, Some(d), None) if count_not_known(facts, given, d)? => {
                Some(Withheld { construct: CALL_NOT_READ.into(), at: Place::of(facts, d)?, met_by: None, reason: "unread" })
            }
            (gap, _, _) => gap,
        };
        // form_b's facts at the guard call's place not known: whether the call is an `if`'s test is not read
        let call_gap = match (call_gap, d, call) {
            (None, Some(_), Some((c, _))) if form_b_unread(facts, c)? => {
                Some(Withheld { construct: CALL_NOT_READ.into(), at: Place::of(facts, c)?, met_by: None, reason: "unread" })
            }
            (gap, _, _) => gap,
        };
        if call_gap.is_some() {
            let mut values: Vec<(&'static str, Value)> = vec![("definition", str_v(&g_id)), ("carrier_read", Value::Null)];
            for k in ["read_default", "read_receiver", "before_read", "value_used_before_test", "first_test", "test_place_form",
                "test_body_form", "raise_leaves", "between", "first_test_on_empty", "entry_shape_form"] {
                values.push((k, Value::Null));
            }
            values.push(("form_b", Value::Bool(false)));
            out.push(Shape { def: g, values, carrier_gap: None, form_gaps: Vec::new(), after_gap: None, entry_gap: None, n: Value::Null, call_gap, yield_gap: None });
            continue;
        }
        // the header reads in G's own nodes, in pre-order
        let mut own: Vec<&Made> = Vec::new();
        for r in facts.of(header_read::KIND) {
            if facts.s(r, "path")? != Some(path.as_str()) {
                continue;
            }
            let mine = match facts.s(r, "function")? {
                Some(f) => f == g_id,
                // a read not known, whatever gap withholds it: G's own by the block's place in G's own scope
                None => !matches!(r.status, Status::Known) && own_node(facts, &ix, g, &body, facts.i(r, "node")?.unwrap_or(-1))?,
            };
            if mine {
                own.push(*r);
            }
        }
        own.sort_by_key(|r| facts.i(r, "node").ok().flatten().unwrap_or(0));
        // R: (1) in G; else (2) at the call site
        let mut carrier_gap: Option<Withheld> = None;
        if carriers_unread {
            carrier_gap = Some(Withheld { construct: super::LISTING_NOT_READ.into(), at: Place::none(), met_by: None, reason: "unread" });
        }
        let mut r_fact: Option<&Made> = None;
        for r in &own {
            let rid = facts.id(r)?;
            // a read not known before the chosen one: the carrier is not read, under the gap that withholds the read;
            // a read not known is never passed over
            if !matches!(r.status, Status::Known) {
                carrier_gap = Some(read_not_known_gap(facts, r)?);
                break;
            }
            if matches!(facts.s(r, "receiver")?, Some("self_headers") | Some("param_headers")) {
                match facts.s(r, "name_casefold")? {
                    Some(n) if carriers.contains(n) => {
                        r_fact = Some(r);
                        break;
                    }
                    Some(_) => {}
                    // a read whose name is not read, before the chosen one: the carrier is not read
                    None => {
                        if let Some(gp) = gap_on(facts, NAME_UNREAD, &rid)? {
                            carrier_gap = Some(withheld_from(facts, gp, NAME_UNREAD, "unread")?);
                            break;
                        }
                    }
                }
            }
        }
        let mut at_call_site: Option<(&Made, Option<String>)> = None;
        if r_fact.is_none() && carrier_gap.is_none() {
            if let (Some(d), Some((c, joined))) = (d, call) {
                let cid = facts.id(c)?;
                let d_id = facts.id(d)?;
                carrier_gap = call_site_unread(facts, c)?;
                'args: for a in facts.of("syn.call_argument") {
                    if carrier_gap.is_some() {
                        break;
                    }
                    if facts.s(a, "call")? != Some(cid.as_str()) {
                        continue;
                    }
                    let an = facts.i(a, "node")?;
                    for r in facts.of(header_read::KIND) {
                        if facts.s(r, "function")? == Some(d_id.as_str())
                            && facts.s(r, "path")? == facts.s(a, "path")?
                            && facts.i(r, "node")? == an
                            && facts.s(r, "receiver")? == Some("self_headers")
                            && facts.s(r, "name_casefold")?.is_some_and(|n| carriers.contains(n))
                        {
                            let v = bound_param(facts, &g_id, a, joined)?.map(|p| facts.s(p, "name")).transpose()?.flatten();
                            at_call_site = Some((*r, v.map(str::to_string)));
                            break 'args;
                        }
                    }
                }
            }
        }
        if r_fact.is_none() && at_call_site.is_none() && carrier_gap.is_none() {
            // (a) a name not read, (b) a read of another form, (c) a call past the cap
            for r in &own {
                if matches!(r.status, Status::Known)
                    && matches!(facts.s(r, "receiver")?, Some("self_headers") | Some("param_headers"))
                    && facts.s(r, "name_casefold")?.is_none()
                {
                    if let Some(gp) = gap_on(facts, NAME_UNREAD, &facts.id(r)?)? {
                        carrier_gap = Some(withheld_from(facts, gp, NAME_UNREAD, "unread")?);
                        break;
                    }
                }
            }
            if carrier_gap.is_none() {
                for r in &own {
                    if let Some(gp) = gap_on(facts, READ_FORM, &facts.id(r)?)? {
                        carrier_gap = Some(withheld_from(facts, gp, READ_FORM, "unread")?);
                        break;
                    }
                }
            }
            if carrier_gap.is_none() {
                carrier_gap = past_cap(facts, g, &g_id, &own)?;
            }
        }
        let mut values: Vec<(&'static str, Value)> = vec![("definition", str_v(&g_id))];
        let form_b = match (d, call) {
            (Some(d), Some((c, _))) => form_b(facts, d, c)?,
            _ => false,
        };
        let nulls = ["read_default", "read_receiver", "before_read", "value_used_before_test", "first_test", "test_place_form",
            "test_body_form", "raise_leaves", "between", "first_test_on_empty", "entry_shape_form"];
        let mut n = Value::Null;
        if carrier_gap.is_some() || (r_fact.is_none() && at_call_site.is_none()) {
            let word = if carrier_gap.is_some() { Value::Null } else { str_v("not_found") };
            values.push(("carrier_read", word));
            for k in nulls {
                values.push((k, Value::Null));
            }
            values.push(("form_b", Value::Bool(form_b)));
            out.push(Shape { def: g, values, carrier_gap, form_gaps: Vec::new(), after_gap: None, entry_gap: None, n, call_gap: None, yield_gap: None });
            continue;
        }
        values.push(("carrier_read", str_v("found")));
        // R, its statement, v and its receiver word
        let (r, r_stmt, v, in_g) = match (r_fact, &at_call_site) {
            (Some(r), _) => {
                let sp = span_of(facts, r)?.ok_or(Stop)?;
                let st = body.of_node(facts, facts.i(r, "node")?.ok_or(Stop)?, sp)?;
                (r, st, facts.s(r, "bound_to")?.map(str::to_string), true)
            }
            (None, Some((r, v))) => (*r, None, v.clone(), false),
            _ => return Err(Stop),
        };
        values.push(("read_default", facts.v(r, "default_given")?.clone()));
        let receiver = match facts.s(r, "receiver")? {
            Some("self_headers") => "self",
            _ => {
                let mut w = "other";
                if let (Some(d), Some((c, joined)), Some(pi)) = (d, call, facts.i(r, "param_index")?) {
                    if joined_to_self(facts, d, c, joined, &g_id, pi)? {
                        w = "handler_param_joined";
                    }
                }
                w
            }
        };
        values.push(("read_receiver", str_v(receiver)));
        let r_node = r_stmt.map(|s| Body::node(facts, s));
        let after_r = |s: &Made| -> Result<bool, Stop> {
            Ok(match r_stmt {
                Some(rs) => Body::node(facts, s) > Body::node(facts, rs) && !body.holds(facts, rs, s)?,
                None => true,
            })
        };
        // before_read
        let mut exit = false;
        // a statement of G before R's: a yield there that no fact places (a bare yield has no node under it, so no
        // enclosure fact) is not told where G is a generator by its definition fact (or that is not told)
        let mut before = false;
        let generator = facts.b(g, "is_generator")? != Some(false);
        if let Some(rs) = r_stmt {
            for s in &body.stmts {
                if Body::node(facts, s) >= Body::node(facts, rs) {
                    break;
                }
                before = true;
                if body.holds(facts, s, rs)? {
                    continue;
                }
                let c = class(facts, s)?;
                if c == "Return" || holds_yield(facts, s)? {
                    exit = true;
                }
                if c == "Try" || c == "TryStar" {
                    for h in handler_bodies(facts, &body, s)? {
                        if h.last().is_some_and(|l| class(facts, l).ok().as_deref() != Some("Raise")) {
                            exit = true;
                        }
                    }
                }
            }
        }
        // where no told exit stands before R and a yield no fact places may, before_read is not told
        let yield_gap = if !exit && before && generator {
            values.push(("before_read", Value::Null));
            Some(Withheld { construct: YIELD_NOT_PLACED.into(), at: Place::of(facts, g)?, met_by: None, reason: "unread" })
        } else {
            values.push(("before_read", str_v(if exit { "exit" } else { "falls_through_only" })));
            None
        };
        // T
        let mut t: Option<&Made> = None;
        match &v {
            Some(v) => {
                for s in &body.stmts {
                    if in_g && !(r_node.is_some_and(|rn| Body::node(facts, s) > rn)) {
                        continue;
                    }
                    if tests_name(facts, &ix, &body, s, |n, sp| loads(facts, &ix, n, sp, v))? {
                        t = Some(s);
                        break;
                    }
                }
            }
            None => {
                if let Some(rs) = r_stmt {
                    let rn = facts.i(r, "node")?.ok_or(Stop)?;
                    let rsp = span_of(facts, r)?.ok_or(Stop)?;
                    if tests_name(facts, &ix, &body, rs, |n, sp| Ok(n <= rn && sp.holds(&rsp)))? {
                        t = Some(rs);
                    }
                }
            }
        }
        // value_used_before_test
        let mut used = false;
        if let Some(v) = &v {
            for rf in facts.of("syn.reference") {
                if facts.s(rf, "path")? != Some(path.as_str()) || facts.s(rf, "form")? != Some("name") || facts.s(rf, "context")? != Some("load") || facts.s(rf, "dotted")? != Some(v.as_str()) {
                    continue;
                }
                let Some(f) = header_read::function_of(facts, facts.s(rf, "scope")?)? else { continue };
                if facts.id(f)? != g_id {
                    continue;
                }
                let n_ = facts.i(rf, "node")?.unwrap_or(-1);
                let sp = span_of(facts, rf)?.ok_or(Stop)?;
                let past_r = match r_stmt {
                    Some(rs) => n_ > Body::node(facts, rs) && !span_of(facts, rs)?.is_some_and(|x| x.holds(&sp)),
                    None => true,
                };
                let before_t = t.is_none_or(|t| n_ < Body::node(facts, t));
                if past_r && before_t {
                    used = true;
                }
            }
        }
        values.push(("value_used_before_test", Value::Bool(used)));
        let _ = g_scope;
        let Some(t) = t else {
            values.push(("first_test", str_v("none")));
            for k in ["test_place_form", "test_body_form", "raise_leaves", "between", "first_test_on_empty", "entry_shape_form"] {
                values.push((k, Value::Null));
            }
            values.push(("form_b", Value::Bool(form_b)));
            out.push(Shape { def: g, values, carrier_gap: None, form_gaps: Vec::new(), after_gap: after_gap.clone(), entry_gap: None, n, call_gap: None, yield_gap: None });
            continue;
        };
        let is_if = class(facts, t)? == "If";
        let tn = Body::node(facts, t);
        let (first, on_empty) = match (&v, is_if) {
            (Some(v), true) => match q_absent(facts, &ix, &path, tn + 1, v, false)? {
                Some(b) => {
                    // the test on an empty header is said only of a read whose value is None or one text (a read
                    // by `get`, or a subscript): a read by `get_all` gives a list, whose truth is not a text's
                    let one_text = matches!(facts.s(r, "method")?, Some("get") | Some("subscript"));
                    let e = if one_text { q_absent(facts, &ix, &path, tn + 1, v, true)? } else { None };
                    (if b { "absent_true" } else { "absent_false" }, e.map_or(Value::Null, Value::Bool))
                }
                None => ("other_test", Value::Null),
            },
            _ => ("other_test", Value::Null),
        };
        values.push(("first_test", str_v(first)));
        values.push(("first_test_on_empty", on_empty));
        // test_place_form (list B) and test_body_form (list A): written forms of G and of T's body; no fact of paths
        let mut form_gaps: Vec<(&'static str, Withheld)> = Vec::new();
        // entry_shape_form is read only where both list operands are non-null
        let mut forms_read = (false, false);
        let outside = || -> Result<Withheld, Stop> {
            Ok(Withheld { construct: FORM_OUTSIDE.into(), at: Place::of(facts, t)?, met_by: None, reason: "unsupported" })
        };
        if is_if {
            if place_form(facts, &body, t)? {
                values.push(("test_place_form", str_v("own_level_after_assignments")));
                forms_read.0 = true;
            } else {
                values.push(("test_place_form", Value::Null));
                form_gaps.push(("test_place_form", outside()?));
            }
            match body_form(facts, &body, t)? {
                Some(w) => {
                    values.push(("test_body_form", str_v(w)));
                    forms_read.1 = true;
                }
                None => {
                    values.push(("test_body_form", Value::Null));
                    form_gaps.push(("test_body_form", outside()?));
                }
            }
            let all = body.under(facts, t, "body")?;
            let raises: Vec<&Made> = all.iter().copied().filter(|s| class(facts, s).ok().as_deref() == Some("Raise")).collect();
            // a way out of T's body that is no raise (at any depth) makes no raise's word true of the body by itself
            let other_way_out = all.iter().any(|s| matches!(class(facts, s).as_deref(), Ok("Return") | Ok("Break") | Ok("Continue")));
            if raises.is_empty() {
                values.push(("raise_leaves", Value::Null));
            } else {
                let word = raise_leaves(facts, &body, t, &raises)?;
                if word == "leaves" && other_way_out {
                    values.push(("raise_leaves", Value::Null));
                    form_gaps.push(("raise_leaves", outside()?));
                } else {
                    values.push(("raise_leaves", str_v(word)));
                }
            }
        } else {
            values.push(("test_place_form", Value::Null));
            values.push(("test_body_form", Value::Null));
            values.push(("raise_leaves", Value::Null));
        }
        // between
        let mut word = 3;
        for s in &body.stmts {
            if Body::node(facts, s) >= tn {
                break;
            }
            if !after_r(s)? || body.holds(facts, s, t)? {
                continue;
            }
            let c = class(facts, s)?;
            let w = if c == "Return" {
                0
            } else if (c == "Try" || c == "TryStar") && !handler_bodies(facts, &body, s)?.is_empty() {
                1
            } else if match &v {
                Some(v) => rebinds(facts, s, v, g)?,
                None => false,
            } {
                2
            } else {
                3
            };
            word = word.min(w);
        }
        values.push(("between", str_v(["returns", "swallows", "rebinds", "nothing"][word])));
        values.push(("form_b", Value::Bool(form_b)));
        // entry_shape_form: the conditions c1 to c21 as tests from facts, where both list operands are non-null
        let mut entry_gap = None;
        let entry_value = match forms_read {
            (true, true) => match entry(facts, &ix, g, &body)? {
                Entry::Met => str_v("shape_the_entries_speak_of"),
                Entry::Failed(_first) => str_v("inside_the_lists_another_shape"),
                Entry::NotTold(_untold) => {
                    entry_gap = Some(Withheld { construct: NOT_TOLD.into(), at: Place::of(facts, t)?, met_by: None, reason: "unread" });
                    Value::Null
                }
            },
            _ => Value::Null,
        };
        values.push(("entry_shape_form", entry_value));
        n = super::int(body.stmts.iter().filter(|s| Body::node(facts, s) < tn).count() as i64);
        out.push(Shape { def: g, values, carrier_gap: None, form_gaps, after_gap: after_gap.clone(), entry_gap, n, call_gap: None, yield_gap });
    }
    Ok(out)
}

/// What the conditions c1 to c21 of entry_shape_form give: every condition told and met (the first word); a told
/// condition failed (the second word: the shape was read; the first failed condition, which no fact names); or every
/// told condition met and one or more conditions the trunk's facts do not tell between the fact and the first word
/// (the operand withheld under `stdhttp.guard_entry_condition_not_told`).
enum Entry {
    Met,
    Failed(&'static str),
    NotTold(Vec<&'static str>),
}

/// THE ONE NAMED PLACE OF c20's LAST CHECK, that nothing is written before the raise on its line (so its line is not
/// the if's header's). Told by the raise statement's own fact, `first_on_line` of `syn.statement`. Some(true): told
/// first on its logical line; Some(false): told not (the condition fails); None where the operand is null, as it is
/// on every statement until the snapshot says where each logical line begins: not told, and the operand is withheld
/// there under `stdhttp.guard_entry_condition_not_told`. A continued `if` header whose colon and raise stand on the next line gives the
/// same facts as an ordinary def whose raise is indented to that column, so nothing else here tells it.
fn raise_first_on_its_line(facts: &Facts, raise: &Made) -> Result<Option<bool>, Stop> {
    facts.b(raise, "first_on_line")
}

/// THE ONE NAMED PLACE OF c8's PART ON THE RETURN ANNOTATION, that G has no annotation of its return. Told by the
/// def's own fact, `returns_annotated` of `syn.definition` (true where the def carries a return annotation of any
/// form, false where it carries none). Some(true): told absent; Some(false): told present (the condition fails);
/// None where the operand is null: not told.
fn return_annotation_absent(facts: &Facts, def: &Made) -> Result<Option<bool>, Stop> {
    Ok(facts.b(def, "returns_annotated")?.map(|a| !a))
}

/// The one str-constant argument of a call, positional at 0 and no keyword: Some(true) where the call has it and no
/// other, Some(false) where its facts tell it has not, None where an operand it reads is null (a null keyword is told:
/// the argument is positional).
fn one_str_argument(facts: &Facts, call: &Made) -> Result<Option<bool>, Stop> {
    let mut parts = vec![
        facts.i(call, "positional")?.map(|n| n == 1),
        facts.i(call, "keywords")?.map(|n| n == 0),
        facts.b(call, "has_star")?.map(|b| !b),
        facts.b(call, "has_double_star")?.map(|b| !b),
    ];
    let cid = facts.id(call)?;
    let mut n = 0;
    for a in facts.of("syn.call_argument") {
        if facts.s(a, "call")? != Some(cid.as_str()) {
            continue;
        }
        n += 1;
        parts.push(facts.i(a, "position")?.map(|p| p == 0));
        parts.push(Some(facts.s(a, "keyword")?.is_none()));
        if facts.s(a, "form")? == Some("literal") {
            parts.push(match facts.s(a, "literal")? {
                Some(lid) => match facts.by_id("syn.literal", lid)? {
                    Some(l) => facts.s(l, "literal_type")?.map(|t| t == "str"),
                    None => Some(false),
                },
                None => None,
            });
        } else {
            parts.push(Some(false));
        }
    }
    parts.push(Some(n == 1));
    Ok(judge(&parts))
}

/// The parts of one condition read together: Some(false) where a told part fails, else None where a part is not
/// told, else Some(true).
fn judge(parts: &[Option<bool>]) -> Option<bool> {
    if parts.contains(&Some(false)) {
        Some(false)
    } else if parts.contains(&None) {
        None
    } else {
        Some(true)
    }
}

/// entry_shape_form's conditions as tests from facts, IN THE PAPER's ORDER (c1 c2 c3 c4 c5 c7 c8 c9 c6 c10 c11 c21
/// c12 c13 c20 c14 c19 c15 c16 c17 c18), over G's syn.definition, syn.parameter and syn.statement facts, the
/// header-read fact at the assignment's call, its class statement and the module's top-level bindings; no fact of
/// paths. ONE RULE FOR EVERY CONDITION: before it decides, a condition asks whether any kind of fact it reads (G's
/// own definition, the statements of G's body and the facts by node among them) is withheld for the input, the file
/// or a scope of the file (`withheld_kinds`, which also counts a gap of any extent that names the file and any fact
/// of those kinds in the file not known); where one is, the condition is not told and decides nothing: no count, no
/// absence and no operand of facts not read decides it. A null operand where a value would stand is noted as not
/// told and is never read as the condition failing (a statement's null `owner_statement` and an argument's null
/// `keyword` are told values). A condition whose statement or name an earlier condition not told would have given
/// is not told too. A told condition that fails gives the second word at once; a condition not told is noted and the
/// walk goes on, so that a later told failure still reads.
fn entry(facts: &Facts, ix: &Index, g: &Made, body: &Body) -> Result<Entry, Stop> {
    const DEF: &str = "syn.definition";
    const ST: &str = "syn.statement";
    const PARAM: &str = "syn.parameter";
    const REF: &str = "syn.reference";
    const CALL: &str = "syn.call";
    const ARG: &str = "syn.call_argument";
    const LIT: &str = "syn.literal";
    const CMP: &str = "pysyn.comparison";
    const NODE: &str = "syn.node";
    const EXIT: &str = "syn.exit";
    const BIND: &str = "syn.binding";
    let mut untold: Vec<&'static str> = Vec::new();
    let path = facts.s(g, "path")?.ok_or(Stop)?;
    let g_id = facts.id(g)?;
    let gn = facts.i(g, "node")?.ok_or(Stop)?;
    let g_line = facts.i(g, "line")?.ok_or(Stop)?;
    let asks = |kinds: &[&str]| withheld_kinds(facts, path, kinds);
    // (c1) a def, not an async def
    let c1 = judge(&[facts.s(g, "definition_kind")?.map(|k| k == "function"), facts.b(g, "is_async")?.map(|a| !a)]);
    let c1_told = if asks(&[DEF])? { None } else { c1 };
    match c1_told {
        Some(true) => true,
        Some(false) => return Ok(Entry::Failed("c1")),
        None => {
            untold.push("c1");
            false
        }
    };
    // (c2) directly in the body of a class statement at the module's top level
    let mut class_found = None;
    let c2 = match facts.at(ST, path, gn)? {
        None => Some(false),
        Some(gs) => match facts.by_id("syn.scope", facts.s(g, "bound_in")?.ok_or(Stop)?)? {
            None => Some(false),
            Some(scope) => match (facts.s(scope, "scope_kind")?, facts.s(scope, "owner")?) {
                (Some("class"), Some(o)) => match facts.by_id(DEF, o)? {
                    None => Some(false),
                    Some(class) => match facts.at(ST, path, facts.i(class, "node")?.ok_or(Stop)?)? {
                        None => Some(false),
                        Some(cs) => {
                            class_found = Some(class);
                            judge(&[
                                Some(facts.s(gs, "owner_statement")?.is_none()),
                                facts.s(gs, "body_field")?.map(|f| f == "body"),
                                match (facts.s(gs, "scope")?, facts.s(class, "opens")?) {
                                    (Some(a), Some(b)) => Some(a == b),
                                    _ => None,
                                },
                                Some(facts.s(cs, "owner_statement")?.is_none()),
                                facts.s(cs, "body_field")?.map(|f| f == "module"),
                            ])
                        }
                    },
                },
                (Some("class"), None) | (None, _) => None,
                (Some(_), _) => Some(false),
            },
        },
    };
    // THE THINGS A CONDITION HANDS ON (the class statement here; s1 and s2, v and its call, the test, the raise and R
    // below) are had where its facts show it met, so that each later condition reads (and stops on a null place) where
    // it read before; a later condition decides only where every condition it reads them from is told and met
    let class = if c2 == Some(true) { class_found } else { None };
    let c2_told = if asks(&[ST, "syn.scope", DEF])? { None } else { c2 };
    let c2_met = match c2_told {
        Some(true) => true,
        Some(false) => return Ok(Entry::Failed("c2")),
        None => {
            untold.push("c2");
            false
        }
    };
    // (c3) the class statement has no type parameters
    let c3 = class.map(|class| facts.i(class, "type_params")).transpose()?.flatten().map(|n| n == 0);
    let c3_told = if !c2_met || asks(&[DEF])? { None } else { c3 };
    match c3_told {
        Some(true) => true,
        Some(false) => return Ok(Entry::Failed("c3")),
        None => {
            untold.push("c3");
            false
        }
    };
    // (c4) no decorator; (c5) no type parameter
    let c4_told = if asks(&[DEF])? { None } else { facts.i(g, "decorators")?.map(|n| n == 0) };
    match c4_told {
        Some(true) => true,
        Some(false) => return Ok(Entry::Failed("c4")),
        None => {
            untold.push("c4");
            false
        }
    };
    let c5_told = if asks(&[DEF])? { None } else { facts.i(g, "type_params")?.map(|n| n == 0) };
    match c5_told {
        Some(true) => true,
        Some(false) => return Ok(Entry::Failed("c5")),
        None => {
            untold.push("c5");
            false
        }
    };
    let mut params: Vec<&Made> = Vec::new();
    for p in facts.of(PARAM) {
        if facts.s(p, "definition")? == Some(g_id.as_str()) {
            params.push(*p);
        }
    }
    // (c7) no parameter has a default
    let mut c7 = Vec::new();
    for p in &params {
        c7.push(facts.b(p, "has_default")?.map(|d| !d));
    }
    let c7_told = if asks(&[PARAM])? { None } else { judge(&c7) };
    match c7_told {
        Some(true) => true,
        Some(false) => return Ok(Entry::Failed("c7")),
        None => {
            untold.push("c7");
            false
        }
    };
    // (c8) no annotation of a parameter, and none of the return, by the def's own fact
    let mut c8 = Vec::new();
    for p in &params {
        c8.push(facts.b(p, "has_annotation")?.map(|a| !a));
    }
    c8.push(return_annotation_absent(facts, g)?);
    let c8_told = if asks(&[PARAM, DEF])? { None } else { judge(&c8) };
    match c8_told {
        Some(true) => true,
        Some(false) => return Ok(Entry::Failed("c8")),
        None => {
            untold.push("c8");
            false
        }
    };
    // G's own level, in order written (a null owner_statement is told: the statement stands at G's own level)
    let mut own: Vec<&Made> = Vec::new();
    for s in &body.stmts {
        if facts.s(s, "owner_statement")?.is_none() {
            own.push(*s);
        }
    }
    // (c9) no docstring: the first statement is no expression statement of a str constant
    let c9 = match own.first() {
        None => Some(true),
        Some(f) => match facts.s(f, "statement_class")? {
            None => None,
            Some("Expr") => match ix.of(facts, Body::node(facts, f) + 1, LIT) {
                None => Some(true),
                Some(l) => facts.s(l, "literal_type")?.map(|t| t != "str"),
            },
            Some(_) => Some(true),
        },
    };
    let c9_told = if asks(&[ST, LIT])? { None } else { c9 };
    match c9_told {
        Some(true) => true,
        Some(false) => return Ok(Entry::Failed("c9")),
        None => {
            untold.push("c9");
            false
        }
    };
    // (c6) the header `def g(self):`: one positional parameter named self and no other
    let c6 = match params.as_slice() {
        [p] => judge(&[
            facts.i(p, "index")?.map(|i| i == 0),
            facts.s(p, "name")?.map(|n| n == "self"),
            facts.s(p, "parameter_kind")?.map(|k| k == "positional_or_keyword"),
        ]),
        _ => Some(false),
    };
    let c6_told = if asks(&[PARAM])? { None } else { c6 };
    match c6_told {
        Some(true) => true,
        Some(false) => return Ok(Entry::Failed("c6")),
        None => {
            untold.push("c6");
            false
        }
    };
    // (c10) exactly two statements, an assignment and then an if
    let c10 = judge(&[
        Some(own.len() == 2),
        own.first().map(|s| facts.s(s, "statement_class")).transpose()?.map(|c| c.map(|c| c == "Assign")).unwrap_or(Some(false)),
        own.get(1).map(|s| facts.s(s, "statement_class")).transpose()?.map(|c| c.map(|c| c == "If")).unwrap_or(Some(false)),
    ]);
    let (s1, s2) = if c10 == Some(true) { (Some(own[0]), Some(own[1])) } else { (None, None) };
    let c10_told = if asks(&[ST])? { None } else { c10 };
    let c10_met = match c10_told {
        Some(true) => true,
        Some(false) => return Ok(Entry::Failed("c10")),
        None => {
            untold.push("c10");
            false
        }
    };
    // (c11) `v = self.a.m(K)`: one Name target (the node after the Assign, stored), the value the call two after it
    let mut c11_had = None;
    let c11 = match s1 {
        None => None,
        Some(s1) => {
            let n1 = Body::node(facts, s1);
            let target = match ix.of(facts, n1 + 1, REF) {
                None => Err(Some(false)),
                Some(t) => match judge(&[facts.s(t, "form")?.map(|f| f == "name"), facts.s(t, "context")?.map(|c| c == "store")]) {
                    Some(true) => facts.s(t, "dotted")?.ok_or(None),
                    other => Err(other),
                },
            };
            let call = ix.of(facts, n1 + 3, CALL);
            match (target, call) {
                (_, None) | (Err(Some(false)), _) => Some(false),
                (Err(_), Some(_)) => None,
                (Ok(v), Some(call)) => {
                    let (cs1, cc) = (span_of(facts, s1)?.ok_or(Stop)?, span_of(facts, call)?.ok_or(Stop)?);
                    let dotted = facts.s(call, "dotted")?;
                    let chain: Vec<&str> = dotted.map(|d| d.split('.').collect()).unwrap_or_default();
                    let told = judge(&[
                        Some(facts.s(call, "callee_form")? == Some("attribute_chain")),
                        facts.i(call, "parts")?.map(|p| p == 3),
                        dotted.map(|_| chain.len() == 3 && chain[0] == "self"),
                        Some((cc.2, cc.3) == (cs1.2, cs1.3)),
                        one_str_argument(facts, call)?,
                    ]);
                    if told == Some(true) {
                        c11_had = Some((s1, v, call, chain[1], chain[2], cs1));
                    }
                    told
                }
            }
        }
    };
    let c11_told = if !c10_met || asks(&[ST, REF, CALL, ARG, LIT])? { None } else { c11 };
    let c11_met = match c11_told {
        Some(true) => true,
        Some(false) => return Ok(Entry::Failed("c11")),
        None => {
            untold.push("c11");
            false
        }
    };
    // (c21) the assignment's call is the header read by `get`: the known header-read fact at the call's own node, its
    // receiver the handler's own headers, its method `get`. It asks first the kinds the header-read step reads to
    // write that fact's standing, receiver and method, and is not told where one is withheld; a fact there not known
    // is not told; no fact there fails it, unless a gap of the header-read kind of an extent wider than one fact
    // stands for the input, the file or a scope of the file, when it is not told; a read by `get_all`, or any other
    // known read, fails it. It can be not told.
    let c21 = match c11_had {
        None => None,
        Some((_, _, call, _, _, _)) => {
            let call_node = facts.i(call, "node")?.ok_or(Stop)?;
            match facts.at(header_read::KIND, path, call_node)? {
                Some(h) if matches!(h.status, Status::Known) => judge(&[
                    facts.s(h, "receiver")?.map(|r| r == "self_headers"),
                    facts.s(h, "method")?.map(|m| m == "get"),
                ]),
                Some(_) => None,
                None => {
                    if kind_withheld_past_fact(facts, path, header_read::KIND)? { None } else { Some(false) }
                }
            }
        }
    };
    let c21_told = if !c11_met || asks(&[CALL, "syn.scope", DEF, "syn.binding_site", BIND, PARAM])? { None } else { c21 };
    match c21_told {
        Some(true) => true,
        Some(false) => return Ok(Entry::Failed("c21")),
        None => {
            untold.push("c21");
            false
        }
    };
    // (c12) `if not v:` with no else part: the comparison fact of form `not` at the test, whose `left` names its
    // operand's node, that node a load of the Name v
    let mut test_had = None;
    let c12 = match (s2, c11_had) {
        (Some(s2), Some((_, v, _, _, _, _))) => {
            let n2 = Body::node(facts, s2);
            match ix.of(facts, n2 + 1, CMP) {
                None => Some(false),
                Some(test) => {
                    let operand_is_v = if facts.s(test, "test_form")? != Some("not") {
                        Some(false)
                    } else {
                        match facts.s(test, "left")? {
                            None => None,
                            Some(l) => match header_read::node_of_id(facts, path, l)? {
                                None => Some(false),
                                Some(o) => match ix.of(facts, o, REF) {
                                    None => Some(false),
                                    Some(r) => judge(&[
                                        facts.s(r, "form")?.map(|f| f == "name"),
                                        facts.s(r, "context")?.map(|c| c == "load"),
                                        facts.s(r, "dotted")?.map(|d| d == v),
                                    ]),
                                },
                            },
                        }
                    };
                    let told = judge(&[operand_is_v, Some(body.direct(facts, s2, "orelse")?.is_empty())]);
                    if told == Some(true) {
                        test_had = Some(test);
                    }
                    told
                }
            }
        }
        _ => None,
    };
    let c12_told = if !(c10_met && c11_met) || asks(&[ST, CMP, NODE, REF])? { None } else { c12 };
    let c12_met = match c12_told {
        Some(true) => true,
        Some(false) => return Ok(Entry::Failed("c12")),
        None => {
            untold.push("c12");
            false
        }
    };
    // (c13) the if's body the one statement `raise R(M)`: a raise with no from part, its operand a call of the Name R
    let mut c13_had = None;
    let c13 = match s2 {
        None => None,
        Some(s2) => match body.direct(facts, s2, "body")?.as_slice() {
            [x] => match facts.s(x, "statement_class")? {
                None => None,
                Some("Raise") => {
                    let rn = Body::node(facts, x);
                    match (facts.at(EXIT, path, rn)?, ix.of(facts, rn + 1, CALL)) {
                        (Some(exit), Some(rcall)) => {
                            let big_r = facts.s(rcall, "dotted")?;
                            let told = judge(&[
                                Some(facts.s(exit, "exit_kind")? == Some("raise")),
                                facts.s(exit, "value_form")?.map(|f| f == "call"),
                                Some(facts.s(rcall, "callee_form")? == Some("name")),
                                one_str_argument(facts, rcall)?,
                                big_r.map(|_| true),
                            ]);
                            if let (Some(true), Some(big_r)) = (told, big_r) {
                                c13_had = Some((*x, rn, big_r));
                            }
                            told
                        }
                        _ => Some(false),
                    }
                }
                Some(_) => Some(false),
            },
            _ => Some(false),
        },
    };
    let c13_told = if !c10_met || asks(&[ST, EXIT, CALL, ARG, LIT])? { None } else { c13 };
    let c13_met = match c13_told {
        Some(true) => true,
        Some(false) => return Ok(Entry::Failed("c13")),
        None => {
            untold.push("c13");
            false
        }
    };
    // (c20) THE FOUR LINES: the eight checks places tell (t1 to t8), and the one they do not
    let c20 = match (s2, c11_had, test_had, c13_had) {
        (Some(s2), Some((_, _, _, _, _, sp1)), Some(test), Some((r, rn, _))) => {
            let (sp2, spr) = (span_of(facts, s2)?.ok_or(Stop)?, span_of(facts, r)?.ok_or(Stop)?);
            let spt = span_of(facts, test)?.ok_or(Stop)?;
            let mut parts = vec![
                Some(sp1.0 == g_line + 1), // t1
                Some(sp1.2 == sp1.0),      // t2
                Some(sp2.0 == sp1.2 + 1),  // t3
                Some(spt.2 == sp2.0),      // t4
                Some(spr.0 == sp2.0 + 1),  // t5
                Some(spr.2 == spr.0),      // t6
            ];
            // t7: no other statement on the raise's line at a smaller column (a null node, line or column of a
            // statement that could stand there is not told)
            for s in facts.of(ST) {
                if facts.s(s, "path")? != Some(path) {
                    continue;
                }
                let (node, line, col) = (facts.i(s, "node")?, facts.i(s, "line")?, facts.i(s, "col")?);
                if node == Some(rn) || line.is_some_and(|l| l != spr.0) || col.is_some_and(|c| c >= spr.1) {
                    continue;
                }
                parts.push(if node.is_some() && line.is_some() && col.is_some() { Some(false) } else { None });
            }
            parts.push(Some(spt.1 == sp2.1 + 3)); // t8: the test three columns after the if
            parts.push(raise_first_on_its_line(facts, r)?);
            judge(&parts)
        }
        _ => None,
    };
    let c20_told = if !(c10_met && c11_met && c12_met && c13_met) || asks(&[ST, CMP, DEF])? { None } else { c20 };
    match c20_told {
        Some(true) => true,
        Some(false) => return Ok(Entry::Failed("c20")),
        None => {
            untold.push("c20");
            false
        }
    };
    // (c14) no name of g, v, a, m, R begins with two underscores
    let c14 = match (c11_had, c13_had) {
        (Some((_, v, _, a, m, _)), Some((_, _, big_r))) => judge(&[
            facts.s(g, "name")?.map(|x| !x.starts_with("__")),
            Some(![v, a, m, big_r].iter().any(|x| x.starts_with("__"))),
        ]),
        _ => None,
    };
    let c14_told = if !(c11_met && c13_met) || asks(&[DEF, REF, CALL])? { None } else { c14 };
    match c14_told {
        Some(true) => true,
        Some(false) => return Ok(Entry::Failed("c14")),
        None => {
            untold.push("c14");
            false
        }
    };
    // (c19) R is not the name `super`
    let c19 = c13_had.map(|(_, _, big_r)| big_r != "super");
    let c19_told = if !c13_met || asks(&[CALL])? { None } else { c19 };
    match c19_told {
        Some(true) => true,
        Some(false) => return Ok(Entry::Failed("c19")),
        None => {
            untold.push("c19");
            false
        }
    };
    // (c15) v bound nowhere else in G (v is not self): its one binding in G's scope the assignment's
    let g_scope = facts.s(g, "opens")?;
    let c15 = match (c11_had, g_scope) {
        (Some((s1, v, _, _, _, _)), Some(g_scope)) => {
            let s1_id = facts.id(s1)?;
            let mut v_bindings = 0;
            let mut v_by_s1 = Some(false);
            for b in facts.of(BIND) {
                if facts.s(b, "scope")? == Some(g_scope) && facts.s(b, "name")? == Some(v) {
                    v_bindings += 1;
                    match facts.s(b, "statement")? {
                        Some(st) if st == s1_id => v_by_s1 = Some(true),
                        Some(_) => {}
                        None => v_by_s1 = v_by_s1.filter(|by| *by).or(None),
                    }
                }
            }
            if v == "self" || v_bindings != 1 { Some(false) } else { v_by_s1 }
        }
        _ => None,
    };
    let c15_told = if !c11_met || asks(&[BIND, ST, DEF])? { None } else { c15 };
    match c15_told {
        Some(true) => true,
        Some(false) => return Ok(Entry::Failed("c15")),
        None => {
            untold.push("c15");
            false
        }
    };
    // (c16) no global or nonlocal statement in G
    let mut c16 = Vec::new();
    for s in &body.stmts {
        c16.push(facts.s(s, "statement_class")?.map(|c| c != "Global" && c != "Nonlocal"));
    }
    let c16_told = if asks(&[ST])? { None } else { judge(&c16) };
    match c16_told {
        Some(true) => true,
        Some(false) => return Ok(Entry::Failed("c16")),
        None => {
            untold.push("c16");
            false
        }
    };
    // (c17) R not bound in G (neither self nor v)
    let c17 = match (c11_had, c13_had, g_scope) {
        (Some((_, v, _, _, _, _)), Some((_, _, big_r)), Some(g_scope)) => {
            let mut r_bound = big_r == "self" || big_r == v;
            for b in facts.of(BIND) {
                if facts.s(b, "scope")? == Some(g_scope) && facts.s(b, "name")? == Some(big_r) {
                    r_bound = true;
                }
            }
            Some(!r_bound)
        }
        _ => None,
    };
    let c17_told = if !(c11_met && c13_met) || asks(&[BIND, DEF])? { None } else { c17 };
    match c17_told {
        Some(true) => true,
        Some(false) => return Ok(Entry::Failed("c17")),
        None => {
            untold.push("c17");
            false
        }
    };
    // (c18) THE RAISE's OPERAND: R is bound once at the module's top level by a class statement whose one written
    // base is `Exception`, that name bound nowhere in the file; in nine parts, each told by facts: (a) the one binding
    // of R a class statement directly in the module's body; (b) its class_base facts exactly one, the plain name
    // `Exception`, no keyword; (c) no binding of `Exception` in the file; (d) no other binding of R anywhere in the
    // file and no global or nonlocal declaration of it; (e) the class body nothing but a docstring and `pass`; (f) no
    // decorator on the class statement; (g) no star import in the file; (h) the name R only at its class statement
    // and as the raise's callee; (i) no write elsewhere naming R or `Exception`. A part whose facts are withheld (a gap
    // of their kinds for the file, the input or a scope of the file, or such a fact of the file not known) is not told,
    // and so is the condition where R, the raise or the module's scope is not had.
    let c18 = match (c13_had, class.map(|c| facts.s(c, "bound_in")).transpose()?.flatten()) {
        (Some((r, _, big_r)), Some(module_scope)) => raised_class_told(facts, path, big_r, Some(module_scope), r)?,
        _ => None,
    };
    let c18_told = if !(c2_met && c13_met) { None } else { c18 };
    match c18_told {
        Some(true) => true,
        Some(false) => return Ok(Entry::Failed("c18")),
        None => {
            untold.push("c18");
            false
        }
    };
    Ok(if untold.is_empty() { Entry::Met } else { Entry::NotTold(untold) })
}

/// Whether `kind` is not read whole for the file `path`: the folder's one test (mod.rs `not_read_whole`), which reads
/// a gap by its extent and its place, a fact not known by its file, and the file's outcome.
fn kind_withheld_past_fact(facts: &Facts, path: &str, kind: &str) -> Result<bool, Stop> {
    super::not_read_whole(facts, path, &[kind])
}

/// Whether the file `path` is not read whole for one of `kinds`: the folder's one test (mod.rs `not_read_whole`). The
/// parts read from those kinds are then not told.
fn withheld_kinds(facts: &Facts, path: &str, kinds: &[&str]) -> Result<bool, Stop> {
    super::not_read_whole(facts, path, kinds)
}

/// c18 by facts over the file of the guard (`path`), its nine parts in the paper's order, each Some(true) where its
/// facts stand and it holds, Some(false) where they stand and it fails, None (not told) where they are withheld. The
/// first part that fails gives Some(false) whatever another part's facts; where none fails and one is not told, None.
/// (g) is read from the import facts alone, so it is told where a star import withholds the file's bindings.
fn raised_class_told(facts: &Facts, path: &str, r: &str, module_scope: Option<&str>, raise: &Made) -> Result<Option<bool>, Stop> {
    let (ad, class_def) = class_a_to_d(facts, path, r, module_scope)?;
    let parts = [
        ad,
        match class_def {
            Some(d) => class_body_bare(facts, path, d)?,
            None => None,
        },
        match class_def {
            // (f) no decorator on the class statement: its definition fact's decorators none; not told where the
            // file's definition facts are withheld
            Some(_) if withheld_kinds(facts, path, &["syn.definition"])? => None,
            Some(d) => facts.i(d, "decorators")?.map(|n| n == 0),
            None => None,
        },
        no_star_import(facts, path)?,
        name_only_at_raise(facts, path, r, raise)?,
        no_write_naming(facts, path, r)?,
    ];
    Ok(if parts.contains(&Some(false)) {
        Some(false)
    } else if parts.contains(&None) {
        None
    } else {
        Some(true)
    })
}

/// c18 (a) to (d): Some(true) where the one syn.binding of `r` in the file is a class_def at the module scope
/// (`module_scope`) whose statement stands directly in the module's body, the syn.class_base facts of that class are
/// one, the plain name `Exception` and no keyword, no syn.binding of the file names `Exception`, and no
/// pysyn.scope_declaration of the file names `r`; with it the class's definition fact. Some(false) where those facts
/// stand and one part fails; None where they are withheld.
fn class_a_to_d<'a>(facts: &Facts<'a>, path: &str, r: &str, module_scope: Option<&str>) -> Result<(Option<bool>, Option<&'a Made>), Stop> {
    if withheld_kinds(facts, path, &["syn.binding", "syn.class_base", "pysyn.scope_declaration", "syn.statement", "syn.definition"])? {
        return Ok((None, None));
    }
    let no = Ok((Some(false), None));
    let mut r_bindings: Vec<&Made> = Vec::new();
    for b in facts.of("syn.binding") {
        if facts.s(b, "path")? != Some(path) {
            continue;
        }
        match facts.s(b, "name")? {
            Some("Exception") => return no,
            Some(n) if n == r => r_bindings.push(*b),
            _ => {}
        }
    }
    for d in facts.of("pysyn.scope_declaration") {
        if facts.s(d, "path")? == Some(path) && facts.s(d, "name")? == Some(r) {
            return no;
        }
    }
    let [b] = r_bindings.as_slice() else { return no };
    if facts.s(b, "construct")? != Some("class_def") || module_scope.is_none() || facts.s(b, "scope")? != module_scope {
        return no;
    }
    // a binding's null statement is not told
    let Some(st) = facts.s(b, "statement")? else { return Ok((None, None)) };
    let Some(st) = facts.by_id("syn.statement", st)? else { return no };
    if facts.s(st, "statement_class")? != Some("ClassDef") || facts.s(st, "owner_statement")?.is_some()
        || facts.s(st, "body_field")? != Some("module")
    {
        return no;
    }
    let Some(def) = facts.at("syn.definition", path, facts.i(st, "node")?.ok_or(Stop)?)? else { return no };
    if facts.s(def, "definition_kind")? != Some("class") {
        return no;
    }
    // the class definition's null name is not told
    match facts.s(def, "name")? {
        None => return Ok((None, None)),
        Some(n) if n != r => return no,
        Some(_) => {}
    }
    let def_id = facts.id(def)?;
    let mut bases = Vec::new();
    for c in facts.of("syn.class_base") {
        if facts.s(c, "class")? == Some(def_id.as_str()) {
            bases.push(*c);
        }
    }
    let one = match bases.as_slice() {
        [c] => {
            let shape = facts.b(c, "is_keyword")? == Some(false) && facts.s(c, "form")? == Some("name");
            // the one base's null dotted text is not told
            match facts.s(c, "dotted")? {
                None if shape => return Ok((None, None)),
                d => shape && d == Some("Exception"),
            }
        }
        _ => false,
    };
    Ok(if one { (Some(true), Some(def)) } else { (Some(false), None) })
}

/// c18 (e): the class body holds nothing but a docstring and `pass` statements, from the syn.statement facts whose
/// scope is the one the class opens (a Pass; or, first in the body, an Expr whose one syn.literal of type str spans
/// the whole statement) and the syn.binding facts whose scope is that body (none). Not told where the file's
/// statement, binding or literal facts are withheld.
fn class_body_bare(facts: &Facts, path: &str, def: &Made) -> Result<Option<bool>, Stop> {
    if withheld_kinds(facts, path, &["syn.statement", "syn.binding", "syn.literal"])? {
        return Ok(None);
    }
    let Some(scope) = facts.s(def, "opens")? else { return Ok(None) };
    for b in facts.of("syn.binding") {
        if facts.s(b, "scope")? == Some(scope) {
            return Ok(Some(false));
        }
    }
    for st in facts.of("syn.statement") {
        if facts.s(st, "scope")? != Some(scope) {
            continue;
        }
        match facts.s(st, "statement_class")? {
            Some("Pass") => {}
            Some("Expr") if facts.s(st, "owner_statement")?.is_none() && facts.i(st, "index")? == Some(0) => {
                let sp = span_of(facts, st)?;
                let mut doc = false;
                for l in facts.of("syn.literal") {
                    if facts.s(l, "path")? == Some(path) && facts.s(l, "literal_type")? == Some("str") && sp.is_some() && span_of(facts, l)? == sp {
                        doc = true;
                    }
                }
                if !doc {
                    return Ok(Some(false));
                }
            }
            _ => return Ok(Some(false)),
        }
    }
    Ok(Some(true))
}

/// c18 (g): no star import in the file, from the syn.import facts alone (read before any count of bindings).
fn no_star_import(facts: &Facts, path: &str) -> Result<Option<bool>, Stop> {
    if withheld_kinds(facts, path, &["syn.import"])? {
        return Ok(None);
    }
    for i in facts.of("syn.import") {
        if facts.s(i, "path")? == Some(path) && facts.s(i, "form")? == Some("star") {
            return Ok(Some(false));
        }
    }
    Ok(Some(true))
}

/// c18 (h): the name R only at its class statement and as the raise's callee: of the syn.reference facts of the file
/// rooted at R, one, the Name R loaded within the raise statement (its one binding, the class statement, is (a)).
fn name_only_at_raise(facts: &Facts, path: &str, r: &str, raise: &Made) -> Result<Option<bool>, Stop> {
    if withheld_kinds(facts, path, &["syn.reference"])? {
        return Ok(None);
    }
    let Some(rsp) = span_of(facts, raise)? else { return Ok(None) };
    let mut refs = Vec::new();
    for f in facts.of("syn.reference") {
        if facts.s(f, "path")? == Some(path) && (facts.s(f, "root")? == Some(r) || facts.s(f, "dotted")? == Some(r)) {
            refs.push(*f);
        }
    }
    let [f] = refs.as_slice() else { return Ok(Some(false)) };
    Ok(Some(
        facts.s(f, "form")? == Some("name") && facts.s(f, "context")? == Some("load") && span_of(facts, f)?.is_some_and(|x| rsp.holds(&x)),
    ))
}

/// c18 (i): no write elsewhere naming R or `Exception`: no store, update or delete whose last name or literal key is
/// one of them (syn.reference), and no call of the attribute-setting or attribute-deleting built-in or of the base
/// object's two methods whose name argument is a text literal of one of them (syn.call, syn.call_argument,
/// syn.literal), in the guard's own file and then, rooted at the guard's own module, in every other file of the input
/// (`other_files_write`). A site whose name is no literal is not this part's.
fn no_write_naming(facts: &Facts, path: &str, r: &str) -> Result<Option<bool>, Stop> {
    if withheld_kinds(facts, path, &["syn.reference", "syn.call", "syn.call_argument", "syn.literal"])? {
        return Ok(None);
    }
    let named = |x: Option<&str>| x == Some(r) || x == Some("Exception");
    for f in facts.of("syn.reference") {
        if facts.s(f, "path")? != Some(path) || !matches!(facts.s(f, "context")?, Some("store") | Some("update") | Some("delete")) {
            continue;
        }
        if named(facts.s(f, "last")?) || named(facts.s(f, "key_str")?) {
            return Ok(Some(false));
        }
    }
    for c in facts.of("syn.call") {
        if facts.s(c, "path")? != Some(path)
            || !matches!(facts.s(c, "dotted")?, Some("setattr") | Some("delattr") | Some("object.__setattr__") | Some("object.__delattr__"))
        {
            continue;
        }
        let cid = facts.id(c)?;
        for a in facts.of("syn.call_argument") {
            if facts.s(a, "call")? != Some(cid.as_str()) || facts.i(a, "position")? != Some(1) || facts.s(a, "form")? != Some("literal") {
                continue;
            }
            let Some(lit) = facts.s(a, "literal")?.map(|l| facts.by_id("syn.literal", l)).transpose()?.flatten() else { continue };
            if facts.s(lit, "literal_type")? == Some("str") && named(facts.s(lit, "value_str")?) {
                return Ok(Some(false));
            }
        }
    }
    other_files_write(facts, path, &named)
}

/// The write test from every other file of the input: a store, update or delete reference of an attribute chain whose
/// root's binding site (the site at the reference's own node) is a module of the input (`target` module_in_input,
/// its `module`) that, with the chain's middle parts, names the guard's own module (its pysyn.module_name), and whose
/// `last` or `key_str` is named; or a call of the attribute-setting or attribute-deleting built-in whose first
/// argument is so rooted and whose name argument is a named text literal. Some(false) where one stands; None (not
/// told) where a file's reference, call, argument, literal or binding-site facts are withheld, where the guard's
/// module is not told, or where a named write's root site is not found, not known or its module null; else Some(true).
fn other_files_write(facts: &Facts, path: &str, named: &dyn Fn(Option<&str>) -> bool) -> Result<Option<bool>, Stop> {
    const KINDS: &[&str] = &["syn.reference", "syn.call", "syn.call_argument", "syn.literal", "syn.binding_site"];
    let mut own_module: Option<&str> = None;
    let mut paths: BTreeSet<&str> = BTreeSet::new();
    for m in facts.of("pysyn.module_name") {
        if let Some(p) = facts.s(m, "path")? {
            paths.insert(p);
            if p == path {
                own_module = facts.s(m, "module")?;
            }
        }
    }
    for k in KINDS {
        for f in facts.of(k) {
            if let Some(p) = facts.s(f, "path")? {
                paths.insert(p);
            }
        }
    }
    paths.remove(path);
    let mut untold = false;
    // Some(true): the chain rooted at `node` names the guard's module; Some(false): told it does not; None: not told
    let names_module = |p: &str, node: i64, dotted: Option<&str>, strip_dict: bool| -> Result<Option<bool>, Stop> {
        let Some(bs) = facts.at("syn.binding_site", p, node)? else { return Ok(None) };
        if !matches!(bs.status, Status::Known) {
            return Ok(None);
        }
        match facts.s(bs, "target")? {
            Some("module_in_input") => {}
            // a name bound otherwise may still hold the module object: not told
            Some(_) => return Ok(None),
            None => return Ok(None),
        }
        let (Some(m), Some(d), Some(own)) = (facts.s(bs, "module")?, dotted, own_module) else { return Ok(None) };
        let mut parts: Vec<&str> = d.split('.').collect();
        if strip_dict && parts.last() == Some(&"__dict__") {
            parts.pop();
        }
        let middle = if parts.len() > 1 { &parts[1..] } else { &parts[..0] };
        let full = std::iter::once(m).chain(middle.iter().copied()).collect::<Vec<_>>().join(".");
        Ok(Some(full == own))
    };
    for p in &paths {
        if withheld_kinds(facts, p, KINDS)? {
            untold = true;
            continue;
        }
        for f in facts.of("syn.reference") {
            if facts.s(f, "path")? != Some(*p) || !matches!(facts.s(f, "context")?, Some("store") | Some("update") | Some("delete")) {
                continue;
            }
            let by_last = facts.i(f, "parts")?.is_some_and(|n| n >= 2) && named(facts.s(f, "last")?);
            let by_key = named(facts.s(f, "key_str")?);
            if !by_last && !by_key {
                continue;
            }
            let Some(node) = facts.i(f, "node")? else {
                untold = true;
                continue;
            };
            let dotted = if by_last {
                facts.s(f, "dotted")?.and_then(|d| d.rsplit_once('.').map(|(a, _)| a))
            } else {
                facts.s(f, "dotted")?
            };
            match names_module(p, node, dotted, by_key)? {
                Some(true) => return Ok(Some(false)),
                Some(false) => {}
                None => untold = true,
            }
        }
        for c in facts.of("syn.call") {
            if facts.s(c, "path")? != Some(*p)
                || !matches!(facts.s(c, "dotted")?, Some("setattr") | Some("delattr") | Some("object.__setattr__") | Some("object.__delattr__"))
            {
                continue;
            }
            let cid = facts.id(c)?;
            let mut name_hit = false;
            let mut first: Option<&Made> = None;
            for a in facts.of("syn.call_argument") {
                if facts.s(a, "call")? != Some(cid.as_str()) {
                    continue;
                }
                match facts.i(a, "position")? {
                    Some(0) => first = Some(*a),
                    Some(1) if facts.s(a, "form")? == Some("literal") => {
                        if let Some(lit) = facts.s(a, "literal")?.map(|l| facts.by_id("syn.literal", l)).transpose()?.flatten() {
                            name_hit |= facts.s(lit, "literal_type")? == Some("str") && named(facts.s(lit, "value_str")?);
                        }
                    }
                    _ => {}
                }
            }
            if !name_hit {
                continue;
            }
            let told = match first {
                Some(a) => match facts.i(a, "node")? {
                    Some(n) => names_module(p, n, facts.s(a, "dotted")?, false)?,
                    None => None,
                },
                None => None,
            };
            match told {
                Some(true) => return Ok(Some(false)),
                Some(false) => {}
                None => untold = true,
            }
        }
    }
    Ok(if untold { None } else { Some(true) })
}

fn class_is(facts: &Facts, s: &Made, c: &str) -> Result<bool, Stop> {
    Ok(facts.s(s, "statement_class")? == Some(c))
}

/// Whether a node of G's path is in G's own nodes, for a header read whose fact is withheld: THE FUNCTION OF A HEADER
/// READ, the definition that opens the read's own scope (the trunk's syn.scope of the read's call or reference at the
/// node, or of the chain whose header block stands at the node), reached through comprehension scopes.
fn own_node(facts: &Facts, ix: &Index, g: &Made, body: &Body, node: i64) -> Result<bool, Stop> {
    let _ = (ix, body);
    let path = facts.s(g, "path")?;
    let mut scope: Option<&str> = None;
    for k in ["syn.call", "syn.reference"] {
        for f in facts.of(k) {
            if scope.is_none() && facts.s(f, "path")? == path && facts.i(f, "node")? == Some(node) {
                scope = facts.s(f, "scope")?;
            }
        }
    }
    if scope.is_none() {
        for r in facts.of("syn.reference") {
            if facts.s(r, "path")? != path || !matches!(facts.s(r, "form")?, Some("attribute_chain") | Some("subscript_on_chain")) {
                continue;
            }
            let (Some(n0), parts) = (facts.i(r, "node")?, facts.i(r, "parts")?.unwrap_or(0)) else { continue };
            let block = if facts.s(r, "form")? == Some("subscript_on_chain") { n0 + 1 + (parts - 2) } else { n0 + parts - 2 };
            if block == node {
                scope = facts.s(r, "scope")?;
                break;
            }
        }
    }
    let Some(f) = header_read::function_of(facts, scope)? else { return Ok(false) };
    Ok(facts.id(f)? == facts.id(g)?)
}

/// Whether a statement's test part loads v (by `pred` over a node and its span): an if's, while's or assert's test;
/// in another statement's own expressions a Compare, BoolOp or UnaryOp Not that loads it.
fn tests_name(facts: &Facts, ix: &Index, body: &Body, s: &Made, pred: impl Fn(i64, Span) -> Result<bool, Stop>) -> Result<bool, Stop> {
    let sn = Body::node(facts, s);
    let c = class(facts, s)?;
    if matches!(c.as_str(), "If" | "While" | "Assert") {
        let Some(tsp) = ix.span(facts, sn + 1)? else { return Ok(false) };
        return pred(sn + 1, tsp);
    }
    let Some(ssp) = span_of(facts, s)? else { return Ok(false) };
    for (n, fs) in ix.at.range(sn + 1..) {
        for f in fs {
            if f.kind != "pysyn.comparison" || !matches!(facts.s(f, "test_form")?, Some("compare") | Some("bool_and") | Some("bool_or") | Some("not")) {
                continue;
            }
            let Some(sp) = span_of(facts, f)? else { continue };
            if !ssp.holds(&sp) {
                return Ok(false);
            }
            if body.of_node(facts, *n, sp)?.is_some_and(|x| Body::node(facts, x) == sn) && pred(*n, sp)? {
                return Ok(true);
            }
        }
    }
    Ok(false)
}

/// Whether the expression at a node (its span) loads the Name v.
fn loads(facts: &Facts, ix: &Index, node: i64, sp: Span, v: &str) -> Result<bool, Stop> {
    for (_, fs) in ix.at.range(node..) {
        for f in fs {
            if f.kind != "syn.reference" {
                continue;
            }
            let Some(s) = span_of(facts, f)? else { continue };
            if !sp.holds(&s) {
                if (s.0, s.1) > (sp.2, sp.3) {
                    return Ok(false);
                }
                continue;
            }
            if facts.s(f, "form")? == Some("name") && facts.s(f, "context")? == Some("load") && facts.s(f, "dotted")? == Some(v) {
                return Ok(true);
            }
        }
    }
    Ok(false)
}

/// Whether a statement holds a yield in its own expressions (a node under a Yield or YieldFrom in its span).
fn holds_yield(facts: &Facts, s: &Made) -> Result<bool, Stop> {
    let Some(ssp) = span_of(facts, s)? else { return Ok(false) };
    for e in facts.of("syn.enclosure") {
        if matches!(facts.s(e, "ancestor_class")?, Some("Yield") | Some("YieldFrom")) && facts.s(e, "path")? == facts.s(s, "path")? {
            if span_of(facts, e)?.is_some_and(|x| ssp.holds(&x)) {
                return Ok(true);
            }
        }
    }
    Ok(false)
}

/// Whether a statement binds the name v in G's scope.
fn rebinds(facts: &Facts, s: &Made, v: &str, g: &Made) -> Result<bool, Stop> {
    let sid = facts.id(s)?;
    let scope = facts.s(g, "opens")?;
    for b in facts.of("syn.binding") {
        if facts.s(b, "statement")? == Some(sid.as_str()) && facts.s(b, "name")? == Some(v) && facts.s(b, "scope")? == scope {
            return Ok(true);
        }
    }
    Ok(false)
}

/// raise_leaves: the first word that holds of any raise in T's body.
fn raise_leaves(facts: &Facts, body: &Body, t: &Made, raises: &[&Made]) -> Result<&'static str, Stop> {
    let mut best = 3;
    for r in raises {
        let mut holders = body.holders(facts, r)?;
        // T and the raise: T's holders, and the raise's
        holders.extend(body.holders(facts, t)?);
        for (h, field) in &holders {
            let c = class(facts, h)?;
            if (c == "Try" || c == "TryStar") && *field == Some("body") && !handler_bodies(facts, body, h)?.is_empty() {
                best = best.min(0);
            }
            if (c == "Try" || c == "TryStar") && matches!(*field, Some("body") | Some("handler_body") | Some("orelse")) {
                let fin = body.under(facts, h, "finalbody")?;
                if fin.iter().any(|s| matches!(class(facts, s).as_deref(), Ok("Return") | Ok("Break") | Ok("Continue"))) {
                    best = best.min(1);
                }
            }
        }
        for (h, field) in body.holders(facts, r)? {
            let c = class(facts, h)?;
            if (c == "With" || c == "AsyncWith") && field == Some("body") {
                best = best.min(2);
            }
        }
    }
    Ok(["handled_in_try", "finally_returns", "under_with", "leaves"][best])
}

/// Whether D's guard call has an argument binding G's parameter at `index` whose expression is the Name of D's
/// first parameter, resolved to it.
fn joined_to_self(facts: &Facts, d: &Made, c: &Made, joined: bool, g_id: &str, index: i64) -> Result<bool, Stop> {
    let d_id = facts.id(d)?;
    let Some(fp) = first_param(facts, &d_id)? else { return Ok(false) };
    let fname = facts.s(fp, "name")?.unwrap_or("");
    let cid = facts.id(c)?;
    for a in facts.of("syn.call_argument") {
        if facts.s(a, "call")? != Some(cid.as_str()) {
            continue;
        }
        let Some(p) = bound_param(facts, g_id, a, joined)? else { continue };
        if facts.i(p, "index")? != Some(index) || facts.s(a, "form")? != Some("name") || facts.s(a, "dotted")? != Some(fname) {
            continue;
        }
        let (Some(path), Some(n)) = (facts.s(a, "path")?, facts.i(a, "node")?) else { continue };
        let Some(bs) = super::site_of(facts, path, n, fname, 1)? else { continue };
        let Some(site) = facts.s(bs, "site")? else { continue };
        let Some(b) = facts.by_id("syn.binding", site)? else { continue };
        if facts.s(b, "construct")? == Some("parameter") && facts.s(b, "path")? == facts.s(fp, "path")? && facts.i(b, "node")? == facts.i(fp, "node")? {
            return Ok(true);
        }
    }
    Ok(false)
}

/// Whether a fact form_b reads at the guard call's place stands and is not known: the statement just before the
/// call, the comparison two before it, the statement three before it.
fn form_b_unread(facts: &Facts, c: &Made) -> Result<bool, Stop> {
    let path = facts.s(c, "path")?.ok_or(Stop)?;
    let cn = facts.i(c, "node")?.ok_or(Stop)?;
    for (k, n) in [("syn.statement", cn - 1), ("pysyn.comparison", cn - 2), ("syn.statement", cn - 3)] {
        if let Some(f) = facts.at(k, path, n)? {
            if !matches!(f.status, Status::Known) {
                return Ok(true);
            }
        }
    }
    Ok(false)
}

/// form_b: the guard call is the whole test of an if of D, or the operand of `not` that is the whole test.
fn form_b(facts: &Facts, d: &Made, c: &Made) -> Result<bool, Stop> {
    let d_scope = facts.s(d, "opens")?;
    let path = facts.s(c, "path")?.ok_or(Stop)?;
    let cn = facts.i(c, "node")?.ok_or(Stop)?;
    let is_if_at = |n: i64| -> Result<bool, Stop> {
        Ok(match facts.at("syn.statement", path, n)? {
            Some(s) => facts.s(s, "statement_class")? == Some("If") && d_scope.is_some() && facts.s(s, "scope")? == d_scope,
            None => false,
        })
    };
    if is_if_at(cn - 1)? {
        return Ok(true);
    }
    if let Some(cmp) = facts.at("pysyn.comparison", path, cn - 2)? {
        if facts.s(cmp, "test_form")? == Some("not") && is_if_at(cn - 3)? {
            return Ok(true);
        }
    }
    Ok(false)
}

/// (c): the first call in G's own nodes whose callee is rooted at G's first parameter `self`, or one of whose
/// arguments is a name of G's parameters or rooted at one; a call that is a header read is none.
fn past_cap(facts: &Facts, g: &Made, g_id: &str, own: &[&Made]) -> Result<Option<Withheld>, Stop> {
    let mut params = BTreeSet::new();
    let mut first = None;
    for p in facts.of("syn.parameter") {
        if facts.s(p, "definition")? == Some(g_id) {
            if let Some(n) = facts.s(p, "name")? {
                params.insert(n.to_string());
                if facts.i(p, "index")? == Some(0) {
                    first = Some(n.to_string());
                }
            }
        }
    }
    let reads: BTreeSet<i64> = own.iter().filter_map(|r| facts.i(r, "node").ok().flatten()).collect();
    let mut calls: Vec<&Made> = Vec::new();
    for c in facts.of("syn.call") {
        if facts.s(c, "path")? != facts.s(g, "path")? {
            continue;
        }
        let Some(f) = header_read::function_of(facts, facts.s(c, "scope")?)? else { continue };
        if facts.id(f)? == g_id && !reads.contains(&facts.i(c, "node")?.unwrap_or(-1)) {
            calls.push(*c);
        }
    }
    calls.sort_by_key(|c| facts.i(c, "node").ok().flatten().unwrap_or(0));
    for c in calls {
        let mut hit = first.as_deref() == Some("self") && facts.s(c, "root")? == Some("self");
        if !hit {
            let cid = facts.id(c)?;
            for a in facts.of("syn.call_argument") {
                if facts.s(a, "call")? == Some(cid.as_str())
                    && matches!(facts.s(a, "form")?, Some("name") | Some("attribute_chain"))
                    && facts.s(a, "root")?.is_some_and(|r| params.contains(r))
                {
                    hit = true;
                }
            }
        }
        if hit {
            return Ok(Some(Withheld { construct: PAST_CAP.into(), at: Place::of(facts, c)?, met_by: None, reason: "bound_exhausted" }));
        }
    }
    Ok(None)
}

/// The gap draft on a field of one of G's facts.
pub(super) fn field_gap(facts: &Facts, w: &Withheld, kind: &'static str, fact: String, field: &'static str) -> Result<Draft, Stop> {
    gap(facts.kinds, GapOn {
        construct: &w.construct,
        at: w.at.clone(),
        withholds_kind: kind,
        withholds_path: Value::Null,
        withholds_fact: fact,
        withholds_field: Some(field),
        met_by: w.met_by.as_ref().map(|(k, id)| (k.as_str(), id.clone())),
        reason: w.reason,
    })
}

/// The step.
pub fn make(given: &Handed) -> Returned {
    let p = super::input(given)?;
    let facts = Facts::new(given);
    let mut out = Vec::new();
    let mut gaps = Vec::new();
    for s in shapes(&facts, given, p)? {
        let mut d = Draft::known(KIND, s.values);
        let id = super::draft_id(facts.kinds, &d)?;
        if let Some(w) = &s.call_gap {
            // the whole fact not known: identity kept, every value operand null, one gap with no field
            super::not_known(facts.kinds, &mut d, w.reason)?;
            gaps.push(gap(facts.kinds, GapOn {
                construct: &w.construct,
                at: w.at.clone(),
                withholds_kind: KIND,
                withholds_path: Value::Null,
                withholds_fact: id,
                withholds_field: None,
                met_by: None,
                reason: w.reason,
            })?);
            out.push(d);
            continue;
        }
        if let Some(w) = &s.yield_gap {
            gaps.push(field_gap(&facts, w, KIND, id.clone(), "before_read")?);
        }
        if let Some(w) = &s.carrier_gap {
            gaps.push(field_gap(&facts, w, KIND, id.clone(), "carrier_read")?);
        }
        for (field, w) in &s.form_gaps {
            gaps.push(field_gap(&facts, w, KIND, id.clone(), field)?);
        }
        if let Some(w) = &s.entry_gap {
            gaps.push(field_gap(&facts, w, KIND, id.clone(), "entry_shape_form")?);
        }
        if let Some(w) = &s.after_gap {
            d.set("raise_leaves", Value::Null);
            gaps.push(field_gap(&facts, w, KIND, id, "raise_leaves")?);
        }
        let _ = s.def;
        let _ = s.n;
        out.push(d);
    }
    out.extend(gaps);
    finish(facts.kinds, out)
}
