//! Principal reads on the Django routes already listed by the reader. Keep the observed
//! absence path and the stopping gap separate so the requirement rule can sort them.

use std::collections::{BTreeMap, BTreeSet};

use super::{Draft, Facts, derived_read, finish, int, str_v, urls_read};
use crate::json::Value;
use crate::trunk::step::{self, Handed, Made, Returned, Status, Stop};

const KIND: &str = "django.principal_read";
const SITE_KIND: &str = "django.principal_read_site";
const ASSUMPTION_KIND: &str = "django.principal_read_assumption";
const ASSUMPTION_SHAPE: &str = "external principal machinery";
const LOGIN_REQUIRED: &str = "django.contrib.auth.decorators.login_required";
const LOGIN_NOT_REQUIRED: &str = "django.contrib.auth.decorators.login_not_required";
const LOGIN_MIDDLEWARE: &str = "django.contrib.auth.middleware.LoginRequiredMiddleware";

#[derive(Clone, Copy)]
struct Place<'a> {
    path: &'a str,
    line: i64,
    col: i64,
}

#[derive(Clone, Copy)]
struct Site<'a> {
    place: Option<Place<'a>>,
    route: Option<&'a str>,
    view: Option<&'a str>,
}

#[derive(Default)]
struct Observation<'a> {
    read: Option<Place<'a>>,
    uncovered: Option<Place<'a>>,
    gap: Option<(&'static str, Option<Place<'a>>)>,
    exit_unread: Option<Place<'a>>,
    absent_action: bool,
    absent_action_unread: Option<Place<'a>>,
    sites: BTreeMap<(&'a str, i64, i64), ReadState>,
}

#[derive(Clone, Copy, PartialEq, Eq, PartialOrd, Ord)]
enum ReadState {
    Safe,
    Unread,
    Unguarded,
}

impl<'a> Observation<'a> {
    fn gap(&mut self, reason: &'static str, place: Option<Place<'a>>) {
        self.gap.get_or_insert((reason, place));
    }

    fn read(&mut self, place: Place<'a>, flow: &Flow<'a>) {
        if !flow.live() {
            return;
        }
        if let Some((reason, change)) = flow.invalidation {
            self.gap(reason, Some(change));
        }
        self.read.get_or_insert(place);
        let state = if flow.definite && (flow.absent || flow.prior_action) {
            self.uncovered.get_or_insert(place);
            ReadState::Unguarded
        } else if flow.absent && !flow.definite {
            ReadState::Unread
        } else {
            ReadState::Safe
        };
        let key = (place.path, place.line, place.col);
        self.sites
            .entry(key)
            .and_modify(|old| *old = (*old).max(state))
            .or_insert(state);
    }
}

#[derive(Clone, Copy, PartialEq, Eq)]
enum Role {
    Request,
    Principal,
}

#[derive(Clone)]
struct Flow<'a> {
    aliases: BTreeMap<&'a str, Role>,
    captures: BTreeMap<&'a str, Place<'a>>,
    absent: bool,
    present: bool,
    definite: bool,
    tested_absence: bool,
    prior_action: bool,
    action_unread: Option<Place<'a>>,
    invalidation: Option<(&'static str, Place<'a>)>,
}

impl<'a> Flow<'a> {
    fn classify(&self, dotted: &str) -> Option<(Role, &'static str)> {
        let (root, rest) = dotted.split_once('.').unwrap_or((dotted, ""));
        match self.aliases.get(root)? {
            Role::Request if rest.is_empty() => Some((Role::Request, "")),
            Role::Request if rest == "user" => Some((Role::Principal, "")),
            Role::Request if rest.starts_with("user.") => Some((Role::Principal, member(&rest[5..]))),
            Role::Principal if rest.is_empty() => Some((Role::Principal, "")),
            Role::Principal => Some((Role::Principal, member(rest))),
            _ => None,
        }
    }

    fn branch(&mut self, present: bool) {
        if present {
            self.absent = false;
        } else {
            self.present = false;
            self.tested_absence = true;
        }
    }

    fn live(&self) -> bool {
        self.absent || self.present
    }

    fn unread_path(&mut self, change: (&'static str, Place<'a>)) {
        self.invalidation.get_or_insert(change);
        self.definite = false;
    }

    fn forget_principal(&mut self, change: (&'static str, Place<'a>)) {
        self.unread_path(change);
        self.absent = true;
        self.present = true;
        self.tested_absence = false;
    }
}

fn member(name: &str) -> &'static str {
    match name {
        "is_authenticated" => "is_authenticated",
        "is_anonymous" => "is_anonymous",
        _ => "other",
    }
}

type Point = (i64, i64);

fn start(f: &Facts, item: &Made) -> Result<Point, Stop> {
    Ok((f.i(item, "line")?.unwrap_or(0), f.i(item, "col")?.unwrap_or(0)))
}

fn end(f: &Facts, item: &Made) -> Result<Point, Stop> {
    Ok((f.i(item, "end_line")?.unwrap_or(0), f.i(item, "end_col")?.unwrap_or(0)))
}

#[derive(Clone, Copy, PartialEq, Eq)]
enum Guard {
    Required,
    Open,
    Unread,
}

fn guard(f: &Facts, view: &Made, id: &str, omitted: Option<&Made>) -> Result<(Guard, bool), Stop> {
    let mut entry = None;
    for &row in f.of("django.entry_guard") {
        if f.s(row, "entry")? == Some(id) {
            entry = Some(row);
            break;
        }
    }
    let Some(entry) = entry else {
        return Ok((Guard::Unread, false));
    };
    if entry.status != Status::Known || f.s(entry, "decorators_read")? != Some("complete") {
        return Ok((Guard::Unread, false));
    }
    // The integrated entry maker may have conditioned middleware, backends
    // or a decorator. Only the independently matched outer decorator can be
    // discharged by this reader's own route-specific wrapper assumption.
    let anchor = f.id(entry)?;
    for kind in [super::ASSUMED_SHAPE_KIND, super::ASSUMPTION_KIND] {
        for &shape in f.of(kind) {
            if f.s(shape, "on")? != Some(anchor.as_str()) {
                continue;
            }
            let Some(wrapper) = omitted else { return Ok((Guard::Unread, false)) };
            if f.s(shape, "shape")? != Some(super::SHAPE_DECORATOR_FORM)
                || f.s(shape, "path")? != f.s(wrapper, "path")?
                || f.i(shape, "line")? != f.i(wrapper, "line")?
            {
                return Ok((Guard::Unread, false));
            }
        }
    }
    let mut needs_login = false;
    let mut exemption = false;
    let mut credited = 0;
    let mut stock_methods = 0;
    let mut middleware = false;
    let mut middleware_position = None;
    let mut authentication_position = None;
    let mut session_position = None;
    let module = f.s(view, "module")?;
    let index = f.i(view, "index")?;
    for &component in f.of("django.path_component") {
        if omitted.is_some_and(|item| std::ptr::eq(item, component)) {
            continue;
        }
        if f.s(component, "module")? != module || f.i(component, "index")? != index {
            continue;
        }
        let qualified = f.s(component, "qualified")?;
        let library = f.s(component, "origin")? == Some("library");
        match f.s(component, "layer")? {
            Some("decorator") if library => match qualified {
                Some(LOGIN_REQUIRED) if f.s(component, "site_args")? != Some("other") => {
                    credited += 1;
                    needs_login = true;
                }
                Some("django.contrib.auth.decorators.permission_required")
                    if f.s(entry, "s_backends_form")? == Some("default")
                        && requires_permission(f, view, component)? =>
                {
                    credited += 1;
                    needs_login = true;
                }
                Some("django.contrib.auth.decorators.user_passes_test")
                    if tests_authentication(f, view, component)? =>
                {
                    credited += 1;
                    needs_login = true;
                }
                Some("django.contrib.admin.views.decorators.staff_member_required")
                    if f.s(component, "site_args")? != Some("other") =>
                {
                    credited += 1;
                    needs_login = true;
                }
                Some(LOGIN_NOT_REQUIRED) if f.s(component, "site_args")? == Some("bare") => {
                    credited += 1;
                    exemption = true;
                }
                _ => {
                    if qualified.is_some_and(|q| q.starts_with("django.views.decorators.http.")) {
                        stock_methods += 1;
                    }
                }
            },
            Some("middleware")
                if library && qualified == Some("django.contrib.sessions.middleware.SessionMiddleware") =>
            {
                session_position = f.i(component, "position")?;
            }
            Some("middleware") if library && qualified == Some(LOGIN_MIDDLEWARE) => {
                middleware = true;
                middleware_position = f.i(component, "position")?;
            }
            Some("middleware")
                if library && qualified == Some("django.contrib.auth.middleware.AuthenticationMiddleware") =>
            {
                authentication_position = f.i(component, "position")?;
            }
            _ => {}
        }
    }
    if f.i(entry, "decorators")?
        != Some(credited + stock_methods.min(f.i(entry, "method_decorators")?.unwrap_or(0)) + i64::from(omitted.is_some()))
    {
        return Ok((Guard::Unread, false));
    }
    let stock_principal = f.s(entry, "mw_read")? == Some("complete")
        && f.s(entry, "s_session_engine_form")? == Some("default")
        && f.s(entry, "s_backends_form")? == Some("default")
        && matches!((session_position, authentication_position), (Some(s), Some(a)) if s < a);
    if (needs_login || (middleware && !exemption)) && !stock_principal {
        return Ok((Guard::Unread, false));
    }
    let middleware_guard = match f.s(entry, "mw_read")? {
        Some("unbound") => Guard::Open,
        Some("complete") if f.i(entry, "mw_listed")? == Some(0) => Guard::Open,
        Some("complete") if f.i(entry, "mw_not_stock")? == Some(i64::from(middleware)) => {
            if middleware && !exemption {
                let ordered = matches!((authentication_position, middleware_position), (Some(a), Some(m)) if a < m);
                if ordered && release_has_login_middleware(f)? {
                    Guard::Required
                } else {
                    Guard::Unread
                }
            } else {
                Guard::Open
            }
        }
        _ => Guard::Unread,
    };
    let route_guard = match middleware_guard {
        Guard::Open if needs_login => Guard::Required,
        other => other,
    };
    Ok((route_guard, stock_principal))
}

/// One unread outer decorator can be a named condition only over a known, bare
/// stock guard. A local wrapper, a factory call or a second unknown stays unread.
fn external_decorator<'a>(f: &Facts<'a>, view: &'a Made) -> Result<Option<(&'a Made, Place<'a>)>, Stop> {
    let (Some(path), Some(definition), Some(module), Some(index)) = (
        f.s(view, "def_path")?,
        f.s(view, "definition")?,
        f.s(view, "module")?,
        f.i(view, "index")?,
    ) else {
        return Ok(None);
    };
    let mut decorators = [None; 2];
    for &item in f.of("django.path_component") {
        if f.s(item, "module")? != Some(module)
            || f.i(item, "index")? != Some(index)
            || f.s(item, "layer")? != Some("decorator")
        {
            continue;
        }
        let Some(position @ (0 | 1)) = f.i(item, "position")? else {
            return Ok(None);
        };
        if item.status != Status::Known
            || f.s(item, "origin")? != Some("library")
            || f.s(item, "site_args")? != Some("bare")
            || decorators[position as usize].replace(item).is_some()
        {
            return Ok(None);
        }
    }
    let [Some(outer), Some(inner)] = decorators else {
        return Ok(None);
    };
    if f.s(inner, "qualified")? != Some(LOGIN_REQUIRED) {
        return Ok(None);
    }
    let (Some(qualified), Some(line), Some(col)) =
        (f.s(outer, "qualified")?, f.i(outer, "line")?, f.i(outer, "col")?)
    else {
        return Ok(None);
    };
    let Some((source, imported)) = qualified.rsplit_once('.') else {
        return Ok(None);
    };
    let Some(top) = source.split('.').next() else {
        return Ok(None);
    };
    // Only compare import roots whose spelling has a direct package-index form.
    if !top.as_bytes().first().is_some_and(u8::is_ascii_lowercase)
        || !top.bytes().all(|b| b.is_ascii_lowercase() || b.is_ascii_digit() || b == b'_')
        || top.ends_with('_')
        || top.contains("__")
    {
        return Ok(None);
    }
    let package = top.replace('_', "-");
    if package == "django" || line < 1 || f.s(outer, "path")? != Some(path) {
        return Ok(None);
    }
    let mut pinned = false;
    for &pin in f.of("pysyn.pinned_package") {
        if pin.status == Status::Known && f.s(pin, "package")? == Some(package.as_str()) {
            pinned = true;
            break;
        }
    }
    if !pinned {
        return Ok(None);
    }
    let mut alias = None;
    let mut stock = None;
    for &written in f.of("syn.decorator") {
        if f.s(written, "path")? != Some(path) || f.s(written, "definition")? != Some(definition) {
            continue;
        }
        if written.status != Status::Known || f.b(written, "is_call")? != Some(false) {
            return Ok(None);
        }
        match f.i(written, "index")? {
            Some(0) if f.s(written, "form")? == Some("name") && f.i(written, "line")? == Some(line) => {
                alias = f.s(written, "root")?;
            }
            Some(1) if f.s(written, "form")? == Some("name") => {
                stock = f.s(written, "root")?.zip(f.i(written, "line")?);
            }
            _ => return Ok(None),
        }
    }
    let (Some(alias), Some((stock_alias, stock_line)), Some(scope)) = (alias, stock, super::module_scope(f, path)?) else {
        return Ok(None);
    };
    if !external_import(f, path, &scope, alias, source, imported, line)?
        || !external_import(
            f,
            path,
            &scope,
            stock_alias,
            "django.contrib.auth.decorators",
            "login_required",
            stock_line,
        )?
    {
        return Ok(None);
    }
    Ok(Some((outer, Place { path, line, col })))
}

fn external_import(
    f: &Facts,
    path: &str,
    scope: &str,
    alias: &str,
    source: &str,
    imported: &str,
    before: i64,
) -> Result<bool, Stop> {
    for &binding in f.of("syn.binding") {
        if f.s(binding, "path")? != Some(path)
            || f.s(binding, "scope")? != Some(scope)
            || f.s(binding, "name")? != Some(alias)
        {
            continue;
        }
        let Some(import) = urls_read::from_import_at(f, path, binding, alias)? else {
            return Ok(false);
        };
        if binding.status != Status::Known
            || f.s(binding, "construct")? != Some("import_from")
            || f.s(binding, "written_in")? != Some(scope)
            || f.i(import, "level")? != Some(0)
            || f.i(import, "line")?.is_none_or(|line| line >= before)
            || f.s(import, "module")? != Some(source)
            || f.s(import, "imported")? != Some(imported)
        {
            return Ok(false);
        }
        let node = f.i(import, "node")?;
        for &target in f.of("syn.import_target") {
            if node.is_some() && f.s(target, "site_path")? == Some(path) && f.i(target, "node")? == node {
                return Ok(target.status == Status::Known
                    && f.b(target, "outside_input")? == Some(true)
                    && f.s(target, "module")? == Some(source));
            }
        }
    }
    Ok(false)
}

fn raw_gaps_absent(f: &Facts) -> Result<bool, Stop> {
    for &gap in f.of(super::gap_kind(f.kinds)?) {
        if f.s(gap, "withholds_kind")?.is_none_or(|k| k.starts_with("syn.") || k.starts_with("pysyn.")) {
            return Ok(false);
        }
    }
    Ok(true)
}

/// Look up the first argument of the original decorator factory by view and position.
fn decorator_argument<'a>(
    f: &Facts<'a>,
    view: &'a Made,
    component: &'a Made,
    keyword: &str,
) -> Result<Option<&'a Made>, Stop> {
    let Some(path) = f.s(view, "def_path")? else {
        return Ok(None);
    };
    let definition = f.s(view, "definition")?;
    let position = f.i(component, "position")?;
    for &decorator in f.of("syn.decorator") {
        if f.s(decorator, "path")? != Some(path)
            || f.s(decorator, "definition")? != definition
            || f.i(decorator, "index")? != position
            || f.b(decorator, "is_call")? != Some(true)
        {
            continue;
        }
        let Some(n) = f.i(decorator, "node")? else {
            return Ok(None);
        };
        let Some(call) = f.one_at("syn.call", path, n)? else {
            return Ok(None);
        };
        if call.status != Status::Known
            || f.b(call, "has_star")? != Some(false)
            || f.b(call, "has_double_star")? != Some(false)
        {
            return Ok(None);
        }
        let call_id = f.id(call)?;
        let mut first = None;
        let mut positional = 0;
        let mut keywords = BTreeSet::new();
        for &argument in f.of("syn.call_argument") {
            if f.s(argument, "path")? != Some(path) || f.s(argument, "call")? != Some(call_id.as_str()) {
                continue;
            }
            if argument.status != Status::Known
                || f.b(argument, "is_star")? != Some(false)
                || f.b(argument, "is_double_star")? != Some(false)
            {
                return Ok(None);
            }
            let name = f.s(argument, "keyword")?;
            if name.is_none() {
                positional += 1;
                if f.i(argument, "position")? != Some(0) {
                    return Ok(None);
                }
            } else if !keywords.insert(name) {
                return Ok(None);
            }
            match name {
                None => {
                    if first.replace(argument).is_some() { return Ok(None); }
                }
                Some(key) if key == keyword => {
                    if first.replace(argument).is_some() { return Ok(None); }
                }
                Some("raise_exception") if keyword == "perm" => {
                    let value = f.s(argument, "literal")?.map(|id| f.by_id("syn.literal", id)).transpose()?.flatten();
                    if value.map(|v| f.b(v, "value_bool")).transpose()?.flatten().is_none() {
                        return Ok(None);
                    }
                }
                _ => return Ok(None),
            }
        }
        if f.i(call, "positional")? == Some(positional) && f.i(call, "keywords")? == Some(keywords.len() as i64) {
            return Ok(first);
        }
    }
    Ok(None)
}

pub(super) fn requires_permission(f: &Facts, view: &Made, component: &Made) -> Result<bool, Stop> {
    let Some(a) = decorator_argument(f, view, component, "perm")? else {
        return Ok(false);
    };
    let Some(id) = f.s(a, "literal")? else {
        return Ok(false);
    };
    let Some(literal) = f.by_id("syn.literal", id)? else {
        return Ok(false);
    };
    if literal.status != Status::Known {
        return Ok(false);
    }
    match f.s(literal, "literal_type")? {
        Some("str") => Ok(f.s(literal, "value_str")?.is_some_and(|p| !p.is_empty())),
        Some("list" | "tuple") => {
            let Some(items) = super::display_items(f, literal)? else {
                return Ok(false);
            };
            if items.is_empty() {
                return Ok(false);
            }
            for item in items {
                if item.status != Status::Known
                    || f.s(item, "literal_type")? != Some("str")
                    || f.s(item, "value_str")?.is_none_or(str::is_empty)
                {
                    return Ok(false);
                }
            }
            Ok(true)
        }
        _ => Ok(false),
    }
}

pub(super) fn tests_authentication(f: &Facts, view: &Made, component: &Made) -> Result<bool, Stop> {
    let Some(a) = decorator_argument(f, view, component, "test_func")? else {
        return Ok(false);
    };
    let path = f.s(a, "path")?.ok_or(Stop)?;
    let Some(value) = f.s(a, "value")? else {
        return Ok(false);
    };
    let Some(node) = f.by_id("syn.node", value)? else {
        return Ok(false);
    };
    let lambda = f.s(a, "form")? == Some("lambda");
    let definition = if lambda {
        f.one_at("syn.definition", path, f.i(node, "node")?.ok_or(Stop)?)?
    } else if let Some(name) = f.s(a, "dotted")? {
        let module = super::module_scope(f, path)?.ok_or(Stop)?;
        match symbol(f, path, &module, name)? {
            Symbol::Definition(def)
                if f.i(def, "line")?.zip(f.i(a, "line")?).is_some_and(|(def, call)| def < call)
                    && helper_uses_only_predicate_binding(f, path, a, name)? => Some(def),
            _ => None,
        }
    } else {
        None
    };
    let Some(definition) = definition else {
        return Ok(false);
    };
    if definition.status != Status::Known
        || f.i(definition, "decorators")? != Some(0)
        || f.b(definition, "is_async")? != Some(false)
        || f.b(definition, "is_generator")? != Some(false)
        || !lambda && f.i(definition, "statements")? != Some(1)
    {
        return Ok(false);
    }
    let def = f.id(definition)?;
    let Some(parameter) = super::role_guard::single_receiver(f, definition)? else {
        return Ok(false);
    };
    let wanted = format!("{parameter}.is_authenticated");
    if lambda {
        for &r in f.of("syn.reference") {
            if f.s(r, "path")? == Some(path)
                && f.s(r, "dotted")? == Some(wanted.as_str())
                && f.s(r, "form")? == Some("attribute_chain")
                && f.s(r, "context")? == Some("load")
                && edge(f, path, f.i(r, "node")?.ok_or(Stop)?, value, "body")?
            {
                return Ok(r.status == Status::Known);
            }
        }
    } else {
        for &st in f.of("syn.statement") {
            if f.s(st, "owner_definition")? != Some(def.as_str()) || f.s(st, "statement_class")? != Some("Return") {
                continue;
            }
            let Some(exit) = f.one_at("syn.exit", path, f.i(st, "node")?.ok_or(Stop)?)? else {
                return Ok(false);
            };
            if exit.status == Status::Known
                && f.s(exit, "value_form")? == Some("attribute_chain")
                && f.s(exit, "dotted")? == Some(wanted.as_str())
            {
                return Ok(true);
            }
            let statement = node_id(f, path, f.i(st, "node")?.ok_or(Stop)?)?;
            for &operand in f.of("pysyn.boolean_operand") {
                if f.s(operand, "path")? == Some(path)
                    && f.i(operand, "index")? == Some(0)
                    && f.s(operand, "operator")? == Some("and")
                    && let Some(operation) = f.i(operand, "operation")?
                    && edge(f, path, operation, &statement, "value")?
                {
                    let Some(id) = f.s(operand, "operand")? else { return Ok(false) };
                    let Some(node) = f.by_id("syn.node", id)? else { return Ok(false) };
                    let Some(r) = f.one_at("syn.reference", path, f.i(node, "node")?.ok_or(Stop)?)?
                        else { return Ok(false) };
                    return Ok(operand.status == Status::Known && r.status == Status::Known
                        && f.s(r, "context")? == Some("load")
                        && f.s(r, "dotted")? == Some(wanted.as_str()));
                }
            }
        }
    }
    Ok(false)
}

fn helper_uses_only_predicate_binding(
    f: &Facts, path: &str, argument: &Made, name: &str,
) -> Result<bool, Stop> {
    if name.contains('.') {
        return Ok(false);
    }
    let Some(id) = f.s(argument, "value")? else { return Ok(false) };
    let Some(value) = f.by_id("syn.node", id)? else { return Ok(false) };
    let node = f.i(value, "node")?;
    let mut module = None;
    for &row in f.of("pysyn.module_name") {
        if f.s(row, "path")? == Some(path) {
            if module.is_some() || row.status != Status::Known { return Ok(false); }
            module = f.s(row, "module")?;
        }
    }
    let Some(module) = module else { return Ok(false) };
    for &gap in f.of(super::gap_kind(f.kinds)?) {
        if f.s(gap, "withholds_kind")?.is_none_or(|k| k.starts_with("syn.") || k.starts_with("pysyn."))
            && !implicit_package_binding(f, gap, module)?
        {
            return Ok(false);
        }
    }
    let qualified = format!("{module}.{name}");
    for &write in f.of("pysyn.receiver_write") {
        let receiver = f.s(write, "receiver_qualified")?;
        if receiver == Some(qualified.as_str())
            || (receiver == Some(module) && f.s(write, "written_name")? == Some(name))
        { return Ok(false); }
    }
    for &reference in f.of("syn.reference") {
        if f.s(reference, "path")? == Some(path)
            && f.s(reference, "root")? == Some(name)
            && f.i(reference, "node")? != node
        {
            return Ok(false);
        }
    }
    Ok(true)
}

/// Resolving an ordinary import of the predicate's own source module can
/// report that Python binds the child on its containing package. The gap
/// names that package binding, separate from the helper's binding inside the module.
fn implicit_package_binding(f: &Facts, gap: &Made, module: &str) -> Result<bool, Stop> {
    let Some((package, child)) = module.rsplit_once('.') else { return Ok(false) };
    if f.s(gap, "construct")? != Some("pysyn.submodule_bound_from_outside")
        || f.s(gap, "withholds_kind")? != Some("syn.binding")
        || f.s(gap, "extent")? != Some("name_in_scope")
        || f.s(gap, "withholds_name")? != Some(child)
    { return Ok(false); }
    let (Some(scope), Some(path), Some(node)) = (
        f.s(gap, "withholds_scope")?, f.s(gap, "path")?, f.i(gap, "node")?,
    ) else { return Ok(false) };
    let Some(parent) = f.by_id("syn.scope", scope)? else { return Ok(false) };
    let Some(parent_path) = f.s(parent, "path")? else { return Ok(false) };
    if parent.status != Status::Known || f.s(parent, "scope_kind")? != Some("module")
        || !parent_path.ends_with("/__init__.py")
    { return Ok(false); }
    let mut resolved_package = false;
    for &name in f.of("pysyn.module_name") {
        if f.s(name, "path")? == Some(parent_path) && f.s(name, "module")? == Some(package)
            && name.status == Status::Known
        { resolved_package = true; }
    }
    let Some(import) = f.one_at("syn.import", path, node)? else { return Ok(false) };
    Ok(resolved_package && import.status == Status::Known
        && f.s(import, "form")? == Some("from_import")
        && urls_read::import_module(f, path, import)? == Some(module))
}

fn release_has_login_middleware(f: &Facts) -> Result<bool, Stop> {
    let release = derived_read::release(f)?;
    let Some((major, rest)) = release.as_str().and_then(|v| v.split_once('.')) else {
        return Ok(false);
    };
    let minor = rest.split('.').next().and_then(|v| v.parse::<u32>().ok());
    Ok(matches!(
        (major.parse::<u32>().ok(), minor),
        (Some(5), Some(1..)) | (Some(6..), Some(_))
    ))
}

pub fn make(given: &Handed) -> Returned {
    let input = super::input(given)?;
    let f = Facts::runtime(given);
    let listing = derived_read::the_one(&f, "django.listing_state")?;
    let listing_gap = if f.s(listing, "routes_read")? != Some("complete") {
        Some("URL route listing unread")
    } else if f.i(listing, "unviewed")? != Some(0) {
        Some("URL view body unread")
    } else if f.i(listing, "files_not_read")? != Some(0) {
        Some("URL listing has unread files")
    } else if f.i(listing, "imports_not_modelled")? != Some(0) {
        Some("URL listing has unmodelled imports")
    } else {
        None
    };
    let may_assume = super::kind_decl(f.kinds, ASSUMPTION_KIND).is_some()
        && listing.status == Status::Known
        && listing_gap.is_none()
        && raw_gaps_absent(&f)?;

    let roots = super::roots(input);
    let mut reading_views = BTreeSet::new();
    let mut site_facts = Vec::new();
    let mut first_read = None;
    let mut uncovered = None;
    let mut gap = listing_gap.map(|reason| (reason, None));
    let dispatch = super::route_order::effective(&f)?;
    let mut assumptions = BTreeSet::new();
    for &view in f.of("django.view_ref") {
        let id = f.id(view)?;
        let entry_id = f.s(view, "entry")?.ok_or(Stop)?;
        let entry = f.by_id("django.url_entry", entry_id)?.ok_or(Stop)?;
        use super::route_order::Dispatch;
        let key = (f.s(entry, "module")?.ok_or(Stop)?, usize::try_from(f.i(entry, "index")?.ok_or(Stop)?).map_err(|_| Stop)?);
        let resolution = dispatch.get(&key).copied().unwrap_or(Dispatch::Unread);
        if resolution == Dispatch::Shadowed {
            continue;
        }
        let route = f.s(entry, "route_value")?;
        let name = f.s(view, "qualified")?;
        let path = f.s(view, "def_path")?.ok_or(Stop)?;
        let def_id = f.s(view, "definition")?.ok_or(Stop)?;
        if f.s(view, "view_kind")? == Some("class_def") {
            let place = f.i(view, "def_line")?.map(|line| Place { path, line, col: 0 });
            gap.get_or_insert(("class-based route principal uses unread", Some(Site { place, route, view: name })));
            continue;
        }
        let mut seen = Observation::default();
        let def_site = f.i(view, "def_line")?.map(|line| Place { path, line, col: 0 });
        let (mut mode, mut stock_principal) = guard(&f, view, &id, None)?;
        let mut candidate = None;
        let request = if let Some(def) = f.by_id("syn.definition", def_id)? {
            if f.b(def, "is_generator")? == Some(false) {
                super::role_guard::single_receiver(&f, def)?
            } else { None }
        } else { None };
        if request.is_none() {
            seen.gap("view request parameter unread", def_site);
            mode = Guard::Unread;
        }
        if resolution == Dispatch::Unread {
            seen.gap("first matching URL pattern unread", def_site);
            mode = Guard::Unread;
        }
        if request.is_some() && resolution == Dispatch::Reached && may_assume && mode == Guard::Unread
            && view.status == Status::Known && derived_read::plain_entry(&f, entry)?
        {
            if let Some((wrapper, place)) = external_decorator(&f, view)? {
                if guard(&f, view, &id, Some(wrapper))? == (Guard::Required, true) {
                    mode = Guard::Required;
                    stock_principal = true;
                    candidate = Some(place);
                }
            }
        }
        if mode == Guard::Unread {
            seen.gap("effective route guard unread", def_site);
        }
        let mut scanner = Scanner {
            f: &f,
            roots: &roots,
            active: BTreeSet::new(),
            seen: &mut seen,
            stock_principal,
            returns: Vec::new(),
        };
        let mut flow = Flow {
            aliases: BTreeMap::new(),
            captures: BTreeMap::new(),
            absent: mode != Guard::Required,
            present: true,
            definite: mode == Guard::Open,
            tested_absence: false,
            prior_action: false,
            action_unread: None,
            invalidation: None,
        };
        if let Some(request) = request {
            flow.aliases.insert(request, Role::Request);
            let _ = scanner.function(path, def_id, flow)?;
        } else {
            seen.gap("view request parameter unread", def_site);
        }
        let site = |place| Site {
            place,
            route,
            view: name,
        };
        if let Some(read) = seen.read {
            reading_views.insert(def_id);
            if seen.absent_action {
                seen.uncovered.get_or_insert(read);
            }
            first_read.get_or_insert(site(Some(read)));
            if seen.uncovered.is_none() {
                if let Some(place) = seen.absent_action_unread {
                    seen.gap("effect of call before principal denial unread", Some(place));
                }
                if let Some(place) = seen.exit_unread {
                    seen.gap("absent principal response unread", Some(place));
                }
            }
        }
        if let Some(place) = candidate {
            if seen.read.is_some() && seen.gap.is_none() && seen.uncovered.is_none() {
                assumptions.insert((place.path, place.line));
            } else {
                seen.gap("effective route guard unread", Some(place));
            }
        }
        if let Some(place) = seen.uncovered {
            uncovered.get_or_insert(site(Some(place)));
        }
        if let Some((reason, place)) = seen.gap {
            gap.get_or_insert((reason, Some(site(place.or(def_site)))));
        }
        if super::kind_decl(f.kinds, SITE_KIND).is_some() {
            for ((path, line, col), mut state) in seen.sites {
                let before_action = seen.absent_action
                    && seen
                        .read
                        .is_some_and(|place| (place.path, place.line, place.col) == (path, line, col));
                if before_action {
                    state = ReadState::Unguarded;
                } else if state == ReadState::Safe && (seen.gap.is_some() || candidate.is_some()) {
                    state = ReadState::Unread;
                }
                let (state, detail) = match state {
                    ReadState::Safe => ("safe", "principal absence cannot reach this use"),
                    ReadState::Unread if candidate.is_some() => ("unread", "external decorator behavior unread"),
                    ReadState::Unread => ("unread", seen.gap.map_or("principal path unread", |(reason, _)| reason)),
                    ReadState::Unguarded if before_action => {
                        ("unguarded", "an action precedes denial of the absent principal")
                    }
                    ReadState::Unguarded => ("unguarded", "principal absence reaches this use"),
                };
                site_facts.push(Draft::known(
                    SITE_KIND,
                    vec![
                        ("at", str_v(&id)),
                        ("path", str_v(path)),
                        ("line", int(line)),
                        ("col", int(col)),
                        ("state", str_v(state)),
                        ("detail", str_v(detail)),
                    ],
                ));
            }
        }
    }
    let site = uncovered.or_else(|| match gap {
        Some((_, site)) => site,
        None => first_read,
    });
    let place = site.and_then(|site| site.place);
    let value = |text: Option<&str>| text.map_or(Value::Null, str_v);
    let summary = Draft::known(
        KIND,
        vec![
            ("doc", str_v("app")),
            ("count", int(reading_views.len() as i64)),
            ("gap", str_v(gap.map_or("", |(reason, _)| reason))),
            ("absence_reaches_read", Value::Bool(uncovered.is_some())),
            ("path", value(place.map(|place| place.path))),
            ("line", place.map_or(Value::Null, |place| int(place.line))),
            ("route", value(site.and_then(|site| site.route))),
            ("view", value(site.and_then(|site| site.view))),
        ],
    );
    // Only assumptions on a decided positive summary bear on that word.
    // A separately reached counterexample retains its own unconditional witness.
    if uncovered.is_none() && gap.is_none() {
        for (path, line) in assumptions {
            site_facts.push(Draft::known(
                ASSUMPTION_KIND,
                vec![
                    ("shape", str_v(ASSUMPTION_SHAPE)),
                    ("path", str_v(path)),
                    ("line", int(line)),
                    ("on_kind", str_v(KIND)),
                    ("on", Value::Str(super::draft_id(f.kinds, &summary)?)),
                ],
            ));
        }
    }
    site_facts.insert(0, summary);
    finish(given.kinds, site_facts)
}

struct Scanner<'a, 's> {
    f: &'s Facts<'a>,
    roots: &'s [String],
    stock_principal: bool,
    active: BTreeSet<String>,
    returns: Vec<Flow<'a>>,
    seen: &'s mut Observation<'a>,
}

const BODY_KINDS: &[&str] = &[
    "syn.statement",
    "syn.reference",
    "syn.call",
    "syn.call_argument",
    "syn.binding",
    "syn.enclosure",
    "syn.parameter",
    "pysyn.comparison",
    "syn.control_reach",
    "pysyn.scope_declaration",
];
const TARGETED_KINDS: &[&str] = &[
    "syn.scope",
    "syn.definition",
    "syn.binding_count",
    "syn.node",
    "syn.literal",
    "syn.exit",
    "syn.import",
    "syn.import_target",
];
const MAX_DEPTH: usize = 32;
const MAX_PATHS: usize = 64;

struct Body<'a> {
    path: &'a str,
    scope: String,
    statements: BTreeMap<(String, String), Vec<&'a Made>>,
    references: BTreeMap<String, Vec<&'a Made>>,
    nested_refs: BTreeMap<String, Vec<&'a Made>>,
    calls: BTreeMap<String, Vec<&'a Made>>,
}

impl<'a> Body<'a> {
    fn new(f: &Facts<'a>, path: &'a str, scope: String, definition: &str) -> Result<Self, Stop> {
        let mut body = Self {
            path,
            scope,
            statements: BTreeMap::new(),
            references: BTreeMap::new(),
            nested_refs: BTreeMap::new(),
            calls: BTreeMap::new(),
        };
        let mut spans = Vec::new();
        for &st in f.of("syn.statement") {
            if f.s(st, "path")? != Some(path) || f.s(st, "scope")? != Some(body.scope.as_str()) {
                continue;
            }
            let owner = f.s(st, "owner_statement")?.or(f.s(st, "owner_definition")?);
            let (Some(owner), Some(field)) = (owner, f.s(st, "body_field")?) else {
                continue;
            };
            let id = f.id(st)?;
            body.statements
                .entry((owner.to_string(), field.to_string()))
                .or_default()
                .push(st);
            spans.push((start(f, st)?, end(f, st)?, id));
        }
        for list in body.statements.values_mut() {
            let mut ordered = Vec::new();
            for &st in list.iter() {
                ordered.push((f.i(st, "index")?.unwrap_or(0), st));
            }
            ordered.sort_by_key(|(index, _)| *index);
            *list = ordered.into_iter().map(|(_, st)| st).collect();
        }
        // Attach references to the nearest statement by span. References owned by
        // inner scopes are tracked separately and can create a bounded reading gap.
        spans.sort_by(|a, b| b.0.cmp(&a.0).then_with(|| a.1.cmp(&b.1)));
        if !body
            .statements
            .contains_key(&(definition.to_string(), "body".to_string()))
        {
            return Ok(body);
        }
        for &r in f.of("syn.reference") {
            if f.s(r, "path")? != Some(path) {
                continue;
            }
            let from = start(f, r)?;
            let to = end(f, r)?;
            if let Some((_, _, id)) = spans.iter().find(|(a, b, _)| *a <= from && to <= *b) {
                let refs = if f.s(r, "scope")? == Some(body.scope.as_str()) {
                    &mut body.references
                } else {
                    &mut body.nested_refs
                };
                refs.entry(id.clone()).or_default().push(r);
            }
        }
        for &call in f.of("syn.call") {
            if f.s(call, "path")? == Some(path) && f.s(call, "scope")? == Some(body.scope.as_str()) {
                if let Some(id) = f.s(call, "statement")? {
                    body.calls.entry(id.to_string()).or_default().push(call);
                }
            }
        }
        Ok(body)
    }

    fn statements(&self, owner: &str, field: &str) -> &[&'a Made] {
        self.statements
            .get(&(owner.to_string(), field.to_string()))
            .map_or(&[], Vec::as_slice)
    }

    fn uses_name(&self, f: &Facts<'a>, def: &'a Made, module: &str, scope: &str, name: &str) -> Result<bool, Stop> {
        if f.s(def, "written_in")? == Some(scope) && f.s(def, "name")? == Some(name) {
            return Ok(true);
        }
        let bound_in = |scope: &str| -> Result<bool, Stop> {
            for &binding in f.of("syn.binding") {
                if binding.status == Status::Known && f.s(binding, "scope")? == Some(scope) && f.s(binding, "name")? == Some(name) {
                    return Ok(true);
                }
            }
            Ok(false)
        };
        for &reference in self.references.values().chain(self.nested_refs.values()).flatten() {
            if f.s(reference, "root")? != Some(name) || f.s(reference, "context")? != Some("load") {
                continue;
            }
            let Some(from) = f.s(reference, "scope")? else { continue };
            if from == scope {
                return Ok(true);
            }
            if scope == self.scope || scope == module {
                if from != self.scope && bound_in(from)? {
                    continue;
                }
                if scope != module || !bound_in(&self.scope)? {
                    return Ok(true);
                }
            }
        }
        Ok(false)
    }

    fn contains_statement_at(&self, f: &Facts<'a>, point: Point) -> Result<bool, Stop> {
        let mut nearest = None;
        for &st in self.statements.values().flatten() {
            let from = start(f, st)?;
            let to = end(f, st)?;
            if from <= point && point < to
                && nearest.is_none_or(|(prev_from, prev_to, _)| from > prev_from || (from == prev_from && to < prev_to))
            {
                nearest = Some((from, to, st));
            }
        }
        let Some((_, _, st)) = nearest else { return Ok(false) };
        let reach = f.one_at("syn.control_reach", self.path, f.i(st, "node")?.ok_or(Stop)?)?;
        Ok(!matches!(reach, Some(row) if row.status == Status::Known && f.b(row, "reached")? == Some(false)))
    }

    fn fact_bears(
        &self, f: &Facts<'a>, def: &'a Made, definition: &str, module: &str,
        gap: &'a Made, kind: &str, target: &str,
    ) -> Result<bool, Stop> {
        if target == definition || target == self.scope {
            return Ok(true);
        }
        if let Some(fact) = f.by_id(kind, target)? {
            if kind == "syn.parameter" && f.s(fact, "definition")? == Some(definition) {
                return Ok(true);
            }
            if matches!(kind, "syn.binding" | "syn.binding_count") {
                if let (Some(scope), Some(name)) = (f.s(fact, "scope")?, f.s(fact, "name")?) {
                    if self.uses_name(f, def, module, scope, name)? {
                        return Ok(true);
                    }
                }
            }
        }
        if f.s(gap, "path")? != Some(self.path) {
            return Ok(false);
        }
        if let (Some(line), Some(col)) = (f.i(gap, "line")?, f.i(gap, "col")?) {
            if self.contains_statement_at(f, (line, col))? {
                return Ok(true);
            }
        }
        let Some(node) = f.i(gap, "node")? else { return Ok(false) };
        if matches!(kind, "syn.binding" | "syn.import" | "syn.import_target" | "syn.definition") {
            // A used name may be provided by a module statement outside this function.
            for binding in f.at("syn.binding", self.path, node)? {
                if let (Some(scope), Some(name)) = (f.s(binding, "scope")?, f.s(binding, "name")?) {
                    if self.uses_name(f, def, module, scope, name)? {
                        return Ok(true);
                    }
                }
            }
            for store in f.at("syn.reference", self.path, node)? {
                if f.s(store, "context")? != Some("store") {
                    continue;
                }
                if let (Some(scope), Some(name)) = (f.s(store, "scope")?, f.s(store, "root")?) {
                    if self.uses_name(f, def, module, scope, name)? {
                        return Ok(true);
                    }
                }
            }
        }
        Ok(false)
    }

    /// A targeted gap matters only when it names a binding or fact this body uses.
    fn targeted_gap(
        &self, f: &Facts<'a>, def: &'a Made, definition: &str, module: &str,
    ) -> Result<Option<(&'static str, Option<Place<'a>>)>, Stop> {
        for &gap in f.of(super::gap_kind(f.kinds)?) {
            let Some(kind) = f.s(gap, "withholds_kind")? else { continue };
            if !BODY_KINDS.contains(&kind) && !TARGETED_KINDS.contains(&kind) {
                continue;
            }
            let reason = match f.s(gap, "extent")? {
                Some("name_in_scope") => {
                    let (Some(scope), Some(name)) = (f.s(gap, "withholds_scope")?, f.s(gap, "withholds_name")?) else {
                        continue;
                    };
                    if !self.uses_name(f, def, module, scope, name)? {
                        continue;
                    }
                    "targeted Python binding unread"
                }
                Some("fact") => {
                    let Some(target) = f.s(gap, "withholds_fact")? else { continue };
                    if !self.fact_bears(f, def, definition, module, gap, kind, target)? {
                        continue;
                    }
                    match f.s(gap, "gap_reason")? {
                        Some("bound_exhausted") => "targeted Python syntax exceeds its bound",
                        _ => "targeted Python syntax unread",
                    }
                }
                _ => continue,
            };
            let place = match (f.s(gap, "path")?, f.i(gap, "line")?, f.i(gap, "col")?) {
                (Some(path), Some(line), Some(col)) => Some(Place { path, line, col }),
                _ => None,
            };
            return Ok(Some((reason, place)));
        }
        Ok(None)
    }
}

impl<'a> Scanner<'a, '_> {
    fn function(&mut self, path: &'a str, def_id: &str, flow: Flow<'a>) -> Result<Option<Vec<Flow<'a>>>, Stop> {
        let f = self.f;
        let Some(def) = f.by_id("syn.definition", def_id)? else {
            self.seen.gap("helper definition unread", None);
            return Ok(None);
        };
        let col = f.i(def, "col")?.unwrap_or(0);
        let place = f.i(def, "line")?.map(|line| Place { path, line, col });
        if self.active.len() >= MAX_DEPTH || !self.active.insert(def_id.to_string()) {
            self.seen.gap("recursive or deep helper chain unread", place);
            return Ok(None);
        }
        let mut scope = None;
        for &s in f.of("syn.scope") {
            if f.s(s, "path")? == Some(path)
                && f.s(s, "owner")? == Some(def_id)
                && f.s(s, "scope_kind")? == Some("function")
            {
                scope = Some(f.id(s)?);
                break;
            }
        }
        let Some(scope) = scope else {
            self.seen.gap("view or helper scope unread", place);
            self.active.remove(def_id);
            return Ok(None);
        };
        let module_scope = super::module_scope(f, path)?.unwrap_or_default();
        let mut flow = flow;
        flow.captures.clear();
        for &declaration in f.of("pysyn.scope_declaration") {
            if f.s(declaration, "scope")? == Some(scope.as_str())
                && f.s(declaration, "name")?
                    .is_some_and(|name| flow.aliases.contains_key(name))
            {
                self.seen.gap("request or principal binding scope unread", place);
                flow.definite = false;
            }
        }
        let mut exits = None;
        if !super::file_read(f, path)?
            || def.status != Status::Known
            || super::python_withheld(f, BODY_KINDS, path, &scope, None, &[])?.is_some()
            || super::python_withheld(f, BODY_KINDS, path, &module_scope, None, &[])?.is_some()
        {
            self.seen.gap("view or helper syntax unread", place);
        } else {
            let body = Body::new(f, path, scope, def_id)?;
            if f.i(def, "statements")? != Some(body.statements(def_id, "body").len() as i64) {
                self.seen.gap("view or helper statements unread", place);
            } else {
                if let Some((reason, at)) = body.targeted_gap(f, def, def_id, &module_scope)? {
                    let at = at.or(place);
                    self.seen.gap(reason, at);
                    if let Some(at) = at {
                        flow.unread_path((reason, at));
                    } else {
                        flow.definite = false;
                    }
                }
                let caller_returns = std::mem::take(&mut self.returns);
                let mut normal = self.block(&body, body.statements(def_id, "body"), vec![flow], 0)?;
                // Normal helper completion continues in the caller. Only the view's
                // own fallthrough has no response for the absent principal.
                if self.active.len() == 1 && normal.iter().any(|flow| flow.absent && flow.tested_absence) {
                    self.seen.exit_unread = self.seen.exit_unread.or(place);
                }
                normal.append(&mut self.returns);
                self.returns = caller_returns;
                exits = Some(normal);
            }
        }
        self.active.remove(def_id);
        Ok(exits)
    }

    fn block(
        &mut self,
        body: &Body<'a>,
        list: &[&'a Made],
        mut flows: Vec<Flow<'a>>,
        depth: usize,
    ) -> Result<Vec<Flow<'a>>, Stop> {
        if depth >= MAX_DEPTH {
            self.seen.gap("nested statement paths unread", None);
            return Ok(Vec::new());
        }
        for &st in list {
            if flows.is_empty() {
                break;
            }
            let f = self.f;
            let node = f.i(st, "node")?.ok_or(Stop)?;
            let reach = f.one_at("syn.control_reach", body.path, node)?;
            if let Some(reach) = reach {
                if f.b(reach, "reached")? == Some(false) {
                    continue;
                }
            }
            let place = Place {
                path: body.path,
                line: f.i(st, "line")?.unwrap_or(0),
                col: f.i(st, "col")?.unwrap_or(0),
            };
            if flows.len() > MAX_PATHS {
                self.seen.gap("too many view paths to read", Some(place));
                return Ok(Vec::new());
            }
            let class = f.s(st, "statement_class")?.unwrap_or("");
            let id = f.id(st)?;
            let mut next = Vec::new();
            for mut flow in flows {
                if st.status != Status::Known || reach.is_none_or(|r| r.status != Status::Known) {
                    self.seen.gap("view control path unread", Some(place));
                    flow.definite = false;
                }
                let test = if class == "If" {
                    self.test(body, st, &flow)?
                } else {
                    None
                };
                let unread_test =
                    flow.absent && test.is_none() && self.composite_principal_test(body, &id, class, &flow)?;
                if unread_test {
                    flow.unread_path(("principal-dependent control path unread", place));
                }
                self.statement(
                    body,
                    st,
                    &id,
                    &mut flow,
                    test.map(|(reference, _)| reference),
                    unread_test,
                )?;
                if !flow.live() {
                    continue;
                }
                match class {
                    "If" => {
                        if let Some(taken) = constant_test(f, body.path, st)? {
                            let field = if taken { "body" } else { "orelse" };
                            next.extend(self.block(body, body.statements(&id, field), vec![flow], depth + 1)?);
                            continue;
                        }
                        let mut other = flow.clone();
                        if let Some((_, present_on_true)) = test {
                            if self.stock_principal {
                                flow.branch(present_on_true);
                                other.branch(!present_on_true);
                            } else {
                                let gap = ("in-body principal guard machinery unread", place);
                                flow.unread_path(gap);
                                other.unread_path(gap);
                            }
                        }
                        for (field, branch) in [("body", flow), ("orelse", other)] {
                            if branch.live() {
                                next.extend(self.block(body, body.statements(&id, field), vec![branch], depth + 1)?);
                            }
                        }
                    }
                    "Return" | "Raise" => {
                        if class == "Return" {
                            if self.returns.len() < MAX_PATHS {
                                self.returns.push(flow.clone());
                            } else {
                                self.seen.gap("too many normal return paths to read", Some(place));
                            }
                        }
                        if flow.absent && flow.tested_absence && !self.denial(body, st, class)? {
                            self.seen.exit_unread.get_or_insert(place);
                        }
                        if flow.absent && flow.tested_absence {
                            if flow.prior_action && flow.definite {
                                self.seen.absent_action = true;
                            }
                            if let Some(call) = flow.action_unread {
                                self.seen.absent_action_unread.get_or_insert(call);
                            }
                        }
                    }
                    "Break" | "Continue" => {}
                    "For" | "AsyncFor" | "While" | "Try" | "TryStar" | "Match" | "With" | "AsyncWith" => {
                        self.seen.gap("compound view control path unread", Some(place));
                        flow.definite = false;
                        for field in ["body", "orelse", "finalbody", "handler_body", "case_body"] {
                            self.block(body, body.statements(&id, field), vec![flow.clone()], depth + 1)?;
                        }
                        next.push(flow);
                    }
                    _ => next.push(flow),
                }
            }
            flows = next;
        }
        Ok(flows)
    }

    fn test(&self, body: &Body<'a>, st: &'a Made, flow: &Flow<'a>) -> Result<Option<(&'a Made, bool)>, Stop> {
        let f = self.f;
        let st_node = node_id(f, body.path, f.i(st, "node")?.ok_or(Stop)?)?;
        for &comparison in f.of("pysyn.comparison") {
            if comparison.status != Status::Known || f.s(comparison, "path")? != Some(body.path) {
                continue;
            }
            let Some(n) = f.i(comparison, "node")? else {
                continue;
            };
            if !edge(f, body.path, n, &st_node, "test")? {
                continue;
            }
            let (n, negated) = match f.s(comparison, "test_form")? {
                Some("not") => {
                    let Some(left) = f.s(comparison, "left")? else {
                        return Ok(None);
                    };
                    let Some(left) = f.by_id("syn.node", left)? else {
                        return Ok(None);
                    };
                    if left.status != Status::Known {
                        return Ok(None);
                    }
                    (f.i(left, "node")?.ok_or(Stop)?, true)
                }
                Some("attribute_chain") => (n, false),
                _ => return Ok(None),
            };
            let Some(reference) = f.one_at("syn.reference", body.path, n)? else {
                return Ok(None);
            };
            if reference.status != Status::Known
                || f.s(reference, "form")? != Some("attribute_chain")
                || f.s(reference, "context")? != Some("load")
            {
                return Ok(None);
            }
            let member = f.s(reference, "dotted")?.and_then(|dotted| flow.classify(dotted));
            return Ok(match member {
                Some((Role::Principal, "is_authenticated")) => Some((reference, !negated)),
                Some((Role::Principal, "is_anonymous")) => Some((reference, negated)),
                _ => None,
            });
        }
        Ok(None)
    }

    fn composite_principal_test(&self, body: &Body<'a>, id: &str, class: &str, flow: &Flow<'a>) -> Result<bool, Stop> {
        let f = self.f;
        for &reference in body.references.get(id).map_or(&[][..], Vec::as_slice) {
            let role = f.s(reference, "dotted")?.and_then(|dotted| flow.classify(dotted));
            if !matches!(role, Some((Role::Principal, "is_authenticated" | "is_anonymous")))
                || f.s(reference, "context")? != Some("load")
            {
                continue;
            }
            if matches!(class, "If" | "While" | "Assert") {
                return Ok(true);
            }
            let node = f.i(reference, "node")?.ok_or(Stop)?;
            for parent in f.at("syn.enclosure", body.path, node)? {
                if f.i(parent, "distance")? == Some(1)
                    && matches!(
                        f.s(parent, "ancestor_class")?,
                        Some("BoolOp" | "UnaryOp" | "Compare" | "IfExp")
                    )
                {
                    return Ok(true);
                }
            }
        }
        Ok(false)
    }

    fn captures_alias(&self, body: &Body<'a>, reference: &'a Made, name: &str) -> Result<bool, Stop> {
        let f = self.f;
        let mut scope = f.s(reference, "scope")?;
        for _ in 0..MAX_DEPTH {
            let Some(id) = scope else { break };
            if id == body.scope.as_str() {
                return Ok(true);
            }
            let Some(row) = f.by_id("syn.scope", id)? else { break };
            // Class bodies may look through to the enclosing scope before a
            // same-name class attribute has been assigned.
            if f.s(row, "scope_kind")? != Some("class") {
                for &binding in f.of("syn.binding") {
                    if binding.status == Status::Known
                        && f.s(binding, "scope")? == Some(id)
                        && f.s(binding, "written_in")? == Some(id)
                        && f.s(binding, "name")? == Some(name)
                    {
                        return Ok(false);
                    }
                }
            }
            scope = f.s(row, "parent")?;
        }
        // A missing scope chain cannot establish that the name is independent.
        Ok(true)
    }

    fn statement(
        &mut self,
        body: &Body<'a>,
        st: &'a Made,
        id: &str,
        flow: &mut Flow<'a>,
        test: Option<&Made>,
        unread_test: bool,
    ) -> Result<(), Stop> {
        let f = self.f;
        let st_node = node_id(f, body.path, f.i(st, "node")?.ok_or(Stop)?)?;
        let refs = body.references.get(id).map_or(&[][..], Vec::as_slice);
        let class = f.s(st, "statement_class")?;
        let direct_assign = matches!(class, Some("Assign" | "AnnAssign"));
        let mut stores = Vec::new();
        let mut alias_target = None;
        let mut alias_value = None;
        let mut replacement = None;
        for &r in body.nested_refs.get(id).map_or(&[][..], Vec::as_slice) {
            if let Some(root) = f.s(r, "root")?
                && self.captures_alias(body, r, root)?
            {
                let p = Place {
                    path: body.path,
                    line: f.i(r, "line")?.unwrap_or(0),
                    col: f.i(r, "col")?.unwrap_or(0),
                };
                // Closure cells observe later assignments in this invocation.
                flow.captures.entry(root).or_insert(p);
                if flow.aliases.contains_key(root) {
                    self.seen.gap("nested principal expression unread", Some(p));
                    flow.unread_path(("nested principal expression unread", p));
                }
            }
        }
        let mut calls = Vec::new();
        for &call in body.calls.get(id).map_or(&[][..], Vec::as_slice) {
            calls.push((end(f, call)?, call));
        }
        calls.sort_by_key(|(point, _)| *point);
        let mut calls = calls.into_iter().peekable();
        let mut references = Vec::new();
        for &reference in refs {
            references.push((start(f, reference)?, reference));
        }
        references.sort_by_key(|(point, _)| *point);
        for (point, r) in references {
            while calls.peek().is_some_and(|(finish, _)| *finish <= point) {
                let (_, call) = calls.next().ok_or(Stop)?;
                self.call(body, call, flow)?;
                if !flow.live() {
                    return Ok(());
                }
            }
            let Some(dotted) = f.s(r, "dotted")? else {
                continue;
            };
            let node = f.i(r, "node")?.ok_or(Stop)?;
            let place = Place {
                path: body.path,
                line: f.i(r, "line")?.unwrap_or(0),
                col: f.i(r, "col")?.unwrap_or(0),
            };
            let kind = f.s(r, "context")?;
            if kind != Some("load") {
                if f.s(r, "form")? == Some("name") {
                    stores.push(dotted);
                    if direct_assign
                        && (edge(f, body.path, node, &st_node, "targets")?
                            || edge(f, body.path, node, &st_node, "target")?)
                    {
                        alias_target = Some(dotted);
                    }
                } else if let Some((role, member)) = flow.classify(dotted) {
                    // A store through a principal's receiver evaluates that receiver.
                    // Assigning request.user itself only replaces the principal.
                    if role == Role::Principal
                        && (!member.is_empty()
                            || f.s(r, "form")? == Some("subscript_on_chain")
                            || kind == Some("update"))
                    {
                        self.seen.read(place, flow);
                    } else {
                        replacement = Some(place);
                    }
                }
                continue;
            }
            let Some((role, member)) = flow.classify(dotted) else {
                continue;
            };
            if direct_assign
                && member.is_empty()
                && f.s(r, "form")? != Some("subscript_on_chain")
                && edge(f, body.path, node, &st_node, "value")?
            {
                alias_value = Some((role, place));
                continue;
            }
            if test.is_some_and(|t| std::ptr::eq(t, r)) {
                continue;
            }
            if role == Role::Request {
                // Only a direct call argument will be bound to a known helper parameter by call().
                let mut direct_argument = false;
                let reference_id = node_id(f, body.path, node)?;
                for &arg in f.of("syn.call_argument") {
                    if f.s(arg, "path")? == Some(body.path)
                        && f.s(arg, "form")? == Some("name")
                        && f.s(arg, "dotted")? == Some(dotted)
                        && f.s(arg, "value")? == Some(reference_id.as_str())
                    {
                        direct_argument = true;
                        break;
                    }
                }
                if !direct_argument {
                    self.seen
                        .gap("request value escapes the modeled expression", Some(place));
                    flow.unread_path(("request value escapes the modeled expression", place));
                }
            } else if role == Role::Principal {
                if matches!(member, "is_authenticated" | "is_anonymous") && f.s(r, "form")? == Some("attribute_chain") {
                    if !unread_test && !matches!(class, Some("If" | "While" | "Assert")) {
                        flow.unread_path(("principal status value used outside a modeled test", place));
                        self.seen
                            .gap("principal status value used outside a modeled test", Some(place));
                    }
                    continue;
                }
                self.seen.read(place, flow);
            }
        }
        for (_, call) in calls {
            self.call(body, call, flow)?;
            if !flow.live() {
                return Ok(());
            }
        }
        if let Some(place) = replacement {
            flow.forget_principal(("principal or request changed in view", place));
        }
        for target in &stores {
            flow.aliases.remove(target);
        }
        if let Some((role, place)) = alias_value {
            if let [target] = stores.as_slice()
                && alias_target == Some(*target)
            {
                flow.aliases.insert(target, role);
                if let Some(&captured) = flow.captures.get(*target) {
                    self.seen.gap("nested principal expression unread", Some(captured));
                    flow.unread_path(("nested principal expression unread", captured));
                }
            } else if role == Role::Principal {
                self.seen.read(place, flow);
            } else {
                self.seen.gap("request alias target unread", Some(place));
                flow.unread_path(("request alias target unread", place));
            }
        }
        Ok(())
    }

    fn call(&mut self, body: &Body<'a>, call: &'a Made, flow: &mut Flow<'a>) -> Result<(), Stop> {
        let f = self.f;
        let call_id = f.id(call)?;
        let place = Place {
            path: body.path,
            line: f.i(call, "line")?.unwrap_or(0),
            col: f.i(call, "col")?.unwrap_or(0),
        };
        let mut forwarded = Vec::new();
        for &a in f.of("syn.call_argument") {
            if f.s(a, "path")? != Some(body.path) || f.s(a, "call")? != Some(call_id.as_str()) {
                continue;
            }
            if matches!(f.s(a, "form")?, Some("name" | "attribute_chain"))
                && let Some((role, "")) = f.s(a, "dotted")?.and_then(|d| flow.classify(d))
            {
                if f.b(a, "is_star")? == Some(true) || f.b(a, "is_double_star")? == Some(true) {
                    self.seen.gap("expanded helper argument unread", Some(place));
                } else {
                    forwarded.push((role, f.i(a, "position")?, f.s(a, "keyword")?));
                }
            }
        }
        let dotted = f.s(call, "dotted")?;
        let symbol = match dotted {
            Some(name) => symbol(f, body.path, &body.scope, name)?,
            None => Symbol::Unknown,
        };
        if forwarded.iter().any(|(role, _, _)| *role == Role::Request)
            && matches!(&symbol, Symbol::Qualified(q) if matches!(q.as_str(),
                "django.contrib.auth.logout" | "django.contrib.auth.login"))
        {
            flow.forget_principal(("sign-in state changed before further principal reads", place));
            return Ok(());
        }
        let helper = match &symbol {
            Symbol::Definition(def) => Some(*def),
            Symbol::Qualified(name) => self.imported_function(name)?,
            Symbol::Unknown => None,
        };
        if let Some(def) = helper {
            let helper_path = f.s(def, "path")?.ok_or(Stop)?;
            if f.i(def, "decorators")? != Some(0)
                || f.b(def, "is_generator")? != Some(false)
                || (f.b(def, "is_async")? == Some(true) && f.b(call, "awaited")? != Some(true))
            {
                if forwarded.iter().any(|(role, _, _)| *role == Role::Request) {
                    self.seen.gap("helper call wrapper or execution unread", Some(place));
                    flow.forget_principal(("helper call wrapper or execution unread", place));
                } else {
                    self.seen.gap("helper call wrapper or execution unread", Some(place));
                }
                return Ok(());
            }
            let def_id = f.id(def)?;
            let mut called = flow.clone();
            let helper_scope = super::module_scope(f, helper_path)?.unwrap_or_default();
            // A nested function can close over the view's aliases. A module-level
            // function receives request and principal only through its arguments.
            if f.s(def, "written_in")? == Some(helper_scope.as_str()) || helper_path != body.path {
                called.aliases.clear();
            } else {
                let inner_scope = f.s(def, "opens")?;
                for &binding in f.of("syn.binding") {
                    if inner_scope.is_some() && f.s(binding, "scope")? == inner_scope {
                        if let Some(name) = f.s(binding, "name")? {
                            called.aliases.remove(name);
                        }
                    }
                }
            }
            for (role, pos, keyword) in forwarded {
                if let Some(parameter) = parameter(f, &def_id, pos.unwrap_or(-1), keyword)? {
                    called.aliases.insert(parameter, role);
                } else {
                    self.seen.gap("helper parameter unread", Some(place));
                }
            }
            if let Some(exits) = self.function(helper_path, &def_id, called)? {
                flow.absent = exits.iter().any(|e| e.absent);
                flow.present = exits.iter().any(|e| e.present);
                flow.definite = exits.iter().all(|e| e.definite);
                flow.prior_action |= exits.iter().any(|e| e.prior_action);
                flow.action_unread = flow
                    .action_unread
                    .or_else(|| exits.iter().find_map(|e| e.action_unread));
                flow.invalidation = flow.invalidation.or_else(|| exits.iter().find_map(|e| e.invalidation));
            } else {
                flow.unread_path(("helper continuation unread", place));
            }
            return Ok(());
        } else if forwarded.iter().any(|(role, _, _)| *role == Role::Request) {
            let framework_call = matches!(&symbol, Symbol::Qualified(q) if matches!(q.as_str(),
                "django.shortcuts.render" | "django.shortcuts.redirect" |
                "django.contrib.auth.authenticate" | "django.contrib.auth.views.redirect_to_login"));
            if !framework_call {
                self.seen.gap("helper receiving request unread", Some(place));
                flow.forget_principal(("helper receiving request unread", place));
            }
        }
        if flow.absent {
            match &symbol {
                Symbol::Qualified(q) if q == "django.core.mail.send_mail" => flow.prior_action = true,
                Symbol::Qualified(q)
                    if matches!(
                        q.as_str(),
                        "django.http.HttpResponse"
                            | "django.http.response.HttpResponse"
                            | "django.http.HttpResponseForbidden"
                            | "django.http.response.HttpResponseForbidden"
                            | "django.shortcuts.redirect"
                            | "django.contrib.auth.views.redirect_to_login"
                            | "django.core.exceptions.PermissionDenied"
                    ) => {}
                _ => {
                    flow.action_unread.get_or_insert(place);
                }
            }
        }
        Ok(())
    }

    fn imported_function(&self, qualified: &str) -> Result<Option<&'a Made>, Stop> {
        let Some((module, name)) = qualified.rsplit_once('.') else {
            return Ok(None);
        };
        let f = self.f;
        let urls_read::FileState::Read { path, scope } = urls_read::file_state(f, self.roots, module)? else {
            return Ok(None);
        };
        Ok(match symbol(f, path, &scope, name)? {
            Symbol::Definition(def) => Some(def),
            _ => None,
        })
    }

    fn denial(&self, body: &Body<'a>, st: &'a Made, class: &str) -> Result<bool, Stop> {
        let f = self.f;
        if class == "Raise" {
            // Nested exception handling is outside the read control forms.
            return Ok(true);
        }
        let id = f.id(st)?;
        let sn = node_id(f, body.path, f.i(st, "node")?.ok_or(Stop)?)?;
        for &call in body.calls.get(&id).map_or(&[][..], Vec::as_slice) {
            if call.status != Status::Known || !edge(f, body.path, f.i(call, "node")?.ok_or(Stop)?, &sn, "value")? {
                continue;
            }
            let Some(name) = f.s(call, "dotted")? else {
                return Ok(false);
            };
            let Symbol::Qualified(q) = symbol(f, body.path, &body.scope, name)? else {
                return Ok(false);
            };
            return match q.as_str() {
                "django.http.HttpResponseForbidden"
                | "django.http.response.HttpResponseForbidden"
                | "django.shortcuts.redirect"
                | "django.contrib.auth.views.redirect_to_login" => Ok(true),
                "django.http.HttpResponse" | "django.http.response.HttpResponse" => status_denial(f, body.path, call),
                _ => Ok(false),
            };
        }
        Ok(false)
    }
}

fn constant_test(f: &Facts, path: &str, st: &Made) -> Result<Option<bool>, Stop> {
    let statement = node_id(f, path, f.i(st, "node")?.ok_or(Stop)?)?;
    for &literal in f.of("syn.literal") {
        if f.s(literal, "path")? != Some(path) || literal.status != Status::Known {
            continue;
        }
        let truth = match f.s(literal, "literal_type")? {
            Some("bool") => f.b(literal, "value_bool")?,
            Some("none") => Some(false),
            Some("str") => f.s(literal, "value_str")?.map(|v| !v.is_empty()),
            Some("int") if f.s(literal, "sign_written")? == Some("none") => f.i(literal, "value_int")?.map(|v| v != 0),
            _ => None,
        };
        if truth.is_some() && edge(f, path, f.i(literal, "node")?.ok_or(Stop)?, &statement, "test")? {
            return Ok(truth);
        }
    }
    Ok(None)
}

fn node_id(f: &Facts, path: &str, node: i64) -> Result<String, Stop> {
    step::fact_id(f.kinds, "syn.node", &[str_v(path), int(node)])
}

fn edge(f: &Facts, path: &str, node: i64, ancestor: &str, role: &str) -> Result<bool, Stop> {
    for e in f.at("syn.enclosure", path, node)? {
        if e.status == Status::Known
            && f.s(e, "ancestor")? == Some(ancestor)
            && f.s(e, "role")? == Some(role)
            && f.i(e, "distance")? == Some(1)
        {
            return Ok(true);
        }
    }
    Ok(false)
}

fn status_denial(f: &Facts, path: &str, call: &Made) -> Result<bool, Stop> {
    let id = f.id(call)?;
    if f.b(call, "has_double_star")? != Some(false) || f.b(call, "has_star")? != Some(false) {
        return Ok(false);
    }
    for &a in f.of("syn.call_argument") {
        if a.status != Status::Known
            || f.s(a, "path")? != Some(path)
            || f.s(a, "call")? != Some(id.as_str())
            || f.s(a, "keyword")? != Some("status")
        {
            continue;
        }
        if let Some(literal) = f
            .s(a, "literal")?
            .map(|id| f.by_id("syn.literal", id))
            .transpose()?
            .flatten()
        {
            return Ok(literal.status == Status::Known && matches!(f.i(literal, "value_int")?, Some(401 | 403)));
        }
    }
    Ok(false)
}

fn parameter<'a>(f: &Facts<'a>, def: &str, pos: i64, keyword: Option<&str>) -> Result<Option<&'a str>, Stop> {
    for &p in f.of("syn.parameter") {
        if f.s(p, "definition")? != Some(def) {
            continue;
        }
        let name = f.s(p, "name")?;
        let kind = f.s(p, "parameter_kind")?;
        let matches = if let Some(keyword) = keyword {
            name == Some(keyword) && matches!(kind, Some("keyword_only" | "positional_or_keyword"))
        } else {
            matches!(kind, Some("positional_only" | "positional_or_keyword")) && f.i(p, "index")? == Some(pos)
        };
        if matches {
            return Ok(name);
        }
    }
    Ok(None)
}

enum Symbol<'a> {
    Definition(&'a Made),
    Qualified(String),
    Unknown,
}

/// Follow a single binding in the current scope or the module. An ambiguous
/// local binding shadows the module even when none of its values can be read.
fn symbol<'a>(f: &Facts<'a>, path: &str, scope: &str, dotted: &str) -> Result<Symbol<'a>, Stop> {
    let (root, rest) = dotted.split_once('.').unwrap_or((dotted, ""));
    let module_scope = super::module_scope(f, path)?.unwrap_or_default();
    let mut local = Vec::new();
    let mut module = Vec::new();
    for &b in f.of("syn.binding") {
        if f.s(b, "path")? != Some(path) || f.s(b, "name")? != Some(root) {
            continue;
        }
        let binding_scope = f.s(b, "scope")?;
        if binding_scope == Some(scope) {
            local.push(b);
        } else if binding_scope == Some(module_scope.as_str()) {
            module.push(b);
        }
    }
    let bindings = if local.is_empty() { &module } else { &local };
    let [binding] = bindings.as_slice() else {
        return Ok(Symbol::Unknown);
    };
    let Some(n) = f.i(binding, "node")? else {
        return Ok(Symbol::Unknown);
    };
    if binding.status != Status::Known {
        return Ok(Symbol::Unknown);
    }
    let Some(statement) = f
        .s(binding, "statement")?
        .map(|id| f.by_id("syn.statement", id))
        .transpose()?
        .flatten()
    else {
        return Ok(Symbol::Unknown);
    };
    let owned = f.s(statement, "owner_definition")?.is_some() || super::in_module_body(f, statement)?;
    if !owned {
        return Ok(Symbol::Unknown);
    }
    let binding_scope = if local.is_empty() { &module_scope } else { scope };
    if super::python_withheld(
        f,
        &["syn.binding", "syn.binding_count", "syn.statement"],
        path,
        binding_scope,
        Some(root),
        &[f.id(binding)?, f.id(statement)?],
    )?
    .is_some()
    {
        return Ok(Symbol::Unknown);
    }
    match f.s(binding, "construct")? {
        Some("function_def") if rest.is_empty() => Ok(f
            .one_at("syn.definition", path, n)?
            .map_or(Symbol::Unknown, Symbol::Definition)),
        Some("import_from") => {
            let Some(import) = urls_read::from_import_at(f, path, binding, root)? else {
                return Ok(Symbol::Unknown);
            };
            let module = if f.i(import, "level")? == Some(0) {
                f.s(import, "module")?
            } else {
                urls_read::import_module(f, path, import)?
            };
            let (Some(module), Some(name)) = (module, f.s(import, "imported")?) else {
                return Ok(Symbol::Unknown);
            };
            Ok(Symbol::Qualified(match rest {
                "" => format!("{module}.{name}"),
                _ => format!("{module}.{name}.{rest}"),
            }))
        }
        Some("import" | "import_dotted_head") => {
            let Some(import) = f.one_at("syn.import", path, n)? else {
                return Ok(Symbol::Unknown);
            };
            let Some(module) = f.s(import, "module")? else {
                return Ok(Symbol::Unknown);
            };
            let aliased = f.s(import, "form")? == Some("import_as");
            if !aliased
                && module != root
                && dotted != module
                && !dotted.strip_prefix(module).is_some_and(|tail| tail.starts_with('.'))
            {
                return Ok(Symbol::Unknown);
            }
            let prefix = if aliased { module } else { root };
            Ok(Symbol::Qualified(match rest {
                "" => prefix.to_string(),
                _ => format!("{prefix}.{rest}"),
            }))
        }
        _ => Ok(Symbol::Unknown),
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    fn open_view() -> Flow<'static> {
        Flow {
            aliases: BTreeMap::from([("http", Role::Request), ("user", Role::Principal)]),
            captures: BTreeMap::new(),
            absent: true,
            present: true,
            definite: true,
            tested_absence: false,
            prior_action: false,
            action_unread: None,
            invalidation: None,
        }
    }

    #[test]
    fn distinguishes_request_principal_and_property() {
        let flow = open_view();
        assert_eq!(flow.classify("http").map(|(role, _)| role == Role::Request), Some(true));
        assert_eq!(
            flow.classify("http.user.email").map(|(_, member)| member),
            Some("other")
        );
        assert_eq!(
            flow.classify("user.is_anonymous").map(|(_, member)| member),
            Some("is_anonymous")
        );
        assert!(flow.classify("http.username").is_none());
    }

    #[test]
    fn absent_fallthrough_supersedes_the_safe_path_at_the_same_read() {
        let place = Place {
            path: "sample/views.py",
            line: 7,
            col: 11,
        };
        let mut present = open_view();
        let mut absent = present.clone();
        present.branch(true);
        absent.branch(false);
        let mut seen = Observation::default();
        seen.read(place, &present);
        assert!(seen.uncovered.is_none());
        seen.read(place, &absent);
        assert_eq!(seen.uncovered.map(|read| read.line), Some(7));
        assert!(seen.sites.values().all(|state| *state == ReadState::Unguarded));
    }

    #[test]
    fn unread_effective_guard_never_supplies_an_absence_witness() {
        let mut flow = open_view();
        flow.definite = false;
        let mut seen = Observation::default();
        seen.read(
            Place {
                path: "sample/views.py",
                line: 5,
                col: 4,
            },
            &flow,
        );
        assert!(seen.read.is_some());
        assert!(seen.uncovered.is_none());
        assert!(seen.sites.values().all(|state| *state == ReadState::Unread));
    }
}
