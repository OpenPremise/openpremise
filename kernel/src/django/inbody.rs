//! The in-body test's reading of one view (unit D-d, PAGE-D-d.2): what the view's own first statement and its branch
//! are, as written, each an operand of the per-entry kind (`django.entry_guard`). No maker, no step: derived_read.rs
//! calls it once a view. It OBSERVES and never decides: each operand is a word of a closed list naming a written
//! form, a truth of a written form, or a count; the rule row reads them.
//!
//! THE OPERANDS. `ib_read`: `complete`, or `gap` where the view's file is not read, a gap of the Python half
//! withholds a kind read here over the file (`python_withheld`, every extent but one fact's), a fact read here is not
//! known, the def's own statements are not as many as its `statements` count, or the in-body table is not handed, is
//! of another form, or does not state the pin's release; under `gap` every other operand is null. Where the
//! reading is whole but a parameter of the def, index 0 among them, has a default the Python half does not write as
//! `literal` (`syn.parameter` `has_default` not false and `default_form` other than `literal`, a null form among
//! them), `ib_read` is `default_not_read` and every other operand is as under `complete`: a default is evaluated
//! where the def runs, at import, not at a call, and this reading reads no code such a default runs. A `literal`
//! default (a constant, the Ellipsis among them, a sign over a numeric constant, or a sum or difference of two
//! numeric constants as a complex number) runs no code of the application there; a rest form has no default.
//! `ib_first`: the first statement of the def's own body after at most one leading docstring (an expression statement
//! whose value is one str constant): `no_if` where it is no `if` (or the body is the docstring alone); else the
//! written form of the `if`'s test: `not_is_authenticated` where it is a `not` (the comparison fact's form `not`)
//! whose operand is the attribute chain `request.user.is_authenticated` read whole (a load, rooted at a plain name,
//! three parts); `is_anonymous` where the test is the attribute chain `request.user.is_anonymous` itself; `other`
//! for every other test. `ib_request`: the def's parameter at index 0 is named `request`, of kind positional_only or
//! positional_or_keyword, and `request` is bound exactly once in the def's own scope (that parameter) and declared
//! global or nonlocal nowhere in the file. `ib_orelse`: a statement stands in the `if`'s `orelse` (an `else` or an
//! `elif`). `ib_answer`: the LAST statement of the `if`'s body is one answering form of the table: a `return` of a
//! call, or a `raise` of a name or a call (no cause), its callee a plain name that resolves by its import to the
//! row's `form` (`resolves`), the row's statement kind, every argument read from the row (`args`), and every
//! preceding statement covered by the logging condition. `ib_unlisted`:
//! the statements of the `if`'s body before the last that are no logging statement (`logger_line`); a logger whose
//! name is the text `django` or begins `django.` is the library's, so its line is no logging statement.
//!
//! THE TABLE (`T-DJ-INBODY-ANSWERS.json`, one name in the input's tables): its forms, the argument words, the
//! statuses, the request paths and the logger form are data; no form's name is written here.
//!
//! WHERE A VALUE IS ABSENT: a fact not known, a statement count not told, or a table not read reads `gap`; a
//! comparison fact absent at the test reads `other`; a reference absent at the operand reads `other`; an argument
//! whose literal fact is absent or not known matches no word; a name with no binding count matches no row.

use super::{derived_read, module_scope, python_withheld, str_v, Facts};
use crate::json::{self, Value};
use crate::trunk::step::{self, Made, PyInput, Status, Stop};

/// The in-body table's one name in the input's tables.
pub(super) const INBODY_TABLE: &str = "T-DJ-INBODY-ANSWERS.json";

/// The Python syntax kinds this reading asks of the view's file, each read whole there.
const READ_KINDS: [&str; 15] = [
    "syn.statement",
    "syn.exit",
    "syn.call",
    "syn.call_argument",
    "syn.literal",
    "syn.enclosure",
    "syn.node",
    "syn.binding",
    "syn.binding_count",
    "syn.import",
    "syn.parameter",
    "syn.reference",
    "syn.scope",
    "pysyn.scope_declaration",
    "pysyn.comparison",
];

/// The operands' names, in the kind's declared order.
pub(super) const OPERANDS: [&str; 6] = ["ib_read", "ib_first", "ib_request", "ib_orelse", "ib_answer", "ib_unlisted"];

#[derive(Clone, Copy, PartialEq)]
enum Pos {
    None,
    NoneOrOneText,
    OneText,
    NextPath,
}

#[derive(Clone, Copy, PartialEq)]
enum Kw {
    Text,
    Bool,
    Status,
}

struct Row {
    module: String,
    name: String,
    raise: bool,
    positional: Pos,
    keywords: Vec<(String, Kw)>,
    required: Vec<String>,
}

struct Table {
    rows: Vec<Row>,
    statuses: Vec<i64>,
    path_attributes: Vec<String>,
    path_calls: Vec<String>,
    factory_module: String,
    factory_name: String,
    methods: Vec<String>,
}

fn texts(v: Option<&Value>) -> Option<Vec<String>> {
    let Some(Value::Arr(a)) = v else { return None };
    let mut out = Vec::new();
    for x in a {
        let Value::Str(t) = x else { return None };
        if out.contains(t) {
            return None;
        }
        out.push(t.clone());
    }
    Some(out)
}

fn split(q: &str) -> Option<(String, String)> {
    let (m, n) = q.rsplit_once('.')?;
    if m.is_empty() || n.is_empty() {
        return None;
    }
    Some((m.to_string(), n.to_string()))
}

/// The table; none where it is not handed, is of another form, or does not state the pin's release.
fn table(facts: &Facts, p: &PyInput) -> Result<Option<Table>, Stop> {
    let Value::Str(rel) = derived_read::release(facts)? else { return Ok(None) };
    let Some(bytes) = p.tables.get(INBODY_TABLE) else { return Ok(None) };
    let Ok(Value::Obj(t)) = json::parse_unique(bytes) else { return Ok(None) };
    if !derived_read::states_release(&t, &rel) {
        return Ok(None);
    }
    let Some(Value::Arr(rows)) = json::get(&t, "rows") else { return Ok(None) };
    let mut out = Vec::new();
    for r in rows {
        let Value::Obj(m) = r else { return Ok(None) };
        if m.len() != 5 {
            return Ok(None);
        }
        let Some((module, name)) = json::get(m, "form").and_then(Value::as_str).and_then(split) else { return Ok(None) };
        let raise = match json::get(m, "statement").and_then(Value::as_str) {
            Some("return") => false,
            Some("raise") => true,
            _ => return Ok(None),
        };
        let positional = match json::get(m, "positional").and_then(Value::as_str) {
            Some("none") => Pos::None,
            Some("none_or_one_text") => Pos::NoneOrOneText,
            Some("one_text") => Pos::OneText,
            Some("next_path") => Pos::NextPath,
            _ => return Ok(None),
        };
        let Some(Value::Obj(kws)) = json::get(m, "keywords") else { return Ok(None) };
        let mut keywords = Vec::new();
        for (k, v) in kws {
            let w = match v.as_str() {
                Some("text") => Kw::Text,
                Some("bool") => Kw::Bool,
                Some("status") => Kw::Status,
                _ => return Ok(None),
            };
            keywords.push((k.clone(), w));
        }
        let Some(required) = texts(json::get(m, "required")) else { return Ok(None) };
        if required.iter().any(|q| !keywords.iter().any(|(k, _)| k == q)) {
            return Ok(None);
        }
        if out.iter().any(|x: &Row| x.module == module && x.name == name) {
            return Ok(None);
        }
        out.push(Row { module, name, raise, positional, keywords, required });
    }
    let Some(Value::Arr(st)) = json::get(&t, "statuses") else { return Ok(None) };
    let mut statuses = Vec::new();
    for s in st {
        let Value::Int(x) = s else { return Ok(None) };
        let Ok(x) = x.parse::<i64>() else { return Ok(None) };
        statuses.push(x);
    }
    let Some(Value::Obj(rp)) = json::get(&t, "request_paths") else { return Ok(None) };
    let (Some(path_attributes), Some(path_calls)) = (texts(json::get(rp, "attributes")), texts(json::get(rp, "calls")))
    else {
        return Ok(None);
    };
    let Some(Value::Obj(lg)) = json::get(&t, "logger") else { return Ok(None) };
    let Some((factory_module, factory_name)) = json::get(lg, "factory").and_then(Value::as_str).and_then(split) else {
        return Ok(None);
    };
    let Some(mut methods) = texts(json::get(lg, "methods")) else { return Ok(None) };
    // Earlier profiles lack the condition for handlers and filters returning.
    if json::get(lg, "return_condition").and_then(Value::as_str) != Some(super::LOGGING_RETURNS) {
        methods.clear();
    }
    Ok(Some(Table { rows: out, statuses, path_attributes, path_calls, factory_module, factory_name, methods }))
}

fn known(f: &Made) -> bool {
    matches!(f.status, Status::Known)
}

fn node_id(facts: &Facts, path: &str, node: i64) -> Result<String, Stop> {
    step::fact_id(facts.kinds, "syn.node", &[str_v(path), Value::Int(node.to_string())])
}

/// Matched in-body denial callable/exception and any root URLconf error handler it rests on.
pub(super) struct InbodyAnswer {
    pub local: String,
    pub error_handler: Option<(&'static str, i64)>,
    pub logging_lines: Vec<i64>,
}

/// The in-body operands of one view, and its matched answering form (if any).
/// `file_read` says whether the view's file was read (its outcome accepted).
pub(super) fn read(
    facts: &Facts,
    p: &PyInput,
    path: &str,
    def: Option<&Made>,
    def_id: &str,
    file_read: bool,
    can_assume_logging: bool,
) -> Result<(Vec<(&'static str, Value)>, Option<InbodyAnswer>), Stop> {
    match observe(facts, p, path, def, def_id, file_read, can_assume_logging)? {
        None => Ok((
            vec![
                ("ib_read", str_v("gap")),
                ("ib_first", Value::Null),
                ("ib_request", Value::Null),
                ("ib_orelse", Value::Null),
                ("ib_answer", Value::Null),
                ("ib_unlisted", Value::Null),
            ],
            None,
        )),
        Some(v) => Ok(v),
    }
}

fn observe(
    facts: &Facts,
    p: &PyInput,
    path: &str,
    def: Option<&Made>,
    def_id: &str,
    file_read: bool,
    can_assume_logging: bool,
) -> Result<Option<(Vec<(&'static str, Value)>, Option<InbodyAnswer>)>, Stop> {
    let Some(def) = def else { return Ok(None) };
    if !file_read || !known(def) {
        return Ok(None);
    }
    // A generator function defers its body until iterated, so an in-body test does not run on call.
    if facts.b(def, "is_generator")? != Some(false) {
        return Ok(None);
    }
    let Some(t) = table(facts, p)? else { return Ok(None) };
    let Some(scope) = module_scope(facts, path)? else { return Ok(None) };
    if python_withheld(facts, &READ_KINDS, path, &scope, None, &[])?.is_some() {
        return Ok(None);
    }
    // every fact of a read kind of this file known
    for k in READ_KINDS {
        for f in facts.of(k) {
            let here = if k == "syn.binding_count" {
                facts.s(f, "scope")? == Some(scope.as_str())
            } else {
                facts.s(f, "path")? == Some(path)
            };
            if here && !known(f) {
                return Ok(None);
            }
        }
    }
    // THE REQUEST: parameter 0 named request, positional; bound once in the def's own scope
    let mut request = false;
    for prm in facts.of("syn.parameter") {
        if facts.s(prm, "path")? == Some(path)
            && facts.s(prm, "definition")? == Some(def_id)
            && facts.i(prm, "index")? == Some(0)
            && facts.s(prm, "name")? == Some("request")
            && matches!(facts.s(prm, "parameter_kind")?, Some("positional_only") | Some("positional_or_keyword"))
        {
            request = true;
        }
    }
    if request {
        let mut fscope = Vec::new();
        for s in facts.of("syn.scope") {
            if facts.s(s, "path")? == Some(path) && facts.s(s, "owner")? == Some(def_id) && facts.s(s, "scope_kind")? == Some("function") {
                fscope.push(facts.id(s)?);
            }
        }
        let [fs] = fscope.as_slice() else { return Ok(None) };
        let mut binds = 0;
        for b in facts.of("syn.binding") {
            if facts.s(b, "path")? == Some(path) && facts.s(b, "name")? == Some("request") && facts.s(b, "scope")? == Some(fs.as_str()) {
                binds += 1;
            }
        }
        request = binds == 1 && declared_nowhere(facts, path, "request")?;
    }
    // THE PARAMETERS' DEFAULTS: a parameter, the first among them, with a default not written as `literal`
    let mut read = "complete";
    for prm in facts.of("syn.parameter") {
        if facts.s(prm, "path")? == Some(path)
            && facts.s(prm, "definition")? == Some(def_id)
            && facts.b(prm, "has_default")? != Some(false)
            && facts.s(prm, "default_form")? != Some("literal")
        {
            read = "default_not_read";
        }
    }
    // THE DEF's OWN STATEMENTS, as many as its count
    let own = owned(facts, path, Some(def_id), None, "body")?;
    if facts.i(def, "statements")? != Some(own.len() as i64) {
        return Ok(None);
    }
    let mut start = 0;
    if let Some(s0) = own.first() {
        if docstring(facts, path, s0)? {
            start = 1;
        }
    }
    let first = match own.get(start) {
        Some(s) if facts.s(s, "statement_class")? == Some("If") => *s,
        _ => {
            return Ok(Some((
                vec![
                    ("ib_read", str_v(read)),
                    ("ib_first", str_v("no_if")),
                    ("ib_request", Value::Bool(request)),
                    ("ib_orelse", Value::Null),
                    ("ib_answer", Value::Null),
                    ("ib_unlisted", Value::Null),
                ],
                None,
            )))
        }
    };
    let first_id = facts.id(first)?;
    let orelse = !owned(facts, path, None, Some(&first_id), "orelse")?.is_empty();
    let branch = owned(facts, path, None, Some(&first_id), "body")?;
    let word = test(facts, path, first)?;
    let Some((last, before)) = branch.split_last() else { return Ok(None) };
    let mut answer_local = answering(facts, p, path, &scope, def_id, &t, last)?;
    let answer = answer_local.is_some();
    let mut unlisted = 0usize;
    let can_assume_logging = can_assume_logging
        && answer
        && read == "complete"
        && request
        && !orelse
        && matches!(word, "not_is_authenticated" | "is_anonymous");
    let mut logging_lines = Vec::new();
    for s in before {
        if can_assume_logging && logger_line(facts, p, path, &scope, &t, s)? {
            if let Some(line @ 1..) = facts.i(s, "line")? {
                logging_lines.push(line);
                continue;
            }
        }
        unlisted += 1;
    }
    if unlisted != 0 {
        // No caller may use the terminal statement as a reached denial.
        answer_local = None;
    } else if let Some(a) = &mut answer_local {
        a.logging_lines = logging_lines;
    }
    Ok(Some((
        vec![
            ("ib_read", str_v(read)),
            ("ib_first", str_v(word)),
            ("ib_request", Value::Bool(request)),
            ("ib_orelse", Value::Bool(orelse)),
            ("ib_answer", Value::Bool(answer_local.is_some())),
            ("ib_unlisted", Value::Int(unlisted.to_string())),
        ],
        answer_local,
    )))
}

/// The statements owned by a definition (no owner statement) or by a statement, in one body field, by index.
fn owned<'a>(
    facts: &Facts<'a>,
    path: &str,
    def_id: Option<&str>,
    st_id: Option<&str>,
    field: &str,
) -> Result<Vec<&'a Made>, Stop> {
    let mut out: Vec<(i64, &Made)> = Vec::new();
    for s in facts.of("syn.statement") {
        if facts.s(s, "path")? != Some(path) || facts.s(s, "body_field")? != Some(field) {
            continue;
        }
        let ok = match (def_id, st_id) {
            (Some(d), None) => facts.s(s, "owner_definition")? == Some(d) && matches!(facts.v(s, "owner_statement")?, Value::Null),
            (None, Some(o)) => facts.s(s, "owner_statement")? == Some(o),
            _ => false,
        };
        if ok {
            out.push((facts.i(s, "index")?.ok_or(Stop)?, *s));
        }
    }
    out.sort_by_key(|(i, _)| *i);
    Ok(out.into_iter().map(|(_, s)| s).collect())
}

/// The literals with no parent display that are a statement's direct value (role value, distance 1).
fn direct_literals<'a>(facts: &Facts<'a>, path: &str, st: &Made, class: &str) -> Result<Vec<&'a Made>, Stop> {
    let Some(sn) = facts.i(st, "node")? else { return Ok(vec![]) };
    let sid = node_id(facts, path, sn)?;
    let mut out = Vec::new();
    for l in facts.of("syn.literal") {
        if facts.s(l, "path")? != Some(path) || !matches!(facts.v(l, "parent")?, Value::Null) {
            continue;
        }
        let Some(ln) = facts.i(l, "node")? else { continue };
        for e in facts.at("syn.enclosure", path, ln)? {
            if facts.s(e, "ancestor")? == Some(sid.as_str())
                && facts.s(e, "role")? == Some("value")
                && facts.s(e, "ancestor_class")? == Some(class)
                && facts.i(e, "distance")? == Some(1)
            {
                out.push(*l);
            }
        }
    }
    Ok(out)
}

/// An expression statement whose value is one str constant.
fn docstring(facts: &Facts, path: &str, st: &Made) -> Result<bool, Stop> {
    if facts.s(st, "statement_class")? != Some("Expr") {
        return Ok(false);
    }
    let ls = direct_literals(facts, path, st, "Expr")?;
    Ok(match ls.as_slice() {
        [l] => facts.s(l, "literal_type")? == Some("str"),
        _ => false,
    })
}

/// The written form of the `if`'s test.
fn test(facts: &Facts, path: &str, st: &Made) -> Result<&'static str, Stop> {
    let Some(sn) = facts.i(st, "node")? else { return Ok("other") };
    let sid = node_id(facts, path, sn)?;
    let mut found = Vec::new();
    for c in facts.of("pysyn.comparison") {
        if facts.s(c, "path")? != Some(path) {
            continue;
        }
        let Some(cn) = facts.i(c, "node")? else { continue };
        for e in facts.at("syn.enclosure", path, cn)? {
            if facts.s(e, "ancestor")? == Some(sid.as_str()) && facts.s(e, "role")? == Some("test") && facts.i(e, "distance")? == Some(1) {
                found.push((*c, cn));
            }
        }
    }
    let [(c, cn)] = found.as_slice() else { return Ok("other") };
    let chain = |n: i64, want: &str| -> Result<bool, Stop> {
        let Some(r) = facts.one_at("syn.reference", path, n)? else { return Ok(false) };
        Ok(facts.s(r, "form")? == Some("attribute_chain")
            && facts.s(r, "root_form")? == Some("name")
            && facts.s(r, "context")? == Some("load")
            && facts.i(r, "parts")? == Some(3)
            && facts.s(r, "dotted")? == Some(want))
    };
    match facts.s(c, "test_form")? {
        Some("not") => {
            let Some(left) = facts.s(c, "left")? else { return Ok("other") };
            let Some(ln) = facts.by_id("syn.node", left)? else { return Ok("other") };
            let Some(n) = facts.i(ln, "node")? else { return Ok("other") };
            Ok(if chain(n, "request.user.is_authenticated")? { "not_is_authenticated" } else { "other" })
        }
        Some("attribute_chain") => Ok(if chain(*cn, "request.user.is_anonymous")? { "is_anonymous" } else { "other" }),
        _ => Ok("other"),
    }
}

/// No pysyn.scope_declaration of the name in the file.
fn declared_nowhere(facts: &Facts, path: &str, name: &str) -> Result<bool, Stop> {
    for d in facts.of("pysyn.scope_declaration") {
        if facts.s(d, "path")? == Some(path) && facts.s(d, "name")? == Some(name) {
            return Ok(false);
        }
    }
    Ok(true)
}

/// No star import anywhere in the file.
fn no_star(facts: &Facts, path: &str) -> Result<bool, Stop> {
    for i in facts.of("syn.import") {
        if facts.s(i, "path")? == Some(path) && facts.s(i, "form")? == Some("star") {
            return Ok(false);
        }
    }
    Ok(true)
}

/// The one syn.binding of a name in the whole file, where its module-scope binding count is 1 and no other binding
/// of the name stands in any scope of the file; it is at the module scope, of the construct given.
fn bound_once<'a>(facts: &Facts<'a>, path: &str, scope: &str, name: &str, construct: &str) -> Result<Option<&'a Made>, Stop> {
    let mut counted = false;
    for c in facts.of("syn.binding_count") {
        if facts.s(c, "scope")? == Some(scope) && facts.s(c, "name")? == Some(name) {
            if facts.i(c, "count")? != Some(1) {
                return Ok(None);
            }
            counted = true;
        }
    }
    if !counted || !declared_nowhere(facts, path, name)? || !no_star(facts, path)? {
        return Ok(None);
    }
    let mut binds = Vec::new();
    for b in facts.of("syn.binding") {
        if facts.s(b, "path")? == Some(path) && facts.s(b, "name")? == Some(name) {
            binds.push(*b);
        }
    }
    let [b] = binds.as_slice() else { return Ok(None) };
    if facts.s(b, "scope")? != Some(scope) || facts.s(b, "construct")? != Some(construct) {
        return Ok(None);
    }
    let Some(sid) = facts.s(b, "statement")? else { return Ok(None) };
    let Some(st) = facts.by_id("syn.statement", sid)? else { return Ok(None) };
    Ok(if super::in_module_body(facts, st)? { Some(*b) } else { None })
}

/// Whether a plain name resolves by its one import to library module M's name N: bound exactly once in the file, by a
/// from-import at the module scope `from M import N` or `from M import N as name`, level 0, nowhere else, and M (or
/// any enclosing package prefix) is not shadowed by a file in the input.
fn resolves(facts: &Facts, p: &PyInput, path: &str, scope: &str, local: &str, module: &str, name: &str) -> Result<bool, Stop> {
    if super::library_shadowed_hard(facts, p, module)? {
        return Ok(false);
    }
    let Some(b) = bound_once(facts, path, scope, local, "import_from")? else { return Ok(false) };
    let Some(bn) = facts.i(b, "node")? else { return Ok(false) };
    let Some(imp) = facts.one_at("syn.import", path, bn)? else { return Ok(false) };
    Ok(matches!(facts.s(imp, "form")?, Some("from_import") | Some("from_import_as"))
        && facts.s(imp, "module")? == Some(module)
        && facts.i(imp, "level")? == Some(0)
        && facts.s(imp, "imported")? == Some(name)
        && facts.s(imp, "local")? == Some(local))
}

/// The one call that is a statement's direct value (role value or exc, distance 1), and the count of every call the
/// statement holds.
fn statement_call<'a>(facts: &Facts<'a>, path: &str, st: &Made, roles: &[&str]) -> Result<(Option<&'a Made>, usize), Stop> {
    let st_id = facts.id(st)?;
    let Some(sn) = facts.i(st, "node")? else { return Ok((None, 0)) };
    let sid = node_id(facts, path, sn)?;
    let (mut direct, mut all) = (Vec::new(), 0usize);
    for c in facts.of("syn.call") {
        if facts.s(c, "path")? != Some(path) || facts.s(c, "statement")? != Some(st_id.as_str()) {
            continue;
        }
        all += 1;
        let Some(cn) = facts.i(c, "node")? else { continue };
        for e in facts.at("syn.enclosure", path, cn)? {
            if facts.s(e, "ancestor")? == Some(sid.as_str())
                && facts.s(e, "role")?.is_some_and(|r| roles.contains(&r))
                && facts.i(e, "distance")? == Some(1)
            {
                direct.push(*c);
            }
        }
    }
    Ok((if direct.len() == 1 { Some(direct[0]) } else { None }, all))
}

fn arguments<'a>(facts: &Facts<'a>, path: &str, call: &Made) -> Result<Vec<&'a Made>, Stop> {
    let cid = facts.id(call)?;
    let mut out = Vec::new();
    for a in facts.of("syn.call_argument") {
        if facts.s(a, "path")? == Some(path) && facts.s(a, "call")? == Some(cid.as_str()) {
            out.push(*a);
        }
    }
    Ok(out)
}

fn literal_of<'a>(facts: &Facts<'a>, a: &Made) -> Result<Option<&'a Made>, Stop> {
    if facts.s(a, "form")? != Some("literal") {
        return Ok(None);
    }
    let Some(lid) = facts.s(a, "literal")? else { return Ok(None) };
    let Some(l) = facts.by_id("syn.literal", lid)? else { return Ok(None) };
    Ok(if known(l) { Some(l) } else { None })
}

fn is_text(facts: &Facts, a: &Made) -> Result<bool, Stop> {
    Ok(match literal_of(facts, a)? {
        Some(l) => facts.s(l, "literal_type")? == Some("str") && facts.s(l, "value_str")?.is_some(),
        None => false,
    })
}

fn kw_ok(facts: &Facts, t: &Table, a: &Made, w: Kw) -> Result<bool, Stop> {
    Ok(match w {
        Kw::Text => is_text(facts, a)?,
        Kw::Bool => match literal_of(facts, a)? {
            Some(l) => facts.s(l, "literal_type")? == Some("bool") && facts.b(l, "value_bool")?.is_some(),
            None => false,
        },
        Kw::Status => match literal_of(facts, a)? {
            Some(l) => {
                facts.s(l, "literal_type")? == Some("int")
                    && facts.s(l, "sign_written")? == Some("none")
                    && facts.i(l, "value_int")?.is_some_and(|v| t.statuses.contains(&v))
            }
            None => false,
        },
    })
}

fn next_path(facts: &Facts, path: &str, t: &Table, a: &Made) -> Result<bool, Stop> {
    if is_text(facts, a)? {
        return Ok(true);
    }
    match facts.s(a, "form")? {
        Some("attribute_chain") => Ok(facts.s(a, "root")? == Some("request")
            && facts.s(a, "dotted")?.is_some_and(|d| t.path_attributes.iter().any(|x| x == d))),
        Some("call") => {
            let Some(n) = facts.i(a, "node")? else { return Ok(false) };
            let Some(c) = facts.one_at("syn.call", path, n)? else { return Ok(false) };
            Ok(facts.s(c, "callee_form")? == Some("attribute_chain")
                && facts.s(c, "root")? == Some("request")
                && facts.i(c, "positional")? == Some(0)
                && facts.i(c, "keywords")? == Some(0)
                && facts.b(c, "has_star")? == Some(false)
                && facts.b(c, "has_double_star")? == Some(false)
                && facts.s(c, "dotted")?.is_some_and(|d| t.path_calls.iter().any(|x| x == d)))
        }
        _ => Ok(false),
    }
}

/// Every argument of the call read from the row.
fn args(facts: &Facts, path: &str, t: &Table, row: &Row, call: &Made) -> Result<bool, Stop> {
    if facts.b(call, "has_star")? != Some(false) || facts.b(call, "has_double_star")? != Some(false) {
        return Ok(false);
    }
    let all = arguments(facts, path, call)?;
    let (mut pos, mut seen): (Vec<&Made>, Vec<String>) = (Vec::new(), Vec::new());
    for a in &all {
        if facts.b(a, "is_star")? != Some(false) || facts.b(a, "is_double_star")? != Some(false) {
            return Ok(false);
        }
        match facts.s(a, "keyword")? {
            None => pos.push(*a),
            Some(k) => {
                let Some((_, w)) = row.keywords.iter().find(|(n, _)| n == k) else { return Ok(false) };
                if seen.iter().any(|s| s == k) || !kw_ok(facts, t, a, *w)? {
                    return Ok(false);
                }
                seen.push(k.to_string());
            }
        }
    }
    if facts.i(call, "positional")? != Some(pos.len() as i64) || facts.i(call, "keywords")? != Some(seen.len() as i64) {
        return Ok(false);
    }
    if row.required.iter().any(|r| !seen.contains(r)) {
        return Ok(false);
    }
    Ok(match (row.positional, pos.as_slice()) {
        (Pos::None, []) => true,
        (Pos::NoneOrOneText, []) => true,
        (Pos::NoneOrOneText, [a]) | (Pos::OneText, [a]) => facts.i(a, "position")? == Some(0) && is_text(facts, a)?,
        (Pos::NextPath, [a]) => facts.i(a, "position")? == Some(0) && next_path(facts, path, t, a)?,
        _ => false,
    })
}

/// Root URLconf error handler that a raised in-body denial rests on:
/// `PermissionDenied` -> `handler403` (403); `Http404` -> `handler404` (404); redirects/responses -> none.
fn row_error_handler(row: &Row) -> Option<(&'static str, i64)> {
    if !row.raise {
        return None;
    }
    match (row.module.as_str(), row.name.as_str()) {
        ("django.core.exceptions", "PermissionDenied") => Some(("handler403", 403)),
        ("django.http", "Http404") => Some(("handler404", 404)),
        _ => None,
    }
}

/// Read one concrete path through a role check using the release-selected
/// denial constructors. Unknown calls can perform work or terminate early.
pub(super) fn role_path_end(
    facts: &Facts,
    p: &PyInput,
    path: &str,
    def: &Made,
    stmts: &[&Made],
) -> Result<crate::guard_dominance::Outcome, Stop> {
    use crate::guard_dominance::Outcome;
    // The ordinary synchronous dispatch must actually execute this body.
    if facts.b(def, "is_async")? != Some(false) || facts.b(def, "is_generator")? != Some(false) {
        return Ok(Outcome::Unread);
    }
    let Some(scope) = module_scope(facts, path)? else { return Ok(Outcome::Unread) };
    let Some(t) = table(facts, p)? else { return Ok(Outcome::Unread) };
    let def_id = facts.id(def)?;
    for st in stmts {
        if !known(st) {
            return Ok(Outcome::Unread);
        }
        if answering(facts, p, path, &scope, &def_id, &t, st)?.is_some() {
            return Ok(Outcome::Denied);
        }
        if facts.s(st, "statement_class")? == Some("Pass") || logger_line(facts, p, path, &scope, &t, st)? {
            continue;
        }
        if facts.s(st, "statement_class")? == Some("Return") {
            let (call, count) = statement_call(facts, path, st, &["value"])?;
            if let Some(call) = call
                && count == 1
                && facts.s(call, "callee_form")? == Some("name")
                && facts.b(call, "has_star")? == Some(false)
                && facts.b(call, "has_double_star")? == Some(false)
                && let Some(local) = facts.s(call, "dotted")?
                && resolves(facts, p, path, &scope, local, "django.http", "HttpResponse")?
            {
                for parameter in facts.of("syn.parameter") {
                    if facts.s(parameter, "definition")? == Some(def_id.as_str()) && facts.s(parameter, "name")? == Some(local) {
                        return Ok(Outcome::Unread);
                    }
                }
                let args = arguments(facts, path, call)?;
                if args.is_empty()
                    || (args.len() == 1 && facts.s(args[0], "keyword")?.is_none() && is_text(facts, args[0])?)
                {
                    return Ok(Outcome::Reaches);
                }
            }
        }
        return Ok(Outcome::Unread);
    }
    Ok(Outcome::Unread)
}

/// The matched answering form of the statement, where it matches a row of the table; none otherwise.
fn answering(facts: &Facts, p: &PyInput, path: &str, scope: &str, def_id: &str, t: &Table, st: &Made) -> Result<Option<InbodyAnswer>, Stop> {
    let raise = match facts.s(st, "statement_class")? {
        Some("Return") => false,
        Some("Raise") => true,
        _ => return Ok(None),
    };
    let st_id = facts.id(st)?;
    let mut exits = Vec::new();
    for x in facts.of("syn.exit") {
        if facts.s(x, "path")? == Some(path) && facts.s(x, "statement")? == Some(st_id.as_str()) {
            exits.push(*x);
        }
    }
    let [x] = exits.as_slice() else { return Ok(None) };
    let want = if raise { "raise" } else { "return" };
    if facts.s(x, "exit_kind")? != Some(want) {
        return Ok(None);
    }
    let shadowed = |local: &str| -> Result<bool, Stop> {
        for prm in facts.of("syn.parameter") {
            if facts.s(prm, "path")? == Some(path) && facts.s(prm, "definition")? == Some(def_id) && facts.s(prm, "name")? == Some(local) {
                return Ok(true);
            }
        }
        Ok(false)
    };
    match facts.s(x, "value_form")? {
        Some("name") if raise => {
            if facts.i(x, "parts")? != Some(1) {
                return Ok(None);
            }
            let Some(local) = facts.s(x, "dotted")? else { return Ok(None) };
            if shadowed(local)? {
                return Ok(None);
            }
            for row in t.rows.iter().filter(|r| r.raise) {
                if matches!(row.positional, Pos::None | Pos::NoneOrOneText)
                    && row.required.is_empty()
                    && resolves(facts, p, path, scope, local, &row.module, &row.name)?
                {
                    return Ok(Some(InbodyAnswer {
                        local: local.to_string(),
                        error_handler: row_error_handler(row),
                        logging_lines: Vec::new(),
                    }));
                }
            }
            Ok(None)
        }
        Some("call") => {
            let (call, all) = statement_call(facts, path, st, &[if raise { "exc" } else { "value" }])?;
            let Some(call) = call else { return Ok(None) };
            // the call and, for next_path, the one request call it may hold: no other call in the statement
            if all > 2 {
                return Ok(None);
            }
            if facts.s(call, "callee_form")? != Some("name") || facts.i(call, "parts")? != Some(1) {
                return Ok(None);
            }
            let Some(local) = facts.s(call, "dotted")? else { return Ok(None) };
            if shadowed(local)? {
                return Ok(None);
            }
            for row in t.rows.iter().filter(|r| r.raise == raise) {
                if resolves(facts, p, path, scope, local, &row.module, &row.name)? {
                    let ok = args(facts, path, t, row, call)?;
                    // a second call in the statement is read only as the argument of the next_path row
                    let extra_ok = all == 1 || row.positional == Pos::NextPath;
                    return Ok(if ok && extra_ok {
                        Some(InbodyAnswer {
                            local: local.to_string(),
                            error_handler: row_error_handler(row),
                            logging_lines: Vec::new(),
                        })
                    } else {
                        None
                    });
                }
            }
            Ok(None)
        }
        _ => Ok(None),
    }
}

/// The call must bind one literal message without evaluating an application expression or
/// formatting arguments. Its configured handlers returning remains a separate condition.
fn logger_line(
    facts: &Facts,
    p: &PyInput,
    path: &str,
    scope: &str,
    t: &Table,
    st: &Made,
) -> Result<bool, Stop> {
    if facts.s(st, "statement_class")? != Some("Expr") {
        return Ok(false);
    }
    let (call, all) = statement_call(facts, path, st, &["value"])?;
    let Some(call) = call else { return Ok(false) };
    if all != 1
        || facts.s(call, "callee_form")? != Some("attribute_chain")
        || facts.i(call, "parts")? != Some(2)
        || facts.i(call, "positional")? != Some(1)
        || facts.i(call, "keywords")? != Some(0)
        || facts.b(call, "has_star")? != Some(false)
        || facts.b(call, "has_double_star")? != Some(false)
        || !facts.s(call, "last")?.is_some_and(|m| t.methods.iter().any(|x| x == m))
    {
        return Ok(false);
    }
    let args = arguments(facts, path, call)?;
    let [message] = args.as_slice() else { return Ok(false) };
    if facts.i(message, "position")? != Some(0)
        || facts.s(message, "keyword")?.is_some()
        || !is_text(facts, message)?
    {
        return Ok(false);
    }
    let Some(n) = facts.s(call, "root")? else { return Ok(false) };
    logger_bound(facts, p, path, scope, t, n)
}

/// Follow uses of the logger binding in its file. An explicit method replacement,
/// handler setup, or escape of the object leaves no stock-call witness at this site.
fn logger_uses(facts: &Facts, path: &str, t: &Table, name: &str, binding: &Made) -> Result<bool, Stop> {
    let Some(target) = facts.i(binding, "node")? else { return Ok(false) };
    for &r in facts.of("syn.reference") {
        if facts.s(r, "path")? != Some(path) || facts.s(r, "root")? != Some(name) {
            continue;
        }
        let Some(role) = facts.s(r, "parent_role")? else { return Ok(false) };
        let Some(parent) = facts.by_id("syn.enclosure", role)? else { return Ok(false) };
        let enclosing = (facts.s(parent, "ancestor_class")?, facts.s(parent, "role")?);
        let parts = facts.i(r, "parts")?;
        let allowed = match (facts.s(r, "context")?, parts, enclosing) {
            (Some("store"), Some(1), (Some("Assign"), Some("targets"))) => facts.i(r, "node")? == Some(target),
            (Some("load"), Some(2), (Some("Call"), Some("func"))) =>
                facts.s(r, "last")?.is_some_and(|m| t.methods.iter().any(|method| method == m)),
            _ => false,
        };
        if !allowed {
            return Ok(false);
        }
    }
    Ok(true)
}

fn logger_bound(
    facts: &Facts,
    p: &PyInput,
    path: &str,
    scope: &str,
    t: &Table,
    n: &str,
) -> Result<bool, Stop> {
    let shadow = super::module_in_repo(facts, p, &t.factory_module)?;
    if shadow == super::RepoShadow::UnderRoots
        || (shadow == super::RepoShadow::OutsideRoots && t.factory_module != "logging")
    {
        return Ok(false);
    }
    let Some(b) = bound_once(facts, path, scope, n, "assign")? else { return Ok(false) };
    if !logger_uses(facts, path, t, n, b)? {
        return Ok(false);
    }
    let Some(sid) = facts.s(b, "statement")? else { return Ok(false) };
    let Some(st) = facts.by_id("syn.statement", sid)? else { return Ok(false) };
    if facts.s(st, "statement_class")? != Some("Assign") {
        return Ok(false);
    }
    let (call, all) = statement_call(facts, path, st, &["value"])?;
    let Some(call) = call else { return Ok(false) };
    let dotted = format!("{}.{}", t.factory_module, t.factory_name);
    if all != 1
        || facts.s(call, "callee_form")? != Some("attribute_chain")
        || facts.i(call, "parts")? != Some(2)
        || facts.s(call, "root")? != Some(t.factory_module.as_str())
        || facts.s(call, "dotted")? != Some(dotted.as_str())
        || facts.i(call, "positional")? != Some(1)
        || facts.i(call, "keywords")? != Some(0)
        || facts.b(call, "has_star")? != Some(false)
        || facts.b(call, "has_double_star")? != Some(false)
    {
        return Ok(false);
    }
    let args = arguments(facts, path, call)?;
    let [a] = args.as_slice() else { return Ok(false) };
    let arg_ok = project_logger_text(facts, a)?
        || (facts.s(a, "form")? == Some("name")
            && facts.s(a, "dotted")? == Some("__name__")
            && bound_nowhere(facts, path, "__name__")?);
    if !arg_ok {
        return Ok(false);
    }
    // the factory's module: `import <module>` once
    let Some(mb) = bound_once(facts, path, scope, &t.factory_module, "import")? else { return Ok(false) };
    let Some(mn) = facts.i(mb, "node")? else { return Ok(false) };
    let Some(imp) = facts.one_at("syn.import", path, mn)? else { return Ok(false) };
    let Some(import_id) = facts.s(mb, "statement")? else { return Ok(false) };
    let Some(import_st) = facts.by_id("syn.statement", import_id)? else { return Ok(false) };
    if !matches!((facts.i(import_st, "index")?, facts.i(st, "index")?), (Some(i), Some(j)) if i < j) {
        return Ok(false);
    }
    if facts.s(imp, "form")? != Some("import")
        || facts.s(imp, "module")? != Some(t.factory_module.as_str())
        || facts.s(imp, "local")? != Some(t.factory_module.as_str())
    {
        return Ok(false);
    }
    if shadow == super::RepoShadow::None {
        return Ok(true);
    }
    let whole = facts.import_inventory()?.whole;
    let mut external = false;
    for &target in facts.of("syn.import_target") {
        if facts.s(target, "site_path")? != Some(path) || facts.i(target, "node")? != Some(mn) {
            continue;
        }
        if external {
            return Ok(false);
        }
        if target.status == Status::Known {
            if facts.b(target, "outside_input")? != Some(true)
                || facts.s(target, "module")? != Some("logging")
            {
                return Ok(false);
            }
            external = true;
            continue;
        }
        if !whole {
            return Ok(false);
        }
        let Ok(target_id) = facts.id(target) else {
            return Ok(false);
        };
        let mut saw_outside_gap = false;
        for &g in facts.of("syn.gap") {
            if facts.s(g, "withholds_kind")? != Some("syn.import_target")
                || facts.s(g, "extent")? != Some("fact")
                || facts.s(g, "withholds_fact")? != Some(target_id.as_str())
            {
                continue;
            }
            if !matches!(
                facts.s(g, "construct")?,
                Some("pysyn.module_below_top" | "pysyn.import_of_unread_file_of_input")
            ) {
                return Ok(false);
            }
            saw_outside_gap = true;
        }
        if !saw_outside_gap {
            return Ok(false);
        }
        external = true;
    }
    Ok(external)
}

/// The library's own logger name: the logger premise speaks of a logger whose name is not it or a dotted child of it.
const LIBRARY_LOGGER: &str = "django";

/// A text literal that names a logger of the project's own: neither the library's logger name nor one beginning with
/// it and a point. A text that is either is no logging line's name (the line then counts as unlisted).
fn project_logger_text(facts: &Facts, a: &Made) -> Result<bool, Stop> {
    if !is_text(facts, a)? {
        return Ok(false);
    }
    let Some(l) = literal_of(facts, a)? else { return Ok(false) };
    let Some(v) = facts.s(l, "value_str")? else { return Ok(false) };
    Ok(v != LIBRARY_LOGGER && !v.strip_prefix(LIBRARY_LOGGER).is_some_and(|rest| rest.starts_with('.')))
}

fn bound_nowhere(facts: &Facts, path: &str, name: &str) -> Result<bool, Stop> {
    for b in facts.of("syn.binding") {
        if facts.s(b, "path")? == Some(path) && facts.s(b, "name")? == Some(name) {
            return Ok(false);
        }
    }
    declared_nowhere(facts, path, name)
}
