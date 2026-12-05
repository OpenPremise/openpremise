//! F5, stdhttp.dispatch_branch: one fact for each `if` among the statements of D, the declared app object's
//! dispatcher (stdhttp.declared_app, kind_word app, `dispatcher_definition`), whose test reads the name VAR (that
//! fact's `var`). The test's form is read from the trunk's comparison, call and literal facts at the test's nodes;
//! a form outside the closed list is `other`, its `literals` withheld by the gap `branch-test-unread`. This module
//! also holds the group's one reading of D (its statements and their one numbering, C, G, VAR, the guard calls and
//! the guard's index), which the group's other makers call, as the guard's count calls the guard's shape. Where
//! VAR is bound nowhere in D's own scope, the gap `declared-var-unread` withholds the F11's `var` and no F5 is
//! written. `body_end_form` is read from the statement classes of the `if`'s body in the order written (no trunk kind
//! of paths); a body of neither closed form is null under the gap `branch-body-form-outside-list`, written once
//! more on `body_entry_form`. `body_entry_form` is the branch entry's conditions as entry_form.rs tests them from
//! facts: the second word where a told condition fails; withheld under `stdhttp.dispatch_entry_condition_not_told`
//! where none fails and one is not told; never the second word there. THE GUARD'S INDEX NOT KNOWN: where a call on
//! `self.<m>` in D's own nodes has its join fact not known under the join's gap `declared-callee-not-single` (the
//! count's rule (1)), such a call may be the guard's: D's reading then holds no guard call and no guard's index, and
//! no F5 (its `pre_guard` is not nullable), so that no maker of the group writes a fact or gap before the guard.
//! A join fact not known by `callee-not-plain` alone changes nothing. THE SAME ONE ROAD (the guard's index not
//! known, no guard call, no F5, so no pre-guard fact and the counts that read the index null) is taken wherever the
//! reading did not read what a fact would say: a declared guard fact not known or with no resolved definition; guard
//! calls found with no statement of D holding the first; no guard call found while a call on `self.<m>` of two parts
//! has its join fact absent or not known, or while the guard count's own reading is not known (a call of D's own
//! nodes it does not read, by the one function the count calls), a guard declared; a gap withholding the declared guard kind for the input;
//! a kind a test's form is read from withheld for D's file or the input, or a fact at the test of an `if` reading
//! VAR not known; VAR not read (the gap on F11's `var`); an `if` reading VAR with no statement found in its body.
//! Where the declaration names no guard, no guard call stands and the index is none with no road taken.
//! Stops: those of the folder (mod.rs).

use std::collections::BTreeMap;

use super::{Draft, Facts, GapOn, Place, finish, gap, int, str_v};
use crate::json::Value;
use crate::trunk::step::{Handed, Input, Made, PyInput, Returned, Stop};

pub const KIND: &str = "stdhttp.dispatch_branch";
pub const LITERAL_KIND: &str = "stdhttp.dispatch_branch_literal";
pub const TEST_UNREAD: &str = "stdhttp.branch_test_unread";
pub const VAR_UNREAD: &str = "stdhttp.declared_var_unread";
pub const OVERRIDDEN: &str = "stdhttp.dispatch_release_method_overridden";
pub const DISPATCH_TABLES: &str = "RELEASE-TABLES-DISPATCH.json";
pub const BODY_FORM_OUTSIDE: &str = "stdhttp.branch_body_form_outside_list";

/// A written span: line, col, end_line, end_col.
#[derive(Clone, Copy, Debug, PartialEq, Eq, PartialOrd, Ord)]
pub(super) struct Span(pub i64, pub i64, pub i64, pub i64);

impl Span {
    pub fn holds(&self, o: &Span) -> bool {
        (self.0, self.1) <= (o.0, o.1) && (o.2, o.3) <= (self.2, self.3)
    }
}

pub(super) fn span_of(facts: &Facts, f: &Made) -> Result<Option<Span>, Stop> {
    Ok(match (facts.i(f, "line")?, facts.i(f, "col")?, facts.i(f, "end_line")?, facts.i(f, "end_col")?) {
        (Some(a), Some(b), Some(c), Some(d)) => Some(Span(a, b, c, d)),
        _ => None,
    })
}

/// The facts of one path that sit at a node, by node: the trunk's kinds this group reads for expressions.
pub(super) struct Index<'a> {
    pub at: BTreeMap<i64, Vec<&'a Made>>,
    /// The `pysyn.boolean_operand` facts of the path, by the operation's node.
    pub operands: BTreeMap<i64, Vec<&'a Made>>,
    /// The node of each `syn.node` fact of the path, by its id.
    pub node_of: BTreeMap<String, i64>,
}

impl<'a> Index<'a> {
    pub fn new(facts: &Facts<'a>, path: &str) -> Result<Index<'a>, Stop> {
        let mut at: BTreeMap<i64, Vec<&Made>> = BTreeMap::new();
        for k in ["pysyn.comparison", "syn.reference", "syn.literal", "syn.call", "syn.call_argument", "syn.exit", "syn.node"] {
            for f in facts.of(k) {
                if facts.s(f, "path")? == Some(path) {
                    if let Some(n) = facts.i(f, "node")? {
                        at.entry(n).or_default().push(*f);
                    }
                }
            }
        }
        let mut operands: BTreeMap<i64, Vec<&Made>> = BTreeMap::new();
        for f in facts.of("pysyn.boolean_operand") {
            if facts.s(f, "path")? == Some(path) {
                if let Some(n) = facts.i(f, "operation")? {
                    operands.entry(n).or_default().push(*f);
                }
            }
        }
        let mut node_of = BTreeMap::new();
        for f in facts.of("syn.node") {
            if facts.s(f, "path")? == Some(path) {
                if let Some(n) = facts.i(f, "node")? {
                    node_of.insert(facts.id(f)?, n);
                }
            }
        }
        Ok(Index { at, operands, node_of })
    }

    pub fn of(&self, node: i64, kind: &str) -> Option<&'a Made> {
        self.at.get(&node).and_then(|v| v.iter().find(|f| f.kind == kind).copied())
    }

    pub fn span(&self, facts: &Facts, node: i64) -> Result<Option<Span>, Stop> {
        if let Some(v) = self.at.get(&node) {
            for f in v {
                if let Some(s) = span_of(facts, f)? {
                    return Ok(Some(s));
                }
            }
        }
        Ok(None)
    }

    /// The place of a node, from the first fact at it that carries one.
    pub fn place(&self, facts: &Facts, path: &str, node: i64) -> Result<Place, Stop> {
        let mut p = Place::none();
        p.path = str_v(path);
        p.node = int(node);
        if let Some(v) = self.at.get(&node) {
            for f in v {
                if span_of(facts, f)?.is_some() {
                    let q = Place::of(facts, f)?;
                    p.line = q.line;
                    p.col = q.col;
                    p.end_line = q.end_line;
                    p.end_col = q.end_col;
                    break;
                }
            }
        }
        Ok(p)
    }

    /// The operands of a boolean operation at a node, by the `pysyn.boolean_operand` facts of that operation and no
    /// place: each operand's node is the node of the `syn.node` fact its `operand` names, in the order of `index`.
    /// NO ABSENCE IS READ: an operation with no operand fact is a file not read or a gap, never an operation of none,
    /// so it gives none (the caller withholds); so do facts whose `count` disagrees with their number, whose indexes
    /// are not 0 to count less one, whose `operator` is not the operation's (`and` for `bool_and`, `or` for
    /// `bool_or`, as the comparison fact at the node says), or whose operand names no node fact of the path.
    pub fn bool_operands(&self, facts: &Facts, node: i64) -> Result<Option<Vec<i64>>, Stop> {
        let Some(fs) = self.operands.get(&node) else { return Ok(None) };
        let want = match self.of(node, "pysyn.comparison").map(|c| facts.s(c, "test_form")).transpose()?.flatten() {
            Some("bool_and") => "and",
            Some("bool_or") => "or",
            _ => return Ok(None),
        };
        let mut out: Vec<Option<i64>> = vec![None; fs.len()];
        for f in fs {
            if facts.i(f, "count")? != Some(fs.len() as i64) || facts.s(f, "operator")? != Some(want) {
                return Ok(None);
            }
            let Some(k) = facts.i(f, "index")?.and_then(|k| usize::try_from(k).ok()).filter(|k| *k < fs.len()) else { return Ok(None) };
            let Some(n) = facts.s(f, "operand")?.and_then(|id| self.node_of.get(id).copied()) else { return Ok(None) };
            if out[k].replace(n).is_some() {
                return Ok(None);
            }
        }
        Ok(out.into_iter().collect())
    }
}

/// One statement of D, with its index in the one numbering.
#[derive(Clone)]
pub(super) struct Stmt<'a> {
    pub f: &'a Made,
    pub id: String,
    pub node: i64,
    pub index: i64,
    pub class: String,
}

/// The group's reading of one D.
pub(super) struct Disp<'a> {
    pub app: &'a Made,
    pub app_id: String,
    pub d: &'a Made,
    pub d_id: String,
    pub path: String,
    pub c: Option<&'a Made>,
    pub hc_id: Option<String>,
    /// VAR as F11 writes it, null where it is null or the gap `declared-var-unread` withholds it.
    pub var: Option<String>,
    /// VAR not read: the gap `declared-var-unread` that F11's maker writes withholds F11's var.
    pub var_unread: bool,
    pub g_id: Option<String>,
    /// Every known declared guard's resolved definition (G's among them): a call resolved to one that is not G is
    /// not read as a plain or other call.
    pub declared_guards: Vec<String>,
    pub stmts: Vec<Stmt<'a>>,
    pub by_id: BTreeMap<String, usize>,
    /// D's guard calls, in source (pre-order) order.
    pub guard_calls: Vec<&'a Made>,
    pub guard_index: Option<i64>,
    /// The guard's index is not known (the one road): a call of the count's rule (1) stands in D's own nodes, or the
    /// reading did not read the guard's place, a test's form, VAR or an `if`'s body (`road`).
    pub index_not_known: bool,
    /// Why the one road was taken, where it was: the first cause found.
    pub road: Option<&'static str>,
    pub ix: Index<'a>,
}

impl<'a> Disp<'a> {
    /// The statements that hold the statement at `i`, innermost first, each with the body field of the one it holds.
    pub fn holders(&self, facts: &Facts, i: usize) -> Result<Vec<(usize, String)>, Stop> {
        let mut out = Vec::new();
        let mut cur = i;
        while let Some(o) = facts.s(self.stmts[cur].f, "owner_statement")? {
            let Some(h) = self.by_id.get(o).copied() else { break };
            out.push((h, facts.s(self.stmts[cur].f, "body_field")?.unwrap_or("").to_string()));
            cur = h;
        }
        Ok(out)
    }

    /// The statements directly in a statement's body field, in order.
    pub fn direct(&self, facts: &Facts, i: usize, field: &str) -> Result<Vec<usize>, Stop> {
        let id = &self.stmts[i].id;
        let mut out = Vec::new();
        for (k, s) in self.stmts.iter().enumerate() {
            if facts.s(s.f, "owner_statement")? == Some(id.as_str()) && facts.s(s.f, "body_field")? == Some(field) {
                out.push(k);
            }
        }
        Ok(out)
    }

    /// The statements held in a statement's body field, any depth, in pre-order.
    pub fn under(&self, facts: &Facts, i: usize, field: &str) -> Result<Vec<usize>, Stop> {
        let mut out = Vec::new();
        for k in 0..self.stmts.len() {
            let hs = self.holders(facts, k)?;
            if let Some(p) = hs.iter().position(|(h, _)| *h == i) {
                let f = if p == 0 { facts.s(self.stmts[k].f, "body_field")?.unwrap_or("").to_string() } else { hs[p - 1].1.clone() };
                if f == field {
                    out.push(k);
                }
            }
        }
        Ok(out)
    }

    /// The statement of D with this syn.statement id.
    pub fn stmt_of(&self, id: Option<&str>) -> Option<usize> {
        id.and_then(|i| self.by_id.get(i).copied())
    }

    /// The calls in D's own nodes (nested defs, classes and lambdas left out), in source order.
    pub fn calls(&self, facts: &Facts<'a>) -> Result<Vec<&'a Made>, Stop> {
        let mut out = Vec::new();
        for c in facts.of("syn.call") {
            if facts.s(c, "path")? != Some(self.path.as_str()) {
                continue;
            }
            let Some(f) = super::header_read::function_of(facts, facts.s(c, "scope")?)? else { continue };
            if facts.id(f)? == self.d_id {
                out.push(*c);
            }
        }
        out.sort_by_key(|c| facts.i(c, "node").ok().flatten().unwrap_or(0));
        Ok(out)
    }

    /// The method-call join's fact on a call with qualifier class C.
    pub fn join(&self, facts: &Facts<'a>, call_id: &str) -> Result<Option<&'a Made>, Stop> {
        let Some(hc) = &self.hc_id else { return Ok(None) };
        for j in facts.of("stdhttp.method_call_join") {
            if facts.s(j, "call")? == Some(call_id) && facts.s(j, "qualifier_class")? == Some(hc.as_str()) {
                return Ok(Some(*j));
            }
        }
        Ok(None)
    }

    /// The index of the innermost statement of D holding a call.
    pub fn index_of_call(&self, facts: &Facts, c: &Made) -> Result<Option<i64>, Stop> {
        Ok(self.stmt_of(facts.s(c, "statement")?).map(|i| self.stmts[i].index))
    }

    /// The nodes of an `if`'s test: after the If's node and before its first held statement.
    pub fn test_range(&self, facts: &Facts, i: usize) -> Result<(i64, i64), Stop> {
        let node = self.stmts[i].node;
        let mut first = i64::MAX;
        for s in &self.stmts {
            if facts.s(s.f, "owner_statement")? == Some(self.stmts[i].id.as_str()) {
                first = first.min(s.node);
            }
        }
        Ok((node + 1, first))
    }
}

/// The release's error call and the writers: T-WRITERS rows (name, takes_status, via).
pub(super) fn writers(p: &PyInput) -> Result<BTreeMap<String, (bool, String)>, Stop> {
    let bytes = p.tables.get(super::RELEASE_TABLES).ok_or(Stop)?;
    let doc = crate::json::parse_unique(bytes).map_err(|_| Stop)?;
    let Some(Value::Arr(rows)) = doc.get("tables").and_then(|t| t.get("T-WRITERS")).and_then(|t| t.get("rows")) else {
        return Err(Stop);
    };
    let mut out = BTreeMap::new();
    for r in rows {
        let name = r.get("name").and_then(Value::as_str).ok_or(Stop)?.to_string();
        let ts = matches!(r.get("takes_status"), Some(Value::Bool(true)));
        let via = r.get("via").and_then(Value::as_str).ok_or(Stop)?.to_string();
        out.insert(name, (ts, via));
    }
    Ok(out)
}

/// The rows of a table of this list's own release file, by name.
pub(super) fn dispatch_rows(p: &PyInput, table: &str) -> Result<Vec<Value>, Stop> {
    let bytes = p.tables.get(DISPATCH_TABLES).ok_or(Stop)?;
    let doc = crate::json::parse_unique(bytes).map_err(|_| Stop)?;
    match doc.get("tables").and_then(|t| t.get(table)).and_then(|t| t.get("rows")) {
        Some(Value::Arr(a)) => Ok(a.clone()),
        _ => Err(Stop),
    }
}

pub(super) fn py<'a>(given: &Handed<'a>) -> Result<&'a PyInput, Stop> {
    match given.input {
        Input::Py(p) => Ok(p),
        _ => Err(Stop),
    }
}

/// The group's reading of every D, one for each known F11 of kind_word app whose dispatcher_definition is given.
pub(super) fn dispatchers<'a>(facts: &Facts<'a>, given: &Handed) -> Result<Vec<Disp<'a>>, Stop> {
    let mut g_id = None;
    let mut declared_guards: Vec<String> = Vec::new();
    // a declared guard fact not known or with no resolved definition: the guard's place is not read
    let mut guard_unread = false;
    let guards = facts.of("stdhttp.declared_guard");
    for g in guards {
        match (g.status == crate::trunk::step::Status::Known, facts.s(g, "resolved_definition")?) {
            (true, Some(r)) => {
                g_id.get_or_insert(r.to_string());
                if !declared_guards.iter().any(|x| x.as_str() == r) {
                    declared_guards.push(r.to_string());
                }
            }
            _ => guard_unread = true,
        }
    }
    // a gap withholding the declared guard kind tied to no one fact: the declaration's guards were not read
    for g in facts.of(super::gap_kind(facts.kinds)?) {
        if facts.s(g, "withholds_kind")? == Some("stdhttp.declared_guard") && facts.s(g, "withholds_fact")?.is_none() {
            guard_unread = true;
        }
    }
    let mut out = Vec::new();
    for app in facts.of("stdhttp.declared_app") {
        if app.status != crate::trunk::step::Status::Known || facts.s(app, "kind_word")? != Some("app") {
            continue;
        }
        let Some(d_id) = facts.s(app, "dispatcher_definition")? else { continue };
        let Some(d) = facts.by_id("syn.definition", d_id)? else { continue };
        let Some(path) = facts.s(d, "path")? else { continue };
        let c = match facts.s(app, "class_definition")? {
            Some(cid) => facts.by_id("syn.definition", cid)?,
            None => None,
        };
        let hc_id = match c {
            Some(c) => Some(super::handler_class_id(facts, c)?),
            None => None,
        };
        let scope = facts.s(d, "opens")?;
        let mut stmts = Vec::new();
        for s in facts.of("syn.statement") {
            if scope.is_some() && facts.s(s, "scope")? == scope {
                stmts.push(Stmt {
                    f: *s,
                    id: facts.id(s)?,
                    node: facts.i(s, "node")?.unwrap_or(-1),
                    index: 0,
                    class: facts.s(s, "statement_class")?.unwrap_or("").to_string(),
                });
            }
        }
        stmts.sort_by_key(|s| s.node);
        let mut by_id = BTreeMap::new();
        for (k, s) in stmts.iter_mut().enumerate() {
            s.index = k as i64;
            by_id.insert(s.id.clone(), k);
        }
        let app_id = facts.id(app)?;
        let mut var_unread = false;
        for g in super::gaps_of(facts, VAR_UNREAD)? {
            if facts.s(g, "withholds_fact")? == Some(app_id.as_str()) && facts.s(g, "withholds_field")? == Some("var") {
                var_unread = true;
            }
        }
        let var = if var_unread { None } else { facts.s(app, "var")?.map(str::to_string) };
        let mut disp = Disp {
            app: *app,
            app_id,
            d,
            d_id: d_id.to_string(),
            path: path.to_string(),
            c,
            hc_id,
            var,
            var_unread,
            g_id: g_id.clone(),
            declared_guards: declared_guards.clone(),
            stmts,
            by_id,
            guard_calls: Vec::new(),
            guard_index: None,
            index_not_known: false,
            road: None,
            ix: Index::new(facts, path)?,
        };
        if let Some(g) = &disp.g_id {
            for call in disp.calls(facts)? {
                let cid = facts.id(call)?;
                if let Some(j) = disp.join(facts, &cid)? {
                    if j.status == crate::trunk::step::Status::Known
                        && facts.b(j, "resolved")? == Some(true)
                        && facts.s(j, "target")? == Some(g.as_str())
                    {
                        disp.guard_calls.push(call);
                    }
                }
            }
        }
        if let Some(first) = disp.guard_calls.first() {
            disp.guard_index = disp.index_of_call(facts, first)?;
        }
        // The count's rule (1), read from the join's facts and gaps alone: whatever guard calls the join finds,
        // the guard's index is then not known, and nothing is read before it.
        for call in disp.calls(facts)? {
            if not_single(facts, &disp, call)? {
                disp.road = Some("callee-not-single");
                break;
            }
        }
        if disp.road.is_none() {
            disp.road = not_read(facts, given, &disp, guard_unread)?;
        }
        if disp.road.is_some() {
            disp.index_not_known = true;
            disp.guard_calls.clear();
            disp.guard_index = None;
        }
        out.push(disp);
    }
    Ok(out)
}

/// The one road's other causes, in this order, the first found: what of D's reading was not read.
fn not_read(facts: &Facts, given: &Handed, d: &Disp, guard_unread: bool) -> Result<Option<&'static str>, Stop> {
    // (a) the guard's place
    if guard_unread {
        return Ok(Some("guard-not-read"));
    }
    if let Some(first) = d.guard_calls.first() {
        if d.index_of_call(facts, first)?.is_none() {
            return Ok(Some("guard-call-statement-not-found"));
        }
    } else if d.g_id.is_some() {
        // no guard call found: a call on `self.<m>` of two parts whose join fact is absent or not known may be it
        for c in d.calls(facts)? {
            if facts.s(c, "receiver")? == Some("self") && facts.i(c, "parts")? == Some(2) {
                match d.join(facts, &facts.id(c)?)? {
                    Some(j) if j.status == crate::trunk::step::Status::Known => {}
                    _ => return Ok(Some("self-call-not-joined")),
                }
            }
        }
        // and wherever the guard call count's own reading is not known: a call of D's own nodes it does not read,
        // whatever its shape, may be the guard's
        if super::dispatch_counts::guard_count(facts, given, d)?.is_none() {
            return Ok(Some("guard-count-not-known"));
        }
    }
    // (c) VAR
    if d.var_unread {
        return Ok(Some("var-not-read"));
    }
    let Some(v) = d.var.as_deref() else { return Ok(None) };
    let ifs: Vec<usize> = (0..d.stmts.len()).filter(|i| d.stmts[*i].class == "If").collect();
    // (b) a kind a test's form is read from, withheld for D's file or the input
    if !ifs.is_empty() {
        for k in ["pysyn.comparison", "syn.call", "syn.call_argument", "syn.literal", "syn.reference", "pysyn.boolean_operand", "syn.node"] {
            if super::entry_form::half_withholds(facts, d, k)? {
                return Ok(Some("test-kind-withheld"));
            }
        }
    }
    for i in ifs {
        let (lo, hi) = d.test_range(facts, i)?;
        if !reads_var(facts, d, lo, hi, v)? {
            continue;
        }
        // (b) a fact at the test not known
        let at = d.ix.at.range(lo..hi).flat_map(|(_, fs)| fs.iter());
        let ops = d.ix.operands.range(lo..hi).flat_map(|(_, fs)| fs.iter());
        if at.chain(ops).any(|f| f.status != crate::trunk::step::Status::Known) {
            return Ok(Some("test-fact-not-known"));
        }
        // (c) the if's body
        if d.direct(facts, i, "body")?.is_empty() {
            return Ok(Some("if-body-not-read"));
        }
    }
    Ok(None)
}

/// A call on `self.<m>` whose join fact is not known under the join's gap `declared-callee-not-single`.
fn not_single(facts: &Facts, d: &Disp, c: &Made) -> Result<bool, Stop> {
    if facts.s(c, "receiver")? != Some("self") || facts.i(c, "parts")? != Some(2) {
        return Ok(false);
    }
    let Some(j) = d.join(facts, &facts.id(c)?)? else { return Ok(false) };
    if j.status == crate::trunk::step::Status::Known {
        return Ok(false);
    }
    let jid = facts.id(j)?;
    for g in super::gaps_of(facts, "stdhttp.declared_callee_not_single")? {
        if facts.s(g, "withholds_fact")? == Some(jid.as_str()) {
            return Ok(true);
        }
    }
    Ok(false)
}

/// A test's closed form.
#[derive(Clone, Debug, PartialEq, Eq)]
pub(super) enum Form {
    Eq,
    InLiteral,
    Prefix,
    Suffix,
    OrOf,
    AndCommand(String),
    Other,
}

impl Form {
    pub fn word(&self) -> &'static str {
        match self {
            Form::Eq => "eq",
            Form::InLiteral => "in_literal",
            Form::Prefix => "prefix",
            Form::Suffix => "suffix",
            Form::OrOf => "or_of",
            Form::AndCommand(_) => "and_command",
            Form::Other => "other",
        }
    }
}

fn is_name(facts: &Facts, ix: &Index, node: i64, v: &str) -> Result<bool, Stop> {
    match ix.of(node, "syn.reference") {
        Some(r) => Ok(facts.s(r, "form")? == Some("name") && facts.s(r, "context")? == Some("load") && facts.s(r, "dotted")? == Some(v)),
        None => Ok(false),
    }
}

fn str_lit(facts: &Facts, ix: &Index, node: i64) -> Result<bool, Stop> {
    match ix.of(node, "syn.literal") {
        Some(l) => Ok(facts.s(l, "literal_type")? == Some("str") && facts.s(l, "value_str")?.is_some()),
        None => Ok(false),
    }
}

/// An `eq` or `in_literal` test of VAR at a node: its form and its constants' nodes in source order.
fn var_test(facts: &Facts, d: &Disp, node: i64, v: &str) -> Result<Option<(Form, Vec<i64>)>, Stop> {
    let ix = &d.ix;
    let Some(c) = ix.of(node, "pysyn.comparison") else { return Ok(None) };
    if facts.s(c, "test_form")? != Some("compare") || facts.i(c, "operators")? != Some(1) {
        return Ok(None);
    }
    let (Some(l), Some(r)) = (facts.s(c, "left")?, facts.s(c, "right")?) else { return Ok(None) };
    let (Some(ln), Some(rn)) = (super::header_read::node_of_id(facts, &d.path, l)?, super::header_read::node_of_id(facts, &d.path, r)?)
    else {
        return Ok(None);
    };
    if !is_name(facts, ix, ln, v)? {
        return Ok(None);
    }
    match facts.s(c, "first_operator")? {
        Some("Eq") => Ok(if str_lit(facts, ix, rn)? { Some((Form::Eq, vec![rn])) } else { None }),
        Some("In") => {
            let Some(t) = ix.of(rn, "syn.literal") else { return Ok(None) };
            if !matches!(facts.s(t, "literal_type")?, Some("tuple") | Some("list")) {
                return Ok(None);
            }
            let tid = facts.id(t)?;
            let mut els: Vec<(i64, i64)> = Vec::new();
            for e in facts.of("syn.literal") {
                if facts.s(e, "parent")? == Some(tid.as_str()) {
                    els.push((facts.i(e, "index")?.unwrap_or(0), facts.i(e, "node")?.unwrap_or(-1)));
                }
            }
            els.sort();
            let items = facts.i(t, "items")?;
            if els.is_empty() || items != Some(els.len() as i64) {
                return Ok(None);
            }
            for (_, n) in &els {
                if !str_lit(facts, ix, *n)? {
                    return Ok(None);
                }
            }
            Ok(Some((Form::InLiteral, els.into_iter().map(|(_, n)| n).collect())))
        }
        _ => Ok(None),
    }
}

/// `self.command == "<M>"` at a node: M.
fn command_test(facts: &Facts, d: &Disp, node: i64) -> Result<Option<String>, Stop> {
    let ix = &d.ix;
    let Some(c) = ix.of(node, "pysyn.comparison") else { return Ok(None) };
    if facts.s(c, "test_form")? != Some("compare") || facts.i(c, "operators")? != Some(1) || facts.s(c, "first_operator")? != Some("Eq") {
        return Ok(None);
    }
    let (Some(l), Some(r)) = (facts.s(c, "left")?, facts.s(c, "right")?) else { return Ok(None) };
    let (Some(ln), Some(rn)) = (super::header_read::node_of_id(facts, &d.path, l)?, super::header_read::node_of_id(facts, &d.path, r)?)
    else {
        return Ok(None);
    };
    let Some(lr) = ix.of(ln, "syn.reference") else { return Ok(None) };
    if facts.s(lr, "form")? != Some("attribute_chain") || facts.s(lr, "dotted")? != Some("self.command") || facts.s(lr, "context")? != Some("load") {
        return Ok(None);
    }
    if !str_lit(facts, ix, rn)? {
        return Ok(None);
    }
    Ok(ix.of(rn, "syn.literal").map(|lit| facts.s(lit, "value_str")).transpose()?.flatten().map(str::to_string))
}

/// The form of the test at node `t` and the nodes of the constants it compares VAR with.
pub(super) fn test_form(facts: &Facts, d: &Disp, t: i64, v: &str) -> Result<(Form, Vec<i64>), Stop> {
    if let Some(x) = var_test(facts, d, t, v)? {
        return Ok(x);
    }
    let ix = &d.ix;
    if let Some(call) = ix.of(t, "syn.call") {
        let dotted = facts.s(call, "dotted")?;
        let form = if dotted == Some(&format!("{v}.startswith")) {
            Some(Form::Prefix)
        } else if dotted == Some(&format!("{v}.endswith")) {
            Some(Form::Suffix)
        } else {
            None
        };
        if let Some(form) = form {
            if facts.s(call, "callee_form")? == Some("attribute_chain")
                && facts.i(call, "parts")? == Some(2)
                && facts.i(call, "positional")? == Some(1)
                && facts.i(call, "keywords")? == Some(0)
                && !facts.b(call, "has_star")?.unwrap_or(true)
                && !facts.b(call, "has_double_star")?.unwrap_or(true)
            {
                let cid = facts.id(call)?;
                for a in facts.of("syn.call_argument") {
                    if facts.s(a, "call")? == Some(cid.as_str()) && facts.i(a, "position")? == Some(0) {
                        let n = facts.i(a, "node")?.unwrap_or(-1);
                        if str_lit(facts, ix, n)? {
                            return Ok((form, vec![n]));
                        }
                    }
                }
            }
            return Ok((Form::Other, Vec::new()));
        }
    }
    if let Some(c) = ix.of(t, "pysyn.comparison") {
        match facts.s(c, "test_form")? {
            Some("bool_and") => {
                let Some(ops) = ix.bool_operands(facts, t)? else { return Ok((Form::Other, Vec::new())) };
                if ops.len() == 2 {
                    for (a, b) in [(ops[0], ops[1]), (ops[1], ops[0])] {
                        if let (Some((_, lits)), Some(m)) = (var_test(facts, d, a, v)?, command_test(facts, d, b)?) {
                            return Ok((Form::AndCommand(m), lits));
                        }
                    }
                }
            }
            Some("bool_or") => {
                let Some(ops) = ix.bool_operands(facts, t)? else { return Ok((Form::Other, Vec::new())) };
                let mut lits = Vec::new();
                let mut all = true;
                for o in ops {
                    match var_test(facts, d, o, v)? {
                        Some((_, l)) => lits.extend(l),
                        None => all = false,
                    }
                }
                if all {
                    return Ok((Form::OrOf, lits));
                }
            }
            _ => {}
        }
    }
    Ok((Form::Other, Vec::new()))
}

/// What the group says of one F5 before it is written.
pub(super) struct Branch {
    pub stmt: usize,
    pub draft: Draft,
    pub id: String,
    pub form: Form,
    pub lits: Vec<i64>,
    pub test: i64,
    pub pre_guard: bool,
    /// `body_end_form`, None where the body is of neither closed form (its gap).
    pub end_form: Option<&'static str>,
    /// `body_entry_form`'s reading, None where `body_end_form` is null.
    pub entry: Option<super::entry_form::Entry>,
}

/// THE BODY's END, a closed written form of this list's own (F5's `body_end_form`): from the statement classes of the
/// `if`'s body (its `body`, not its `else`) in the order written. A simple statement is of the guard paper's closed
/// list of classes with no body of statements.
pub(super) fn body_end_form(d: &Disp, body: &[usize]) -> Option<&'static str> {
    const SIMPLE: [&str; 16] = [
        "Expr", "Assign", "AugAssign", "AnnAssign", "TypeAlias", "Return", "Delete", "Pass", "Break", "Continue", "Raise", "Global",
        "Nonlocal", "Import", "ImportFrom", "Assert",
    ];
    let classes: Vec<&str> = body.iter().map(|k| d.stmts[*k].class.as_str()).collect();
    if classes.is_empty() || classes.iter().any(|c| !SIMPLE.contains(c)) {
        return None;
    }
    let exit = |c: &&str| matches!(*c, "Return" | "Raise" | "Break" | "Continue");
    let (last, rest) = classes.split_last()?;
    if rest.iter().any(exit) {
        return None;
    }
    match *last {
        "Return" | "Raise" => Some("simple_statements_last_a_return_or_raise"),
        "Break" | "Continue" => None,
        _ => Some("simple_statements_none_an_exit"),
    }
}

/// Whether the test at nodes [lo, hi) reads the name VAR: a load of the name, or of a chain rooted at it.
fn reads_var(facts: &Facts, d: &Disp, lo: i64, hi: i64, v: &str) -> Result<bool, Stop> {
    for (n, _) in d.ix.at.range(lo..hi) {
        if is_name(facts, &d.ix, *n, v)? {
            return Ok(true);
        }
        if let Some(r) = d.ix.of(*n, "syn.reference") {
            if facts.s(r, "root_form")? == Some("name") && facts.s(r, "root")? == Some(v) && facts.s(r, "context")? == Some("load") {
                return Ok(true);
            }
        }
    }
    Ok(false)
}

/// The F5s of one D, in source order; none where the guard's index is not known.
pub(super) fn branches(facts: &Facts, d: &Disp) -> Result<Vec<Branch>, Stop> {
    let Some(v) = d.var.clone() else { return Ok(Vec::new()) };
    if d.index_not_known {
        return Ok(Vec::new());
    }
    let mut out = Vec::new();
    for (i, s) in d.stmts.iter().enumerate() {
        if s.class != "If" {
            continue;
        }
        let (lo, hi) = d.test_range(facts, i)?;
        if !reads_var(facts, d, lo, hi, &v)? {
            continue;
        }
        let pre_guard = d.guard_index.is_some_and(|g| s.index < g);
        let (mut form, mut lits) = test_form(facts, d, lo, &v)?;
        // ADDED AT THE THIRTEENTH SAVE: where VAR's one binding is not shown, a pre-guard F5 is of form other
        if pre_guard && !var_binding_shown(facts, d, &v)? {
            form = Form::Other;
            lits = Vec::new();
        }
        let mut enclosing_try = Value::Null;
        for (h, field) in d.holders(facts, i)? {
            if matches!(d.stmts[h].class.as_str(), "Try" | "TryStar") && field == "body" {
                enclosing_try = str_v(&d.stmts[h].id);
                break;
            }
        }
        let body = d.direct(facts, i, "body")?;
        let Some(last) = body.last() else { continue };
        let end_form = body_end_form(d, &body);
        let entry = match end_form {
            Some("simple_statements_last_a_return_or_raise") => Some(super::entry_form::body_entry(facts, d, i)?),
            // the first word asks the first form: a body read and of the other form is another shape
            Some(_) => Some(super::entry_form::Entry::Failed("body-end-form")),
            None => None,
        };
        let place = Place::of(facts, s.f)?;
        let mut values = place.values();
        values.extend([
            ("function", str_v(&d.d_id)),
            ("index", int(s.index)),
            ("enclosing_try", enclosing_try),
            ("var", str_v(&v)),
            ("test_form", str_v(form.word())),
            ("command", match &form {
                Form::AndCommand(m) => str_v(m),
                _ => Value::Null,
            }),
            ("literals", if form == Form::Other { Value::Null } else { int(lits.len() as i64) }),
            ("body_last", str_v(&d.stmts[*last].id)),
            ("body_end_form", end_form.map_or(Value::Null, str_v)),
            ("body_entry_form", entry.as_ref().and_then(|e| e.word()).map_or(Value::Null, str_v)),
            ("pre_guard", Value::Bool(pre_guard)),
        ]);
        let draft = Draft::known(KIND, values);
        let id = super::draft_id(facts.kinds, &draft)?;
        out.push(Branch { stmt: i, draft, id, form, lits, test: lo, pre_guard, end_form, entry });
    }
    Ok(out)
}

/// Whether VAR's one binding in D is shown (ring 0's N2 (ii)): exactly one binding of the name in D's own scope, a
/// plain one-target `Assign` at D's own level whose value is `<first parameter>.path`, standing before every load of
/// the name in D's own nodes by the one numbering.
pub(super) fn var_binding_shown(facts: &Facts, d: &Disp, v: &str) -> Result<bool, Stop> {
    let scope = facts.s(d.d, "opens")?;
    let mut bs = Vec::new();
    for b in facts.of("syn.binding") {
        if scope.is_some() && facts.s(b, "scope")? == scope && facts.s(b, "name")? == Some(v) {
            bs.push(*b);
        }
    }
    for p in facts.of("syn.parameter") {
        if facts.s(p, "definition")? == Some(d.d_id.as_str()) && facts.s(p, "name")? == Some(v) {
            return Ok(false);
        }
    }
    let [b] = bs.as_slice() else { return Ok(false) };
    if facts.s(b, "construct")? != Some("assign") {
        return Ok(false);
    }
    let Some(si) = d.stmt_of(facts.s(b, "statement")?) else { return Ok(false) };
    let st = d.stmts[si].f;
    if d.stmts[si].class != "Assign"
        || facts.s(st, "owner_definition")? != Some(d.d_id.as_str())
        || facts.s(st, "body_field")? != Some("body")
    {
        return Ok(false);
    }
    // one target, and the value the one-deep `path` attribute of the first parameter, ending where the statement ends
    let mut targets = 0;
    for b2 in facts.of("syn.binding") {
        if facts.s(b2, "statement")? == facts.s(b, "statement")? {
            targets += 1;
        }
    }
    let first = first_param_name(facts, &d.d_id)?;
    let Some(ssp) = span_of(facts, st)? else { return Ok(false) };
    let mut value = false;
    for (n, _) in d.ix.at.range(d.stmts[si].node + 1..) {
        if let Some(r) = d.ix.of(*n, "syn.reference") {
            let Some(rs) = span_of(facts, r)? else { continue };
            if !ssp.holds(&rs) {
                break;
            }
            if facts.s(r, "context")? == Some("load") && (rs.2, rs.3) == (ssp.2, ssp.3) && facts.s(r, "form")? == Some("attribute_chain")
                && facts.i(r, "parts")? == Some(2) && facts.s(r, "last")? == Some("path")
                && first.as_deref().is_some_and(|f| facts.s(r, "root").ok().flatten() == Some(f))
            {
                value = true;
            }
        }
    }
    if targets != 1 || !value {
        return Ok(false);
    }
    // before every use: each load of the name in D's own nodes stands in a statement of greater index
    let bi = d.stmts[si].index;
    for r in facts.of("syn.reference") {
        if facts.s(r, "path")? != Some(d.path.as_str()) || facts.s(r, "context")? != Some("load") || facts.s(r, "root")? != Some(v) {
            continue;
        }
        let Some(f) = super::header_read::function_of(facts, facts.s(r, "scope")?)? else { continue };
        if facts.id(f)? != d.d_id {
            continue;
        }
        let n = facts.i(r, "node")?.unwrap_or(-1);
        let mut idx = None;
        for s in &d.stmts {
            if s.node > n {
                break;
            }
            if span_of(facts, s.f)?.zip(span_of(facts, r)?).is_some_and(|(a, b)| a.holds(&b)) {
                idx = Some(s.index);
            }
        }
        if idx.is_none_or(|i| i <= bi) {
            return Ok(false);
        }
    }
    Ok(true)
}

/// The name of a definition's first parameter.
pub(super) fn first_param_name(facts: &Facts, def_id: &str) -> Result<Option<String>, Stop> {
    for p in facts.of("syn.parameter") {
        if facts.s(p, "definition")? == Some(def_id) && facts.i(p, "index")? == Some(0) {
            return Ok(facts.s(p, "name")?.map(str::to_string));
        }
    }
    Ok(None)
}

pub fn make(given: &Handed) -> Returned {
    let _ = py(given)?;
    let facts = Facts::new(given);
    let mut drafts = Vec::new();
    for d in dispatchers(&facts, given)? {
        for b in branches(&facts, &d)? {
            if b.form == Form::Other {
                drafts.push(gap(
                    facts.kinds,
                    GapOn {
                        construct: TEST_UNREAD,
                        at: d.ix.place(&facts, &d.path, b.test)?,
                        withholds_kind: KIND,
                        withholds_path: str_v(&d.path),
                        withholds_fact: b.id.clone(),
                        withholds_field: Some("literals"),
                        met_by: None,
                        reason: "unread",
                    },
                )?);
            }
            let at = Place::of(&facts, d.stmts[b.stmt].f)?;
            let mut on = |construct: &'static str, field: &'static str, reason: &'static str| -> Result<(), Stop> {
                drafts.push(gap(
                    facts.kinds,
                    GapOn {
                        construct,
                        at: at.clone(),
                        withholds_kind: KIND,
                        withholds_path: str_v(&d.path),
                        withholds_fact: b.id.clone(),
                        withholds_field: Some(field),
                        met_by: None,
                        reason,
                    },
                )?);
                Ok(())
            };
            match &b.entry {
                None => {
                    on(BODY_FORM_OUTSIDE, "body_end_form", "unsupported")?;
                    on(BODY_FORM_OUTSIDE, "body_entry_form", "unsupported")?;
                }
                Some(super::entry_form::Entry::NotTold(_)) => on(super::entry_form::NOT_TOLD, "body_entry_form", "unread")?,
                Some(_) => {}
            }
            drafts.push(b.draft);
        }
    }
    finish(facts.kinds, drafts)
}
