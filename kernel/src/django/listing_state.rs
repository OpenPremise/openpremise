//! django.listing_state: ONE fact for every input, always written, identity `doc` the literal `urls`. `routes_read`
//! gap where the URL group wrote any gap (a gap that withholds one of its kinds) or the settings state's
//! `settings_read` is gap; `entries` the url_entry facts; `not_plain` those not of the plain form
//! (`derived_read::plain_entry`); `repeated` the entries less their distinct route values; `unviewed` the entries of
//! target view with no view_ref of their module and index; `other_views` the views of none of the three footed forms
//! (`derived_read::View::other`), a view whose decorators are not read among them; `files_not_read` the
//! syn.file_outcome facts in the runtime scope, under a root or not, whose outcome is not `accepted`, so that no file left
//! unread is passed in silence, and besides one for each place (path, node) WHEREVER IT STANDS: at the path of a
//! file of the input the Python half read (a syn.file_outcome of outcome `accepted`), at a path of no accepted file
//! (a file of the input not accepted, a path outside the input, a folder), with no test of the declared roots, and
//! ONE place for a gap with no path (pysyn/imports.rs writes `pysyn.import_roots_not_read` of the input's extent
//! where the declaration's `import_roots` is present and not of the form), where the Python half wrote a gap that
//! withholds the import target's kind (`syn.import_target`) or no kind, WHATEVER ITS CONSTRUCT: the half writes
//! many for an import whose target it withholds (pysyn/imports.rs writes its own, and copies the construct of any
//! gap it meets, `module_shadowed` among them; pysyn/dynamic.rs writes `import_dynamic`), and none may pass in
//! silence. A place
//! counts in `files_not_read` where one of its gaps is one that a file SENT mends (`SENDING_MENDS`, by construct and
//! reason: `import_of_module_of_input_not_in_folder` with reason `unread`, a module a read file imports and the input
//! does not hold; `import_of_unread_file_of_input` with reason `unread` or `unsupported`, a listed file on the way
//! that no root covers, an unread initialiser, a compiled or bytecode file standing alone); every other counted place
//! counts in `imports_not_modelled`, an import whose files were sent and read and which the half does not model (a
//! bare folder, another spelling, a name with two candidates, a module below the top, import roots not read, a
//! reason absent or of another word, a construct absent). A construct is left out only by name (`LEFT_OUT`, a
//! sentence for each). The places are counted once each, by path and node, and a place counts in one of the two,
//! never both: in `files_not_read` where any of its counted gaps is one a file sent mends, else in
//! `imports_not_modelled`. Stops: those of the folder (mod.rs), and a settings state fact that does
//! not stand once (a fault of ours: its step is called first).

use std::collections::{BTreeMap, BTreeSet};

use super::derived_read;
use super::{Draft, Facts, Gap, bare_gap, finish, gap, int, str_v};
use crate::trunk::step::{Handed, Returned, Stop};

pub const KIND: &str = "django.listing_state";

/// Gap construct written when a declared settings module matches no read file and a read file's module name
/// ends in `.M` (missing import_roots).
const BELOW_TOP: &str = "django.declared_module_below_top";

/// The gaps a file sent mends, by construct and reason, as pysyn/imports.rs writes them: a module beneath a package
/// of the input, or beside a read module file, or imported only for its effect, that the listing holds nothing for
/// (`unread`: the module's file, sent, mends it); a listed file on the way that no root reads, a folder of listed
/// files none read, a listing not whole (`unread`), or a compiled or bytecode file standing alone (`unsupported`:
/// the source file, sent, is read). Every other counted place is an import the half does not model.
const SENDING_MENDS: [(&str, &[&str]); 2] = [
    ("pysyn.import_of_module_of_input_not_in_folder", &["unread"]),
    ("pysyn.import_of_unread_file_of_input", &["unread", "unsupported"]),
];

/// The constructs left out of the count, by name, each with its sentence and a row that shows it bars nothing (a gap
/// of it at an import whose target the reading still has): none.
const LEFT_OUT: [&str; 0] = [];

/// The kind an import gap withholds.
const IMPORT_TARGET: &str = "syn.import_target";

/// The step.
pub fn make(given: &Handed) -> Returned {
    let p = super::input(given)?;
    let facts = Facts::runtime(given);
    let ss = derived_read::the_one(&facts, super::settings_state::KIND)?;
    let settings_gap = facts.s(ss, "settings_read")? != Some("complete");
    let routes_gap = settings_gap || derived_read::url_gap(&facts)?;
    let entries = facts.of(super::url_entry::KIND);
    let mut not_plain = 0i64;
    let mut routes: BTreeSet<Option<&str>> = BTreeSet::new();
    let mut views: BTreeSet<(Option<&str>, Option<i64>)> = BTreeSet::new();
    for v in facts.of(super::view_ref::KIND) {
        views.insert((facts.s(v, "module")?, facts.i(v, "index")?));
    }
    let mut unviewed = 0i64;
    for e in entries {
        if !derived_read::plain_entry(&facts, e)? {
            not_plain += 1;
        }
        routes.insert(facts.s(e, "route_value")?);
        if facts.s(e, "target")? == Some("view") && !views.contains(&(facts.s(e, "module")?, facts.i(e, "index")?)) {
            unviewed += 1;
        }
    }
    let other = derived_read::views(&facts, p)?.iter().filter(|v| v.other()).count() as i64;
    let mut files_not_read = 0i64;
    for f in facts.of("syn.file_outcome") {
        if facts.s(f, "outcome")? != Some(super::ACCEPTED) {
            files_not_read += 1;
        }
    }
    // every place in the runtime index (read or not, no test of the declared roots), and one place for
    // a gap with no path, where the half wrote a gap that withholds the import target's kind, or no kind, whatever
    // its construct (none left out by name): a file not read where one of its gaps is one a file sent mends (its
    // construct and its reason), else an import not modelled. A place is true where any of its gaps is one that
    // sending mends
    let gk = super::gap_kind(facts.kinds)?;
    let mut places: BTreeMap<(Option<&str>, Option<i64>), bool> = BTreeMap::new();
    for g in facts.of(gk) {
        if !matches!(facts.s(g, "withholds_kind")?, None | Some(IMPORT_TARGET)) {
            continue;
        }
        let construct = facts.s(g, "construct")?;
        if construct.is_some_and(|c| LEFT_OUT.contains(&c)) {
            continue;
        }
        // a gap counts at its place whatever its path: a read file's, no accepted file's, or none (one place)
        let path = facts.s(g, "path")?;
        let reason = facts.s(g, "gap_reason")?;
        let sent_mends = SENDING_MENDS
            .iter()
            .any(|(c, rs)| construct == Some(*c) && reason.is_some_and(|r| rs.contains(&r)));
        let node = if path.is_some() { facts.i(g, "node")? } else { None };
        let place = places.entry((path, node)).or_insert(false);
        *place = *place || sent_mends;
    }
    let left_out = places.values().filter(|m| **m).count() as i64;
    files_not_read += left_out;
    let mut imports_not_modelled = places.len() as i64 - left_out;
    // When settings and all routed views were read whole and every file/import gap carries a path (i.e. auxiliary
    // unread files or unread imports, not pathless `import_roots_not_read`), defer them to `entry_guard.rs` so
    // read-contradicts checks run first (PS5) and surviving entries emit `auxiliary_file_unread` / `import_unread`.
    let defer_to_assumed = super::kind_decl(facts.kinds, super::ASSUMED_SHAPE_KIND).is_some()
        && !routes_gap
        && super::urls_read::required_unread(&facts)?.is_empty()
        && !entries.is_empty()
        && not_plain == 0
        && entries.len() == routes.len()
        && unviewed == 0
        && places.keys().all(|(path, _)| path.is_some());
    if defer_to_assumed {
        files_not_read = 0;
        imports_not_modelled = 0;
    }
    let values = vec![
        ("doc", str_v("urls")),
        ("routes_read", str_v(if routes_gap { "gap" } else { "complete" })),
        ("entries", int(entries.len() as i64)),
        ("not_plain", int(not_plain)),
        ("repeated", int(entries.len() as i64 - routes.len() as i64)),
        ("unviewed", int(unviewed)),
        ("other_views", int(other)),
        ("files_not_read", int(files_not_read)),
        ("imports_not_modelled", int(imports_not_modelled)),
    ];
    let mut out = vec![Draft::known(KIND, values)];
    if settings_gap {
        for (module, path, decl_id) in below_top_candidates(&facts)? {
            let mut g: Gap = bare_gap(BELOW_TOP, KIND, "input", "missing_input");
            g.withholds_name = str_v(&module);
            g.withholds_path = str_v(&path);
            g.met_by = Some((super::decl_settings_module::KIND, decl_id));
            out.push(gap(facts.kinds, g)?);
        }
    }
    finish(given.kinds, out)
}

/// For each declared settings module M that matches no read file's module name, return sorted unique
/// `(M, path, decl_id)` entries for every read file whose module name ends in `.M`.
fn below_top_candidates(facts: &Facts) -> Result<Vec<(String, String, String)>, Stop> {
    let mut exact_modules: BTreeSet<&str> = BTreeSet::new();
    let mut read_modules: Vec<(&str, &str)> = Vec::new();
    for f in facts.of("pysyn.module_name") {
        if let (Some(m), Some(path)) = (facts.s(f, "module")?, facts.s(f, "path")?) {
            exact_modules.insert(m);
            read_modules.push((m, path));
        }
    }
    let mut seen: BTreeMap<(String, String), String> = BTreeMap::new();
    for d in facts.of(super::decl_settings_module::KIND) {
        let Some(m) = facts.s(d, "module")? else { continue };
        if m.is_empty() || exact_modules.contains(m) {
            continue;
        }
        let decl_id = facts.id(d)?;
        let suffix = format!(".{m}");
        for &(rm, path) in &read_modules {
            if rm.ends_with(&suffix) {
                seen.entry((m.to_string(), path.to_string())).or_insert_with(|| decl_id.clone());
            }
        }
    }
    Ok(seen.into_iter().map(|((m, p), did)| (m, p, did)).collect())
}

/// Collect `auxiliary_file_unread` and `import_unread` assumption sites corresponding to the deferred listing gaps.
/// Returns `(general_sites, outside_logging_import_sites)` so `entry_guard` retains outside-logging import sites
/// for any entry that does not carry a `logging-call-returns` site on the same path.
pub(super) fn auxiliary_assumed_sites(
    facts: &Facts,
    excluded_shadow_paths: &BTreeSet<String>,
    outside_logging: bool,
) -> Result<(Vec<super::AssumedSite>, Vec<super::AssumedSite>), crate::trunk::step::Stop> {
    let mut out = Vec::new();
    let mut logging_sites = Vec::new();
    for f in facts.of("syn.file_outcome") {
        if facts.s(f, "outcome")? != Some(super::ACCEPTED) {
            if let Some(path) = facts.s(f, "path")? {
                if !excluded_shadow_paths.contains(path) {
                    out.push(super::AssumedSite {
                        shape: super::SHAPE_AUXILIARY_FILE_UNREAD,
                        path: path.to_string(),
                        line: 0,
                    });
                }
            }
        }
    }
    let gk = super::gap_kind(facts.kinds)?;
    for g in facts.of(gk) {
        if !matches!(facts.s(g, "withholds_kind")?, None | Some(IMPORT_TARGET)) {
            continue;
        }
        let construct = facts.s(g, "construct")?;
        if construct.is_some_and(|c| LEFT_OUT.contains(&c)) {
            continue;
        }
        let Some(path) = facts.s(g, "path")? else { continue };
        // When an outside-root `django/` package triggers a `syn.import_target` gap on an absolute `django.*`
        // import, `local_package_shadow_unreached` already names the outside-root `django/` path; avoid emitting
        // a duplicate `import_unread` site on the importing file.
        if !excluded_shadow_paths.is_empty() {
            if let Some(node) = facts.i(g, "node")? {
                let is_django_import = facts.at("syn.import", path, node)?.iter().any(|imp| {
                    facts.i(imp, "level").ok().flatten() == Some(0)
                        && facts.s(imp, "module").ok().flatten().is_some_and(|m| m == "django" || m.starts_with("django."))
                });
                if is_django_import {
                    continue;
                }
            }
        }
        let line = match facts.i(g, "line")? {
            Some(l) if l > 0 => l,
            _ => facts
                .i(g, "node")?
                .and_then(|node| facts.at("syn.import", path, node).ok())
                .and_then(|imps| imps.first().and_then(|imp| facts.i(imp, "line").ok().flatten()))
                .unwrap_or(0)
                .max(0),
        };
        let shape = if construct == Some("pysyn.import_of_unread_file_of_input") {
            super::SHAPE_AUXILIARY_FILE_UNREAD
        } else {
            super::SHAPE_IMPORT_UNREAD
        };
        let site = super::AssumedSite { shape, path: path.to_string(), line };
        let is_logging_import = outside_logging
            && matches!(construct, Some("pysyn.module_below_top" | "pysyn.import_of_unread_file_of_input"))
            && facts.i(g, "node")?.is_some_and(|node| {
                facts.at("syn.import", path, node).ok().is_some_and(|imps| {
                    imps.iter().any(|imp| {
                        facts.i(imp, "level").ok().flatten() == Some(0)
                            && facts.s(imp, "module").ok().flatten() == Some("logging")
                    })
                })
            });
        if is_logging_import {
            logging_sites.push(site);
        } else {
            out.push(site);
        }
    }
    out.sort();
    out.dedup();
    logging_sites.sort();
    logging_sites.dedup();
    Ok((out, logging_sites))
}
