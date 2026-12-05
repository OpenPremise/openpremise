//! The maker of `django.elevation_entry` and `django.elevation_app` for Django `IDENT-5`:
//! "Every `elevation` transition starts from a state with `signed_in` true and its route has an
//! effective `actor_role` guard admitting the principal."
//!
//! Reads Django's settings state, stock middleware list, URL listing (both function-based views
//! via `django.view_ref` and class-based views via `<Class>.as_view()`), declaration
//! `credentials[].elevation_keys` (plus optional top-level `elevation_keys` and `claims`), and
//! the Python half's syntax/binding facts.
//!
//! Two elevation surfaces are read across every view/handler and resolved in-repo helpers
//! (bounded depth 8, cycle-safe):
//! 1. Session elevation key writes (`request.session[k] = ...`, `self.request.session[k] = ...`,
//!    `.setdefault(k, ...)`, `.update(...)`, `.__setitem__(k, ...)`) for declared `elevation_keys`,
//!    plus dynamic `request.session[var] = ...` writes surfaced as `helper_unread = "some"`
//!    (`outside_form`, never false `disproven` and never silent `holds`).
//! 2. Django ORM user/principal privilege writes (`user.is_superuser = ...`, `user.is_staff = ...`,
//!    `user.is_admin = ...`, `user.role = ...`, `user.groups.add(...)`, `user.user_permissions.add(...)`,
//!    `setattr(user, "is_superuser", ...)`).
//!
//! Guards evaluated per view:
//! - FBV decorators: `@login_required`, `@staff_member_required`, `@permission_required(...)`,
//!   `@user_passes_test(pred)` (inspecting `pred` for vacuous `return True` vs real role check),
//!   transparent stock decorators (`require_POST`, `require_http_methods`, `csrf_exempt`, etc.),
//!   in-repo custom decorators/factories (detecting fall-through wrappers), and unfooted third-party
//!   decorators (D-0482 -> `unplaced_guard = "some"`, `role_guard = "unread"`).
//! - CBV mixins (MRO order left-of-`View`): `LoginRequiredMixin`, `PermissionRequiredMixin`
//!   (detecting vacuous `def has_permission(self): return True` override as `role_guard = "bypassed"`!),
//!   `UserPassesTestMixin` (inspecting `def test_func(self): ...`), `@method_decorator(...)`, and
//!   unfooted third-party mixins (`unplaced_guard = "some"`).
//! - In-body pre-write checks strictly before the earliest elevation write line (rejecting
//!   fall-through `if ...: pass` and post-write checks).

use std::collections::{BTreeMap, BTreeSet};

use crate::json::{self, Value};
use crate::k2::{NodeId, tree::Tree};
use crate::trunk::step::{Handed, Made, PyInput, Returned, Status, Stop};

use super::derived_read;
use super::urls_read;
use super::{Draft, Facts, ACCEPTED, finish, input, int, str_v};

const ELEVATION_ENTRY: &str = "django.elevation_entry";
const ELEVATION_APP: &str = "django.elevation_app";
const ELEVATION_ASSUMPTION: &str = "django.elevation_assumption";

const SESSION_MIDDLEWARE: &str = "django.contrib.sessions.middleware.SessionMiddleware";
const AUTH_MIDDLEWARE: &str = "django.contrib.auth.middleware.AuthenticationMiddleware";

const LOGIN_REQUIRED_DECS: [&str; 2] = [
    "django.contrib.auth.decorators.login_required",
    "django.contrib.auth.decorators.login_required_decorator",
];

const STAFF_MEMBER_DECS: [&str; 2] = [
    "django.contrib.admin.views.decorators.staff_member_required",
    "django.contrib.admin.views.decorators.staff_member_required_decorator",
];

const PERMISSION_REQUIRED_DECS: [&str; 1] = [
    "django.contrib.auth.decorators.permission_required",
];

const USER_PASSES_TEST_DECS: [&str; 1] = [
    "django.contrib.auth.decorators.user_passes_test",
];

const METHOD_DECORATOR_NAME: &str = "django.utils.decorators.method_decorator";

const TRANSPARENT_DJANGO_DECS: [&str; 18] = [
    "django.views.decorators.http.require_http_methods",
    "django.views.decorators.http.require_GET",
    "django.views.decorators.http.require_POST",
    "django.views.decorators.http.require_safe",
    "django.views.decorators.csrf.csrf_exempt",
    "django.views.decorators.csrf.csrf_protect",
    "django.views.decorators.csrf.requires_csrf_token",
    "django.views.decorators.csrf.ensure_csrf_cookie",
    "django.views.decorators.cache.never_cache",
    "django.views.decorators.cache.cache_control",
    "django.views.decorators.cache.cache_page",
    "django.views.decorators.vary.vary_on_headers",
    "django.views.decorators.vary.vary_on_cookie",
    "django.views.decorators.debug.sensitive_post_parameters",
    "django.views.decorators.debug.sensitive_variables",
    "django.views.decorators.clickjacking.xframe_options_exempt",
    "django.views.decorators.clickjacking.xframe_options_deny",
    "django.db.transaction.atomic",
];

const TRANSPARENT_CBV_BASES: [&str; 20] = [
    "object",
    "django.views.View",
    "django.views.generic.View",
    "django.views.generic.base.View",
    "django.views.generic.TemplateView",
    "django.views.generic.base.TemplateView",
    "django.views.generic.RedirectView",
    "django.views.generic.base.RedirectView",
    "django.views.generic.FormView",
    "django.views.generic.edit.FormView",
    "django.views.generic.CreateView",
    "django.views.generic.edit.CreateView",
    "django.views.generic.UpdateView",
    "django.views.generic.edit.UpdateView",
    "django.views.generic.DeleteView",
    "django.views.generic.edit.DeleteView",
    "django.views.generic.ListView",
    "django.views.generic.list.ListView",
    "django.views.generic.DetailView",
    "django.views.generic.detail.DetailView",
];

const CBV_HANDLER_METHODS: [&str; 10] = [
    "get",
    "post",
    "put",
    "patch",
    "delete",
    "head",
    "options",
    "dispatch",
    "form_valid",
    "form_invalid",
];

const ROLE_ATTRS: [&str; 12] = [
    "is_superuser",
    "is_staff",
    "is_admin",
    "is_superadmin",
    "role",
    "roles",
    "admin",
    "permissions",
    "user_role",
    "account_role",
    "privilege",
    "privileges",
];

const ROLE_COLLECTIONS: [&str; 5] = [
    "groups",
    "user_permissions",
    "roles",
    "permissions",
    "privileges",
];

const COLLECTION_MUTATORS: [&str; 6] = ["add", "set", "append", "extend", "insert", "update"];

const SAFE_STDLIB_OR_DJANGO_PREFIXES: [&str; 12] = [
    "django.",
    "builtins.",
    "logging.",
    "datetime.",
    "time.",
    "json.",
    "uuid.",
    "re.",
    "os.",
    "sys.",
    "functools.",
    "collections.",
];

const SAFE_BUILTIN_CALLS: [&str; 26] = [
    "str",
    "int",
    "float",
    "bool",
    "list",
    "dict",
    "set",
    "tuple",
    "len",
    "any",
    "all",
    "min",
    "max",
    "sorted",
    "enumerate",
    "zip",
    "range",
    "isinstance",
    "issubclass",
    "hasattr",
    "print",
    "super",
    "HttpResponse",
    "HttpResponseForbidden",
    "JsonResponse",
    "PermissionDenied",
];

#[derive(Clone, Debug, PartialEq, Eq)]
enum ElevKeys {
    Empty,
    Keys(BTreeSet<String>),
    Malformed,
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
enum GuardLevel {
    Missing,
    Bypassed,
    Unread,
    Effective,
}

impl GuardLevel {
    fn word(self) -> &'static str {
        match self {
            GuardLevel::Missing => "missing",
            GuardLevel::Bypassed => "bypassed",
            GuardLevel::Unread => "unread",
            GuardLevel::Effective => "effective",
        }
    }

    fn rank(self) -> u8 {
        match self {
            GuardLevel::Missing => 0,
            GuardLevel::Bypassed => 1,
            GuardLevel::Unread => 2,
            GuardLevel::Effective => 3,
        }
    }
}

/// Foundation 1 Law 2 guard lattice: `Effective > Unread > Bypassed > Missing`.
/// One broken wrapper alongside an effective guard NEVER overrides the effective guard.
fn merge_role_guard(dst: &mut GuardLevel, src: GuardLevel) {
    if src.rank() > dst.rank() {
        *dst = src;
    }
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
enum CondPolarity {
    None,
    DeniesUnauthorized,
    AdmitsAuthorized,
}

#[derive(Clone, Copy, Debug)]
struct IfTestInfo {
    signin: CondPolarity,
    role: CondPolarity,
    is_bool_and: bool,
    is_bool_or: bool,
    is_literal_false: bool,
    is_literal_true: bool,
    is_attacker_only: bool,
}

impl Default for IfTestInfo {
    fn default() -> Self {
        IfTestInfo {
            signin: CondPolarity::None,
            role: CondPolarity::None,
            is_bool_and: false,
            is_bool_or: false,
            is_literal_false: false,
            is_literal_true: false,
            is_attacker_only: false,
        }
    }
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
enum SigninLevel {
    Unguarded,
    Unread,
    Guarded,
}

impl SigninLevel {
    fn word(self) -> &'static str {
        match self {
            SigninLevel::Unguarded => "unguarded",
            SigninLevel::Unread => "unread",
            SigninLevel::Guarded => "guarded",
        }
    }
}

struct DeclModel {
    keys: ElevKeys,
    ident5_claimed: bool,
}

struct ImportBinding {
    module: String,
    imported: Option<String>,
}

struct DefInfo<'a> {
    id: String,
    path: &'a str,
    line: i64,
    end_line: i64,
    kind: &'a str,
    name: &'a str,
    opens: String,
}

struct ViewEntry<'a> {
    at: String,
    module: &'a str,
    index: i64,
    route_value: &'a str,
    is_cbv: bool,
    def_id: String,
    outer_decs: Vec<String>,
}

struct WriteScan {
    session_lines: Vec<i64>,
    orm_lines: Vec<i64>,
    helper_guarded_session_line: Option<i64>,
    helper_guarded_orm_line: Option<i64>,
    dynamic_session: bool,
    helper_unread: bool,
}

impl WriteScan {
    fn new() -> Self {
        WriteScan {
            session_lines: Vec::new(),
            orm_lines: Vec::new(),
            helper_guarded_session_line: None,
            helper_guarded_orm_line: None,
            dynamic_session: false,
            helper_unread: false,
        }
    }

    fn push_unique(slot: &mut Vec<i64>, line: i64) {
        if !slot.contains(&line) {
            slot.push(line);
        }
    }

    fn take_min(slot: &mut Option<i64>, line: i64) {
        *slot = Some(match *slot {
            Some(prev) => prev.min(line),
            None => line,
        });
    }

    fn earliest_session(&self) -> Option<i64> {
        let a = self.session_lines.iter().copied().min();
        match (a, self.helper_guarded_session_line) {
            (Some(x), Some(y)) => Some(x.min(y)),
            (Some(x), None) => Some(x),
            (None, Some(y)) => Some(y),
            (None, None) => None,
        }
    }

    fn earliest_orm(&self) -> Option<i64> {
        let a = self.orm_lines.iter().copied().min();
        match (a, self.helper_guarded_orm_line) {
            (Some(x), Some(y)) => Some(x.min(y)),
            (Some(x), None) => Some(x),
            (None, Some(y)) => Some(y),
            (None, None) => None,
        }
    }

    fn earliest_any(&self) -> Option<i64> {
        match (self.earliest_session(), self.earliest_orm()) {
            (Some(a), Some(b)) => Some(a.min(b)),
            (Some(a), None) => Some(a),
            (None, Some(b)) => Some(b),
            (None, None) => None,
        }
    }
}

struct Index<'a> {
    facts: &'a Facts<'a>,
    module_by_path: BTreeMap<&'a str, &'a str>,
    path_by_module: BTreeMap<&'a str, &'a str>,
    file_accepted: BTreeMap<&'a str, bool>,
    module_scope_by_path: BTreeMap<&'a str, String>,
    imports_by_path: BTreeMap<&'a str, BTreeMap<String, ImportBinding>>,
    defs_by_id: BTreeMap<String, DefInfo<'a>>,
    defs_by_scope_name: BTreeMap<(String, String), Vec<String>>,
    defs_by_scope: BTreeMap<String, Vec<String>>,
    stmts_by_def: BTreeMap<String, Vec<&'a Made>>,
    top_stmts_by_def: BTreeMap<String, Vec<&'a Made>>,
    stmts_by_owner_stmt: BTreeMap<(String, String), Vec<&'a Made>>,
    stmt_by_id: BTreeMap<String, &'a Made>,
    params_by_def: BTreeMap<String, Vec<&'a Made>>,
    calls_by_path: BTreeMap<&'a str, Vec<&'a Made>>,
    calls_by_stmt: BTreeMap<String, Vec<&'a Made>>,
    args_by_call: BTreeMap<String, Vec<&'a Made>>,
    refs_by_scope: BTreeMap<String, Vec<&'a Made>>,
    lits_by_id: BTreeMap<String, &'a Made>,
    lits_by_parent: BTreeMap<String, Vec<&'a Made>>,
    decs_by_def: BTreeMap<String, Vec<&'a Made>>,
    bases_by_class: BTreeMap<String, Vec<&'a Made>>,
    functions: BTreeMap<(&'a str, i64), (&'a Tree, NodeId)>,
    conditions: BTreeMap<(&'a str, i64, i64), (&'a Tree, NodeId)>,
    bindings_by_scope_name: BTreeMap<(String, String), Vec<&'a Made>>,
}

impl<'a> Index<'a> {
    fn build(facts: &'a Facts<'a>, py: &'a PyInput) -> Result<Index<'a>, Stop> {
        let mut idx = Index {
            facts,
            module_by_path: BTreeMap::new(),
            path_by_module: BTreeMap::new(),
            file_accepted: BTreeMap::new(),
            module_scope_by_path: BTreeMap::new(),
            imports_by_path: BTreeMap::new(),
            defs_by_id: BTreeMap::new(),
            defs_by_scope_name: BTreeMap::new(),
            defs_by_scope: BTreeMap::new(),
            stmts_by_def: BTreeMap::new(),
            top_stmts_by_def: BTreeMap::new(),
            stmts_by_owner_stmt: BTreeMap::new(),
            stmt_by_id: BTreeMap::new(),
            params_by_def: BTreeMap::new(),
            calls_by_path: BTreeMap::new(),
            calls_by_stmt: BTreeMap::new(),
            args_by_call: BTreeMap::new(),
            refs_by_scope: BTreeMap::new(),
            lits_by_id: BTreeMap::new(),
            lits_by_parent: BTreeMap::new(),
            decs_by_def: BTreeMap::new(),
            bases_by_class: BTreeMap::new(),
            functions: BTreeMap::new(),
            conditions: BTreeMap::new(),
            bindings_by_scope_name: BTreeMap::new(),
        };

        for o in facts.of("syn.file_outcome") {
            if let Some(p) = facts.s(o, "path")? {
                idx.file_accepted.insert(p, facts.s(o, "outcome")? == Some(ACCEPTED));
            }
        }
        for m in facts.of("pysyn.module_name") {
            if let (Some(p), Some(modn)) = (facts.s(m, "path")?, facts.s(m, "module")?) {
                idx.module_by_path.insert(p, modn);
                idx.path_by_module.entry(modn).or_insert(p);
            }
        }
        for sc in facts.of("syn.scope") {
            if let Some(p) = facts.s(sc, "path")? {
                if facts.s(sc, "scope_kind")? == Some("module") {
                    idx.module_scope_by_path.insert(p, facts.id(sc)?);
                }
            }
        }
        for imp in facts.of("syn.import") {
            let Some(p) = facts.s(imp, "path")? else { continue };
            let form = facts.s(imp, "form")?.unwrap_or("");
            let raw_mod = facts.s(imp, "module")?.unwrap_or("");
            let level = facts.i(imp, "level")?.unwrap_or(0);
            let cur_mod = idx.module_by_path.get(p).copied().unwrap_or("");
            let mod_with_dots = if level > 0 && !raw_mod.starts_with('.') {
                format!("{}{}", ".".repeat(level as usize), raw_mod)
            } else {
                raw_mod.to_string()
            };
            let resolved_mod = resolve_relative_module(cur_mod, &mod_with_dots);
            let entry = idx.imports_by_path.entry(p).or_default();
            match form {
                "from_import" | "from_import_as" | "from" | "from_as" => {
                    if let (Some(local), Some(imported)) = (facts.s(imp, "local")?, facts.s(imp, "imported")?) {
                        entry.insert(
                            local.to_string(),
                            ImportBinding {
                                module: resolved_mod,
                                imported: Some(imported.to_string()),
                            },
                        );
                    }
                }
                "import_as" => {
                    if let Some(local) = facts.s(imp, "local")? {
                        entry.insert(
                            local.to_string(),
                            ImportBinding {
                                module: resolved_mod,
                                imported: None,
                            },
                        );
                    }
                }
                "import" => {
                    if let Some(local) = facts.s(imp, "local")? {
                        // `import a.b.c` binds local name `a` to package `a` (not `a.b.c`),
                        // so `a.b.c.X` resolves to `a.b.c.X` without duplicating `.b.c`.
                        entry.insert(
                            local.to_string(),
                            ImportBinding {
                                module: local.to_string(),
                                imported: None,
                            },
                        );
                    }
                }
                _ => {}
            }
        }
        for d in facts.of("syn.definition") {
            if !matches!(d.status, Status::Known) {
                continue;
            }
            let (Some(p), Some(kind), Some(name)) = (
                facts.s(d, "path")?,
                facts.s(d, "definition_kind")?,
                facts.s(d, "name")?,
            ) else {
                continue;
            };
            let id = facts.id(d)?;
            let line = facts.i(d, "line")?.unwrap_or(0);
            let end_line = facts.i(d, "end_line")?.unwrap_or(line);
            let bound_in = facts.s(d, "bound_in")?.unwrap_or("").to_string();
            let opens = facts.s(d, "opens")?.unwrap_or("").to_string();
            idx.defs_by_scope_name
                .entry((bound_in.clone(), name.to_string()))
                .or_default()
                .push(id.clone());
            idx.defs_by_scope.entry(bound_in).or_default().push(id.clone());
            idx.defs_by_id.insert(
                id.clone(),
                DefInfo {
                    id,
                    path: p,
                    line,
                    end_line,
                    kind,
                    name,
                    opens,
                },
            );
        }
        for st in facts.of("syn.statement") {
            let sid = facts.id(st)?;
            idx.stmt_by_id.insert(sid.clone(), *st);
            if let Some(od) = facts.s(st, "owner_definition")? {
                idx.stmts_by_def.entry(od.to_string()).or_default().push(*st);
                if matches!(facts.v(st, "owner_statement")?, Value::Null) && facts.s(st, "body_field")? == Some("body") {
                    idx.top_stmts_by_def.entry(od.to_string()).or_default().push(*st);
                }
            }
            if let (Some(os), Some(bf)) = (facts.s(st, "owner_statement")?, facts.s(st, "body_field")?) {
                idx.stmts_by_owner_stmt
                    .entry((os.to_string(), bf.to_string()))
                    .or_default()
                    .push(*st);
            }
        }
        for list in idx.top_stmts_by_def.values_mut() {
            list.sort_by_key(|st| {
                (
                    facts.i(st, "index").ok().flatten().unwrap_or(0),
                    facts.i(st, "line").ok().flatten().unwrap_or(0),
                )
            });
        }
        for list in idx.stmts_by_owner_stmt.values_mut() {
            list.sort_by_key(|st| {
                (
                    facts.i(st, "index").ok().flatten().unwrap_or(0),
                    facts.i(st, "line").ok().flatten().unwrap_or(0),
                )
            });
        }
        for pr in facts.of("syn.parameter") {
            if let Some(did) = facts.s(pr, "definition")? {
                idx.params_by_def.entry(did.to_string()).or_default().push(*pr);
            }
        }
        for list in idx.params_by_def.values_mut() {
            list.sort_by_key(|pr| facts.i(pr, "index").ok().flatten().unwrap_or(0));
        }
        for c in facts.of("syn.call") {
            if let Some(p) = facts.s(c, "path")? {
                idx.calls_by_path.entry(p).or_default().push(*c);
            }
            if let Some(sid) = facts.s(c, "statement")? {
                idx.calls_by_stmt.entry(sid.to_string()).or_default().push(*c);
            }
        }
        for a in facts.of("syn.call_argument") {
            if let Some(cid) = facts.s(a, "call")? {
                idx.args_by_call.entry(cid.to_string()).or_default().push(*a);
            }
        }
        for r in facts.of("syn.reference") {
            if let Some(sc) = facts.s(r, "scope")? {
                idx.refs_by_scope.entry(sc.to_string()).or_default().push(*r);
            }
        }
        for l in facts.of("syn.literal") {
            let lid = facts.id(l)?;
            idx.lits_by_id.insert(lid, *l);
            if let Some(par) = facts.s(l, "parent")? {
                idx.lits_by_parent.entry(par.to_string()).or_default().push(*l);
            }
        }
        for dec in facts.of("syn.decorator") {
            if let Some(did) = facts.s(dec, "definition")? {
                idx.decs_by_def.entry(did.to_string()).or_default().push(*dec);
            }
        }
        for cb in facts.of("syn.class_base") {
            if let Some(cid) = facts.s(cb, "class")? {
                idx.bases_by_class.entry(cid.to_string()).or_default().push(*cb);
            }
        }
        for (path, tid) in py.loaded.view.trees.iter() {
            if idx.file_accepted.get(path.as_str()) != Some(&true) {
                continue;
            }
            let Some(tree) = py.loaded.arenas.get(tid) else { continue };
            for n in tree.walk(NodeId(0)) {
                match tree.ty(n) {
                    "If" => {
                        if let (Some([line, col, _, _]), Some(test)) = (tree.pos(n), tree.node(n, "test")) {
                            idx.conditions.insert((path, line, col), (tree, test));
                        }
                    }
                    "FunctionDef" | "AsyncFunctionDef" => {
                        idx.functions.insert((path, tree.line(n)), (tree, n));
                    }
                    _ => {}
                }
            }
        }
        for b in facts.of("syn.binding") {
            if let (Some(sc), Some(name)) = (facts.s(b, "scope")?, facts.s(b, "name")?) {
                idx.bindings_by_scope_name
                    .entry((sc.to_string(), name.to_string()))
                    .or_default()
                    .push(*b);
            }
        }
        Ok(idx)
    }

    fn resolve_symbol(&self, path: &str, dotted: &str) -> String {
        let mut parts = dotted.split('.');
        let Some(head) = parts.next() else {
            return dotted.to_string();
        };
        let rest: Vec<&str> = parts.collect();
        if let Some(imps) = self.imports_by_path.get(path) {
            if let Some(ib) = imps.get(head) {
                let mut base = if let Some(ref imp_name) = ib.imported {
                    if ib.module.is_empty() {
                        imp_name.clone()
                    } else {
                        format!("{}.{imp_name}", ib.module)
                    }
                } else {
                    ib.module.clone()
                };
                for seg in rest {
                    if !base.is_empty() {
                        base.push('.');
                    }
                    base.push_str(seg);
                }
                return base;
            }
        }
        if let Some(modn) = self.module_by_path.get(path) {
            if let Some(mscope) = self.module_scope_by_path.get(path) {
                if self.defs_by_scope_name.contains_key(&(mscope.clone(), head.to_string())) {
                    return format!("{modn}.{dotted}");
                }
            }
        }
        dotted.to_string()
    }

    fn find_repo_def(&self, qualified: &str, want_kind: Option<&str>) -> Option<&DefInfo<'a>> {
        if let Some((mod_part, name_part)) = qualified.rsplit_once('.') {
            if let Some(p) = self.path_by_module.get(mod_part) {
                if let Some(mscope) = self.module_scope_by_path.get(p) {
                    if let Some(ids) = self.defs_by_scope_name.get(&(mscope.clone(), name_part.to_string())) {
                        for id in ids {
                            if let Some(di) = self.defs_by_id.get(id) {
                                if want_kind.is_none_or(|k| di.kind == k) {
                                    return Some(di);
                                }
                            }
                        }
                    }
                }
            }
        }
        None
    }

    fn find_local_def(&self, path: &str, name: &str, want_kind: Option<&str>) -> Option<&DefInfo<'a>> {
        let mscope = self.module_scope_by_path.get(path)?;
        let ids = self.defs_by_scope_name.get(&(mscope.clone(), name.to_string()))?;
        for id in ids {
            if let Some(di) = self.defs_by_id.get(id) {
                if want_kind.is_none_or(|k| di.kind == k) {
                    return Some(di);
                }
            }
        }
        None
    }

    fn resolve_def_from_expr(&self, path: &str, dotted: &str, want_kind: Option<&str>) -> Option<&DefInfo<'a>> {
        if !dotted.contains('.') {
            if let Some(di) = self.find_local_def(path, dotted, want_kind) {
                return Some(di);
            }
        }
        let qual = self.resolve_symbol(path, dotted);
        self.find_repo_def(&qual, want_kind)
    }

    fn call_args_sorted(&self, call_id: &str) -> Result<Vec<&'a Made>, Stop> {
        let mut args = self.args_by_call.get(call_id).cloned().unwrap_or_default();
        args.sort_by_key(|a| self.facts.i(a, "position").ok().flatten().unwrap_or(999));
        Ok(args)
    }

    fn arg_str_literal(&self, arg: &Made) -> Result<Option<&'a str>, Stop> {
        if self.facts.s(arg, "form")? != Some("literal") {
            return Ok(None);
        }
        let Some(lid) = self.facts.s(arg, "literal")? else { return Ok(None) };
        let Some(lit) = self.lits_by_id.get(lid) else { return Ok(None) };
        if self.facts.s(lit, "literal_type")? == Some("str") {
            return self.facts.s(lit, "value_str");
        }
        Ok(None)
    }

    fn arg_nonempty_str_or_list(&self, arg: &Made) -> Result<bool, Stop> {
        if !matches!(self.facts.s(arg, "form")?, Some("literal") | Some("container_literal")) {
            return Ok(false);
        }
        let Some(lid) = self.facts.s(arg, "literal")? else { return Ok(false) };
        let Some(lit) = self.lits_by_id.get(lid) else { return Ok(false) };
        match self.facts.s(lit, "literal_type")? {
            Some("str") => Ok(self.facts.s(lit, "value_str")?.is_some_and(|s| !s.is_empty())),
            Some("list") | Some("tuple") => {
                let kids = self.lits_by_parent.get(lid).cloned().unwrap_or_default();
                if kids.is_empty() {
                    return Ok(false);
                }
                for k in kids {
                    if self.facts.s(k, "literal_type")? == Some("str")
                        && self.facts.s(k, "value_str")?.is_some_and(|s| !s.is_empty())
                    {
                        return Ok(true);
                    }
                }
                Ok(false)
            }
            _ => Ok(false),
        }
    }

    fn class_methods(&self, class_def: &DefInfo<'a>) -> Vec<&DefInfo<'a>> {
        let mut out = Vec::new();
        if let Some(ids) = self.defs_by_scope.get(&class_def.opens) {
            for id in ids {
                if let Some(di) = self.defs_by_id.get(id) {
                    if di.kind == "function" {
                        out.push(di);
                    }
                }
            }
        }
        out
    }

    fn class_method(&self, class_def: &DefInfo<'a>, name: &str) -> Option<&DefInfo<'a>> {
        let ids = self.defs_by_scope_name.get(&(class_def.opens.clone(), name.to_string()))?;
        ids.iter().filter_map(|id| self.defs_by_id.get(id)).filter(|d| d.kind == "function").max_by_key(|d| d.line)
    }

    fn class_attr_nonempty_str_or_list(&self, class_def: &DefInfo<'a>, attr_name: &str) -> Result<bool, Stop> {
        let Some(bs) = self.bindings_by_scope_name.get(&(class_def.opens.clone(), attr_name.to_string())) else {
            return Ok(false);
        };
        for b in bs {
            let Some(sid) = self.facts.s(b, "statement")? else { continue };
            let Some(st) = self.stmt_by_id.get(sid) else { continue };
            let Some(lit) = super::statement_value(self.facts, st)? else { continue };
            match self.facts.s(lit, "literal_type")? {
                Some("str") => {
                    if self.facts.s(lit, "value_str")?.is_some_and(|s| !s.is_empty()) {
                        return Ok(true);
                    }
                }
                Some("list") | Some("tuple") => {
                    let lid = self.facts.id(lit)?;
                    if let Some(kids) = self.lits_by_parent.get(&lid) {
                        for k in kids {
                            if self.facts.s(k, "literal_type")? == Some("str")
                                && self.facts.s(k, "value_str")?.is_some_and(|s| !s.is_empty())
                            {
                                return Ok(true);
                            }
                        }
                    }
                }
                _ => {}
            }
        }
        Ok(false)
    }

    /// Python C3 merge over local classes and named stock bases. If there is no consistent
    /// bounded order, the URL listing stays open; no handler from a partial order is credited.
    fn collect_cbv_mro<'b>(&'b self, cls: &'b DefInfo<'a>) -> Result<Option<(Vec<&'b DefInfo<'a>>, Vec<(String, bool)>)>, Stop> {
        let mut budget = 128;
        let Some(order) = self.linearize_class(cls, &mut BTreeSet::new(), &mut budget)? else { return Ok(None) };
        let classes = order.iter().filter_map(|(id, local)| {
            if *local { self.defs_by_id.get(id) } else { None }
        }).collect();
        Ok(Some((classes, order)))
    }

    fn linearize_class(&self, cls: &DefInfo, stack: &mut BTreeSet<String>, budget: &mut usize)
        -> Result<Option<Vec<(String, bool)>>, Stop> {
        if *budget == 0 || !stack.insert(cls.id.clone()) { return Ok(None); }
        *budget -= 1;
        let mut bases = self.bases_by_class.get(&cls.id).cloned().unwrap_or_default();
        bases.sort_by_key(|b| self.facts.i(b, "index").ok().flatten().unwrap_or(i64::MAX));
        let mut sequences = Vec::new();
        let mut direct = Vec::new();
        for base in bases {
            if self.facts.b(base, "is_keyword")? == Some(true) { return Ok(None); }
            let Some(name) = self.facts.s(base, "dotted")? else { return Ok(None) };
            let chain = if let Some(local) = self.resolve_def_from_expr(cls.path, name, Some("class")) {
                let Some(chain) = self.linearize_class(local, stack, budget)? else { return Ok(None) };
                chain
            } else {
                vec![(self.resolve_symbol(cls.path, name), false)]
            };
            if direct.contains(&chain[0]) { return Ok(None); }
            direct.push(chain[0].clone());
            sequences.push(chain);
        }
        stack.remove(&cls.id);
        sequences.push(direct);
        let mut order = vec![(cls.id.clone(), true)];
        while sequences.iter().any(|s| !s.is_empty()) {
            let candidate = sequences.iter().filter_map(|s| s.first()).find(|head| {
                sequences.iter().all(|s| !s.iter().skip(1).any(|tail| tail == *head))
            }).cloned();
            let Some(candidate) = candidate else { return Ok(None) };
            for s in &mut sequences {
                if s.first() == Some(&candidate) { s.remove(0); }
            }
            order.push(candidate);
        }
        Ok(Some(order))
    }

}

fn resolve_relative_module(cur_mod: &str, raw_mod: &str) -> String {
    if !raw_mod.starts_with('.') {
        return raw_mod.to_string();
    }
    let dots = raw_mod.bytes().take_while(|b| *b == b'.').count();
    let tail = &raw_mod[dots..];
    let mut parts: Vec<&str> = cur_mod.split('.').collect();
    if parts.len() >= dots {
        parts.truncate(parts.len() - dots);
    } else {
        parts.clear();
    }
    if !tail.is_empty() {
        parts.push(tail);
    }
    parts.join(".")
}

fn parse_decl_model(p: &PyInput) -> DeclModel {
    parse_decl_bytes(&p.declaration)
}

fn parse_decl_bytes(bytes: &[u8]) -> DeclModel {
    let decl = match json::parse_unique(bytes) {
        Ok(Value::Obj(m)) => m,
        _ => return DeclModel { keys: ElevKeys::Empty, ident5_claimed: false },
    };
    let mut ident5_claimed = false;
    if let Some(Value::Arr(claims)) = json::get(&decl, "claims") {
        for c in claims {
            if c.as_str() == Some("IDENT-5") {
                ident5_claimed = true;
            }
        }
    }
    let mut keys: BTreeSet<String> = BTreeSet::new();
    let mut saw_malformed = false;

    let mut read_key_arr = |v: &Value| {
        match v {
            Value::Arr(arr) => {
                for item in arr {
                    match item.as_str() {
                        Some(k) if !k.is_empty() => {
                            keys.insert(k.to_string());
                        }
                        _ => saw_malformed = true,
                    }
                }
            }
            Value::Null => {}
            _ => saw_malformed = true,
        }
    };

    if let Some(top_ek) = json::get(&decl, "elevation_keys") {
        read_key_arr(top_ek);
    }
    if let Some(Value::Arr(creds)) = json::get(&decl, "credentials") {
        for cred in creds {
            if let Value::Obj(m) = cred {
                if let Some(ek) = json::get(m, "elevation_keys") {
                    read_key_arr(ek);
                }
            }
        }
    }
    let key_state = if saw_malformed {
        ElevKeys::Malformed
    } else if keys.is_empty() {
        ElevKeys::Empty
    } else {
        ElevKeys::Keys(keys)
    };
    DeclModel { keys: key_state, ident5_claimed }
}

fn load_stock_middleware(p: &PyInput, rel: Option<&str>) -> Option<BTreeSet<String>> {
    let bytes = p.tables.get(derived_read::STOCK_TABLE)?;
    let Ok(Value::Obj(table)) = json::parse_unique(bytes) else { return None };
    if let Some(r) = rel {
        let Some(Value::Arr(rels)) = json::get(&table, "releases") else { return None };
        if !rels.iter().any(|x| x.as_str() == Some(r)) {
            return None;
        }
    }
    let Some(Value::Arr(rows)) = json::get(&table, "rows") else { return None };
    let mut out = BTreeSet::new();
    for row in rows {
        let Value::Obj(m) = row else { continue };
        if let Some(cls) = json::get(m, "class").and_then(Value::as_str) {
            out.insert(cls.to_string());
        }
    }
    Some(out)
}

fn check_middleware(
    facts: &Facts,
    p: &PyInput,
    settings_module: &str,
    rel: Option<&str>,
) -> Result<&'static str, Stop> {
    // Check if settings_binding exists for MIDDLEWARE
    let mut mw_binding: Option<&Made> = None;
    let mut mw_twice = false;
    let mut settings_path: Option<&str> = None;
    for b in facts.of("django.settings_binding") {
        if facts.s(b, "settings_module")? != Some(settings_module) {
            continue;
        }
        settings_path = facts.s(b, "path")?;
        if facts.s(b, "name")? == Some("MIDDLEWARE") {
            if mw_binding.is_some() {
                mw_twice = true;
            }
            mw_binding = Some(*b);
        }
    }
    if mw_twice {
        return Ok("not_read");
    }
    // Check for settings_value_unread or middleware_unread gaps
    let gk = super::gap_kind(facts.kinds)?;
    for g in facts.of(gk) {
        let c = facts.s(g, "construct")?;
        if c == Some("django.middleware_unread") {
            return Ok("not_read");
        }
        if c == Some("django.settings_value_unread") && facts.s(g, "withholds_name")? == Some("MIDDLEWARE") {
            return Ok("not_read");
        }
    }
    if let Some(sp) = settings_path {
        if let Some(sc) = super::module_scope(facts, sp)? {
            if super::settings_binding::star_import(facts, sp, &sc)?
                || super::namespace_written(facts, sp, &sc)?
                || super::module_dunder_bound(facts, sp, &sc)?
            {
                return Ok("not_read");
            }
        }
    }
    let Some(b) = mw_binding else {
        return Ok("unbound");
    };
    if b.status != Status::Known {
        return Ok("not_read");
    }
    let form = facts.s(b, "form")?;
    if !matches!(form, Some("list") | Some("tuple")) {
        return Ok("not_read");
    }
    let Some(n) = facts.i(b, "items")? else {
        return Ok("not_read");
    };
    let mut by_idx: BTreeMap<i64, Vec<&Made>> = BTreeMap::new();
    for it in facts.of("django.settings_item") {
        if facts.s(it, "settings_module")? == Some(settings_module) && facts.s(it, "name")? == Some("MIDDLEWARE") {
            if let Some(i) = facts.i(it, "index")? {
                by_idx.entry(i).or_default().push(*it);
            }
        }
    }
    if by_idx.len() as i64 != n {
        return Ok("not_read");
    }
    let mut items: Vec<&str> = Vec::new();
    for i in 0..n {
        let Some([it]) = by_idx.get(&i).map(Vec::as_slice) else {
            return Ok("not_read");
        };
        if it.status != Status::Known || facts.s(it, "value_form")? != Some("str") {
            return Ok("not_read");
        }
        let Some(sv) = facts.s(it, "value_str")? else {
            return Ok("not_read");
        };
        items.push(sv);
    }
    let Some(stock) = load_stock_middleware(p, rel) else {
        return Ok("not_read");
    };
    for it in &items {
        if !stock.contains(*it) {
            return Ok("not_stock");
        }
    }
    let sess_pos = items.iter().position(|x| *x == SESSION_MIDDLEWARE);
    let auth_pos = items.iter().position(|x| *x == AUTH_MIDDLEWARE);
    match (sess_pos, auth_pos) {
        (Some(sp), Some(ap)) if sp < ap => Ok("ready"),
        _ => Ok("signin_absent"),
    }
}

/// Produce one concrete path for the stock segment converters used by the bounded root
/// reader. A sample establishes reach only after every earlier entry is known to miss it.
fn converter_sample(pattern: &str) -> Option<String> {
    let mut names = BTreeSet::new();
    let mut parts = Vec::new();
    for segment in pattern.split('/') {
        if super::route_order::literal(segment) {
            parts.push(segment);
            continue;
        }
        let spec = segment.strip_prefix('<')?.strip_suffix('>')?;
        let (kind, name) = spec.split_once(':').unwrap_or(("str", spec));
        if !name.as_bytes().first().is_some_and(|c| c.is_ascii_alphabetic() || *c == b'_')
            || !name.bytes().all(|c| c.is_ascii_alphanumeric() || c == b'_') || !names.insert(name) {
            return None;
        }
        parts.push(match kind {
            "int" => "1",
            "str" | "slug" => "sample",
            _ => return None,
        });
    }
    if names.is_empty() || pattern.starts_with('/') { return None; }
    Some(parts.join("/"))
}

fn direct_converter_reached(idx: &Index, module: &str, index: usize, pattern: &str) -> Result<bool, Stop> {
    let Some(sample) = converter_sample(pattern) else { return Ok(false) };
    let f = idx.facts;
    let mut roots = Vec::new();
    for &b in f.of(super::settings_binding::KIND) {
        if f.s(b, "name")? == Some(urls_read::ROOT_URLCONF) {
            if b.status != Status::Known || f.s(b, "form")? != Some("str") { return Ok(false); }
            roots.push(f.s(b, "value_str")?);
        }
    }
    if roots.as_slice() != [Some(module)] { return Ok(false); }
    // Django permits rebinding a converter name. Only use the stock pattern when the
    // application did not install one with register_converter.
    for (&path, calls) in &idx.calls_by_path {
        for &call in calls {
            if let Some(name) = f.s(call, "dotted")? {
                if idx.resolve_symbol(path, name) == "django.urls.register_converter" { return Ok(false); }
            }
        }
    }
    let mut earlier = BTreeSet::new();
    for &entry in f.of(super::url_entry::KIND) {
        if f.s(entry, "module")? != Some(module) { continue; }
        let Some(i) = f.i(entry, "index")?.and_then(|i| usize::try_from(i).ok()) else {return Ok(false)};
        if i >= index { continue; }
        let Some(route) = f.s(entry, "route_value")? else {return Ok(false)};
        if entry.status != Status::Known || f.s(entry, "constructor")? != Some("path")
            || !super::route_order::literal(route) || !earlier.insert(i) { return Ok(false); }
        match f.s(entry, "target")? {
            Some("view") if route != sample => {}
            Some("include") if !sample.starts_with(route) => {}
            _ => return Ok(false),
        }
    }
    Ok(earlier.len() == index)
}

/// Resolve every `django.url_entry` (`target == "view"`) to either an FBV (`django.view_ref`)
/// or an in-repo CBV (`<Class>.as_view(...)`, optionally wrapped in a call like `login_required(Class.as_view())`).
fn collect_view_entries<'a>(idx: &Index<'a>, p: &PyInput) -> Result<(Vec<ViewEntry<'a>>, bool), Stop> {
    let facts = idx.facts;
    // Check hard URL-walk gaps (excluding django.view_unresolved which we check per-entry for CBVs!)
    let gk = super::gap_kind(facts.kinds)?;
    let mut walk_gap = false;
    for g in facts.of(gk) {
        if matches!(
            facts.s(g, "withholds_kind")?,
            Some("django.urlconf_list") | Some("django.url_entry") | Some("django.include_edge")
        ) {
            walk_gap = true;
        }
    }
    if facts.of("django.urlconf_list").is_empty() {
        walk_gap = true;
    }

    let mut fbv_map: BTreeMap<(&str, i64), &Made> = BTreeMap::new();
    for vr in facts.of("django.view_ref") {
        if facts.s(vr, "view_kind")? == Some("class_def") { continue; }
        if let (Some(m), Some(i)) = (facts.s(vr, "module")?, facts.i(vr, "index")?) {
            fbv_map.insert((m, i), *vr);
        }
    }

    let dispatch = super::route_order::effective(facts)?;
    let mut entries: Vec<ViewEntry<'a>> = Vec::new();
    for en in facts.of("django.url_entry") {
        if facts.s(en, "target")? != Some("view") {
            continue;
        }
        let (Some(m), Some(index), Some(entry_path), Some(route_value)) = (
            facts.s(en, "module")?,
            facts.i(en, "index")?,
            facts.s(en, "path")?,
            facts.s(en, "route_value")?,
        ) else {
            walk_gap = true;
            continue;
        };
        let ordinal = usize::try_from(index).map_err(|_| Stop)?;
        match dispatch.get(&(m, ordinal)) {
            Some(super::route_order::Dispatch::Reached) => {}
            Some(super::route_order::Dispatch::Shadowed) => continue,
            Some(super::route_order::Dispatch::Unread)
                if en.status == Status::Known && facts.s(en, "constructor")? == Some("path")
                    && direct_converter_reached(idx, m, ordinal, route_value)? => {}
            _ => { walk_gap = true; continue; }
        }
        let at = format!("{m}:{index}:{route_value}");
        if let Some(vr) = fbv_map.get(&(m, index)) {
            if let (Some(def_id), Some(def_path)) = (facts.s(vr, "definition")?, facts.s(vr, "def_path")?) {
                if idx.file_accepted.get(def_path).copied() == Some(true) && idx.defs_by_id.contains_key(def_id) {
                    if super::route_order::literal(route_value)
                        && !super::route_order::takes_request_alone(facts, def_id)? {
                        // A literal URL dispatch cannot enter this writer with only the request.
                        walk_gap = true;
                        continue;
                    }
                    entries.push(ViewEntry {
                        at,
                        module: m,
                        index,
                        route_value,
                        is_cbv: false,
                        def_id: def_id.to_string(),
                        outer_decs: Vec::new(),
                    });
                    continue;
                }
            }
            walk_gap = true;
            continue;
        }

        // Not in view_ref -> try CBV `<Class>.as_view(...)` or `dec(<Class>.as_view(...))`
        let Some(scope) = idx.module_scope_by_path.get(entry_path) else {
            walk_gap = true;
            continue;
        };
        let Ok(list) = urls_read::read_list(facts, entry_path, scope)? else {
            walk_gap = true;
            continue;
        };
        let Some(item) = list.items.get(index as usize) else {
            walk_gap = true;
            continue;
        };
        let Ok(e) = urls_read::read_entry(facts, p, entry_path, scope, item)? else {
            walk_gap = true;
            continue;
        };
        if let Some((cls, outer_decs)) = resolve_cbv_arg(idx, entry_path, e.arg1, 0)? {
            if idx.file_accepted.get(cls.path).copied() == Some(true) && idx.collect_cbv_mro(cls)?.is_some() {
                entries.push(ViewEntry {
                    at,
                    module: m,
                    index,
                    route_value,
                    is_cbv: true,
                    def_id: cls.id.clone(),
                    outer_decs,
                });
                continue;
            }
        }
        walk_gap = true;
    }

    entries.sort_by(|a, b| (a.module, a.index, a.route_value).cmp(&(b.module, b.index, b.route_value)));
    Ok((entries, walk_gap))
}

fn resolve_cbv_arg<'a, 'b>(
    idx: &'b Index<'a>,
    path: &str,
    arg: &Made,
    depth: usize,
) -> Result<Option<(&'b DefInfo<'a>, Vec<String>)>, Stop> {
    if depth > 4 || idx.facts.s(arg, "form")? != Some("call") {
        return Ok(None);
    }
    let Some(an) = idx.facts.i(arg, "node")? else { return Ok(None) };
    let Some(call) = idx.facts.one_at("syn.call", path, an)? else { return Ok(None) };
    let attr = idx.facts.s(call, "attr")?;
    let last = idx.facts.s(call, "last")?;
    if attr == Some("as_view") || last == Some("as_view") {
        if let Some(recv) = idx.facts.s(call, "receiver")? {
            if let Some(cls) = idx.resolve_def_from_expr(path, recv, Some("class")) {
                return Ok(Some((cls, Vec::new())));
            }
        }
        if let Some(dotted) = idx.facts.s(call, "dotted")? {
            if let Some(recv) = dotted.strip_suffix(".as_view") {
                if let Some(cls) = idx.resolve_def_from_expr(path, recv, Some("class")) {
                    return Ok(Some((cls, Vec::new())));
                }
            }
        }
        return Ok(None);
    }
    // Check wrapper call like `login_required(SudoView.as_view())`
    if let Some(dotted) = idx.facts.s(call, "dotted")? {
        let qual = idx.resolve_symbol(path, dotted);
        let cid = idx.facts.id(call)?;
        let args = idx.call_args_sorted(&cid)?;
        if let Some(first_arg) = args.first() {
            if let Some((cls, mut outer)) = resolve_cbv_arg(idx, path, first_arg, depth + 1)? {
                outer.push(qual);
                return Ok(Some((cls, outer)));
            }
        }
    }
    Ok(None)
}

fn is_session_receiver(recv: &str, aliases: &BTreeSet<String>) -> bool {
    recv == "session"
        || recv.ends_with(".session")
        || aliases.contains(recv)
}

fn is_role_attr(name: &str) -> bool {
    ROLE_ATTRS.contains(&name)
}

fn is_role_collection_receiver(recv: &str) -> bool {
    let last = recv.rsplit('.').next().unwrap_or(recv);
    ROLE_COLLECTIONS.contains(&last)
}

fn is_django_attacker_request(dotted: &str) -> bool {
    const PREFIXES: [&str; 14] = [
        "request.GET",
        "request.POST",
        "request.headers",
        "request.COOKIES",
        "request.META",
        "request.body",
        "request.FILES",
        "self.request.GET",
        "self.request.POST",
        "self.request.headers",
        "self.request.COOKIES",
        "self.request.META",
        "self.request.body",
        "self.request.FILES",
    ];
    PREFIXES.iter().any(|p| dotted == *p || dotted.starts_with(&format!("{p}.")))
}

fn stmt_calls_name(idx: &Index, sid: &str, target_name: Option<&str>) -> Result<bool, Stop> {
    let Some(tn) = target_name else { return Ok(false) };
    if let Some(calls) = idx.calls_by_stmt.get(sid) {
        for c in calls {
            if idx.facts.s(c, "dotted")? == Some(tn) {
                return Ok(true);
            }
        }
    }
    Ok(false)
}

/// Whether a sequence of statements unconditionally terminates execution (`Return` not calling
/// `wrapped_param`, `Raise`, or an `If` whose BOTH `body` and `orelse` unconditionally terminate).
fn branch_terminates(idx: &Index, stmts: &[&Made], wrapped_param: Option<&str>, depth: usize) -> Result<bool, Stop> {
    if depth == 0 {
        return Ok(false);
    }
    for st in stmts {
        let sid = idx.facts.id(st)?;
        match idx.facts.s(st, "statement_class")? {
            Some("Raise") => return Ok(true),
            Some("Return") => {
                if !stmt_calls_name(idx, &sid, wrapped_param)? {
                    return Ok(true);
                }
            }
            Some("If") => {
                let body = idx.stmts_by_owner_stmt.get(&(sid.clone(), "body".to_string())).cloned().unwrap_or_default();
                let orelse = idx.stmts_by_owner_stmt.get(&(sid.clone(), "orelse".to_string())).cloned().unwrap_or_default();
                if !body.is_empty()
                    && !orelse.is_empty()
                    && branch_terminates(idx, &body, wrapped_param, depth - 1)?
                    && branch_terminates(idx, &orelse, wrapped_param, depth - 1)?
                {
                    return Ok(true);
                }
            }
            _ => {}
        }
    }
    Ok(false)
}

fn stmts_ever_call_name(idx: &Index, stmts: &[&Made], target_name: &str, depth: usize) -> Result<bool, Stop> {
    if depth == 0 {
        return Ok(true);
    }
    for st in stmts {
        let sid = idx.facts.id(st)?;
        if stmt_calls_name(idx, &sid, Some(target_name))? {
            return Ok(true);
        }
        for field in ["body", "orelse", "handlers", "finalbody"] {
            if let Some(kids) = idx.stmts_by_owner_stmt.get(&(sid.clone(), field.to_string())) {
                if stmts_ever_call_name(idx, kids, target_name, depth - 1)? {
                    return Ok(true);
                }
            }
        }
    }
    Ok(false)
}

/// Compute dead-code line filters for `def`:
/// - `dead_after`: end line of earliest top-level statement that unconditionally terminates (`Return`/`Raise`/both-branch `If`);
/// - `dead_spans`: body line ranges of top-level `if False:` blocks.
fn dead_line_filter_dj(idx: &Index, def: &DefInfo) -> Result<(Option<i64>, Vec<(i64, i64)>), Stop> {
    let mut dead_after: Option<i64> = None;
    let mut dead_spans: Vec<(i64, i64)> = Vec::new();
    let Some(top) = idx.top_stmts_by_def.get(&def.id) else {
        return Ok((None, Vec::new()));
    };
    for st in top {
        let sid = idx.facts.id(st)?;
        if idx.facts.s(st, "statement_class")? == Some("If") {
            let info = classify_if_test_dj(idx, def, st, None)?;
            if info.is_literal_true || info.is_literal_false {
                let field = if info.is_literal_true { "orelse" } else { "body" };
                if let Some(body) = idx.stmts_by_owner_stmt.get(&(sid.clone(), field.to_string())) {
                    let lo = body.iter().filter_map(|b| idx.facts.i(b, "line").ok().flatten()).min();
                    let hi = body.iter().filter_map(|b| idx.facts.i(b, "end_line").ok().flatten()).max();
                    if let (Some(a), Some(b)) = (lo, hi) {
                        dead_spans.push((a, b));
                    }
                }
                if info.is_literal_true {
                    if let Some(body) = idx.stmts_by_owner_stmt.get(&(sid.clone(), "body".to_string())) {
                        if branch_terminates(idx, body, None, 4)? {
                            dead_after = idx.facts.i(st, "end_line")?;
                            break;
                        }
                    }
                }
            }
        }
        if branch_terminates(idx, &[*st], None, 4)? {
            dead_after = idx.facts.i(st, "end_line")?.or(idx.facts.i(st, "line")?);
            break;
        }
    }
    Ok((dead_after, dead_spans))
}

fn is_dead_line(line: i64, dead_after: Option<i64>, dead_spans: &[(i64, i64)]) -> bool {
    dead_after.is_some_and(|dl| line > dl) || dead_spans.iter().any(|(a, b)| line >= *a && line <= *b)
}

/// Collect local names aliased to `request.session` or `self.request.session` inside a function scope.
fn session_aliases(idx: &Index, def: &DefInfo) -> Result<BTreeSet<String>, Stop> {
    let mut aliases = BTreeSet::new();
    let Some(stmts) = idx.stmts_by_def.get(&def.id) else {
        return Ok(aliases);
    };
    let mut stmt_ids: BTreeSet<String> = BTreeSet::new();
    for st in stmts {
        if matches!(idx.facts.s(st, "statement_class")?, Some("Assign") | Some("AnnAssign")) {
            stmt_ids.insert(idx.facts.id(st)?);
        }
    }
    if stmt_ids.is_empty() {
        return Ok(aliases);
    }
    for b in idx.facts.of("syn.binding") {
        if idx.facts.s(b, "scope")? != Some(def.opens.as_str()) {
            continue;
        }
        let Some(sid) = idx.facts.s(b, "statement")? else { continue };
        if !stmt_ids.contains(sid) {
            continue;
        }
        let Some(bname) = idx.facts.s(b, "name")? else { continue };
        let Some(st) = idx.stmt_by_id.get(sid) else { continue };
        let st_line = idx.facts.i(st, "line")?.unwrap_or(-1);
        if let Some(refs) = idx.refs_by_scope.get(&def.opens) {
            for r in refs {
                if idx.facts.i(r, "line")? == Some(st_line) && idx.facts.s(r, "context")? == Some("load") {
                    if let Some(d) = idx.facts.s(r, "dotted")? {
                        if d == "request.session" || d == "self.request.session" || d.ends_with(".session") {
                            aliases.insert(bname.to_string());
                        }
                    }
                }
            }
        }
    }
    Ok(aliases)
}

/// Scan a function/method body (and resolved in-repo helpers up to depth 8, cycle-safe) for
/// live session elevation writes, dynamic session writes, and Django ORM privilege writes.
/// Dead writes (after unconditional `return`/`raise` or inside `if False:`) are dropped, and
/// helper-internal guards are isolated to the helper's own writes (never leaking to caller writes).
fn scan_function_writes(
    idx: &Index,
    def: &DefInfo,
    class_ctx: Option<&DefInfo>,
    elev_keys: &BTreeSet<String>,
    depth: usize,
    visited: &mut BTreeSet<String>,
    out: &mut WriteScan,
) -> Result<(), Stop> {
    if depth > 8 || !visited.insert(def.id.clone()) {
        return Ok(());
    }
    let aliases = session_aliases(idx, def)?;
    let (dead_after, dead_spans) = dead_line_filter_dj(idx, def)?;

    // 1. Subscript stores (session[k] = ...) and attribute stores (user.is_superuser = ...)
    if let Some(refs) = idx.refs_by_scope.get(&def.opens) {
        for r in refs {
            if idx.facts.s(r, "context")? != Some("store") {
                continue;
            }
            let rline = idx.facts.i(r, "line")?.unwrap_or(def.line);
            if is_dead_line(rline, dead_after, &dead_spans) {
                continue;
            }
            let form = idx.facts.s(r, "form")?.unwrap_or("");
            if form == "subscript_on_chain" {
                let target = idx.facts.s(r, "dotted")?.unwrap_or("");
                if is_session_receiver(target, &aliases) {
                    match idx.facts.s(r, "key_str")? {
                        Some(k) => {
                            if elev_keys.contains(k) {
                                WriteScan::push_unique(&mut out.session_lines, rline);
                            }
                        }
                        None => {
                            out.dynamic_session = true;
                        }
                    }
                }
            } else if matches!(form, "attribute_chain" | "other_root") {
                let last = idx.facts.s(r, "last")?.unwrap_or("");
                let recv = idx.facts.s(r, "receiver")?.unwrap_or("");
                if is_role_attr(last) && recv != "self" {
                    WriteScan::push_unique(&mut out.orm_lines, rline);
                }
            }
        }
    }

    // 2. Calls inside this function's scope: session.setdefault/update/__setitem__, ORM groups.add/set,
    //    setattr(user, "is_superuser", ...), and in-repo helper calls.
    if let Some(calls) = idx.calls_by_path.get(def.path) {
        for c in calls {
            if idx.facts.s(c, "scope")? != Some(def.opens.as_str()) {
                continue;
            }
            let cline = idx.facts.i(c, "line")?.unwrap_or(def.line);
            if is_dead_line(cline, dead_after, &dead_spans) {
                continue;
            }
            let cid = idx.facts.id(c)?;
            let args = idx.call_args_sorted(&cid)?;
            let attr = idx.facts.s(c, "attr")?.unwrap_or("");
            let recv = idx.facts.s(c, "receiver")?.unwrap_or("");
            let dotted = idx.facts.s(c, "dotted")?.unwrap_or("");

            // 2a. session.setdefault(k, ...) / session.__setitem__(k, ...)
            if is_session_receiver(recv, &aliases) && matches!(attr, "setdefault" | "__setitem__") {
                if let Some(a0) = args.iter().find(|a| idx.facts.i(a, "position").ok().flatten() == Some(0)) {
                    match idx.arg_str_literal(a0)? {
                        Some(k) => {
                            if elev_keys.contains(k) {
                                WriteScan::push_unique(&mut out.session_lines, cline);
                            }
                        }
                        None => out.dynamic_session = true,
                    }
                } else {
                    out.dynamic_session = true;
                }
                continue;
            }

            // 2b. session.update({...}) / session.update(sudo=True)
            if is_session_receiver(recv, &aliases) && attr == "update" {
                let mut saw_kw_or_dict = false;
                for a in &args {
                    if let Some(kw) = idx.facts.s(a, "keyword")? {
                        saw_kw_or_dict = true;
                        if elev_keys.contains(kw) {
                            WriteScan::push_unique(&mut out.session_lines, cline);
                        }
                    } else if idx.facts.i(a, "position")? == Some(0) {
                        saw_kw_or_dict = true;
                        if matches!(idx.facts.s(a, "form")?, Some("literal") | Some("container_literal")) {
                            if let Some(lid) = idx.facts.s(a, "literal")? {
                                if let Some(lit) = idx.lits_by_id.get(lid) {
                                    if idx.facts.s(lit, "literal_type")? == Some("dict") {
                                        if idx.facts.b(lit, "has_spread")? == Some(true) {
                                            out.dynamic_session = true;
                                        }
                                        // In shape.rs, dict VALUE literals carry index = Some(i) and key_str = Some(k)
                                        // (or None for non-str keys), while dict KEY string literals carry index = None
                                        // and literal_type = "str", value_str = Some(k).
                                        let expected_items = idx.facts.i(lit, "items")?.unwrap_or(0);
                                        let mut seen_keys: Vec<String> = Vec::new();
                                        let mut val_non_str_key = false;
                                        if let Some(kids) = idx.lits_by_parent.get(lid) {
                                            for k in kids {
                                                if idx.facts.i(k, "index")?.is_some() {
                                                    if let Some(ks) = idx.facts.s(k, "key_str")? {
                                                        if !seen_keys.iter().any(|e| e == ks) {
                                                            seen_keys.push(ks.to_string());
                                                        }
                                                    } else {
                                                        val_non_str_key = true;
                                                    }
                                                } else if idx.facts.s(k, "literal_type")? == Some("str") {
                                                    if let Some(ks) = idx.facts.s(k, "value_str")? {
                                                        if !seen_keys.iter().any(|e| e == ks) {
                                                            seen_keys.push(ks.to_string());
                                                        }
                                                    } else {
                                                        val_non_str_key = true;
                                                    }
                                                } else {
                                                    val_non_str_key = true;
                                                }
                                            }
                                        }
                                        if val_non_str_key || (seen_keys.len() as i64) < expected_items {
                                            out.dynamic_session = true;
                                        }
                                        for ks in &seen_keys {
                                            if elev_keys.contains(ks) {
                                                WriteScan::push_unique(&mut out.session_lines, cline);
                                            }
                                        }
                                    } else {
                                        out.dynamic_session = true;
                                    }
                                }
                            }
                        } else {
                            out.dynamic_session = true;
                        }
                    }
                }
                if !saw_kw_or_dict {
                    out.dynamic_session = true;
                }
                continue;
            }

            // 2c. Django ORM relation writes: user.groups.add(...), user.user_permissions.set(...)
            if is_role_collection_receiver(recv) && COLLECTION_MUTATORS.contains(&attr) {
                WriteScan::push_unique(&mut out.orm_lines, cline);
                continue;
            }

            // 2d. setattr(obj, "is_superuser", ...)
            if dotted == "setattr" {
                if let Some(a1) = args.iter().find(|a| idx.facts.i(a, "position").ok().flatten() == Some(1)) {
                    if let Some(aname) = idx.arg_str_literal(a1)? {
                        if is_role_attr(aname) {
                            WriteScan::push_unique(&mut out.orm_lines, cline);
                        }
                    }
                }
                continue;
            }

            // 2e. Resolve helper calls: `self.helper(...)`, `helper(...)`, `mod.helper(...)`
            let mut helper_target: Option<&DefInfo> = None;
            if recv == "self" && !attr.is_empty() {
                if let Some(cls) = class_ctx {
                    if let Some((classes, _)) = idx.collect_cbv_mro(cls)? {
                        helper_target = classes.into_iter().find_map(|base| idx.class_method(base, attr));
                    }
                }
            } else if !dotted.is_empty() {
                helper_target = idx.resolve_def_from_expr(def.path, dotted, Some("function"));
            }

            if let Some(hdef) = helper_target {
                let mut sub = WriteScan::new();
                scan_function_writes(idx, hdef, class_ctx, elev_keys, depth + 1, visited, &mut sub)?;
                if !sub.session_lines.is_empty() {
                    let (hs, hr, hu, _) = check_inbody_guards(idx, hdef, &sub.session_lines)?;
                    if hs && hr {
                        WriteScan::take_min(&mut out.helper_guarded_session_line, cline);
                    } else {
                        WriteScan::push_unique(&mut out.session_lines, cline);
                        if hu {
                            out.helper_unread = true;
                        }
                    }
                }
                if sub.helper_guarded_session_line.is_some() {
                    WriteScan::take_min(&mut out.helper_guarded_session_line, cline);
                }
                if !sub.orm_lines.is_empty() {
                    let (_, hr, hu, _) = check_inbody_guards(idx, hdef, &sub.orm_lines)?;
                    if hr {
                        WriteScan::take_min(&mut out.helper_guarded_orm_line, cline);
                    } else {
                        WriteScan::push_unique(&mut out.orm_lines, cline);
                        if hu {
                            out.helper_unread = true;
                        }
                    }
                }
                if sub.helper_guarded_orm_line.is_some() {
                    WriteScan::take_min(&mut out.helper_guarded_orm_line, cline);
                }
                out.dynamic_session |= sub.dynamic_session;
                out.helper_unread |= sub.helper_unread;
            } else if !dotted.is_empty() {
                // Check if this is an unresolved dynamic call
                let qual = idx.resolve_symbol(def.path, dotted);
                let is_safe = SAFE_BUILTIN_CALLS.contains(&dotted)
                    || SAFE_BUILTIN_CALLS.contains(&qual.as_str())
                    || SAFE_STDLIB_OR_DJANGO_PREFIXES.iter().any(|p| qual.starts_with(p))
                    || dotted.ends_with(".get")
                    || dotted.ends_with(".filter")
                    || dotted.ends_with(".save")
                    || dotted.ends_with(".first")
                    || dotted.ends_with(".exists")
                    || dotted.ends_with(".all")
                    || dotted.ends_with(".create")
                    || dotted.ends_with(".has_perm")
                    || dotted.ends_with(".has_perms");
                if !is_safe && dotted.starts_with("getattr") {
                    out.helper_unread = true;
                }
            }
        }
    }

    visited.remove(&def.id);
    Ok(())
}

/// Each polarity records a necessary condition. Unknown subexpressions cannot create a role.
fn flipped(p: CondPolarity) -> CondPolarity {
    match p {
        CondPolarity::None => CondPolarity::None,
        CondPolarity::AdmitsAuthorized => CondPolarity::DeniesUnauthorized,
        CondPolarity::DeniesUnauthorized => CondPolarity::AdmitsAuthorized,
    }
}

fn invert(mut t: IfTestInfo) -> IfTestInfo {
    t.signin = flipped(t.signin);
    t.role = flipped(t.role);
    std::mem::swap(&mut t.is_bool_or, &mut t.is_bool_and);
    std::mem::swap(&mut t.is_literal_true, &mut t.is_literal_false);
    t
}

fn dotted_name(tree: &Tree, mut n: NodeId) -> Option<String> {
    let mut parts = Vec::new();
    while tree.ty(n) == "Attribute" {
        parts.push(tree.str_of(n, "attr")?);
        n = tree.node(n, "value")?;
    }
    if tree.ty(n) != "Name" { return None; }
    parts.push(tree.str_of(n, "id")?);
    parts.reverse();
    Some(parts.join("."))
}

fn principal_member(dotted: &str, user_param: Option<&str>) -> bool {
    dotted == "request.user" || dotted == "self.request.user" || user_param == Some(dotted)
}

fn literal_bool(tree: &Tree, n: NodeId) -> Option<bool> {
    if tree.ty(n) != "Constant" { return None; }
    match tree.scalar(n, "value") {
        Some(Value::Bool(b)) => Some(*b),
        _ => None,
    }
}

fn constant_test(b: bool) -> IfTestInfo {
    IfTestInfo { is_literal_true: b, is_literal_false: !b, ..IfTestInfo::default() }
}

fn guard_test(tree: &Tree, n: NodeId, user: Option<&str>, depth: usize) -> IfTestInfo {
    use CondPolarity::{AdmitsAuthorized, DeniesUnauthorized};
    let mut out = IfTestInfo::default();
    if depth == 0 { return out; }
    match tree.ty(n) {
        "Constant" => {
            if let Some(b) = literal_bool(tree, n) { return constant_test(b); }
        }
        "UnaryOp" if tree.node(n, "op").is_some_and(|o| tree.ty(o) == "Not") => {
            if let Some(operand) = tree.node(n, "operand") {
                return invert(guard_test(tree, operand, user, depth - 1));
            }
        }
        "BoolOp" => {
            let and = tree.node(n, "op").is_some_and(|o| tree.ty(o) == "And");
            let mut terms = Vec::new();
            for element in tree.list(n, "values") {
                let t = guard_test(tree, element, user, depth - 1);
                if (and && t.is_literal_false) || (!and && t.is_literal_true) {
                    return constant_test(!and);
                }
                if !(t.is_literal_false || t.is_literal_true) { terms.push(t); }
            }
            if terms.is_empty() { return constant_test(and); }
            if terms.len() == 1 { return terms[0]; }
            let needed = if and { AdmitsAuthorized } else { DeniesUnauthorized };
            if terms.iter().any(|t| t.role == needed) { out.role = needed; }
            if terms.iter().any(|t| t.signin == needed) { out.signin = needed; }
            out.is_bool_and = and;
            out.is_bool_or = !and;
        }
        "Compare" => {
            let (ops, rhs) = (tree.list(n, "ops"), tree.list(n, "comparators"));
            let ([op], [right], Some(left)) = (ops.as_slice(), rhs.as_slice(), tree.node(n, "left")) else { return out };
            let (expr, lit) = if tree.ty(left) == "Constant" { (*right, left) } else { (left, *right) };
            let op = tree.ty(*op);
            if !matches!(op, "Eq" | "Is" | "NotEq" | "IsNot") { return out; }
            // Comparisons to False or None only have Boolean semantics for a footed Boolean
            // operand. A missing session value, a role string and an arbitrary call are not one.
            if !matches!(tree.ty(expr), "Attribute" | "Call") { return out; }
            let t = guard_test(tree, expr, user, depth - 1);
            if t.role == CondPolarity::None && t.signin == CondPolarity::None { return out; }
            let equal = matches!(op, "Eq" | "Is");
            if let Some(b) = literal_bool(tree, lit) {
                return if b == equal { t } else { invert(t) };
            }
            if tree.ty(lit) == "Constant" && matches!(tree.scalar(lit, "value"), Some(Value::Null)) {
                return constant_test(!equal);
            }
        }
        "Attribute" | "Call" => {
            let call = tree.ty(n) == "Call";
            let expr = if call { tree.node(n, "func") } else { Some(n) };
            let Some(dotted) = expr.and_then(|e| dotted_name(tree, e)) else { return out };
            out.is_attacker_only = is_django_attacker_request(&dotted);
            let Some((receiver, member)) = dotted.rsplit_once('.') else { return out };
            if !principal_member(receiver, user) { return out; }
            match (call, member) {
                (false, "is_staff" | "is_superuser") => out.role = AdmitsAuthorized,
                (false, "is_authenticated") => out.signin = AdmitsAuthorized,
                (false, "is_anonymous") => out.signin = DeniesUnauthorized,
                (true, "has_perm" | "has_module_perms" | "has_perms") => {
                    let args = tree.list(n, "args");
                    if let [arg] = args.as_slice() {
                        let literal = |a| tree.str_of(a, "value").is_some_and(|v| !v.is_empty());
                        let valid = if member == "has_perms" && tree.is(*arg, &["Tuple", "List"]) {
                            let perms = tree.list(*arg, "elts");
                            !perms.is_empty() && perms.into_iter().all(literal)
                        } else { member != "has_perms" && literal(*arg) };
                        if valid && tree.list(n, "keywords").is_empty() { out.role = AdmitsAuthorized; }
                    }
                }
                _ => {}
            }
        }
        _ => {}
    }
    out
}

fn classify_if_test_dj(idx: &Index, def: &DefInfo, st: &Made, user: Option<&str>) -> Result<IfTestInfo, Stop> {
    let (Some(line), Some(col)) = (idx.facts.i(st, "line")?, idx.facts.i(st, "col")?) else {
        return Ok(IfTestInfo::default());
    };
    Ok(idx.conditions.get(&(def.path, line, col)).map_or_else(IfTestInfo::default, |(tree, n)| {
        guard_test(tree, *n, user, 16)
    }))
}

fn inspect_predicate_fn(idx: &Index, def: &DefInfo) -> Result<(GuardLevel, bool), Stop> {
    let unread = (GuardLevel::Unread, false);
    let Some(&(tree, node)) = idx.functions.get(&(def.path, def.line)) else { return Ok(unread) };
    let user = idx.params_by_def.get(&def.id).and_then(|ps| ps.first())
        .and_then(|p| idx.facts.s(p, "name").ok().flatten()).filter(|n| *n != "self");
    let mut role_required = false;
    for st in tree.list(node, "body") {
        match tree.ty(st) {
            "If" => {
                let Some(cond) = tree.node(st, "test") else {return Ok(unread)};
                let test = guard_test(tree, cond, user, 16);
                if test.is_literal_false && tree.list(st, "orelse").is_empty() { continue; }
                let body = tree.list(st, "body");
                let [ret] = body.as_slice() else {return Ok(unread)};
                if tree.ty(*ret) != "Return" || !tree.list(st, "orelse").is_empty()
                    || tree.node(*ret, "value").and_then(|v| literal_bool(tree, v)) != Some(false) {
                    return Ok(unread);
                }
                if test.role == CondPolarity::DeniesUnauthorized { role_required = true; }
                else { return Ok(unread); }
            }
            "Return" => {
                let Some(value) = tree.node(st, "value") else { return Ok(unread) };
                let t = guard_test(tree, value, user, 16);
                if t.role == CondPolarity::AdmitsAuthorized || (role_required && t.is_literal_true) {
                    return Ok((GuardLevel::Effective, t.signin == CondPolarity::AdmitsAuthorized));
                }
                if t.is_literal_true || t.role == CondPolarity::DeniesUnauthorized {
                    return Ok((GuardLevel::Bypassed, false));
                }
                return Ok(unread);
            }
            "Assign" if tree.list(st, "targets").iter().all(|v| tree.str_of(*v, "id") == Some("_")) => {}
            "Pass" => {}
            _ => return Ok(unread),
        }
    }
    Ok(unread)
}

/// Read only the name actually returned by straight-line decorator construction. Definitions of
/// alternative wrappers are inert until selected. Conditional construction stays open.
fn returned_callable<'a>(idx: &'a Index, dec: &DefInfo) -> Option<&'a str> {
    let &(tree, n) = idx.functions.get(&(dec.path, dec.line))?;
    for st in tree.list(n, "body") {
        match tree.ty(st) {
            "FunctionDef" | "Pass" => {}
            "Expr" if tree.node(st, "value").is_some_and(|v| tree.str_of(v, "value").is_some()) => {}
            "Return" => {
                let v = tree.node(st, "value")?;
                return (tree.ty(v) == "Name").then(|| tree.str_of(v, "id")).flatten();
            }
            _ => return None,
        }
    }
    None
}

fn selected_wrapper<'a>(idx: &'a Index, dec: &DefInfo, name: &str) -> Option<&'a DefInfo<'a>> {
    let ids = idx.defs_by_scope_name.get(&(dec.opens.clone(), name.to_string()))?;
    let [id] = ids.as_slice() else {return None};
    let def = idx.defs_by_id.get(id)?;
    let &(tree, n) = idx.functions.get(&(def.path, def.line))?;
    let &(outer_tree, parent) = idx.functions.get(&(dec.path, dec.line))?;
    if tree.ty(n) != "FunctionDef" || tree.parent(n) != Some(parent)
        || !outer_tree.list(parent, "body").into_iter().take_while(|s| tree.ty(*s) != "Return").any(|s| s == n) {
        return None;
    }
    for decor in tree.list(n, "decorator_list") {
        let f = tree.node(decor, "func").and_then(|f| dotted_name(tree, f))?;
        if tree.ty(decor) != "Call" || idx.resolve_symbol(def.path, &f) != "functools.wraps" { return None; }
    }
    Some(def)
}

fn inspect_inrepo_decorator(idx: &Index, dec_def: &DefInfo, factory: bool) -> Result<(bool, GuardLevel, bool, bool), Stop> {
    let unread = (false, GuardLevel::Unread, true, false);
    let mut decorator = dec_def;
    if factory {
        let Some(inner) = returned_callable(idx, decorator).and_then(|name| selected_wrapper(idx, decorator, name)) else { return Ok(unread) };
        decorator = inner;
    }
    let Some(name) = returned_callable(idx, decorator) else { return Ok(unread) };
    let wp = idx.params_by_def.get(&decorator.id).and_then(|ps| ps.first())
        .and_then(|p| idx.facts.s(p, "name").ok().flatten());
    if wp == Some(name) { return Ok((false, GuardLevel::Missing, false, false)); }
    let Some(w) = selected_wrapper(idx, decorator, name) else { return Ok(unread) };
    let mut grants_signin = false;
    let mut role_level = GuardLevel::Missing;
    let mut unplaced = false;
    {
        let top = idx.top_stmts_by_def.get(&w.id).cloned().unwrap_or_default();
        if top.is_empty() {
            return Ok(unread);
        }
        let mut call_idx: Option<usize> = None;
        for (i, st) in top.iter().enumerate() {
            let sid = idx.facts.id(st)?;
            if stmt_calls_name(idx, &sid, wp)? {
                call_idx = Some(i);
                break;
            }
        }

        // Law 2: deny-all wrapper
        if let Some(cidx) = call_idx {
            if branch_terminates(idx, &top[..cidx], wp, 4)? {
                return Ok((false, GuardLevel::Missing, false, true));
            }
        } else if let Some(wp_name) = wp {
            if !stmts_ever_call_name(idx, &top, wp_name, 4)? && branch_terminates(idx, &top, wp, 4)? {
                return Ok((false, GuardLevel::Missing, false, true));
            }
        }

        let mut saw_role_bypassed = false;
        let mut saw_unrecognized_refusal = false;

        for (i, st) in top.iter().enumerate() {
            if idx.facts.s(st, "statement_class")? != Some("If") {
                continue;
            }
            let sid = idx.facts.id(st)?;
            let info = classify_if_test_dj(idx, w, st, None)?;
            if info.is_literal_false {
                continue;
            }
            let if_body = idx.stmts_by_owner_stmt.get(&(sid.clone(), "body".to_string())).cloned().unwrap_or_default();
            let if_orelse = idx.stmts_by_owner_stmt.get(&(sid.clone(), "orelse".to_string())).cloned().unwrap_or_default();

            if call_idx.is_none_or(|cidx| i < cidx) {
                if branch_terminates(idx, &if_body, wp, 4)? {
                    let mut credited = false;
                    if !info.is_bool_and {
                        if info.signin == CondPolarity::DeniesUnauthorized {
                            grants_signin = true;
                            credited = true;
                        }
                        if info.role == CondPolarity::DeniesUnauthorized {
                            merge_role_guard(&mut role_level, GuardLevel::Effective);
                            credited = true;
                        }
                    }
                    if info.role == CondPolarity::AdmitsAuthorized {
                        saw_role_bypassed = true;
                    }
                    if !credited && info.signin == CondPolarity::None && info.role == CondPolarity::None && !info.is_attacker_only {
                        saw_unrecognized_refusal = true;
                    }
                } else {
                    let calls_in_body = if_body
                        .iter()
                        .any(|bs| idx.facts.id(bs).ok().is_some_and(|bsid| stmt_calls_name(idx, &bsid, wp).unwrap_or(false)));
                    let tail_refuses = branch_terminates(idx, &if_orelse, wp, 4)?
                        || (call_idx.is_none() && branch_terminates(idx, &top[i + 1..], wp, 4)?);
                    if calls_in_body && tail_refuses {
                        let mut credited = false;
                        if !info.is_bool_or {
                            if info.signin == CondPolarity::AdmitsAuthorized {
                                grants_signin = true;
                                credited = true;
                            }
                            if info.role == CondPolarity::AdmitsAuthorized {
                                merge_role_guard(&mut role_level, GuardLevel::Effective);
                                credited = true;
                            }
                        }
                        if info.role == CondPolarity::DeniesUnauthorized {
                            saw_role_bypassed = true;
                        }
                        if !credited && info.signin == CondPolarity::None && info.role == CondPolarity::None && !info.is_attacker_only {
                            saw_unrecognized_refusal = true;
                        }
                    } else if info.role != CondPolarity::None {
                        saw_role_bypassed = true;
                    }
                }
            } else if info.role != CondPolarity::None {
                saw_role_bypassed = true;
            }
        }

        if role_level == GuardLevel::Missing && !grants_signin && saw_unrecognized_refusal {
            unplaced = true;
            merge_role_guard(&mut role_level, GuardLevel::Unread);
        } else if saw_role_bypassed {
            merge_role_guard(&mut role_level, GuardLevel::Bypassed);
        }
    }

    Ok((grants_signin, role_level, unplaced, false))
}

/// Check top-level in-body guards inside `def` dominating EVERY live line in `write_lines`:
/// 1. Top-level early-exit denial: `if <DeniesUnauthorized>: return/raise` strictly BEFORE `write_line`
///    (NEVER nested inside another `if`/`try`/`for`, NEVER `bool_and`, NEVER inverted polarity!);
/// 2. Top-level enclosing positive check: `if <AdmitsAuthorized>:` (NEVER `bool_or`, NEVER negated)
///    whose `body` (NOT `orelse`) encloses `write_line`.
/// Returns `(all_signin_ok, all_role_ok, any_unread_refusal, any_inverted_role)`.
fn check_inbody_guards(idx: &Index, def: &DefInfo, write_lines: &[i64]) -> Result<(bool, bool, bool, bool), Stop> {
    if write_lines.is_empty() {
        return Ok((false, false, false, false));
    }
    let Some(top) = idx.top_stmts_by_def.get(&def.id) else {
        return Ok((false, false, false, false));
    };
    let mut all_signin_ok = true;
    let mut all_role_ok = true;
    let mut any_unread = false;
    let mut any_inverted_role = false;

    for &write_line in write_lines {
        let mut wl_signin = false;
        let mut wl_role = false;

        for st in top {
            if idx.facts.s(st, "statement_class")? != Some("If") {
                continue;
            }
            let if_line = idx.facts.i(st, "line")?.unwrap_or(i64::MAX);
            if if_line >= write_line {
                continue;
            }
            let sid = idx.facts.id(st)?;
            let info = classify_if_test_dj(idx, def, st, None)?;
            if info.is_literal_false {
                continue;
            }
            let if_end = idx.facts.i(st, "end_line")?.unwrap_or(if_line);
            let if_body = idx.stmts_by_owner_stmt.get(&(sid.clone(), "body".to_string())).cloned().unwrap_or_default();

            // Form 1: top-level early-exit denial strictly before `write_line`
            if if_end < write_line && branch_terminates(idx, &if_body, None, 4)? {
                if !info.is_bool_and {
                    if info.signin == CondPolarity::DeniesUnauthorized {
                        wl_signin = true;
                    }
                    if info.role == CondPolarity::DeniesUnauthorized {
                        wl_role = true;
                    }
                }
                if info.role == CondPolarity::AdmitsAuthorized {
                    any_inverted_role = true;
                }
                if info.signin == CondPolarity::None && info.role == CondPolarity::None && !info.is_attacker_only {
                    any_unread = true;
                }
                continue;
            }

            // Form 2: top-level positive guard enclosing `write_line` strictly inside `body`
            if if_line < write_line && write_line <= if_end && !info.is_bool_or {
                let mut min_l = i64::MAX;
                let mut max_l = -1i64;
                for bs in &if_body {
                    if let Some(l) = idx.facts.i(bs, "line")? {
                        min_l = min_l.min(l);
                    }
                    if let Some(el) = idx.facts.i(bs, "end_line")? {
                        max_l = max_l.max(el);
                    }
                }
                if write_line >= min_l && write_line <= max_l {
                    if info.role == CondPolarity::None && info.signin == CondPolarity::None
                        && !info.is_attacker_only && !info.is_literal_true {
                        any_unread = true;
                    }
                    if info.signin == CondPolarity::AdmitsAuthorized {
                        wl_signin = true;
                    }
                    if info.role == CondPolarity::AdmitsAuthorized {
                        wl_role = true;
                    }
                }
            }
        }

        if !wl_signin {
            all_signin_ok = false;
        }
        if !wl_role {
            all_role_ok = false;
        }
    }

    Ok((all_signin_ok, all_role_ok, any_unread, any_inverted_role))
}

/// Evaluate a decorator. When `target_method` is `Some(mname)` (on a CBV class), `@method_decorator(..., name=X)`
/// applies ONLY when `X == "dispatch"` or `X == mname`.
#[allow(clippy::too_many_arguments)]
fn evaluate_decorator(
    idx: &Index,
    path: &str,
    dec: &Made,
    target_method: Option<(&str, bool, bool)>,
    signed_in: &mut bool,
    role_guard: &mut GuardLevel,
    unplaced: &mut bool,
    denies_all: &mut bool,
) -> Result<(), Stop> {
    let Some(dotted) = idx.facts.s(dec, "dotted")? else {
        *unplaced = true;
        return Ok(());
    };
    let qual = idx.resolve_symbol(path, dotted);
    let is_call = idx.facts.b(dec, "is_call")? == Some(true);
    let dec_node = idx.facts.i(dec, "node")?;

    // Check `@method_decorator(inner_dec, name=...)`
    if qual == METHOD_DECORATOR_NAME && is_call {
        if let Some(dn) = dec_node {
            if let Some(call) = idx.facts.one_at("syn.call", path, dn)? {
                let cid = idx.facts.id(call)?;
                let args = idx.call_args_sorted(&cid)?;
                let name_kw = args
                    .iter()
                    .find(|a| idx.facts.s(a, "keyword").ok().flatten() == Some("name"))
                    .and_then(|a| idx.arg_str_literal(a).ok().flatten());
                if let Some((tm, reads_method, reads_dispatch)) = target_method {
                    // On a CBV class, `@method_decorator(d, name="get")` ONLY applies to `get` (or `dispatch`)!
                    if let Some(nval) = name_kw {
                        if !(nval == "dispatch" && reads_dispatch || nval == tm && reads_method) {
                            return Ok(());
                        }
                    } else {
                        // Missing `name=` on class-level `@method_decorator` -> unknown target
                        *unplaced = true;
                        return Ok(());
                    }
                }
                if let Some(a0) = args.iter().find(|a| idx.facts.i(a, "position").ok().flatten() == Some(0)) {
                    if idx.facts.s(a0, "form")? == Some("call") {
                        if let Some(an) = idx.facts.i(a0, "node")? {
                            if let Some(icall) = idx.facts.one_at("syn.call", path, an)? {
                                if let Some(inner_d) = idx.facts.s(icall, "dotted")? {
                                    let inner_q = idx.resolve_symbol(path, inner_d);
                                    credit_decorator_qual(idx, path, &inner_q, Some(icall), signed_in, role_guard, unplaced, denies_all)?;
                                    return Ok(());
                                }
                            }
                        }
                    } else if let Some(inner_d) = idx.facts.s(a0, "dotted")? {
                        let inner_q = idx.resolve_symbol(path, inner_d);
                        credit_decorator_qual(idx, path, &inner_q, None, signed_in, role_guard, unplaced, denies_all)?;
                        return Ok(());
                    }
                }
            }
        }
        *unplaced = true;
        return Ok(());
    }

    let dec_call = if is_call {
        match dec_node {
            Some(dn) => idx.facts.one_at("syn.call", path, dn)?,
            None => None,
        }
    } else {
        None
    };

    credit_decorator_qual(idx, path, &qual, dec_call, signed_in, role_guard, unplaced, denies_all)
}

#[allow(clippy::too_many_arguments)]
fn credit_decorator_qual(
    idx: &Index,
    path: &str,
    qual: &str,
    dec_call: Option<&Made>,
    signed_in: &mut bool,
    role_guard: &mut GuardLevel,
    unplaced: &mut bool,
    denies_all: &mut bool,
) -> Result<(), Stop> {
    if LOGIN_REQUIRED_DECS.contains(&qual) {
        *signed_in = true;
        return Ok(());
    }
    if STAFF_MEMBER_DECS.contains(&qual) {
        *signed_in = true;
        merge_role_guard(role_guard, GuardLevel::Effective);
        return Ok(());
    }
    if PERMISSION_REQUIRED_DECS.contains(&qual) {
        if let Some(call) = dec_call {
            let cid = idx.facts.id(call)?;
            let args = idx.call_args_sorted(&cid)?;
            if let Some(a0) = args.iter().find(|a| idx.facts.i(a, "position").ok().flatten() == Some(0)) {
                if !matches!(idx.facts.s(a0, "form")?, Some("literal") | Some("container_literal")) {
                    // Non-literal permission variable -> cannot disprove or hold silently
                    *unplaced = true;
                    return Ok(());
                }
                if idx.arg_nonempty_str_or_list(a0)? {
                    *signed_in = true;
                    merge_role_guard(role_guard, GuardLevel::Effective);
                    return Ok(());
                }
            }
        }
        return Ok(());
    }
    if USER_PASSES_TEST_DECS.contains(&qual) {
        if let Some(call) = dec_call {
            let cid = idx.facts.id(call)?;
            let args = idx.call_args_sorted(&cid)?;
            if let Some(a0) = args.iter().find(|a| idx.facts.i(a, "position").ok().flatten() == Some(0)) {
                if let Some(pred_dotted) = idx.facts.s(a0, "dotted")? {
                    if let Some(pred_def) = idx.resolve_def_from_expr(path, pred_dotted, Some("function")) {
                        let (gl, has_si) = inspect_predicate_fn(idx, pred_def)?;
                        if has_si {
                            *signed_in = true;
                        }
                        match gl {
                            GuardLevel::Bypassed => merge_role_guard(role_guard, GuardLevel::Bypassed),
                            GuardLevel::Effective => merge_role_guard(role_guard, GuardLevel::Effective),
                            GuardLevel::Unread => *unplaced = true,
                            GuardLevel::Missing => {}
                        }
                        return Ok(());
                    }
                }
            }
        }
        *unplaced = true;
        return Ok(());
    }
    if TRANSPARENT_DJANGO_DECS.contains(&qual) {
        return Ok(());
    }
    // Check in-repo decorator definition
    if let Some(dec_def) = idx.find_repo_def(qual, Some("function")) {
        let (gs, rg, u, da) = inspect_inrepo_decorator(idx, dec_def, dec_call.is_some())?;
        if da {
            *denies_all = true;
            return Ok(());
        }
        if gs {
            *signed_in = true;
        }
        merge_role_guard(role_guard, rg);
        if u {
            *unplaced = true;
        }
        return Ok(());
    }
    // Unfooted third-party / external decorator (D-0482)
    *unplaced = true;
    Ok(())
}

#[derive(Clone, Copy, PartialEq, Eq)]
enum DispatchFlow { Super, Blocked, Unknown }

/// A mention of super in an abandoned branch cannot establish a delegation. Credit only the
/// actual return and known lack of delegation; all other custom dispatch bodies stay open.
fn dispatch_flow(idx: &Index, disp: &DefInfo) -> DispatchFlow {
    let Some(&(tree, node)) = idx.functions.get(&(disp.path, disp.line)) else { return DispatchFlow::Unknown };
    for st in tree.list(node, "body") {
        match tree.ty(st) {
            "Pass" => continue,
            "Raise" => return DispatchFlow::Blocked,
            "Return" => {
                let Some(value) = tree.node(st, "value") else { return DispatchFlow::Blocked };
                if tree.ty(value) == "Constant" { return DispatchFlow::Blocked; }
                let Some(func) = tree.node(value, "func") else { return DispatchFlow::Unknown };
                if let Some(d) = dotted_name(tree, func) {
                    let q = idx.resolve_symbol(disp.path, &d);
                    if matches!(q.as_str(), "django.http.HttpResponse" | "django.http.HttpResponseForbidden"
                        | "django.http.HttpResponseNotAllowed" | "django.http.HttpResponseBadRequest")
                        && tree.list(value, "args").iter().all(|a| tree.ty(*a) == "Constant")
                        && tree.list(value, "keywords").is_empty() { return DispatchFlow::Blocked; }
                }
                if tree.str_of(func, "attr") == Some("dispatch") {
                    if let Some(recv) = tree.node(func, "value") {
                        if tree.node(recv, "func").and_then(|f| dotted_name(tree, f)).as_deref() == Some("super")
                            && tree.list(recv, "args").is_empty() && tree.list(recv, "keywords").is_empty() {
                            return DispatchFlow::Super;
                        }
                    }
                }
                return DispatchFlow::Unknown;
            }
            _ => return DispatchFlow::Unknown,
        }
    }
    DispatchFlow::Blocked
}

/// Evaluate CBV class-level guards for a specific handler method `method_name`:
/// mixins (MRO order), outer URL-conf decorators, `@method_decorator(..., name="dispatch"|method_name)`,
/// `dispatch` decorators, and `has_permission`/`test_func` overrides.
#[allow(clippy::too_many_arguments)]
fn evaluate_cbv_guards_for_method(
    idx: &Index,
    class_def: &DefInfo,
    outer_decs: &[String],
    method_name: &str,
    mro_classes: &[&DefInfo],
    bases_qual: &[(String, bool)],
    signed_in: &mut bool,
    role_guard: &mut GuardLevel,
    unplaced: &mut bool,
    denies_all: &mut bool,
) -> Result<(), Stop> {
    // Evaluate any outer wrapper decorators from urls.py (e.g. `login_required(SudoView.as_view())`)
    for oq in outer_decs {
        credit_decorator_qual(idx, class_def.path, oq, None, signed_in, role_guard, unplaced, denies_all)?;
    }

    // A method decorator installed on a base is shadowed by a subclass definition of the
    // same method. Dispatch decorators can continue along an explicit super dispatch chain.
    let mut reads_method = true;
    let mut reads_dispatch = true;
    for &cls in mro_classes {
        if reads_method || reads_dispatch {
            let mut decs = idx.decs_by_def.get(&cls.id).cloned().unwrap_or_default();
            decs.sort_by_key(|d| idx.facts.i(d, "index").ok().flatten().unwrap_or(999));
            for dec in decs {
                evaluate_decorator(idx, cls.path, dec, Some((method_name, reads_method, reads_dispatch)),
                    signed_in, role_guard, unplaced, denies_all)?;
            }
        }
        if idx.class_method(cls, method_name).is_some() { reads_method = false; }
        if !reads_dispatch { continue; }
        if let Some(disp) = idx.class_method(cls, "dispatch") {
            let mut decs = idx.decs_by_def.get(&disp.id).cloned().unwrap_or_default();
            decs.sort_by_key(|d| idx.facts.i(d, "index").ok().flatten().unwrap_or(999));
            for dec in decs {
                evaluate_decorator(idx, disp.path, dec, None, signed_in, role_guard, unplaced, denies_all)?;
            }
            if dispatch_flow(idx, disp) != DispatchFlow::Super { reads_dispatch = false; }
        }
    }

    // Check MRO bases left-to-right; security mixins MUST stand before generic View base!
    let mut saw_view_base = false;
    let mut has_login_mixin = false;
    let mut has_perm_mixin = false;
    let mut has_upt_mixin = false;
    let mut mixin_after_view = false;

    for (qual, is_repo) in bases_qual {
        if *is_repo {
            if let Some(disp) = idx.defs_by_id.get(qual).and_then(|cls| idx.class_method(cls, "dispatch")) {
                if dispatch_flow(idx, disp) != DispatchFlow::Super { break; }
            }
            continue;
        }
        if qual == "django.contrib.auth.mixins.LoginRequiredMixin" {
            if saw_view_base {
                mixin_after_view = true;
            } else {
                has_login_mixin = true;
            }
        } else if qual == "django.contrib.auth.mixins.PermissionRequiredMixin" {
            if saw_view_base {
                mixin_after_view = true;
            } else {
                has_perm_mixin = true;
            }
        } else if qual == "django.contrib.auth.mixins.UserPassesTestMixin" {
            if saw_view_base {
                mixin_after_view = true;
            } else {
                has_upt_mixin = true;
            }
        } else if TRANSPARENT_CBV_BASES.contains(&qual.as_str()) {
            saw_view_base = true;
        } else {
            // Unfooted external mixin (D-0482)
            *unplaced = true;
        }
    }

    if mixin_after_view {
        merge_role_guard(role_guard, GuardLevel::Bypassed);
    }
    if has_login_mixin {
        *signed_in = true;
    }
    if has_perm_mixin {
        // Check whether any MRO class overrides `has_permission` (Break #8!)
        let mut override_fn: Option<&DefInfo> = None;
        for cls in mro_classes {
            if let Some(hp) = idx.class_method(cls, "has_permission") {
                override_fn = Some(hp);
                break;
            }
        }
        if let Some(hp) = override_fn {
            let (gl, _) = inspect_predicate_fn(idx, hp)?;
            match gl {
                GuardLevel::Bypassed => merge_role_guard(role_guard, GuardLevel::Bypassed),
                GuardLevel::Effective => merge_role_guard(role_guard, GuardLevel::Effective),
                GuardLevel::Unread => *unplaced = true,
                GuardLevel::Missing => {}
            }
        } else {
            let mut has_perm_attr = false;
            let mut perm_attr_nonliteral = false;
            for cls in mro_classes {
                if idx.class_attr_nonempty_str_or_list(cls, "permission_required")? {
                    has_perm_attr = true;
                    break;
                }
                if idx.bindings_by_scope_name.contains_key(&(cls.opens.clone(), "permission_required".to_string())) {
                    // Check if binding is non-literal (e.g. a variable) rather than empty string/list
                    if let Some(bs) = idx.bindings_by_scope_name.get(&(cls.opens.clone(), "permission_required".to_string())) {
                        for b in bs {
                            if let Some(sid) = idx.facts.s(b, "statement")? {
                                if let Some(st) = idx.stmt_by_id.get(sid) {
                                    if super::statement_value(idx.facts, st)?.is_none() {
                                        perm_attr_nonliteral = true;
                                    }
                                }
                            }
                        }
                    }
                    break;
                }
            }
            if has_perm_attr {
                merge_role_guard(role_guard, GuardLevel::Effective);
            } else if perm_attr_nonliteral {
                *unplaced = true;
            }
        }
    }
    if has_upt_mixin {
        let mut tf_fn: Option<&DefInfo> = None;
        for cls in mro_classes {
            if let Some(tf) = idx.class_method(cls, "test_func") {
                tf_fn = Some(tf);
                break;
            }
        }
        if let Some(tf) = tf_fn {
            let (gl, has_si) = inspect_predicate_fn(idx, tf)?;
            if has_si {
                *signed_in = true;
            }
            match gl {
                GuardLevel::Bypassed => merge_role_guard(role_guard, GuardLevel::Bypassed),
                GuardLevel::Effective => merge_role_guard(role_guard, GuardLevel::Effective),
                GuardLevel::Unread => *unplaced = true,
                GuardLevel::Missing => {}
            }
        }
    }

    Ok(())
}

#[derive(Default)]
struct HandlerOutcome {
    has_session: bool,
    has_orm: bool,
    earliest_write: Option<i64>,
    session_violation: bool,
    orm_violation: bool,
    session_guarded_writer: bool,
    decorator_not_credited: bool,
    outside_form: bool,
    dynamic_session: bool,
    signed_in: Option<SigninLevel>,
    role_guard: Option<GuardLevel>,
    unplaced_needed: bool,
    helper_unread: bool,
}

fn eval_handler_outcome(
    idx: &Index,
    def: &DefInfo,
    scan: &WriteScan,
    base_signin: bool,
    base_role: GuardLevel,
    base_unplaced: bool,
    base_denies_all: bool,
) -> Result<HandlerOutcome, Stop> {
    if base_denies_all {
        return Ok(HandlerOutcome::default());
    }
    let has_unguarded_session = !scan.session_lines.is_empty();
    let has_helper_guarded_session = scan.helper_guarded_session_line.is_some();
    let has_session = has_unguarded_session || has_helper_guarded_session;

    let has_unguarded_orm = !scan.orm_lines.is_empty();
    let has_helper_guarded_orm = scan.helper_guarded_orm_line.is_some();
    let has_orm = has_unguarded_orm || has_helper_guarded_orm;

    let (s_ibs, s_ibr, s_unread, s_inv) = if has_unguarded_session {
        check_inbody_guards(idx, def, &scan.session_lines)?
    } else if has_helper_guarded_session {
        (true, true, false, false)
    } else {
        (false, false, false, false)
    };

    let (_, o_ibr, o_unread, o_inv) = if has_unguarded_orm {
        check_inbody_guards(idx, def, &scan.orm_lines)?
    } else if has_helper_guarded_orm {
        (true, true, false, false)
    } else {
        (false, false, false, false)
    };

    // Law 2 lattice per surface:
    //   signed_in:  Guarded > Unread > Unguarded
    //   role_guard: Effective > Unread > Bypassed > Missing
    let sess_si = if base_signin || s_ibs {
        SigninLevel::Guarded
    } else if base_unplaced || s_unread {
        SigninLevel::Unread
    } else {
        SigninLevel::Unguarded
    };

    let mut sess_rg = base_role;
    if s_ibr {
        merge_role_guard(&mut sess_rg, GuardLevel::Effective);
    }
    if base_unplaced || s_unread {
        merge_role_guard(&mut sess_rg, GuardLevel::Unread);
    }
    if s_inv {
        merge_role_guard(&mut sess_rg, GuardLevel::Bypassed);
    }

    let mut orm_rg = base_role;
    if o_ibr {
        merge_role_guard(&mut orm_rg, GuardLevel::Effective);
    }
    if base_unplaced || o_unread {
        merge_role_guard(&mut orm_rg, GuardLevel::Unread);
    }
    if o_inv {
        merge_role_guard(&mut orm_rg, GuardLevel::Bypassed);
    }

    let helper_unread = scan.helper_unread || scan.dynamic_session;
    let mut out = HandlerOutcome {
        has_session,
        has_orm,
        earliest_write: scan.earliest_any(),
        dynamic_session: scan.dynamic_session,
        helper_unread,
        outside_form: scan.dynamic_session,
        ..HandlerOutcome::default()
    };

    let sess_unplaced_needed = base_unplaced && (sess_si != SigninLevel::Guarded || sess_rg != GuardLevel::Effective);
    let orm_unplaced_needed = base_unplaced && orm_rg != GuardLevel::Effective;
    out.unplaced_needed = (has_session && sess_unplaced_needed) || (has_orm && orm_unplaced_needed);

    if has_session {
        if sess_unplaced_needed {
            out.decorator_not_credited = true;
        } else if sess_si == SigninLevel::Unguarded || matches!(sess_rg, GuardLevel::Missing | GuardLevel::Bypassed) {
            out.session_violation = true;
        } else if helper_unread || sess_si == SigninLevel::Unread || sess_rg == GuardLevel::Unread {
            out.outside_form = true;
        } else {
            out.session_guarded_writer = true;
        }
    }

    if has_orm {
        if matches!(orm_rg, GuardLevel::Missing | GuardLevel::Bypassed) && !orm_unplaced_needed {
            out.orm_violation = true;
        } else if orm_unplaced_needed {
            out.decorator_not_credited = true;
        } else if helper_unread || orm_rg == GuardLevel::Unread {
            out.outside_form = true;
        }
    }

    if has_session || has_orm {
        out.signed_in = Some(if has_session {
            sess_si
        } else if base_signin {
            SigninLevel::Guarded
        } else if base_unplaced {
            SigninLevel::Unread
        } else {
            SigninLevel::Unguarded
        });
        out.role_guard = Some(match (has_session, has_orm) {
            (true, false) => sess_rg,
            (false, true) => orm_rg,
            (true, true) => {
                if matches!(sess_rg, GuardLevel::Missing | GuardLevel::Bypassed) {
                    sess_rg
                } else if matches!(orm_rg, GuardLevel::Missing | GuardLevel::Bypassed) {
                    orm_rg
                } else if sess_rg == GuardLevel::Unread || orm_rg == GuardLevel::Unread {
                    GuardLevel::Unread
                } else {
                    GuardLevel::Effective
                }
            }
            (false, false) => GuardLevel::Missing,
        });
    }

    Ok(out)
}

fn worst_signin(a: Option<SigninLevel>, b: Option<SigninLevel>) -> Option<SigninLevel> {
    let rank = |s: SigninLevel| match s {
        SigninLevel::Unguarded => 3,
        SigninLevel::Unread => 2,
        SigninLevel::Guarded => 1,
    };
    match (a, b) {
        (Some(x), Some(y)) => Some(if rank(x) >= rank(y) { x } else { y }),
        (Some(x), None) => Some(x),
        (None, Some(y)) => Some(y),
        (None, None) => None,
    }
}

fn worst_role(a: Option<GuardLevel>, b: Option<GuardLevel>) -> Option<GuardLevel> {
    let rank = |g: GuardLevel| match g {
        GuardLevel::Bypassed => 4,
        GuardLevel::Missing => 3,
        GuardLevel::Unread => 2,
        GuardLevel::Effective => 1,
    };
    match (a, b) {
        (Some(x), Some(y)) => Some(if rank(x) >= rank(y) { x } else { y }),
        (Some(x), None) => Some(x),
        (None, Some(y)) => Some(y),
        (None, None) => None,
    }
}

/// The step: emits `django.elevation_entry` (one per resolved URL view entry) and one
/// `django.elevation_app` fact (`doc = "app"`).
/// The only open site must be a bare, imported outer wrapper of the independently
/// guarded registered writer. A local name, an unpinned library, or an unread call
/// expression cannot supply the wrapper's deployed identity.
fn pinned_wrapper_line(idx: &Index, def: &DefInfo, dec: &Made) -> Result<Option<i64>, Stop> {
    if idx.facts.b(dec, "is_call")? != Some(false) { return Ok(None); }
    let Some(dotted) = idx.facts.s(dec, "dotted")? else { return Ok(None) };
    let Some(first) = dotted.split('.').next() else { return Ok(None) };
    let Some(import) = idx.imports_by_path.get(def.path).and_then(|m| m.get(first)) else { return Ok(None) };
    let Some(scope) = idx.module_scope_by_path.get(def.path) else { return Ok(None) };
    if !idx.bindings_by_scope_name.get(&(scope.clone(), first.to_owned())).is_some_and(|b| b.len() == 1)
        || idx.path_by_module.contains_key(import.module.as_str()) { return Ok(None); }
    let Some(root) = import.module.split('.').next() else { return Ok(None) };
    let package = root.to_ascii_lowercase().replace('_', "-");
    for pin in idx.facts.of("pysyn.pinned_package") {
        if pin.status == Status::Known && idx.facts.s(pin, "package")?.is_some_and(|pkg|
            pkg.to_ascii_lowercase().replace('_', "-") == package)
            && idx.facts.s(pin, "release")?.is_some_and(|s| !s.is_empty()) {
            return Ok(idx.facts.i(dec, "line")?.filter(|n| *n > 0));
        }
    }
    Ok(None)
}

pub fn make(given: &Handed) -> Returned {
    let p = input(given)?;
    let facts = Facts::new(given);
    let idx = Index::build(&facts, p)?;
    let decl = parse_decl_model(p);

    // 1. Settings state & middleware & sign-in defaults
    let ss = derived_read::the_one(&facts, super::settings_state::KIND)?;
    let settings_state = if facts.s(ss, "settings_read")? != Some("complete") {
        "not_read"
    } else if facts.s(ss, "named_by")? != Some("declaration") {
        "not_declared"
    } else {
        "ready"
    };

    let middleware_state = if settings_state == "ready" {
        let sm = facts.s(ss, "settings_module")?.unwrap_or("");
        let rel = facts.s(ss, "release")?;
        check_middleware(&facts, p, sm, rel)?
    } else {
        "not_read"
    };

    let signin_settings = if settings_state == "ready" {
        if facts.s(ss, "session_engine_form")? != Some("default") {
            "session_not_default"
        } else if facts.s(ss, "backends_form")? != Some("default") {
            "backends_not_default"
        } else {
            "ready"
        }
    } else {
        "ready"
    };

    // 2. Listing state (files_not_read, imports_not_modelled, URL walk + FBV & CBV resolution)
    let ls = derived_read::the_one(&facts, super::listing_state::KIND)?;
    let files_not_read = facts.i(ls, "files_not_read")?.unwrap_or(0);
    let imports_not_modelled = facts.i(ls, "imports_not_modelled")?.unwrap_or(0);
    let (view_entries, walk_gap) = collect_view_entries(&idx, p)?;

    let listing = if files_not_read > 0 {
        "file_not_read"
    } else if imports_not_modelled > 0 {
        "import_not_modelled"
    } else if walk_gap {
        "walk_not_read"
    } else if view_entries.is_empty() {
        "no_entry"
    } else {
        "closed"
    };

    let empty_keys = BTreeSet::new();
    let elev_keys = match &decl.keys {
        ElevKeys::Keys(ks) => ks,
        _ => &empty_keys,
    };

    // 3. Evaluate each resolved view entry (FBV or per-handler CBV)
    let mut drafts: Vec<Draft> = Vec::new();
    let mut session_violation = false;
    let mut orm_violation = false;
    let mut any_decorator_not_credited = false;
    let mut any_outside_form = false;
    let mut any_dynamic_session = false;
    let mut session_writer_count = 0usize;
    let mut wrapper_sites = BTreeSet::new();

    for ve in &view_entries {
        let Some(def) = idx.defs_by_id.get(&ve.def_id) else {
            continue;
        };

        let mut agg = HandlerOutcome::default();

        if ve.is_cbv {
            let Some((mro_classes, mro_order)) = idx.collect_cbv_mro(def)? else {
                any_outside_form = true;
                continue;
            };
            let mut seen_method_names = BTreeSet::new();
            let dispatch = mro_classes.iter().filter_map(|cls| idx.class_method(cls, "dispatch"))
                .map(|disp| dispatch_flow(&idx, disp)).find(|f| *f != DispatchFlow::Super);
            for cls in &mro_classes {
                for m in idx.class_methods(cls) {
                    if !CBV_HANDLER_METHODS.contains(&m.name)
                        || idx.class_method(cls, m.name).is_some_and(|active| active.id != m.id)
                        || !seen_method_names.insert(m.name) {
                        continue;
                    }
                    if m.name != "dispatch" {
                        match dispatch {
                            Some(DispatchFlow::Blocked) => continue,
                            Some(DispatchFlow::Unknown) => { any_outside_form = true; continue; }
                            _ => {}
                        }
                    }
                    let mut m_si = false;
                    let mut m_rg = GuardLevel::Missing;
                    let mut m_unplaced = false;
                    let mut m_denies_all = false;
                    evaluate_cbv_guards_for_method(
                        &idx,
                        def,
                        &ve.outer_decs,
                        m.name,
                        &mro_classes,
                        &mro_order,
                        &mut m_si,
                        &mut m_rg,
                        &mut m_unplaced,
                        &mut m_denies_all,
                    )?;
                    let mut mdecs = idx.decs_by_def.get(&m.id).cloned().unwrap_or_default();
                    mdecs.sort_by_key(|d| idx.facts.i(d, "index").ok().flatten().unwrap_or(999));
                    for dec in mdecs {
                        evaluate_decorator(&idx, m.path, dec, None, &mut m_si, &mut m_rg, &mut m_unplaced, &mut m_denies_all)?;
                    }
                    let mut visited = BTreeSet::new();
                    let mut mscan = WriteScan::new();
                    scan_function_writes(&idx, m, Some(def), elev_keys, 0, &mut visited, &mut mscan)?;
                    let h = eval_handler_outcome(&idx, m, &mscan, m_si, m_rg, m_unplaced, m_denies_all)?;

                    agg.has_session |= h.has_session;
                    agg.has_orm |= h.has_orm;
                    if let Some(wl) = h.earliest_write {
                        WriteScan::take_min(&mut agg.earliest_write, wl);
                    }
                    agg.session_violation |= h.session_violation;
                    agg.orm_violation |= h.orm_violation;
                    agg.session_guarded_writer |= h.session_guarded_writer;
                    agg.decorator_not_credited |= h.decorator_not_credited;
                    agg.outside_form |= h.outside_form;
                    agg.dynamic_session |= h.dynamic_session;
                    agg.unplaced_needed |= h.unplaced_needed;
                    agg.helper_unread |= h.helper_unread;
                    agg.signed_in = worst_signin(agg.signed_in, h.signed_in);
                    agg.role_guard = worst_role(agg.role_guard, h.role_guard);
                }
            }
        } else {
            let mut f_si = false;
            let mut f_rg = GuardLevel::Missing;
            let mut f_unplaced = false;
            let mut f_denies_all = false;
            let mut decs = idx.decs_by_def.get(&def.id).cloned().unwrap_or_default();
            decs.sort_by_key(|d| idx.facts.i(d, "index").ok().flatten().unwrap_or(999));
            let mut wrapper_line = None;
            let mut unread_decorators = 0;
            for (position, dec) in decs.into_iter().enumerate() {
                let mut unread = false;
                evaluate_decorator(&idx, def.path, dec, None, &mut f_si, &mut f_rg, &mut unread, &mut f_denies_all)?;
                if unread {
                    f_unplaced = true;
                    unread_decorators += 1;
                    if position == 0 { wrapper_line = pinned_wrapper_line(&idx, def, dec)?; }
                }
            }
            let mut visited = BTreeSet::new();
            let mut scan = WriteScan::new();
            scan_function_writes(&idx, def, None, elev_keys, 0, &mut visited, &mut scan)?;
            agg = eval_handler_outcome(&idx, def, &scan, f_si, f_rg, f_unplaced, f_denies_all)?;
            if f_unplaced && (agg.has_session || agg.has_orm) {
                let evidence = unread_decorators == 1 && ve.outer_decs.is_empty()
                    && !agg.has_orm && agg.session_guarded_writer && !agg.helper_unread
                    && !scan.session_lines.is_empty() && !f_denies_all
                    && super::kind_decl(given.kinds, ELEVATION_ASSUMPTION).is_some();
                if evidence && let Some(line) = wrapper_line {
                    wrapper_sites.insert((def.path, line));
                } else {
                    agg.decorator_not_credited = true;
                }
            }
        }

        if agg.dynamic_session {
            any_dynamic_session = true;
        }
        if agg.session_violation {
            session_violation = true;
        }
        if agg.orm_violation {
            orm_violation = true;
        }
        if agg.decorator_not_credited {
            any_decorator_not_credited = true;
        }
        if agg.outside_form {
            any_outside_form = true;
        }
        if agg.session_guarded_writer {
            session_writer_count += 1;
        }

        let elev_kind = match (agg.has_session, agg.has_orm) {
            (true, true) => "both",
            (true, false) => "session_write",
            (false, true) => "orm_write",
            (false, false) => "none",
        };
        let write_line = agg.earliest_write.map(int).unwrap_or(Value::Null);
        let signed_in = agg.signed_in.unwrap_or(SigninLevel::Unguarded);
        let eff_role = agg.role_guard.unwrap_or(GuardLevel::Missing);

        drafts.push(Draft::known(
            ELEVATION_ENTRY,
            vec![
                ("at", str_v(&ve.at)),
                ("route_value", str_v(ve.route_value)),
                ("view_kind", str_v(if ve.is_cbv { "cbv" } else { "fbv" })),
                ("elevation_kind", str_v(elev_kind)),
                ("write_line", write_line),
                ("signed_in", str_v(signed_in.word())),
                ("role_guard", str_v(eff_role.word())),
                ("unplaced_guard", str_v(if agg.unplaced_needed { "some" } else { "none" })),
                ("helper_unread", str_v(if agg.helper_unread { "some" } else { "none" })),
            ],
        ));
    }

    // 4. App summary fact (`django.elevation_app`)
    let violation = match (session_violation, orm_violation) {
        (true, true) => "both",
        (true, false) => "session",
        (false, true) => "orm",
        (false, false) => "none",
    };

    let model_state = match &decl.keys {
        ElevKeys::Malformed => "malformed",
        ElevKeys::Empty => {
            if decl.ident5_claimed {
                "claimed_no_keys"
            } else {
                "no_case"
            }
        }
        ElevKeys::Keys(_) => {
            if session_writer_count == 0 && !session_violation && !any_dynamic_session && !any_decorator_not_credited {
                "no_writers"
            } else {
                "ready"
            }
        }
    };

    let unresolved_kind = if any_decorator_not_credited {
        "decorator_not_credited"
    } else if any_outside_form || matches!(model_state, "malformed" | "claimed_no_keys" | "no_writers") {
        "outside_form"
    } else {
        "none"
    };

    let app = Draft::known(
        ELEVATION_APP,
        vec![
            ("doc", str_v("app")),
            ("settings_state", str_v(settings_state)),
            ("middleware_state", str_v(middleware_state)),
            ("signin_settings", str_v(signin_settings)),
            ("listing", str_v(listing)),
            ("model_state", str_v(model_state)),
            ("violation", str_v(violation)),
            ("unresolved_kind", str_v(unresolved_kind)),
        ],
    );
    if settings_state == "ready" && middleware_state == "ready" && signin_settings == "ready"
        && listing == "closed" && model_state == "ready" && violation == "none" && unresolved_kind == "none"
        && !wrapper_sites.is_empty() {
        let on = super::draft_id(given.kinds, &app)?;
        for (path, line) in wrapper_sites {
            drafts.push(Draft::known(ELEVATION_ASSUMPTION, vec![
                ("shape", str_v("django.elevation_wrapper")), ("path", str_v(path)),
                ("line", int(line)), ("on_kind", str_v(ELEVATION_APP)), ("on", str_v(&on)),
            ]));
        }
    }
    drafts.push(app);
    finish(given.kinds, drafts)
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn resolve_relative_module_handles_parent_dots() {
        assert_eq!(resolve_relative_module("webapp.urls", ".views"), "webapp.views");
        assert_eq!(resolve_relative_module("webapp.sub.urls", "..views"), "webapp.views");
        assert_eq!(resolve_relative_module("webapp.urls", "django.urls"), "django.urls");
    }

    #[test]
    fn role_pred_and_attr_match_expected_names() {
        assert!(is_role_attr("is_superuser"));
        assert!(is_role_attr("is_staff"));
        assert!(!is_role_attr("username"));
        assert!(principal_member("request.user", None));
        assert!(!principal_member("request.user.other", None));
    }

    #[test]
    fn parse_decl_model_reads_credentials_and_top_level() {
        let raw_cred = br#"{"schema":"assure.identity.declaration/v1","credentials":[{"id":"s1","elevation_keys":["sudo"]}]}"#;
        let dm = parse_decl_bytes(raw_cred);
        assert!(!dm.ident5_claimed);
        match dm.keys {
            ElevKeys::Keys(ks) => assert!(ks.contains("sudo")),
            other => panic!("expected Keys, got {other:?}"),
        }

        let raw_empty = br#"{"schema":"assure.identity.declaration/v1","credentials":"none","claims":["IDENT-5"]}"#;
        let dm2 = parse_decl_bytes(raw_empty);
        assert!(dm2.ident5_claimed);
        assert_eq!(dm2.keys, ElevKeys::Empty);
    }

    #[test]
    fn law2_guard_lattice_effective_beats_bypassed_and_unread() {
        let mut g = GuardLevel::Missing;
        merge_role_guard(&mut g, GuardLevel::Bypassed);
        assert_eq!(g, GuardLevel::Bypassed);
        merge_role_guard(&mut g, GuardLevel::Unread);
        assert_eq!(g, GuardLevel::Unread);
        merge_role_guard(&mut g, GuardLevel::Effective);
        assert_eq!(g, GuardLevel::Effective);
        merge_role_guard(&mut g, GuardLevel::Bypassed);
        assert_eq!(g, GuardLevel::Effective);
    }

    #[test]
    fn principal_and_attacker_request_classification() {
        assert!(is_django_attacker_request("request.GET.get"));
        assert!(is_django_attacker_request("request.POST"));
        assert!(!is_django_attacker_request("request.user.is_superuser"));
    }
}
