//! django.key_form: ONE fact (identity `doc` key), the form of the signing key the settings module the named set
//! reads binds, for the requirement that the signing key of every non-session credential resolves to a configuration
//! surface and never to a literal or a literal default in the repository (IDENT-8). It reads the Python half's syntax
//! facts and the settings group's facts and gaps. Its module-loading walk uses the supplied syntax trees and
//! resolved local import facts. It opens no file and calls no
//! function of the evaluator. It says what is written; it never says that a key is safe or that a requirement holds.
//!
//! THE FILE: the one module of the named set, read (mod.rs `settings_module_read`); where none is read, every operand
//! reads `not_read`. Of that file, at its module scope:
//!
//! `key_form`, the form of SECRET_KEY:
//! - `unread_module`: the file holds a star import at its module scope and binds SECRET_KEY nowhere, or binds it at a
//!   statement that does not stand after every star import of the module's body (each star import's statement an
//!   element of the module's own body, its `index` known); the value may come from a module this reading does not
//!   follow;
//! - `unread`: a namespace-writing site anywhere in the file, or a top-level binding of the module's own `__getattr__`
//!   or `__dir__` (mod.rs `namespace_written`, `module_dunder_bound`); a gap of the Python half that withholds what is
//!   read of the name (mod.rs `python_withheld`); SECRET_KEY bound but not at ONE statement of the module's own body
//!   by an assignment of the one plain name, standing nowhere else in the file but where it is read (`name_stands`: no
//!   other binding of it in any scope of the file, no `global` or `nonlocal` naming it, and every syn.reference rooted
//!   at it but the binding's own of context `load`); or a value of none of the forms below;
//! - `unbound`: the file binds SECRET_KEY nowhere and holds no star import;
//! - `literal`: the value is a nonempty literal string;
//! - `environment`: the value is:
//!   - `os.environ[K]` or `os.environ.get(K)` or `os.getenv(K)` with K a str literal and no default, `os` bound once
//!     by `import os`,
//!   - A phase that reads third-party configuration helpers needs their exact import and return contracts.
//! - `literal_default`: the supported environment lookup expressly supplies a literal default;
//!   a non-literal default or an unread provider is `unread`.
//!
//! `fallbacks_form`, SECRET_KEY_FALLBACKS, read under the same effective-binding discipline as SECRET_KEY:
//! - `unread`: namespace write, module dunder, multiple/non-module-body/rebound bindings, star import without a
//!   following sole binding (or star import after the binding), non-star Python gap withholding it, or a non-literal /
//!   dynamic list element;
//! - `unbound`: bound nowhere in the file and no star import, namespace write, dunder, or withholding gap;
//! - `empty`: sole effective module-body binding is an empty list or tuple literal (`[]` / `()`);
//! - `literal`: sole effective module-body binding is a list or tuple holding a literal text key.
//!
//! `key_issuer`, whether the input issues a non-session credential keyed by SECRET_KEY:
//! - `auth_app`: INSTALLED_APPS read whole and contains `django.contrib.auth` or `django.contrib.auth.apps.AuthConfig`;
//! - `signing`: a module loaded through the selected application entry holds an actual read call to `django.core.signing` (`Signer`,
//!   `TimestampSigner`, `dumps`, `loads`, `get_cookie_signer`), resolved through a `django.core.signing` import (a bare
//!   import with no call is NOT `signing`);
//! - `none`: INSTALLED_APPS read whole without any `django.contrib.auth*` entry, zero `django.core.signing` calls,
//!   every file under a declared root accepted, zero `syn.dynamic_site`, zero star imports under roots, zero
//!   withholding Python gaps on imports/calls/refs/bindings/statements under roots, and all imports/calls known;
//! - `unread`: otherwise.
//!
//! `path`, `line`, `col`, `end_line`, `end_col`: THE PRIMARY CONTRADICTION OR KEY PLACE — when `key_form` is `literal`
//! or `literal_default`, the SECRET_KEY binding statement; else when `fallbacks_form` is `literal`, the
//! SECRET_KEY_FALLBACKS binding statement; else when `key_form` is `environment`, the SECRET_KEY binding statement;
//! null otherwise.
//! `fallbacks_path`, `fallbacks_line`, `fallbacks_col`, `fallbacks_end_line`, `fallbacks_end_col`: the statement span
//! of the effective SECRET_KEY_FALLBACKS binding when read (`empty` or `literal`), null otherwise.
//!
//! Where the checked list does not declare django.key_form (a profile folder laid before it), the step writes nothing.
//! Stops: those of the folder.

mod activation;

use std::collections::{BTreeMap, BTreeSet};

use super::{Draft, Facts, finish, int, str_v};
use crate::json::Value;
use crate::trunk::step::{Handed, Made, PyInput, Returned, Status, Stop};

pub const KIND: &str = "django.key_form";
const ASSUMPTION_KIND: &str = "django.key_form_assumption";
const UNREAD_KEY_IMPORT: &str = "unread_settings_key_import";

const KEY: &str = "SECRET_KEY";
const FALLBACKS: &str = "SECRET_KEY_FALLBACKS";
const APPS: &str = "INSTALLED_APPS";
const AUTH_APP: &str = "django.contrib.auth";
const AUTH_APP_CONFIG: &str = "django.contrib.auth.apps.AuthConfig";
const NOT_READ: &str = "not_read";

const SIGNING_CALLABLES: &[&str] = &[
    "Signer",
    "TimestampSigner",
    "dumps",
    "loads",
    "get_cookie_signer",
];

/// The Python half's syntax kinds whose gap withholds what this reading reads of a setting or issuer census.
const READ_KINDS: &[&str] = &[
    "syn.binding",
    "syn.binding_count",
    "syn.statement",
    "syn.enclosure",
    "syn.literal",
    "syn.reference",
    "syn.call",
    "syn.call_argument",
    "syn.import",
    "syn.binding_site",
    "pysyn.scope_declaration",
];

const ISSUER_GAP_KINDS: &[&str] = &[
    "syn.import",
    "syn.call",
    "syn.reference",
    "syn.binding",
    "syn.statement",
    "syn.call_argument",
    "syn.enclosure",
    "syn.binding_site",
    "syn.import_target",
];

/// THE STAR IMPORT's OWN GAP: the Python half writes `pysyn.star_import` over the module scope where a star import
/// stands, withholding its bindings; this reading reads that import itself (`unread_module` / `unread`), so that gap
/// is not read again here.
const STAR_GAP: &str = "pysyn.star_import";

/// Whether a gap of the Python half other than the star import's own withholds what is read of a name.
fn key_withheld(
    facts: &Facts,
    path: &str,
    scope: &str,
    name: Option<&str>,
    read: &[String],
) -> Result<bool, Stop> {
    let gk = super::gap_kind(facts.kinds)?;
    for g in facts.of(gk) {
        let Some(k) = facts.s(g, "withholds_kind")? else {
            continue;
        };
        if !READ_KINDS.contains(&k) || facts.s(g, "construct")? == Some(STAR_GAP) {
            continue;
        }
        let hit = match facts.s(g, "extent")? {
            Some("fact") => facts
                .s(g, "withholds_fact")?
                .is_some_and(|f| read.iter().any(|r| r == f)),
            Some("name_in_scope") => {
                facts.s(g, "withholds_scope")? == Some(scope)
                    && name.is_some()
                    && facts.s(g, "withholds_name")? == name
            }
            Some("scope") => facts.s(g, "withholds_scope")? == Some(scope),
            Some("file") | Some("module") => facts.s(g, "withholds_path")? == Some(path),
            _ => true,
        };
        if hit {
            return Ok(true);
        }
    }
    Ok(false)
}

fn stmt_place(facts: &Facts, path: &str, st: Option<&Made>) -> Result<[Value; 5], Stop> {
    if let Some(st) = st {
        if let [Some(l), Some(c), Some(el), Some(ec)] = super::span(facts, st)? {
            return Ok([str_v(path), int(l), int(c), int(el), int(ec)]);
        }
    }
    Ok([
        Value::Null,
        Value::Null,
        Value::Null,
        Value::Null,
        Value::Null,
    ])
}

fn position(facts: &Facts, at: Option<(&str, &Made)>) -> Result<[Value; 5], Stop> {
    match at {
        Some((path, row)) => stmt_place(facts, path, Some(row)),
        None => stmt_place(facts, "", None),
    }
}

fn django_release<'a>(facts: &Facts<'a>) -> Result<Option<&'a str>, Stop> {
    for &pin in facts.of("pysyn.pinned_package") {
        if pin.status == Status::Known && facts.s(pin, "package")? == Some("django") {
            return facts.s(pin, "release");
        }
    }
    Ok(None)
}

fn stock_django(facts: &Facts) -> Result<bool, Stop> {
    for &row in facts.of("pysyn.module_name") {
        if facts
            .s(row, "module")?
            .is_some_and(|m| m == "django" || m.starts_with("django."))
        {
            return Ok(false);
        }
    }
    Ok(django_release(facts)?.is_some_and(|release| {
        release == "5.2"
            || release
                .strip_prefix("5.2.")
                .and_then(|patch| patch.parse::<u8>().ok())
                .is_some_and(|patch| (1..=19).contains(&patch) && release == format!("5.2.{patch}"))
    }))
}

/// The step.
pub fn make(given: &Handed) -> Returned {
    let p = super::input(given)?;
    if super::kind_decl(given.kinds, KIND).is_none() {
        return finish(given.kinds, Vec::new());
    }
    let facts = Facts::new(given).with_indexed_lookups();
    let roots = super::roots(p);
    let settings = super::settings_module_read(&facts, &roots)?;
    let entry = settings.as_ref().map(|(module, path, _, _)| (*module, *path));
    let apps = match installed_apps(&facts)? {
        None => match settings.as_ref() {
            Some((_, path, scope, _)) => apps_after_star(&facts, path, scope)?,
            None => None,
        },
        apps => apps,
    };
    let stock_django = stock_django(&facts)? && !super::library_shadowed(&facts, p, "django")?;
    let registry_read = stock_django && apps.as_deref().is_some_and(activation::registry_read);
    let selected_import = match settings.as_ref() {
        Some((_, path, scope, _)) if super::kind_decl(given.kinds, ASSUMPTION_KIND).is_some() =>
            unread_key_import(&facts, path, scope)?,
        _ => None,
    };
    let application = activation::from_settings(&facts, p, &roots, entry, registry_read, selected_import)?;
    let mut signing = signing_calls(&facts, &roots, &application.entered)?;
    if !stock_django && (signing.read || signing.unread) {
        signing = Signing {
            unread: true,
            ..Signing::default()
        };
    }
    let installed_auth = stock_django
        && apps.as_ref().is_some_and(|items| {
            items
                .iter()
                .any(|item| matches!(*item, AUTH_APP | AUTH_APP_CONFIG))
        });
    let auth = installed_auth && registry_read && application.settings_loaded;
    let auth_under_condition = installed_auth && application.settings_under_condition;
    let apps_complete = registry_read && (application.settings_loaded || auth_under_condition);
    let settings_key = auth || auth_under_condition || signing.settings_key;
    let settings_fallbacks = auth || auth_under_condition || signing.settings_fallbacks;
    let assumption = selected_import.filter(|_| settings_key && apps_complete && !signing.unread);
    let complete = issuer_census_complete(&facts, &roots, assumption)?;
    let mut issuer = if auth || auth_under_condition {
        "auth_app"
    } else if signing.read {
        "signing"
    } else if signing.suspect || installed_auth {
        "candidate"
    } else {
        "unread"
    };
    if issuer == "unread" && !signing.unread && apps_complete && complete {
        issuer = "none";
    }

    let mut key = if settings.is_some() {
        "unread"
    } else {
        NOT_READ
    };
    let mut fallbacks = if settings.is_some() {
        "empty"
    } else {
        NOT_READ
    };
    let mut key_at = None;
    let mut fb_at = None;
    if let Some((_, path, scope, _)) = &settings {
        let (form, statement) = key_form(&facts, p, path, scope)?;
        if settings_key || (matches!(issuer, "unread" | "candidate") && form == "unread_module") {
            key = form;
            key_at = statement.map(|st| (*path, st));
        }
        if settings_fallbacks {
            let (form, statement) = fallbacks_form(&facts, path, scope)?;
            fallbacks = form;
            fb_at = statement.map(|st| (*path, st));
        }
    }
    if (signing.unread || !complete || !apps_complete) && matches!(key, "environment" | "unbound") {
        key = "unread";
        key_at = None;
    }
    if let Some(at) = signing.literal_key {
        key = "literal";
        key_at = Some(at);
    }
    if let Some(at) = signing.literal_fallbacks {
        fallbacks = "literal";
        fb_at = Some(at);
    }
    let assumption =
        assumption.filter(|_| complete && key == "unread_module" && fallbacks == "empty");
    if assumption.is_some() {
        key = "assumed_environment";
    }
    let primary = if matches!(key, "literal" | "literal_default") {
        key_at
    } else if fallbacks == "literal" {
        fb_at
    } else if key == "environment" {
        key_at
    } else {
        None
    };
    let place = position(&facts, primary)?;
    let fb_place = position(&facts, fb_at)?;
    let [kp, kl, kc, kel, kec] = place;
    let [fp, fl, fc, fel, fec] = fb_place;
    let summary = Draft::known(
        KIND,
        vec![
            ("doc", str_v("key")),
            ("key_form", str_v(key)),
            ("fallbacks_form", str_v(fallbacks)),
            ("key_issuer", str_v(issuer)),
            ("path", kp),
            ("line", kl),
            ("col", kc),
            ("end_line", kel),
            ("end_col", kec),
            ("fallbacks_path", fp),
            ("fallbacks_line", fl),
            ("fallbacks_col", fc),
            ("fallbacks_end_line", fel),
            ("fallbacks_end_col", fec),
        ],
    );
    let mut rows = Vec::with_capacity(1 + usize::from(assumption.is_some()));
    if let Some((path, line)) = assumption {
        rows.push(Draft::known(
            ASSUMPTION_KIND,
            vec![
                ("shape", str_v(UNREAD_KEY_IMPORT)),
                ("path", str_v(path)),
                ("line", int(line)),
                ("on_kind", str_v(KIND)),
                ("on", Value::Str(super::draft_id(facts.kinds, &summary)?)),
            ],
        ));
    }
    rows.insert(0, summary);
    finish(given.kinds, rows)
}

/// Whether a star import, a namespace-writing site or a module dunder withholds what the file binds.
fn withheld_all(facts: &Facts, path: &str, scope: &str) -> Result<(bool, bool), Stop> {
    let star = super::settings_binding::star_import(facts, path, scope)?;
    let other = super::namespace_written(facts, path, scope)?
        || super::module_dunder_bound(facts, path, scope)?;
    Ok((star, other))
}

fn apps_after_star<'a>(
    facts: &Facts<'a>,
    path: &str,
    scope: &str,
) -> Result<Option<Vec<&'a str>>, Stop> {
    let (star, other) = withheld_all(facts, path, scope)?;
    if !star || other {
        return Ok(None);
    }
    let all = facts.bindings_named(path, APPS)?;
    let Some(st) = sole_statement(facts, path, scope, APPS, &all, true)? else {
        return Ok(None);
    };
    if !after_all_stars(facts, path, scope, st)? || reached(facts, path, st)? != Some(true) {
        return Ok(None);
    }
    let Some(node) = value_node(facts, path, st)? else {
        return Ok(None);
    };
    let Some(display) = facts.one_at("syn.literal", path, node)? else {
        return Ok(None);
    };
    if display.status != Status::Known
        || !matches!(facts.s(display, "literal_type")?, Some("list" | "tuple"))
    {
        return Ok(None);
    }
    let Some(entries) = super::display_items(facts, display)? else {
        return Ok(None);
    };
    let mut apps = Vec::new();
    for entry in entries {
        if entry.status != Status::Known || facts.s(entry, "literal_type")? != Some("str") {
            return Ok(None);
        }
        let Some(name) = facts.s(entry, "value_str")? else {
            return Ok(None);
        };
        apps.push(name);
    }
    Ok(Some(apps))
}

/// The only named subject assumption is a single, explicitly absent settings import.
fn unread_key_import<'a>(
    facts: &Facts<'a>,
    path: &'a str,
    scope: &str,
) -> Result<Option<(&'a str, i64)>, Stop> {
    if !facts.bindings_named(path, KEY)?.is_empty() {
        return Ok(None);
    }
    let mut package = None;
    for &row in facts.of("pysyn.module_name") {
        if row.status == Status::Known && facts.s(row, "path")? == Some(path) {
            package = facts
                .s(row, "module")?
                .and_then(|m| m.rsplit_once('.').map(|(parent, _)| parent));
        }
    }
    let Some(package) = package else {
        return Ok(None);
    };
    let mut selected = None;
    for &import in facts.of("syn.import") {
        if facts.s(import, "path")? != Some(path)
            || facts.s(import, "scope")? != Some(scope)
            || facts.s(import, "form")? != Some("star")
        {
            continue;
        }
        let (Some(module), Some(node), Some(line)) = (
            facts.s(import, "module")?,
            facts.i(import, "node")?,
            facts.i(import, "line")?,
        ) else {
            return Ok(None);
        };
        if selected.is_some()
            || import.status != Status::Known
            || facts.i(import, "level")? != Some(0)
            || module
                .rsplit_once('.')
                .is_none_or(|(parent, _)| parent != package)
            || import_target(facts, path, node)?.is_some()
        {
            return Ok(None);
        }
        for &row in facts.of("pysyn.module_name") {
            if facts.s(row, "module")? == Some(module) {
                return Ok(None);
            }
        }
        selected = Some(line);
    }
    let Some(line) = selected else {
        return Ok(None);
    };
    for &gap in facts.of(super::gap_kind(facts.kinds)?) {
        if facts.s(gap, "path")? == Some(path)
            && facts.i(gap, "line")? == Some(line)
            && facts.s(gap, "construct")? == Some("pysyn.import_of_module_of_input_not_in_folder")
            && facts.s(gap, "withholds_kind")? == Some("syn.import_target")
            && facts.s(gap, "gap_reason")? == Some("unread")
        {
            return Ok(Some((path, line)));
        }
    }
    Ok(None)
}

/// The form of SECRET_KEY in the settings file, and the statement it was read from where its value was read.
fn key_form<'a>(
    facts: &Facts<'a>,
    p: &PyInput,
    path: &str,
    scope: &str,
) -> Result<(&'static str, Option<&'a Made>), Stop> {
    let (star, other) = withheld_all(facts, path, scope)?;
    if other {
        return Ok(("unread", None));
    }
    let all = facts.bindings_named(path, KEY)?;
    if all.is_empty() {
        if key_withheld(facts, path, scope, Some(KEY), &[])? {
            return Ok(("unread", None));
        }
        return Ok((if star { "unread_module" } else { "unbound" }, None));
    }
    let Some(st) = sole_statement(facts, path, scope, KEY, &all, star)? else {
        return Ok(("unread", None));
    };
    if reached(facts, path, st)? != Some(true) {
        return Ok(("unread", None));
    }
    if star && !after_all_stars(facts, path, scope, st)? {
        return Ok(("unread_module", None));
    }
    let form = value_form(facts, p, path, scope, st)?;
    Ok((form, if form == "unread" { None } else { Some(st) }))
}

/// The effective form of SECRET_KEY_FALLBACKS in the settings file and its binding statement where read.
/// Uses the same single-effective-binding and star-import ordering discipline as `key_form`.
fn fallbacks_form<'a>(
    facts: &Facts<'a>,
    path: &str,
    scope: &str,
) -> Result<(&'static str, Option<&'a Made>), Stop> {
    let (star, other) = withheld_all(facts, path, scope)?;
    if other {
        return Ok(("unread", None));
    }
    let all = facts.bindings_named(path, FALLBACKS)?;
    if all.is_empty() {
        if key_withheld(facts, path, scope, Some(FALLBACKS), &[])? {
            return Ok(("unread", None));
        }
        return Ok((if star { "unread" } else { "unbound" }, None));
    }
    let Some(st) = sole_statement(facts, path, scope, FALLBACKS, &all, star)? else {
        return Ok(("unread", None));
    };
    if reached(facts, path, st)? != Some(true) {
        return Ok(("unread", None));
    }
    if star && !after_all_stars(facts, path, scope, st)? {
        return Ok(("unread", None));
    }
    // The list is mutable, and a use can hand it to code that replaces its contents.
    for &reference in facts.of("syn.reference") {
        if facts.s(reference, "path")? == Some(path)
            && facts.s(reference, "root")? == Some(FALLBACKS)
            && facts.s(reference, "context")? == Some("load")
        {
            return Ok(("unread", None));
        }
    }
    let Some(v) = value_node(facts, path, st)? else {
        return Ok(("unread", None));
    };
    for l in facts.at("syn.literal", path, v)? {
        if matches!(facts.v(l, "parent")?, Value::Null) && literal_key(facts, l)? {
            let lt = facts.s(l, "literal_type")?;
            let items = facts.i(l, "items")?;
            if matches!(lt, Some("list") | Some("tuple")) {
                if items == Some(0) {
                    return Ok(("empty", Some(st)));
                }
                if list_has_literal_key(facts, l)? {
                    return Ok(("literal", Some(st)));
                }
                return Ok(("unread", None));
            }
            return Ok(("unread", None));
        }
    }
    Ok(("unread", None))
}

fn after_all_stars(facts: &Facts, path: &str, scope: &str, st: &Made) -> Result<bool, Stop> {
    let Some(at) = facts.i(st, "index")? else {
        return Ok(false);
    };
    Ok(match star_indexes(facts, path, scope)? {
        Some(ix) => ix.iter().all(|i| *i < at),
        None => false,
    })
}

/// The statement of the one binding of `name`, where it is read: one binding in the file, known, its count
/// known, an assignment (plain or annotated) that is an element of the module's own body, its one target the
/// binding's own node, no other binding made by the statement, and the name standing nowhere else (`name_stands`).
fn sole_statement<'a>(
    facts: &Facts<'a>,
    path: &str,
    scope: &str,
    name: &str,
    all: &[&'a Made],
    star: bool,
) -> Result<Option<&'a Made>, Stop> {
    let [b] = all else { return Ok(None) };
    if !matches!(b.status, Status::Known)
        || facts.s(b, "scope")? != Some(scope)
        || facts.s(b, "written_in")? != Some(scope)
    {
        return Ok(None);
    }
    let mut count = None;
    for c in facts.of("syn.binding_count") {
        if facts.s(c, "scope")? == Some(scope) && facts.s(c, "name")? == Some(name) {
            count = facts.i(c, "count")?;
        }
    }
    let count_ok = count == Some(1) || (star && count.is_none());
    if !count_ok
        || !matches!(
            facts.s(b, "construct")?,
            Some("assign") | Some("annotated_assign")
        )
    {
        return Ok(None);
    }
    let Some(sid) = facts.s(b, "statement")? else {
        return Ok(None);
    };
    let Some(st) = facts.by_id("syn.statement", sid)? else {
        return Ok(None);
    };
    if !super::in_module_body(facts, st)? {
        return Ok(None);
    }
    let (Some(sn), Some(bn)) = (facts.i(st, "node")?, facts.i(b, "node")?) else {
        return Ok(None);
    };
    let field = if facts.s(st, "statement_class")? == Some("AnnAssign") {
        "target"
    } else {
        "targets"
    };
    let st_node = node_id(facts, path, sn)?;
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
    let [t] = targets.as_slice() else {
        return Ok(None);
    };
    if facts.s(t, "inner")? != Some(node_id(facts, path, bn)?.as_str()) {
        return Ok(None);
    }
    for other in facts.of("syn.binding") {
        if facts.s(other, "path")? == Some(path)
            && facts.s(other, "statement")? == Some(sid)
            && !std::ptr::eq(*other, *b)
        {
            return Ok(None);
        }
    }
    if !name_stands(facts, path, name, bn)? {
        return Ok(None);
    }
    let read = vec![facts.id(b)?, facts.id(st)?];
    if key_withheld(facts, path, scope, Some(name), &read)? {
        return Ok(None);
    }
    Ok(Some(st))
}

/// Whether `name` stands in the file at its one binding and in reads alone: every syn.reference rooted at it but
/// the one at the binding's own node is of context load, and no pysyn.scope_declaration names it.
fn name_stands(facts: &Facts, path: &str, name: &str, bn: i64) -> Result<bool, Stop> {
    for r in facts.of("syn.reference") {
        if facts.s(r, "path")? == Some(path)
            && facts.s(r, "root")? == Some(name)
            && facts.i(r, "node")? != Some(bn)
            && facts.s(r, "context")? != Some("load")
        {
            return Ok(false);
        }
    }
    for d in facts.of("pysyn.scope_declaration") {
        if facts.s(d, "path")? == Some(path) && facts.s(d, "name")? == Some(name) {
            return Ok(false);
        }
    }
    Ok(true)
}

/// The `index` of each star import's statement in the module's own body; none where one is not known
/// (including a star import nested inside a conditional/block rather than directly in the module body).
fn star_indexes(facts: &Facts, path: &str, scope: &str) -> Result<Option<Vec<i64>>, Stop> {
    let mut out = Vec::new();
    for i in facts.of("syn.import") {
        if facts.s(i, "path")? != Some(path)
            || facts.s(i, "scope")? != Some(scope)
            || facts.s(i, "form")? != Some("star")
        {
            continue;
        }
        let (Some(imp_l), Some(imp_el)) = (facts.i(i, "line")?, facts.i(i, "end_line")?) else {
            return Ok(None);
        };
        let mut found = Vec::new();
        for st in facts.of("syn.statement") {
            if facts.s(st, "path")? == Some(path)
                && facts.s(st, "statement_class")? == Some("ImportFrom")
                && super::in_module_body(facts, st)?
            {
                if let (Some(sl), Some(sel)) = (facts.i(st, "line")?, facts.i(st, "end_line")?) {
                    if sl <= imp_l && imp_el <= sel {
                        found.push(*st);
                    }
                }
            }
        }
        let [st] = found.as_slice() else {
            return Ok(None);
        };
        let Some(x) = facts.i(st, "index")? else {
            return Ok(None);
        };
        out.push(x);
    }
    Ok(Some(out))
}

/// The syn.node id of a node of the file.
fn node_id(facts: &Facts, path: &str, n: i64) -> Result<String, Stop> {
    crate::trunk::step::fact_id(facts.kinds, "syn.node", &[str_v(path), int(n)])
}

/// The node of the statement's value: the one enclosure under the statement in the role `value` at distance one.
fn value_node(facts: &Facts, path: &str, st: &Made) -> Result<Option<i64>, Stop> {
    let Some(sn) = facts.i(st, "node")? else {
        return Ok(None);
    };
    let st_node = node_id(facts, path, sn)?;
    let mut found = Vec::new();
    for e in facts.of("syn.enclosure") {
        if facts.s(e, "path")? == Some(path)
            && facts.s(e, "ancestor")? == Some(st_node.as_str())
            && facts.s(e, "role")? == Some("value")
            && matches!(
                facts.s(e, "ancestor_class")?,
                Some("Assign") | Some("AnnAssign")
            )
            && facts.i(e, "distance")? == Some(1)
        {
            found.push(facts.i(e, "node")?);
        }
    }
    Ok(match found.as_slice() {
        [Some(n)] => Some(*n),
        _ => None,
    })
}

/// The form of the one statement's value.
fn value_form(facts: &Facts, p: &PyInput, path: &str, scope: &str, st: &Made) -> Result<&'static str, Stop> {
    let Some(v) = value_node(facts, path, st)? else {
        return Ok("unread");
    };
    // 1. Literal constant or display
    for l in facts.at("syn.literal", path, v)? {
        if matches!(facts.v(l, "parent")?, Value::Null) && matches!(l.status, Status::Known) {
            return Ok("literal");
        }
    }
    let os = match super::launcher_default::os_bound_once(facts, p, path)? {
        Some(id) if stock_os(facts, path, &id, st)? => Some(id),
        _ => None,
    };
    // 2. os.environ[K]
    if let Some(r) = facts.one_at("syn.reference", path, v)? {
        let ok = matches!(r.status, Status::Known)
            && facts.s(r, "form")? == Some("subscript_on_chain")
            && facts.s(r, "dotted")? == Some("os.environ")
            && facts.s(r, "context")? == Some("load")
            && facts.s(r, "key_str")?.is_some()
            && os.is_some()
            && links_to_name(facts, path, v, "os", os.as_deref())?;
        return Ok(if ok { "environment" } else { "unread" });
    }
    // 3. Calls to the interpreter’s written environment lookup forms.
    let Some(c) = facts.one_at("syn.call", path, v)? else {
        return Ok("unread");
    };
    if !matches!(c.status, Status::Known)
        || facts.b(c, "has_star")? != Some(false)
        || facts.b(c, "has_double_star")? != Some(false)
    {
        return Ok("unread");
    }
    let call_id = facts.id(c)?;
    if key_withheld(facts, path, scope, Some(KEY), &[call_id.clone()])? {
        return Ok("unread");
    }

    // 3a. os.environ.get(K[, D]) and os.getenv(K[, D])
    if let Some(ref os_bid) = os {
        if facts.s(c, "callee_form")? == Some("attribute_chain") {
            let parts = match facts.s(c, "dotted")? {
                Some("os.environ.get") => Some(3),
                Some("os.getenv") => Some(2),
                _ => None,
            };
            if let Some(parts) = parts {
                if facts.i(c, "parts")? == Some(parts)
                    && callee_links_name(facts, path, c, "os", os_bid)?
                {
                    return read_env_call_args(facts, c, &call_id);
                }
            }
        }
    }

    Ok("unread")
}

/// Read one standard-library lookup with a written key and an optional default.
fn read_env_call_args(facts: &Facts, c: &Made, call_id: &str) -> Result<&'static str, Stop> {
    let mut key = None;
    let mut default = None;
    let mut count = 0;
    for &arg in facts.of("syn.call_argument") {
        if facts.s(arg, "call")? != Some(call_id) {
            continue;
        }
        count += 1;
        if arg.status != Status::Known
            || facts.b(arg, "is_star")? != Some(false)
            || facts.b(arg, "is_double_star")? != Some(false)
        {
            return Ok("unread");
        }
        match (facts.i(arg, "position")?, facts.s(arg, "keyword")?) {
            (Some(0), None) if key.is_none() => key = Some(arg),
            (Some(1), None) | (None, Some("default")) if default.is_none() => default = Some(arg),
            _ => return Ok("unread"),
        }
    }
    if facts
        .i(c, "positional")?
        .zip(facts.i(c, "keywords")?)
        .map(|(p, k)| p + k)
        != Some(count)
    {
        return Ok("unread");
    }
    let Some(key) = key else { return Ok("unread") };
    if str_literal_value(facts, key)?.is_none() {
        return Ok("unread");
    }
    match default {
        None => Ok("environment"),
        Some(arg) => match known_literal(facts, arg)? {
            Some(value) if literal_key(facts, value)? => Ok("literal_default"),
            _ => Ok("unread"),
        },
    }
}

fn known_literal<'a>(facts: &Facts<'a>, arg: &'a Made) -> Result<Option<&'a Made>, Stop> {
    let Some(id) = facts.s(arg, "literal")? else {
        return Ok(None);
    };
    Ok(facts
        .by_id("syn.literal", id)?
        .filter(|literal| literal.status == Status::Known))
}

fn literal_key(facts: &Facts, value: &Made) -> Result<bool, Stop> {
    Ok(value.status == Status::Known
        && facts.s(value, "literal_type")? == Some("str")
        && facts
            .s(value, "value_str")?
            .is_some_and(|text| !text.is_empty()))
}

/// Return the known string value of a str-literal call argument, or None.
fn str_literal_value<'a>(facts: &Facts<'a>, a: &Made) -> Result<Option<&'a str>, Stop> {
    if facts.s(a, "form")? != Some("literal") {
        return Ok(None);
    }
    let Some(lid) = facts.s(a, "literal")? else {
        return Ok(None);
    };
    let Some(l) = facts.by_id("syn.literal", lid)? else {
        return Ok(None);
    };
    if matches!(l.status, Status::Known) && facts.s(l, "literal_type")? == Some("str") {
        return Ok(facts.s(l, "value_str")?);
    }
    Ok(None)
}

/// Whether the link reading, where it stands at a node and names `name`, names `target_site`.
fn links_to_name(
    facts: &Facts,
    path: &str,
    node: i64,
    name: &str,
    target_site: Option<&str>,
) -> Result<bool, Stop> {
    let Some(site) = facts.one_at("syn.binding_site", path, node)? else {
        return Ok(false);
    };
    Ok(site.status == Status::Known
        && facts.s(site, "name")? == Some(name)
        && facts.s(site, "site")? == target_site)
}

/// Whether the call's callee links to `target_site` for root `name`.
fn callee_links_name(
    facts: &Facts,
    path: &str,
    c: &Made,
    name: &str,
    target_site: &str,
) -> Result<bool, Stop> {
    let Some(cn) = facts.i(c, "node")? else {
        return Ok(false);
    };
    let call_node = node_id(facts, path, cn)?;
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
    let [Some(n)] = callee.as_slice() else {
        return Ok(false);
    };
    links_to_name(facts, path, *n, name, Some(target_site))
}

const SIGNING: &str = "django.core.signing";
const ALIAS_DEPTH: usize = 12;

enum Origin<'a> {
    Stock(String),
    Module(&'a str),
    Other,
    Unread,
}

fn import_target<'a>(facts: &Facts<'a>, path: &str, node: i64) -> Result<Option<&'a Made>, Stop> {
    let mut found = None;
    for &target in facts.of("syn.import_target") {
        if facts.s(target, "site_path")? == Some(path) && facts.i(target, "node")? == Some(node) {
            if found.is_some() || target.status != Status::Known {
                return Ok(None);
            }
            found = Some(target);
        }
    }
    Ok(found)
}

fn stock_os(facts: &Facts, path: &str, binding: &str, use_at: &Made) -> Result<bool, Stop> {
    let Some(binding) = facts.by_id("syn.binding", binding)? else {
        return Ok(false);
    };
    let Some(statement) = facts.s(binding, "statement")? else {
        return Ok(false);
    };
    let Some(statement) = facts.by_id("syn.statement", statement)? else {
        return Ok(false);
    };
    if !super::in_module_body(facts, statement)? || reached(facts, path, statement)? != Some(true) {
        return Ok(false);
    }
    for &reference in facts.of("syn.reference") {
        if facts.s(reference, "path")? == Some(path)
            && facts.s(reference, "context")? != Some("load")
            && matches!(
                facts.s(reference, "dotted")?,
                Some("os.environ" | "os.getenv")
            )
        {
            return Ok(false);
        }
    }
    let Some(node) = facts.i(binding, "node")? else {
        return Ok(false);
    };
    let Some(target) = import_target(facts, path, node)? else {
        return Ok(false);
    };
    Ok(facts.s(target, "module")? == Some("os")
        && facts.b(target, "outside_input")? == Some(true)
        && facts
            .i(binding, "line")?
            .zip(facts.i(use_at, "line")?)
            .is_some_and(|(a, b)| a < b))
}

fn enclosing_statement<'a>(
    facts: &Facts<'a>,
    path: &str,
    node: i64,
    statements: &BTreeMap<String, &'a Made>,
) -> Result<Option<&'a Made>, Stop> {
    let mut nearest = None;
    for edge in facts.at("syn.enclosure", path, node)? {
        if edge.status != Status::Known {
            continue;
        }
        let (Some(ancestor), Some(distance)) =
            (facts.s(edge, "ancestor")?, facts.i(edge, "distance")?)
        else {
            continue;
        };
        if nearest.is_some_and(|(d, _)| d <= distance) {
            continue;
        }
        if let Some(&statement) = statements.get(ancestor) {
            nearest = Some((distance, statement));
        }
    }
    Ok(nearest.map(|(_, st)| st))
}

fn statement_control<'a>(
    facts: &Facts<'a>,
    path: &str,
    st: &Made,
) -> Result<Option<&'a Made>, Stop> {
    let Some(node) = facts.i(st, "node")? else {
        return Ok(None);
    };
    Ok(facts
        .one_at("syn.control_reach", path, node)?
        .filter(|row| row.status == Status::Known))
}

fn reached(facts: &Facts, path: &str, st: &Made) -> Result<Option<bool>, Stop> {
    match statement_control(facts, path, st)? {
        Some(control) => facts.b(control, "reached"),
        None => Ok(None),
    }
}

/// The call is the value evaluated by a reached module statement. A function
/// body has its own entry, and a nested argument has an earlier evaluation
/// order this reader cannot establish.
fn direct_module_call(facts: &Facts, path: &str, call: &Made, st: &Made) -> Result<bool, Stop> {
    if st.status != Status::Known
        || !super::in_module_body(facts, st)?
        || !matches!(
            facts.s(st, "statement_class")?,
            Some("Assign" | "AnnAssign" | "Expr")
        )
    {
        return Ok(false);
    }
    let Some(control) = statement_control(facts, path, st)? else {
        return Ok(false);
    };
    if facts.b(control, "reached")? != Some(true)
        || facts.b(control, "passed_on_every_normal_path")? != Some(true)
        || facts.s(control, "body")?.is_some()
    {
        return Ok(false);
    }
    let (Some(call_node), Some(statement_node)) = (facts.i(call, "node")?, facts.i(st, "node")?)
    else {
        return Ok(false);
    };
    let statement = node_id(facts, path, statement_node)?;
    for edge in facts.at("syn.enclosure", path, call_node)? {
        if edge.status == Status::Known
            && facts.s(edge, "ancestor")? == Some(statement.as_str())
            && facts.s(edge, "role")? == Some("value")
            && facts.i(edge, "distance")? == Some(1)
        {
            return Ok(true);
        }
    }
    Ok(false)
}

fn dotted_ref<'a>(
    facts: &Facts<'a>,
    path: &'a str,
    r: &'a Made,
    depth: usize,
) -> Result<Origin<'a>, Stop> {
    if depth >= ALIAS_DEPTH {
        return Ok(Origin::Unread);
    }
    let (Some(node), Some(dotted)) = (facts.i(r, "node")?, facts.s(r, "dotted")?) else {
        return Ok(Origin::Other);
    };
    let Some(site) = facts.one_at("syn.binding_site", path, node)? else {
        return Ok(Origin::Other);
    };
    if site.status != Status::Known {
        return Ok(Origin::Unread);
    }
    let Some(binding) = facts.s(site, "site")? else {
        let Some(scope) = facts.s(site, "scope_found")? else {
            return Ok(Origin::Other);
        };
        let Some(name) = facts.s(site, "name")? else {
            return Ok(Origin::Other);
        };
        for b in facts.bindings_named(path, name)? {
            if facts.s(b, "scope")? == Some(scope)
                && !matches!(bound_origin(facts, b, depth + 1)?, Origin::Other)
            {
                return Ok(Origin::Unread);
            }
        }
        return Ok(Origin::Other);
    };
    let Some(binding) = facts.by_id("syn.binding", binding)? else {
        return Ok(Origin::Unread);
    };
    let origin = bound_origin(facts, binding, depth + 1)?;
    if matches!(origin, Origin::Other | Origin::Unread) {
        return Ok(origin);
    }
    if facts.s(r, "scope")? == facts.s(binding, "scope")?
        && facts
            .i(binding, "line")?
            .zip(facts.i(r, "line")?)
            .is_none_or(|(a, b)| a >= b)
    {
        return Ok(Origin::Unread);
    }
    let (_, tail) = dotted.split_once('.').unwrap_or((dotted, ""));
    suffix_origin(facts, origin, tail, depth + 1)
}

fn suffix_origin<'a>(
    facts: &Facts<'a>,
    origin: Origin<'a>,
    tail: &str,
    depth: usize,
) -> Result<Origin<'a>, Stop> {
    if tail.is_empty() {
        return Ok(origin);
    }
    match origin {
        Origin::Stock(base) => Ok(Origin::Stock(format!("{base}.{tail}"))),
        Origin::Module(path) => {
            let (root, rest) = tail.split_once('.').unwrap_or((tail, ""));
            let value = exported_origin(facts, path, root, depth)?;
            suffix_origin(facts, value, rest, depth + 1)
        }
        other => Ok(other),
    }
}

fn exported_origin<'a>(
    facts: &Facts<'a>,
    path: &'a str,
    name: &str,
    depth: usize,
) -> Result<Origin<'a>, Stop> {
    if depth >= ALIAS_DEPTH {
        return Ok(Origin::Unread);
    }
    let Some(scope) = super::module_scope(facts, path)? else {
        return Ok(Origin::Unread);
    };
    let all = facts.bindings_named(path, name)?;
    let mut candidates = Vec::new();
    for b in all {
        if facts.s(b, "scope")? == Some(scope.as_str()) {
            candidates.push(b);
        }
    }
    let [b] = candidates.as_slice() else {
        return Ok(if candidates.is_empty() {
            Origin::Other
        } else {
            Origin::Unread
        });
    };
    if super::python_withheld(facts, READ_KINDS, path, &scope, Some(name), &[facts.id(b)?])?
        .is_some()
    {
        return Ok(Origin::Unread);
    }
    bound_origin(facts, b, depth + 1)
}

fn bound_origin<'a>(facts: &Facts<'a>, b: &'a Made, depth: usize) -> Result<Origin<'a>, Stop> {
    if depth >= ALIAS_DEPTH || b.status != Status::Known {
        return Ok(Origin::Unread);
    }
    let (Some(path), Some(node)) = (facts.s(b, "path")?, facts.i(b, "node")?) else {
        return Ok(Origin::Unread);
    };
    let Some(sid) = facts.s(b, "statement")? else {
        return Ok(Origin::Other);
    };
    let Some(st) = facts.by_id("syn.statement", sid)? else {
        return Ok(Origin::Unread);
    };
    let construct = facts.s(b, "construct")?;
    let origin = match construct {
        Some("assign" | "annotated_assign") => {
            let Some(value) = value_node(facts, path, st)? else {
                return Ok(Origin::Other);
            };
            let Some(r) = facts.one_at("syn.reference", path, value)? else {
                return Ok(Origin::Other);
            };
            if !matches!(facts.s(r, "form")?, Some("name" | "attribute_chain")) {
                return Ok(Origin::Other);
            }
            dotted_ref(facts, path, r, depth + 1)?
        }
        Some("import" | "import_dotted_head" | "import_from") => {
            import_origin(facts, path, node, depth + 1)?
        }
        _ => Origin::Other,
    };
    if matches!(origin, Origin::Other | Origin::Unread) {
        return Ok(origin);
    }
    if facts.s(b, "via")? != Some("direct")
        || facts.s(st, "owner_statement")?.is_some()
        || reached(facts, path, st)? != Some(true)
    {
        return Ok(Origin::Unread);
    }
    Ok(origin)
}

fn import_origin<'a>(
    facts: &Facts<'a>,
    path: &'a str,
    node: i64,
    depth: usize,
) -> Result<Origin<'a>, Stop> {
    let Some(import) = facts.one_at("syn.import", path, node)? else {
        return Ok(Origin::Other);
    };
    let Some(module) = facts.s(import, "module")? else {
        return Ok(Origin::Other);
    };
    let taken = facts.s(import, "imported")?;
    let stock = module == SIGNING || (module == "django.core" && taken == Some("signing"));
    let Some(target) = import_target(facts, path, node)? else {
        return Ok(if stock { Origin::Unread } else { Origin::Other });
    };
    if facts.b(target, "outside_input")? == Some(true) {
        if !stock || facts.i(import, "level")? != Some(0) {
            return Ok(Origin::Other);
        }
        let qualified = if module == "django.core" {
            SIGNING.to_string()
        } else if let Some(name) = taken {
            format!("{SIGNING}.{name}")
        } else if facts.s(import, "form")? == Some("import") {
            "django".to_string()
        } else {
            SIGNING.to_string()
        };
        return Ok(Origin::Stock(qualified));
    }
    if stock {
        return Ok(Origin::Unread);
    }
    let Some(file) = facts.s(target, "path")? else {
        return Ok(Origin::Other);
    };
    if !super::file_read(facts, file)? {
        return Ok(Origin::Unread);
    }
    match taken {
        Some(export) => exported_origin(facts, file, export, depth),
        None => Ok(Origin::Module(file)),
    }
}

fn stock_callable(name: &str) -> Option<&str> {
    name.strip_prefix("django.core.signing.")
        .filter(|part| SIGNING_CALLABLES.contains(part))
}

fn direct_alias(facts: &Facts, path: &str, node: i64, st: &Made) -> Result<bool, Stop> {
    if value_node(facts, path, st)? != Some(node) {
        return Ok(false);
    }
    let id = facts.id(st)?;
    let mut binding = None;
    for &b in facts.of("syn.binding") {
        if facts.s(b, "statement")? == Some(id.as_str()) {
            if binding.replace(b).is_some() {
                return Ok(false);
            }
        }
    }
    let Some(binding) = binding else {
        return Ok(false);
    };
    Ok(binding.status == Status::Known
        && facts.s(binding, "via")? == Some("direct")
        && facts.s(st, "owner_statement")?.is_none())
}

#[derive(Default)]
struct Signing<'a> {
    settings_key: bool,
    settings_fallbacks: bool,
    literal_key: Option<(&'a str, &'a Made)>,
    literal_fallbacks: Option<(&'a str, &'a Made)>,
    read: bool,
    unread: bool,
    suspect: bool,
}

#[derive(Clone, Copy)]
enum Selection {
    Settings,
    Literal,
    Empty,
}

/// Each argument must be an inert value of the supported constructor form.
/// One unread evaluation leaves both key selections unestablished.
fn signer_selections(
    facts: &Facts,
    call: &Made,
    audited_options: bool,
) -> Result<Option<(Selection, Selection)>, Stop> {
    if facts.i(call, "positional")? != Some(0)
        || facts.b(call, "has_star")? != Some(false)
        || facts.b(call, "has_double_star")? != Some(false)
    {
        return Ok(None);
    }
    let id = facts.id(call)?;
    let (mut key, mut fallback) = (Selection::Settings, Selection::Settings);
    let mut names = BTreeSet::new();
    for &arg in facts.of("syn.call_argument") {
        if facts.s(arg, "call")? != Some(id.as_str()) {
            continue;
        }
        if arg.status != Status::Known
            || facts.b(arg, "is_star")? != Some(false)
            || facts.b(arg, "is_double_star")? != Some(false)
        {
            return Ok(None);
        }
        let (Some(name), Some(value)) = (facts.s(arg, "keyword")?, known_literal(facts, arg)?)
        else {
            return Ok(None);
        };
        if !names.insert(name) {
            return Ok(None);
        }
        let form = facts.s(value, "literal_type")?;
        let text = match form {
            Some("str") => facts.s(value, "value_str")?,
            _ => None,
        };
        // Both reviewed constructor releases take the literal default separator,
        // a text salt or its default, and a SHA-256 algorithm or its default.
        match name {
            "sep" if audited_options && text == Some(":") => {}
            "salt" if audited_options && (form == Some("none") || text.is_some()) => {}
            "algorithm"
                if audited_options
                    && (form == Some("none") || matches!(text, Some("" | "sha256"))) => {}
            "key" if form == Some("none") || text == Some("") => key = Selection::Settings,
            "key" if text.is_some() => key = Selection::Literal,
            "fallback_keys" if form == Some("none") => fallback = Selection::Settings,
            "fallback_keys" if matches!(form, Some("list" | "tuple")) => {
                if facts.b(value, "has_spread")? != Some(false) {
                    return Ok(None);
                }
                let Some(items) = super::display_items(facts, value)? else {
                    return Ok(None);
                };
                for item in &items {
                    if item.status != Status::Known
                        || facts.s(item, "literal_type")? != Some("str")
                        || facts.s(item, "value_str")?.is_none()
                    {
                        return Ok(None);
                    }
                }
                fallback = if items.is_empty() {
                    Selection::Empty
                } else {
                    Selection::Literal
                };
            }
            _ => return Ok(None),
        }
    }
    if facts.i(call, "keywords")? != i64::try_from(names.len()).ok() {
        return Ok(None);
    }
    Ok(Some((key, fallback)))
}

fn list_has_literal_key(facts: &Facts, literal: &Made) -> Result<bool, Stop> {
    let id = facts.id(literal)?;
    for &item in facts.of("syn.literal") {
        if item.status == Status::Known
            && facts.s(item, "parent")? == Some(id.as_str())
            && facts.s(item, "literal_type")? == Some("str")
            && facts.s(item, "value_str")?.is_some()
        {
            return Ok(true);
        }
    }
    Ok(false)
}

fn signing_calls<'a>(
    facts: &Facts<'a>,
    roots: &[String],
    reached_statements: &activation::Statements,
) -> Result<Signing<'a>, Stop> {
    let mut result = Signing::default();
    let audited_options = matches!(django_release(facts)?, Some("5.2.7" | "5.2.17"));
    let mut statements = BTreeMap::new();
    for &st in facts.of("syn.statement") {
        if let (Some(path), Some(node)) = (facts.s(st, "path")?, facts.i(st, "node")?) {
            if super::under_root(roots, path) {
                statements.insert(node_id(facts, path, node)?, st);
            }
        }
    }
    for &r in facts.of("syn.reference") {
        let (Some(path), Some(node)) = (facts.s(r, "path")?, facts.i(r, "node")?) else {
            continue;
        };
        if !super::under_root(roots, path) || facts.s(r, "context")? != Some("load") {
            continue;
        }
        let Some(st) = enclosing_statement(facts, path, node, &statements)? else {
            continue;
        };
        let reach = reached(facts, path, st)?;
        if reach == Some(false) {
            continue;
        }
        let origin = match dotted_ref(facts, path, r, 0)? {
            Origin::Stock(origin) => origin,
            Origin::Unread => {
                result.unread = true;
                continue;
            }
            _ => continue,
        };
        let callable = stock_callable(&origin);
        if callable.is_none()
            && !matches!(origin.as_str(), SIGNING | "django")
            && !origin.starts_with("django.core.signing.")
        {
            continue;
        }
        if direct_alias(facts, path, node, st)? {
            continue;
        }
        // An exact callee edge is needed. Other uses can hand the signer to unread code.
        let mut call = None;
        let mut conditional = false;
        for e in facts.at("syn.enclosure", path, node)? {
            if e.status != Status::Known {
                continue;
            }
            if matches!(
                facts.s(e, "ancestor_class")?,
                Some(
                    "BoolOp"
                        | "IfExp"
                        | "Lambda"
                        | "ListComp"
                        | "SetComp"
                        | "DictComp"
                        | "GeneratorExp"
                )
            ) {
                conditional = true;
            }
            if facts.i(e, "distance")? == Some(1)
                && facts.s(e, "ancestor_class")? == Some("Call")
                && facts.s(e, "role")? == Some("func")
            {
                if let Some(ancestor) = facts.s(e, "ancestor")? {
                    if let Some(n) = facts.by_id("syn.node", ancestor)? {
                        if let Some(index) = facts.i(n, "node")? {
                            call = facts.one_at("syn.call", path, index)?;
                        }
                    }
                }
            }
        }
        let (Some(call), Some(name)) = (call, callable) else {
            result.unread = true;
            result.suspect = true;
            continue;
        };
        let location = super::span(facts, st)?;
        let observed = match location {
            [Some(l), Some(c), Some(el), Some(ec)] =>
                reached_statements.get(path).is_some_and(|places| places.contains(&[l, c, el, ec])),
            _ => false,
        };
        if !observed
            || conditional
            || reach != Some(true)
            || call.status != Status::Known
            || !direct_module_call(facts, path, call, st)?
        {
            result.unread = true;
            result.suspect = true;
            continue;
        }
        if !matches!(name, "Signer" | "TimestampSigner") {
            result.unread = true;
            result.suspect = true;
            continue;
        }
        let Some((key, fallbacks)) = signer_selections(facts, call, audited_options)? else {
            result.unread = true;
            result.suspect = true;
            continue;
        };
        result.read = true;
        match key {
            Selection::Settings => result.settings_key = true,
            Selection::Literal => {
                result.literal_key.get_or_insert((path, call));
            }
            Selection::Empty => {}
        }
        match fallbacks {
            Selection::Settings => result.settings_fallbacks = true,
            Selection::Literal => {
                result.literal_fallbacks.get_or_insert((path, call));
            }
            Selection::Empty => {}
        }
    }
    Ok(result)
}

/// Absence requires a complete repository read of the supported issuer forms.
fn issuer_census_complete(
    facts: &Facts,
    roots: &[String],
    selected_import: Option<(&str, i64)>,
) -> Result<bool, Stop> {
    // Stronger absence evidence required before concluding `none` (no_case):
    // 1. At least one accepted file under roots and every file under roots accepted.
    let mut accepted_under_roots = 0usize;
    for o in facts.of("syn.file_outcome") {
        let Some(path) = facts.s(o, "path")? else {
            continue;
        };
        if super::under_root(roots, path) {
            if facts.s(o, "outcome")? != Some(super::ACCEPTED) {
                return Ok(false);
            }
            accepted_under_roots += 1;
        }
    }
    if accepted_under_roots == 0 {
        return Ok(false);
    }

    // 2. Zero dynamic sites under roots (e.g. importlib.import_module / getattr / exec).
    for ds in facts.of("syn.dynamic_site") {
        if let Some(path) = facts.s(ds, "path")? {
            if super::under_root(roots, path) {
                return Ok(false);
            }
        }
    }

    // 3. Zero star imports and zero non-known imports under roots.
    for i in facts.of("syn.import") {
        let Some(path) = facts.s(i, "path")? else {
            continue;
        };
        if super::under_root(roots, path) {
            let selected = facts
                .i(i, "line")?
                .is_some_and(|line| selected_import == Some((path, line)));
            if !matches!(i.status, Status::Known)
                || (facts.s(i, "form")? == Some("star") && !selected)
            {
                return Ok(false);
            }
        }
    }

    // 4. Zero non-known calls under roots.
    for c in facts.of("syn.call") {
        let Some(path) = facts.s(c, "path")? else {
            continue;
        };
        if super::under_root(roots, path) && !matches!(c.status, Status::Known) {
            return Ok(false);
        }
    }

    // 5. Zero Python gaps withholding imports, calls, references, bindings, or statements under roots.
    // Normal package-import side effects (`pysyn.submodule_bound_from_outside`, `pysyn.submodule_side_unread`)
    // bind a submodule attribute onto `__init__.py` when another file imports `pkg.sub` and never withhold a
    // `django.core.signing` import or call; every real withholding gap (file unread/unparsed, walk_left_out,
    // value_over_bound, namespace_write_dynamic, star_import, roots_read_no_source_file, file_path_form) stays
    // strictly guarded.
    let gk = super::gap_kind(facts.kinds)?;
    for g in facts.of(gk) {
        let Some(k) = facts.s(g, "withholds_kind")? else {
            continue;
        };
        if !ISSUER_GAP_KINDS.contains(&k) {
            continue;
        }
        if matches!(
            facts.s(g, "construct")?,
            Some("pysyn.submodule_bound_from_outside") | Some("pysyn.submodule_side_unread")
        ) {
            continue;
        }
        if let Some((path, line)) = selected_import {
            if facts.s(g, "path")? == Some(path)
                && facts.i(g, "line")? == Some(line)
                && matches!(
                    facts.s(g, "construct")?,
                    Some(STAR_GAP | "pysyn.import_of_module_of_input_not_in_folder")
                )
            {
                continue;
            }
        }
        let hit = match facts.s(g, "extent")? {
            Some("file") | Some("module") => match facts.s(g, "withholds_path")? {
                Some(p) => super::under_root(roots, p),
                None => true,
            },
            Some("scope") | Some("name_in_scope") => {
                if let Some(p) = facts.s(g, "withholds_path")? {
                    super::under_root(roots, p)
                } else if let Some(sc_id) = facts.s(g, "withholds_scope")? {
                    match facts.by_id("syn.scope", sc_id)? {
                        Some(sc) => facts
                            .s(sc, "path")?
                            .is_none_or(|p| super::under_root(roots, p)),
                        None => true,
                    }
                } else {
                    true
                }
            }
            Some("fact") => {
                if let Some(p) = facts.s(g, "withholds_path")? {
                    super::under_root(roots, p)
                } else if let Some(fid) = facts.s(g, "withholds_fact")? {
                    let owner = if k == "syn.import_target" {
                        "site_path"
                    } else {
                        "path"
                    };
                    match facts.by_id(k, fid)? {
                        Some(row) => facts
                            .s(row, owner)?
                            .is_none_or(|p| super::under_root(roots, p)),
                        None => facts
                            .s(g, "path")?
                            .is_none_or(|p| super::under_root(roots, p)),
                    }
                } else {
                    true
                }
            }
            _ => true,
        };
        if hit {
            return Ok(false);
        }
    }

    Ok(true)
}

/// INSTALLED_APPS as the settings group read it whole: its one binding fact, a list or tuple display, every item a
/// str (its settings_item facts, one an index); none otherwise.
fn installed_apps<'a>(facts: &Facts<'a>) -> Result<Option<Vec<&'a str>>, Stop> {
    let mut found = Vec::new();
    for b in facts.of("django.settings_binding") {
        if facts.s(b, "name")? == Some(APPS) {
            found.push(*b);
        }
    }
    let [b] = found.as_slice() else {
        return Ok(None);
    };
    if b.status != Status::Known || !matches!(facts.s(b, "form")?, Some("list") | Some("tuple")) {
        return Ok(None);
    }
    let (Some(path), Some(line), Some(col)) =
        (facts.s(b, "path")?, facts.i(b, "line")?, facts.i(b, "col")?)
    else {
        return Ok(None);
    };
    let mut active = false;
    for &st in facts.of("syn.statement") {
        if facts.s(st, "path")? == Some(path)
            && facts.i(st, "line")? == Some(line)
            && facts.i(st, "col")? == Some(col)
            && super::in_module_body(facts, st)?
            && reached(facts, path, st)? == Some(true)
        {
            active = true;
            break;
        }
    }
    if !active {
        return Ok(None);
    }
    let Some(n) = facts.i(b, "items")? else {
        return Ok(None);
    };
    let bid = facts.id(b)?;
    let mut items: Vec<Option<&str>> = vec![None; usize::try_from(n).map_err(|_| Stop)?];
    for it in facts.of("django.settings_item") {
        if facts.s(it, "binding")? != Some(bid.as_str()) {
            continue;
        }
        if it.status != Status::Known || facts.s(it, "value_form")? != Some("str") {
            return Ok(None);
        }
        let Some(ix) = facts.i(it, "index")? else {
            return Ok(None);
        };
        let Some(slot) = usize::try_from(ix).ok().and_then(|i| items.get_mut(i)) else {
            return Ok(None);
        };
        if slot.is_some() {
            return Ok(None);
        }
        *slot = facts.s(it, "value_str")?;
    }
    Ok(items.into_iter().collect())
}
