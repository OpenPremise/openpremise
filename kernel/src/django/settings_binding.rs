//! django.settings_binding, and the five gap constructs that withhold it at the input and at a name.
//!
//! THE NAMED SET (mod.rs `named_set`, the folder's one reading of it): the distinct `module` texts of the
//! decl_settings_module facts where one or more stand, and then no launcher's default; else the distinct non-null
//! `value_str` texts of the launcher_default facts. A module's file is the one file under a declared root whose
//! pysyn.module_name is M (two such files, or none, is no file). For each module of the set that has a file, THE
//! FILE'S OUTCOME FIRST: where its syn.file_outcome carries a word other than `accepted`, no name of it was read, and the maker
//! writes no binding of it and no settings_value_unread gap, and one gap django.settings_module_unread (extent input,
//! the file's path, its ground the file's outcome fact, its reason the reason of the file's own gap of the Python
//! half, `unread` where none stands). Otherwise, ONLY WHERE THE SET HOLDS EXACTLY ONE MODULE (that module alone is
//! read; of a set of two or more none is read), for each upper-case name N bound at the file's module scope (a
//! syn.binding of the module scope written there, or by an assignment expression of a comprehension there): ONE FACT
//! where the file holds no star import at module scope and no namespace-writing site anywhere (mod.rs
//! `namespace_written`: a syn.dynamic_site of a form not placed as reading only), N is bound there exactly once (its binding_count known), by
//! an assignment of one plain-name target (or an annotated one with a value, its annotation one plain name) that is
//! an element of the module's own body, N STANDING NOWHERE ELSE IN THE FILE (`stands_once`, the URL group's rule for
//! `urlpatterns`: no other binding of N in any scope, no syn.reference rooted at N but the binding's own target, so
//! no list method called on it, no item or slice stored to or deleted, no augmented assignment and no later read of
//! it, and no `global` or `nonlocal` naming it), its value a literal of the closed forms and, for a display, every item a
//! literal of the closed forms, every dict key a str constant and no spread; and no gap of the Python half withholds
//! what is read. Each is read BY FACT: the target is the statement's one enclosure in its target field at distance
//! one, naming the binding's node; the VALUE is the one syn.literal with no parent display whose node an enclosure
//! fact names under the statement in the role `value` at distance one (mod.rs `value_literal`), so a literal inside
//! an operator around it (`~1`, `- -1`, `not 1`) is never the value; an int is an integer constant or one minus sign
//! before one, and a number with a plus sign written before it (`sign_written` `plus`) is of no closed form (mod.rs
//! `closed_form`). Neither the node order nor a place is compared for any of them. OTHERWISE no fact and one gap django.settings_value_unread (extent name_in_scope: the file, its
//! module scope and N), its reason `unsupported`, or the reason of the Python half's gap where one withholds what is
//! read. A setting the module does not bind gives nothing.
//!
//! At the input: django.settings_module_not_named once where no decl_settings_module fact and no launcher_default
//! fact with a non-null value stands; django.launcher_defaults_differ where no decl_settings_module fact stands and
//! the launchers' non-null values are not all one text, one at each such launcher (its place the call's), its ground
//! the first other such launcher, in path order, whose value differs; django.declared_module_not_in_input once for
//! each decl_settings_module fact whose module has no file, its ground that fact, and, ONLY where no
//! decl_settings_module fact stands, once for each launcher_default fact whose non-null value names a module with no
//! file, its ground that launcher fact; django.declared_modules_differ ONCE (extent input, `ambiguous`) where the
//! declaration names two or more distinct modules. Where the declaration names a module, a launcher's default is
//! not read and gives no gap. These are made by this step, with the bindings, so that none of them leaves a binding
//! out. Stops: those of the folder (mod.rs).

use std::collections::BTreeMap;

use super::{Draft, Facts, Gap, bare_gap, finish, gap, int, str_v};
use crate::json::Value;
use crate::trunk::step::{Handed, Made, Returned, Status, Stop};

pub const KIND: &str = "django.settings_binding";

const VALUE_UNREAD: &str = "django.settings_value_unread";
const NOT_NAMED: &str = "django.settings_module_not_named";
const DEFAULTS_DIFFER: &str = "django.launcher_defaults_differ";
const NOT_IN_INPUT: &str = "django.declared_module_not_in_input";
const MODULE_UNREAD: &str = "django.settings_module_unread";
const DECLARED_DIFFER: &str = "django.declared_modules_differ";

/// The syntax kinds whose gaps withhold a binding's reading: the reading's own, and the two that tell whether the
/// name stands anywhere else in the file (`stands_once`).
const READ_KINDS: &[&str] = &[
    "syn.binding",
    "syn.binding_count",
    "syn.statement",
    "syn.literal",
    "syn.import",
    "syn.reference",
    "pysyn.scope_declaration",
];

/// The step.
pub fn make(given: &Handed) -> Returned {
    let p = super::input(given)?;
    let facts = Facts::new(given);
    let roots = super::roots(p);
    let decls = facts.of(super::decl_settings_module::KIND);
    let launchers = facts.of(super::launcher_default::KIND);
    let mut out = Vec::new();
    // THE NAMED SET, the folder's one reading of it (mod.rs `named_set`)
    let (named, _) = super::named_set(&facts)?;
    let mut valued: Vec<&Made> = Vec::new();
    for l in launchers {
        if facts.s(l, "value_str")?.is_some() {
            valued.push(*l);
        }
    }
    // the gaps at the input
    if named.is_empty() {
        out.push(gap(facts.kinds, bare_gap(NOT_NAMED, KIND, "input", "missing_input"))?);
    }
    if decls.is_empty() {
        let mut by_path: Vec<(&str, i64, i64, &Made)> = Vec::new();
        for l in &valued {
            by_path.push((facts.s(l, "path")?.ok_or(Stop)?, facts.i(l, "line")?.ok_or(Stop)?, facts.i(l, "col")?.ok_or(Stop)?, *l));
        }
        by_path.sort_by(|a, b| (a.0, a.1, a.2).cmp(&(b.0, b.1, b.2)));
        for (_, _, _, l) in &by_path {
            let v = facts.s(l, "value_str")?;
            let mut other = None;
            for (_, _, _, m) in &by_path {
                if facts.s(m, "value_str")? != v {
                    other = Some(*m);
                    break;
                }
            }
            if let Some(m) = other {
                let mut g: Gap = bare_gap(DEFAULTS_DIFFER, KIND, "input", "ambiguous");
                g.place = launcher_place(&facts, l)?;
                g.met_by = Some((super::launcher_default::KIND, facts.id(m)?));
                out.push(gap(facts.kinds, g)?);
            }
        }
        // a launcher's module with no file, read only where no module is declared
        for l in &valued {
            let m = facts.s(l, "value_str")?.ok_or(Stop)?;
            if let Err((construct, reason)) = selected_file(&facts, &roots, m)? {
                let mut g: Gap = bare_gap(construct, KIND, "input", reason);
                g.met_by = Some((super::launcher_default::KIND, facts.id(l)?));
                out.push(gap(facts.kinds, g)?);
            }
        }
    }
    for d in decls {
        let m = facts.s(d, "module")?.ok_or(Stop)?;
        if let Err((construct, reason)) = selected_file(&facts, &roots, m)? {
            let mut g: Gap = bare_gap(construct, KIND, "input", reason);
            g.met_by = Some((super::decl_settings_module::KIND, facts.id(d)?));
            out.push(gap(facts.kinds, g)?);
        }
    }
    if !decls.is_empty() && named.len() > 1 {
        out.push(gap(facts.kinds, bare_gap(DECLARED_DIFFER, KIND, "input", "ambiguous"))?);
    }
    // each module of the named set with a file: its outcome FIRST; its names are read only where it is the set's one
    let alone = named.len() == 1;
    for n in &named {
        let Some(path) = file_of(&facts, &roots, n.module)? else { continue };
        module(&facts, n.module, path, alone, &mut out)?;
    }
    finish(given.kinds, out)
}

/// The place of a launcher fact's call: its path, the call's node (the one syn.call of the fact's whole place: its
/// start AND its end, since a call whose callee is the launcher's call begins where it begins; null where none or
/// two stand there) and its line, col, end_line and end_col.
fn launcher_place(facts: &Facts, l: &Made) -> Result<[Value; 6], Stop> {
    let path = facts.s(l, "path")?.ok_or(Stop)?;
    let place = super::span(facts, l)?;
    let mut nodes = Vec::new();
    for c in facts.of("syn.call") {
        if facts.s(c, "path")? == Some(path) && super::span(facts, c)? == place {
            nodes.push(facts.v(c, "node")?.clone());
        }
    }
    let node = match nodes.as_slice() {
        [one] => one.clone(),
        _ => Value::Null,
    };
    Ok([
        str_v(path),
        node,
        facts.v(l, "line")?.clone(),
        facts.v(l, "col")?.clone(),
        facts.v(l, "end_line")?.clone(),
        facts.v(l, "end_col")?.clone(),
    ])
}

/// The file of module M: the one file under a declared root whose pysyn.module_name is M; none where none or two.
pub(super) fn file_of<'a>(facts: &Facts<'a>, roots: &[String], m: &str) -> Result<Option<&'a str>, Stop> {
    Ok(selected_file(facts, roots, m)?.ok())
}

pub(super) fn selected_file<'a>(facts: &Facts<'a>, roots: &[String], m: &str)
    -> Result<Result<&'a str, (&'static str, &'static str)>, Stop>
{
    let inventory = facts.import_inventory()?;
    if !inventory.whole {
        return Ok(Err((MODULE_UNREAD, "unread")));
    }
    let mut found = Vec::new();
    for f in facts.of("pysyn.module_name") {
        if facts.s(f, "module")? == Some(m) {
            if let Some(p) = facts.s(f, "path")? {
                if super::under_root(roots, p) && !found.contains(&p) {
                    found.push(p);
                }
            }
        }
    }
    Ok(match found.as_slice() {
        [one] => match inventory.local_issue(m, one) {
            None if facts.of(super::decl_settings_module::KIND).is_empty()
                && !facts.of(super::launcher_default::KIND).is_empty()
                && !super::launcher_start::parents_read(facts, super::input(facts.given)?, m, one)? =>
                    Err((MODULE_UNREAD, "unread")),
            None => Ok(*one),
            Some((_, "unread")) => Err((MODULE_UNREAD, "unread")),
            Some(_) => Err((MODULE_UNREAD, "ambiguous")),
        },
        [] if !inventory.has_local_candidate(m) => Err((NOT_IN_INPUT, "missing_input")),
        _ => Err((MODULE_UNREAD, "ambiguous")),
    })
}

/// One module of the named set that has a file: its file's outcome first; then, where it is the set's one module
/// (`alone`), each upper-case name bound at its module scope.
fn module(facts: &Facts, m: &str, path: &str, alone: bool, out: &mut Vec<Draft>) -> Result<(), Stop> {
    let o = super::outcome(facts, path)?.ok_or(Stop)?;
    if facts.s(o, "outcome")? != Some(super::ACCEPTED) {
        let oid = facts.id(o)?;
        let gk = super::gap_kind(facts.kinds)?;
        let mut reason = "unread";
        for g in facts.of(gk) {
            if facts.s(g, "met_by")? == Some(oid.as_str()) && facts.s(g, "withholds_path")? == Some(path) {
                if let Some(r) = facts.s(g, "gap_reason")? {
                    reason = r;
                    break;
                }
            }
        }
        let mut g: Gap = bare_gap(MODULE_UNREAD, KIND, "input", reason);
        g.withholds_path = str_v(path);
        g.met_by = Some(("syn.file_outcome", oid));
        out.push(gap(facts.kinds, g)?);
        return Ok(());
    }
    if !alone {
        // a named set of two or more: nobody chooses, and no module of it is read
        return Ok(());
    }
    let Some(scope) = super::module_scope(facts, path)? else {
        // a file read whose module scope the Python half did not write is a fault of ours
        return Err(Stop);
    };
    // a namespace-writing site anywhere in the file withholds every setting read from it, as a star import does, and
    // so does a top-level binding of the module's own __getattr__ or __dir__ (mod.rs `module_dunder_bound`)
    let star = star_import(facts, path, &scope)?
        || super::namespace_written(facts, path, &scope)?
        || super::module_dunder_bound(facts, path, &scope)?;
    // the upper-case names bound at module scope, each with its bindings, in the order first bound
    let mut names: Vec<&str> = Vec::new();
    let mut by_name: BTreeMap<&str, Vec<&Made>> = BTreeMap::new();
    for b in facts.of("syn.binding") {
        if facts.s(b, "path")? != Some(path) || facts.s(b, "scope")? != Some(scope.as_str()) {
            continue;
        }
        let at_module = facts.s(b, "written_in")? == Some(scope.as_str()) || facts.s(b, "via")? == Some("comprehension_assignment");
        let Some(n) = facts.s(b, "name")? else { continue };
        if !at_module || !super::upper_case(n) {
            continue;
        }
        if !by_name.contains_key(n) {
            names.push(n);
        }
        by_name.entry(n).or_default().push(*b);
    }
    for n in names {
        let bs = &by_name[n];
        match read_binding(facts, m, path, &scope, n, bs, star)? {
            Ok(d) => out.push(d),
            Err(reason) => {
                let mut g: Gap = bare_gap(VALUE_UNREAD, KIND, "name_in_scope", reason);
                g.withholds_path = str_v(path);
                g.withholds_scope = str_v(&scope);
                g.withholds_name = str_v(n);
                out.push(gap(facts.kinds, g)?);
            }
        }
    }
    Ok(())
}

/// Whether the file holds a star import at its module scope.
pub(super) fn star_import(facts: &Facts, path: &str, scope: &str) -> Result<bool, Stop> {
    for i in facts.of("syn.import") {
        if facts.s(i, "path")? == Some(path) && facts.s(i, "scope")? == Some(scope) && facts.s(i, "form")? == Some("star") {
            return Ok(true);
        }
    }
    Ok(false)
}

/// The fact for name N, or the reason of its gap.
fn read_binding<'a>(
    facts: &Facts<'a>,
    m: &str,
    path: &str,
    scope: &str,
    n: &str,
    bs: &[&'a Made],
    star: bool,
) -> Result<Result<Draft, &'a str>, Stop> {
    const UNSUPPORTED: &str = "unsupported";
    if star {
        return Ok(Err(UNSUPPORTED));
    }
    let mut read: Vec<String> = Vec::new();
    for b in bs {
        read.push(facts.id(b)?);
    }
    if let Some(r) = super::python_withheld(facts, READ_KINDS, path, scope, Some(n), &read)? {
        return Ok(Err(r));
    }
    let [b] = bs else { return Ok(Err(UNSUPPORTED)) };
    let mut count = None;
    for c in facts.of("syn.binding_count") {
        if facts.s(c, "scope")? == Some(scope) && facts.s(c, "name")? == Some(n) {
            count = Some(facts.i(c, "count")?);
        }
    }
    if count.flatten().is_none() || !matches!(b.status, Status::Known) {
        return Ok(Err(UNSUPPORTED));
    }
    if !matches!(facts.s(b, "construct")?, Some("assign") | Some("annotated_assign")) {
        return Ok(Err(UNSUPPORTED));
    }
    let Some(sid) = facts.s(b, "statement")? else { return Ok(Err(UNSUPPORTED)) };
    let Some(st) = facts.by_id("syn.statement", sid)? else { return Ok(Err(UNSUPPORTED)) };
    if !super::in_module_body(facts, st)? {
        return Ok(Err(UNSUPPORTED));
    }
    // one target, the plain name N, BY FACT: the statement's one enclosure of its target field at distance one (the
    // field `targets` of an assignment, `target` of an annotated one; a stored name's enclosures are written for
    // every ancestor), whose inner is the binding's own node; and no other binding of the file is made by the
    // statement
    let (Some(sn), Some(bn)) = (facts.i(st, "node")?, facts.i(b, "node")?) else { return Ok(Err(UNSUPPORTED)) };
    let field = if facts.s(st, "statement_class")? == Some("AnnAssign") { "target" } else { "targets" };
    let node = |n: i64| crate::trunk::step::fact_id(facts.kinds, "syn.node", &[str_v(path), int(n)]);
    let st_node = node(sn)?;
    let mut targets = Vec::new();
    for e in facts.of("syn.enclosure") {
        if facts.s(e, "path")? == Some(path)
            && facts.s(e, "ancestor")? == Some(st_node.as_str())
            && facts.s(e, "role")? == Some(field)
            && facts.i(e, "distance")? == Some(1)
        {
            targets.push(*e);
        }
    }
    let [t] = targets.as_slice() else { return Ok(Err(UNSUPPORTED)) };
    if facts.s(t, "inner")? != Some(node(bn)?.as_str()) {
        return Ok(Err(UNSUPPORTED));
    }
    for other in facts.of("syn.binding") {
        if facts.s(other, "path")? == Some(path) && facts.s(other, "statement")? == Some(sid) && !std::ptr::eq(*other, *b) {
            return Ok(Err(UNSUPPORTED));
        }
    }
    // THE NAME STANDS NOWHERE ELSE IN THE FILE, the URL group's own rule (urls_read.rs `stands_once`) carried over:
    // no other syn.binding of N in any scope of the file; no syn.reference rooted at N but the binding's own target
    // (a list method called on it, an item or a slice of it stored to or deleted, an augmented assignment, and a
    // plain read of it in a later expression alike); no `global` or `nonlocal` naming it. The maker observes: it
    // does not ask what such a reference does to the value; any one of them withholds the binding.
    if !stands_once(facts, path, n, b, bn)? {
        return Ok(Err(UNSUPPORTED));
    }
    let Some(lit) = super::value_literal(facts, st)? else { return Ok(Err(UNSUPPORTED)) };
    read.push(facts.id(lit)?);
    let Some(form) = super::closed_form(facts, lit)? else { return Ok(Err(UNSUPPORTED)) };
    let mut items = Value::Null;
    if matches!(form, "list" | "tuple" | "dict") {
        if facts.b(lit, "has_spread")? != Some(false) {
            return Ok(Err(UNSUPPORTED));
        }
        let Some(its) = super::display_items(facts, lit)? else { return Ok(Err(UNSUPPORTED)) };
        for it in &its {
            read.push(facts.id(it)?);
            if super::closed_form(facts, it)?.is_none() {
                return Ok(Err(UNSUPPORTED));
            }
            if form == "dict" && (facts.s(it, "key_str")?.is_none() || facts.s(it, "key_form")? != Some("literal")) {
                return Ok(Err(UNSUPPORTED));
            }
        }
        if form == "dict" && !dict_keys_whole(facts, lit, its.len())? {
            return Ok(Err(UNSUPPORTED));
        }
        items = int(its.len() as i64);
    }
    if let Some(r) = super::python_withheld(facts, READ_KINDS, path, scope, Some(n), &read)? {
        return Ok(Err(r));
    }
    let [line, col, end_line, end_col] = super::span(facts, st)?;
    let (Some(line), Some(col), Some(end_line), Some(end_col)) = (line, col, end_line, end_col) else {
        return Ok(Err(UNSUPPORTED));
    };
    let pick = |f: &str, name: &str| -> Result<Value, Stop> {
        Ok(if form == f { facts.v(lit, name)?.clone() } else { Value::Null })
    };
    Ok(Ok(Draft::known(
        KIND,
        vec![
            ("settings_module", str_v(m)),
            ("name", str_v(n)),
            ("path", str_v(path)),
            ("line", int(line)),
            ("col", int(col)),
            ("end_line", int(end_line)),
            ("end_col", int(end_col)),
            ("form", str_v(form)),
            ("value_str", pick("str", "value_str")?),
            ("value_int", pick("int", "value_int")?),
            ("value_bool", pick("bool", "value_bool")?),
            ("items", items),
        ],
    )))
}

/// Whether name N stands in the file at its one binding alone: no other syn.binding of N in any scope of the file,
/// no syn.reference rooted at N but the one at the binding's own node, and no pysyn.scope_declaration naming N.
fn stands_once(facts: &Facts, path: &str, n: &str, b: &Made, bn: i64) -> Result<bool, Stop> {
    for o in facts.of("syn.binding") {
        if facts.s(o, "path")? == Some(path) && facts.s(o, "name")? == Some(n) && !std::ptr::eq(*o, b) {
            return Ok(false);
        }
    }
    for r in facts.of("syn.reference") {
        if facts.s(r, "path")? == Some(path) && facts.s(r, "root")? == Some(n) && facts.i(r, "node")? != Some(bn) {
            return Ok(false);
        }
    }
    for d in facts.of("pysyn.scope_declaration") {
        if facts.s(d, "path")? == Some(path) && facts.s(d, "name")? == Some(n) {
            return Ok(false);
        }
    }
    Ok(true)
}

/// Whether a dict display's keys are each a known str literal, one a value: the syn.literal facts whose parent is
/// the display and that hold no index, as many as its values, each a str constant read whole.
fn dict_keys_whole(facts: &Facts, display: &Made, values: usize) -> Result<bool, Stop> {
    let id = facts.id(display)?;
    let path = facts.s(display, "path")?;
    let mut keys = 0;
    for l in facts.of("syn.literal") {
        if facts.s(l, "path")? == path && facts.s(l, "parent")? == Some(id.as_str()) && facts.i(l, "index")?.is_none() {
            if super::closed_form(facts, l)? != Some("str") {
                return Ok(false);
            }
            keys += 1;
        }
    }
    Ok(keys == values)
}
