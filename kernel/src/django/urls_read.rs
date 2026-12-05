//! The URL group's shared reader: no maker (no line of the table names this module), the readings that its four
//! makers each make again from the same facts, so that the list's step, the entries' step, the edges' step and the
//! views' step read one URL module the same way. Each reading takes the facts the steps before it made, by kind and by
//! operand name through the checked list, and nothing else.
//!
//! HOW A NODE IS FOUND: by a fact wherever one tells it. A statement's target and value, and a display's items, are
//! read from syn.enclosure (its ancestor, its `role`, its `field_index` and its `distance`), syn.literal's `parent`
//! and `index`; a call's arguments from syn.call_argument (its `call`, its `position`, its `keyword`, its `literal`);
//! a name's binding from syn.binding and syn.binding_count, an import's module from syn.import and syn.import_target,
//! a definition from syn.definition at the binding's own place. Whether a list display is the statement's value
//! (`value_display`): where an item of the display is a call, the item's chain of enclosures tells it; where no item
//! tells it (the display is empty, or its items are literals or references alone), the display's own enclosure fact
//! tells it, by the folder's one reading of a statement's value (mod.rs `statement_value`). The tree's node order is
//! read nowhere. An item of a display that no fact names (a starred item, a lambda) is placed by the syn.node facts'
//! places between its neighbours (`unknown_places`) where it stands alone in a run and one outermost node stands in
//! that window, as the scope reader ruled; a run of two or more such items has no place but the path.
//!
//! THE LIST'S NAME STANDS NOWHERE ELSE (`read_list`, `stands_once`): the one binding of `urlpatterns` is the only
//! syn.binding of the name in any scope of the file, the only syn.reference rooted at the name is that binding's own
//! target, and no pysyn.scope_declaration (`global`, `nonlocal`) names it; otherwise the list is
//! django.urlconf_form_outside, `unsupported`.
//!
//! THE OTHER FILES (`first_unread`, `taken_elsewhere`): the Python files of the input under a declared root are the
//! paths of the pysyn.module_name facts that `super::under_root` puts under a root, in the order of their paths. The
//! first that is not read withholds every list; a file that is read takes a list's name by a from-import of it, a
//! star import of its module, or a chain through the file's own imports; a gap of the Python half at such a file's
//! module scope or wider withholds the list with its reason.
//!
//! A FILE'S OUTCOME BEFORE ITS SILENCE: `file_state` asks a module's file's syn.file_outcome before any fact of the
//! file is read, and gives a file that was not read as `Unread` with the reason of the file's own gap; no reading of
//! this module reads the absence of a binding or a definition in such a file.

use super::{Facts, int, str_v};
use crate::json::Value;
use crate::trunk::step::{self, Made, PyInput, Status, Stop};

pub(super) const UNSUPPORTED: &str = "unsupported";
pub(super) const MISSING_INPUT: &str = "missing_input";
pub(super) const URLPATTERNS: &str = "urlpatterns";
pub(super) const ROOT_URLCONF: &str = "ROOT_URLCONF";

/// The module whose from-imports give the framework names.
const FRAMEWORK: &str = "django.urls";
/// The methods whose call on `urlpatterns` at module scope appends to the list.
const MUTATORS: &[&str] = &["append", "extend", "insert"];

/// The syntax kinds whose gaps withhold a list's reading.
const LIST_KINDS: &[&str] = &[
    "syn.binding",
    "syn.binding_count",
    "syn.statement",
    "syn.literal",
    "syn.import",
    "syn.enclosure",
    "syn.call",
    "syn.reference",
    "pysyn.scope_declaration",
];
/// The syntax kinds whose gaps withhold an entry's reading.
const ENTRY_KINDS: &[&str] = &[
    "syn.call",
    "syn.call_argument",
    "syn.literal",
    "syn.binding",
    "syn.binding_count",
    "syn.import",
    "syn.enclosure",
];
/// The syntax kinds whose gaps withhold a view's reading.
const VIEW_KINDS: &[&str] = &[
    "syn.call_argument",
    "syn.binding",
    "syn.binding_count",
    "syn.statement",
    "syn.import",
    "syn.import_target",
    "syn.definition",
];
/// When `django.assumed_shape` is declared, an input-extent `syn.import_target` gap from an auxiliary dynamic import
/// (`pysyn.import_dynamic`) defers to `listing_state` / `entry_guard` (`import_unread`); a view's own `from_import`
/// target is still required to be `Known` via `import_module`.
const VIEW_KINDS_ASSUMED: &[&str] = &[
    "syn.call_argument",
    "syn.binding",
    "syn.binding_count",
    "syn.statement",
    "syn.import",
    "syn.definition",
];

/// What stands for a module's file: no file; a file that was not read (its outcome is not `accepted`), with the
/// reason of the file's own gap; or a file read, with its module scope's id.
pub(super) enum FileState<'a> {
    NoFile,
    Unread { reason: &'a str },
    Read { path: &'a str, scope: String },
}

/// The file of module M and its outcome, the outcome asked FIRST: a file under a root whose pysyn.module_name is M
/// (the settings group's `file_of`); where its syn.file_outcome carries a word other than `accepted`, `Unread` with
/// the reason word of the file's own gap (the gap whose ground is that outcome and whose path is the file's;
/// `unread` where none stands). A listed file with no outcome fact, or a file read with no module scope, is a fault
/// of ours: a stop.
pub(super) fn file_state<'a>(facts: &Facts<'a>, roots: &[String], m: &str) -> Result<FileState<'a>, Stop> {
    match super::settings_binding::selected_file(facts, roots, m)? {
        Ok(path) => file_state_at(facts, path),
        Err((_, "missing_input")) => Ok(FileState::NoFile),
        Err((_, reason)) => Ok(FileState::Unread { reason }),
    }
}

/// The reason word of a file not read: the reason of the file's own gap (the gap whose ground is its outcome fact
/// `o` and whose path is the file's); `unread` where none stands.
fn unread_reason<'a>(facts: &Facts<'a>, o: &Made, path: &str) -> Result<&'a str, Stop> {
    let oid = facts.id(o)?;
    let gk = super::gap_kind(facts.kinds)?;
    for g in facts.of(gk) {
        if facts.s(g, "met_by")? == Some(oid.as_str()) && facts.s(g, "withholds_path")? == Some(path) {
            if let Some(r) = facts.s(g, "gap_reason")? {
                return Ok(r);
            }
        }
    }
    Ok("unread")
}

/// The Python files of the input under a declared root: each path a pysyn.module_name fact names that is under a
/// root (`super::under_root`, the reading `file_of` makes for the named set), once, in the order of their paths
/// (the text's own order, `str`'s `Ord`, as the settings group orders launcher facts by path).
fn files_under_roots<'a>(facts: &Facts<'a>, roots: &[String]) -> Result<std::collections::BTreeSet<&'a str>, Stop> {
    let mut paths = std::collections::BTreeSet::new();
    for f in facts.of("pysyn.module_name") {
        if let Some(p) = facts.s(f, "path")? {
            if super::under_root(roots, p) {
                paths.insert(p);
            }
        }
    }
    Ok(paths)
}

/// Sources whose failures a shape premise cannot discharge. Retain a resolved import's target,
/// an unread partition member not proved disconnected, and all candidates when an import of an
/// unread repository file has no established target.
pub(super) fn required_unread<'a>(facts: &Facts<'a>) -> Result<std::collections::BTreeSet<Option<&'a str>>, Stop> {
    let mut imported = std::collections::BTreeSet::new();
    for edge in facts.of("syn.import_target") {
        if let Some(path) = facts.s(edge, "path")? {
            imported.insert(path);
        }
    }
    let mut unresolved = false;
    for g in facts.of(super::gap_kind(facts.kinds)?) {
        if facts.s(g, "construct")? == Some("pysyn.import_of_unread_file_of_input")
            && facts.s(g, "withholds_kind")? == Some("syn.import_target")
        {
            unresolved = true;
            break;
        }
    }
    let mut required = std::collections::BTreeSet::new();
    for f in facts.of("syn.file_outcome") {
        if facts.s(f, "outcome")? != Some(super::ACCEPTED) {
            let path = facts.s(f, "path")?;
            if unresolved || path.is_none_or(|p| facts.retained_partition_source(p) || imported.contains(p)) {
                required.insert(path);
            }
        }
    }
    Ok(required)
}

/// The first unread Python file under a root that still withholds a list. With shape premises enabled,
/// only an auxiliary file with no retained import or partition evidence can be deferred.
pub(super) fn first_unread<'a>(facts: &Facts<'a>, roots: &[String]) -> Result<Option<(&'a Made, &'a str)>, Stop> {
    let allows_auxiliary = super::kind_decl(facts.kinds, super::ASSUMED_SHAPE_KIND).is_some();
    let required = if allows_auxiliary { required_unread(facts)? } else { Default::default() };
    for p in files_under_roots(facts, roots)? {
        let o = super::outcome(facts, p)?.ok_or(Stop)?;
        if facts.s(o, "outcome")? != Some(super::ACCEPTED)
            && (!allows_auxiliary || required.contains(&Some(p)))
        {
            return Ok(Some((o, unread_reason(facts, o, p)?)));
        }
    }
    Ok(None)
}

/// The syntax kinds whose gaps withhold the reading of a taking of the list's name in another file.
const TAKE_KINDS: &[&str] = &[
    "syn.import",
    "syn.import_target",
    "syn.reference",
    "syn.binding",
    "syn.binding_count",
    "pysyn.module_name",
];

/// When `django.assumed_shape` is declared, `syn.import_target` gaps in auxiliary files are deferred to
/// `listing_state` / `entry_guard` (`import_unread` / `auxiliary_file_unread`) rather than withholding every URLconf.
const TAKE_KINDS_ASSUMED: &[&str] = &[
    "syn.import",
    "syn.reference",
    "syn.binding",
    "syn.binding_count",
    "pysyn.module_name",
];

/// Whether reference `r` in `path` is a pure read-only load passed as the sole positional argument to an unshadowed
/// call of builtin `len(...)`. Used so honest checks like `len(urls.urlpatterns)` or `len(urlpatterns)` stay plain.
fn is_len_read(facts: &Facts, path: &str, scope: &str, r: &Made) -> Result<bool, Stop> {
    if !matches!(r.status, Status::Known) || facts.s(r, "context")? != Some("load") {
        return Ok(false);
    }
    if super::python_withheld(facts, &["syn.call", "syn.call_argument"], path, scope, None, &[])?.is_some() {
        return Ok(false);
    }
    // Check whether `len` is lexically shadowed in `r`'s scope or an enclosing non-class scope (LEGB),
    // rather than anywhere in the file (an unrelated sibling function binding `len` must not reject builtin `len`).
    let r_scope = facts.s(r, "scope")?.unwrap_or(scope);
    let mut scopes_by_id: std::collections::BTreeMap<String, &Made> = std::collections::BTreeMap::new();
    for sc in facts.of("syn.scope") {
        if facts.s(sc, "path")? == Some(path) {
            scopes_by_id.insert(facts.id(sc)?, *sc);
        }
    }
    let mut active_scopes: std::collections::BTreeSet<String> = std::collections::BTreeSet::new();
    let mut cur = r_scope.to_string();
    let mut at_start = true;
    for _ in 0..scopes_by_id.len().saturating_add(1) {
        let Some(&sc) = scopes_by_id.get(cur.as_str()) else {
            break;
        };
        let is_class = facts.s(sc, "scope_kind")? == Some("class");
        if at_start || !is_class {
            active_scopes.insert(cur.clone());
        }
        match facts.s(sc, "parent")? {
            Some(parent) => {
                cur = parent.to_string();
                at_start = false;
            }
            None => break,
        }
    }
    if active_scopes.is_empty() {
        return Ok(false);
    }
    for b in facts.of("syn.binding") {
        if facts.s(b, "path")? == Some(path)
            && facts.s(b, "name")? == Some("len")
            && facts.s(b, "scope")?.is_some_and(|bs| active_scopes.contains(bs))
        {
            return Ok(false);
        }
    }
    for i in facts.of("syn.import") {
        if facts.s(i, "path")? == Some(path) && facts.s(i, "form")? == Some("star") {
            return Ok(false);
        }
    }
    let Some(r_node) = facts.i(r, "node")? else { return Ok(false) };
    let val_id = node_id(facts, path, r_node)?;
    let mut matched = Vec::new();
    for a in facts.of("syn.call_argument") {
        if facts.s(a, "path")? == Some(path) && facts.s(a, "value")? == Some(val_id.as_str()) {
            matched.push(*a);
        }
    }
    let [arg] = matched.as_slice() else { return Ok(false) };
    if !matches!(arg.status, Status::Known)
        || facts.i(arg, "position")? != Some(0)
        || facts.s(arg, "keyword")?.is_some()
        || facts.b(arg, "is_star")? != Some(false)
        || facts.b(arg, "is_double_star")? != Some(false)
    {
        return Ok(false);
    }
    let Some(cid) = facts.s(arg, "call")? else { return Ok(false) };
    let Some(c) = facts.by_id("syn.call", cid)? else { return Ok(false) };
    Ok(matches!(c.status, Status::Known)
        && facts.s(c, "callee_form")? == Some("name")
        && facts.i(c, "parts")? == Some(1)
        && facts.s(c, "dotted")? == Some("len")
        && facts.i(c, "positional")? == Some(1)
        && facts.i(c, "keywords")? == Some(0)
        && facts.b(c, "has_star")? == Some(false)
        && facts.b(c, "has_double_star")? == Some(false))
}

/// THE LIST'S NAME TAKEN FROM THIS MODULE BY ANOTHER FILE (eleventh save): for each other Python file of the input
/// under a declared root that is read, in the order of their paths, a gap of the Python half over what is read there
/// (at the file's module scope or wider: `super::python_withheld`) gives its reason; a taking gives `unsupported`:
/// (a) a from-import of the name `urlpatterns` from module M, under any local name, in any scope, M as the import
/// target resolves it (`from_import_at`, `import_module`), unless every use of that local is a pure `len(local)` read;
/// (b) a star import from M (`import_module`); (c) a chain whose parts after its receiver begin with `urlpatterns`,
/// where the receiver read through that file's own imports is M, unless that chain is a pure `len(urls.urlpatterns)`
/// read. Ok where no other file takes it outside such pure length reads.
pub(super) fn taken_elsewhere<'a>(facts: &Facts<'a>, roots: &[String], m: &str, own: &str) -> Result<Result<(), &'a str>, Stop> {
    for q in files_under_roots(facts, roots)? {
        if q == own {
            continue;
        }
        let FileState::Read { path: q, scope } = file_state_at(facts, q)? else { continue };
        let tk = if super::kind_decl(facts.kinds, super::ASSUMED_SHAPE_KIND).is_some() {
            TAKE_KINDS_ASSUMED
        } else {
            TAKE_KINDS
        };
        if let Some(r) = super::python_withheld(facts, tk, q, &scope, None, &[])? {
            return Ok(Err(r));
        }
        // the modules each local name of the file is bound to by an import, in any scope
        let mut bound_to: Vec<(&str, String, bool)> = Vec::new();
        let mut imported_list_locals: Vec<&str> = Vec::new();
        for b in facts.of("syn.binding") {
            if facts.s(b, "path")? != Some(q) {
                continue;
            }
            let Some(local) = facts.s(b, "name")? else { continue };
            let Some(node) = facts.i(b, "node")? else { continue };
            match facts.s(b, "construct")? {
                Some("import_from") => {
                    let Some(i) = from_import_at(facts, q, b, local)? else { continue };
                    let Some(from) = import_module(facts, q, i)? else { continue };
                    let imported = facts.s(i, "imported")?.ok_or(Stop)?;
                    // (a) the list's name itself, under its own name or another
                    if from == m && imported == URLPATTERNS {
                        imported_list_locals.push(local);
                    }
                    bound_to.push((local, format!("{from}.{imported}"), false));
                }
                Some("import") | Some("import_dotted_head") => {
                    for i in facts.at("syn.import", q, node)? {
                        if facts.s(i, "local")? != Some(local) {
                            continue;
                        }
                        let Some(module) = facts.s(i, "module")? else { continue };
                        match facts.s(i, "form")? {
                            Some("import_as") => bound_to.push((local, module.to_string(), false)),
                            Some("import") => bound_to.push((local, module.to_string(), true)),
                            _ => {}
                        }
                    }
                }
                _ => {}
            }
        }
        // (a) check any from-imported urlpatterns local: allowed only if bound once, no scope decl, and every ref is len(local)
        for local in imported_list_locals {
            let mut bcount = 0usize;
            for b in facts.of("syn.binding") {
                if facts.s(b, "path")? == Some(q) && facts.s(b, "name")? == Some(local) {
                    bcount += 1;
                }
            }
            if bcount != 1 {
                return Ok(Err(UNSUPPORTED));
            }
            for d in facts.of("pysyn.scope_declaration") {
                if facts.s(d, "path")? == Some(q) && facts.s(d, "name")? == Some(local) {
                    return Ok(Err(UNSUPPORTED));
                }
            }
            let mut saw_ref = false;
            for r in facts.of("syn.reference") {
                if facts.s(r, "path")? != Some(q) || facts.s(r, "root")? != Some(local) {
                    continue;
                }
                saw_ref = true;
                if facts.s(r, "form")? != Some("name") || !is_len_read(facts, q, &scope, r)? {
                    return Ok(Err(UNSUPPORTED));
                }
            }
            if !saw_ref {
                return Ok(Err(UNSUPPORTED));
            }
        }
        // (b) a star import from the module
        for i in facts.of("syn.import") {
            if facts.s(i, "path")? == Some(q) && facts.s(i, "form")? == Some("star") && import_module(facts, q, i)? == Some(m) {
                return Ok(Err(UNSUPPORTED));
            }
        }
        // (c) an attribute chain whose receiver is the module and whose next part is the list's name
        for r in facts.of("syn.reference") {
            if facts.s(r, "path")? != Some(q) || facts.s(r, "form")? != Some("attribute_chain") {
                continue;
            }
            let (Some(root), Some(dotted)) = (facts.s(r, "root")?, facts.s(r, "dotted")?) else { continue };
            let parts: Vec<&str> = dotted.split('.').collect();
            for (local, module, whole_path) in &bound_to {
                if *local != root {
                    continue;
                }
                // `import M` binds M's head: the chain's receiver is M's own parts; else the local alone
                let width = if *whole_path { module.split('.').count() } else { 1 };
                if *whole_path && parts.get(..width).map(|p| p.join(".")).as_deref() != Some(module.as_str()) {
                    continue;
                }
                if module == m && parts.get(width) == Some(&URLPATTERNS) {
                    if parts.len() == width + 1 && is_len_read(facts, q, &scope, r)? {
                        continue;
                    }
                    return Ok(Err(UNSUPPORTED));
                }
            }
        }
    }
    Ok(Ok(()))
}

/// A listed file's state by its path, its outcome asked first: `Unread` with its own gap's reason, or `Read` with
/// its module scope. A file with no outcome fact, or read with no module scope, is a fault of ours: a stop.
fn file_state_at<'a>(facts: &Facts<'a>, path: &'a str) -> Result<FileState<'a>, Stop> {
    let o = super::outcome(facts, path)?.ok_or(Stop)?;
    if facts.s(o, "outcome")? != Some(super::ACCEPTED) {
        return Ok(FileState::Unread { reason: unread_reason(facts, o, path)? });
    }
    let scope = super::module_scope(facts, path)?.ok_or(Stop)?;
    Ok(FileState::Read { path, scope })
}

/// The id the driver gives a syn.node fact at a place, by the one id function.
fn node_id(facts: &Facts, path: &str, node: i64) -> Result<String, Stop> {
    step::fact_id(facts.kinds, "syn.node", &[str_v(path), int(node)])
}

/// A fact's place as a gap carries it: path, node, line, col, end_line, end_col.
pub(super) fn place_of(facts: &Facts, f: &Made) -> Result<[Value; 6], Stop> {
    Ok([
        facts.v(f, "path")?.clone(),
        facts.v(f, "node")?.clone(),
        facts.v(f, "line")?.clone(),
        facts.v(f, "col")?.clone(),
        facts.v(f, "end_line")?.clone(),
        facts.v(f, "end_col")?.clone(),
    ])
}

/// The enclosure facts of a file whose ancestor is the node `ancestor`, with this role and distance.
fn enclosures_under<'a>(
    facts: &Facts<'a>,
    path: &str,
    ancestor: &str,
    role: &str,
    distance: i64,
) -> Result<Vec<&'a Made>, Stop> {
    let mut out = Vec::new();
    for e in facts.of("syn.enclosure") {
        if facts.s(e, "path")? == Some(path)
            && facts.s(e, "ancestor")? == Some(ancestor)
            && facts.s(e, "role")? == Some(role)
            && facts.i(e, "distance")? == Some(distance)
        {
            out.push(*e);
        }
    }
    Ok(out)
}

/// The count of a name's bindings in a scope (syn.binding_count); none where no count stands or it is not known.
fn count(facts: &Facts, scope: &str, name: &str) -> Result<Option<i64>, Stop> {
    for c in facts.of("syn.binding_count") {
        if facts.s(c, "scope")? == Some(scope) && facts.s(c, "name")? == Some(name) {
            return facts.i(c, "count");
        }
    }
    Ok(None)
}

/// The one binding of a name at a file's module scope: its count is one, one syn.binding of the name stands in the
/// scope, known, written there, by a statement that is an element of the module's own body. None otherwise.
fn bound_once<'a>(facts: &Facts<'a>, path: &str, scope: &str, name: &str) -> Result<Option<&'a Made>, Stop> {
    if count(facts, scope, name)? != Some(1) {
        return Ok(None);
    }
    let mut found = Vec::new();
    for b in facts.of("syn.binding") {
        if facts.s(b, "path")? == Some(path) && facts.s(b, "scope")? == Some(scope) && facts.s(b, "name")? == Some(name) {
            found.push(*b);
        }
    }
    let [b] = found.as_slice() else { return Ok(None) };
    if !matches!(b.status, Status::Known) || facts.s(b, "written_in")? != Some(scope) {
        return Ok(None);
    }
    let Some(sid) = facts.s(b, "statement")? else { return Ok(None) };
    let Some(st) = facts.by_id("syn.statement", sid)? else { return Ok(None) };
    if !super::in_module_body(facts, st)? {
        return Ok(None);
    }
    Ok(Some(*b))
}

/// The syn.import at a binding's own place, where it is the from-import (under its own name or another) that binds
/// the name.
pub(super) fn from_import_at<'a>(facts: &Facts<'a>, path: &str, b: &Made, local: &str) -> Result<Option<&'a Made>, Stop> {
    let Some(node) = facts.i(b, "node")? else { return Ok(None) };
    let Some(i) = facts.one_at("syn.import", path, node)? else { return Ok(None) };
    let form_ok = matches!(facts.s(i, "form")?, Some("from_import") | Some("from_import_as"));
    if !form_ok || facts.s(i, "local")? != Some(local) || !matches!(i.status, Status::Known) {
        return Ok(None);
    }
    Ok(Some(i))
}

/// The module a from-import imports from, as the syntax kinds' import target resolves it (relative imports
/// included): the `module` of the one syn.import_target at the import's place.
pub(super) fn import_module<'a>(facts: &Facts<'a>, path: &str, i: &Made) -> Result<Option<&'a str>, Stop> {
    let Some(node) = facts.i(i, "node")? else { return Ok(None) };
    let mut found = Vec::new();
    for t in facts.of("syn.import_target") {
        if facts.s(t, "site_path")? == Some(path) && facts.i(t, "node")? == Some(node) {
            found.push(*t);
        }
    }
    let [t] = found.as_slice() else { return Ok(None) };
    facts.s(t, "module")
}

/// Whether a name is a framework name in the file: bound once at module scope by a from-import from django.urls
/// under its own name, and no file of the input shadows `django.urls` (or `django`).
fn framework_name(facts: &Facts, p: &PyInput, path: &str, scope: &str, name: &str) -> Result<bool, Stop> {
    if super::library_shadowed_hard(facts, p, FRAMEWORK)? {
        return Ok(false);
    }
    let Some(b) = bound_once(facts, path, scope, name)? else { return Ok(false) };
    if facts.s(b, "construct")? != Some("import_from") {
        return Ok(false);
    }
    let Some(i) = from_import_at(facts, path, b, name)? else { return Ok(false) };
    Ok(facts.s(i, "form")? == Some("from_import")
        && facts.s(i, "module")? == Some(FRAMEWORK)
        && facts.i(i, "level")? == Some(0)
        && facts.s(i, "imported")? == Some(name))
}

/// One item of the list display: a node an enclosure fact names (its node and place), a literal (by its parent
/// and index), or an item no fact names, with the place found between its neighbours (or none).
pub(super) enum Item<'a> {
    Node { node: i64, place: [Value; 6] },
    Literal(&'a Made),
    Unknown { place: [Value; 6] },
}

impl Item<'_> {
    pub fn place(&self, facts: &Facts) -> Result<[Value; 6], Stop> {
        match self {
            Item::Node { place, .. } | Item::Unknown { place } => Ok(place.clone()),
            Item::Literal(l) => place_of(facts, l),
        }
    }
}

/// A URL module's list as read: its assignment statement, its display and its items in order.
pub(super) struct List<'a> {
    pub st: &'a Made,
    pub display: &'a Made,
    pub items: Vec<Item<'a>>,
}

/// The list of a URL module's file read, or the reason of the gap urlconf_form_outside: `urlpatterns` bound once at
/// module scope by an assignment of the one target `urlpatterns` that is an element of the module's own body, its
/// value a list display; no star import at module scope; no call of append, extend or insert on `urlpatterns` at
/// module scope; no gap of the Python half over what is read.
pub(super) fn read_list<'a>(facts: &Facts<'a>, path: &str, scope: &str) -> Result<Result<List<'a>, &'a str>, Stop> {
    for i in facts.of("syn.import") {
        if facts.s(i, "path")? == Some(path) && facts.s(i, "scope")? == Some(scope) && facts.s(i, "form")? == Some("star") {
            return Ok(Err(UNSUPPORTED));
        }
    }
    for c in facts.of("syn.call") {
        if facts.s(c, "path")? == Some(path)
            && facts.s(c, "scope")? == Some(scope)
            && facts.s(c, "callee_form")? == Some("attribute_chain")
            && facts.i(c, "parts")? == Some(2)
            && facts.s(c, "root")? == Some(URLPATTERNS)
            && facts.s(c, "last")?.is_some_and(|l| MUTATORS.contains(&l))
        {
            return Ok(Err(UNSUPPORTED));
        }
    }
    let mut bs = Vec::new();
    for b in facts.of("syn.binding") {
        if facts.s(b, "path")? == Some(path) && facts.s(b, "scope")? == Some(scope) && facts.s(b, "name")? == Some(URLPATTERNS) {
            bs.push(facts.id(b)?);
        }
    }
    if let Some(r) = super::python_withheld(facts, LIST_KINDS, path, scope, Some(URLPATTERNS), &bs)? {
        return Ok(Err(r));
    }
    let Some(b) = bound_once(facts, path, scope, URLPATTERNS)? else { return Ok(Err(UNSUPPORTED)) };
    if facts.s(b, "construct")? != Some("assign") {
        return Ok(Err(UNSUPPORTED));
    }
    let sid = facts.s(b, "statement")?.ok_or(Stop)?;
    let st = facts.by_id("syn.statement", sid)?.ok_or(Stop)?;
    if facts.s(st, "statement_class")? != Some("Assign") {
        return Ok(Err(UNSUPPORTED));
    }
    // one target, by fact: one enclosure of the statement's `targets` at distance one, the binding's own node; and no
    // other binding of the module scope is made by the statement (a lambda's parameter in the value is bound in the
    // lambda's own scope, and is no target)
    let sn = facts.i(st, "node")?.ok_or(Stop)?;
    let st_node = node_id(facts, path, sn)?;
    let bn = facts.i(b, "node")?.ok_or(Stop)?;
    let targets = enclosures_under(facts, path, &st_node, "targets", 1)?;
    let [t] = targets.as_slice() else { return Ok(Err(UNSUPPORTED)) };
    if facts.s(t, "inner")? != Some(node_id(facts, path, bn)?.as_str()) {
        return Ok(Err(UNSUPPORTED));
    }
    for other in facts.of("syn.binding") {
        if facts.s(other, "path")? == Some(path)
            && facts.s(other, "statement")? == Some(sid)
            && facts.s(other, "scope")? == Some(scope)
            && !std::ptr::eq(*other, b)
        {
            return Ok(Err(UNSUPPORTED));
        }
    }
    // THE NAME STANDS NOWHERE ELSE IN THE FILE, by fact: no other syn.binding of it in any scope of the file; no
    // syn.reference whose root is the name but the binding's own target (its node the binding's) or a pure `len(urlpatterns)`
    // read; no `global` or `nonlocal` statement (pysyn.scope_declaration) that names it
    if !stands_once(facts, path, scope, b, bn)? {
        return Ok(Err(UNSUPPORTED));
    }
    let Some(display) = value_display(facts, path, st, &st_node)? else { return Ok(Err(UNSUPPORTED)) };
    let read = vec![facts.id(b)?, facts.id(st)?, facts.id(display)?];
    if let Some(r) = super::python_withheld(facts, LIST_KINDS, path, scope, Some(URLPATTERNS), &read)? {
        return Ok(Err(r));
    }
    let items = display_items(facts, path, display)?;
    Ok(Ok(List { st, display, items }))
}

/// Whether `urlpatterns` stands in the file at its one binding alone (save pure `len(urlpatterns)` reads): no other
/// syn.binding of the name in any scope of the file, no syn.reference rooted at the name outside the binding's own
/// target or a pure `len(urlpatterns)` read, and no pysyn.scope_declaration naming it.
fn stands_once(facts: &Facts, path: &str, scope: &str, b: &Made, bn: i64) -> Result<bool, Stop> {
    for o in facts.of("syn.binding") {
        if facts.s(o, "path")? == Some(path) && facts.s(o, "name")? == Some(URLPATTERNS) && !std::ptr::eq(*o, b) {
            return Ok(false);
        }
    }
    for r in facts.of("syn.reference") {
        if facts.s(r, "path")? == Some(path) && facts.s(r, "root")? == Some(URLPATTERNS) && facts.i(r, "node")? != Some(bn) {
            if facts.s(r, "form")? == Some("name") && is_len_read(facts, path, scope, r)? {
                continue;
            }
            return Ok(false);
        }
    }
    for d in facts.of("pysyn.scope_declaration") {
        if facts.s(d, "path")? == Some(path) && facts.s(d, "name")? == Some(URLPATTERNS) {
            return Ok(false);
        }
    }
    Ok(true)
}

/// The statement's value where it is a list display: a syn.literal of type list, known, with no parent display. BY
/// FACT where an item of the display has an enclosure fact under the statement's `value` (a call's chain of
/// enclosures reaches the statement; a reference's names its parent only): an item stands in the display's `elts` at
/// distance one and in the statement's `value` at distance two, and no item at another distance. Where no item's fact
/// tells it (the display is empty, or its items are literals or references alone), the display's OWN literal fact
/// and its enclosure tell it, by the one reading of a statement's value (mod.rs `statement_value`): the display is
/// the one literal with no parent whose node an enclosure names under the statement's node, role `value`, distance
/// one. Neither the tree's node order nor the places facts state is read for it.
fn value_display<'a>(facts: &Facts<'a>, path: &str, st: &'a Made, st_node: &str) -> Result<Option<&'a Made>, Stop> {
    let own = super::statement_value(facts, st)?;
    let mut found = Vec::new();
    for l in facts.of("syn.literal") {
        if facts.s(l, "path")? != Some(path) || facts.s(l, "literal_type")? != Some("list") || !matches!(l.status, Status::Known) {
            continue;
        }
        if !matches!(facts.v(l, "parent")?, Value::Null) {
            continue;
        }
        let ln = facts.i(l, "node")?.ok_or(Stop)?;
        let elts = enclosures_under(facts, path, &node_id(facts, path, ln)?, "elts", 1)?;
        // what the items' facts tell: an item under the statement's `value` at distance two (the display is the
        // value) or at another distance (it is not)
        let (mut two, mut other) = (0, 0);
        for e in &elts {
            let inner = facts.s(e, "inner")?.ok_or(Stop)?;
            for v in facts.of("syn.enclosure") {
                if facts.s(v, "path")? == Some(path)
                    && facts.s(v, "ancestor")? == Some(st_node)
                    && facts.s(v, "role")? == Some("value")
                    && facts.s(v, "inner")? == Some(inner)
                {
                    if facts.i(v, "distance")? == Some(2) {
                        two += 1;
                    } else {
                        other += 1;
                    }
                }
            }
        }
        // where no item's fact tells (two and other both none), the display's own enclosure tells it
        let is_value = if two + other == 0 { own.is_some_and(|v| std::ptr::eq(v, *l)) } else { two > 0 && other == 0 };
        if is_value {
            found.push(*l);
        }
    }
    Ok(match found.as_slice() {
        [one] => Some(*one),
        _ => None,
    })
}

/// The display's items, `items` of them, in order: at each index the node an enclosure of the display's `elts` at
/// distance one with that field index names, or the literal whose parent is the display and whose index it is, or
/// an item no fact names.
fn display_items<'a>(facts: &Facts<'a>, path: &str, display: &'a Made) -> Result<Vec<Item<'a>>, Stop> {
    let n = facts.i(display, "items")?.ok_or(Stop)?;
    let dn = facts.i(display, "node")?.ok_or(Stop)?;
    let did = facts.id(display)?;
    let elts = enclosures_under(facts, path, &node_id(facts, path, dn)?, "elts", 1)?;
    let mut items = Vec::new();
    for i in 0..n {
        let mut at = Vec::new();
        for e in &elts {
            if facts.i(e, "field_index")? == Some(i) {
                at.push(*e);
            }
        }
        if let [e] = at.as_slice() {
            items.push(Item::Node { node: facts.i(e, "node")?.ok_or(Stop)?, place: place_of(facts, e)? });
            continue;
        }
        let mut lits = Vec::new();
        for l in facts.of("syn.literal") {
            if facts.s(l, "path")? == Some(path) && facts.s(l, "parent")? == Some(did.as_str()) && facts.i(l, "index")? == Some(i) {
                lits.push(*l);
            }
        }
        if let [l] = lits.as_slice() {
            items.push(Item::Literal(l));
            continue;
        }
        let mut place = super::no_place();
        place[0] = str_v(path);
        items.push(Item::Unknown { place });
    }
    unknown_places(facts, path, display, &mut items)?;
    Ok(items)
}

/// (line, col) of a place's start and end.
fn ends(p: &[Value; 6]) -> Option<((i64, i64), (i64, i64))> {
    let n = |v: &Value| match v {
        Value::Int(t) => t.parse::<i64>().ok(),
        _ => None,
    };
    Some(((n(&p[2])?, n(&p[3])?), (n(&p[4])?, n(&p[5])?)))
}

/// The places of the items no fact names, by the syn.node facts' places, as the scope reader ruled: A RUN OF TWO OR
/// MORE such items gets no place but the path (equal counts do not say which node is whose). A RUN OF ONE keeps a
/// place where both its neighbours' places are whole (the item before it, or the display's opening where it is
/// first; the item after it, or the display's close where it is last) and exactly one outermost syn.node fact stands
/// in the window between them: every node in that window lies inside that one item. Where a neighbour's place is not
/// whole, or the window holds none or two outermost node facts, no place but the path.
fn unknown_places(facts: &Facts, path: &str, display: &Made, items: &mut [Item]) -> Result<(), Stop> {
    let dp = place_of(facts, display)?;
    let Some((dstart, dend)) = ends(&dp) else { return Ok(()) };
    let mut i = 0;
    while i < items.len() {
        if !matches!(items[i], Item::Unknown { .. }) {
            i += 1;
            continue;
        }
        let start = i;
        while i < items.len() && matches!(items[i], Item::Unknown { .. }) {
            i += 1;
        }
        if i - start != 1 {
            continue;
        }
        // the window's two ends, each a whole place: a neighbour's, or the display's own
        let lo = if start == 0 { dstart } else {
            let Some(e) = ends(&items[start - 1].place(facts)?) else { continue };
            e.1
        };
        let hi = if i == items.len() { dend } else {
            let Some(e) = ends(&items[i].place(facts)?) else { continue };
            e.0
        };
        let open_lo = start == 0;
        let open_hi = i == items.len();
        let mut cands: Vec<([Value; 6], (i64, i64), (i64, i64))> = Vec::new();
        for nd in facts.of("syn.node") {
            if facts.s(nd, "path")? != Some(path) {
                continue;
            }
            let p = place_of(facts, nd)?;
            let Some((s, e)) = ends(&p) else { continue };
            let after = if open_lo { s > lo } else { s >= lo };
            let before = if open_hi { e < hi } else { e <= hi };
            if after && before {
                cands.push((p, s, e));
            }
        }
        let mut outer: Vec<&([Value; 6], (i64, i64), (i64, i64))> = cands
            .iter()
            .filter(|c| !cands.iter().any(|o| (o.1, o.2) != (c.1, c.2) && o.1 <= c.1 && c.2 <= o.2))
            .collect();
        outer.sort_by(|a, b| a.1.cmp(&b.1));
        outer.dedup_by(|a, b| a.1 == b.1 && a.2 == b.2);
        if let [one] = outer.as_slice() {
            items[start] = Item::Unknown { place: one.0.clone() };
        }
    }
    Ok(())
}

/// One entry as read: its call, its constructor's word, its route's text, its second argument and, where that is a
/// call of the framework name `include`, the include call.
pub(super) struct Entry<'a> {
    pub call: &'a Made,
    pub constructor: &'a str,
    pub route: &'a str,
    pub arg1: &'a Made,
    pub include_call: Option<&'a Made>,
}

/// An item read as an entry, or the reason of the gap entry_form_outside: a call whose callee is the plain framework
/// name `path` or `re_path`; exactly two positional arguments, no star, no keyword or the one keyword `name`; the
/// first argument a string constant (its syn.literal, named by the argument's fact); no gap of the Python half over
/// what is read.
pub(super) fn read_entry<'a>(facts: &Facts<'a>, p: &PyInput, path: &str, scope: &str, item: &Item<'a>) -> Result<Result<Entry<'a>, &'a str>, Stop> {
    let Item::Node { node, .. } = item else { return Ok(Err(UNSUPPORTED)) };
    let Some(call) = facts.one_at("syn.call", path, *node)? else { return Ok(Err(UNSUPPORTED)) };
    let mut read = vec![facts.id(call)?];
    let args = arguments(facts, call)?;
    for a in &args {
        read.push(facts.id(a)?);
    }
    if let Some(r) = super::python_withheld(facts, ENTRY_KINDS, path, scope, None, &read)? {
        return Ok(Err(r));
    }
    if !matches!(call.status, Status::Known) || facts.s(call, "callee_form")? != Some("name") || facts.i(call, "parts")? != Some(1) {
        return Ok(Err(UNSUPPORTED));
    }
    let constructor = match facts.s(call, "dotted")? {
        Some(d @ ("path" | "re_path")) => d,
        _ => return Ok(Err(UNSUPPORTED)),
    };
    if !framework_name(facts, p, path, scope, constructor)? {
        return Ok(Err(UNSUPPORTED));
    }
    if facts.b(call, "has_star")? != Some(false) || facts.b(call, "has_double_star")? != Some(false) || facts.i(call, "positional")? != Some(2) {
        return Ok(Err(UNSUPPORTED));
    }
    let (mut a0, mut a1, mut kws) = (Vec::new(), Vec::new(), 0);
    for a in &args {
        if !matches!(a.status, Status::Known) || facts.b(a, "is_star")? != Some(false) || facts.b(a, "is_double_star")? != Some(false) {
            return Ok(Err(UNSUPPORTED));
        }
        match facts.s(a, "keyword")? {
            Some("name") => kws += 1,
            Some(_) => return Ok(Err(UNSUPPORTED)),
            None => match facts.i(a, "position")? {
                Some(0) => a0.push(*a),
                Some(1) => a1.push(*a),
                _ => return Ok(Err(UNSUPPORTED)),
            },
        }
    }
    let ([a0], [a1]) = (a0.as_slice(), a1.as_slice()) else { return Ok(Err(UNSUPPORTED)) };
    if kws > 1 || facts.i(call, "keywords")? != Some(kws) {
        return Ok(Err(UNSUPPORTED));
    }
    let Some(route) = str_constant(facts, a0)? else { return Ok(Err(UNSUPPORTED)) };
    let mut include_call = None;
    if facts.s(a1, "form")? == Some("call") {
        let an = facts.i(a1, "node")?.ok_or(Stop)?;
        if let Some(inner) = facts.one_at("syn.call", path, an)? {
            if matches!(inner.status, Status::Known)
                && facts.s(inner, "callee_form")? == Some("name")
                && facts.i(inner, "parts")? == Some(1)
                && facts.s(inner, "dotted")? == Some("include")
                && framework_name(facts, p, path, scope, "include")?
            {
                include_call = Some(inner);
            }
        }
    }
    Ok(Ok(Entry { call, constructor, route, arg1: a1, include_call }))
}

/// The syn.call_argument facts of a call, by the argument's `call`.
fn arguments<'a>(facts: &Facts<'a>, call: &Made) -> Result<Vec<&'a Made>, Stop> {
    let id = facts.id(call)?;
    let path = facts.s(call, "path")?;
    let mut out = Vec::new();
    for a in facts.of("syn.call_argument") {
        if facts.s(a, "path")? == path && facts.s(a, "call")? == Some(id.as_str()) {
            out.push(*a);
        }
    }
    Ok(out)
}

/// The text of an argument that is a string constant: its form literal, its syn.literal (by the argument's
/// `literal`) known, of type str, its text there.
fn str_constant<'a>(facts: &Facts<'a>, a: &Made) -> Result<Option<&'a str>, Stop> {
    if facts.s(a, "form")? != Some("literal") {
        return Ok(None);
    }
    let Some(lid) = facts.s(a, "literal")? else { return Ok(None) };
    let Some(l) = facts.by_id("syn.literal", lid)? else { return Ok(None) };
    if !matches!(l.status, Status::Known) || facts.s(l, "literal_type")? != Some("str") {
        return Ok(None);
    }
    facts.s(l, "value_str")
}

/// Read a string target or the name of an in-repository URLconf submodule
/// imported from its package. A literal namespace additionally requires a
/// nonempty literal app_name in the child.
pub(super) fn read_include(
    facts: &Facts,
    roots: &[String],
    path: &str,
    scope: &str,
    inc: &Made,
) -> Result<Option<String>, Stop> {
    if facts.i(inc, "positional")? != Some(1)
        || !matches!(facts.i(inc, "keywords")?, Some(0 | 1))
        || facts.b(inc, "has_star")? != Some(false)
        || facts.b(inc, "has_double_star")? != Some(false)
    {
        return Ok(None);
    }
    let args = arguments(facts, inc)?;
    let (mut target, mut namespaced) = (None, false);
    for a in args {
        if a.status != Status::Known {
            return Ok(None);
        }
        match facts.s(a, "keyword")? {
            None if target.is_none() && facts.i(a, "position")? == Some(0) => target = Some(a),
            Some("namespace") if !namespaced && str_constant(facts, a)?.is_some_and(|s| !s.is_empty()) => {
                namespaced = true;
            }
            _ => return Ok(None),
        }
    }
    let Some(target) = target else { return Ok(None) };
    if facts.i(inc, "keywords")? != Some(i64::from(namespaced)) {
        return Ok(None);
    }
    let child = match str_constant(facts, target)? {
        Some(module) => module.to_owned(),
        None => {
            let Some(module) = imported_include_module(facts, roots, path, scope, target)? else { return Ok(None) };
            module
        }
    };
    if namespaced && !include_app_name(facts, roots, &child)? {
        return Ok(None);
    }
    Ok(Some(child))
}

fn imported_include_module(
    facts: &Facts,
    roots: &[String],
    path: &str,
    scope: &str,
    arg: &Made,
) -> Result<Option<String>, Stop> {
    if facts.s(arg, "form")? != Some("name") || facts.i(arg, "parts")? != Some(1) {
        return Ok(None);
    }
    let name = facts.s(arg, "dotted")?.ok_or(Stop)?;
    let Some(binding) = bound_once(facts, path, scope, name)? else { return Ok(None) };
    if facts.s(binding, "construct")? != Some("import_from")
        || super::settings_binding::star_import(facts, path, scope)?
        || super::python_withheld(facts, VIEW_KINDS, path, scope, Some(name), &[facts.id(arg)?])?.is_some()
    {
        return Ok(None);
    }
    let Some(import) = from_import_at(facts, path, binding, name)? else { return Ok(None) };
    if facts.i(import, "line")? >= facts.i(arg, "line")? {
        return Ok(None);
    }
    let Some(parent) = import_module(facts, path, import)? else { return Ok(None) };
    let imported = facts.s(import, "imported")?.ok_or(Stop)?;
    let FileState::Read { path: parent_path, scope: parent_scope } = file_state(facts, roots, parent)? else {
        return Ok(None);
    };
    if !parent_path.ends_with("/__init__.py")
        || count(facts, &parent_scope, imported)?.is_some_and(|n| n != 0)
        || super::settings_binding::star_import(facts, parent_path, &parent_scope)?
        || super::module_dunder_bound(facts, parent_path, &parent_scope)?
        || super::namespace_written(facts, parent_path, &parent_scope)?
        || super::python_withheld(facts, VIEW_KINDS, parent_path, &parent_scope, Some(imported), &[])?.is_some()
    {
        return Ok(None);
    }
    // The imported object must not be handed to other code or modified by
    // another reference in the URLconf.
    let node = facts.i(arg, "node")?.ok_or(Stop)?;
    for reference in facts.of("syn.reference") {
        if facts.s(reference, "path")? == Some(path)
            && facts.s(reference, "root")? == Some(name)
            && facts.i(reference, "node")? != Some(node)
        {
            return Ok(None);
        }
    }
    let child = format!("{parent}.{imported}");
    Ok(matches!(file_state(facts, roots, &child)?, FileState::Read { .. }).then_some(child))
}

fn include_app_name(facts: &Facts, roots: &[String], child: &str) -> Result<bool, Stop> {
    let FileState::Read { path, scope } = file_state(facts, roots, child)? else { return Ok(false) };
    if super::settings_binding::star_import(facts, path, &scope)?
        || super::namespace_written(facts, path, &scope)?
        || super::python_withheld(facts, VIEW_KINDS, path, &scope, Some("app_name"), &[])?.is_some()
    {
        return Ok(false);
    }
    let Some(binding) = bound_once(facts, path, &scope, "app_name")? else { return Ok(false) };
    if facts.s(binding, "construct")? != Some("assign") {
        return Ok(false);
    }
    let Some(id) = facts.s(binding, "statement")? else { return Ok(false) };
    let Some(statement) = facts.by_id("syn.statement", id)? else { return Ok(false) };
    let Some(lit) = super::value_literal(facts, statement)? else { return Ok(false) };
    Ok(lit.status == Status::Known
        && facts.s(lit, "literal_type")? == Some("str")
        && facts.s(lit, "value_str")?.is_some_and(|s| !s.is_empty()))
}

/// A view as read: its definition fact, the defining module's dotted name and its file.
pub(super) struct View<'a> {
    pub def: &'a Made,
    pub module: String,
    pub path: &'a str,
}

/// An entry's second argument read as a view, or the reason of the gap view_unresolved: (a) a plain name V, bound once
/// at the URL module's scope by a `def` there, or by a from-import whose target is the name N of a module M with a
/// file (M.N having no file), N bound once at M's scope by a `def`; (b) `A.V`, A bound once by a from-import whose
/// target M.N is a module with a file, or by `import A` of a module A with a file, V bound once there by a `def`.
pub(super) fn read_view<'a>(
    facts: &Facts<'a>,
    roots: &[String],
    url_module: &str,
    path: &'a str,
    scope: &str,
    a: &'a Made,
) -> Result<Result<View<'a>, &'a str>, Stop> {
    let vk = if super::kind_decl(facts.kinds, super::ASSUMED_SHAPE_KIND).is_some() {
        VIEW_KINDS_ASSUMED
    } else {
        VIEW_KINDS
    };
    if let Some(r) = super::python_withheld(facts, vk, path, scope, None, &[facts.id(a)?])? {
        return Ok(Err(r));
    }
    if !matches!(a.status, Status::Known) {
        return Ok(Err(UNSUPPORTED));
    }
    match (facts.s(a, "form")?, facts.i(a, "parts")?) {
        (Some("name"), Some(1)) => {
            let v = facts.s(a, "dotted")?.ok_or(Stop)?;
            let Some(b) = bound_once(facts, path, scope, v)? else { return Ok(Err(UNSUPPORTED)) };
            match facts.s(b, "construct")? {
                Some("function_def") => local_def(facts, path, scope, v, url_module.to_string()),
                Some("import_from") => {
                    let Some(i) = from_import_at(facts, path, b, v)? else { return Ok(Err(UNSUPPORTED)) };
                    let Some(m) = import_module(facts, path, i)? else { return Ok(Err(UNSUPPORTED)) };
                    let n = facts.s(i, "imported")?.ok_or(Stop)?;
                    match super::settings_binding::selected_file(facts, roots, &format!("{m}.{n}"))? {
                        Ok(_) => Ok(Err(UNSUPPORTED)),
                        Err((_, "missing_input")) => def_in(facts, roots, m, n),
                        Err((_, reason)) => Ok(Err(reason)),
                    }
                }
                _ => Ok(Err(UNSUPPORTED)),
            }
        }
        (Some("attribute_chain"), Some(2)) => {
            let (Some(root), Some(v)) = (facts.s(a, "root")?, facts.s(a, "last")?) else { return Ok(Err(UNSUPPORTED)) };
            let Some(b) = bound_once(facts, path, scope, root)? else { return Ok(Err(UNSUPPORTED)) };
            let module = match facts.s(b, "construct")? {
                Some("import_from") => {
                    let Some(i) = from_import_at(facts, path, b, root)? else { return Ok(Err(UNSUPPORTED)) };
                    let Some(m) = import_module(facts, path, i)? else { return Ok(Err(UNSUPPORTED)) };
                    let n = facts.s(i, "imported")?.ok_or(Stop)?;
                    format!("{m}.{n}")
                }
                Some("import") => {
                    let node = facts.i(b, "node")?.ok_or(Stop)?;
                    let Some(i) = facts.one_at("syn.import", path, node)? else { return Ok(Err(UNSUPPORTED)) };
                    if facts.s(i, "form")? != Some("import") || facts.s(i, "module")? != Some(root) || facts.s(i, "local")? != Some(root) {
                        return Ok(Err(UNSUPPORTED));
                    }
                    if import_module(facts, path, i)? != Some(root) {
                        return Ok(Err(UNSUPPORTED));
                    }
                    root.to_string()
                }
                _ => return Ok(Err(UNSUPPORTED)),
            };
            def_in(facts, roots, &module, v)
        }
        _ => Ok(Err(UNSUPPORTED)),
    }
}

/// A `def` of name N in module M: M's file's outcome FIRST (a file not read gives its own gap's reason; no file, the
/// gap); then N bound once at M's scope by a `def` that is an element of M's body.
fn def_in<'a>(facts: &Facts<'a>, roots: &[String], m: &str, n: &str) -> Result<Result<View<'a>, &'a str>, Stop> {
    match file_state(facts, roots, m)? {
        FileState::NoFile => Ok(Err(UNSUPPORTED)),
        FileState::Unread { reason } => Ok(Err(reason)),
        FileState::Read { path, scope } => local_def(facts, path, &scope, n, m.to_string()),
    }
}

/// The `def` or `async def` of N bound once at a file's module scope (read: its outcome was asked by the caller),
/// the syn.definition at the binding's own place.
fn local_def<'a>(facts: &Facts<'a>, path: &'a str, scope: &str, n: &str, module: String) -> Result<Result<View<'a>, &'a str>, Stop> {
    let Some(b) = bound_once(facts, path, scope, n)? else { return Ok(Err(UNSUPPORTED)) };
    if facts.s(b, "construct")? != Some("function_def") {
        return Ok(Err(UNSUPPORTED));
    }
    let node = facts.i(b, "node")?.ok_or(Stop)?;
    let Some(def) = facts.one_at("syn.definition", path, node)? else { return Ok(Err(UNSUPPORTED)) };
    if !matches!(def.status, Status::Known) || facts.s(def, "definition_kind")? != Some("function") || facts.s(def, "name")? != Some(n) {
        return Ok(Err(UNSUPPORTED));
    }
    let vk = if super::kind_decl(facts.kinds, super::ASSUMED_SHAPE_KIND).is_some() {
        VIEW_KINDS_ASSUMED
    } else {
        VIEW_KINDS
    };
    if let Some(r) = super::python_withheld(facts, vk, path, scope, Some(n), &[facts.id(b)?, facts.id(def)?])? {
        return Ok(Err(r));
    }
    if facts.i(def, "line")?.is_none() || facts.b(def, "is_async")?.is_none() {
        return Ok(Err(UNSUPPORTED));
    }
    Ok(Ok(View { def, module, path }))
}
