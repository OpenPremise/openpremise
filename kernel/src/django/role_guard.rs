//! Role and permission guard fact-maker for Django (`IDENT-2`): emits `django.role_guard_entry` (one per
//! `django.url_entry` targeting a view) and `django.role_guard_listing` (one per input).
//!
//! Recognizes:
//! - Function-view and URL-wrapper decorators: `@permission_required(...)`, `@staff_member_required`,
//!   `@user_passes_test(fn, ...)`, and `@method_decorator(..., name="dispatch")` on class-based views.
//! - Class-based view mixins reached via `ViewClass.as_view(...)`: `PermissionRequiredMixin` (including
//!   `permission_required` non-empty check and `has_permission` / `get_permission_required` override checks) and
//!   `UserPassesTestMixin` (analyzing `test_func`).
//! - In-body leading role guards on function views: `if not request.user.<role>: return/raise ...` (and positive-form
//!   `if request.user.<role>: ... else: return/raise ...`), catching fall-through and inverted checks.
//! - Cross-URL alias bypasses: where one URL entry applies a role guard to an underlying view function or class and
//!   another URL entry exposes the same underlying view without a role guard.
//!
//! Reads only facts made by earlier steps (`syn.*`, `pysyn.*`, `django.*`) and the handed `PyInput`. Never opens
//! files, never invokes the evaluator, never holds state between calls.

use std::collections::BTreeMap;

use crate::guard_dominance::{chain, Outcome, Step};

use super::urls_read::{self, FileState};
use super::{Draft, Facts, finish, int, module_scope, str_v};
use crate::json::Value;
use crate::trunk::step::{Handed, Made, PyInput, Returned, Status, Stop};

pub const ENTRY_KIND: &str = "django.role_guard_entry";
pub const LISTING_KIND: &str = "django.role_guard_listing";

const LISTING_GAPS: &[&str] = &[
    "django.urlconf_form_outside",
    "django.entry_form_outside",
    "django.include_target_unread",
    "django.root_urlconf_unread",
    "django.settings_module_not_named",
    "django.declared_module_not_in_input",
    "django.declared_modules_differ",
    "django.settings_module_unread",
    "django.launcher_default_computed",
    "django.launcher_defaults_differ",
];

// Under the stock footing an authenticated caller without the required role
// passes the standard login check. Other wrappers need their own behavior read.
const BENIGN_DECORATORS: &[(&str, &str)] = &[("django.contrib.auth.decorators", "login_required")];

#[derive(Clone, Debug, PartialEq, Eq)]
enum GuardOutcome {
    None,
    Holds(&'static str),
    DisprovenVacuous(&'static str),
    DisprovenEmptyPerm(&'static str),
    DisprovenFallthrough(&'static str),
    UnreadPredicate(&'static str),
    UnreadDecorator(&'static str),
}

impl GuardOutcome {
    fn step(&self) -> Step {
        match self {
            Self::Holds(_) => Step::Deny,
            Self::UnreadDecorator(_) | Self::UnreadPredicate(_) => Step::Unresolved,
            _ => Step::Forward,
        }
    }

    fn state_and_form(&self) -> (&'static str, &'static str) {
        match self {
            GuardOutcome::None => ("none", "none"),
            GuardOutcome::Holds(f) => ("holds", f),
            GuardOutcome::DisprovenVacuous(f) => ("disproven_vacuous", f),
            GuardOutcome::DisprovenEmptyPerm(f) => ("disproven_empty_perm", f),
            GuardOutcome::DisprovenFallthrough(f) => ("disproven_fallthrough", f),
            GuardOutcome::UnreadPredicate(f) => ("unread_predicate", f),
            GuardOutcome::UnreadDecorator(f) => ("unread_decorator", f),
        }
    }
}

/// The decorators are ordered as called. A finding about a permissive component
/// needs a witnessed view effect at the end of the same request path.
fn conclude(steps: Vec<GuardOutcome>, terminal: Outcome) -> GuardOutcome {
    let result = chain(steps.iter().map(GuardOutcome::step), terminal);
    match result {
        Outcome::Denied => steps
            .into_iter()
            .find(|s| matches!(s, GuardOutcome::Holds(_)))
            .unwrap_or(GuardOutcome::UnreadPredicate("inbody_role")),
        Outcome::Unread => steps
            .into_iter()
            .find(|s| matches!(s, GuardOutcome::UnreadPredicate(_) | GuardOutcome::UnreadDecorator(_)))
            .unwrap_or(GuardOutcome::UnreadDecorator("unknown")),
        Outcome::Reaches => steps
            .into_iter()
            .find(|s| {
                matches!(
                    s,
                    GuardOutcome::DisprovenVacuous(_)
                        | GuardOutcome::DisprovenEmptyPerm(_)
                        | GuardOutcome::DisprovenFallthrough(_)
                )
            })
            .unwrap_or(GuardOutcome::None),
    }
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
enum PredEval {
    RoleCheck,
    AdmitsAny,
    LiteralTrue,
    LiteralFalse,
    EmptyPerm,
    Inverted,
    Unread,
}

struct ResolvedTarget<'a> {
    def: &'a Made,
    kind: &'static str, // "function_def" or "class_def"
    path: &'a str,
    qualified: String,
    line: i64,
}

struct EntryResult {
    entry_id: String,
    module: String,
    index: i64,
    route: String,
    view_qualified: Option<String>,
    view_kind: &'static str,
    guard_state: &'static str,
    guard_form: &'static str,
    alias_entry: Option<String>,
    def_path: Option<String>,
    def_line: Option<i64>,
}

/// Entrypoint for the `django_role_guard` maker step.
pub fn make(given: &Handed) -> Returned {
    let p = super::input(given)?;
    let facts = Facts::runtime(given);
    let roots = super::roots(p);

    let listing_read = compute_listing_read(&facts)?;
    let context = stock_context(&facts, p)?;
    let mut results: Vec<EntryResult> = Vec::new();

    for en in facts.of(super::url_entry::KIND) {
        if facts.s(en, "target")? != Some("view") {
            continue;
        }
        let entry_id = facts.id(en)?;
        let m = facts.s(en, "module")?.ok_or(Stop)?.to_string();
        let index = facts.i(en, "index")?.ok_or(Stop)?;
        let route = facts.s(en, "route_value")?.unwrap_or("").to_string();
        let path = facts.s(en, "path")?.ok_or(Stop)?;
        let scope = module_scope(&facts, path)?.ok_or(Stop)?;

        let list = match urls_read::read_list(&facts, path, &scope)? {
            Ok(l) => l,
            Err(_) => {
                results.push(EntryResult {
                    entry_id,
                    module: m,
                    index,
                    route,
                    view_qualified: None,
                    view_kind: "unresolved",
                    guard_state: "unread_listing",
                    guard_form: "unknown",
                    alias_entry: None,
                    def_path: None,
                    def_line: None,
                });
                continue;
            }
        };
        let Some(item) = list.items.get(index as usize) else {
            return Err(Stop);
        };
        let e = match urls_read::read_entry(&facts, p, path, &scope, item)? {
            Ok(e) => e,
            Err(_) => {
                results.push(EntryResult {
                    entry_id,
                    module: m,
                    index,
                    route,
                    view_qualified: None,
                    view_kind: "unresolved",
                    guard_state: "unread_listing",
                    guard_form: "unknown",
                    alias_entry: None,
                    def_path: None,
                    def_line: None,
                });
                continue;
            }
        };

        let arg_node = facts.i(e.arg1, "node")?.ok_or(Stop)?;
        let mut steps = Vec::new();
        let target = resolve_url_target(&facts, &roots, &m, path, &scope, arg_node, &mut steps, 0)?;

        match target {
            Ok(t) => {
                let mut dispatched = context.is_some()
                    && listing_read == "complete"
                    && root_dispatch(&facts, p, &m, path, &scope, &e, &list.items[..index as usize])?;
                if t.kind == "function_def" {
                    dispatched &= positional_view(&facts, t.def, 1)?;
                }
                if !dispatched {
                    steps.insert(0, GuardOutcome::UnreadDecorator("unknown"));
                }
                let terminal = if t.kind == "function_def" {
                    analyze_function_view(&facts, p, &roots, t.path, t.def, &mut steps)?
                } else {
                    analyze_class_view(&facts, p, &roots, t.path, t.def, &mut steps)?
                };
                let combined = conclude(steps, terminal);
                let (mut gs, gf) = combined.state_and_form();
                if matches!(context, Some(RoleSource::Selected { .. })) && gs.starts_with("disproven") {
                    gs = "unread_predicate";
                }
                results.push(EntryResult {
                    entry_id,
                    module: m,
                    index,
                    route,
                    view_qualified: Some(t.qualified),
                    view_kind: t.kind,
                    guard_state: gs,
                    guard_form: gf,
                    alias_entry: None,
                    def_path: Some(t.path.to_string()),
                    def_line: Some(t.line),
                });
            }
            Err(err_state) => {
                let (gs, gf) = (err_state, "unknown");
                results.push(EntryResult {
                    entry_id,
                    module: m,
                    index,
                    route,
                    view_qualified: None,
                    view_kind: "unresolved",
                    guard_state: gs,
                    guard_form: gf,
                    alias_entry: None,
                    def_path: None,
                    def_line: None,
                });
            }
        }
    }

    // Cross-URL alias bypass check: if the same underlying view function or class carries a valid role guard on
    // one URL entry and no role guard on another URL entry, the unguarded alias is DISPROVEN.
    let mut guarded_by_view: BTreeMap<String, String> = BTreeMap::new();
    for r in &results {
        if r.guard_state == "holds" {
            if let Some(vq) = &r.view_qualified {
                guarded_by_view.entry(vq.clone()).or_insert_with(|| r.route.clone());
            }
        }
    }
    for r in &mut results {
        if listing_read == "complete" && r.guard_state == "none" {
            if let Some(vq) = &r.view_qualified {
                if let Some(guarded_route) = guarded_by_view.get(vq) {
                    r.guard_state = if matches!(context, Some(RoleSource::Selected { .. })) {
                        "unread_predicate"
                    } else {
                        "disproven_alias"
                    };
                    r.guard_form = "permission_required";
                    r.alias_entry = Some(guarded_route.clone());
                }
            }
        }
    }

    let entries_total = results.len() as i64;
    let mut role_guarded_count = 0i64;
    let mut disproven_count = 0i64;
    let mut unread_count = 0i64;

    let mut drafts = Vec::with_capacity(results.len() + 1);
    for r in results {
        match r.guard_state {
            "holds" => role_guarded_count += 1,
            "disproven_alias" | "disproven_vacuous" | "disproven_fallthrough" | "disproven_empty_perm" => {
                disproven_count += 1;
            }
            "unread_predicate" | "unread_decorator" | "unread_view" | "unread_listing" | "unread_file"
            | "unread_import" => {
                unread_count += 1;
            }
            _ => {}
        }
        let positive = r.guard_state == "holds";
        let guard_place = r.def_path.clone().zip(r.def_line);
        let entry = Draft::known(
            ENTRY_KIND,
            vec![
                ("entry", Value::Str(r.entry_id)),
                ("module", Value::Str(r.module)),
                ("index", int(r.index)),
                ("route", Value::Str(r.route)),
                ("view_qualified", r.view_qualified.map_or(Value::Null, Value::Str)),
                ("view_kind", str_v(r.view_kind)),
                ("guard_state", str_v(r.guard_state)),
                ("guard_form", str_v(r.guard_form)),
                ("alias_entry", r.alias_entry.map_or(Value::Null, Value::Str)),
                ("def_path", r.def_path.map_or(Value::Null, Value::Str)),
                ("def_line", r.def_line.map_or(Value::Null, int)),
            ],
        );
        if positive && let Some(RoleSource::Selected { path, line }) = context {
            let on = super::draft_id(given.kinds, &entry)?;
            drafts.push(source_assumption(ENTRY_KIND, &on, path, line));
            if let Some((def_path, def_line)) = guard_place {
                drafts.push(source_assumption(ENTRY_KIND, &on, &def_path, def_line));
            }
        }
        drafts.push(entry);
    }

    let listing = Draft::known(
        LISTING_KIND,
        vec![
            ("doc", str_v("urls")),
            ("listing_read", str_v(listing_read)),
            ("entries_total", int(entries_total)),
            ("role_guarded_count", int(role_guarded_count)),
            ("disproven_count", int(disproven_count)),
            ("unread_count", int(unread_count)),
        ],
    );
    if role_guarded_count > 0 && unread_count == 0 && disproven_count == 0
        && let Some(RoleSource::Selected { path, line }) = context
    {
        let on = super::draft_id(given.kinds, &listing)?;
        drafts.push(source_assumption(LISTING_KIND, &on, path, line));
    }
    drafts.push(listing);
    finish(given.kinds, drafts)
}

fn source_assumption(kind: &str, on: &str, path: &str, line: i64) -> Draft {
    Draft::known("django.role_guard_assumption", vec![
        ("shape", str_v("selected_role_source")),
        ("path", str_v(path)),
        ("line", int(line)),
        ("on_kind", str_v(kind)),
        ("on", str_v(on)),
    ])
}

#[derive(Clone, Copy)]
enum RoleSource<'a> {
    Stock,
    Selected { path: &'a str, line: i64 },
}

/// Bind a literal app-label/model choice to its installed package. A local
/// replacement can contradict this reading and must be inspected separately.
fn role_source<'a>(facts: &Facts<'a>, p: &PyInput) -> Result<Option<RoleSource<'a>>, Stop> {
    let mut models = Vec::new();
    let mut apps = Vec::new();
    for &b in facts.of(super::settings_binding::KIND) {
        match facts.s(b, "name")? {
            Some("AUTH_USER_MODEL") => models.push(b),
            Some("INSTALLED_APPS") => apps.push(b),
            _ => {}
        }
    }
    for &g in facts.of(super::gap_kind(facts.kinds)?) {
        if facts.s(g, "withholds_name")? == Some("AUTH_USER_MODEL") {
            return Ok(None);
        }
    }
    if models.is_empty() {
        return Ok(Some(RoleSource::Stock));
    }
    let ([model], [installed]) = (models.as_slice(), apps.as_slice()) else { return Ok(None) };
    if model.status != Status::Known || facts.s(model, "form")? != Some("str")
        || super::kind_decl(facts.kinds, "django.role_guard_assumption").is_none() {
        return Ok(None);
    }
    let Some((app, class)) = facts.s(model, "value_str")?.and_then(|s| s.split_once('.')) else { return Ok(None) };
    if !app.as_bytes().first().is_some_and(u8::is_ascii_lowercase)
        || !app.bytes().all(|c| c.is_ascii_lowercase() || c.is_ascii_digit())
        || !class.as_bytes().first().is_some_and(u8::is_ascii_alphabetic)
        || !class.bytes().all(|c| c.is_ascii_alphanumeric() || c == b'_')
        || app == "django" || super::library_shadowed(facts, p, app)? {
        return Ok(None);
    }
    let Some(installed) = super::derived_read::sequence_strings(facts, Some(installed))? else { return Ok(None) };
    if installed.iter().filter(|&&s| s == app).count() != 1 {
        return Ok(None);
    }
    let mut pins = 0;
    for &pkg in facts.of("pysyn.pinned_package") {
        if pkg.status == Status::Known && facts.s(pkg, "package")? == Some(app) && facts.s(pkg, "release")?.is_some() {
            pins += 1;
        }
    }
    if pins != 1 {
        return Ok(None);
    }
    Ok(facts.s(model, "path")?.zip(facts.i(model, "line")?).map(|(path, line)| RoleSource::Selected { path, line }))
}

fn compute_listing_read(facts: &Facts) -> Result<&'static str, Stop> {
    let settings = facts.of(super::settings_state::KIND);
    let Some(ss) = settings.first() else {
        return Ok("settings_gap");
    };
    if facts.s(ss, "settings_read")? != Some("complete") {
        return Ok("settings_gap");
    }
    let gk = super::gap_kind(facts.kinds)?;
    for g in facts.of(gk) {
        if let Some(c) = facts.s(g, "construct")? {
            if LISTING_GAPS.contains(&c) {
                return Ok("walk_gap");
            }
        }
    }
    if let Some(ls) = facts.of(super::listing_state::KIND).first() {
        if facts.i(ls, "files_not_read")?.unwrap_or(0) > 0 {
            return Ok("file_gap");
        }
        if facts.i(ls, "imports_not_modelled")?.unwrap_or(0) > 0 {
            return Ok("import_gap");
        }
    }
    if facts.of(super::urlconf_list::KIND).is_empty() {
        return Ok("walk_gap");
    }
    Ok("complete")
}

/// A concrete GET on a converter-free path in the selected root. Django stops
/// at the first matching pattern. Includes and regular expressions need a
/// separate read of their prefix, captures and resolution order.
fn root_dispatch<'a>(
    facts: &Facts<'a>,
    p: &PyInput,
    module: &str,
    path: &'a str,
    scope: &str,
    entry: &urls_read::Entry<'a>,
    earlier: &[urls_read::Item<'a>],
) -> Result<bool, Stop> {
    use super::route_order::literal;
    if entry.constructor != "path" || !literal(entry.route) {
        return Ok(false);
    }
    let mut roots = Vec::new();
    for b in facts.of(super::settings_binding::KIND) {
        if facts.s(b, "name")? == Some(urls_read::ROOT_URLCONF) {
            roots.push((facts.s(b, "form")?, facts.s(b, "value_str")?));
        }
    }
    if roots.as_slice() != [(Some("str"), Some(module))] {
        return Ok(false);
    }
    for item in earlier {
        let Ok(prev) = urls_read::read_entry(facts, p, path, scope, item)? else { return Ok(false) };
        if prev.constructor != "path" || !literal(prev.route) || prev.route == entry.route
            || (prev.include_call.is_some() && entry.route.starts_with(prev.route))
        {
            return Ok(false);
        }
    }
    Ok(true)
}

/// Certify the ordinary request-only GET call (two positional arguments on
/// a bound class method including self). Unread call signatures remain open.
fn positional_view(facts: &Facts, def: &Made, expected: usize) -> Result<bool, Stop> {
    let id = facts.id(def)?;
    let mut positions = Vec::new();
    for p in facts.of("syn.parameter") {
        if facts.s(p, "definition")? != Some(&id[..]) {
            continue;
        }
        if p.status != Status::Known
            || !matches!(facts.s(p, "parameter_kind")?, Some("positional_only" | "positional_or_keyword"))
            || facts.b(p, "has_default")? != Some(false)
        {
            return Ok(false);
        }
        positions.push(facts.i(p, "index")?);
    }
    positions.sort();
    Ok(positions.into_iter().eq((0..expected as i64).map(Some)))
}

/// Resolve a URL entry's target expression node: bare function/class, `.as_view(...)`, or decorator-wrapped call.
fn resolve_url_target<'a>(
    facts: &Facts<'a>,
    roots: &[String],
    url_module: &str,
    path: &'a str,
    scope: &str,
    node: i64,
    wrapper_out: &mut Vec<GuardOutcome>,
    depth: usize,
) -> Result<Result<ResolvedTarget<'a>, &'static str>, Stop> {
    if depth > 8 {
        return Ok(Err("unread_view"));
    }

    // 1. Call expression: `Cls.as_view(...)`, `dec(args)(inner)`, or `dec(inner)`.
    if let Some(call) = facts.one_at("syn.call", path, node)? {
        if !matches!(call.status, Status::Known) {
            return Ok(Err("unread_view"));
        }
        let callee_form = facts.s(call, "callee_form")?;
        let last = facts.s(call, "last")?;

        // Case 1a: `Cls.as_view(...)` or `views.Cls.as_view(...)`
        if callee_form == Some("attribute_chain") && last == Some("as_view") {
            let dotted = facts.s(call, "dotted")?.unwrap_or("");
            let prefix = dotted.strip_suffix(".as_view").unwrap_or("");
            if prefix.is_empty() || !call_args(facts, call)?.is_empty() {
                return Ok(Err("unread_view"));
            }
            return resolve_dotted_def(facts, roots, url_module, path, scope, prefix, true);
        }

        // Case 1b: `dec(args...)(inner)` — callee is itself a call node!
        let call_node_id = node_fact_id(facts, path, node)?;
        if let Some(func_node) = child_node_by_role(facts, path, &call_node_id, "func")? {
            if let Some(inner_call) = facts.one_at("syn.call", path, func_node)? {
                let dec_outcome = classify_decorator_call(facts, roots, path, scope, inner_call)?;
                wrapper_out.push(dec_outcome);
                let args = call_args(facts, call)?;
                if args.len() == 1
                    && let Some(a0) = positional_arg(facts, &args, 0)?
                {
                    let inner_node = facts.i(a0, "node")?.ok_or(Stop)?;
                    return resolve_url_target(
                        facts,
                        roots,
                        url_module,
                        path,
                        scope,
                        inner_node,
                        wrapper_out,
                        depth + 1,
                    );
                }
                return Ok(Err("unread_view"));
            }
        }

        // Case 1c: bare decorator call `dec(inner)` (e.g. `staff_member_required(views.secret)` or `login_required(views.secret)`)
        if matches!(callee_form, Some("name" | "attribute_chain")) {
            let args = call_args(facts, call)?;
            if args.len() == 1
                && let Some(a0) = positional_arg(facts, &args, 0)?
            {
                let callee_dotted = facts.s(call, "dotted")?.unwrap_or("");
                let dec_outcome = classify_bare_decorator_name(facts, path, scope, callee_dotted)?;
                wrapper_out.push(dec_outcome);
                let inner_node = facts.i(a0, "node")?.ok_or(Stop)?;
                return resolve_url_target(facts, roots, url_module, path, scope, inner_node, wrapper_out, depth + 1);
            }
        }

        return Ok(Err("unread_view"));
    }

    // 2. Reference expression (`views.secret` or `secret`)
    if let Some(r) = facts.one_at("syn.reference", path, node)? {
        if let Some(dotted) = facts.s(r, "dotted")? {
            return resolve_dotted_def(facts, roots, url_module, path, scope, dotted, false);
        }
    }

    // Fallback: call_argument itself may carry dotted/form
    if let Some(arg) = facts.one_at("syn.call_argument", path, node)? {
        if let Some(dotted) = facts.s(arg, "dotted")? {
            return resolve_dotted_def(facts, roots, url_module, path, scope, dotted, false);
        }
    }

    Ok(Err("unread_view"))
}

/// Resolve a dotted name (`secret`, `views.secret`, `AdminView`, `views.AdminView`) in `(path, scope)` to a
/// function or class `syn.definition`.
fn resolve_dotted_def<'a>(
    facts: &Facts<'a>,
    roots: &[String],
    cur_module: &str,
    path: &'a str,
    scope: &str,
    dotted: &str,
    want_class: bool,
) -> Result<Result<ResolvedTarget<'a>, &'static str>, Stop> {
    let parts: Vec<&str> = dotted.split('.').collect();
    match parts.as_slice() {
        [name] => {
            if let Some(b) = bound_once(facts, path, scope, name)? {
                match facts.s(b, "construct")? {
                    Some("function_def") if !want_class => {
                        return load_local_def(facts, path, scope, name, cur_module, "function");
                    }
                    Some("class_def") if want_class => {
                        return load_local_def(facts, path, scope, name, cur_module, "class");
                    }
                    Some("import_from") => {
                        let Some(i) = urls_read::from_import_at(facts, path, b, name)? else {
                            return Ok(Err("unread_view"));
                        };
                        let Some(m) = urls_read::import_module(facts, path, i)? else {
                            return Ok(Err("unread_view"));
                        };
                        let imported = facts.s(i, "imported")?.ok_or(Stop)?;
                        return load_def_in_module(facts, roots, m, imported, if want_class { "class" } else { "function" });
                    }
                    _ => {}
                }
            }
            Ok(Err("unread_view"))
        }
        [root, attr] => {
            let Some(b) = bound_once(facts, path, scope, root)? else {
                return Ok(Err("unread_view"));
            };
            let target_mod = match facts.s(b, "construct")? {
                Some("import_from") => {
                    let Some(i) = urls_read::from_import_at(facts, path, b, root)? else {
                        return Ok(Err("unread_view"));
                    };
                    let Some(m) = urls_read::import_module(facts, path, i)? else {
                        return Ok(Err("unread_view"));
                    };
                    let n = facts.s(i, "imported")?.ok_or(Stop)?;
                    format!("{m}.{n}")
                }
                Some("import") => {
                    let bnode = facts.i(b, "node")?.ok_or(Stop)?;
                    let Some(i) = facts.one_at("syn.import", path, bnode)? else {
                        return Ok(Err("unread_view"));
                    };
                    let Some(m) = facts.s(i, "module")? else {
                        return Ok(Err("unread_view"));
                    };
                    m.to_string()
                }
                _ => return Ok(Err("unread_view")),
            };
            load_def_in_module(facts, roots, &target_mod, attr, if want_class { "class" } else { "function" })
        }
        _ => Ok(Err("unread_view")),
    }
}

fn load_def_in_module<'a>(
    facts: &Facts<'a>,
    roots: &[String],
    module: &str,
    name: &str,
    def_kind: &'static str,
) -> Result<Result<ResolvedTarget<'a>, &'static str>, Stop> {
    match urls_read::file_state(facts, roots, module)? {
        FileState::NoFile => Ok(Err("unread_view")),
        FileState::Unread { .. } => Ok(Err("unread_file")),
        FileState::Read { path, scope } => load_local_def(facts, path, &scope, name, module, def_kind),
    }
}

fn load_local_def<'a>(
    facts: &Facts<'a>,
    path: &'a str,
    scope: &str,
    name: &str,
    module: &str,
    def_kind: &'static str,
) -> Result<Result<ResolvedTarget<'a>, &'static str>, Stop> {
    let Some(b) = bound_once(facts, path, scope, name)? else {
        return Ok(Err("unread_view"));
    };
    let Some(sid) = facts.s(b, "statement")? else { return Ok(Err("unread_view")) };
    let Some(st) = facts.by_id("syn.statement", sid)? else { return Ok(Err("unread_view")) };
    if !super::in_module_body(facts, st)?
        || super::settings_binding::star_import(facts, path, scope)?
        || super::namespace_written(facts, path, scope)?
        || super::python_withheld(
            facts,
            &[
                "syn.definition",
                "syn.decorator",
                "syn.class_base",
                "syn.statement",
                "syn.binding",
                "syn.reference",
                "syn.call",
                "syn.call_argument",
                "syn.enclosure",
                "syn.import",
                "syn.exit",
                "pysyn.comparison",
            ],
            path,
            scope,
            None,
            &[],
        )?
        .is_some()
    {
        return Ok(Err("unread_view"));
    }
    let expected_construct = if def_kind == "class" { "class_def" } else { "function_def" };
    if facts.s(b, "construct")? != Some(expected_construct) {
        return Ok(Err("unread_view"));
    }
    let bnode = facts.i(b, "node")?.ok_or(Stop)?;
    let Some(def) = facts.one_at("syn.definition", path, bnode)? else {
        return Ok(Err("unread_view"));
    };
    if !matches!(def.status, Status::Known)
        || facts.s(def, "definition_kind")? != Some(def_kind)
        || facts.s(def, "name")? != Some(name)
    {
        return Ok(Err("unread_view"));
    }
    let Some(line) = facts.i(def, "line")? else {
        return Ok(Err("unread_view"));
    };
    let view_kind = if def_kind == "class" { "class_def" } else { "function_def" };
    Ok(Ok(ResolvedTarget {
        def,
        kind: view_kind,
        path,
        qualified: format!("{module}.{name}"),
        line,
    }))
}

/// Resolve a symbol's imported `(module, name)` in `(path, scope)`.
fn resolve_import_origin(
    facts: &Facts,
    path: &str,
    scope: &str,
    dotted: &str,
) -> Result<Option<(String, String)>, Stop> {
    if super::settings_binding::star_import(facts, path, scope)? || super::namespace_written(facts, path, scope)? {
        return Ok(None);
    }
    let parts: Vec<&str> = dotted.split('.').collect();
    if parts.is_empty() {
        return Ok(None);
    }
    let root = parts[0];
    let Some(b) = bound_once(facts, path, scope, root)? else {
        return Ok(None);
    };
    match facts.s(b, "construct")? {
        Some("import_from") => {
            let Some(i) = urls_read::from_import_at(facts, path, b, root)? else {
                return Ok(None);
            };
            let Some(m) = urls_read::import_module(facts, path, i)? else {
                return Ok(None);
            };
            let Some(imported) = facts.s(i, "imported")? else {
                return Ok(None);
            };
            if parts.len() == 1 {
                Ok(Some((m.to_string(), imported.to_string())))
            } else {
                let mut mod_parts = vec![m.to_string(), imported.to_string()];
                for seg in &parts[1..parts.len() - 1] {
                    mod_parts.push((*seg).to_string());
                }
                Ok(Some((mod_parts.join("."), parts[parts.len() - 1].to_string())))
            }
        }
        Some("import") => {
            let bnode = facts.i(b, "node")?.ok_or(Stop)?;
            let Some(i) = facts.one_at("syn.import", path, bnode)? else {
                return Ok(None);
            };
            let Some(m) = facts.s(i, "module")? else {
                return Ok(None);
            };
            if parts.len() == 1 {
                Ok(Some((m.to_string(), String::new())))
            } else {
                let mut mod_parts = vec![m.to_string()];
                for seg in &parts[1..parts.len() - 1] {
                    mod_parts.push((*seg).to_string());
                }
                Ok(Some((mod_parts.join("."), parts[parts.len() - 1].to_string())))
            }
        }
        _ => Ok(None),
    }
}

fn is_benign_decorator(origin: &(String, String)) -> bool {
    BENIGN_DECORATORS.iter().any(|(m, n)| origin.0 == *m && origin.1 == *n)
}

/// At a supported release the permission source and middleware stack must be
/// selected on this input. A custom backend or stack needs its own evidence.
fn stock_context<'a>(facts: &Facts<'a>, p: &PyInput) -> Result<Option<RoleSource<'a>>, Stop> {
    let states = facts.of(super::settings_state::KIND);
    let [state] = states else { return Ok(None) };
    if facts.s(state, "settings_read")? != Some("complete") || facts.s(state, "backends_form")? != Some("default") {
        return Ok(None);
    }
    if super::library_shadowed(facts, p, "django")? {
        return Ok(None);
    }
    let mut bindings = Vec::new();
    for b in facts.of(super::settings_binding::KIND) {
        if facts.s(b, "name")? == Some("MIDDLEWARE") {
            bindings.push(*b);
        }
    }
    let [b] = bindings.as_slice() else { return Ok(None) };
    if b.status != Status::Known || !matches!(facts.s(b, "form")?, Some("list" | "tuple")) {
        return Ok(None);
    }
    let Some(stock) = super::derived_read::stock_rows(facts, p)? else { return Ok(None) };
    let id = facts.id(b)?;
    let mut items = BTreeMap::new();
    for item in facts.of(super::settings_item::KIND) {
        if facts.s(item, "binding")? == Some(&id[..]) {
            let (Some(i), Some(name)) = (facts.i(item, "index")?, facts.s(item, "value_str")?) else {
                return Ok(None);
            };
            if items.insert(i, name).is_some() {
                return Ok(None);
            }
        }
    }
    if facts.i(b, "items")? != Some(items.len() as i64) {
        return Ok(None);
    }
    // The stock session and authentication middleware establish request.user.
    if items.len() == stock.len()
        && items.values().any(|&name| name == "django.contrib.auth.middleware.AuthenticationMiddleware")
        && stock.iter().enumerate().all(|(i, (name, _))| items.get(&(i as i64)).copied() == Some(&name[..])) {
        role_source(facts, p)
    } else {
        Ok(None)
    }
}

fn decorators<'a>(facts: &Facts<'a>, def: &Made) -> Result<Option<Vec<&'a Made>>, Stop> {
    let id = facts.id(def)?;
    let mut list = BTreeMap::new();
    for d in facts.of("syn.decorator") {
        if facts.s(d, "definition")? == Some(&id[..]) {
            let Some(i) = facts.i(d, "index")? else { return Ok(None) };
            if d.status != Status::Known || list.insert(i, *d).is_some() {
                return Ok(None);
            }
        }
    }
    if facts.i(def, "decorators")? != Some(list.len() as i64) || !list.keys().copied().eq(0..list.len() as i64) {
        return Ok(None);
    }
    Ok(Some(list.into_values().collect()))
}

fn analyze_function_view<'a>(
    facts: &Facts<'a>,
    p: &PyInput,
    roots: &[String],
    path: &'a str,
    def: &'a Made,
    steps: &mut Vec<GuardOutcome>,
) -> Result<Outcome, Stop> {
    let scope = module_scope(facts, path)?.ok_or(Stop)?;
    let Some(decs) = decorators(facts, def)? else { return Ok(Outcome::Unread) };
    for d in decs {
        let dnode = facts.i(d, "node")?.ok_or(Stop)?;
        let res = if facts.b(d, "is_call")? == Some(true) {
            if let Some(call) = facts.one_at("syn.call", path, dnode)? {
                classify_decorator_call(facts, roots, path, &scope, call)?
            } else {
                GuardOutcome::UnreadDecorator("unknown")
            }
        } else {
            classify_bare_decorator_name(facts, path, &scope, facts.s(d, "dotted")?.unwrap_or(""))?
        };
        steps.push(res);
    }
    analyze_inbody_role_guard(facts, p, path, def, steps)
}

fn classify_bare_decorator_name(facts: &Facts, path: &str, scope: &str, dotted: &str) -> Result<GuardOutcome, Stop> {
    if dotted.is_empty() {
        return Ok(GuardOutcome::UnreadDecorator("unknown"));
    }
    if let Some(origin) = resolve_import_origin(facts, path, scope, dotted)? {
        if origin.0 == "django.contrib.admin.views.decorators" && origin.1 == "staff_member_required" {
            return Ok(GuardOutcome::Holds("staff_member_required"));
        }
        if is_benign_decorator(&origin) {
            return Ok(GuardOutcome::None);
        }
    }
    Ok(GuardOutcome::UnreadDecorator("unknown"))
}

fn classify_decorator_call<'a>(
    facts: &Facts<'a>,
    roots: &[String],
    path: &'a str,
    scope: &str,
    call: &'a Made,
) -> Result<GuardOutcome, Stop> {
    let dotted = facts.s(call, "dotted")?.unwrap_or("");
    if dotted.is_empty() {
        return Ok(GuardOutcome::UnreadDecorator("unknown"));
    }
    let Some(origin) = resolve_import_origin(facts, path, scope, dotted)? else {
        return Ok(GuardOutcome::UnreadDecorator("unknown"));
    };
    if facts.b(call, "has_star")? != Some(false) || facts.b(call, "has_double_star")? != Some(false) {
        return Ok(GuardOutcome::UnreadDecorator("unknown"));
    }

    // @permission_required(perm, ...)
    if origin.0 == "django.contrib.auth.decorators" && origin.1 == "permission_required" {
        let args = call_args(facts, call)?;
        // Both literal values choose a stock denial response. The option
        // changes how refusal is reported, not the permission being checked.
        let raise = keyword_arg(facts, &args, "raise_exception")?;
        if args.len() != 1 + usize::from(raise.is_some()) {
            return Ok(GuardOutcome::UnreadDecorator("permission_required"));
        }
        if let Some(option) = raise {
            let Some(literal_id) = facts.s(option, "literal")? else {
                return Ok(GuardOutcome::UnreadDecorator("permission_required"));
            };
            let Some(literal) = facts.by_id("syn.literal", literal_id)? else {
                return Ok(GuardOutcome::UnreadDecorator("permission_required"));
            };
            if literal.status != Status::Known || facts.b(literal, "value_bool")?.is_none() {
                return Ok(GuardOutcome::UnreadDecorator("permission_required"));
            }
        }
        let perm_arg = match positional_arg(facts, &args, 0)? {
            Some(a) => Some(a),
            None => keyword_arg(facts, &args, "perm")?,
        };
        let Some(arg) = perm_arg else {
            return Ok(GuardOutcome::UnreadDecorator("permission_required"));
        };
        let Some(value) = facts.s(arg, "value")? else {
            return Ok(GuardOutcome::UnreadDecorator("permission_required"));
        };
        let Some((value_path, anode)) = resolve_node_id(facts, value)? else {
            return Ok(GuardOutcome::UnreadDecorator("permission_required"));
        };
        if value_path != path {
            return Ok(GuardOutcome::UnreadDecorator("permission_required"));
        }
        return match check_nonempty_perm_literal(facts, path, anode)? {
            PermLit::NonEmpty => Ok(GuardOutcome::Holds("permission_required")),
            PermLit::EmptySequence => Ok(GuardOutcome::DisprovenEmptyPerm("permission_required")),
            PermLit::Unread => Ok(GuardOutcome::UnreadDecorator("permission_required")),
        };
    }

    // @staff_member_required(...)
    if origin.0 == "django.contrib.admin.views.decorators" && origin.1 == "staff_member_required" {
        return Ok(if call_args(facts, call)?.is_empty() {
            GuardOutcome::Holds("staff_member_required")
        } else {
            GuardOutcome::UnreadDecorator("staff_member_required")
        });
    }

    // @user_passes_test(fn, ...)
    if origin.0 == "django.contrib.auth.decorators" && origin.1 == "user_passes_test" {
        let args = call_args(facts, call)?;
        if args.len() != 1 {
            return Ok(GuardOutcome::UnreadPredicate("user_passes_test"));
        }
        let fn_arg = match positional_arg(facts, &args, 0)? {
            Some(a) => Some(a),
            None => keyword_arg(facts, &args, "test_func")?,
        };
        let Some(arg) = fn_arg else {
            return Ok(GuardOutcome::UnreadPredicate("user_passes_test"));
        };
        let anode = facts.i(arg, "node")?.ok_or(Stop)?;
        return analyze_predicate_arg(facts, roots, path, scope, anode, "user_passes_test");
    }

    if is_benign_decorator(&origin) && call_args(facts, call)?.is_empty() {
        return Ok(GuardOutcome::None);
    }
    Ok(GuardOutcome::UnreadDecorator("unknown"))
}

/// Match direct stock as_view registration. Other profiles still interpret
/// class routes with their own method-specific readers.
pub(super) fn entry_class_target<'a>(
    facts: &Facts<'a>, roots: &[String], module: &str, path: &'a str, scope: &str, arg: &Made,
) -> Result<Option<(&'a Made, String, &'a str)>, Stop> {
    let Some(node) = facts.i(arg, "node")? else { return Ok(None) };
    let Some(call) = facts.one_at("syn.call", path, node)? else { return Ok(None) };
    if call.status != Status::Known
        || facts.s(call, "callee_form")? != Some("attribute_chain")
        || facts.i(call, "positional")? != Some(0) || facts.i(call, "keywords")? != Some(0)
        || facts.b(call, "has_star")? != Some(false) || facts.b(call, "has_double_star")? != Some(false)
        || !call_args(facts, call)?.is_empty()
    { return Ok(None); }
    let Some(class) = facts.s(call, "dotted")?.and_then(|name| name.strip_suffix(".as_view"))
        else { return Ok(None) };
    let Ok(target) = resolve_dotted_def(facts, roots, module, path, scope, class, true)?
        else { return Ok(None) };
    if target.path == path && facts.i(call, "line")?.is_none_or(|line| target.line >= line) {
        return Ok(None);
    }
    if !class_entry_denies(facts, roots, target.path, target.def, &target.qualified)? {
        return Ok(None);
    }
    Ok(Some((target.def, target.qualified, target.path)))
}

/// Follow a single local inheritance spine with an optional stock guard per
/// class. The first mixin in the resulting dispatch chain decides anonymous
/// admission. Reject class hooks or generated members before crediting it.
fn class_entry_denies<'a>(
    facts: &Facts<'a>, roots: &[String], mut path: &'a str, mut def: &'a Made, qualified: &str,
) -> Result<bool, Stop> {
    let mut wrappers = Vec::new();
    let mut permissions = None;
    let mut qualified = qualified.to_owned();
    for _ in 0..12 {
        if facts.i(def, "decorators")? != Some(0) || facts.s(def, "definition_kind")? != Some("class") {
            return Ok(false);
        }
        let scope = module_scope(facts, path)?.ok_or(Stop)?;
        let class_scope = facts.s(def, "opens")?.ok_or(Stop)?;
        let class_id = facts.id(def)?;
        for &write in facts.of("pysyn.receiver_write") {
            if facts.s(write, "receiver_qualified")? == Some(qualified.as_str()) {
                return Ok(false);
            }
        }
        let mut member_count = 0;
        let mut members = std::collections::BTreeSet::new();
        for &statement in facts.of("syn.statement") {
            if facts.s(statement, "owner_definition")? != Some(class_id.as_str())
                || facts.s(statement, "owner_statement")?.is_some() { continue; }
            member_count += 1;
            if statement.status != Status::Known
                || !(matches!(facts.s(statement, "statement_class")?, Some("FunctionDef" | "Assign" | "Pass"))
                    || is_docstring_stmt(facts, path, statement)?)
            {
                return Ok(false);
            }
        }
        if facts.i(def, "statements")? != Some(member_count) { return Ok(false); }
        for &b in facts.of("syn.binding") {
            if facts.s(b, "path")? != Some(path) || facts.s(b, "scope")? != Some(class_scope) { continue; }
            let name = facts.s(b, "name")?.ok_or(Stop)?;
            if b.status != Status::Known || !members.insert(name) { return Ok(false); }
            match (name, facts.s(b, "construct")?) {
                ("get" | "head" | "post" | "put" | "patch" | "delete" | "options" | "trace", Some("function_def")) => {
                    let Some(method) = facts.one_at("syn.definition", path, facts.i(b, "node")?.ok_or(Stop)?)?
                        else { return Ok(false) };
                    if method.status != Status::Known || facts.i(method, "decorators")? != Some(0)
                        || facts.i(method, "type_params")? != Some(0)
                        || facts.b(method, "is_async")? != Some(false)
                        || facts.b(method, "is_generator")? != Some(false)
                    { return Ok(false); }
                    let method_id = facts.id(method)?;
                    for &parameter in facts.of("syn.parameter") {
                        if facts.s(parameter, "definition")? == Some(method_id.as_str())
                            && facts.b(parameter, "has_default")? != Some(false)
                        { return Ok(false); }
                    }
                }
                ("permission_required" | "raise_exception" | "http_method_names", Some("assign")) => {
                    let Some(statement) = facts.s(b, "statement")? else { return Ok(false) };
                    let Some(st) = facts.by_id("syn.statement", statement)? else { return Ok(false) };
                    if st.status != Status::Known
                        || facts.s(st, "path")? != Some(path)
                        || facts.s(st, "owner_definition")? != Some(class_id.as_str())
                        || facts.s(st, "owner_statement")?.is_some()
                        || facts.s(st, "body_field")? != Some("body")
                        || facts.s(st, "statement_class")? != Some("Assign")
                    { return Ok(false); }
                    let Some(value) = super::value_literal(facts, st)? else { return Ok(false) };
                    if value.status != Status::Known { return Ok(false); }
                    match name {
                        "permission_required" => {
                            let read = check_nonempty_perm_literal(facts, path, facts.i(value, "node")?.ok_or(Stop)?)?;
                            permissions.get_or_insert(read == PermLit::NonEmpty);
                        }
                        "raise_exception" if facts.b(value, "value_bool")?.is_some() => {}
                        "http_method_names" => {
                            let Some(items) = super::display_items(facts, value)? else { return Ok(false) };
                            for item in items {
                                if item.status != Status::Known || !matches!(facts.s(item, "value_str")?,
                                    Some("get" | "head" | "post" | "put" | "patch" | "delete" | "options" | "trace"))
                                { return Ok(false); }
                            }
                        }
                        _ => return Ok(false),
                    }
                }
                _ => return Ok(false),
            }
        }
        let mut bases = BTreeMap::new();
        for &base in facts.of("syn.class_base") {
            if facts.s(base, "class")? != Some(class_id.as_str()) { continue; }
            if base.status != Status::Known || facts.b(base, "is_keyword")? != Some(false)
                || !matches!(facts.s(base, "form")?, Some("name" | "attribute_chain"))
            { return Ok(false); }
            let dotted = facts.s(base, "dotted")?.ok_or(Stop)?;
            let index = facts.i(base, "index")?.ok_or(Stop)?;
            if bases.insert(index, dotted).is_some() { return Ok(false); }
        }
        if !bases.keys().copied().eq(0..bases.len() as i64) { return Ok(false); }
        let bases: Vec<_> = bases.into_values().collect();
        let parent = match bases.as_slice() {
            [parent] => *parent,
            [first, parent] => {
                let origin = resolve_import_origin(facts, path, &scope, first)?;
                let mixin = match origin.as_ref().map(|(m, n)| (m.as_str(), n.as_str())) {
                    Some(("django.contrib.auth.mixins", "LoginRequiredMixin")) => "login",
                    Some(("django.contrib.auth.mixins", "PermissionRequiredMixin")) => "permission",
                    _ => return Ok(false),
                };
                if wrappers.contains(&mixin) { return Ok(false); }
                wrappers.push(mixin);
                *parent
            }
            _ => return Ok(false),
        };
        let origin = resolve_import_origin(facts, path, &scope, parent)?;
        if matches!(origin.as_ref().map(|(m, n)| (m.as_str(), n.as_str())),
            Some(("django.views" | "django.views.generic" | "django.views.generic.base", "View")))
        {
            return Ok(match wrappers.first() {
                Some(&"login") => true,
                Some(&"permission") => permissions == Some(true),
                _ => false,
            });
        }
        let Some(module) = module_name_of_path(facts, path)? else { return Ok(false) };
        let Ok(parent) = resolve_dotted_def(facts, roots, module, path, &scope, parent, true)?
            else { return Ok(false) };
        if parent.path == path && facts.i(def, "line")?.is_none_or(|line| parent.line >= line) {
            return Ok(false);
        }
        path = parent.path;
        def = parent.def;
        qualified = parent.qualified;
    }
    Ok(false)
}

/// Credit only a directly read stock dispatch. Unknown multiple inheritance and
/// user dispatch/denial hooks need the effective method resolution order.
fn analyze_class_view<'a>(
    facts: &Facts<'a>,
    p: &PyInput,
    roots: &[String],
    path: &'a str,
    def: &'a Made,
    steps: &mut Vec<GuardOutcome>,
) -> Result<Outcome, Stop> {
    let scope = module_scope(facts, path)?.ok_or(Stop)?;
    let cid = facts.id(def)?;
    let unread = GuardOutcome::UnreadDecorator("unknown");
    let Some(decs) = decorators(facts, def)? else {
        steps.push(unread);
        return Ok(Outcome::Unread);
    };
    let mut class_steps = Vec::new();
    for dec in decs {
        let n = facts.i(dec, "node")?.ok_or(Stop)?;
        let effect = match facts.one_at("syn.call", path, n)? {
            Some(call)
                if resolve_import_origin(facts, path, &scope, facts.s(call, "dotted")?.unwrap_or(""))?
                    == Some(("django.utils.decorators".to_string(), "method_decorator".to_string())) =>
            {
                let args = call_args(facts, call)?;
                if args.len() == 2
                    && let (Some(a), Some(k)) = (positional_arg(facts, &args, 0)?, keyword_arg(facts, &args, "name")?)
                    && let Some(lit) = facts.one_at("syn.literal", path, facts.i(k, "node")?.ok_or(Stop)?)?
                    && facts.s(lit, "value_str")? == Some("dispatch")
                {
                    let n = facts.i(a, "node")?.ok_or(Stop)?;
                    if let Some(inner) = facts.one_at("syn.call", path, n)? {
                        classify_decorator_call(facts, roots, path, &scope, inner)?
                    } else if let Some(r) = facts.one_at("syn.reference", path, n)? {
                        classify_bare_decorator_name(facts, path, &scope, facts.s(r, "dotted")?.unwrap_or(""))?
                    } else {
                        unread.clone()
                    }
                } else {
                    unread.clone()
                }
            }
            _ => unread.clone(),
        };
        class_steps.push(effect);
    }
    let mut bases = BTreeMap::new();
    for b in facts.of("syn.class_base") {
        if facts.s(b, "class")? == Some(&cid[..]) {
            let origin = resolve_import_origin(facts, path, &scope, facts.s(b, "dotted")?.unwrap_or(""))?;
            if facts.b(b, "is_keyword")? != Some(false)
                || b.status != Status::Known
                || bases.insert(facts.i(b, "index")?.ok_or(Stop)?, origin).is_some()
            {
                steps.push(unread);
                return Ok(Outcome::Unread);
            }
        }
    }
    let seq: Vec<_> = bases.values().map(|v| v.as_ref().map(|(m, n)| (&m[..], &n[..]))).collect();
    let mixin = match seq.as_slice() {
        [Some(("django.views" | "django.views.generic" | "django.views.generic.base", "View"))]
        | [Some(("django.contrib.auth.mixins", "LoginRequiredMixin")),
           Some(("django.views" | "django.views.generic" | "django.views.generic.base", "View"))] => None,
        [
            Some(("django.contrib.auth.mixins", name @ ("UserPassesTestMixin" | "PermissionRequiredMixin"))),
            Some(("django.views" | "django.views.generic" | "django.views.generic.base", "View")),
        ] => Some(*name),
        _ => {
            steps.push(unread);
            return Ok(Outcome::Unread);
        }
    };
    let opens = facts.s(def, "opens")?.ok_or(Stop)?;
    let allowed = [
        "get",
        "post",
        "head",
        "put",
        "delete",
        "patch",
        "options",
        "test_func",
        "has_permission",
        "permission_required",
        "raise_exception",
    ];
    let mut members = std::collections::BTreeSet::new();
    for b in facts.of("syn.binding") {
        if facts.s(b, "path")? == Some(path) && facts.s(b, "scope")? == Some(opens) {
            let name = facts.s(b, "name")?.unwrap_or("");
            if !members.insert(name)
                || !allowed.contains(&name)
                || facts.s(b, "construct")?
                    != Some(if matches!(name, "permission_required" | "raise_exception") { "assign" } else { "function_def" })
            {
                steps.push(unread);
                return Ok(Outcome::Unread);
            }
            if name == "raise_exception" {
                let literal = match facts.s(b, "statement")? {
                    Some(id) => match facts.by_id("syn.statement", id)? {
                        Some(statement) => super::value_literal(facts, statement)?,
                        None => None,
                    },
                    None => None,
                };
                let is_boolean = match literal {
                    Some(value) if value.status == Status::Known => facts.b(value, "value_bool")?.is_some(),
                    _ => false,
                };
                if !is_boolean {
                    steps.push(unread);
                    return Ok(Outcome::Unread);
                }
            }
        }
    }
    steps.extend(class_steps);
    let local = [(path, def)];
    match mixin {
        Some("PermissionRequiredMixin") => {
            let guard = if let Some((mp, method)) = find_class_method(facts, &local, "has_permission")? {
                analyze_method_predicate(facts, mp, method, "permission_required_mixin")?
            } else {
                match find_class_attr_perm(facts, &local, "permission_required")? {
                    Some(PermLit::NonEmpty) => GuardOutcome::Holds("permission_required_mixin"),
                    Some(PermLit::EmptySequence) => GuardOutcome::DisprovenEmptyPerm("permission_required_mixin"),
                    _ => GuardOutcome::UnreadDecorator("permission_required_mixin"),
                }
            };
            steps.push(guard);
        }
        Some(_) => {
            steps.push(if let Some((mp, method)) = find_class_method(facts, &local, "test_func")? {
                analyze_method_predicate(facts, mp, method, "user_passes_test_mixin")?
            } else {
                GuardOutcome::UnreadPredicate("user_passes_test_mixin")
            });
        }
        None => {}
    }
    if let Some((mp, method)) = find_class_method(facts, &local, "get")? {
        if facts.i(method, "decorators")? == Some(0) && positional_view(facts, method, 2)? {
            let stmts = def_body_statements(facts, &facts.id(method)?)?;
            return branch_outcome(facts, p, mp, method, &stmts);
        }
    }
    Ok(Outcome::Unread)
}

fn find_class_method<'a>(
    facts: &Facts<'a>,
    chain: &[(&'a str, &'a Made)],
    method_name: &str,
) -> Result<Option<(&'a str, &'a Made)>, Stop> {
    for (path, cls_def) in chain {
        let Some(opens) = facts.s(cls_def, "opens")? else {
            continue;
        };
        for d in facts.of("syn.definition") {
            if facts.s(d, "path")? == Some(*path)
                && facts.s(d, "bound_in")? == Some(opens)
                && facts.s(d, "definition_kind")? == Some("function")
                && facts.s(d, "name")? == Some(method_name)
            {
                return Ok(Some((*path, *d)));
            }
        }
    }
    Ok(None)
}

fn find_class_attr_perm(facts: &Facts, chain: &[(&str, &Made)], attr_name: &str) -> Result<Option<PermLit>, Stop> {
    for (path, cls_def) in chain {
        let Some(opens) = facts.s(cls_def, "opens")? else {
            continue;
        };
        for b in facts.of("syn.binding") {
            if facts.s(b, "path")? == Some(*path)
                && facts.s(b, "scope")? == Some(opens)
                && facts.s(b, "name")? == Some(attr_name)
                && facts.s(b, "construct")? == Some("assign")
            {
                let Some(sid) = facts.s(b, "statement")? else {
                    return Ok(Some(PermLit::Unread));
                };
                let Some(st) = facts.by_id("syn.statement", sid)? else {
                    return Ok(Some(PermLit::Unread));
                };
                let snode = facts.i(st, "node")?.ok_or(Stop)?;
                let snid = node_fact_id(facts, path, snode)?;
                if let Some(val_node) = child_node_by_role(facts, path, &snid, "value")? {
                    return Ok(Some(check_nonempty_perm_literal(facts, path, val_node)?));
                }
                return Ok(Some(PermLit::Unread));
            }
        }
    }
    Ok(None)
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
enum PermLit {
    NonEmpty,
    EmptySequence,
    Unread,
}

fn check_nonempty_perm_literal(facts: &Facts, path: &str, node: i64) -> Result<PermLit, Stop> {
    let Some(lit) = facts.one_at("syn.literal", path, node)? else {
        return Ok(PermLit::Unread);
    };
    match facts.s(lit, "literal_type")? {
        Some("str") => {
            if facts.s(lit, "value_str")?.is_some_and(|s| !s.trim().is_empty()) {
                Ok(PermLit::NonEmpty)
            } else {
                Ok(PermLit::Unread)
            }
        }
        Some("none") => Ok(PermLit::Unread),
        Some("tuple" | "list") => {
            let count = facts.i(lit, "items")?.unwrap_or(0);
            if count == 0 {
                return Ok(PermLit::EmptySequence);
            }
            if facts.b(lit, "all_items_literal")? != Some(true) {
                return Ok(PermLit::Unread);
            }
            let lit_id = facts.id(lit)?;
            let mut found = 0i64;
            for child in facts.of("syn.literal") {
                if facts.s(child, "parent")? == Some(&lit_id[..]) {
                    found += 1;
                    if facts.s(child, "literal_type")? != Some("str")
                        || !facts.s(child, "value_str")?.is_some_and(|s| !s.trim().is_empty())
                    {
                        return Ok(PermLit::Unread);
                    }
                }
            }
            if found == count { Ok(PermLit::NonEmpty) } else { Ok(PermLit::Unread) }
        }
        _ => Ok(PermLit::Unread),
    }
}

/// Analyze a `@user_passes_test(arg)` predicate argument (lambda or named function).
fn analyze_predicate_arg<'a>(
    facts: &Facts<'a>,
    roots: &[String],
    path: &'a str,
    scope: &str,
    node: i64,
    form: &'static str,
) -> Result<GuardOutcome, Stop> {
    // 1. Inline lambda: `lambda u: ...`
    if let Some(def) = facts.one_at("syn.definition", path, node)? {
        if facts.s(def, "definition_kind")? == Some("lambda") {
            let Some(user_param) = single_receiver(facts, def)? else {
                return Ok(GuardOutcome::UnreadPredicate(form));
            };
            let lnode_id = node_fact_id(facts, path, node)?;
            let Some(body_node) = child_node_by_role(facts, path, &lnode_id, "body")? else {
                return Ok(GuardOutcome::UnreadPredicate(form));
            };
            let ev = eval_role_expr(facts, path, body_node, user_param, 0)?;
            return Ok(pred_eval_to_outcome(ev, form));
        }
    }

    // 2. Reference to an in-repo function `def check(u): return ...`
    let site = facts.one_at("syn.reference", path, node)?.or(facts.one_at("syn.call_argument", path, node)?);
    if let Some(site) = site && site.status == Status::Known
        && let Some(dotted) = facts.s(site, "dotted")? {
        let cur_mod = module_name_of_path(facts, path)?.unwrap_or("");
        if let Ok(target) = resolve_dotted_def(facts, roots, cur_mod, path, scope, dotted, false)? {
            if target.path == path && facts.i(site, "line")?.is_none_or(|line| target.line >= line) {
                return Ok(GuardOutcome::UnreadPredicate(form));
            }
            let Some(user_param) = single_receiver(facts, target.def)? else {
                return Ok(GuardOutcome::UnreadPredicate(form));
            };
            if facts.s(target.def, "definition_kind")? != Some("function")
                || facts.b(target.def, "is_async")? != Some(false)
                || facts.b(target.def, "is_generator")? != Some(false)
            {
                return Ok(GuardOutcome::UnreadPredicate(form));
            }
            return analyze_fn_body_predicate(facts, target.path, target.def, user_param, form);
        }
    }

    Ok(GuardOutcome::UnreadPredicate(form))
}

/// Analyze a CBV method predicate (`def test_func(self): ...` or `def has_permission(self): ...`).
fn analyze_method_predicate<'a>(
    facts: &Facts<'a>,
    path: &str,
    def: &'a Made,
    form: &'static str,
) -> Result<GuardOutcome, Stop> {
    let Some(self_name) = single_receiver(facts, def)? else { return Ok(GuardOutcome::UnreadPredicate(form)) };
    let user_prefix = format!("{self_name}.request.user");
    analyze_fn_body_predicate(facts, path, def, &user_prefix, form)
}

fn analyze_fn_body_predicate(
    facts: &Facts,
    path: &str,
    def: &Made,
    user_prefix: &str,
    form: &'static str,
) -> Result<GuardOutcome, Stop> {
    let def_id = facts.id(def)?;
    let stmts = def_body_statements(facts, &def_id)?;
    // Skip optional leading docstring
    let start = if stmts.first().is_some_and(|s| is_docstring_stmt(facts, path, s).unwrap_or(false)) { 1 } else { 0 };
    if facts.i(def, "decorators")? != Some(0)
        || facts.b(def, "is_async")? != Some(false)
        || facts.b(def, "is_generator")? != Some(false)
    {
        return Ok(GuardOutcome::UnreadPredicate(form));
    }
    let rest = &stmts[start..];
    if rest.len() == 1 && facts.s(rest[0], "statement_class")? == Some("Return") {
        let rnode = facts.i(rest[0], "node")?.ok_or(Stop)?;
        let rnid = node_fact_id(facts, path, rnode)?;
        if let Some(val_node) = child_node_by_role(facts, path, &rnid, "value")? {
            let ev = eval_role_expr(facts, path, val_node, user_prefix, 0)?;
            return Ok(pred_eval_to_outcome(ev, form));
        }
    }
    Ok(GuardOutcome::UnreadPredicate(form))
}

fn pred_eval_to_outcome(ev: PredEval, form: &'static str) -> GuardOutcome {
    match ev {
        PredEval::RoleCheck => GuardOutcome::Holds(form),
        PredEval::LiteralTrue | PredEval::AdmitsAny | PredEval::Inverted => GuardOutcome::DisprovenVacuous(form),
        PredEval::EmptyPerm => GuardOutcome::DisprovenEmptyPerm(form),
        PredEval::LiteralFalse | PredEval::Unread => GuardOutcome::UnreadPredicate(form),
    }
}

/// Evaluate a boolean/role expression rooted at `(path, node)` against `user_prefix` (e.g. `"u"`, `"request.user"`, or
/// `"self.request.user"`).
fn eval_role_expr(facts: &Facts, path: &str, node: i64, user_prefix: &str, depth: usize) -> Result<PredEval, Stop> {
    if depth > 8 {
        return Ok(PredEval::Unread);
    }

    // 1. Boolean literal
    if let Some(lit) = facts.one_at("syn.literal", path, node)? {
        if facts.s(lit, "literal_type")? == Some("bool") {
            return Ok(match facts.b(lit, "value_bool")? {
                Some(true) => PredEval::LiteralTrue,
                Some(false) => PredEval::LiteralFalse,
                None => PredEval::Unread,
            });
        }
    }

    // 2. Comparison / BoolOp / UnaryOp(Not)
    if let Some(cmp) = facts.one_at("pysyn.comparison", path, node)? {
        match facts.s(cmp, "test_form")? {
            Some("bool_or") => {
                let ops = bool_operands(facts, path, node)?;
                if ops.is_empty() {
                    return Ok(PredEval::Unread);
                }
                let mut has_role = false;
                for op_node in ops {
                    let ev = eval_role_expr(facts, path, op_node, user_prefix, depth + 1)?;
                    match ev {
                        PredEval::LiteralTrue | PredEval::AdmitsAny => return Ok(PredEval::LiteralTrue),
                        PredEval::RoleCheck => has_role = true,
                        PredEval::LiteralFalse => {}
                        _ => return Ok(PredEval::Unread),
                    }
                }
                return Ok(if has_role { PredEval::RoleCheck } else { PredEval::LiteralFalse });
            }
            Some("bool_and") => {
                let ops = bool_operands(facts, path, node)?;
                if ops.is_empty() {
                    return Ok(PredEval::Unread);
                }
                let mut has_role = false;
                let mut all_benign_or_role = true;
                for op_node in ops {
                    let ev = eval_role_expr(facts, path, op_node, user_prefix, depth + 1)?;
                    match ev {
                        PredEval::RoleCheck => has_role = true,
                        PredEval::EmptyPerm | PredEval::Inverted => all_benign_or_role = false,
                        PredEval::AdmitsAny | PredEval::LiteralTrue => {}
                        _ => all_benign_or_role = false,
                    }
                }
                if has_role && all_benign_or_role {
                    return Ok(PredEval::RoleCheck);
                }
                if all_benign_or_role {
                    return Ok(PredEval::AdmitsAny);
                }
                return Ok(PredEval::Unread);
            }
            Some("not") => {
                if let Some(left_id) = facts.s(cmp, "left")? {
                    if let Some((_, lnode)) = resolve_node_id(facts, left_id)? {
                        let inner = eval_role_expr(facts, path, lnode, user_prefix, depth + 1)?;
                        return Ok(match inner {
                            PredEval::RoleCheck => PredEval::Inverted,
                            PredEval::AdmitsAny => PredEval::Unread,
                            PredEval::LiteralFalse => PredEval::LiteralTrue,
                            PredEval::LiteralTrue => PredEval::LiteralFalse,
                            _ => PredEval::Unread,
                        });
                    }
                }
                return Ok(PredEval::Unread);
            }
            Some("compare") => {
                if facts.i(cmp, "operators")? != Some(1) {
                    return Ok(PredEval::Unread);
                }
                let op = facts.s(cmp, "first_operator")?.unwrap_or("");
                if let (Some(lid), Some(rid)) = (facts.s(cmp, "left")?, facts.s(cmp, "right")?) {
                    if let (Some((_, lnode)), Some((_, rnode))) =
                        (resolve_node_id(facts, lid)?, resolve_node_id(facts, rid)?)
                    {
                        let lev = eval_role_expr(facts, path, lnode, user_prefix, depth + 1)?;
                        let rev = eval_role_expr(facts, path, rnode, user_prefix, depth + 1)?;
                        if lev == PredEval::RoleCheck && matches!(op, "Eq" | "Is") && rev == PredEval::LiteralTrue {
                            return Ok(PredEval::RoleCheck);
                        }
                        if lev == PredEval::RoleCheck && matches!(op, "Eq" | "Is") && rev == PredEval::LiteralFalse {
                            return Ok(PredEval::Inverted);
                        }
                        let selected = |n| -> Result<bool, Stop> {
                            let Some(lit) = facts.one_at("syn.literal", path, n)? else { return Ok(false) };
                            Ok(lit.status == Status::Known
                                && facts.s(lit, "literal_type")? == Some("str")
                                && facts.s(lit, "value_str")?.is_some_and(|v| !v.trim().is_empty()))
                        };
                        let attr = |n, attr: &str| -> Result<bool, Stop> {
                            let Some(r) = facts.one_at("syn.reference", path, n)? else { return Ok(false) };
                            Ok(facts.s(r, "dotted")? == Some(&*format!("{user_prefix}.{attr}")))
                        };
                        if op == "Eq"
                            && ((attr(lnode, "role")? && selected(rnode)?)
                                || (attr(rnode, "role")? && selected(lnode)?))
                        {
                            return Ok(PredEval::RoleCheck);
                        }
                        if op == "In"
                            && attr(lnode, "role")?
                            && let Some(lit) = facts.one_at("syn.literal", path, rnode)?
                            && matches!(facts.s(lit, "literal_type")?, Some("tuple" | "list"))
                            && matches!(check_nonempty_perm_literal(facts, path, rnode)?, PermLit::NonEmpty)
                        {
                            return Ok(PredEval::RoleCheck);
                        }
                    }
                }
                return Ok(PredEval::Unread);
            }
            _ => {}
        }
    }

    // 3. Call expression: `u.has_perm(...)`, `u.has_perms(...)`, `u.groups.filter(...).exists()`
    if let Some(call) = facts.one_at("syn.call", path, node)? {
        if let Some(dotted) = facts.s(call, "dotted")? {
            if dotted == format!("{user_prefix}.has_perm") || dotted == format!("{user_prefix}.has_perms") {
                let args = call_args(facts, call)?;
                if args.len() != 1
                    || facts.b(call, "has_star")? != Some(false)
                    || facts.b(call, "has_double_star")? != Some(false)
                {
                    return Ok(PredEval::Unread);
                }
                if let Some(a0) = positional_arg(facts, &args, 0)? {
                    let anode = facts.i(a0, "node")?.ok_or(Stop)?;
                    let Some(lit) = facts.one_at("syn.literal", path, anode)? else { return Ok(PredEval::Unread) };
                    let kind = facts.s(lit, "literal_type")?;
                    if (dotted.ends_with(".has_perm") && kind != Some("str"))
                        || (dotted.ends_with(".has_perms") && !matches!(kind, Some("tuple" | "list")))
                    {
                        return Ok(PredEval::Unread);
                    }
                    return Ok(match check_nonempty_perm_literal(facts, path, anode)? {
                        PermLit::NonEmpty => PredEval::RoleCheck,
                        PermLit::EmptySequence => PredEval::EmptyPerm,
                        PermLit::Unread => PredEval::Unread,
                    });
                }
                return Ok(PredEval::Unread);
            }
        }
        // `u.groups.filter(...).exists()` — `filter(...)` is enclosed under the outer `.exists()` call's `func` role
        // (at distance 2 through the intermediate `.exists` Attribute node).
        if facts.s(call, "last")? == Some("exists") || facts.s(call, "attr")? == Some("exists") {
            if !call_args(facts, call)?.is_empty() {
                return Ok(PredEval::Unread);
            }
            let cnid = node_fact_id(facts, path, node)?;
            for e in facts.of("syn.enclosure") {
                if facts.s(e, "path")? == Some(path)
                    && facts.s(e, "ancestor")? == Some(&cnid[..])
                    && facts.s(e, "role")? == Some("func")
                    && matches!(facts.i(e, "distance")?, Some(1 | 2))
                {
                    if let Some(inner_id) = facts.s(e, "inner")? {
                        if let Some((_, recv_node)) = resolve_node_id(facts, inner_id)? {
                            if let Some(filter_call) = facts.one_at("syn.call", path, recv_node)? {
                                if facts.s(filter_call, "dotted")?
                                    == Some(&*format!("{user_prefix}.groups.filter"))
                                {
                                    let args = call_args(facts, filter_call)?;
                                    if let [arg] = args.as_slice()
                                        && facts.s(arg, "keyword")? == Some("name")
                                        && facts.b(arg, "is_star")? == Some(false)
                                        && facts.b(arg, "is_double_star")? == Some(false)
                                        && let Some(lit) =
                                            facts.one_at("syn.literal", path, facts.i(arg, "node")?.ok_or(Stop)?)?
                                        && facts.s(lit, "literal_type")? == Some("str")
                                        && facts.s(lit, "value_str")?.is_some_and(|s| !s.trim().is_empty())
                                    {
                                        return Ok(PredEval::RoleCheck);
                                    }
                                    return Ok(PredEval::Unread);
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    // 4. Attribute chain: `u.is_superuser`, `u.is_staff`, `u.is_authenticated`, `u.is_anonymous`, `u.is_active`
    if let Some(r) = facts.one_at("syn.reference", path, node)? {
        if let Some(dotted) = facts.s(r, "dotted")? {
            if dotted == format!("{user_prefix}.is_superuser") || dotted == format!("{user_prefix}.is_staff") {
                return Ok(PredEval::RoleCheck);
            }
            if dotted == format!("{user_prefix}.is_authenticated") || dotted == format!("{user_prefix}.is_active") {
                return Ok(PredEval::AdmitsAny);
            }
        }
    }

    Ok(PredEval::Unread)
}

/// Follow the mismatch branch and its continuation in source order. A final
/// return only decides a path after each preceding action has been classified.
fn analyze_inbody_role_guard(
    facts: &Facts,
    p: &PyInput,
    path: &str,
    def: &Made,
    steps: &mut Vec<GuardOutcome>,
) -> Result<Outcome, Stop> {
    let id = facts.id(def)?;
    let Some(req) = first_param_name(facts, &id)? else { return Ok(Outcome::Unread) };
    let stmts = def_body_statements(facts, &id)?;
    let mut tail = stmts.as_slice();
    if let Some(first) = tail.first()
        && is_docstring_stmt(facts, path, first)?
    {
        tail = &tail[1..];
    }
    let Some((first, rest)) = tail.split_first() else { return Ok(Outcome::Unread) };
    if facts.s(first, "statement_class")? != Some("If") {
        return branch_outcome(facts, p, path, def, tail);
    }
    let node = node_fact_id(facts, path, facts.i(first, "node")?.ok_or(Stop)?)?;
    let Some(test) = child_node_by_role(facts, path, &node, "test")? else { return Ok(Outcome::Unread) };
    let prefix = format!("{req}.user");
    let ev = eval_role_expr(facts, path, test, &prefix, 0)?;
    let field = match ev {
        PredEval::Inverted => "body",
        PredEval::RoleCheck => "orelse",
        _ => {
            steps.push(GuardOutcome::UnreadPredicate("inbody_role"));
            return Ok(Outcome::Unread);
        }
    };
    let mut path_stmts = stmt_children(facts, &facts.id(first)?, field)?;
    path_stmts.extend_from_slice(rest);
    let outcome = branch_outcome(facts, p, path, def, &path_stmts)?;
    steps.push(match outcome {
        Outcome::Denied => GuardOutcome::Holds("inbody_role"),
        Outcome::Reaches => GuardOutcome::DisprovenFallthrough("inbody_role"),
        Outcome::Unread => GuardOutcome::UnreadPredicate("inbody_role"),
    });
    Ok(outcome)
}

fn branch_outcome(facts: &Facts, p: &PyInput, path: &str, def: &Made, stmts: &[&Made]) -> Result<Outcome, Stop> {
    super::inbody::role_path_end(facts, p, path, def, stmts)
}

// ---------- Low-level `syn.*` / `pysyn.*` query helpers ----------

fn bound_once<'a>(facts: &Facts<'a>, path: &str, scope: &str, name: &str) -> Result<Option<&'a Made>, Stop> {
    let mut found = None;
    for b in facts.of("syn.binding") {
        if facts.s(b, "path")? == Some(path) && facts.s(b, "scope")? == Some(scope) && facts.s(b, "name")? == Some(name) {
            if found.is_some() {
                return Ok(None);
            }
            found = Some(*b);
        }
    }
    Ok(found)
}

fn node_fact_id(facts: &Facts, path: &str, node: i64) -> Result<String, Stop> {
    if let Some(n) = facts.one_at("syn.node", path, node)? {
        return facts.id(n);
    }
    Ok(String::new())
}

fn resolve_node_id<'a>(facts: &Facts<'a>, nid: &str) -> Result<Option<(&'a str, i64)>, Stop> {
    if let Some(n) = facts.by_id("syn.node", nid)? {
        if let (Some(p), Some(i)) = (facts.s(n, "path")?, facts.i(n, "node")?) {
            return Ok(Some((p, i)));
        }
    }
    Ok(None)
}

fn child_node_by_role(facts: &Facts, path: &str, ancestor_nid: &str, role: &str) -> Result<Option<i64>, Stop> {
    if ancestor_nid.is_empty() {
        return Ok(None);
    }
    for e in facts.of("syn.enclosure") {
        if facts.s(e, "path")? == Some(path)
            && facts.s(e, "ancestor")? == Some(ancestor_nid)
            && facts.s(e, "role")? == Some(role)
            && facts.i(e, "distance")? == Some(1)
        {
            if let Some(inner_id) = facts.s(e, "inner")? {
                if let Some((_, inode)) = resolve_node_id(facts, inner_id)? {
                    return Ok(Some(inode));
                }
            }
        }
    }
    Ok(None)
}

fn bool_operands(facts: &Facts, path: &str, op_node: i64) -> Result<Vec<i64>, Stop> {
    let mut items: Vec<(i64, i64)> = Vec::new();
    for bo in facts.of("pysyn.boolean_operand") {
        if facts.s(bo, "path")? == Some(path) && facts.i(bo, "operation")? == Some(op_node) {
            let idx = facts.i(bo, "index")?.unwrap_or(0);
            if let Some(oid) = facts.s(bo, "operand")? {
                if let Some((_, onode)) = resolve_node_id(facts, oid)? {
                    items.push((idx, onode));
                }
            }
        }
    }
    items.sort_by_key(|(i, _)| *i);
    Ok(items.into_iter().map(|(_, n)| n).collect())
}

fn call_args<'a>(facts: &Facts<'a>, call: &Made) -> Result<Vec<&'a Made>, Stop> {
    let cid = facts.id(call)?;
    let mut out = Vec::new();
    for a in facts.of("syn.call_argument") {
        if facts.s(a, "call")? == Some(&cid[..]) {
            out.push(*a);
        }
    }
    Ok(out)
}

fn positional_arg<'a>(facts: &Facts<'a>, args: &[&'a Made], pos: i64) -> Result<Option<&'a Made>, Stop> {
    for a in args {
        if facts.s(a, "keyword")?.is_none() && facts.i(a, "position")? == Some(pos) {
            return Ok(Some(*a));
        }
    }
    Ok(None)
}

fn keyword_arg<'a>(facts: &Facts<'a>, args: &[&'a Made], kw: &str) -> Result<Option<&'a Made>, Stop> {
    for a in args {
        if facts.s(a, "keyword")? == Some(kw) {
            return Ok(Some(*a));
        }
    }
    Ok(None)
}

/// The stock decorator passes one positional user, its bound mixin one self,
/// and a literal uncaptured URL one request. Bind that value and require every other non-variadic
/// parameter to be optional before interpreting the predicate's body.
pub(super) fn single_receiver<'a>(facts: &Facts<'a>, def: &'a Made) -> Result<Option<&'a str>, Stop> {
    if def.status != Status::Known {
        return Ok(None);
    }
    let id = facts.id(def)?;
    let mut receiver = None;
    let mut indices = std::collections::BTreeSet::new();
    for p in facts.of("syn.parameter") {
        if facts.s(p, "definition")? != Some(&id[..]) {
            continue;
        }
        if facts.b(p, "has_default")? == Some(true) && facts.s(p, "default_form")? != Some("literal") {
            return Ok(None);
        }
        let Some(index) = facts.i(p, "index")? else { return Ok(None) };
        if p.status != Status::Known || !indices.insert(index) {
            return Ok(None);
        }
        match facts.s(p, "parameter_kind")? {
            Some("positional_only" | "positional_or_keyword") if index == 0 => receiver = facts.s(p, "name")?,
            Some("positional_only" | "positional_or_keyword" | "keyword_only")
                if facts.b(p, "has_default")? == Some(true) => {}
            Some("var_positional" | "var_keyword") => {}
            _ => return Ok(None),
        }
    }
    if !indices.iter().copied().eq(0..indices.len() as i64) {
        return Ok(None);
    }
    Ok(receiver)
}

fn first_param_name(facts: &Facts, def_id: &str) -> Result<Option<String>, Stop> {
    let mut ps: Vec<(i64, String)> = Vec::new();
    for p in facts.of("syn.parameter") {
        if facts.s(p, "definition")? == Some(def_id) {
            if let (Some(i), Some(n)) = (facts.i(p, "index")?, facts.s(p, "name")?) {
                ps.push((i, n.to_string()));
            }
        }
    }
    ps.sort_by_key(|(i, _)| *i);
    Ok(ps.into_iter().next().map(|(_, n)| n))
}

fn def_body_statements<'a>(facts: &Facts<'a>, def_id: &str) -> Result<Vec<&'a Made>, Stop> {
    let mut out: Vec<(i64, &'a Made)> = Vec::new();
    for s in facts.of("syn.statement") {
        if facts.s(s, "owner_definition")? == Some(def_id)
            && matches!(facts.v(s, "owner_statement")?, Value::Null)
            && facts.s(s, "body_field")? == Some("body")
        {
            out.push((facts.i(s, "index")?.unwrap_or(0), *s));
        }
    }
    out.sort_by_key(|(i, _)| *i);
    Ok(out.into_iter().map(|(_, s)| s).collect())
}

fn stmt_children<'a>(facts: &Facts<'a>, sid: &str, field: &str) -> Result<Vec<&'a Made>, Stop> {
    let mut out: Vec<(i64, &'a Made)> = Vec::new();
    for s in facts.of("syn.statement") {
        if facts.s(s, "owner_statement")? == Some(sid) && facts.s(s, "body_field")? == Some(field) {
            out.push((facts.i(s, "index")?.unwrap_or(0), *s));
        }
    }
    out.sort_by_key(|(i, _)| *i);
    Ok(out.into_iter().map(|(_, s)| s).collect())
}

fn is_docstring_stmt(facts: &Facts, path: &str, st: &Made) -> Result<bool, Stop> {
    if facts.s(st, "statement_class")? != Some("Expr") {
        return Ok(false);
    }
    let snode = facts.i(st, "node")?.ok_or(Stop)?;
    let snid = node_fact_id(facts, path, snode)?;
    if let Some(vn) = child_node_by_role(facts, path, &snid, "value")? {
        if let Some(lit) = facts.one_at("syn.literal", path, vn)? {
            return Ok(facts.s(lit, "literal_type")? == Some("str"));
        }
    }
    Ok(false)
}

fn module_name_of_path<'a>(facts: &Facts<'a>, path: &str) -> Result<Option<&'a str>, Stop> {
    for m in facts.of("pysyn.module_name") {
        if facts.s(m, "path")? == Some(path) {
            return facts.s(m, "module");
        }
    }
    Ok(None)
}

#[cfg(test)]
mod dominance_cases {
    use super::*;

    #[test]
    fn ordered_role_chain() {
        let good = GuardOutcome::Holds("permission_required");
        let permissive = GuardOutcome::DisprovenVacuous("user_passes_test");
        let opaque = GuardOutcome::UnreadDecorator("unknown");
        assert_eq!(conclude(vec![permissive.clone(), good.clone()], Outcome::Reaches), good);
        assert_eq!(conclude(vec![permissive.clone()], Outcome::Reaches), permissive);
        assert_eq!(conclude(vec![opaque.clone(), good.clone()], Outcome::Reaches), opaque);
        assert_eq!(conclude(vec![good.clone(), opaque], Outcome::Reaches), good);
        assert!(matches!(conclude(vec![permissive], Outcome::Denied), GuardOutcome::UnreadPredicate(_)));
    }
}
