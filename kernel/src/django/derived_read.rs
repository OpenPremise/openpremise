//! The derived group's shared reader (no maker, no table line): the readings the three derived kinds share, from the
//! facts and gaps the steps before them made, read by kind and by operand name through the checked list. It copies,
//! counts and compares for equality with a table's literal; it never says that a component refuses, that a setting is
//! safe or that a requirement holds or fails.
//!
//! What it reads: the settings group's facts and gaps (by the kinds those gaps withhold); the URL group's facts and
//! gaps; the components group's facts and gaps, only where this group's own entry in the step list names the
//! components step (so that the driver has called it: its rule (iii)); the trunk's pin fact `pysyn.pinned_package`,
//! only where the checked list declares that kind; the one release table handed under `T-DJ-SETTINGS-DEFAULTS.json`;
//! the one stock table handed under `T-DJ-STOCK-MIDDLEWARE.json`, which states a list of releases, the pin's release
//! one of them (`states_release`); the one method decorators' table handed under `T-DJ-METHOD-DECORATORS.json`, held
//! to the pin's release the same way; the one signin settings table handed under `T-DJ-SIGNIN-SETTINGS.json`, held
//! to the pin's release the same way;
//! the declaration's two list members; and of the source only the Python syntax facts of a view's own definition and
//! of the URL entries' calls. It walks no tree, reads no node order, opens no file and holds no state.
//!
//! THE SETTINGS STATE counts THE NAMED SET (mod.rs `named_set`), never the modules that left a binding fact:
//! `settings_read` is complete only where that set holds exactly one module, that module is read
//! (`settings_module_read`) and no gap of the settings group of extent input stands; `settings_module` and `named_by`
//! say which module and who named it, null where the settings are not read. A view's DECORATORS are read complete
//! only where its entry's component facts of layer decorator are as many as the definition's own `decorators` count.
//! THE BODY'S TEST asks the Python half's gaps at a scope's extent and wider (name_in_scope, scope, file, module,
//! input) and NOT at one fact's: a gap that withholds one field of one fact is not looked for, and the fact it
//! leaves, its field null or the fact not known, tells no condition of the sentence, so the test reads false.

use std::collections::{BTreeMap, BTreeSet};

use super::{
    declaration, display_items, gap_kind, kind_decl, module_scope, outcome, python_withheld, span, str_v, Facts, Name, ACCEPTED,
    CLOSED_FORMS, STEPS,
};
use crate::json::{self, Value};
use crate::trunk::step::{Made, PyInput, Status, Stop};

/// The release's sign-in decorator, as its qualified name.
pub(super) const SIGNIN_DECORATOR: &str = "django.contrib.auth.decorators.login_required";

/// The components group's step, by the name its entry will carry in this list.
pub(super) const COMPONENTS_STEP: &str = "django_path_component";

/// The trunk's pin fact's kind, and the package this profile reads it for.
const PIN_KIND: &str = "pysyn.pinned_package";
const PIN_PACKAGE: &str = "django";

/// The release table's one name in the input's tables.
pub(super) const RELEASE_TABLE: &str = "T-DJ-SETTINGS-DEFAULTS.json";

/// The stock middleware table's one name in the input's tables: the release's middleware classes a profile names,
/// one row a class (`middleware`).
pub(super) const STOCK_TABLE: &str = "T-DJ-STOCK-MIDDLEWARE.json";

/// The method decorators' table's one name in the input's tables: the release's method decorators a profile credits
/// as calling the view through, one row a decorator, each with the one site form it is credited at.
pub(super) const METHOD_TABLE: &str = "T-DJ-METHOD-DECORATORS.json";

/// The signin settings table's one name in the input's tables: the release's defaults of SESSION_ENGINE and of the
/// sign-in backends setting, each with its place in the release's archive (`signin_defaults`).
pub(super) const SIGNIN_TABLE: &str = "T-DJ-SIGNIN-SETTINGS.json";

/// The two settings the signin settings table states a default of, by the setting's name and the table row's word.
const SESSION_ENGINE: &str = "SESSION_ENGINE";
const BACKENDS: &str = "AUTHENTICATION_BACKENDS";

/// The Python syntax kinds whose gap over the settings file leaves a setting's absence not shown.
const UNBOUND_KINDS: [&str; 3] = ["syn.binding", "syn.statement", "syn.import"];

/// The components group's gap that withholds the middleware list.
const MIDDLEWARE_UNREAD: &str = "django.middleware_unread";

/// The seven names the settings row reads itself.
const SEVEN: [&str; 7] =
    ["ALLOWED_HOSTS", "INSTALLED_APPS", "LOGIN_URL", "MIDDLEWARE", "ROOT_URLCONF", "SECRET_KEY", "SESSION_ENGINE"];

/// The kinds of the settings group and of the URL group: a gap that withholds one of them is that group's gap.
const SETTINGS_KINDS: [&str; 4] =
    ["django.decl_settings_module", "django.launcher_default", "django.settings_binding", "django.settings_item"];
const URL_KINDS: [&str; 4] = ["django.urlconf_list", "django.url_entry", "django.include_edge", "django.view_ref"];

/// The Python syntax kinds a view's body, parameters and callee bindings are read from.
const BODY_KINDS: [&str; 12] = [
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
    "pysyn.scope_declaration",
];

/// Whether the components group's facts are read: only where this group's per-entry step names the components step
/// in its own `reads`, so that the driver's rule (iii) has held that the step is called before it. Where it does not,
/// the silence of that group is never read as a view with no decorator.
pub(super) fn components_read() -> bool {
    STEPS.iter().any(|e| e.name == Name::EntryGuard.word() && e.reads.contains(&COMPONENTS_STEP))
}

/// The gaps of one group: those of the gap kind that withhold one of its kinds.
fn group_gaps<'a>(facts: &Facts<'a>, kinds: &[&str]) -> Result<Vec<&'a Made>, Stop> {
    let gk = gap_kind(facts.kinds)?;
    let mut out = Vec::new();
    for g in facts.of(gk) {
        if facts.s(g, "withholds_kind")?.is_some_and(|k| kinds.contains(&k)) {
            out.push(*g);
        }
    }
    Ok(out)
}

/// `release`: the `release` of the one known pin fact whose `package` is django; null where the checked list does
/// not declare the pin kind (asked of the list by `kind_decl`, which stops nothing), where no such fact stands, or two.
pub(super) fn release(facts: &Facts) -> Result<Value, Stop> {
    if kind_decl(facts.kinds, PIN_KIND).is_none() {
        return Ok(Value::Null);
    }
    let mut found = Vec::new();
    for f in facts.of(PIN_KIND) {
        if f.status == Status::Known && facts.s(f, "package")? == Some(PIN_PACKAGE) {
            found.push(facts.s(f, "release")?);
        }
    }
    Ok(match found.as_slice() {
        [Some(r)] => str_v(r),
        _ => Value::Null,
    })
}

/// The settings state's values, every operand but the identity, in the kind's declared order.
pub(super) fn settings(facts: &Facts, p: &PyInput) -> Result<Vec<(&'static str, Value)>, Stop> {
    let gaps = group_gaps(facts, &SETTINGS_KINDS)?;
    let mut input_gap = false;
    for g in &gaps {
        if facts.s(g, "extent")? == Some("input") {
            input_gap = true;
        }
    }
    // THE NAMED SET is counted (mod.rs `named_set`), never the modules that left a binding fact: complete only where
    // it holds exactly one module and that one is read (`settings_module_read`), and no gap of extent input stands
    // (and, as the paper's sentence says, gap where the settings_binding facts name no module: a module read that
    // left no binding fact at all, a star import's, is not read as settings with nothing bound)
    let read = super::settings_module_read(facts, &super::roots(p))?;
    let binds = facts.of("django.settings_binding");
    let mut bound_in_read = false;
    if let Some(r) = &read {
        for b in binds {
            if facts.s(b, "settings_module")? == Some(r.0) {
                bound_in_read = true;
            }
        }
    }
    let whole = !input_gap && read.is_some() && bound_in_read;
    let null = || Value::Null;
    let (module_v, by_v) = match (&read, whole) {
        (Some((m, _, _, by)), true) => (str_v(m), str_v(by.word())),
        _ => (null(), null()),
    };
    let mut v: Vec<(&'static str, Value)> = vec![
        ("settings_read", str_v(if whole { "complete" } else { "gap" })),
        ("settings_module", module_v),
        ("named_by", by_v),
        ("release", null()),
        ("secret_key_bound", Value::Bool(false)),
        ("mw", null()),
        ("mw0", null()),
        ("mw1", null()),
        ("session_engine", null()),
        ("apps", null()),
        ("app0", null()),
        ("app1", null()),
        ("app2", null()),
        ("login_url_slash", null()),
        ("allowed_hosts", null()),
        ("allowed_host_plain", null()),
        ("others_off_default", null()),
        ("session_engine_form", null()),
        ("backends_form", null()),
    ];
    if !whole {
        return Ok(v);
    }
    let set = |v: &mut Vec<(&'static str, Value)>, n: &str, x: Value| {
        if let Some(slot) = v.iter_mut().find(|(k, _)| *k == n) {
            slot.1 = x;
        }
    };
    let rel = release(facts)?;
    set(&mut v, "release", rel.clone());
    // the one module's bindings by name, its file, and the names its gaps say are unread
    let mut bound: BTreeMap<&str, &Made> = BTreeMap::new();
    let mut twice = BTreeSet::new();
    let mut files = BTreeSet::new();
    let module_read = read.as_ref().map(|r| r.0);
    for b in binds {
        if facts.s(b, "settings_module")? != module_read {
            return Err(Stop); // a binding of a module that is not the one read is a fault of ours
        }
        let n = facts.s(b, "name")?.ok_or(Stop)?;
        if bound.insert(n, b).is_some() {
            twice.insert(n);
        }
        files.insert(facts.s(b, "path")?);
    }
    let mut unread: Vec<Option<&str>> = Vec::new();
    for g in &gaps {
        if facts.s(g, "construct")? == Some("django.settings_value_unread")
            && files.contains(&facts.s(g, "withholds_path")?)
        {
            unread.push(facts.s(g, "withholds_name")?);
        }
    }
    let one = |n: &str| -> Option<&Made> { if twice.contains(n) { None } else { bound.get(n).copied() } };
    let sk = bound.contains_key("SECRET_KEY") || unread.contains(&Some("SECRET_KEY"));
    set(&mut v, "secret_key_bound", Value::Bool(sk));
    if let Some(mw) = strings(facts, one("MIDDLEWARE"))? {
        set(&mut v, "mw", int_v(mw.len()));
        set(&mut v, "mw0", mw.first().map_or(Value::Null, |s| str_v(s)));
        set(&mut v, "mw1", mw.get(1).map_or(Value::Null, |s| str_v(s)));
    }
    if let Some(apps) = strings(facts, one("INSTALLED_APPS"))? {
        set(&mut v, "apps", int_v(apps.len()));
        set(&mut v, "app0", apps.first().map_or(Value::Null, |s| str_v(s)));
        set(&mut v, "app1", apps.get(1).map_or(Value::Null, |s| str_v(s)));
        set(&mut v, "app2", apps.get(2).map_or(Value::Null, |s| str_v(s)));
    }
    if let Some(hosts) = strings(facts, one("ALLOWED_HOSTS"))? {
        set(&mut v, "allowed_hosts", int_v(hosts.len()));
        if let [h] = hosts.as_slice() {
            set(&mut v, "allowed_host_plain", Value::Bool(plain_host(h)));
        }
    }
    if let Some(s) = str_form(facts, one("SESSION_ENGINE"))? {
        set(&mut v, "session_engine", str_v(s));
    }
    if let Some(s) = str_form(facts, one("LOGIN_URL"))? {
        set(&mut v, "login_url_slash", Value::Bool(s.starts_with('/')));
    }
    let off = others_off_default(facts, p, &rel, &bound, &twice, &unread)?;
    set(&mut v, "others_off_default", off);
    // the two sign-in settings against the release's defaults, the signin settings table held to the pin's release
    if let Some((engine, backends)) = signin_defaults(p, &rel) {
        let (path, scope) = match &read {
            Some((_, path, scope, _)) => (*path, scope.as_str()),
            None => return Err(Stop), // `whole` holds only where the module is read
        };
        // a star import or a namespace-writing site in the file: a name may arrive that no binding fact shows
        // and so does a top-level binding of the module's own __getattr__ or __dir__ (mod.rs `module_dunder_bound`)
        let withheld_all = super::settings_binding::star_import(facts, path, scope)?
            || super::namespace_written(facts, path, scope)?
            || super::module_dunder_bound(facts, path, scope)?;
        let mut named_gap: Vec<Option<&str>> = Vec::new();
        for g in &gaps {
            let gp = facts.s(g, "withholds_path")?;
            if gp.is_none() || files.contains(&gp) || gp == Some(path) {
                named_gap.push(facts.s(g, "withholds_name")?);
            }
        }
        let form = |n: &str, f: &dyn Fn(&Made) -> Result<Option<bool>, Stop>| -> Result<Value, Stop> {
            // a gap of the settings group that withholds the name, or that names no name, at any extent
            if withheld_all || named_gap.iter().any(|g| g.is_none_or(|g| g == n)) || twice.contains(n) {
                return Ok(str_v("unread"));
            }
            Ok(match bound.get(n) {
                // bound nowhere, and no gap of the Python half withholds a binding of it in the file
                None if super::python_withheld(facts, &UNBOUND_KINDS, path, scope, Some(n), &[])?.is_some() => {
                    str_v("unread")
                }
                None => str_v("default"),
                Some(b) if b.status != Status::Known => str_v("unread"),
                Some(b) => match f(b)? {
                    Some(true) => str_v("default"),
                    Some(false) => str_v("off_default"),
                    None => str_v("unread"),
                },
            })
        };
        let engine_form = form(SESSION_ENGINE, &|b| {
            // a str constant equal to the default; any other constant of the closed forms is off the default
            Ok(match facts.s(b, "form")? {
                Some("str") => facts.s(b, "value_str")?.map(|s| s == engine.as_str()),
                Some(f) if CLOSED_FORMS.contains(&f) => Some(false),
                _ => None,
            })
        })?;
        let backends_form = form(BACKENDS, &|b| {
            // a list of str constants equal to the default's list, item for item; a tuple, a dict or another
            // constant is off the default; a list whose items are not shown str constants is not read
            Ok(match facts.s(b, "form")? {
                Some("list") => strings(facts, Some(b))?.map(|l| l.len() == backends.len() && l.iter().zip(&backends).all(|(x, y)| *x == y.as_str())),
                Some(f) if CLOSED_FORMS.contains(&f) => Some(false),
                _ => None,
            })
        })?;
        set(&mut v, "session_engine_form", engine_form);
        set(&mut v, "backends_form", backends_form);
    }
    Ok(v)
}

/// The two defaults of the signin settings table handed under its one name (`SIGNIN_TABLE`, by the tree's refusing
/// parse): one object of exactly `schema`, `releases` and `rows`, whose releases state the pin's release
/// (`states_release`) and whose `rows` are exactly two objects of exactly `default`, `value` and `place`: one
/// `session_engine_default` whose value is a text, one `backends_default` whose value is a list of one text or more,
/// each place a text. None where the release is not known, the table is not handed, is of another form, or does not
/// state the pin's release: then both operands stay null.
fn signin_defaults(p: &PyInput, rel: &Value) -> Option<(String, Vec<String>)> {
    let Value::Str(rel) = rel else { return None };
    let bytes = p.tables.get(SIGNIN_TABLE)?;
    let Ok(Value::Obj(table)) = json::parse_unique(bytes) else { return None };
    if table.len() != 3 || json::get(&table, "schema").and_then(Value::as_str).is_none() || !states_release(&table, rel) {
        return None;
    }
    let Some(Value::Arr(rows)) = json::get(&table, "rows") else { return None };
    let (mut engine, mut backends) = (None, None);
    if rows.len() != 2 {
        return None;
    }
    for r in rows {
        let Value::Obj(m) = r else { return None };
        if m.len() != 3 || json::get(m, "place").and_then(Value::as_str).is_none() {
            return None;
        }
        match (json::get(m, "default").and_then(Value::as_str), json::get(m, "value")) {
            (Some("session_engine_default"), Some(Value::Str(t))) if engine.is_none() => engine = Some(t.clone()),
            (Some("backends_default"), Some(Value::Arr(a))) if backends.is_none() && !a.is_empty() => {
                let l: Option<Vec<String>> = a.iter().map(|x| x.as_str().map(str::to_string)).collect();
                backends = Some(l?);
            }
            _ => return None,
        }
    }
    Some((engine?, backends?))
}

/// An int value of a count.
fn int_v(n: usize) -> Value {
    Value::Int(n.to_string())
}

/// A binding's text where it is known and of form str.
fn str_form<'a>(facts: &Facts<'a>, b: Option<&'a Made>) -> Result<Option<&'a str>, Stop> {
    let Some(b) = b else { return Ok(None) };
    if b.status != Status::Known || facts.s(b, "form")? != Some("str") {
        return Ok(None);
    }
    facts.s(b, "value_str")
}

/// The items of a binding of form list, each a string constant, by the settings_item facts of its name at the
/// indexes 0 to `items` less one, each once; none where the binding is of another form, not known, or an item is
/// not a known string constant.
fn strings<'a>(facts: &Facts<'a>, b: Option<&'a Made>) -> Result<Option<Vec<&'a str>>, Stop> {
    let Some(b) = b else { return Ok(None) };
    if b.status != Status::Known || facts.s(b, "form")? != Some("list") {
        return Ok(None);
    }
    sequence_strings(facts, Some(b))
}

pub(super) fn sequence_strings<'a>(facts: &Facts<'a>, b: Option<&'a Made>) -> Result<Option<Vec<&'a str>>, Stop> {
    let Some(b) = b else { return Ok(None) };
    if b.status != Status::Known || !matches!(facts.s(b, "form")?, Some("list" | "tuple")) {
        return Ok(None);
    }
    let Some(n) = facts.i(b, "items")? else { return Ok(None) };
    let module = facts.s(b, "settings_module")?;
    let name = facts.s(b, "name")?;
    let mut at: BTreeMap<i64, Vec<&Made>> = BTreeMap::new();
    for it in facts.of("django.settings_item") {
        if facts.s(it, "settings_module")? == module && facts.s(it, "name")? == name {
            if let Some(i) = facts.i(it, "index")? {
                at.entry(i).or_default().push(*it);
            }
        }
    }
    let mut out = Vec::new();
    for i in 0..n {
        let Some([it]) = at.get(&i).map(Vec::as_slice) else { return Ok(None) };
        if it.status != Status::Known || facts.s(it, "value_form")? != Some("str") {
            return Ok(None);
        }
        let Some(s) = facts.s(it, "value_str")? else { return Ok(None) };
        out.push(s);
    }
    if at.len() as i64 != n {
        return Ok(None);
    }
    Ok(Some(out))
}

/// A plain host name: labels of ASCII letters, digits and hyphens joined by single full stops.
fn plain_host(h: &str) -> bool {
    !h.is_empty() && h.split('.').all(|l| !l.is_empty() && l.bytes().all(|c| c.is_ascii_alphanumeric() || c == b'-'))
}

/// `others_off_default`, by the release table handed under its one name, read by the tree's refusing parse.
fn others_off_default(
    facts: &Facts,
    p: &PyInput,
    rel: &Value,
    bound: &BTreeMap<&str, &Made>,
    twice: &BTreeSet<&str>,
    unread: &[Option<&str>],
) -> Result<Value, Stop> {
    let Value::Str(rel) = rel else { return Ok(Value::Null) };
    let Some(bytes) = p.tables.get(RELEASE_TABLE) else { return Ok(Value::Null) };
    let Ok(Value::Obj(table)) = json::parse_unique(bytes) else { return Ok(Value::Null) };
    // the table's own stated release, held to the pin's text for text
    if json::get(&table, "release").and_then(Value::as_str) != Some(rel.as_str()) {
        return Ok(Value::Null);
    }
    let Some(Value::Arr(rows)) = json::get(&table, "rows") else { return Ok(Value::Null) };
    let mut by_name: BTreeMap<&str, Vec<&Vec<(String, Value)>>> = BTreeMap::new();
    for r in rows {
        let Value::Obj(m) = r else { return Ok(Value::Null) };
        let Some(n) = json::get(m, "name").and_then(Value::as_str) else { return Ok(Value::Null) };
        by_name.entry(n).or_default().push(m);
    }
    // a name outside the seven that is unread, or a gap that names none, leaves the count not known
    if unread.iter().any(|n| n.is_none_or(|n| !SEVEN.contains(&n))) {
        return Ok(Value::Null);
    }
    let mut off = 0i64;
    for (name, b) in bound {
        if SEVEN.contains(name) {
            continue;
        }
        if twice.contains(name) || b.status != Status::Known {
            return Ok(Value::Null);
        }
        let Some([row]) = by_name.get(name).map(Vec::as_slice) else { return Ok(Value::Null) };
        let Some(tform) = json::get(row, "form").and_then(Value::as_str) else { return Ok(Value::Null) };
        if tform == "computed" {
            return Ok(Value::Null);
        }
        if json::get(row, "read_when_bound").is_some() {
            off += 1;
            continue;
        }
        let Some(bform) = facts.s(b, "form")? else { return Ok(Value::Null) };
        if !CLOSED_FORMS.contains(&bform) {
            return Ok(Value::Null);
        }
        let tv = json::get(row, "value").cloned().unwrap_or(Value::Null);
        let same = match bform {
            "str" => Some(tform == "str" && facts.s(b, "value_str")?.is_some_and(|s| tv.as_str() == Some(s))),
            "int" => Some(tform == "int" && int_eq(facts.v(b, "value_int")?, &tv)),
            "bool" => Some(tform == "bool" && matches!((facts.v(b, "value_bool")?, &tv), (Value::Bool(x), Value::Bool(y)) if x == y)),
            "none" => Some(tform == "none"),
            // a list, tuple or dict: 0 only where the facts show it equal to the table's item by item; else not known
            _ => {
                let shown = bform == "list" && tform == "list" && {
                    let mine = strings(facts, Some(b))?;
                    let theirs: Option<Vec<&str>> = match json::get(row, "strings") {
                        Some(Value::Arr(a)) => a.iter().map(Value::as_str).collect(),
                        _ => None,
                    };
                    matches!((mine, theirs), (Some(x), Some(y)) if x == y)
                };
                if !shown {
                    return Ok(Value::Null);
                }
                Some(true)
            }
        };
        match same {
            Some(true) => {}
            Some(false) => off += 1,
            None => return Ok(Value::Null),
        }
    }
    Ok(Value::Int(off.to_string()))
}

/// Two integers equal by their values.
fn int_eq(a: &Value, b: &Value) -> bool {
    match (a, b) {
        (Value::Int(x), Value::Int(y)) => x.parse::<i128>().ok().is_some_and(|x| y.parse::<i128>().ok() == Some(x)),
        _ => false,
    }
}

/// Whether the URL group wrote any gap, of any construct.
pub(super) fn url_gap(facts: &Facts) -> Result<bool, Stop> {
    Ok(!group_gaps(facts, &URL_KINDS)?.is_empty())
}

/// Whether a url_entry fact is of the plain form: constructor path, route_form route, target view, a route_value
/// holding neither angle bracket, and its call with no keyword. The call is the one syn.call whose place is the
/// entry's place, span for span (the URL group writes the entry at its call's own place); where none or two stand
/// there, the entry is not plain.
pub(super) fn plain_entry(facts: &Facts, e: &Made) -> Result<bool, Stop> {
    let route = facts.s(e, "route_value")?;
    if facts.s(e, "constructor")? != Some("path")
        || facts.s(e, "route_form")? != Some("route")
        || facts.s(e, "target")? != Some("view")
        || route.is_none_or(|r| r.contains('<') || r.contains('>'))
    {
        return Ok(false);
    }
    let path = facts.s(e, "path")?;
    let place = span(facts, e)?;
    let mut calls = Vec::new();
    for c in facts.of("syn.call") {
        if facts.s(c, "path")? == path && span(facts, c)? == place {
            calls.push(*c);
        }
    }
    let [c] = calls.as_slice() else { return Ok(false) };
    Ok(facts.i(c, "keywords")? == Some(0) && facts.b(c, "has_double_star")? == Some(false))
}

/// One view's own values (the per-entry kind's operands before its copies), with the view_ref's id and metadata.
pub(super) struct View {
    pub id: String,
    pub module: Option<String>,
    pub index: Option<i64>,
    pub path: String,
    pub def_id: String,
    pub values: Vec<(&'static str, Value)>,
}

impl View {
    pub fn get(&self, n: &str) -> &Value {
        self.values.iter().find(|(k, _)| *k == n).map_or(&Value::Null, |(_, v)| v)
    }

    /// Of none of the three forms a footed statement speaks of (bare raising, plain, guarded).
    pub fn other(&self) -> bool {
        let not_async = matches!(self.get("is_async"), Value::Bool(false));
        let one_param = matches!(self.get("params"), Value::Int(t) if t == "1");
        let decs = match self.get("decorators") {
            Value::Int(t) => t.parse::<i64>().ok(),
            _ => None,
        };
        let t = |n: &str| matches!(self.get(n), Value::Bool(true));
        let plain = not_async && decs == Some(0) && one_param && t("body_plain");
        let raising = not_async && decs == Some(0) && one_param && t("body_raises");
        // guarded: one sign-in decorator and every decorator of the chain credited (the sign-in decorator bare, of
        // the library, and each other a row of the method decorators' table at its row's site form)
        let int_is = |n: &str, want: i64| match self.get(n) {
            Value::Int(t) => t.parse::<i64>().ok() == Some(want),
            _ => false,
        };
        let guarded = not_async
            && decs.is_some_and(|d| d >= 1)
            && int_is("signin_decorators", 1)
            && int_is("decorators_uncredited", 0);
        !(plain || raising || guarded)
    }
}

/// Every view_ref fact's own values, in the order made.
pub(super) fn views(facts: &Facts, p: &PyInput) -> Result<Vec<View>, Stop> {
    Ok(views_asked(facts, p, false)?.0)
}

/// Every view_ref fact's own values, in the order made, and each credited view as the asking line asks of it.
pub(super) fn views_asked<'a>(
    facts: &Facts<'a>,
    p: &PyInput,
    can_assume: bool,
) -> Result<(Vec<View>, Vec<super::asking::Asked<'a>>), Stop> {
    let decl = declaration(p);
    let count = |m: &str| match decl.as_ref().and_then(|d| json::get(d, m)) {
        Some(Value::Arr(a)) => int_v(a.len()),
        _ => Value::Null,
    };
    let (public, excluded) = (count("public_routes"), count("excluded_dispatchers"));
    let mut out = Vec::new();
    let mut asked = Vec::new();
    for vr in facts.of("django.view_ref") {
        let id = facts.id(vr)?;
        let module = facts.s(vr, "module")?;
        let index = facts.i(vr, "index")?;
        let path = facts.s(vr, "def_path")?.ok_or(Stop)?;
        let def_id = facts.s(vr, "definition")?.ok_or(Stop)?;
        let def = facts.by_id("syn.definition", def_id)?;
        // the view's file: its outcome was asked by the URL group before it wrote the view_ref; asked again here,
        // so that a file not read is never read as a body that holds nothing
        let read = match outcome(facts, path)? {
            Some(o) => facts.s(o, "outcome")? == Some(ACCEPTED),
            None => false,
        };
        let mut params = 0usize;
        for prm in facts.of("syn.parameter") {
            if facts.s(prm, "path")? == Some(path) && facts.s(prm, "definition")? == Some(def_id) {
                params += 1;
            }
        }
        let (plain, raises) = match def {
            Some(d) if read => body(facts, p, path, d, def_id)?,
            _ => (false, false),
        };
        let mut values: Vec<(&'static str, Value)> = vec![
            ("is_async", facts.v(vr, "is_async")?.clone()),
            ("params", int_v(params)),
            ("body_plain", Value::Bool(plain)),
            ("body_raises", Value::Bool(raises)),
        ];
        values.extend(components(facts, p, module, index, path, def_id, def)?);
        values.extend(middleware(facts, p, module, index)?);
        values.push(("public_listed", public.clone()));
        values.push(("excluded_listed", excluded.clone()));
        let zero = |name| values.iter().any(|(k, v)| *k == name && matches!(v, Value::Int(n) if n == "0"));
        let can_assume_logging = can_assume
            && zero("signin_decorators")
            && zero("decorators_uncredited")
            && facts.b(vr, "is_async")? == Some(false);
        let (ib_vals, inbody_ans) = super::inbody::read(facts, p, path, def, def_id, read, can_assume_logging)?;
        let (inbody_answer_local, inbody_error_handler, logging_assumptions) = match inbody_ans {
            Some(a) => (
                Some(a.local),
                a.error_handler,
                a.logging_lines.into_iter().map(|line| super::WithheldSite {
                    shape: super::LOGGING_RETURNS, path, line,
                }).collect(),
            ),
            None => (None, None, Vec::new()),
        };
        values.extend(ib_vals);
        let line = match def {
            Some(d) => facts.i(d, "line")?,
            None => None,
        };
        let qualified = facts.s(vr, "qualified")?;
        let name = qualified.and_then(|q| q.rsplit('.').next());
        let get_v = |key: &str| values.iter().find(|(k, _)| *k == key).map(|(_, v)| v);
        let guard_on_def = matches!(get_v("signin_decorators"), Some(Value::Int(n)) if n != "0");
        let has_uncredited_decorators = matches!(get_v("decorators_uncredited"), Some(Value::Int(n)) if n != "0");
        let is_async = matches!(get_v("is_async"), Some(Value::Bool(true)));
        let inbody_default_caught = !guard_on_def
            && !has_uncredited_decorators
            && !is_async
            && matches!(get_v("ib_read"), Some(Value::Str(s)) if s == "default_not_read")
            && matches!(get_v("ib_first"), Some(Value::Str(s)) if s == "not_is_authenticated" || s == "is_anonymous")
            && matches!(get_v("ib_request"), Some(Value::Bool(true)))
            && matches!(get_v("ib_orelse"), Some(Value::Bool(false)))
            && matches!(get_v("ib_answer"), Some(Value::Bool(true)))
            && matches!(get_v("ib_unlisted"), Some(Value::Int(n)) if n == "0");
        let fails_candidate = (plain || raises) && !guard_on_def && !has_uncredited_decorators;
        if let (Some(line), Some(name), Some(qualified)) = (line, name, qualified) {
            asked.push(super::asking::Asked {
                id: id.clone(),
                path,
                def_id,
                qualified,
                line,
                name,
                guard_on_def,
                has_uncredited_decorators,
                fails_candidate,
                inbody_default_caught,
                inbody_answer_local,
                inbody_error_handler,
                logging_assumptions,
            });
        }
        out.push(View {
            id,
            module: module.map(str::to_string),
            index,
            path: path.to_string(),
            def_id: def_id.to_string(),
            values,
        });
    }
    Ok((out, asked))
}

/// THE ASKING LINE (asking.rs), asked by the entry step: a view it hard-withholds reads its word in place of
/// `decorators_read` complete; surviving views return their Outcome-3 assumed-shape sites by `view_ref` id.
pub(super) fn ask_with_assumed(
    facts: &Facts,
    p: &PyInput,
    views: &mut [View],
    asked: &[super::asking::Asked],
    can_assume: bool,
) -> Result<BTreeMap<String, Vec<super::AssumedSite>>, Stop> {
    let res = super::asking::analyze(facts, p, asked, SIGNIN_DECORATOR, can_assume)?;

    for v in views {
        if let Some(w) = res.withheld.get(&v.id) {
            for (k, val) in &mut v.values {
                if *k == "decorators_read" && matches!(val, Value::Str(s) if s == "complete") {
                    *val = str_v(w);
                }
            }
        } else if res.assumed.get(&v.id).is_some_and(|sites| sites.iter().any(|site| kind_decl(facts.kinds, site.fact_kind()).is_none())) {
            for (key, value) in &mut v.values {
                if *key == "decorators_read" && matches!(value, Value::Str(word) if word == "complete") {
                    *value = str_v(super::asking::NAME_USED);
                }
            }
        }
    }
    Ok(res.assumed)
}

/// Whether this view's `django.path_component` facts carry a library-origin `SIGNIN_DECORATOR` (never repository-shadowed).
pub(super) fn has_library_signin_decorator(facts: &Facts, module: Option<&str>, index: Option<i64>) -> Result<bool, Stop> {
    for c in facts.of("django.path_component") {
        if facts.s(c, "module")? == module
            && facts.i(c, "index")? == index
            && facts.s(c, "layer")? == Some("decorator")
            && facts.s(c, "qualified")? == Some(SIGNIN_DECORATOR)
            && facts.s(c, "origin")? == Some("library")
        {
            return Ok(true);
        }
    }
    Ok(false)
}

/// Collect `(path, line)` for every uncredited decorator component on `(module, index)` (`decorator_form`).
/// Every uncredited site must be a bare exterior decorator from one pinned distribution.
pub(super) fn uncredited_decorator_sites(
    facts: &Facts,
    p: &PyInput,
    module: Option<&str>,
    index: Option<i64>,
    path: &str,
    def_id: &str,
) -> Result<Option<Vec<(String, i64)>>, Stop> {
    let Some(rows) = method_rows(facts, p)? else { return Ok(None) };
    let mut decorators: Vec<&Made> = Vec::new();
    for d in facts.of("syn.decorator") {
        if facts.s(d, "path")? == Some(path) && facts.s(d, "definition")? == Some(def_id) {
            decorators.push(*d);
        }
    }
    let mut sites: Vec<(String, i64)> = Vec::new();
    for c in facts.of("django.path_component") {
        if facts.s(c, "module")? != module
            || facts.i(c, "index")? != index
            || facts.s(c, "layer")? != Some("decorator")
        {
            continue;
        }
        let q = facts.s(c, "qualified")?;
        let library = facts.s(c, "origin")? == Some("library");
        // A repository-shadowed `django.*` decorator under declared roots is Outcome (2), never `decorator_form`.
        if !library && q.is_some_and(|qn| qn == "django" || qn.starts_with("django.")) {
            return Ok(None);
        }
        let mut dec = None;
        if let Some(pos) = facts.i(c, "position")? {
            for d in &decorators {
                if facts.i(d, "index")? == Some(pos) {
                    dec = Some(*d);
                }
            }
        }
        let bare = match dec {
            Some(d) => facts.b(d, "is_call")? == Some(false),
            None => false,
        };
        let credited_signin = library && bare && q == Some(SIGNIN_DECORATOR);
        let credited_method = library
            && match rows.iter().find(|(name, _)| Some(name.as_str()) == q) {
                Some((_, MethodSite::Bare)) => bare,
                Some((_, MethodSite::OneLiteralList)) => match dec {
                    Some(d) => one_literal_list(facts, path, d)?,
                    None => false,
                },
                None => false,
            };
        if !credited_signin && !credited_method {
            let Some((source, _)) = q.and_then(|name| name.rsplit_once('.')) else { return Ok(None) };
            let Some(line @ 1..) = facts.i(c, "line")? else { return Ok(None) };
            // A local replacement can contradict the guard in source. Only a
            // resolved exterior wrapper can carry the non-interference condition.
            let Some(package) = source.split('.').next().and_then(crate::pysyn::pinned_package::normal) else {
                return Ok(None);
            };
            let mut pins = 0;
            for pin in facts.of(PIN_KIND) {
                if pin.status == Status::Known && facts.s(pin, "package")? == Some(package.as_str())
                    && facts.s(pin, "release")?.is_some_and(|value| !value.is_empty())
                {
                    pins += 1;
                }
            }
            if !library || !bare || pins != 1 || super::module_in_repo(facts, p, source)? != super::RepoShadow::None
                || facts.s(c, "path")? != Some(path)
            {
                return Ok(None);
            }
            sites.push((path.to_owned(), line));
        }
    }
    sites.sort();
    sites.dedup();
    Ok(Some(sites))
}

/// Collect `(path, line)` for every non-stock middleware component on `(module, index)` (`middleware_custom`).
/// Returns `Ok(None)` if any `django.*` middleware component is shadowed under declared roots (`origin == "repository"`).
pub(super) fn non_stock_middleware_sites(
    facts: &Facts,
    p: &PyInput,
    module: Option<&str>,
    index: Option<i64>,
    require_stock_chain: bool,
) -> Result<Option<Vec<(String, i64)>>, Stop> {
    let Some(rows) = stock_rows(facts, p)? else { return Ok(None) };
    let mut sites: Vec<(String, i64)> = Vec::new();
    let mut stock_at = BTreeMap::new();
    for c in facts.of("django.path_component") {
        if facts.s(c, "module")? != module
            || facts.i(c, "index")? != index
            || facts.s(c, "layer")? != Some("middleware")
        {
            continue;
        }
        let q = facts.s(c, "qualified")?;
        let origin = facts.s(c, "origin")?;
        if origin != Some("library") && q.is_some_and(|qn| qn == "django" || qn.starts_with("django.")) {
            return Ok(None);
        }
        if let (Some(qn), Some("library")) = (q, origin) {
            if let Some((class, _)) = rows.iter().find(|(class, _)| class.as_str() == qn) {
                let Some(position) = facts.i(c, "position")? else { return Ok(None) };
                if stock_at.insert(position, class.as_str()).is_some() { return Ok(None); }
                continue;
            }
        }
        let (Some(path), Some(line)) = (facts.s(c, "path")?, facts.i(c, "line")?.filter(|&line| line > 0)) else {
            return Ok(None);
        };
        sites.push((path.to_owned(), line));
    }
    if require_stock_chain && !stock_at.values().copied().eq(rows.iter().map(|(class, _)| class.as_str())) {
        return Ok(None);
    }
    sites.sort();
    sites.dedup();
    Ok(Some(sites))
}

/// The eight operands of the components group: where its facts are not read (`components_read`), `decorators_read`
/// gap and every other null; else gap where a django.decorator_unresolved stands at this entry, or where the
/// entry's component facts of layer decorator are not as many as the definition's own `decorators` count; else the
/// counts and
/// the outermost decorator from the path_component facts of layer decorator of this entry's module and index.
/// THE TWO COUNTS OF THE CHAIN (`method_decorators`, `decorators_uncredited`) are read against the method decorators'
/// table handed under its one name (`METHOD_TABLE`, `method_rows`); where it is not handed, is of another form, or
/// its release is not the pin's, both are null. A component is CREDITED where its `origin` is `library` and either
/// its `qualified` is the sign-in decorator's and its decorator is no call (`is_call` false), or its `qualified` is
/// a row's `decorator` and its decorator is written at the row's `site`: `bare`, no call; `one_literal_list`, one
/// call of exactly one positional argument, no keyword and no `*` or `**`, that argument a list display
/// (`syn.literal` of type list, by the argument's own `literal`) of one item or more, every item a text literal at
/// its index (`display_items`). `method_decorators` counts the components credited by a row; `decorators_uncredited`
/// the components credited by neither way. A fact this reads that is absent or not known credits nothing. Each is a
/// count and an equality of texts; no decorator is judged here.
fn components(
    facts: &Facts,
    p: &PyInput,
    module: Option<&str>,
    index: Option<i64>,
    path: &str,
    def_id: &str,
    def: Option<&Made>,
) -> Result<Vec<(&'static str, Value)>, Stop> {
    let unread = || {
        vec![
            ("decorators_read", str_v("gap")),
            ("decorators", Value::Null),
            ("signin_decorators", Value::Null),
            ("outer", Value::Null),
            ("outer_origin", Value::Null),
            ("outer_call", Value::Null),
            ("method_decorators", Value::Null),
            ("decorators_uncredited", Value::Null),
        ]
    };
    if !components_read() {
        return Ok(unread());
    }
    // this definition's decorators, by syn.decorator facts (definition, index)
    let mut decorators: Vec<&Made> = Vec::new();
    for d in facts.of("syn.decorator") {
        if facts.s(d, "path")? == Some(path) && facts.s(d, "definition")? == Some(def_id) {
            decorators.push(*d);
        }
    }
    // a gap at this entry: it names a component of this entry, or it stands at one of this definition's decorators
    // (its place, path and node, the decorator's: two places equal)
    let gk = gap_kind(facts.kinds)?;
    let mut named = BTreeSet::new();
    if let (Some(m), Some(i)) = (module, index) {
        for d in &decorators {
            if let Some(pos) = facts.i(d, "index")? {
                let ident = [str_v(m), Value::Int(i.to_string()), str_v("decorator"), Value::Int(pos.to_string())];
                if let Ok(id) = crate::trunk::step::fact_id(facts.kinds, "django.path_component", &ident) {
                    named.insert(id);
                }
            }
        }
    }
    for g in facts.of(gk) {
        if facts.s(g, "construct")? != Some("django.decorator_unresolved") {
            continue;
        }
        let by_name = facts.s(g, "withholds_fact")?.is_some_and(|f| named.contains(f));
        let mut by_place = false;
        if facts.s(g, "path")? == Some(path) {
            let node = facts.i(g, "node")?;
            for d in &decorators {
                if node.is_some() && facts.i(d, "node")? == node {
                    by_place = true;
                }
            }
        }
        if by_name || by_place {
            return Ok(unread());
        }
    }
    let mut comps = Vec::new();
    for c in facts.of("django.path_component") {
        if facts.s(c, "module")? == module && facts.i(c, "index")? == index && facts.s(c, "layer")? == Some("decorator") {
            comps.push(*c);
        }
    }
    // complete ONLY where the entry's component facts of layer decorator are as many as the view's definition's own
    // `decorators` count: a counted decorator that left no fact (its gap at the file alone, which neither a fact's id
    // nor a node finds) is never read as a view with no decorator
    let counted = match def {
        Some(d) => facts.i(d, "decorators")?,
        None => None,
    };
    if counted != Some(comps.len() as i64) {
        return Ok(unread());
    }
    let mut signin = 0usize;
    let mut outer = (Value::Null, Value::Null, Value::Null);
    let rows = method_rows(facts, p)?;
    let (mut by_row, mut uncredited) = (0usize, 0usize);
    for c in &comps {
        if facts.s(c, "qualified")? == Some(SIGNIN_DECORATOR) {
            signin += 1;
        }
        if let Some(rows) = &rows {
            // the decorator fact at this component's position, read for its call
            let mut dec = None;
            if let Some(pos) = facts.i(c, "position")? {
                for d in &decorators {
                    if facts.i(d, "index")? == Some(pos) {
                        dec = Some(*d);
                    }
                }
            }
            let library = facts.s(c, "origin")? == Some("library");
            let bare = match dec {
                Some(d) => facts.b(d, "is_call")? == Some(false),
                None => false,
            };
            let q = facts.s(c, "qualified")?;
            if library && bare && q == Some(SIGNIN_DECORATOR) {
                // credited as the sign-in decorator
            } else if library
                && match rows.iter().find(|(name, _)| Some(name.as_str()) == q) {
                    Some((_, MethodSite::Bare)) => bare,
                    Some((_, MethodSite::OneLiteralList)) => match dec {
                        Some(d) => one_literal_list(facts, path, d)?,
                        None => false,
                    },
                    None => false,
                }
            {
                by_row += 1;
            } else {
                uncredited += 1;
            }
        }
        if facts.i(c, "position")? == Some(0) {
            let mut call = Value::Null;
            for d in &decorators {
                if facts.i(d, "index")? == Some(0) {
                    call = facts.v(d, "is_call")?.clone();
                }
            }
            outer = (facts.v(c, "qualified")?.clone(), facts.v(c, "origin")?.clone(), call);
        }
    }
    Ok(vec![
        ("decorators_read", str_v("complete")),
        ("decorators", int_v(comps.len())),
        ("signin_decorators", int_v(signin)),
        ("outer", outer.0),
        ("outer_origin", outer.1),
        ("outer_call", outer.2),
        ("method_decorators", if rows.is_some() { int_v(by_row) } else { Value::Null }),
        ("decorators_uncredited", if rows.is_some() { int_v(uncredited) } else { Value::Null }),
    ])
}

/// The one site form a method decorators' table row credits its decorator at.
#[derive(Clone, Copy)]
enum MethodSite {
    /// The callee alone, no call.
    Bare,
    /// One call of one positional argument, a list display of text literals.
    OneLiteralList,
}

/// The method decorators' table's rows, each its decorator's qualified name and its site form; none where the table
/// is not handed, is of another form (one object of `releases`, a list of release texts of which the pin's release
/// is one (`states_release`), and `rows`, objects of exactly `decorator`, a text, and `site`, `bare` or
/// `one_literal_list`, no decorator twice), or the pin's release is none of its releases.
fn method_rows(facts: &Facts, p: &PyInput) -> Result<Option<Vec<(String, MethodSite)>>, Stop> {
    let Value::Str(rel) = release(facts)? else { return Ok(None) };
    let Some(bytes) = p.tables.get(METHOD_TABLE) else { return Ok(None) };
    let Ok(Value::Obj(table)) = json::parse_unique(bytes) else { return Ok(None) };
    if !states_release(&table, &rel) {
        return Ok(None);
    }
    let Some(Value::Arr(rows)) = json::get(&table, "rows") else { return Ok(None) };
    let mut out: Vec<(String, MethodSite)> = Vec::new();
    for r in rows {
        let Value::Obj(m) = r else { return Ok(None) };
        if m.len() != 2 {
            return Ok(None);
        }
        let (Some(name), Some(site)) =
            (json::get(m, "decorator").and_then(Value::as_str), json::get(m, "site").and_then(Value::as_str))
        else {
            return Ok(None);
        };
        let site = match site {
            "bare" => MethodSite::Bare,
            "one_literal_list" => MethodSite::OneLiteralList,
            _ => return Ok(None),
        };
        if out.iter().any(|(n, _)| n == name) {
            return Ok(None);
        }
        out.push((name.to_string(), site));
    }
    Ok(Some(out))
}

/// Whether a decorator is one call of exactly one positional argument, no keyword, no `*` and no `**`, whose argument
/// is a list display of one item or more, each item a text literal at its index. Every fact read must stand and be
/// known; one that does not makes it false.
fn one_literal_list(facts: &Facts, path: &str, d: &Made) -> Result<bool, Stop> {
    if facts.b(d, "is_call")? != Some(true) {
        return Ok(false);
    }
    let Some(node) = facts.i(d, "node")? else { return Ok(false) };
    let Some(c) = facts.one_at("syn.call", path, node)? else { return Ok(false) };
    if !matches!(c.status, Status::Known)
        || facts.i(c, "positional")? != Some(1)
        || facts.i(c, "keywords")? != Some(0)
        || facts.b(c, "has_star")? != Some(false)
        || facts.b(c, "has_double_star")? != Some(false)
    {
        return Ok(false);
    }
    let cid = facts.id(c)?;
    let mut args = Vec::new();
    for a in facts.of("syn.call_argument") {
        if facts.s(a, "path")? == Some(path) && facts.s(a, "call")? == Some(cid.as_str()) {
            args.push(*a);
        }
    }
    let [a] = args.as_slice() else { return Ok(false) };
    if !matches!(a.status, Status::Known)
        || facts.i(a, "position")? != Some(0)
        || facts.s(a, "keyword")?.is_some()
        || facts.b(a, "is_star")? != Some(false)
        || facts.b(a, "is_double_star")? != Some(false)
        || facts.s(a, "form")? != Some("container_literal")
    {
        return Ok(false);
    }
    let Some(lid) = facts.s(a, "literal")? else { return Ok(false) };
    let Some(l) = facts.by_id("syn.literal", lid)? else { return Ok(false) };
    if !matches!(l.status, Status::Known)
        || facts.s(l, "literal_type")? != Some("list")
        || facts.b(l, "has_spread")? != Some(false)
        || !facts.i(l, "items")?.is_some_and(|n| n >= 1)
    {
        return Ok(false);
    }
    let Some(items) = display_items(facts, l)? else { return Ok(false) };
    for it in &items {
        if !matches!(it.status, Status::Known) || facts.s(it, "literal_type")? != Some("str") || facts.s(it, "value_str")?.is_none() {
            return Ok(false);
        }
    }
    Ok(true)
}

/// The five operands of the middleware list as the components group read it for one entry: `mw_read`, `mw_listed`,
/// `mw_not_stock`, `mw_signin` and `mw_template`. `mw_read` is `gap`, and the four others null, where the components group's facts
/// are not read (`components_read`), where a django.middleware_unread gap stands, or where the entry's component facts
/// of layer middleware do not stand at the positions 0 to the count less one, each once, or are not as many as the
/// items of the one known settings_binding fact named MIDDLEWARE of form list or tuple; it is `unbound`, the three
/// counts null, where no settings_binding fact named MIDDLEWARE stands and no gap withholds the list: a list the
/// settings module does not bind is never read as a list of no entries. Otherwise `complete`, and `mw_listed` the
/// entry's component facts of layer middleware. The three others are read against the stock table handed under
/// its one name (`STOCK_TABLE`, by the tree's refusing parse): one object whose `releases` is a list of release texts
/// of which the pin's release (`release`) is one (`states_release`) and whose `rows` are objects of exactly `class`, a
/// text, `role`, `stock` or `signin`, and `place`, the row's place in the project template's MIDDLEWARE list (a whole
/// number; the places of the rows are 0 to the count of rows less one, each once), no class twice; where the table
/// is not handed, is of another form, or the pin's release is none of its releases, all three are null.
/// `mw_not_stock` counts the components whose `qualified` is no row's class, or whose `origin` is not `library`;
/// `mw_signin` those whose row's role is `signin`. `mw_template` is 1 where the components are exactly as many as the
/// rows and the component at each position is of `origin` `library` and its `qualified` is the class of the row of
/// that place (the read list is the table's rows in the table's order), else 0. Each is a count and an equality of
/// texts; no class and no order is judged here.
fn middleware(facts: &Facts, p: &PyInput, module: Option<&str>, index: Option<i64>) -> Result<Vec<(&'static str, Value)>, Stop> {
    let none = |word: &str| {
        vec![
            ("mw_read", str_v(word)),
            ("mw_listed", Value::Null),
            ("mw_not_stock", Value::Null),
            ("mw_signin", Value::Null),
            ("mw_template", Value::Null),
        ]
    };
    if !components_read() {
        return Ok(none("gap"));
    }
    let gk = gap_kind(facts.kinds)?;
    for g in facts.of(gk) {
        if facts.s(g, "construct")? == Some(MIDDLEWARE_UNREAD) {
            return Ok(none("gap"));
        }
    }
    let mut bindings = Vec::new();
    for b in facts.of("django.settings_binding") {
        if facts.s(b, "name")? == Some("MIDDLEWARE") {
            bindings.push(*b);
        }
    }
    let items = match bindings.as_slice() {
        [] => return Ok(none("unbound")),
        [b] if b.status == Status::Known && matches!(facts.s(b, "form")?, Some("list") | Some("tuple")) => {
            facts.i(b, "items")?
        }
        _ => return Ok(none("gap")),
    };
    let mut comps: BTreeMap<i64, Vec<&Made>> = BTreeMap::new();
    for c in facts.of("django.path_component") {
        if facts.s(c, "module")? == module && facts.i(c, "index")? == index && facts.s(c, "layer")? == Some("middleware") {
            let Some(pos) = facts.i(c, "position")? else { return Ok(none("gap")) };
            comps.entry(pos).or_default().push(*c);
        }
    }
    let n = comps.len() as i64;
    if items != Some(n) || (0..n).any(|i| comps.get(&i).map_or(true, |v| v.len() != 1)) {
        return Ok(none("gap"));
    }
    let (not_stock, signin, template) = match stock_rows(facts, p)? {
        None => (Value::Null, Value::Null, Value::Null),
        Some(rows) => {
            let (mut ns, mut si) = (0usize, 0usize);
            for c in comps.values().flatten() {
                let row = match (facts.s(c, "qualified")?, facts.s(c, "origin")?) {
                    (Some(q), Some("library")) => rows.iter().find(|(class, _)| class.as_str() == q),
                    _ => None,
                };
                match row {
                    None => ns += 1,
                    Some((_, true)) => si += 1,
                    Some((_, false)) => {}
                }
            }
            // the read list against the rows in their places: as many, and at each position the row of that place
            let mut same = comps.len() == rows.len();
            for (i, (class, _)) in rows.iter().enumerate() {
                if !same {
                    break;
                }
                let at = comps.get(&(i as i64)).and_then(|v| v.first());
                same = match at {
                    Some(c) => {
                        facts.s(c, "origin")? == Some("library") && facts.s(c, "qualified")? == Some(class.as_str())
                    }
                    None => false,
                };
            }
            (int_v(ns), int_v(si), int_v(usize::from(same)))
        }
    };
    Ok(vec![
        ("mw_read", str_v("complete")),
        ("mw_listed", int_v(n as usize)),
        ("mw_not_stock", not_stock),
        ("mw_signin", signin),
        ("mw_template", template),
    ])
}

/// Whether a table of the makers' release form states the pin's release: its `releases` is a list of one text or
/// more, no text twice, and the pin's release text is one of them, letter for letter; and it carries no `release`
/// (the form of one release a table, not read). A table of any other form states no release.
pub(super) fn states_release(table: &[(String, Value)], rel: &str) -> bool {
    if json::get(table, "release").is_some() {
        return false;
    }
    let Some(Value::Arr(rs)) = json::get(table, "releases") else { return false };
    let mut seen: Vec<&str> = Vec::new();
    for r in rs {
        let Value::Str(t) = r else { return false };
        if seen.contains(&t.as_str()) {
            return false;
        }
        seen.push(t.as_str());
    }
    !seen.is_empty() && seen.contains(&rel)
}

/// The stock table's rows, each its class and whether its role is `signin`; none where the table is not handed, is of
/// another form than `middleware` reads, or the pin's release is none of its stated releases.
/// The stock table's rows, each its class and whether its role is `signin`, IN THE ORDER OF THEIR PLACES (the project
/// template's MIDDLEWARE list); None where the table is not of its form (`middleware`'s sentence).
pub(super) fn stock_rows(facts: &Facts, p: &PyInput) -> Result<Option<Vec<(String, bool)>>, Stop> {
    let Value::Str(rel) = release(facts)? else { return Ok(None) };
    let Some(bytes) = p.tables.get(STOCK_TABLE) else { return Ok(None) };
    let Ok(Value::Obj(table)) = json::parse_unique(bytes) else { return Ok(None) };
    if !states_release(&table, &rel) {
        return Ok(None);
    }
    let Some(Value::Arr(rows)) = json::get(&table, "rows") else { return Ok(None) };
    let mut out: Vec<(usize, String, bool)> = Vec::new();
    for r in rows {
        let Value::Obj(m) = r else { return Ok(None) };
        if m.len() != 3 {
            return Ok(None);
        }
        let Some(Value::Int(t)) = json::get(m, "place") else { return Ok(None) };
        let Ok(place) = t.parse::<usize>() else { return Ok(None) };
        if place.to_string() != *t || out.iter().any(|(q, _, _)| *q == place) {
            return Ok(None);
        }
        let (Some(class), Some(role)) =
            (json::get(m, "class").and_then(Value::as_str), json::get(m, "role").and_then(Value::as_str))
        else {
            return Ok(None);
        };
        let signin = match role {
            "signin" => true,
            "stock" => false,
            _ => return Ok(None),
        };
        if out.iter().any(|(_, c, _)| c == class) {
            return Ok(None);
        }
        out.push((place, class.to_string(), signin));
    }
    // the places are 0 to the count less one, each once (no place twice is held above)
    if out.iter().any(|(q, _, _)| *q >= out.len()) {
        return Ok(None);
    }
    out.sort_by_key(|(q, _, _)| *q);
    Ok(Some(out.into_iter().map(|(_, c, s)| (c, s)).collect()))
}

/// The form of a view's body: (body_plain, body_raises). Each is true only where every condition of its sentence is
/// told by a fact; any condition not told makes it false. No place is compared.
fn body(facts: &Facts, p: &PyInput, path: &str, def: &Made, def_id: &str) -> Result<(bool, bool), Stop> {
    // A generator defers its body until iterated, so neither a plain return nor a bare raise runs on call.
    if facts.b(def, "is_generator")? != Some(false) {
        return Ok((false, false));
    }
    let Some(scope) = module_scope(facts, path)? else { return Ok((false, false)) };
    // a Python gap over a kind read here, on this file, leaves both false
    if python_withheld(facts, &BODY_KINDS, path, &scope, None, &[])?.is_some() {
        return Ok((false, false));
    }
    // exactly ONE statement in the definition's own body: the definition's `statements` count and the statement
    // facts owned by it in its body field, with no owner statement
    if facts.i(def, "statements")? != Some(1) {
        return Ok((false, false));
    }
    let mut own = Vec::new();
    for s in facts.of("syn.statement") {
        if facts.s(s, "path")? == Some(path)
            && facts.s(s, "owner_definition")? == Some(def_id)
            && matches!(facts.v(s, "owner_statement")?, Value::Null)
            && facts.s(s, "body_field")? == Some("body")
        {
            own.push(*s);
        }
    }
    let [st] = own.as_slice() else { return Ok((false, false)) };
    if facts.i(st, "index")? != Some(0) || facts.b(st, "is_last")? != Some(true) {
        return Ok((false, false));
    }
    let class = facts.s(st, "statement_class")?;
    let (exit_kind, role) = match class {
        Some("Return") => ("return", "value"),
        Some("Raise") => ("raise", "exc"),
        _ => return Ok((false, false)),
    };
    let st_id = facts.id(st)?;
    // the statement's one exit fact, of its kind, its value a call
    let mut exits = Vec::new();
    for x in facts.of("syn.exit") {
        if facts.s(x, "statement")? == Some(st_id.as_str()) {
            exits.push(*x);
        }
    }
    let [x] = exits.as_slice() else { return Ok((false, false)) };
    if facts.s(x, "exit_kind")? != Some(exit_kind) || facts.s(x, "value_form")? != Some("call") {
        return Ok((false, false));
    }
    // the call that IS the statement's value (or exception): the one syn.call whose enclosure fact names the
    // statement's node as its ancestor at distance 1 in that role
    let Some(st_node) = facts.i(st, "node")? else { return Ok((false, false)) };
    let Some(st_node_fact) = facts.one_at("syn.node", path, st_node)? else { return Ok((false, false)) };
    let st_node_id = facts.id(st_node_fact)?;
    let mut calls = Vec::new();
    for c in facts.of("syn.call") {
        if facts.s(c, "path")? != Some(path) || facts.s(c, "statement")? != Some(st_id.as_str()) {
            continue;
        }
        let Some(cn) = facts.i(c, "node")? else { continue };
        for e in facts.at("syn.enclosure", path, cn)? {
            if facts.s(e, "ancestor")? == Some(st_node_id.as_str())
                && facts.s(e, "role")? == Some(role)
                && facts.i(e, "distance")? == Some(1)
            {
                calls.push(*c);
            }
        }
    }
    let [call] = calls.as_slice() else { return Ok((false, false)) };
    // a plain name, one positional argument, no keyword, no star
    if facts.s(call, "callee_form")? != Some("name")
        || facts.i(call, "parts")? != Some(1)
        || facts.i(call, "positional")? != Some(1)
        || facts.i(call, "keywords")? != Some(0)
        || facts.b(call, "has_star")? != Some(false)
        || facts.b(call, "has_double_star")? != Some(false)
    {
        return Ok((false, false));
    }
    let Some(callee) = facts.s(call, "dotted")? else { return Ok((false, false)) };
    // its one argument: position 0, no keyword, a known string constant
    let call_id = facts.id(call)?;
    let mut args = Vec::new();
    for a in facts.of("syn.call_argument") {
        if facts.s(a, "call")? == Some(call_id.as_str()) {
            args.push(*a);
        }
    }
    let [arg] = args.as_slice() else { return Ok((false, false)) };
    if facts.i(arg, "position")? != Some(0)
        || !matches!(facts.v(arg, "keyword")?, Value::Null)
        || facts.b(arg, "is_star")? != Some(false)
        || facts.b(arg, "is_double_star")? != Some(false)
        || facts.s(arg, "form")? != Some("literal")
    {
        return Ok((false, false));
    }
    let Some(lit_id) = facts.s(arg, "literal")? else { return Ok((false, false)) };
    let Some(lit) = facts.by_id("syn.literal", lit_id)? else { return Ok((false, false)) };
    if lit.status != Status::Known || facts.s(lit, "literal_type")? != Some("str") {
        return Ok((false, false));
    }
    let Some(text) = facts.s(lit, "value_str")? else { return Ok((false, false)) };
    if exit_kind == "return" {
        let letters = !text.is_empty() && text.bytes().all(|c| c.is_ascii_alphabetic());
        return Ok((letters && bound_from_http(facts, p, path, &scope, def_id, callee)?, false));
    }
    // a raise: of the plain name RuntimeError, the name bound, deleted, declared and taken as a parameter nowhere in
    // the module, and no cause, BY FACT: the exit fact's word is `raise` (a raise with a cause of any form is
    // `raise_from`, read above), and no enclosure fact stands under the statement in the role `cause` at distance
    // one (a name, an attribute chain, a call and a literal each have one). No place is compared.
    if callee != "RuntimeError" || !nowhere(facts, path, callee)? {
        return Ok((false, false));
    }
    for e in facts.of("syn.enclosure") {
        if facts.s(e, "path")? == Some(path)
            && facts.s(e, "ancestor")? == Some(st_node_id.as_str())
            && facts.s(e, "role")? == Some("cause")
            && facts.i(e, "distance")? == Some(1)
        {
            return Ok((false, false));
        }
    }
    Ok((false, true))
}

/// Whether a name is bound, deleted, declared global or nonlocal, or taken as a parameter NOWHERE in a file: no
/// syn.binding of the name (an assignment, a deletion, an import, a def, a class, a parameter each make one), no
/// syn.parameter of the name and no pysyn.scope_declaration of it.
fn nowhere(facts: &Facts, path: &str, name: &str) -> Result<bool, Stop> {
    for k in ["syn.binding", "syn.parameter", "pysyn.scope_declaration"] {
        for f in facts.of(k) {
            if facts.s(f, "path")? == Some(path) && facts.s(f, "name")? == Some(name) {
                return Ok(false);
            }
        }
    }
    Ok(true)
}

/// Whether a callee's plain name is the release's HttpResponse: bound once at the module's scope (its binding count
/// there 1), its one syn.binding in the whole file a from-import at the module scope, and the syn.import at that
/// binding's own place `from django.http import HttpResponse`, under its own name or `as` the callee's name (a
/// from-import of that name binding the plain name); no parameter of the definition
/// carries the name, and it is declared global or nonlocal nowhere in the file.
fn bound_from_http(facts: &Facts, p: &PyInput, path: &str, scope: &str, def_id: &str, name: &str) -> Result<bool, Stop> {
    if super::library_shadowed_hard(facts, p, "django.http")? {
        return Ok(false);
    }
    let mut counted = false;
    for c in facts.of("syn.binding_count") {
        if facts.s(c, "scope")? == Some(scope) && facts.s(c, "name")? == Some(name) {
            if facts.i(c, "count")? != Some(1) {
                return Ok(false);
            }
            counted = true;
        }
    }
    if !counted {
        return Ok(false);
    }
    let mut binds = Vec::new();
    for b in facts.of("syn.binding") {
        if facts.s(b, "path")? == Some(path) && facts.s(b, "name")? == Some(name) {
            binds.push(*b);
        }
    }
    let [b] = binds.as_slice() else { return Ok(false) };
    if facts.s(b, "scope")? != Some(scope) || facts.s(b, "construct")? != Some("import_from") {
        return Ok(false);
    }
    let Some(bn) = facts.i(b, "node")? else { return Ok(false) };
    let Some(imp) = facts.one_at("syn.import", path, bn)? else { return Ok(false) };
    if !matches!(facts.s(imp, "form")?, Some("from_import") | Some("from_import_as"))
        || facts.s(imp, "module")? != Some("django.http")
        || facts.i(imp, "level")? != Some(0)
        || facts.s(imp, "imported")? != Some("HttpResponse")
        || facts.s(imp, "local")? != Some(name)
    {
        return Ok(false);
    }
    for prm in facts.of("syn.parameter") {
        if facts.s(prm, "definition")? == Some(def_id) && facts.s(prm, "name")? == Some(name) {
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

/// The one fact of a kind this group made earlier (the settings state, the listing state); a stop where none or two
/// stand: the step list calls the earlier step first.
pub(super) fn the_one<'a>(facts: &Facts<'a>, kind: &str) -> Result<&'a Made, Stop> {
    match facts.of(kind) {
        [one] => Ok(*one),
        _ => Err(Stop),
    }
}
