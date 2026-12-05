//! django.entry_guard and django.assumed_shape: ONE entry_guard fact for each view_ref fact, in the order made.
//! Its identity `entry` names that view_ref fact: its id by the one id function (`Facts::id`, which calls
//! `step::fact_id`). Its own values from the view's facts (`derived_read::views`: is_async, params, body_plain,
//! body_raises, the components group's eight, the four of the middleware list, the declaration's two counts), then
//! the COPIES: `s_` each operand of the settings state but its identity, `l_` each of the listing state's, read from
//! those two facts as their steps made them.
//!
//! When `django.assumed_shape` is declared in the handed kinds list, every read-contradicts check runs first (PS5).
//! Only for a view with zero read-contradicts and zero hard withholds that can decide `holds` or `fails`, open-tier-
//! unread shapes (settings_not_declared, middleware_custom, session_engine_custom, auth_backends_custom,
//! decorator_form, view_default_expr, auxiliary_file_unread, import_unread, local_package_shadow_unreached, and the
//! asking-line classes non_local_store, dynamic_site, name_handed_on, settings_toplevel_call) emit `django.assumed_shape`
//! facts anchored to the deciding `django.entry_guard` fact.

use std::collections::{BTreeMap, BTreeSet};

use super::derived_read;
use super::{AssumedSite, Draft, Facts, finish, kind_decl, operands, str_v};
use crate::json::Value;
use crate::trunk::step::{Handed, Made, Returned, Stop};

pub const KIND: &str = "django.entry_guard";

/// The copied operands, by the copy's name and the state's operand's name.
const S_COPIES: [(&str, &str); 18] = [
    ("s_settings_read", "settings_read"),
    ("s_named_by", "named_by"),
    ("s_release", "release"),
    ("s_secret_key_bound", "secret_key_bound"),
    ("s_mw", "mw"),
    ("s_mw0", "mw0"),
    ("s_mw1", "mw1"),
    ("s_session_engine", "session_engine"),
    ("s_apps", "apps"),
    ("s_app0", "app0"),
    ("s_app1", "app1"),
    ("s_app2", "app2"),
    ("s_login_url_slash", "login_url_slash"),
    ("s_allowed_hosts", "allowed_hosts"),
    ("s_allowed_host_plain", "allowed_host_plain"),
    ("s_others_off_default", "others_off_default"),
    ("s_session_engine_form", "session_engine_form"),
    ("s_backends_form", "backends_form"),
];
const L_COPIES: [(&str, &str); 8] = [
    ("l_routes_read", "routes_read"),
    ("l_entries", "entries"),
    ("l_not_plain", "not_plain"),
    ("l_repeated", "repeated"),
    ("l_unviewed", "unviewed"),
    ("l_other_views", "other_views"),
    ("l_files_not_read", "files_not_read"),
    ("l_imports_not_modelled", "imports_not_modelled"),
];

fn get_val<'a>(values: &'a [(&'static str, Value)], key: &str) -> &'a Value {
    values.iter().find(|(k, _)| *k == key).map_or(&Value::Null, |(_, v)| v)
}

fn set_val(values: &mut [(&'static str, Value)], key: &str, new_val: Value) {
    if let Some((_, slot)) = values.iter_mut().find(|(k, _)| *k == key) {
        *slot = new_val;
    }
}

fn val_str<'a>(values: &'a [(&'static str, Value)], key: &str) -> Option<&'a str> {
    match get_val(values, key) {
        Value::Str(s) => Some(s.as_str()),
        _ => None,
    }
}

fn val_i64(values: &[(&'static str, Value)], key: &str) -> Option<i64> {
    match get_val(values, key) {
        Value::Int(t) => t.parse::<i64>().ok(),
        _ => None,
    }
}

fn val_bool(values: &[(&'static str, Value)], key: &str) -> Option<bool> {
    match get_val(values, key) {
        Value::Bool(b) => Some(*b),
        _ => None,
    }
}

/// Read the setting's unique source line in the selected settings module.
fn setting_site(facts: &Facts, selected: Option<(&str, &str)>, name: &str) -> Result<Option<(String, i64)>, Stop> {
    let Some((module, path)) = selected else { return Ok(None) };
    for binding in facts.of(super::settings_binding::KIND) {
        if binding.status == crate::trunk::step::Status::Known
            && facts.s(binding, "settings_module")? == Some(module)
            && facts.s(binding, "path")? == Some(path)
            && facts.s(binding, "name")? == Some(name)
        {
            return Ok(facts.i(binding, "line")?.filter(|&line| line > 0).map(|line| (path.to_owned(), line)));
        }
    }
    let Some(scope) = super::module_scope(facts, path)? else { return Ok(None) };
    let mut gap = false;
    for row in facts.of(super::gap_kind(facts.kinds)?) {
        if facts.s(row, "construct")? == Some("django.settings_value_unread")
            && facts.s(row, "withholds_path")? == Some(path)
            && facts.s(row, "withholds_scope")? == Some(scope.as_str())
            && facts.s(row, "withholds_name")? == Some(name)
        {
            gap = true;
            break;
        }
    }
    if !gap { return Ok(None); }
    let mut site = None;
    for binding in facts.of("syn.binding") {
        if facts.s(binding, "path")? != Some(path) || facts.s(binding, "scope")? != Some(scope.as_str())
            || facts.s(binding, "name")? != Some(name) { continue; }
        if site.is_some() || binding.status != crate::trunk::step::Status::Known
            || facts.s(binding, "written_in")? != Some(scope.as_str())
            || !matches!(facts.s(binding, "construct")?, Some("assign" | "annotated_assign")) { return Ok(None); }
        let Some(id) = facts.s(binding, "statement")? else { return Ok(None) };
        let Some(statement) = facts.by_id("syn.statement", id)? else { return Ok(None) };
        if facts.s(statement, "path")? != Some(path) || !super::in_module_body(facts, statement)? {
            return Ok(None);
        }
        let Some(line) = facts.i(binding, "line")?.filter(|&line| line > 0) else { return Ok(None) };
        site = Some((path.to_owned(), line));
    }
    Ok(site)
}


/// A closed URL walk for a universal claim considers each potential endpoint.
fn read_endpoint_shapes<'a>(facts: &Facts<'a>) -> Result<Option<BTreeMap<(&'a str, i64), BTreeSet<&'a str>>>, Stop> {
    let mut shapes = BTreeMap::new();
    let mut converters = false;
    for &row in facts.of(super::url_entry::KIND) {
        let (Some(module), Some(index), Some(route), Some(constructor)) = (
            facts.s(row, "module")?, facts.i(row, "index")?, facts.s(row, "route_value")?,
            facts.s(row, "constructor")?,
        ) else { return Ok(None) };
        if row.status != crate::trunk::step::Status::Known { return Ok(None); }
        match facts.s(row, "target")? {
            Some("include") if constructor == "path" && super::route_order::literal(route) => {}
            Some("view") => {
                let Some(names) = super::route_order::endpoint_keywords(constructor, route)
                    else { return Ok(None) };
                converters |= constructor == "path" && !names.is_empty();
                if shapes.insert((module, index), names).is_some() { return Ok(None); }
            }
            _ => return Ok(None),
        }
    }
    if converters {
        for &import in facts.of("syn.import") {
            if facts.s(import, "imported")? == Some("register_converter") { return Ok(None); }
        }
        for &reference in facts.of("syn.reference") {
            if facts.s(reference, "last")? == Some("register_converter") { return Ok(None); }
        }
    }
    Ok(Some(shapes))
}

/// Read a stock-only middleware sequence as an ordered subsequence of the
/// pinned release table. The request session must be installed before the
/// middleware that derives the principal.
fn stock_middleware_order(facts: &Facts, input: &crate::trunk::step::PyInput) -> Result<bool, Stop> {
    let mut binding = None;
    for &b in facts.of(super::settings_binding::KIND) {
        if facts.s(b, "name")? == Some("MIDDLEWARE") && binding.replace(b).is_some() { return Ok(false); }
    }
    let (Some(b), Some(stock)) = (binding, derived_read::stock_rows(facts, input)?) else { return Ok(false) };
    let Some(mut selected) = derived_read::sequence_strings(facts, Some(b))?.map(Vec::into_iter) else { return Ok(false) };
    let selected_names = selected.as_slice();
    if !selected_names.contains(&"django.contrib.sessions.middleware.SessionMiddleware")
        || !selected_names.contains(&"django.contrib.auth.middleware.AuthenticationMiddleware")
    { return Ok(false); }
    for (name, _) in &stock {
        if selected.as_slice().first().is_some_and(|got| *got == name) { selected.next(); }
    }
    Ok(selected.next().is_none())
}

/// Guard stacks with stock, audited effects and source-validated factory arguments.
fn verified_view_denial(
    facts: &Facts, view: &Made, v: &derived_read::View, kwargs: &BTreeSet<&str>,
) -> Result<bool, Stop> {
    let Some(def) = facts.by_id("syn.definition", &v.def_id)? else { return Ok(false) };
    if facts.s(view, "view_kind")? == Some("class_def") {
        // Stock as_view, setup and dispatch bind these names positionally.
        return Ok(!kwargs.contains("request") && !kwargs.contains("self"));
    }
    if def.status != crate::trunk::step::Status::Known
        || facts.b(def, "is_async")? != Some(false)
        || facts.b(def, "is_generator")? != Some(false)
        || !super::route_order::accepts_endpoint_keywords(facts, &v.def_id, kwargs)?
    {
        return Ok(false);
    }
    let mut denies = false;
    let mut count = 0;
    for &component in facts.of(super::path_component::KIND) {
        if facts.s(component, "module")? != v.module.as_deref()
            || facts.i(component, "index")? != v.index
            || facts.s(component, "layer")? != Some("decorator")
        { continue; }
        count += 1;
        if component.status != crate::trunk::step::Status::Known || facts.s(component, "origin")? != Some("library") {
            return Ok(false);
        }
        let name = facts.s(component, "qualified")?;
        let simple = facts.s(component, "site_args")? == Some("bare");
        match name {
            Some("django.contrib.auth.decorators.login_required"
                | "django.contrib.admin.views.decorators.staff_member_required") if simple => denies = true,
            Some("django.contrib.auth.decorators.permission_required")
                if super::principal_read::requires_permission(facts, view, component)? => denies = true,
            Some("django.contrib.auth.decorators.user_passes_test")
                if super::principal_read::tests_authentication(facts, view, component)? => denies = true,
            Some("django.views.decorators.http.require_GET" | "django.views.decorators.http.require_POST"
                | "django.views.decorators.http.require_safe" | "django.views.decorators.csrf.csrf_protect"
                | "django.views.decorators.csrf.csrf_exempt") if simple => {
                let mut bare = false;
                for &decorator in facts.of("syn.decorator") {
                    if facts.s(decorator, "definition")? == Some(v.def_id.as_str())
                        && facts.i(decorator, "index")? == facts.i(component, "position")?
                    {
                        bare = facts.b(decorator, "is_call")? == Some(false);
                    }
                }
                if !bare { return Ok(false); }
            }
            _ => return Ok(false),
        }
    }
    Ok(denies && facts.i(def, "decorators")? == Some(count))
}
/// The step.
pub fn make(given: &Handed) -> Returned {
    let p = super::input(given)?;
    let facts = Facts::runtime(given);
    let ss = derived_read::the_one(&facts, super::settings_state::KIND)?;
    let ls = derived_read::the_one(&facts, super::listing_state::KIND)?;
    // every copied operand is one the state's kind declares
    for (kind, copies) in [(super::settings_state::KIND, &S_COPIES[..]), (super::listing_state::KIND, &L_COPIES[..])] {
        let names = operands(given.kinds, kind).ok_or(Stop)?;
        if copies.iter().any(|(_, n)| !names.contains(n)) {
            return Err(Stop);
        }
    }
    let copy = |f: &Made, n: &str| -> Result<Value, Stop> { Ok(facts.v(f, n)?.clone()) };
    let mut out = Vec::new();
    // THE ASKING LINE is asked only where the listing reads every file and models every import, so that an entry
    // another reading already withholds keeps its word (asking.rs)
    let whole = facts.s(ls, "routes_read")? == Some("complete")
        && facts.i(ls, "files_not_read")? == Some(0)
        && facts.i(ls, "imports_not_modelled")? == Some(0);
    let logging_sites_supported = whole
        && super::kind_decl(facts.kinds, super::ASSUMPTION_KIND).is_some()
        && facts.s(ss, "settings_read")? == Some("complete")
        && facts.s(ss, "named_by")? == Some("declaration")
        && facts.s(ss, "release")?.is_some()
        && facts.s(ss, "session_engine_form")? == Some("default")
        && facts.s(ss, "backends_form")? == Some("default");
    // Logging sites belong to the particular view and entry. The environment
    // condition concerns the application and retains the single-entry guard.
    let can_assume = logging_sites_supported
        && facts.i(ls, "entries")? == Some(1)
        && facts.i(ls, "unviewed")? == Some(0)
        && facts.i(ls, "not_plain")? == Some(0)
        && facts.of("django.view_ref").len() == 1;
    let (mut views, mut asked) = derived_read::views_asked(&facts, p, logging_sites_supported)?;
    let supports_assumed = kind_decl(given.kinds, super::ASSUMED_SHAPE_KIND).is_some();
    let settings_mod = facts.s(ss, "settings_module")?;
    let supports_verified = operands(given.kinds, KIND).is_some_and(|names| names.contains(&"verified_outer_denial"));
    let mut library_pristine = !super::library_shadowed(&facts, p, "django")?;
    if supports_verified && library_pristine {
        for &write in facts.of("pysyn.receiver_write") {
            if facts.s(write, "receiver_qualified")?.is_some_and(|name| name == "django" || name.starts_with("django.")) {
                library_pristine = false;
                break;
            }
        }
    }
    let endpoint_shapes = if supports_verified && whole && library_pristine && stock_middleware_order(&facts, p)? {
        read_endpoint_shapes(&facts)?
    } else { None };

    let mut read_denials = BTreeSet::new();
    if let Some(shapes) = endpoint_shapes {
        for v in &views {
            let Some(kw) = v.module.as_deref().zip(v.index).and_then(|key| shapes.get(&key)) else { continue };
            if let Some(view) = facts.by_id(super::view_ref::KIND, &v.id)?
                && verified_view_denial(&facts, view, v, kw)?
            {
                read_denials.insert(v.id.clone());
            }
        }
        for item in &mut asked {
            if read_denials.contains(&item.id) {
                // The asking line can now audit all stock wrapper bindings in
                // this chain, even if the legacy counter does not credit them.
                item.has_uncredited_decorators = false;
                item.fails_candidate = false;
            }
        }
    }
    let ask_assumed: BTreeMap<String, Vec<AssumedSite>> = if whole {
        derived_read::ask_with_assumed(&facts, p, &mut views, &asked, can_assume)?
    } else {
        BTreeMap::new()
    };

    // App-wide surroundings assumption sites (attached only to decidable entries with zero hard withholds).
    let (outside_django_sites, aux_listing_sites, logging_import_sites, launcher_sites) = if supports_assumed && whole {
        let shadow_paths = super::outside_root_django_shadow_paths(&facts, p)?;
        let shadow_set: BTreeSet<String> = shadow_paths.iter().cloned().collect();
        let shadow_sites: Vec<AssumedSite> = shadow_paths
            .into_iter()
            .map(|path| AssumedSite { shape: super::SHAPE_LOCAL_PACKAGE_SHADOW_UNREACHED, path, line: 0 })
            .collect();
        let outside_logging = super::module_in_repo(&facts, p, "logging")? == super::RepoShadow::OutsideRoots
            && facts.import_inventory()?.whole;
        let (aux_sites, log_sites) =
            super::listing_state::auxiliary_assumed_sites(&facts, &shadow_set, outside_logging)?;
        let mut l_sites: Vec<AssumedSite> = Vec::new();
        for ld in facts.startup_sites()? {
            if let Some(lp) = facts.s(ld, "path")? {
                let ll = facts.i(ld, "line")?.unwrap_or(0).max(0);
                l_sites.push(AssumedSite {
                    shape: super::SHAPE_SETTINGS_NOT_DECLARED,
                    path: lp.to_string(),
                    line: ll,
                });
            }
        }
        l_sites.sort();
        l_sites.dedup();
        (shadow_sites, aux_sites, log_sites, l_sites)
    } else {
        (Vec::new(), Vec::new(), Vec::new(), Vec::new())
    };
    let selected_settings = if supports_assumed && whole {
        super::settings_module_read(&facts, &super::roots(p))?
            .filter(|(module, _, _, _)| Some(*module) == settings_mod)
            .map(|(module, path, _, _)| (module, path))
    } else { None };
    let se_binding_site = setting_site(&facts, selected_settings, "SESSION_ENGINE")?;
    let ab_binding_site = setting_site(&facts, selected_settings, "AUTHENTICATION_BACKENDS")?;

    // If a local `django/` exists directly under declared roots, it is Outcome (2) read-contradicts across the app.
    let django_under_roots =
        supports_assumed && super::module_in_repo(&facts, p, "django")? == super::RepoShadow::UnderRoots;

    for v in views {
        let mut values = vec![("entry", str_v(&v.id))];
        values.extend(v.values.iter().cloned());
        for (c, n) in S_COPIES {
            values.push((c, copy(ss, n)?));
        }
        for (c, n) in L_COPIES {
            values.push((c, copy(ls, n)?));
        }

        let ask_sites = ask_assumed.get(&v.id).map(Vec::as_slice).unwrap_or(&[]);
        let covered_logging_paths: BTreeSet<&str> = ask_sites
            .iter()
            .filter(|site| site.shape == super::LOGGING_RETURNS)
            .map(|site| site.path.as_str())
            .collect();
        let uncovered_logging_sites: Vec<&AssumedSite> = logging_import_sites
            .iter()
            .filter(|site| !covered_logging_paths.contains(site.path.as_str()))
            .collect();
        if supports_verified {
            let verified = read_denials.contains(&v.id)
                && ask_sites.is_empty() && outside_django_sites.is_empty() && aux_listing_sites.is_empty()
                && uncovered_logging_sites.is_empty()
                && supports_assumed && val_str(&values, "decorators_read") == Some("complete");
            values.push(("verified_outer_denial", if verified { Value::Bool(true) } else { Value::Null }));
        }
        let fallback = |mut original: Vec<(&'static str, Value)>| {
            if val_str(&original, "decorators_read") == Some("complete")
                && (!ask_sites.is_empty()
                    || django_under_roots
                    || !outside_django_sites.is_empty()
                    || !aux_listing_sites.is_empty()
                    || !uncovered_logging_sites.is_empty())
            {
                set_val(&mut original, "decorators_read", str_v(super::asking::NAME_USED));
            }
            Draft::known(KIND, original)
        };
        if !supports_assumed {
            if let [site] = ask_sites && site.fact_kind() == super::ASSUMPTION_KIND && can_assume {
                let entry = Draft::known(KIND, values);
                let on = super::draft_id(given.kinds, &entry)?;
                out.push(entry);
                out.push(super::assumed_shape_draft(site, &on));
            } else {
                out.push(fallback(values));
            }
            continue;
        }
        if !whole || django_under_roots {
            out.push(fallback(values));
            continue;
        }

        // Check structural prerequisites for a decided answer (no hard withhold in settings, routes, middleware,
        // asking line, or async/yield view form).
        let base_ok = val_str(&values, "s_settings_read") == Some("complete")
            && matches!(val_str(&values, "s_named_by"), Some("declaration" | "launcher"))
            && val_str(&values, "l_routes_read") == Some("complete")
            && val_i64(&values, "l_entries").is_some_and(|n| n >= 1)
            && val_i64(&values, "l_not_plain") == Some(0)
            && val_i64(&values, "l_repeated") == Some(0)
            && val_i64(&values, "l_unviewed") == Some(0)
            && val_i64(&values, "l_files_not_read") == Some(0)
            && val_i64(&values, "l_imports_not_modelled") == Some(0)
            && val_str(&values, "mw_read") == Some("complete")
            && val_str(&values, "decorators_read") == Some("complete")
            && val_bool(&values, "is_async") == Some(false);

        if !base_ok {
            out.push(fallback(values));
            continue;
        }

        let mw_signin_ok = val_i64(&values, "mw_signin").is_some_and(|n| n >= 1);
        let has_lib_signin =
            val_i64(&values, "signin_decorators") == Some(1)
                && val_i64(&values, "decorators").is_some_and(|n| n >= 1)
                && derived_read::has_library_signin_decorator(&facts, v.module.as_deref(), v.index)?;
        let has_inbody_guard = val_i64(&values, "signin_decorators") == Some(0)
            && matches!(val_str(&values, "ib_read"), Some("complete" | "default_not_read"))
            && matches!(val_str(&values, "ib_first"), Some("not_is_authenticated" | "is_anonymous"))
            && val_bool(&values, "ib_request") == Some(true)
            && val_bool(&values, "ib_orelse") == Some(false)
            && val_bool(&values, "ib_answer") == Some(true)
            && val_i64(&values, "ib_unlisted") == Some(0);
        let is_holds_cand = mw_signin_ok && (has_lib_signin || has_inbody_guard);

        let is_fails_cand = !is_holds_cand
            && val_i64(&values, "public_listed") == Some(0)
            && val_i64(&values, "excluded_listed") == Some(0)
            && val_i64(&values, "decorators") == Some(0)
            && val_i64(&values, "params") == Some(1)
            && (val_bool(&values, "body_plain") == Some(true) || val_bool(&values, "body_raises") == Some(true));

        if !is_holds_cand && !is_fails_cand {
            out.push(fallback(values));
            continue;
        }

        // Validate that any non-stock middleware or uncredited decorator is genuinely Outcome (3) and not a
        // repository-shadowed `django.*` module under declared roots (PS5).
        let mw_not_stock = val_i64(&values, "mw_not_stock").unwrap_or(0);
        if is_fails_cand && mw_not_stock == 0 && val_i64(&values, "mw_template") != Some(1) {
            out.push(fallback(values));
            continue;
        }
        let custom_mw_sites = if mw_not_stock >= 1 {
            match derived_read::non_stock_middleware_sites(&facts, p, v.module.as_deref(), v.index, is_fails_cand)? {
                Some(sites) if !sites.is_empty() => sites,
                _ => {
                    out.push(fallback(values));
                    continue;
                }
            }
        } else {
            Vec::new()
        };

        let decs_uncredited = val_i64(&values, "decorators_uncredited").unwrap_or(0);
        let custom_dec_sites = if is_holds_cand && decs_uncredited >= 1 {
            match derived_read::uncredited_decorator_sites(
                &facts,
                p,
                v.module.as_deref(),
                v.index,
                &v.path,
                &v.def_id,
            )? {
                Some(sites) if !sites.is_empty() => sites,
                _ => {
                    out.push(fallback(values));
                    continue;
                }
            }
        } else {
            Vec::new()
        };

        let mut entry_sites: Vec<AssumedSite> = Vec::new();
        if let Some(from_ask) = ask_assumed.get(&v.id) {
            entry_sites.extend(from_ask.iter().cloned());
        }
        entry_sites.extend(outside_django_sites.iter().cloned());
        entry_sites.extend(aux_listing_sites.iter().cloned());
        entry_sites.extend(uncovered_logging_sites.iter().copied().cloned());

        let mut conditioned = values.clone();
        // 1. settings_not_declared
        if val_str(&values, "s_named_by") == Some("launcher") {
            if launcher_sites.is_empty() {
                out.push(fallback(values));
                continue;
            }
            entry_sites.extend(launcher_sites.iter().cloned());
            set_val(&mut conditioned, "s_named_by", str_v("declaration"));
        }

        // A custom middleware can condition disproof only on the verified stock dispatch chain.
        if mw_not_stock >= 1 {
            for (mp, ml) in custom_mw_sites {
                entry_sites.push(AssumedSite { shape: super::SHAPE_MIDDLEWARE_CUSTOM, path: mp, line: ml });
            }
            set_val(&mut conditioned, "mw_not_stock", Value::Int("0".to_string()));
            if is_fails_cand && val_i64(&values, "mw_template") == Some(0) {
                set_val(&mut conditioned, "mw_template", Value::Int("1".to_string()));
            }
        }

        if is_holds_cand {
            // 3. session_engine_custom
            if matches!(val_str(&values, "s_session_engine_form"), Some("off_default" | "unread")) {
                let Some((sp, sl)) = &se_binding_site else {
                    out.push(fallback(values));
                    continue;
                };
                entry_sites.push(AssumedSite {
                    shape: super::SHAPE_SESSION_ENGINE_CUSTOM,
                    path: sp.clone(),
                    line: *sl,
                });
                set_val(&mut conditioned, "s_session_engine_form", str_v("default"));
            }

            // 4. auth_backends_custom
            if matches!(val_str(&values, "s_backends_form"), Some("off_default" | "unread")) {
                let Some((ap, al)) = &ab_binding_site else {
                    out.push(fallback(values));
                    continue;
                };
                entry_sites.push(AssumedSite {
                    shape: super::SHAPE_AUTH_BACKENDS_CUSTOM,
                    path: ap.clone(),
                    line: *al,
                });
                set_val(&mut conditioned, "s_backends_form", str_v("default"));
            }

            // 5. decorator_form
            if decs_uncredited >= 1 {
                for (dp, dl) in custom_dec_sites {
                    entry_sites.push(AssumedSite { shape: super::SHAPE_DECORATOR_FORM, path: dp, line: dl });
                }
                set_val(&mut conditioned, "decorators_uncredited", Value::Int("0".to_string()));
            }

            // 6. view_default_expr (in-body guarded view)
            if has_inbody_guard && val_str(&values, "ib_read") == Some("default_not_read") {
                let dsites = super::asking::inbody_default_sites(&facts, &v.path, &v.def_id)?;
                if dsites.is_empty() {
                    out.push(fallback(values));
                    continue;
                }
                for (dp, dl) in dsites {
                    entry_sites.push(AssumedSite { shape: super::SHAPE_VIEW_DEFAULT_EXPR, path: dp, line: dl });
                }
                set_val(&mut conditioned, "ib_read", str_v("complete"));
            }
        }

        entry_sites.sort();
        entry_sites.dedup();
        // Each admitted site passed its own eligibility checks for this entry. Emit their
        // conjunction on the same deciding fact once every site has a declared kind.
        if entry_sites.iter().any(|site| kind_decl(given.kinds, site.fact_kind()).is_none()) {
            out.push(fallback(values));
            continue;
        }
        let eg_draft = Draft::known(KIND, conditioned);
        let eg_id = if entry_sites.is_empty() { None } else { Some(super::draft_id(given.kinds, &eg_draft)?) };
        out.push(eg_draft);
        if let Some(id) = eg_id {
            for site in &entry_sites {
                out.push(super::assumed_shape_draft(site, &id));
            }
        }
    }
    finish(given.kinds, out)
}

/// A release rule may consume a role, session, or other summary directly
/// without visiting an entry_guard fact in its decision evidence. Qualify
/// those application-dependent rule inputs at their own identities.
pub(super) fn launcher_premises(given: &Handed) -> Returned {
    if kind_decl(given.kinds, super::ASSUMED_SHAPE_KIND).is_none() {
        return Ok(Vec::new());
    }
    let facts = Facts::new(given);
    if !facts.of(super::decl_settings_module::KIND).is_empty() || facts.of(super::launcher_default::KIND).is_empty() {
        return Ok(Vec::new());
    }
    let roots = super::roots(super::input(given)?);
    let Some((module, _, _, super::NamedBy::Launcher)) = super::settings_module_read(&facts, &roots)? else {
        return Ok(Vec::new());
    };
    let mut places = BTreeSet::new();
    for row in facts.startup_sites()? {
        if facts.s(row, "value_str")? == Some(module)
            && let (Some(path), Some(line @ 1..)) = (facts.s(row, "path")?, facts.i(row, "line")?)
        {
            places.insert((path, line));
        }
    }
    let mut rows = Vec::new();
    for kind in [
        "django.listing_state", "django.role_guard_entry", "django.role_guard_listing",
        "django.second_factor", "django.signout", "django.elevation_entry", "django.elevation_app",
        "django.principal_read", "django.key_form", "django.token_expiry", "django.token_verifier",
        "django.filter_chain_item", "django.filter_chain_summary", "django.opt_guard_item", "django.opt_guard_listing",
    ] {
        for target in facts.of(kind) {
            let on = facts.id(target)?;
            for &(path, line) in &places {
                rows.push(Draft::known(super::ASSUMED_SHAPE_KIND, vec![
                    ("shape", str_v(super::SHAPE_SETTINGS_NOT_DECLARED)), ("path", str_v(path)),
                    ("line", super::int(line)), ("on_kind", str_v(kind)), ("on", str_v(&on)),
                ]));
            }
        }
    }
    finish(given.kinds, rows)
}

#[cfg(test)]
mod assumed_shape_unit_tests {
    use super::super::{
        ASSUMED_SHAPE_KIND, AssumedSite, SHAPE_DECORATOR_FORM, SHAPE_NON_LOCAL_STORE, assumed_shape_draft,
    };
    use crate::json::Value;

    #[test]
    fn assumed_shape_draft_sets_all_five_operands_and_entry_guard_anchor() {
        let site = AssumedSite {
            shape: SHAPE_NON_LOCAL_STORE,
            path: "webapp/patch.py".to_string(),
            line: 2,
        };
        let d = assumed_shape_draft(&site, "django.entry_guard:abc");
        assert_eq!(d.kind, ASSUMED_SHAPE_KIND);
        assert_eq!(d.values.len(), 5);
        assert!(matches!(&d.values[0].1, Value::Str(s) if s == "django.non_local_store"));
        assert!(matches!(&d.values[1].1, Value::Str(s) if s == "webapp/patch.py"));
        assert!(matches!(&d.values[2].1, Value::Int(s) if s == "2"));
        assert!(matches!(&d.values[3].1, Value::Str(s) if s == "django.entry_guard"));
        assert!(matches!(&d.values[4].1, Value::Str(s) if s == "django.entry_guard:abc"));
    }

    #[test]
    fn assumed_sites_sort_and_dedup_deterministically() {
        let mut sites = vec![
            AssumedSite { shape: SHAPE_NON_LOCAL_STORE, path: "webapp/patch.py".to_string(), line: 2 },
            AssumedSite { shape: SHAPE_DECORATOR_FORM, path: "webapp/views.py".to_string(), line: 4 },
            AssumedSite { shape: SHAPE_NON_LOCAL_STORE, path: "webapp/patch.py".to_string(), line: 2 },
        ];
        sites.sort();
        sites.dedup();
        assert_eq!(sites.len(), 2);
        assert_eq!(sites[0].shape, SHAPE_DECORATOR_FORM);
        assert_eq!(sites[1].shape, SHAPE_NON_LOCAL_STORE);
    }
}
