//! django.urlconf_list, and every gap that withholds it: django.urlconf_form_outside, django.root_urlconf_unread and
//! django.include_target_unread of extent module. All are made by this one step, since a gap of an extent wider
//! than a fact made by a later step is held against this kind's facts by its key, and this kind declares no `name`.
//!
//! THE ROOT IS NEVER SILENT. For each module of THE NAMED SET (mod.rs `named_set`), in its order, exactly one of
//! two stands: its root is queued, or one django.root_urlconf_unread (extent input) names it, by its file's path
//! (`withholds_path`) where it has a file and by the fact that named it (its ground) where it has none. The reason:
//! `missing_input` where it has no file; the reason of the file's own gap where its file is not read; `ambiguous`
//! where the set holds two or more modules (none is read); where it is the one module read, `unsupported` for a
//! ROOT_URLCONF binding not of form str, the reason of the settings group's settings_value_unread gap on the name,
//! and where it binds no ROOT_URLCONF at all, `unsupported` with a star import at its module scope and
//! `missing_input` without. Where the set is empty, ONE such gap naming no module, `missing_input`.
//!
//! THE URL MODULES READ: every module that is the `value_str` of a settings_binding fact named ROOT_URLCONF of form
//! str of the module read, in the order those facts were made; then every module that is the `child_module` an include of an entry of
//! a module read gives (read by the shared reader exactly as the edges' step reads it), in the order met; each read
//! once. For each, ITS FILE'S OUTCOME FIRST (`urls_read::file_state`): no file gives, for a ROOT_URLCONF that names
//! it, one django.root_urlconf_unread (extent input, `withholds_name` the module, `missing_input`), and for an
//! include that names it, one django.include_target_unread (withholds django.urlconf_list, extent module,
//! `withholds_name` the module, ground the include_edge fact, `missing_input`); a file not read gives the same gaps
//! with the reason of the file's own gap. A file read gives one fact where the shared reader reads its list, and one
//! django.urlconf_form_outside (extent module, `withholds_path` the file) otherwise. Stops: those of the folder
//! (mod.rs).
//!
//! A FILE UNDER A ROOT THAT IS NOT READ WITHHOLDS EVERY LIST (`urls_read::first_unread`): where any Python file of
//! the input under a declared root is not read, a URL module whose own file is read gives no list and one
//! django.urlconf_form_outside (extent module, `withholds_path` its file), the reason the unread file's own gap's,
//! its ground that file's syn.file_outcome (the first in the order of their paths). This is asked before the list's
//! own file is read, as the paper's paragraph writes the gap "for each URL module read"; so nothing is looked for
//! under the list, and no child is queued. A URL module whose own file is not read keeps its own gap above.
//!
//! THE LIST'S NAME TAKEN BY ANOTHER FILE (`urls_read::taken_elsewhere`): after the list's own file is read whole, a
//! list that another file under a root, that is read, takes by its name from this module is the same gap, with
//! `unsupported`, or the reason of a gap of the Python half over that file's reading.

use super::urls_read::{self, FileState, MISSING_INPUT, ROOT_URLCONF, UNSUPPORTED};
use super::{Draft, Facts, Gap, bare_gap, finish, gap, int, str_v};
use crate::trunk::step::{self, Handed, PyInput, Returned, Stop};

pub const KIND: &str = "django.urlconf_list";

const FORM_OUTSIDE: &str = "django.urlconf_form_outside";
const ROOT_UNREAD: &str = "django.root_urlconf_unread";
const TARGET_UNREAD: &str = "django.include_target_unread";
const SETTINGS_VALUE_UNREAD: &str = "django.settings_value_unread";
const AMBIGUOUS: &str = "ambiguous";

/// Who names a URL module: a ROOT_URLCONF binding, or an include of the entry (module, index).
#[derive(Clone)]
enum Origin {
    Root,
    Edge(String, i64),
}

/// The step.
pub fn make(given: &Handed) -> Returned {
    let p = super::input(given)?;
    let facts = Facts::runtime(given);
    let roots = super::roots(p);
    let mut out = Vec::new();
    let mut queue: Vec<(String, Origin)> = Vec::new();
    // THE ROOT IS NEVER SILENT: for each module of the named set (mod.rs `named_set`), its root is queued or one
    // root_urlconf_unread names it; where the set is empty, one names no module
    let (named, _) = super::named_set(&facts)?;
    if named.is_empty() {
        out.push(gap(facts.kinds, bare_gap(ROOT_UNREAD, KIND, "input", MISSING_INPUT))?);
    }
    let gk = super::gap_kind(facts.kinds)?;
    for n in &named {
        let path = match urls_read::file_state(&facts, &roots, n.module)? {
            FileState::NoFile => {
                out.push(settings_root_unread(&facts, n, None, MISSING_INPUT)?);
                continue;
            }
            FileState::Unread { reason } => {
                let path = super::settings_binding::file_of(&facts, &roots, n.module)?;
                out.push(settings_root_unread(&facts, n, path, reason)?);
                continue;
            }
            FileState::Read { path, .. } if named.len() > 1 => {
                out.push(settings_root_unread(&facts, n, Some(path), AMBIGUOUS)?);
                continue;
            }
            FileState::Read { path, .. } => path,
        };
        // the one module read: its ROOT_URLCONF binding, or the settings group's gap on the name, or neither
        let mut given_root = false;
        for b in facts.of(super::settings_binding::KIND) {
            if facts.s(b, "name")? != Some(ROOT_URLCONF) || facts.s(b, "settings_module")? != Some(n.module) {
                continue;
            }
            given_root = true;
            match (facts.s(b, "form")?, facts.s(b, "value_str")?) {
                (Some("str"), Some(m)) => queue.push((m.to_string(), Origin::Root)),
                _ => out.push(settings_root_unread(&facts, n, Some(path), UNSUPPORTED)?),
            }
        }
        for sg in facts.of(gk) {
            if facts.s(sg, "construct")? == Some(SETTINGS_VALUE_UNREAD)
                && facts.s(sg, "withholds_name")? == Some(ROOT_URLCONF)
                && facts.s(sg, "withholds_path")? == Some(path)
            {
                given_root = true;
                let reason = facts.s(sg, "gap_reason")?.unwrap_or(UNSUPPORTED);
                out.push(settings_root_unread(&facts, n, Some(path), reason)?);
            }
        }
        if !given_root {
            // read and not bound: the name may come through a star import or the module's own top-level __getattr__
            // or __dir__ (mod.rs `module_dunder_bound`); else it is not there
            let scope = super::module_scope(&facts, path)?.ok_or(Stop)?;
            let given_by_module = super::settings_binding::star_import(&facts, path, &scope)?
                || super::module_dunder_bound(&facts, path, &scope)?;
            let reason = if given_by_module { UNSUPPORTED } else { MISSING_INPUT };
            out.push(settings_root_unread(&facts, n, Some(path), reason)?);
        }
    }
    let unread = urls_read::first_unread(&facts, &roots)?;
    let mut read: Vec<String> = Vec::new();
    let mut qi = 0;
    while qi < queue.len() {
        let (m, origin) = queue[qi].clone();
        qi += 1;
        let reason = match urls_read::file_state(&facts, &roots, &m)? {
            FileState::NoFile => MISSING_INPUT,
            FileState::Unread { reason } => reason,
            FileState::Read { path, scope } => {
                if read.contains(&m) {
                    continue;
                }
                read.push(m.clone());
                if let Some((o, reason)) = unread {
                    // no list, so nothing is looked for under it: one gap, met by the unread file's outcome
                    let mut g: Gap = bare_gap(FORM_OUTSIDE, KIND, "module", reason);
                    g.withholds_path = str_v(path);
                    g.met_by = Some(("syn.file_outcome", facts.id(o)?));
                    out.push(gap(facts.kinds, g)?);
                    continue;
                }
                module(&facts, p, &roots, &m, path, &scope, &mut out, &mut queue)?;
                continue;
            }
        };
        out.push(not_read(&facts, &m, &origin, reason)?);
    }
    finish(given.kinds, out)
}

/// The gap django.root_urlconf_unread (extent input) that names a module of the named set that gives no root: by its
/// file's path where it has a file, and by the fact that named it (its ground) where it has none.
fn settings_root_unread(facts: &Facts, n: &super::NamedModule, path: Option<&str>, reason: &str) -> Result<Draft, Stop> {
    let mut g: Gap = bare_gap(ROOT_UNREAD, KIND, "input", reason);
    match path {
        Some(path) => g.withholds_path = str_v(path),
        None => {
            let kind = if n.named_at.kind == super::decl_settings_module::KIND {
                super::decl_settings_module::KIND
            } else {
                super::launcher_default::KIND
            };
            g.met_by = Some((kind, facts.id(n.named_at)?));
        }
    }
    gap(facts.kinds, g)
}

/// The gap of the place that named a module whose file is not there or was not read.
fn not_read(facts: &Facts, m: &str, origin: &Origin, reason: &str) -> Result<Draft, Stop> {
    let mut g: Gap = match origin {
        Origin::Root => bare_gap(ROOT_UNREAD, KIND, "input", reason),
        Origin::Edge(parent, index) => {
            let mut g = bare_gap(TARGET_UNREAD, KIND, "module", reason);
            let edge = super::include_edge::KIND;
            g.met_by = Some((edge, step::fact_id(facts.kinds, edge, &[str_v(parent), int(*index)])?));
            g
        }
    };
    g.withholds_name = str_v(m);
    gap(facts.kinds, g)
}

/// One URL module whose file was read: its list's fact or its gap, and the children its entries include.
fn module(
    facts: &Facts,
    p: &PyInput,
    roots: &[String],
    m: &str,
    path: &str,
    scope: &str,
    out: &mut Vec<Draft>,
    queue: &mut Vec<(String, Origin)>,
) -> Result<(), Stop> {
    // the list's own file first; then (eleventh save) no other file takes the list's name from this module
    // a namespace-writing site anywhere in the URL file withholds its urlpatterns (mod.rs `namespace_written`)
    if super::namespace_written(facts, path, scope)? {
        let mut g: Gap = bare_gap(FORM_OUTSIDE, KIND, "module", "unsupported");
        g.withholds_path = str_v(path);
        out.push(gap(facts.kinds, g)?);
        return Ok(());
    }
    let list = match urls_read::read_list(facts, path, scope)? {
        Ok(l) => urls_read::taken_elsewhere(facts, roots, m, path)?.map(|()| l),
        Err(reason) => Err(reason),
    };
    let list = match list {
        Ok(l) => l,
        Err(reason) => {
            let mut g: Gap = bare_gap(FORM_OUTSIDE, KIND, "module", reason);
            g.withholds_path = str_v(path);
            out.push(gap(facts.kinds, g)?);
            return Ok(());
        }
    };
    let [line, col, end_line, end_col] = super::span(facts, list.st)?;
    let (Some(line), Some(col), Some(end_line), Some(end_col)) = (line, col, end_line, end_col) else { return Err(Stop) };
    out.push(Draft::known(
        KIND,
        vec![
            ("module", str_v(m)),
            ("path", str_v(path)),
            ("line", int(line)),
            ("col", int(col)),
            ("end_line", int(end_line)),
            ("end_col", int(end_col)),
            ("form", str_v("literal_list")),
            ("entries", int(list.items.len() as i64)),
        ],
    ));
    for (i, it) in list.items.iter().enumerate() {
        if let Ok(e) = urls_read::read_entry(facts, p, path, scope, it)? {
            if let Some(inc) = e.include_call {
                if let Some(child) = urls_read::read_include(facts, roots, path, scope, inc)? {
                    queue.push((child, Origin::Edge(m.to_string(), i as i64)));
                }
            }
        }
    }
    Ok(())
}
