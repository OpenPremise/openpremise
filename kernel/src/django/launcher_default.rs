//! django.launcher_default: one fact for each call, anywhere in a launcher file, of exactly the form
//! `os.environ.setdefault("DJANGO_SETTINGS_MODULE", v)`: the callee written so (syn.call, an attribute chain of three
//! parts); the file binding `os` once, by a module-scope `import os`, and in no other way (syn.binding,
//! syn.binding_count, syn.import), and, where the trunk's link reading stands at the callee's root (syn.binding_site),
//! that reading naming the same binding; exactly two positional arguments, no keyword and no star (syn.call,
//! syn.call_argument); the first argument the str constant `DJANGO_SETTINGS_MODULE` (syn.literal). A launcher file
//! is manage.py, wsgi.py or asgi.py at the repository root or under a declared application root. The place is the call's;
//! `module_level` whether the call is the whole of an expression statement that is an element of the module's body;
//! `value_str` the second argument where it is a str constant, and otherwise null with one gap
//! django.launcher_default_computed at the fact, field value_str.
//!
//! THE FILE'S OUTCOME FIRST: a launcher file whose syn.file_outcome carries a word other than `accepted` was not read;
//! no call of it is read and no fact and no gap of this group is written for it (the list's open item of a refused
//! launcher, built as the list proposes; the trunk's own gaps for the file stand). Stops: those of the folder.

use super::{Draft, Facts, Gap, bare_gap, finish, gap, int, str_v};
use crate::json::Value;
use crate::trunk::step::{Handed, Made, PyInput, Returned, Status, Stop};

pub const KIND: &str = "django.launcher_default";

/// The construct of a default that is not a str constant.
const COMPUTED: &str = "django.launcher_default_computed";

/// The launcher files' base names and their words.
const LAUNCHERS: &[(&str, &str)] = &[("manage.py", "manage"), ("wsgi.py", "wsgi"), ("asgi.py", "asgi")];

/// The step.
pub fn make(given: &Handed) -> Returned {
    let p = super::input(given)?;
    let facts = Facts::new(given);
    let roots = super::roots(p);
    let mut out = Vec::new();
    for o in facts.of("syn.file_outcome") {
        let Some(path) = facts.s(o, "path")? else { continue };
        if path.contains('/') && !super::under_root(&roots, path) {
            continue;
        }
        let base = path.rsplit('/').next().unwrap_or(path);
        let Some((_, word)) = LAUNCHERS.iter().find(|(b, _)| *b == base) else { continue };
        // the file's outcome before its silence: a file not read gives nothing here
        if facts.s(o, "outcome")? != Some(super::ACCEPTED) {
            continue;
        }
        let Some(os_binding) = os_bound_once(&facts, p, path)? else { continue };
        for c in facts.of("syn.call") {
            if facts.s(c, "path")? != Some(path) {
                continue;
            }
            launcher_call(&facts, c, path, word, &os_binding, &mut out)?;
        }
    }
    finish(given.kinds, out)
}

/// The id of the file's one binding of `os` where the file binds `os` once, by a module-scope `import os`, and in no
/// other way, and no file of the input shadows standard library `os`; none otherwise.
pub(super) fn os_bound_once(facts: &Facts, p: &PyInput, path: &str) -> Result<Option<String>, Stop> {
    if super::library_shadowed(facts, p, "os")? {
        return Ok(None);
    }
    let Some(scope) = super::module_scope(facts, path)? else { return Ok(None) };
    let mut found = Vec::new();
    for b in facts.of("syn.binding") {
        if facts.s(b, "path")? == Some(path) && facts.s(b, "name")? == Some("os") {
            found.push(*b);
        }
    }
    let [b] = found.as_slice() else { return Ok(None) };
    if !matches!(b.status, Status::Known)
        || facts.s(b, "construct")? != Some("import")
        || facts.s(b, "scope")? != Some(scope.as_str())
        || facts.s(b, "written_in")? != Some(scope.as_str())
    {
        return Ok(None);
    }
    let mut count = None;
    for c in facts.of("syn.binding_count") {
        if facts.s(c, "scope")? == Some(scope.as_str()) && facts.s(c, "name")? == Some("os") {
            count = facts.i(c, "count")?;
        }
    }
    if count != Some(1) {
        return Ok(None);
    }
    let Some(node) = facts.i(b, "node")? else { return Ok(None) };
    let Some(imp) = facts.one_at("syn.import", path, node)? else { return Ok(None) };
    if facts.s(imp, "form")? != Some("import") || facts.s(imp, "module")? != Some("os") || facts.s(imp, "local")? != Some("os") {
        return Ok(None);
    }
    Ok(Some(facts.id(b)?))
}

/// One call: the fact (and its gap) where it is of the launcher's form.
fn launcher_call(facts: &Facts, c: &Made, path: &str, word: &str, os_binding: &str, out: &mut Vec<Draft>) -> Result<(), Stop> {
    if !matches!(c.status, Status::Known)
        || facts.s(c, "callee_form")? != Some("attribute_chain")
        || facts.s(c, "dotted")? != Some("os.environ.setdefault")
        || facts.i(c, "parts")? != Some(3)
        || facts.i(c, "positional")? != Some(2)
        || facts.i(c, "keywords")? != Some(0)
        || facts.b(c, "has_star")? != Some(false)
        || facts.b(c, "has_double_star")? != Some(false)
    {
        return Ok(());
    }
    let Some(node) = facts.i(c, "node")? else { return Ok(()) };
    // the callee's node, by fact: the one enclosure under the call in its `func` at distance one (the callee's
    // reference fact writes it); where none or two stand, no fact tells the callee's node, and the call is not read
    let call_node = crate::trunk::step::fact_id(facts.kinds, "syn.node", &[str_v(path), int(node)])?;
    let mut callee = Vec::new();
    for e in facts.of("syn.enclosure") {
        if facts.s(e, "path")? == Some(path)
            && facts.s(e, "ancestor")? == Some(call_node.as_str())
            && facts.s(e, "role")? == Some("func")
            && facts.i(e, "distance")? == Some(1)
        {
            callee.push(facts.i(e, "node")?);
        }
    }
    let [Some(callee)] = callee.as_slice() else { return Ok(()) };
    // the link reading, where it stands at the callee's root, names the file's one binding of `os`
    for bs in facts.at("syn.binding_site", path, *callee)? {
        if facts.s(bs, "name")? == Some("os") && facts.s(bs, "site")? != Some(os_binding) {
            return Ok(());
        }
    }
    let call_id = facts.id(c)?;
    let mut args: [Option<&Made>; 2] = [None, None];
    let mut count = 0;
    for a in facts.of("syn.call_argument") {
        if facts.s(a, "call")? != Some(call_id.as_str()) {
            continue;
        }
        count += 1;
        if facts.b(a, "is_star")? != Some(false) || facts.b(a, "is_double_star")? != Some(false) || facts.s(a, "keyword")?.is_some() {
            return Ok(());
        }
        match facts.i(a, "position")? {
            Some(0) if args[0].is_none() => args[0] = Some(*a),
            Some(1) if args[1].is_none() => args[1] = Some(*a),
            _ => return Ok(()),
        }
    }
    let ([Some(first), Some(second)], 2) = (args, count) else { return Ok(()) };
    if str_constant(facts, first)? != Some("DJANGO_SETTINGS_MODULE") {
        return Ok(());
    }
    let [line, col, end_line, end_col] = super::span(facts, c)?;
    let (Some(line), Some(col), Some(end_line), Some(end_col)) = (line, col, end_line, end_col) else { return Ok(()) };
    let value = str_constant(facts, second)?;
    let d = Draft::known(
        KIND,
        vec![
            ("path", str_v(path)),
            ("line", int(line)),
            ("col", int(col)),
            ("end_line", int(end_line)),
            ("end_col", int(end_col)),
            ("launcher", str_v(word)),
            ("module_level", Value::Bool(module_level(facts, c)?)),
            ("value_str", value.map_or(Value::Null, str_v)),
        ],
    );
    let gap_draft = if value.is_none() {
        let mut g: Gap = bare_gap(COMPUTED, KIND, "fact", "unsupported");
        g.place = [str_v(path), int(node), int(line), int(col), int(end_line), int(end_col)];
        g.withholds_path = str_v(path);
        g.withholds_fact = Value::Str(super::draft_id(facts.kinds, &d)?);
        g.withholds_field = str_v("value_str");
        Some(gap(facts.kinds, g)?)
    } else {
        None
    };
    out.push(d);
    out.extend(gap_draft);
    Ok(())
}

/// The text of an argument that is a str constant: its syn.literal known, of type str, its text there; none otherwise.
fn str_constant<'a>(facts: &Facts<'a>, a: &'a Made) -> Result<Option<&'a str>, Stop> {
    if facts.s(a, "form")? != Some("literal") {
        return Ok(None);
    }
    let Some(lid) = facts.s(a, "literal")? else { return Ok(None) };
    let Some(lit) = facts.by_id("syn.literal", lid)? else { return Ok(None) };
    if !matches!(lit.status, Status::Known) || facts.s(lit, "literal_type")? != Some("str") {
        return Ok(None);
    }
    facts.s(lit, "value_str")
}

/// Whether the call is the whole of an expression statement that is an element of the module's own body: the
/// statement is the call's own (its `statement`), of class Expr, in the module's body, of the call's place, and, BY
/// FACT, the call is the statement's value: the call's enclosure under the statement in the role `value` at distance
/// one (a call's enclosures are written for every ancestor up to its scope's opener, so this one stands for every
/// call the step reads).
fn module_level(facts: &Facts, c: &Made) -> Result<bool, Stop> {
    let Some(sid) = facts.s(c, "statement")? else { return Ok(false) };
    let Some(st) = facts.by_id("syn.statement", sid)? else { return Ok(false) };
    if facts.s(st, "statement_class")? != Some("Expr")
        || !super::in_module_body(facts, st)?
        || super::span(facts, st)? != super::span(facts, c)?
    {
        return Ok(false);
    }
    let (Some(path), Some(sn), Some(cn)) = (facts.s(c, "path")?, facts.i(st, "node")?, facts.i(c, "node")?) else {
        return Ok(false);
    };
    let node = |n: i64| crate::trunk::step::fact_id(facts.kinds, "syn.node", &[str_v(path), int(n)]);
    let (st_node, call_node) = (node(sn)?, node(cn)?);
    for e in facts.of("syn.enclosure") {
        if facts.s(e, "path")? == Some(path)
            && facts.s(e, "inner")? == Some(call_node.as_str())
            && facts.s(e, "ancestor")? == Some(st_node.as_str())
            && facts.s(e, "role")? == Some("value")
            && facts.i(e, "distance")? == Some(1)
        {
            return Ok(true);
        }
    }
    Ok(false)
}
