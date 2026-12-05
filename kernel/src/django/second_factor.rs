//! Django second-factor and credential-issuance rule maker: `django.second_factor` (IDENT-3).
//!
//! Verbatim requirement (`assure/checkers/identity/explore.py:81`):
//!   "For `session`: the identity key is written by exactly one route, enabled only in states holding a
//!    declared second-factor key when any is declared. For every other kind: every `credential_issue`
//!    transition is on a declared issuer route, and every issuer either reaches a declared credential
//!    check on every path or is a declared registration route."
//!
//! Hardened against Foundation 1 Laws 1-3:
//! - Constant-condition dead-branch elimination (`if False:` / `if True:` / `while False:`),
//! - Sound `try`/`except`/`finally` flow (`finally` executes from `pre_state.join(joined)`),
//! - Structured expression evaluation (`IfExp`, `BoolOp` short-circuiting, `Lambda` isolation, computed callees),
//! - Effective handler selection on single-base CBVs, including explicit in-repository parent calls and stock issuers,
//! - CBV class-decorator (`@method_decorator`) & base-class inspection + `as_view(...)` custom kwarg detection,
//! - Strict decorator return-value verification (dead wrapper returning `view` never grants credit),
//! - Unread external decorator discipline (never unearned `holds`/`no_case`, never false `disproven`),
//! - Inter-procedural helper propagation (`sf_written_in_route`, `sf_held`, `cred_checked`, `always_raises`,
//!   depth/cycle conservative `unreadable`, local aliasing, and 1-hop re-exports).

use std::collections::{BTreeMap, BTreeSet};

use super::{ACCEPTED, Draft, Facts, finish, int, str_v};
use crate::json::{self, Value};
use crate::k2::tree::Tree;
use crate::k2::NodeId;
use crate::trunk::step::{Handed, PyInput, Returned, Status, Stop};

pub const KIND: &str = "django.second_factor";
pub const ASSUMPTION_KIND: &str = "django.second_factor_assumption";

/// Dynamic forms that can hide arbitrary module imports or execution.
const DYNAMIC_IMPORT_FORMS: &[&str] = &[
    "import_module_call",
    "dunder_import_call",
    "exec_call",
    "eval_call",
    "import_door_site",
    "import_function_import_from",
    "import_door_import_from",
    "builtins_import",
];

/// Closed set of known external Django/DRF decorators that neither write identity keys nor enforce 2FA.
const KNOWN_BENIGN_EXT_DECORATORS: &[&str] = &[
    "functools.wraps",
    "django.views.decorators.http.require_POST",
    "django.views.decorators.http.require_GET",
    "django.views.decorators.http.require_http_methods",
    "django.views.decorators.http.require_safe",
    "django.views.decorators.csrf.csrf_exempt",
    "django.views.decorators.csrf.csrf_protect",
    "django.views.decorators.csrf.ensure_csrf_cookie",
    "django.views.decorators.csrf.requires_csrf_token",
    "django.views.decorators.cache.never_cache",
    "django.views.decorators.cache.cache_control",
    "django.views.decorators.cache.cache_page",
    "django.views.decorators.debug.sensitive_post_parameters",
    "django.views.decorators.debug.sensitive_variables",
    "django.contrib.auth.decorators.login_required",
    "rest_framework.decorators.api_view",
];

/// Closed set of known benign non-auth CBV base classes.
const KNOWN_BENIGN_CBV_BASES: &[&str] = &[
    "object",
    "django.views.View",
    "django.views.generic.View",
    "django.views.generic.base.View",
    "django.views.generic.TemplateView",
    "django.views.generic.base.TemplateView",
    "django.views.generic.FormView",
    "django.views.generic.edit.FormView",
    "django.views.generic.CreateView",
    "django.views.generic.edit.CreateView",
    "django.views.generic.UpdateView",
    "django.views.generic.edit.UpdateView",
    "django.views.generic.DetailView",
    "django.views.generic.ListView",
    "rest_framework.views.APIView",
    "rest_framework.generics.GenericAPIView",
];

/// Stock CBV `as_view(...)` keyword overrides that alter authentication/credential verification semantics.
const CBV_OVERRIDE_KWARGS: &[&str] = &[
    "serializer_class",
    "authentication_form",
    "form_class",
    "authentication_classes",
    "permission_classes",
];

/// Small closed set of pure stdlib/Django calls that do not write session keys or issue credentials.
const SAFE_INSPECT_CALLS: &[&str] = &[
    "len",
    "bool",
    "str",
    "repr",
    "dict",
    "list",
    "tuple",
    "set",
    "type",
    "isinstance",
    "print",
    "django.http.HttpResponse",
    "django.http.JsonResponse",
    "django.http.HttpResponseForbidden",
    "django.shortcuts.render",
    "django.shortcuts.redirect",
];

/// Third-party 2FA / OTP / token libraries with no archive-footed IDENT-3 premise (D-0482).
const UNFOOTED_2FA_OR_TOKEN_MODULES: &[&str] = &[
    "django_otp",
    "two_factor",
    "otp_totp",
    "otp_static",
    "otp_email",
    "otp_hotp",
    "pyotp",
    "onetimepass",
    "otpauth",
    "fido2",
    "webauthn",
    "jose",
];

/// Step entry point for `django.second_factor` (IDENT-3).
pub fn make(given: &Handed) -> Returned {
    if super::kind_decl(given.kinds, KIND).is_none() {
        return Ok(Vec::new());
    }
    let py = super::input(given)?;
    let facts = Facts::new(given);
    let mut analysis = Analysis::run(&facts, py)?;
    let site = if super::kind_decl(given.kinds, ASSUMPTION_KIND).is_some() {
        analysis.take_guarded_wrapper()
    } else {
        None
    };
    let draft = analysis.into_draft();
    let mut out = vec![draft];
    if out[0].get("outcome").as_str() == Some("holds") && let Some(site) = site {
        let on = super::draft_id(given.kinds, &out[0])?;
        out.push(Draft::known(ASSUMPTION_KIND, vec![
            ("shape", str_v("django.second_factor_wrapper")),
            ("path", str_v(&site.path)), ("line", int(site.line)),
            ("on_kind", str_v(KIND)), ("on", str_v(&on)),
        ]));
    }
    finish(given.kinds, out)
}

/// Whether a repository path is test-only.
pub fn is_test_path(path: &str) -> bool {
    let norm = path.replace('\\', "/");
    let parts: Vec<&str> = norm.split('/').filter(|s| !s.is_empty()).collect();
    if parts.is_empty() {
        return false;
    }
    for dir in &parts[..parts.len().saturating_sub(1)] {
        if *dir == "tests" || *dir == "test" || *dir == "__tests__" {
            return true;
        }
    }
    let file = parts[parts.len() - 1];
    file == "tests.py"
        || file == "conftest.py"
        || (file.starts_with("test_") && file.ends_with(".py"))
        || file.ends_with("_test.py")
}

/// Normalize Python package names per PEP 503 for matching `pysyn.pinned_package`.
fn norm_pkg(name: &str) -> String {
    let mut out = String::with_capacity(name.len());
    let mut prev_dash = false;
    for ch in name.chars() {
        if ch == '-' || ch == '_' || ch == '.' {
            if !prev_dash && !out.is_empty() {
                out.push('-');
                prev_dash = true;
            }
        } else {
            out.push(ch.to_ascii_lowercase());
            prev_dash = false;
        }
    }
    while out.ends_with('-') {
        out.pop();
    }
    out
}

#[derive(Clone, Copy, Debug, PartialEq, Eq, PartialOrd, Ord)]
enum CredLib {
    Django,
    PyJwt,
    Drf,
    SimpleJwt,
    ItsDangerous,
}

impl CredLib {
    fn as_str(self) -> &'static str {
        match self {
            CredLib::Django => "django",
            CredLib::PyJwt => "pyjwt",
            CredLib::Drf => "djangorestframework",
            CredLib::SimpleJwt => "djangorestframework-simplejwt",
            CredLib::ItsDangerous => "itsdangerous",
        }
    }

    fn is_footed_release(self, rel: &str) -> bool {
        match self {
            CredLib::Django => rel == "5.2" || (1..=19).any(|n| rel == format!("5.2.{n}")),
            CredLib::PyJwt => rel == "2.15.1",
            CredLib::Drf => rel == "3.16.1" || rel == "3.18.3",
            CredLib::SimpleJwt => rel == "5.5.1",
            CredLib::ItsDangerous => rel == "2.2.0",
        }
    }
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
enum ParentCbvKind {
    LoginView,
    SimpleJwtObtainPair,
    DrfObtainAuthToken,
}

#[derive(Clone, Debug)]
struct SessionWrite {
    path: String,
    line: i64,
    key: String,
    lib: CredLib,
    guarded: bool,
    poisoned_same_route: bool,
}

#[derive(Clone, Debug)]
struct CredIssue {
    path: String,
    line: i64,
    lib: CredLib,
    kind_label: &'static str,
    checked: bool,
}

#[derive(Clone, Debug)]
struct UnreadableSite {
    path: String,
    line: i64,
    reason: String,
}

#[derive(Clone, Debug)]
struct FlowState {
    req_param: Option<String>,
    sf_held: bool,
    sf_local_vars: BTreeSet<String>,
    sf_none_default_vars: BTreeSet<String>,
    sf_written_in_route: BTreeSet<String>,
    cred_check_vars: BTreeSet<String>,
    cred_checked: bool,
    local_signers: BTreeMap<String, CredLib>,
    session_aliases: BTreeSet<String>,
    login_aliases: BTreeSet<String>,
    jwt_encode_aliases: BTreeSet<String>,
    auth_aliases: BTreeSet<String>,
}

impl FlowState {
    fn initial(req_param: Option<String>, sf_held: bool, module_signers: &BTreeMap<String, CredLib>) -> Self {
        FlowState {
            req_param,
            sf_held,
            sf_local_vars: BTreeSet::new(),
            sf_none_default_vars: BTreeSet::new(),
            sf_written_in_route: BTreeSet::new(),
            cred_check_vars: BTreeSet::new(),
            cred_checked: false,
            local_signers: module_signers.clone(),
            session_aliases: BTreeSet::new(),
            login_aliases: BTreeSet::new(),
            jwt_encode_aliases: BTreeSet::new(),
            auth_aliases: BTreeSet::new(),
        }
    }

    fn join(&self, other: &Self) -> Self {
        let sf_local_vars = self
            .sf_local_vars
            .intersection(&other.sf_local_vars)
            .cloned()
            .collect();
        let sf_written_in_route = self
            .sf_written_in_route
            .union(&other.sf_written_in_route)
            .cloned()
            .collect();
        let cred_check_vars = self
            .cred_check_vars
            .intersection(&other.cred_check_vars)
            .cloned()
            .collect();
        let mut local_signers = self.local_signers.clone();
        for (k, v) in &other.local_signers {
            local_signers.entry(k.clone()).or_insert(*v);
        }
        FlowState {
            req_param: self.req_param.clone(),
            sf_held: self.sf_held && other.sf_held,
            sf_local_vars,
            sf_none_default_vars: self.sf_none_default_vars.intersection(&other.sf_none_default_vars).cloned().collect(),
            sf_written_in_route,
            cred_check_vars,
            cred_checked: self.cred_checked && other.cred_checked,
            local_signers,
            session_aliases: self.session_aliases.union(&other.session_aliases).cloned().collect(),
            login_aliases: self.login_aliases.union(&other.login_aliases).cloned().collect(),
            jwt_encode_aliases: self.jwt_encode_aliases.union(&other.jwt_encode_aliases).cloned().collect(),
            auth_aliases: self.auth_aliases.union(&other.auth_aliases).cloned().collect(),
        }
    }
}

#[derive(Clone, Debug)]
struct EvalResult {
    session_writes: Vec<SessionWrite>,
    cred_issues: Vec<CredIssue>,
    unreadable: Vec<UnreadableSite>,
    unfooted_libs: BTreeSet<String>,
    called_wrapped: bool,
    wrapped_always_sf_guarded: bool,
    has_unread_decorator: bool,
    wrapper_line: Option<i64>,
    sf_written_any: BTreeSet<String>,
    normal_return_states: Vec<FlowState>,
    raised: Vec<(Option<String>, FlowState)>,
    may_raise: bool,
}

impl EvalResult {
    fn new() -> Self {
        EvalResult {
            session_writes: Vec::new(),
            cred_issues: Vec::new(),
            unreadable: Vec::new(),
            unfooted_libs: BTreeSet::new(),
            called_wrapped: false,
            wrapped_always_sf_guarded: true,
            has_unread_decorator: false,
            wrapper_line: None,
            sf_written_any: BTreeSet::new(),
            normal_return_states: Vec::new(),
            raised: Vec::new(),
            may_raise: false,
        }
    }

    fn merge(&mut self, other: EvalResult) {
        self.session_writes.extend(other.session_writes);
        self.cred_issues.extend(other.cred_issues);
        self.raised.extend(other.raised);
        self.may_raise |= other.may_raise;
        self.unreadable.extend(other.unreadable);
        self.unfooted_libs.extend(other.unfooted_libs);
        self.sf_written_any.extend(other.sf_written_any);
        if other.has_unread_decorator {
            self.has_unread_decorator = true;
        }
        if other.called_wrapped {
            self.called_wrapped = true;
            if !other.wrapped_always_sf_guarded {
                self.wrapped_always_sf_guarded = false;
            }
        }
    }
}

struct DecoratorInfo {
    guards_sf: bool,
    always_denies: bool,
    session_writes: Vec<SessionWrite>,
    cred_issues: Vec<CredIssue>,
    unreadable: Vec<UnreadableSite>,
    unfooted_libs: BTreeSet<String>,
}

#[derive(Clone, Debug)]
struct DeclInfo {
    has_declared_session: bool,
    has_declared_nonsession: bool,
    session_identity_key: String,
    session_sf_keys: BTreeSet<String>,
    session_issuers: BTreeSet<String>,
    nonsession_issuers: BTreeSet<String>,
    top_issuers: BTreeSet<String>,
    registration_routes: BTreeSet<String>,
    credential_checks: BTreeSet<String>,
    requirements_file: String,
    declared_libraries: BTreeSet<String>,
}

fn extract_str_or_list(v: &Value, dst: &mut BTreeSet<String>) {
    match v {
        Value::Str(s) if !s.is_empty() => {
            dst.insert(s.clone());
        }
        Value::Arr(arr) => {
            for it in arr {
                if let Value::Str(s) = it {
                    if !s.is_empty() {
                        dst.insert(s.clone());
                    }
                }
            }
        }
        _ => {}
    }
}

fn parse_decl(bytes: &[u8]) -> DeclInfo {
    let mut info = DeclInfo {
        has_declared_session: false,
        has_declared_nonsession: false,
        session_identity_key: "_auth_user_id".to_string(),
        session_sf_keys: BTreeSet::new(),
        session_issuers: BTreeSet::new(),
        nonsession_issuers: BTreeSet::new(),
        top_issuers: BTreeSet::new(),
        registration_routes: BTreeSet::new(),
        credential_checks: BTreeSet::new(),
        requirements_file: "requirements.md".to_string(),
        declared_libraries: BTreeSet::new(),
    };
    let Ok(Value::Obj(obj)) = json::parse(bytes) else {
        return info;
    };

    if let Some(Value::Str(s)) = json::get(&obj, "session_identity_key") {
        if !s.is_empty() {
            info.session_identity_key = s.clone();
        }
    }
    if let Some(v) = json::get(&obj, "second_factor_keys") {
        extract_str_or_list(v, &mut info.session_sf_keys);
    }
    if let Some(v) = json::get(&obj, "identity_writers") {
        extract_str_or_list(v, &mut info.session_issuers);
    }
    if let Some(v) = json::get(&obj, "issuers") {
        extract_str_or_list(v, &mut info.top_issuers);
    }
    if let Some(v) = json::get(&obj, "registration_routes") {
        extract_str_or_list(v, &mut info.registration_routes);
    }
    if let Some(v) = json::get(&obj, "credential_checks") {
        extract_str_or_list(v, &mut info.credential_checks);
    }
    if let Some(Value::Str(s)) = json::get(&obj, "requirements_file") {
        if !s.is_empty() {
            info.requirements_file = s.clone();
        }
    }

    if let Some(Value::Arr(creds)) = json::get(&obj, "credentials") {
        for item in creds {
            let Value::Obj(m) = item else { continue };
            let kind = match json::get(m, "kind") {
                Some(Value::Str(s)) => s.as_str(),
                _ => "",
            };
            if kind == "session" {
                info.has_declared_session = true;
                if let Some(Value::Str(ik)) = json::get(m, "identity_key") {
                    if !ik.is_empty() {
                        info.session_identity_key = ik.clone();
                    }
                }
                if let Some(v) = json::get(m, "second_factor_keys") {
                    extract_str_or_list(v, &mut info.session_sf_keys);
                }
                if let Some(v) = json::get(m, "issuer") {
                    extract_str_or_list(v, &mut info.session_issuers);
                }
            } else if !kind.is_empty() {
                info.has_declared_nonsession = true;
                if let Some(v) = json::get(m, "issuer") {
                    extract_str_or_list(v, &mut info.nonsession_issuers);
                }
                if let Some(v) = json::get(m, "credential_checks") {
                    extract_str_or_list(v, &mut info.credential_checks);
                }
            }
        }
    }

    if let Some(Value::Arr(arr)) = json::get(&obj, "libraries") {
        for item in arr {
            match item {
                Value::Str(s) if !s.is_empty() => {
                    info.declared_libraries.insert(norm_pkg(s));
                }
                Value::Obj(m) => {
                    if let Some(Value::Str(s)) = json::get(m, "name") {
                        if !s.is_empty() {
                            info.declared_libraries.insert(norm_pkg(s));
                        }
                    }
                }
                _ => {}
            }
        }
    }

    info
}

fn check_ident3_claimed(py: &PyInput, req_file: &str) -> bool {
    for row in &py.loaded.sources.rows {
        if row.path == req_file {
            if let Some(bytes) = &row.bytes {
                if let Ok(text) = std::str::from_utf8(bytes) {
                    return text_claims_ident3(text);
                }
            }
        }
    }
    false
}

/// Detect whether a `requirements.md` document claims Django IDENT-3.
pub fn text_claims_ident3(text: &str) -> bool {
    for raw in text.lines() {
        let line = raw.trim().to_ascii_lowercase();
        if line.is_empty() || line.starts_with('#') {
            continue;
        }
        if contains_token(&line, "ident-3") {
            return true;
        }
        if (line.contains("second-factor") || line.contains("second factor"))
            && (line.contains("identity") || line.contains("session") || line.contains("credential"))
        {
            return true;
        }
    }
    false
}

fn contains_token(haystack: &str, needle: &str) -> bool {
    let bytes = haystack.as_bytes();
    let nlen = needle.len();
    let mut start = 0;
    while let Some(pos) = haystack[start..].find(needle) {
        let idx = start + pos;
        let left_ok = idx == 0 || !bytes[idx - 1].is_ascii_alphanumeric();
        let right_ok = idx + nlen == bytes.len() || !bytes[idx + nlen].is_ascii_alphanumeric();
        if left_ok && right_ok {
            return true;
        }
        start = idx + 1;
    }
    false
}

#[derive(Clone, Debug)]
struct UrlEntryRec {
    module: String,
    index: i64,
    path: String,
    line: i64,
    col: Option<i64>,
    route_value: String,
    target: String,
}

#[derive(Clone, Debug)]
struct ViewRefRec {
    binds_request: bool,
    qualified: String,
    def_path: String,
    def_line: i64,
}

#[derive(Clone, Debug)]
struct RouteReport {
    qualified: String,
    route_value: String,
    session_writes: Vec<SessionWrite>,
    cred_issues: Vec<CredIssue>,
    unreadable: Vec<UnreadableSite>,
    unfooted_libs: BTreeSet<String>,
    has_unread_decorator: bool,
    wrapper_line: Option<i64>,
}

struct Analysis<'a> {
    decl: DeclInfo,
    ident3_claimed: bool,
    pinned: BTreeMap<String, String>,
    path_to_mod: BTreeMap<&'a str, &'a str>,
    mod_to_path: BTreeMap<&'a str, &'a str>,
    imports: BTreeMap<&'a str, BTreeMap<String, String>>,
    trees: BTreeMap<&'a str, &'a Tree>,
    top_funcs: BTreeMap<&'a str, BTreeMap<String, NodeId>>,
    top_classes: BTreeMap<&'a str, BTreeMap<String, NodeId>>,
    module_signers: BTreeMap<&'a str, BTreeMap<String, CredLib>>,
    dyn_sites_by_file: BTreeMap<&'a str, Vec<(i64, String)>>,

    unread_files: Vec<String>,
    dynamic_import_files: Vec<String>,
    listing_closed: bool,
    listing_gaps: Vec<String>,
    url_entries: Vec<UrlEntryRec>,
    view_refs: BTreeMap<(String, i64), ViewRefRec>,

    global_unfooted: BTreeSet<String>,
    unresolved_views: Vec<String>,
    routes: Vec<RouteReport>,
}

impl<'a> Analysis<'a> {
    fn run(facts: &Facts<'a>, py: &'a PyInput) -> Result<Self, Stop> {
        let decl = parse_decl(&py.declaration);
        let ident3_claimed = check_ident3_claimed(py, &decl.requirements_file);
        let mut a = Analysis {
            decl,
            ident3_claimed,
            pinned: BTreeMap::new(),
            path_to_mod: BTreeMap::new(),
            mod_to_path: BTreeMap::new(),
            imports: BTreeMap::new(),
            trees: BTreeMap::new(),
            top_funcs: BTreeMap::new(),
            top_classes: BTreeMap::new(),
            module_signers: BTreeMap::new(),
            dyn_sites_by_file: BTreeMap::new(),
            unread_files: Vec::new(),
            dynamic_import_files: Vec::new(),
            listing_closed: false,
            listing_gaps: Vec::new(),
            url_entries: Vec::new(),
            view_refs: BTreeMap::new(),
            global_unfooted: BTreeSet::new(),
            unresolved_views: Vec::new(),
            routes: Vec::new(),
        };
        a.ingest(facts, py)?;
        a.scan_routes();
        Ok(a)
    }

    fn ingest(&mut self, facts: &Facts<'a>, py: &'a PyInput) -> Result<(), Stop> {
        for f in facts.of("pysyn.pinned_package") {
            if f.status == Status::Known {
                if let (Some(pkg), Some(rel)) = (facts.s(f, "package")?, facts.s(f, "release")?) {
                    self.pinned.entry(norm_pkg(pkg)).or_insert_with(|| rel.to_string());
                }
            }
        }

        for f in facts.of("pysyn.module_name") {
            if let (Some(p), Some(m)) = (facts.s(f, "path")?, facts.s(f, "module")?) {
                self.path_to_mod.insert(p, m);
                self.mod_to_path.insert(m, p);
            }
        }

        for o in facts.of("syn.file_outcome") {
            let Some(p) = facts.s(o, "path")? else {
                self.unread_files.push("<unnamed>".to_string());
                continue;
            };
            if !is_test_path(p) && facts.s(o, "outcome")? != Some(ACCEPTED) {
                self.unread_files.push(p.to_string());
            }
        }
        let gk = super::gap_kind(facts.kinds)?;
        let mut urlconf_gaps: Vec<String> = Vec::new();
        for g in facts.of(gk) {
            let Some(c) = facts.s(g, "construct")? else { continue };
            if matches!(
                c,
                "pysyn.walk_left_out" | "pysyn.file_not_read" | "pysyn.file_parse_failed" | "pysyn.file_not_decoded"
            ) {
                let p = facts.s(g, "withholds_path")?.unwrap_or("<input>");
                if (p == "<input>" || !is_test_path(p)) && !self.unread_files.iter().any(|x| x == p) {
                    self.unread_files.push(p.to_string());
                }
            }
            if let Some(wk) = facts.s(g, "withholds_kind")? {
                if matches!(
                    wk,
                    "django.urlconf_list"
                        | "django.url_entry"
                        | "django.include_edge"
                        | "django.decl_settings_module"
                        | "django.launcher_default"
                ) && !urlconf_gaps.iter().any(|x| x == c)
                {
                    urlconf_gaps.push(c.to_string());
                }
            }
        }
        let mut urlconf_count = 0usize;
        for _ in facts.of("django.urlconf_list") {
            urlconf_count += 1;
        }

        // Read URL entries first so `only_view_ref_gaps` verifies every entry has target "view" or "include".
        for ue in facts.of("django.url_entry") {
            let Some(module) = facts.s(ue, "module")? else { continue };
            let Some(index) = facts.i(ue, "index")? else { continue };
            let Some(path) = facts.s(ue, "path")? else { continue };
            let line = facts.i(ue, "line")?.unwrap_or(0);
            let col = facts.i(ue, "col")?;
            let route_value = facts.s(ue, "route_value")?.unwrap_or("").to_string();
            let target = facts.s(ue, "target")?.unwrap_or("").to_string();
            self.url_entries.push(UrlEntryRec {
                module: module.to_string(),
                index,
                path: path.to_string(),
                line,
                col,
                route_value,
                target,
            });
        }
        self.url_entries.sort_by(|a, b| a.module.cmp(&b.module).then(a.index.cmp(&b.index)));
        let all_entries_modeled = self
            .url_entries
            .iter()
            .all(|e| e.target == "view" || e.target == "include");

        let mut saw_listing = false;
        for ls in facts.of("django.listing_state") {
            saw_listing = true;
            let routes_read = facts.s(ls, "routes_read")?.unwrap_or("gap");
            let not_plain = facts.i(ls, "not_plain")?.unwrap_or(0);
            let repeated = facts.i(ls, "repeated")?.unwrap_or(0);
            let unviewed = facts.i(ls, "unviewed")?.unwrap_or(0);
            let other_views = facts.i(ls, "other_views")?.unwrap_or(0);
            let files_not_read = facts.i(ls, "files_not_read")?.unwrap_or(0);
            let imports_not_modelled = facts.i(ls, "imports_not_modelled")?.unwrap_or(0);
            let only_view_ref_gaps = routes_read == "gap"
                && urlconf_count > 0
                && urlconf_gaps.is_empty()
                && all_entries_modeled
                && not_plain == 0
                && repeated == 0
                && files_not_read == 0
                && imports_not_modelled == 0
                && (other_views > 0 || unviewed > 0);
            if routes_read != "complete" && !only_view_ref_gaps {
                self.listing_gaps.push(format!("routes_read={routes_read}"));
                for ug in &urlconf_gaps {
                    self.listing_gaps.push(ug.clone());
                }
            }
            if not_plain > 0 {
                self.listing_gaps.push(format!("not_plain={not_plain}"));
            }
            if repeated > 0 {
                self.listing_gaps.push(format!("repeated={repeated}"));
            }
            if files_not_read > 0 {
                self.listing_gaps.push(format!("files_not_read={files_not_read}"));
            }
            if imports_not_modelled > 0 {
                self.listing_gaps.push(format!("imports_not_modelled={imports_not_modelled}"));
            }
            self.listing_closed = self.listing_gaps.is_empty();
        }
        if !saw_listing {
            self.listing_closed = false;
            self.listing_gaps.push("django.listing_state absent".to_string());
        }

        let dispatch = super::route_order::effective(facts)?;
        for vr in facts.of("django.view_ref") {
            if facts.s(vr, "view_kind")? == Some("class_def") { continue; }
            let Some(module) = facts.s(vr, "module")? else { continue };
            let Some(index) = facts.i(vr, "index")? else { continue };
            let Some(qualified) = facts.s(vr, "qualified")? else { continue };
            let Some(def_path) = facts.s(vr, "def_path")? else { continue };
            let def_line = facts.i(vr, "def_line")?.unwrap_or(0);
            let ordinal = usize::try_from(index).map_err(|_| Stop)?;
            // Reached literals have no captures anywhere in the include chain.
            let binds_request = match dispatch.get(&(module, ordinal)) {
                Some(super::route_order::Dispatch::Reached) => super::route_order::takes_request_alone(
                    facts, facts.s(vr, "definition")?.ok_or(Stop)?,
                )?,
                _ => true,
            };
            self.view_refs.insert(
                (module.to_string(), index),
                ViewRefRec {
                    binds_request,
                    qualified: qualified.to_string(),
                    def_path: def_path.to_string(),
                    def_line,
                },
            );
        }

        for ds in facts.of("syn.dynamic_site") {
            let Some(p) = facts.s(ds, "path")? else { continue };
            if is_test_path(p) {
                continue;
            }
            let line = facts.i(ds, "line")?.unwrap_or(0);
            let form = facts.s(ds, "form")?.unwrap_or("").to_string();
            if DYNAMIC_IMPORT_FORMS.contains(&form.as_str())
                && !self.dynamic_import_files.iter().any(|x| x == p)
            {
                self.dynamic_import_files.push(p.to_string());
            }
            self.dyn_sites_by_file.entry(p).or_default().push((line, form));
        }

        for imp in facts.of("syn.import") {
            let Some(path) = facts.s(imp, "path")? else { continue };
            if is_test_path(path) {
                continue;
            }
            let form = facts.s(imp, "form")?.unwrap_or("");
            let module = facts.s(imp, "module")?.unwrap_or("");
            let imported = facts.s(imp, "imported")?.unwrap_or("");
            let local = facts.s(imp, "local")?.unwrap_or("");
            let level = facts.i(imp, "level")?.unwrap_or(0);
            let resolved_mod = self.resolve_relative_module(path, module, level);
            let is_from = matches!(form, "from_import" | "from_import_as");
            let target = if is_from {
                if resolved_mod.is_empty() {
                    imported.to_string()
                } else {
                    format!("{resolved_mod}.{imported}")
                }
            } else if matches!(form, "import" | "import_as") {
                resolved_mod.clone()
            } else {
                if let Some(u) = unfooted_lib_of(&resolved_mod) {
                    self.global_unfooted.insert(u);
                }
                continue;
            };
            if let Some(u) = unfooted_lib_of(&target) {
                self.global_unfooted.insert(u);
            }
            let local_name = if form == "import" {
                module.split('.').next().unwrap_or(module).to_string()
            } else if !local.is_empty() {
                local.to_string()
            } else if is_from {
                imported.to_string()
            } else {
                module.split('.').next().unwrap_or(module).to_string()
            };
            if !local_name.is_empty() && !target.is_empty() {
                if form == "import" && module.contains('.') {
                    self.imports.entry(path).or_default().insert(module.to_string(), module.to_string());
                    self.imports.entry(path).or_default().insert(local_name.clone(), local_name);
                } else {
                    self.imports.entry(path).or_default().insert(local_name, target);
                }
            }
        }

        for lib in &self.decl.declared_libraries {
            let u_name = lib.replace('-', "_");
            if let Some(u) = unfooted_lib_of(&u_name) {
                self.global_unfooted.insert(u);
            }
        }

        for (path, tid) in py.loaded.view.trees.iter() {
            if is_test_path(path) {
                continue;
            }
            let Some(tree) = py.loaded.arenas.get(tid) else { continue };
            self.trees.insert(path.as_str(), tree);
            let root = NodeId(0);
            if tree.ty(root) != "Module" {
                continue;
            }
            for stmt in tree.list(root, "body") {
                match tree.ty(stmt) {
                    "FunctionDef" | "AsyncFunctionDef" => {
                        if let Some(name) = tree.str_of(stmt, "name") {
                            self.top_funcs.entry(path.as_str()).or_default().insert(name.to_string(), stmt);
                        }
                    }
                    "ClassDef" => {
                        if let Some(name) = tree.str_of(stmt, "name") {
                            self.top_classes.entry(path.as_str()).or_default().insert(name.to_string(), stmt);
                        }
                    }
                    "Assign" => {
                        if let Some(val) = tree.node(stmt, "value") {
                            if let Some(lib) = self.signer_ctor_lib(path.as_str(), tree, val) {
                                for tgt in tree.list(stmt, "targets") {
                                    if tree.ty(tgt) == "Name" {
                                        if let Some(id) = tree.str_of(tgt, "id") {
                                            self.module_signers
                                                .entry(path.as_str())
                                                .or_default()
                                                .insert(id.to_string(), lib);
                                        }
                                    }
                                }
                            }
                        }
                    }
                    _ => {}
                }
            }
        }

        Ok(())
    }

    fn resolve_relative_module(&self, path: &str, module: &str, level: i64) -> String {
        if level <= 0 {
            return module.to_string();
        }
        let Some(cur_mod) = self.path_to_mod.get(path) else {
            return module.to_string();
        };
        let is_pkg = path.ends_with("/__init__.py") || path == "__init__.py";
        let mut parts: Vec<&str> = cur_mod.split('.').collect();
        let drop_count = if is_pkg { (level - 1) as usize } else { level as usize };
        if drop_count >= parts.len() {
            parts.clear();
        } else {
            parts.truncate(parts.len() - drop_count);
        }
        if !module.is_empty() {
            parts.extend(module.split('.'));
        }
        parts.join(".")
    }

    fn resolve_dotted(&self, path: &str, dotted: &str) -> String {
        let Some(fmap) = self.imports.get(path) else {
            return dotted.to_string();
        };
        if let Some(t) = fmap.get(dotted) {
            return t.clone();
        }
        let mut parts = dotted.splitn(2, '.');
        let head = parts.next().unwrap_or("");
        if let Some(target) = fmap.get(head) {
            if let Some(rest) = parts.next() {
                return format!("{target}.{rest}");
            }
            return target.clone();
        }
        dotted.to_string()
    }

    fn resolve_expr_symbol(&self, path: &str, tree: &Tree, n: NodeId) -> Option<String> {
        let dotted = expr_dotted(tree, n)?;
        Some(self.resolve_dotted(path, &dotted))
    }

    fn resolve_in_repo_func(&self, path: &str, tree: &Tree, callee: NodeId) -> Option<(&'a str, NodeId)> {
        let dotted = expr_dotted(tree, callee)?;
        if !dotted.contains('.') {
            if let Some(fmap) = self.top_funcs.get(path) {
                if let Some(&nid) = fmap.get(&dotted) {
                    if let Some((&kpath, _)) = self.trees.get_key_value(path) {
                        return Some((kpath, nid));
                    }
                }
            }
        }
        let mut cur = self.resolve_dotted(path, &dotted);
        for _ in 0..2 {
            if let Some((mod_part, fn_name)) = cur.rsplit_once('.') {
                if let Some(&tpath) = self.mod_to_path.get(mod_part) {
                    if let Some(fmap) = self.top_funcs.get(tpath) {
                        if let Some(&nid) = fmap.get(fn_name) {
                            return Some((tpath, nid));
                        }
                    }
                    if let Some(reexp) = self.imports.get(tpath).and_then(|m| m.get(fn_name)) {
                        if reexp != &cur {
                            cur = reexp.clone();
                            continue;
                        }
                    }
                }
            }
            break;
        }
        None
    }

    fn resolve_in_repo_class(&self, path: &str, sym: &str) -> Option<(&'a str, NodeId)> {
        if !sym.contains('.') {
            if let Some(cmap) = self.top_classes.get(path) {
                if let Some(&nid) = cmap.get(sym) {
                    if let Some((&kpath, _)) = self.trees.get_key_value(path) {
                        return Some((kpath, nid));
                    }
                }
            }
        }
        let mut cur = self.resolve_dotted(path, sym);
        for _ in 0..2 {
            if let Some((mod_part, cls_name)) = cur.rsplit_once('.') {
                if let Some(&tpath) = self.mod_to_path.get(mod_part) {
                    if let Some(cmap) = self.top_classes.get(tpath) {
                        if let Some(&nid) = cmap.get(cls_name) {
                            return Some((tpath, nid));
                        }
                    }
                    if let Some(reexp) = self.imports.get(tpath).and_then(|m| m.get(cls_name)) {
                        if reexp != &cur {
                            cur = reexp.clone();
                            continue;
                        }
                    }
                }
            }
            break;
        }
        None
    }

    fn signer_ctor_lib(&self, path: &str, tree: &Tree, expr: NodeId) -> Option<CredLib> {
        if tree.ty(expr) != "Call" {
            return None;
        }
        let func = tree.node(expr, "func")?;
        let sym = self.resolve_expr_symbol(path, tree, func)?;
        match sym.as_str() {
            "django.core.signing.Signer" | "django.core.signing.TimestampSigner" => Some(CredLib::Django),
            "itsdangerous.Serializer"
            | "itsdangerous.TimedSerializer"
            | "itsdangerous.URLSafeSerializer"
            | "itsdangerous.URLSafeTimedSerializer"
            | "itsdangerous.Signer"
            | "itsdangerous.TimestampSigner"
            | "itsdangerous.serializer.Serializer"
            | "itsdangerous.timed.TimedSerializer"
            | "itsdangerous.timed.TimestampSigner"
            | "itsdangerous.url_safe.URLSafeSerializer"
            | "itsdangerous.url_safe.URLSafeTimedSerializer" => Some(CredLib::ItsDangerous),
            _ => None,
        }
    }

    fn scan_routes(&mut self) {
        let entries = self.url_entries.clone();
        for entry in entries {
            if entry.target != "view" {
                continue;
            }
            if let Some(vr) = self.view_refs.get(&(entry.module.clone(), entry.index)).cloned() {
                let rep = self.analyze_fbv_by_ref(&vr, &entry.route_value);
                self.routes.push(rep);
            } else {
                self.analyze_other_view(&entry);
            }
        }
    }

    fn analyze_fbv_by_ref(&self, vr: &ViewRefRec, route_value: &str) -> RouteReport {
        let mut rep = RouteReport {
            qualified: vr.qualified.clone(),
            route_value: route_value.to_string(),
            session_writes: Vec::new(),
            cred_issues: Vec::new(),
            unreadable: Vec::new(),
            unfooted_libs: BTreeSet::new(),
            has_unread_decorator: false,
            wrapper_line: None,
        };
        if !vr.binds_request {
            rep.unreadable.push(UnreadableSite {
                path: vr.def_path.clone(), line: vr.def_line,
                reason: format!("{}:{}: literal URL arguments do not bind {}", vr.def_path, vr.def_line, vr.qualified),
            });
            return rep;
        }
        let Some((&kpath, &tree)) = self.trees.get_key_value(vr.def_path.as_str()) else {
            rep.unreadable.push(UnreadableSite {
                path: vr.def_path.clone(),
                line: vr.def_line,
                reason: format!("{}:{}: AST tree absent for view {}", vr.def_path, vr.def_line, vr.qualified),
            });
            return rep;
        };
        let fn_node = find_func_at_line(tree, vr.def_line).or_else(|| {
            let short = vr.qualified.rsplit('.').next().unwrap_or("");
            self.top_funcs.get(kpath).and_then(|m| m.get(short).copied())
        });
        let Some(fnode) = fn_node else {
            rep.unreadable.push(UnreadableSite {
                path: vr.def_path.clone(),
                line: vr.def_line,
                reason: format!("{}:{}: FunctionDef not located for {}", vr.def_path, vr.def_line, vr.qualified),
            });
            return rep;
        };
        let res = self.eval_function_route(kpath, tree, fnode, false, None, false);
        rep.session_writes = res.session_writes;
        rep.cred_issues = res.cred_issues;
        rep.unreadable = res.unreadable;
        rep.unfooted_libs = res.unfooted_libs;
        rep.has_unread_decorator = res.has_unread_decorator;
        rep.wrapper_line = res.wrapper_line;
        rep
    }

    fn as_view_override_kwarg(tree: &Tree, call_node: NodeId) -> Option<String> {
        for kw in tree.list(call_node, "keywords") {
            match tree.str_of(kw, "arg") {
                Some(k) if CBV_OVERRIDE_KWARGS.contains(&k) => return Some(k.to_string()),
                None => return Some("**kwargs".to_string()),
                _ => {}
            }
        }
        None
    }

    fn analyze_other_view(&mut self, entry: &UrlEntryRec) {
        let Some((&upath, &utree)) = self.trees.get_key_value(entry.path.as_str()) else {
            self.unresolved_views.push(format!("{}:{}: URLconf tree absent", entry.path, entry.line));
            return;
        };
        let Some(view_arg) = find_url_entry_view_arg(utree, entry.line, entry.col, &entry.route_value) else {
            self.unresolved_views.push(format!(
                "{}:{}: unable to read view argument for route {:?}",
                entry.path, entry.line, entry.route_value
            ));
            return;
        };

        // Case 1: `<Class>.as_view(...)`
        if utree.ty(view_arg) == "Call" {
            if let Some(func) = utree.node(view_arg, "func") {
                if utree.ty(func) == "Attribute" && utree.str_of(func, "attr") == Some("as_view") {
                    if let Some(cls_expr) = utree.node(func, "value") {
                        if let Some(sym) = self.resolve_expr_symbol(upath, utree, cls_expr) {
                            if let Some(u) = unfooted_lib_of(&sym) {
                                self.global_unfooted.insert(u);
                            }
                            let override_kw = Self::as_view_override_kwarg(utree, view_arg);
                            if sym == "django.contrib.auth.views.LoginView" {
                                if let Some(kw) = override_kw {
                                    self.unresolved_views.push(format!(
                                        "{}:{}: LoginView.as_view() overrides {}",
                                        entry.path, entry.line, kw
                                    ));
                                    return;
                                }
                                self.routes.push(RouteReport {
                                    qualified: sym,
                                    route_value: entry.route_value.clone(),
                                    session_writes: vec![SessionWrite {
                                        path: entry.path.clone(),
                                        line: entry.line,
                                        key: self.decl.session_identity_key.clone(),
                                        lib: CredLib::Django,
                                        guarded: false,
                                        poisoned_same_route: false,
                                    }],
                                    cred_issues: Vec::new(),
                                    unreadable: Vec::new(),
                                    unfooted_libs: BTreeSet::new(),
                                    has_unread_decorator: false,
                                    wrapper_line: None,
                                });
                                return;
                            }
                            if sym == "rest_framework_simplejwt.views.TokenObtainPairView" {
                                if let Some(kw) = override_kw {
                                    self.unresolved_views.push(format!(
                                        "{}:{}: TokenObtainPairView.as_view() overrides {}",
                                        entry.path, entry.line, kw
                                    ));
                                    return;
                                }
                                self.routes.push(RouteReport {
                                    qualified: sym,
                                    route_value: entry.route_value.clone(),
                                    session_writes: Vec::new(),
                                    cred_issues: vec![CredIssue {
                                        path: entry.path.clone(),
                                        line: entry.line,
                                        lib: CredLib::SimpleJwt,
                                        kind_label: "simplejwt.TokenObtainPairView",
                                        checked: true,
                                    }],
                                    unreadable: Vec::new(),
                                    unfooted_libs: BTreeSet::new(),
                                    has_unread_decorator: false,
                                    wrapper_line: None,
                                });
                                return;
                            }
                            if sym == "rest_framework.authtoken.views.ObtainAuthToken" {
                                if let Some(kw) = override_kw {
                                    self.unresolved_views.push(format!(
                                        "{}:{}: ObtainAuthToken.as_view() overrides {}",
                                        entry.path, entry.line, kw
                                    ));
                                    return;
                                }
                                self.routes.push(RouteReport {
                                    qualified: sym,
                                    route_value: entry.route_value.clone(),
                                    session_writes: Vec::new(),
                                    cred_issues: vec![CredIssue {
                                        path: entry.path.clone(),
                                        line: entry.line,
                                        lib: CredLib::Drf,
                                        kind_label: "drf.ObtainAuthToken",
                                        checked: true,
                                    }],
                                    unreadable: Vec::new(),
                                    unfooted_libs: BTreeSet::new(),
                                    has_unread_decorator: false,
                                    wrapper_line: None,
                                });
                                return;
                            }
                            if let Some((cpath, cnode)) = self.resolve_in_repo_class(upath, &sym) {
                                let mut rep = self.analyze_in_repo_cbv(
                                    cpath,
                                    cnode,
                                    &entry.route_value,
                                    &entry.path,
                                    entry.line,
                                );
                                if let Some(kw) = override_kw {
                                    rep.unreadable.push(UnreadableSite {
                                        path: entry.path.clone(),
                                        line: entry.line,
                                        reason: format!("{}:{}: {}.as_view() overrides {}", entry.path, entry.line, sym, kw),
                                    });
                                }
                                self.routes.push(rep);
                                return;
                            }
                            self.unresolved_views.push(format!(
                                "{}:{}: unresolved class-based view {}.as_view()",
                                entry.path, entry.line, sym
                            ));
                            return;
                        }
                    }
                }
            }
        }

        // Case 2: Bare symbol (`obtain_auth_token`, in-repo view function, etc.)
        if let Some(sym) = self.resolve_expr_symbol(upath, utree, view_arg) {
            if let Some(u) = unfooted_lib_of(&sym) {
                self.global_unfooted.insert(u);
            }
            if sym == "rest_framework.authtoken.views.obtain_auth_token" {
                self.routes.push(RouteReport {
                    qualified: sym,
                    route_value: entry.route_value.clone(),
                    session_writes: Vec::new(),
                    cred_issues: vec![CredIssue {
                        path: entry.path.clone(),
                        line: entry.line,
                        lib: CredLib::Drf,
                        kind_label: "drf.obtain_auth_token",
                        checked: true,
                    }],
                    unreadable: Vec::new(),
                    unfooted_libs: BTreeSet::new(),
                    has_unread_decorator: false,
                    wrapper_line: None,
                });
                return;
            }
            if let Some((fpath, fnode)) = self.resolve_in_repo_func(upath, utree, view_arg) {
                let ftree = self.trees[fpath];
                let res = self.eval_function_route(fpath, ftree, fnode, false, None, false);
                self.routes.push(RouteReport {
                    qualified: sym,
                    route_value: entry.route_value.clone(),
                    session_writes: res.session_writes,
                    cred_issues: res.cred_issues,
                    unreadable: res.unreadable,
                    unfooted_libs: res.unfooted_libs,
                    has_unread_decorator: res.has_unread_decorator,
                    wrapper_line: res.wrapper_line,
                });
                return;
            }
            self.unresolved_views.push(format!(
                "{}:{}: unresolved external view {}",
                entry.path, entry.line, sym
            ));
            return;
        }

        self.unresolved_views.push(format!(
            "{}:{}: non-symbolic view expression for route {:?}",
            entry.path, entry.line, entry.route_value
        ));
    }

    fn analyze_in_repo_cbv(
        &self,
        cpath: &'a str,
        cnode: NodeId,
        route_value: &str,
        urlconf_path: &str,
        urlconf_line: i64,
    ) -> RouteReport {
        let ctree = self.trees[cpath];
        let cls_name = ctree.str_of(cnode, "name").unwrap_or("<class>");
        let mod_name = self.path_to_mod.get(cpath).copied().unwrap_or("");
        let qualified = if mod_name.is_empty() {
            cls_name.to_string()
        } else {
            format!("{mod_name}.{cls_name}")
        };

        let mut total = EvalResult::new();

        // Inspect class decorators (e.g. @method_decorator(dec, name="dispatch"))
        let mut class_dispatch_sf_held = false;
        let mut class_post_sf_held = false;
        let mut class_always_denies_dispatch = false;
        for cdec in ctree.list(cnode, "decorator_list") {
            if class_always_denies_dispatch { break; }
            let is_call = ctree.ty(cdec) == "Call";
            let callee = if is_call {
                ctree.node(cdec, "func").unwrap_or(cdec)
            } else {
                cdec
            };
            let dline = ctree.line(cdec);
            let sym_opt = self.resolve_expr_symbol(cpath, ctree, callee);
            if let Some(sym) = &sym_opt {
                if let Some(u) = unfooted_lib_of(sym) {
                    total.unfooted_libs.insert(u);
                }
            }
            if is_call && sym_opt.as_deref() == Some("django.utils.decorators.method_decorator") {
                let args = ctree.list(cdec, "args");
                let kws = ctree.list(cdec, "keywords");
                let target_name: Option<&str> = kws
                    .iter()
                    .find(|&&kw| ctree.str_of(kw, "arg") == Some("name"))
                    .and_then(|&kw| ctree.node(kw, "value"))
                    .and_then(|v| const_str(ctree, v))
                    .or_else(|| args.get(1).and_then(|&a1| const_str(ctree, a1)));
                if let (Some(&inner_dec), Some(tname)) = (args.first(), target_name) {
                    let inner_is_call = ctree.ty(inner_dec) == "Call";
                    let inner_callee = if inner_is_call {
                        ctree.node(inner_dec, "func").unwrap_or(inner_dec)
                    } else {
                        inner_dec
                    };
                    if let Some((dpath, dnode)) = self.resolve_in_repo_func(cpath, ctree, inner_callee) {
                        let dinfo = self.inspect_in_repo_decorator(dpath, dnode, inner_is_call, class_dispatch_sf_held);
                        total.session_writes.extend(dinfo.session_writes);
                        total.cred_issues.extend(dinfo.cred_issues);
                        total.unreadable.extend(dinfo.unreadable);
                        total.unfooted_libs.extend(dinfo.unfooted_libs);
                        if tname == "dispatch" {
                            if dinfo.guards_sf {
                                class_dispatch_sf_held = true;
                            }
                            if dinfo.always_denies {
                                class_always_denies_dispatch = true;
                            }
                        } else if tname == "post" || tname == "form_valid" {
                            if dinfo.guards_sf {
                                class_post_sf_held = true;
                            }
                        }
                    } else {
                        let isym = self.resolve_expr_symbol(cpath, ctree, inner_callee);
                        if !isym.as_deref().is_some_and(|s| KNOWN_BENIGN_EXT_DECORATORS.contains(&s)) {
                            total.has_unread_decorator = true;
                            total.unreadable.push(UnreadableSite {
                                path: cpath.to_string(),
                                line: dline,
                                reason: format!("{cpath}:{dline}: unread method_decorator target"),
                            });
                        }
                    }
                } else {
                    total.has_unread_decorator = true;
                    total.unreadable.push(UnreadableSite {
                        path: cpath.to_string(),
                        line: dline,
                        reason: format!("{cpath}:{dline}: unreadable method_decorator arguments"),
                    });
                }
            } else {
                total.has_unread_decorator = true;
                total.unreadable.push(UnreadableSite {
                    path: cpath.to_string(),
                    line: dline,
                    reason: format!(
                        "{cpath}:{dline}: unread class decorator {}",
                        sym_opt.as_deref().unwrap_or("<expr>")
                    ),
                });
            }
        }

        // Read the nearest stock CBV base and mark unrecognized external bases.
        let mut parent_kind: Option<ParentCbvKind> = None;
        for base in ctree.list(cnode, "bases") {
            let bline = ctree.line(base);
            if let Some(bsym) = self.resolve_expr_symbol(cpath, ctree, base) {
                if let Some(u) = unfooted_lib_of(&bsym) {
                    total.unfooted_libs.insert(u);
                }
                if bsym == "django.contrib.auth.views.LoginView" {
                    parent_kind = Some(ParentCbvKind::LoginView);
                } else if bsym == "rest_framework_simplejwt.views.TokenObtainPairView" {
                    parent_kind = Some(ParentCbvKind::SimpleJwtObtainPair);
                } else if bsym == "rest_framework.authtoken.views.ObtainAuthToken" {
                    parent_kind = Some(ParentCbvKind::DrfObtainAuthToken);
                } else if KNOWN_BENIGN_CBV_BASES.contains(&bsym.as_str()) {
                    // known benign view base
                } else if self.resolve_in_repo_class(cpath, &bsym).is_some() {
                    // Read below through the effective single-base method chain.
                } else {
                    total.unreadable.push(UnreadableSite {
                        path: cpath.to_string(),
                        line: bline,
                        reason: format!("{cpath}:{bline}: unread external CBV base {bsym}"),
                    });
                }
            } else {
                total.unreadable.push(UnreadableSite {
                    path: cpath.to_string(),
                    line: bline,
                    reason: format!("{cpath}:{bline}: non-symbolic CBV base"),
                });
            }
        }

        // Also check class-body attribute overrides on stock auth CBVs (`serializer_class = ...`, `form_class = ...`)
        if parent_kind.is_some() {
            for stmt in ctree.list(cnode, "body") {
                if tree_assigns_any_name(ctree, stmt, CBV_OVERRIDE_KWARGS) {
                    let l = ctree.line(stmt);
                    total.unreadable.push(UnreadableSite {
                        path: cpath.to_string(),
                        line: l,
                        reason: format!("{cpath}:{l}: auth CBV subclass overrides serializer/form/auth attribute"),
                    });
                }
            }
        }

        if !class_always_denies_dispatch {
            let mut methods = BTreeMap::new();
            let mut current = Some((cpath, cnode));
            let mut visited_classes = BTreeSet::new();
            while let Some((owner, class)) = current {
                let tree = self.trees[owner];
                let bases = tree.list(class, "bases");
                if !visited_classes.insert((owner, class.0)) || bases.len() > 1
                    || (class != cnode || owner != cpath) && !tree.list(class, "decorator_list").is_empty() {
                    total.has_unread_decorator = true;
                    total.unreadable.push(UnreadableSite {
                        path: owner.to_string(), line: tree.line(class),
                        reason: format!("{owner}: class method resolution is outside the single-base form"),
                    });
                    break;
                }
                for method in tree.list(class, "body").into_iter().rev() {
                    if matches!(tree.ty(method), "FunctionDef" | "AsyncFunctionDef")
                        && let Some(name) = tree.str_of(method, "name") {
                        methods.entry(name).or_insert((owner, method));
                    }
                }
                let base = bases.first().and_then(|&base| self.resolve_expr_symbol(owner, tree, base));
                current = base.as_deref().and_then(|name| self.resolve_in_repo_class(owner, name));
                if current.is_none() && let Some(name) = base.as_deref() {
                    match name {
                        "django.contrib.auth.views.LoginView" => parent_kind = Some(ParentCbvKind::LoginView),
                        "rest_framework_simplejwt.views.TokenObtainPairView" => parent_kind = Some(ParentCbvKind::SimpleJwtObtainPair),
                        "rest_framework.authtoken.views.ObtainAuthToken" => parent_kind = Some(ParentCbvKind::DrfObtainAuthToken),
                        _ if !KNOWN_BENIGN_CBV_BASES.contains(&name) && (owner != cpath || class != cnode) => {
                            total.has_unread_decorator = true;
                            total.unreadable.push(UnreadableSite { path: owner.to_string(), line: tree.line(class),
                                reason: format!("{owner}: inherited external base {name} is unread") });
                        }
                        _ => {}
                    }
                }
            }
            let has_form_valid_or_post = ["post", "dispatch", "form_valid"].iter().any(|k| methods.contains_key(*k));
            // A custom dispatch replaces the stock method switch. Its own reachable writes are still read.
            let custom_dispatch = methods.contains_key("dispatch");
            for (name, (owner, method)) in &methods {
                if !matches!(*name, "post" | "get" | "put" | "patch" | "delete" | "dispatch" | "form_valid") {
                    continue;
                }
                if custom_dispatch && *name != "dispatch" {
                    continue;
                }
                if *name == "dispatch" && self.trees[owner].walk(*method).into_iter().any(|n| {
                    let tree = self.trees[owner];
                    tree.ty(n) == "Call" && tree.node(n, "func").and_then(|f| tree.node(f, "value"))
                        .is_some_and(|recv| tree.str_of(recv, "id") == Some("self"))
                }) {
                    total.has_unread_decorator = true;
                    total.unreadable.push(UnreadableSite { path: owner.to_string(), line: self.trees[owner].line(*method),
                        reason: format!("{owner}: custom dispatch calls a method selected on the instance") });
                }
                let dispatch_guard = class_dispatch_sf_held || (class_post_sf_held && matches!(*name, "post" | "form_valid"));
                total.merge(self.eval_function_route(owner, self.trees[owner], *method, true, parent_kind, dispatch_guard));
            }

            if !has_form_valid_or_post {
                match parent_kind {
                    Some(ParentCbvKind::LoginView) => {
                        total.session_writes.push(SessionWrite {
                            path: urlconf_path.to_string(),
                            line: urlconf_line,
                            key: self.decl.session_identity_key.clone(),
                            lib: CredLib::Django,
                            guarded: class_dispatch_sf_held || class_post_sf_held,
                            poisoned_same_route: false,
                        });
                    }
                    Some(ParentCbvKind::SimpleJwtObtainPair) => {
                        total.cred_issues.push(CredIssue {
                            path: urlconf_path.to_string(),
                            line: urlconf_line,
                            lib: CredLib::SimpleJwt,
                            kind_label: "simplejwt.TokenObtainPairView",
                            checked: true,
                        });
                    }
                    Some(ParentCbvKind::DrfObtainAuthToken) => {
                        total.cred_issues.push(CredIssue {
                            path: urlconf_path.to_string(),
                            line: urlconf_line,
                            lib: CredLib::Drf,
                            kind_label: "drf.ObtainAuthToken",
                            checked: true,
                        });
                    }
                    None => {}
                }
            }
        }

        RouteReport {
            qualified,
            route_value: route_value.to_string(),
            session_writes: total.session_writes,
            cred_issues: total.cred_issues,
            unreadable: total.unreadable,
            unfooted_libs: total.unfooted_libs,
            has_unread_decorator: total.has_unread_decorator,
            wrapper_line: None,
        }
    }

    fn eval_function_route(
        &self,
        path: &'a str,
        tree: &'a Tree,
        fn_node: NodeId,
        is_method: bool,
        cbv_parent: Option<ParentCbvKind>,
        inherited_sf_held: bool,
    ) -> EvalResult {
        let mut res = EvalResult::new();
        let mut dec_sf_held = inherited_sf_held;
        let decorators = tree.list(fn_node, "decorator_list");
        let single_bare_view_wrapper = !is_method && decorators.len() == 1;

        for dec in decorators {
            let is_call = tree.ty(dec) == "Call";
            let callee = if is_call {
                tree.node(dec, "func").unwrap_or(dec)
            } else {
                dec
            };
            let dline = tree.line(dec);
            let sym_opt = self.resolve_expr_symbol(path, tree, callee);
            if let Some(sym) = &sym_opt {
                if let Some(u) = unfooted_lib_of(sym) {
                    res.unfooted_libs.insert(u);
                }
            }
            if let Some((dpath, dnode)) = self.resolve_in_repo_func(path, tree, callee) {
                let dinfo = self.inspect_in_repo_decorator(dpath, dnode, is_call, dec_sf_held);
                res.session_writes.extend(dinfo.session_writes);
                res.cred_issues.extend(dinfo.cred_issues);
                res.unreadable.extend(dinfo.unreadable);
                res.unfooted_libs.extend(dinfo.unfooted_libs);
                if dinfo.guards_sf {
                    dec_sf_held = true;
                }
                if dinfo.always_denies {
                    return res;
                }
            } else {
                let benign = sym_opt
                    .as_deref()
                    .is_some_and(|s| KNOWN_BENIGN_EXT_DECORATORS.contains(&s));
                if !benign {
                    res.has_unread_decorator = true;
                    let bound_external = single_bare_view_wrapper && !is_call
                        && expr_dotted(tree, callee).and_then(|s| s.split('.').next().map(str::to_owned))
                            .is_some_and(|root| self.imports.get(path).is_some_and(|m| m.contains_key(&root)))
                        && sym_opt.as_deref().and_then(|s| s.rsplit_once('.'))
                            .is_some_and(|(module, _)| !self.mod_to_path.contains_key(module));
                    if bound_external { res.wrapper_line = Some(dline); }
                    res.unreadable.push(UnreadableSite {
                        path: path.to_string(),
                        line: dline,
                        reason: format!(
                            "{path}:{dline}: unread external decorator {}",
                            sym_opt.as_deref().unwrap_or("<expr>")
                        ),
                    });
                }
            }
        }


        self.collect_dyn_sites(path, tree, fn_node, &mut res);
        let req_param = if is_method {
            nth_param_name(tree, fn_node, 1)
        } else {
            nth_param_name(tree, fn_node, 0)
        };
        let empty_map = BTreeMap::new();
        let mod_signers = self.module_signers.get(path).unwrap_or(&empty_map);
        let init = FlowState::initial(req_param, dec_sf_held, mod_signers);
        let mut visited = BTreeSet::new();
        visited.insert((path.to_string(), fn_node.0));
        let body = tree.list(fn_node, "body");
        let _ = self.eval_stmts(path, tree, &body, init, None, cbv_parent, 0, &mut visited, &mut res);
        res
    }

    fn collect_dyn_sites(&self, path: &str, tree: &Tree, fn_node: NodeId, res: &mut EvalResult) {
        let Some(sites) = self.dyn_sites_by_file.get(path) else {
            return;
        };
        let Some([start_l, _, end_l, _]) = tree.pos(fn_node) else {
            return;
        };
        for (l, form) in sites {
            if *l >= start_l && *l <= end_l {
                res.unreadable.push(UnreadableSite {
                    path: path.to_string(),
                    line: *l,
                    reason: format!("{path}:{l}: dynamic call or lookup ({form}) in route/helper"),
                });
            }
        }
    }

    fn fn_strictly_returns_name(tree: &Tree, fn_node: NodeId, target_name: &str) -> bool {
        let body = tree.list(fn_node, "body");
        let mut saw_return = false;
        let mut ends_with_return = false;
        for (i, &stmt) in body.iter().enumerate() {
            match tree.ty(stmt) {
                "FunctionDef" | "AsyncFunctionDef" | "ClassDef" => continue,
                "Return" => {
                    let Some(val) = tree.node(stmt, "value") else {
                        return false;
                    };
                    if tree.ty(val) != "Name" || tree.str_of(val, "id") != Some(target_name) {
                        return false;
                    }
                    saw_return = true;
                    if i + 1 == body.len() {
                        ends_with_return = true;
                    }
                }
                _ => {
                    for n in tree.walk(stmt) {
                        if tree.ty(n) == "Return" {
                            let ok = tree
                                .node(n, "value")
                                .is_some_and(|v| tree.ty(v) == "Name" && tree.str_of(v, "id") == Some(target_name));
                            if !ok {
                                return false;
                            }
                            saw_return = true;
                        }
                    }
                }
            }
        }
        saw_return && ends_with_return
    }

    fn inspect_in_repo_decorator(
        &self,
        path: &'a str,
        dec_node: NodeId,
        is_call: bool,
        inherited_sf: bool,
    ) -> DecoratorInfo {
        let empty = DecoratorInfo {
            guards_sf: false,
            always_denies: false,
            session_writes: Vec::new(),
            cred_issues: Vec::new(),
            unreadable: Vec::new(),
            unfooted_libs: BTreeSet::new(),
        };
        let Some(&tree) = self.trees.get(path) else {
            return empty;
        };

        let wrapper_pair: Option<(NodeId, String)> = if !is_call {
            let view_param = nth_param_name(tree, dec_node, 0);
            let mut found = None;
            if let Some(vp) = view_param {
                for stmt in tree.list(dec_node, "body") {
                    let ty = tree.ty(stmt);
                    if ty == "FunctionDef" || ty == "AsyncFunctionDef" {
                        if let Some(wname) = tree.str_of(stmt, "name") {
                            if Self::fn_strictly_returns_name(tree, dec_node, wname) {
                                found = Some((stmt, vp));
                            }
                        }
                        break;
                    }
                }
            }
            found
        } else {
            let mut found = None;
            for stmt in tree.list(dec_node, "body") {
                let ty = tree.ty(stmt);
                if ty == "FunctionDef" || ty == "AsyncFunctionDef" {
                    let Some(dname) = tree.str_of(stmt, "name") else { continue };
                    if !Self::fn_strictly_returns_name(tree, dec_node, dname) {
                        continue;
                    }
                    let Some(vp) = nth_param_name(tree, stmt, 0) else { continue };
                    for sub in tree.list(stmt, "body") {
                        let sty = tree.ty(sub);
                        if sty == "FunctionDef" || sty == "AsyncFunctionDef" {
                            if let Some(wname) = tree.str_of(sub, "name") {
                                if Self::fn_strictly_returns_name(tree, stmt, wname) {
                                    found = Some((sub, vp));
                                }
                            }
                            break;
                        }
                    }
                    break;
                }
            }
            found
        };

        let Some((w_node, wrapped_name)) = wrapper_pair else {
            return empty;
        };

        let mut res = EvalResult::new();
        for wdec in tree.list(w_node, "decorator_list") {
            let wcallee = if tree.ty(wdec) == "Call" {
                tree.node(wdec, "func").unwrap_or(wdec)
            } else {
                wdec
            };
            let wsym = self.resolve_expr_symbol(path, tree, wcallee);
            if !wsym.as_deref().is_some_and(|s| KNOWN_BENIGN_EXT_DECORATORS.contains(&s)) {
                let l = tree.line(wdec);
                res.unreadable.push(UnreadableSite {
                    path: path.to_string(),
                    line: l,
                    reason: format!("{path}:{l}: unread decorator on wrapper"),
                });
            }
        }
        self.collect_dyn_sites(path, tree, w_node, &mut res);
        let mut visited = BTreeSet::new();
        visited.insert((path.to_string(), w_node.0));
        let req_param = nth_param_name(tree, w_node, 0);
        let empty_map = BTreeMap::new();
        let init = FlowState::initial(req_param, inherited_sf, self.module_signers.get(path).unwrap_or(&empty_map));
        let body = tree.list(w_node, "body");
        let fallthrough = self.eval_stmts(
            path,
            tree,
            &body,
            init,
            Some(wrapped_name.as_str()),
            None,
            0,
            &mut visited,
            &mut res,
        );
        let guards_sf = !self.decl.session_sf_keys.is_empty()
            && res.called_wrapped
            && res.wrapped_always_sf_guarded
            && res.unreadable.is_empty();
        let always_denies = !res.called_wrapped && fallthrough.is_none() && res.unreadable.is_empty();
        DecoratorInfo {
            guards_sf,
            always_denies,
            session_writes: res.session_writes,
            cred_issues: res.cred_issues,
            unreadable: res.unreadable,
            unfooted_libs: res.unfooted_libs,
        }
    }

    #[allow(clippy::too_many_arguments)]
    fn eval_stmts(
        &self,
        path: &'a str,
        tree: &'a Tree,
        stmts: &[NodeId],
        mut state: FlowState,
        wrapped_param: Option<&str>,
        cbv_parent: Option<ParentCbvKind>,
        depth: usize,
        visited: &mut BTreeSet<(String, u32)>,
        res: &mut EvalResult,
    ) -> Option<FlowState> {
        for &stmt in stmts {
            match tree.ty(stmt) {
                "FunctionDef" | "AsyncFunctionDef" | "ClassDef" => continue,
                "Assign" => {
                    let val_opt = tree.node(stmt, "value");
                    if let Some(val) = val_opt {
                        if self.eval_expr(path, tree, val, &mut state, wrapped_param, cbv_parent, depth, visited, res) {
                            return None;
                        }
                    }
                    for tgt in tree.list(stmt, "targets") {
                        self.handle_assign_target(path, tree, tgt, val_opt, &mut state, res);
                    }
                }
                "AnnAssign" => {
                    let val_opt = tree.node(stmt, "value");
                    if let Some(val) = val_opt {
                        if self.eval_expr(path, tree, val, &mut state, wrapped_param, cbv_parent, depth, visited, res) {
                            return None;
                        }
                    }
                    if let Some(tgt) = tree.node(stmt, "target") {
                        self.handle_assign_target(path, tree, tgt, val_opt, &mut state, res);
                    }
                }
                "AugAssign" => {
                    if let Some(val) = tree.node(stmt, "value") {
                        if self.eval_expr(path, tree, val, &mut state, wrapped_param, cbv_parent, depth, visited, res) {
                            return None;
                        }
                    }
                    if let Some(tgt) = tree.node(stmt, "target") {
                        self.handle_assign_target(path, tree, tgt, None, &mut state, res);
                    }
                }
                "Expr" => {
                    if let Some(val) = tree.node(stmt, "value") {
                        if self.eval_expr(path, tree, val, &mut state, wrapped_param, cbv_parent, depth, visited, res) {
                            return None;
                        }
                    }
                }
                "Return" => {
                    if let Some(val) = tree.node(stmt, "value") {
                        if self.eval_expr(path, tree, val, &mut state, wrapped_param, cbv_parent, depth, visited, res) {
                            return None;
                        }
                    }
                    res.normal_return_states.push(state);
                    return None;
                }
                "Raise" => {
                    let exc = tree.node(stmt, "exc");
                    let name = exc.and_then(|n| {
                        let ctor = if tree.ty(n) == "Call" { tree.node(n, "func")? } else { n };
                        self.resolve_expr_symbol(path, tree, ctor)
                    });
                    if let Some(n) = exc {
                        // A simple built-in exception constructor with literal arguments is itself resolved.
                        if tree.ty(n) != "Call" || !name.as_deref().is_some_and(known_exception)
                            || !tree.list(n, "args").iter().all(|&a| tree.ty(a) == "Constant")
                            || !tree.list(n, "keywords").is_empty() {
                            if self.eval_expr(path, tree, n, &mut state, wrapped_param, cbv_parent, depth, visited, res) {
                                return None;
                            }
                        }
                    }
                    res.raised.push((name, state));
                    return None;
                }
                "If" => {
                    let test_opt = tree.node(stmt, "test");
                    if let Some(t) = test_opt {
                        if self.eval_expr(path, tree, t, &mut state, wrapped_param, cbv_parent, depth, visited, res) {
                            return None;
                        }
                    }
                    let body = tree.list(stmt, "body");
                    let orelse = tree.list(stmt, "orelse");

                    // Foundation 1 Laws 1 & 2: prune dead branches on constant conditions.
                    if let Some(t) = test_opt {
                        if let Some(cb) = const_bool_truthiness(tree, t) {
                            if cb {
                                match self.eval_stmts(path, tree, &body, state, wrapped_param, cbv_parent, depth, visited, res) {
                                    None => return None,
                                    Some(s) => {
                                        state = s;
                                        continue;
                                    }
                                }
                            } else {
                                if orelse.is_empty() {
                                    continue;
                                }
                                match self.eval_stmts(path, tree, &orelse, state, wrapped_param, cbv_parent, depth, visited, res) {
                                    None => return None,
                                    Some(s) => {
                                        state = s;
                                        continue;
                                    }
                                }
                            }
                        }
                    }

                    let mut body_state = state.clone();
                    let mut else_state = state.clone();
                    if let Some(t) = test_opt {
                        if self.test_requires_sf_true(path, tree, t, &state) {
                            body_state.sf_held = true;
                        }
                        if self.test_false_guarantees_sf(path, tree, t, &state) {
                            else_state.sf_held = true;
                        }
                        if self.test_requires_cred_true(path, tree, t, &state) {
                            body_state.cred_checked = true;
                        }
                        if self.test_false_guarantees_cred(path, tree, t, &state) {
                            else_state.cred_checked = true;
                        }
                    }
                    let b_after = self.eval_stmts(
                        path,
                        tree,
                        &body,
                        body_state,
                        wrapped_param,
                        cbv_parent,
                        depth,
                        visited,
                        res,
                    );
                    let e_after = if orelse.is_empty() {
                        Some(else_state)
                    } else {
                        self.eval_stmts(
                            path,
                            tree,
                            &orelse,
                            else_state,
                            wrapped_param,
                            cbv_parent,
                            depth,
                            visited,
                            res,
                        )
                    };
                    match (b_after, e_after) {
                        (None, None) => return None,
                        (Some(b), None) => state = b,
                        (None, Some(e)) => state = e,
                        (Some(b), Some(e)) => state = b.join(&e),
                    }
                }
                "Try" | "TryStar" => {
                    let pre_state = state.clone();
                    let body = tree.list(stmt, "body");
                    let orelse = tree.list(stmt, "orelse");
                    let handlers = tree.list(stmt, "handlers");
                    let finalbody = tree.list(stmt, "finalbody");
                    let prior_raise = res.raised.len();
                    let prior_may_raise = std::mem::take(&mut res.may_raise);
                    let b_after = self.eval_stmts(
                        path,
                        tree,
                        &body,
                        pre_state.clone(),
                        wrapped_param,
                        cbv_parent,
                        depth,
                        visited,
                        res,
                    );
                    let raised = res.raised.split_off(prior_raise);
                    let uncertain_body = res.may_raise;
                    res.may_raise |= prior_may_raise;
                    let unresolved_handler = |res: &mut EvalResult| {
                        let line = tree.line(stmt);
                        res.unreadable.push(UnreadableSite { path: path.to_string(), line,
                            reason: format!("{path}:{line}: exception dispatch requires an unread exception type or source") });
                    };
                    if uncertain_body && !handlers.is_empty() { unresolved_handler(res); }
                    let try_after = match b_after {
                        Some(bs) if !orelse.is_empty() => self.eval_stmts(
                            path,
                            tree,
                            &orelse,
                            bs,
                            wrapped_param,
                            cbv_parent,
                            depth,
                            visited,
                            res,
                        ),
                        other => other,
                    };
                    let mut joined = try_after;
                    for (raised_name, thrown_state) in raised {
                        let mut selected = None;
                        for &handler in &handlers {
                            let matches = if tree.ty(stmt) == "TryStar" {
                                None
                            } else if let Some(ty) = tree.node(handler, "type") {
                                let types = if tree.ty(ty) == "Tuple" { tree.list(ty, "elts") } else { vec![ty] };
                                let mut matches = Some(false);
                                for typ in types {
                                    let check = self.resolve_expr_symbol(path, tree, typ)
                                        .zip(raised_name.as_ref())
                                        .and_then(|(caught, thrown)| exception_matches(thrown, &caught));
                                    if check == Some(true) { matches = Some(true); break; }
                                    if check.is_none() { matches = None; }
                                }
                                matches
                            } else {
                                Some(true)
                            };
                            match matches {
                                Some(true) => { selected = Some(handler); break; }
                                Some(false) => {}
                                None => { unresolved_handler(res); break; }
                            }
                        }
                        if let Some(handler) = selected {
                            let after = self.eval_stmts(path, tree, &tree.list(handler, "body"), thrown_state,
                                wrapped_param, cbv_parent, depth, visited, res);
                            joined = match (joined, after) {
                                (None, x) | (x, None) => x,
                                (Some(a), Some(b)) => Some(a.join(&b)),
                            };
                        } else {
                            res.raised.push((raised_name, thrown_state));
                        }
                    }
                    if !finalbody.is_empty() {
                        // Foundation 1 Law 1: `finally` executes even on exception/return exit from `try`!
                        let f_in = match &joined {
                            Some(j) => pre_state.join(j),
                            None => pre_state.clone(),
                        };
                        let f_after = self.eval_stmts(
                            path,
                            tree,
                            &finalbody,
                            f_in,
                            wrapped_param,
                            cbv_parent,
                            depth,
                            visited,
                            res,
                        );
                        if joined.is_none() || f_after.is_none() {
                            return None;
                        }
                        state = f_after.unwrap();
                    } else {
                        match joined {
                            None => return None,
                            Some(j) => state = j,
                        }
                    }
                }
                "With" | "AsyncWith" => {
                    for item in tree.list(stmt, "items") {
                        if let Some(ctx) = tree.node(item, "context_expr") {
                            if self.eval_expr(path, tree, ctx, &mut state, wrapped_param, cbv_parent, depth, visited, res) {
                                return None;
                            }
                        }
                    }
                    let body = tree.list(stmt, "body");
                    match self.eval_stmts(path, tree, &body, state, wrapped_param, cbv_parent, depth, visited, res) {
                        None => return None,
                        Some(s) => state = s,
                    }
                }
                "For" | "AsyncFor" | "While" => {
                    let test_opt = tree.node(stmt, "test");
                    if let Some(t) = test_opt {
                        if self.eval_expr(path, tree, t, &mut state, wrapped_param, cbv_parent, depth, visited, res) {
                            return None;
                        }
                    }
                    if let Some(it) = tree.node(stmt, "iter") {
                        if self.eval_expr(path, tree, it, &mut state, wrapped_param, cbv_parent, depth, visited, res) {
                            return None;
                        }
                    }
                    let body = tree.list(stmt, "body");
                    let orelse = tree.list(stmt, "orelse");
                    let skip_body = tree.ty(stmt) == "While"
                        && test_opt.is_some_and(|t| const_bool_truthiness(tree, t) == Some(false));
                    if !skip_body {
                        let _ = self.eval_stmts(path, tree, &body, state.clone(), wrapped_param, cbv_parent, depth, visited, res);
                    }
                    let _ = self.eval_stmts(path, tree, &orelse, state.clone(), wrapped_param, cbv_parent, depth, visited, res);
                }
                _ => {
                    for kid in tree.kids(stmt) {
                        let _ = self.eval_expr(path, tree, *kid, &mut state, wrapped_param, cbv_parent, depth, visited, res);
                    }
                }
            }
        }
        Some(state)
    }

    fn is_request_session(&self, tree: &Tree, n: NodeId, state: &FlowState) -> bool {
        if tree.ty(n) == "Name" {
            if let Some(id) = tree.str_of(n, "id") {
                if state.session_aliases.contains(id) {
                    return true;
                }
            }
        }
        if tree.ty(n) != "Attribute" || tree.str_of(n, "attr") != Some("session") {
            return false;
        }
        let Some(base) = tree.node(n, "value") else { return false };
        match tree.ty(base) {
            "Name" => {
                let id = tree.str_of(base, "id").unwrap_or("");
                id == "request" || state.req_param.as_deref() == Some(id)
            }
            "Attribute" => {
                tree.str_of(base, "attr") == Some("request")
                    && tree.node(base, "value").is_some_and(|v| tree.ty(v) == "Name" && tree.str_of(v, "id") == Some("self"))
            }
            _ => false,
        }
    }

    fn is_django_login(&self, path: &str, tree: &Tree, n: NodeId, state: &FlowState) -> bool {
        if tree.ty(n) == "Name" {
            if let Some(id) = tree.str_of(n, "id") {
                if state.login_aliases.contains(id) {
                    return true;
                }
            }
        }
        self.resolve_expr_symbol(path, tree, n).as_deref() == Some("django.contrib.auth.login")
    }

    fn is_jwt_encode(&self, path: &str, tree: &Tree, n: NodeId, state: &FlowState) -> bool {
        if tree.ty(n) == "Name" {
            if let Some(id) = tree.str_of(n, "id") {
                if state.jwt_encode_aliases.contains(id) {
                    return true;
                }
            }
        }
        matches!(
            self.resolve_expr_symbol(path, tree, n).as_deref(),
            Some("jwt.encode" | "jwt.api_jwt.encode")
        )
    }

    fn is_django_authenticate(&self, path: &str, tree: &Tree, n: NodeId, state: &FlowState) -> bool {
        if tree.ty(n) == "Name" {
            if let Some(id) = tree.str_of(n, "id") {
                if state.auth_aliases.contains(id) {
                    return true;
                }
            }
        }
        self.resolve_expr_symbol(path, tree, n).as_deref() == Some("django.contrib.auth.authenticate")
    }

    fn is_cred_check_call(&self, path: &str, tree: &Tree, expr: NodeId, state: &FlowState) -> bool {
        if tree.ty(expr) != "Call" {
            return false;
        }
        let Some(func) = tree.node(expr, "func") else { return false };
        if self.is_django_authenticate(path, tree, func, state) {
            return true;
        }
        if let Some(sym) = self.resolve_expr_symbol(path, tree, func) {
            if self.decl.credential_checks.contains(&sym) {
                return true;
            }
            if let Some(tail) = sym.rsplit('.').next() {
                if self.decl.credential_checks.contains(tail) {
                    return true;
                }
            }
        }
        if tree.ty(func) == "Attribute" {
            if let Some(attr) = tree.str_of(func, "attr") {
                if attr == "check_password" && !tree.list(expr, "args").is_empty() {
                    return true;
                }
                if self.decl.credential_checks.contains(attr) {
                    return true;
                }
            }
        }
        false
    }

    fn handle_assign_target(
        &self,
        path: &str,
        tree: &Tree,
        tgt: NodeId,
        val_opt: Option<NodeId>,
        state: &mut FlowState,
        res: &mut EvalResult,
    ) {
        match tree.ty(tgt) {
            "Subscript" => {
                if let Some(obj) = tree.node(tgt, "value") {
                    if self.is_request_session(tree, obj, state) {
                        let line = tree.line(tgt);
                        if let Some(slice) = tree.node(tgt, "slice") {
                            if let Some(k) = const_str(tree, slice) {
                                if self.decl.session_sf_keys.contains(k) {
                                    state.sf_written_in_route.insert(k.to_string());
                                    res.sf_written_any.insert(k.to_string());
                                }
                                if k == self.decl.session_identity_key {
                                    res.session_writes.push(SessionWrite {
                                        path: path.to_string(),
                                        line,
                                        key: k.to_string(),
                                        lib: CredLib::Django,
                                        guarded: state.sf_held,
                                        poisoned_same_route: !state.sf_written_in_route.is_empty() && !state.sf_held,
                                    });
                                }
                            } else {
                                res.unreadable.push(UnreadableSite {
                                    path: path.to_string(),
                                    line,
                                    reason: format!("{path}:{line}: dynamic request.session key write"),
                                });
                            }
                        }
                    }
                }
            }
            "Name" => {
                if let Some(name) = tree.str_of(tgt, "id") {
                    state.sf_local_vars.remove(name);
                    state.sf_none_default_vars.remove(name);
                    state.cred_check_vars.remove(name);
                    state.local_signers.remove(name);
                    state.session_aliases.remove(name);
                    state.login_aliases.remove(name);
                    state.jwt_encode_aliases.remove(name);
                    state.auth_aliases.remove(name);
                    if let Some(val) = val_opt {
                        if self.session_get_sf_key(tree, val, state).is_some() {
                            state.sf_local_vars.insert(name.to_string());
                            if self.sf_none_when_absent(tree, val, state) { state.sf_none_default_vars.insert(name.to_string()); }
                        }
                        if self.is_cred_check_call(path, tree, val, state) {
                            state.cred_check_vars.insert(name.to_string());
                        }
                        if let Some(lib) = self.signer_ctor_lib(path, tree, val) {
                            state.local_signers.insert(name.to_string(), lib);
                        }
                        if self.is_request_session(tree, val, state) {
                            state.session_aliases.insert(name.to_string());
                        }
                        if self.is_django_login(path, tree, val, state) {
                            state.login_aliases.insert(name.to_string());
                        }
                        if self.is_jwt_encode(path, tree, val, state) {
                            state.jwt_encode_aliases.insert(name.to_string());
                        }
                        if self.is_django_authenticate(path, tree, val, state) {
                            state.auth_aliases.insert(name.to_string());
                        }
                    }
                }
            }
            "Tuple" | "List" => {
                for elt in tree.list(tgt, "elts") {
                    self.handle_assign_target(path, tree, elt, None, state, res);
                }
            }
            _ => {}
        }
    }

    /// Structured Python expression evaluator. Returns `true` iff this expression unconditionally raises/exits.
    #[allow(clippy::too_many_arguments)]
    fn eval_expr(
        &self,
        path: &'a str,
        tree: &'a Tree,
        expr: NodeId,
        state: &mut FlowState,
        wrapped_param: Option<&str>,
        cbv_parent: Option<ParentCbvKind>,
        depth: usize,
        visited: &mut BTreeSet<(String, u32)>,
        res: &mut EvalResult,
    ) -> bool {
        if matches!(tree.ty(expr), "Call" | "Attribute" | "Subscript" | "BinOp" | "Await") {
            res.may_raise = true;
        }
        match tree.ty(expr) {
            "Lambda" => {
                if let Some(body) = tree.node(expr, "body") {
                    for n in tree.walk(body) {
                        if self.is_request_session(tree, n, state)
                            || self.is_django_login(path, tree, n, state)
                            || self.is_jwt_encode(path, tree, n, state)
                        {
                            let l = tree.line(expr);
                            res.unreadable.push(UnreadableSite {
                                path: path.to_string(),
                                line: l,
                                reason: format!("{path}:{l}: lambda referencing session, login, or token issuer"),
                            });
                            break;
                        }
                    }
                }
                false
            }
            "IfExp" => {
                let test_opt = tree.node(expr, "test");
                if let Some(t) = test_opt {
                    if self.eval_expr(path, tree, t, state, wrapped_param, cbv_parent, depth, visited, res) {
                        return true;
                    }
                    if let Some(cb) = const_bool_truthiness(tree, t) {
                        let branch = if cb { tree.node(expr, "body") } else { tree.node(expr, "orelse") };
                        return branch.is_some_and(|b| {
                            self.eval_expr(path, tree, b, state, wrapped_param, cbv_parent, depth, visited, res)
                        });
                    }
                }
                let mut body_state = state.clone();
                let mut else_state = state.clone();
                if let Some(t) = test_opt {
                    if self.test_requires_sf_true(path, tree, t, state) {
                        body_state.sf_held = true;
                    }
                    if self.test_false_guarantees_sf(path, tree, t, state) {
                        else_state.sf_held = true;
                    }
                    if self.test_requires_cred_true(path, tree, t, state) {
                        body_state.cred_checked = true;
                    }
                    if self.test_false_guarantees_cred(path, tree, t, state) {
                        else_state.cred_checked = true;
                    }
                }
                let b_exit = tree.node(expr, "body").is_some_and(|b| {
                    self.eval_expr(path, tree, b, &mut body_state, wrapped_param, cbv_parent, depth, visited, res)
                });
                let e_exit = tree.node(expr, "orelse").is_some_and(|e| {
                    self.eval_expr(path, tree, e, &mut else_state, wrapped_param, cbv_parent, depth, visited, res)
                });
                match (b_exit, e_exit) {
                    (true, true) => true,
                    (true, false) => {
                        *state = else_state;
                        false
                    }
                    (false, true) => {
                        *state = body_state;
                        false
                    }
                    (false, false) => {
                        *state = body_state.join(&else_state);
                        false
                    }
                }
            }
            "BoolOp" => {
                let op_ty = tree.node(expr, "op").map(|o| tree.ty(o)).unwrap_or("");
                let vals = tree.list(expr, "values");
                if vals.is_empty() {
                    return false;
                }
                if self.eval_expr(path, tree, vals[0], state, wrapped_param, cbv_parent, depth, visited, res) {
                    return true;
                }
                let mut cur = state.clone();
                for i in 0..vals.len().saturating_sub(1) {
                    if op_ty == "And" {
                        if self.test_requires_sf_true(path, tree, vals[i], &cur) {
                            cur.sf_held = true;
                        }
                        if self.test_requires_cred_true(path, tree, vals[i], &cur) {
                            cur.cred_checked = true;
                        }
                    } else if op_ty == "Or" {
                        if self.test_false_guarantees_sf(path, tree, vals[i], &cur) {
                            cur.sf_held = true;
                        }
                        if self.test_false_guarantees_cred(path, tree, vals[i], &cur) {
                            cur.cred_checked = true;
                        }
                    }
                    let _ = self.eval_expr(path, tree, vals[i + 1], &mut cur, wrapped_param, cbv_parent, depth, visited, res);
                    state.sf_written_in_route.extend(cur.sf_written_in_route.iter().cloned());
                }
                false
            }
            "Call" => {
                let Some(func) = tree.node(expr, "func") else {
                    return false;
                };
                let line = tree.line(expr);
                if !matches!(tree.ty(func), "Name" | "Attribute") {
                    if self.eval_expr(path, tree, func, state, wrapped_param, cbv_parent, depth, visited, res) {
                        return true;
                    }
                } else if tree.ty(func) == "Attribute" {
                    if let Some(recv) = tree.node(func, "value") {
                        if self.eval_expr(path, tree, recv, state, wrapped_param, cbv_parent, depth, visited, res) {
                            return true;
                        }
                    }
                }
                let args = tree.list(expr, "args");
                let kws = tree.list(expr, "keywords");
                for &a in &args {
                    if self.eval_expr(path, tree, a, state, wrapped_param, cbv_parent, depth, visited, res) {
                        return true;
                    }
                }
                for &kw in &kws {
                    if let Some(v) = tree.node(kw, "value") {
                        if self.eval_expr(path, tree, v, state, wrapped_param, cbv_parent, depth, visited, res) {
                            return true;
                        }
                    }
                }

                // 1. Wrapped view call in decorator wrapper
                if let Some(wp) = wrapped_param {
                    if tree.ty(func) == "Name" && tree.str_of(func, "id") == Some(wp) {
                        res.called_wrapped = true;
                        if !state.sf_held {
                            res.wrapped_always_sf_guarded = false;
                        }
                    }
                }

                // 2. Symbol-based detection
                let sym_opt = self.resolve_expr_symbol(path, tree, func);
                if let Some(sym) = &sym_opt {
                    if let Some(u) = unfooted_lib_of(sym) {
                        res.unfooted_libs.insert(u);
                    }
                }
                if self.is_django_login(path, tree, func, state) {
                    res.session_writes.push(SessionWrite {
                        path: path.to_string(),
                        line,
                        key: self.decl.session_identity_key.clone(),
                        lib: CredLib::Django,
                        guarded: state.sf_held,
                        poisoned_same_route: !state.sf_written_in_route.is_empty() && !state.sf_held,
                    });
                    return false;
                }
                if self.is_jwt_encode(path, tree, func, state) {
                    res.cred_issues.push(CredIssue {
                        path: path.to_string(),
                        line,
                        lib: CredLib::PyJwt,
                        kind_label: "pyjwt.encode",
                        checked: state.cred_checked,
                    });
                    return false;
                }
                if let Some(sym) = &sym_opt {
                    if matches!(
                        sym.as_str(),
                        "rest_framework_simplejwt.tokens.RefreshToken.for_user"
                            | "rest_framework_simplejwt.tokens.AccessToken.for_user"
                            | "rest_framework_simplejwt.tokens.SlidingToken.for_user"
                    ) {
                        res.cred_issues.push(CredIssue {
                            path: path.to_string(),
                            line,
                            lib: CredLib::SimpleJwt,
                            kind_label: "simplejwt.for_user",
                            checked: state.cred_checked,
                        });
                        return false;
                    }
                    if matches!(
                        sym.as_str(),
                        "rest_framework.authtoken.models.Token.objects.create"
                            | "rest_framework.authtoken.models.Token.objects.get_or_create"
                    ) {
                        res.cred_issues.push(CredIssue {
                            path: path.to_string(),
                            line,
                            lib: CredLib::Drf,
                            kind_label: "drf.Token.objects",
                            checked: state.cred_checked,
                        });
                        return false;
                    }
                    if sym == "django.core.signing.dumps" {
                        res.cred_issues.push(CredIssue {
                            path: path.to_string(),
                            line,
                            lib: CredLib::Django,
                            kind_label: "django.core.signing.dumps",
                            checked: state.cred_checked,
                        });
                        return false;
                    }
                }

                // 3. Attribute-based detection
                if tree.ty(func) == "Attribute" {
                    let attr = tree.str_of(func, "attr").unwrap_or("");
                    if let Some(recv) = tree.node(func, "value") {
                        if tree.ty(recv) == "Call" && tree.list(recv, "args").is_empty()
                            && tree.node(recv, "func").is_some_and(|f| tree.str_of(f, "id") == Some("super"))
                            && let Some(class) = self.top_classes.get(path).and_then(|classes| {
                                classes.values().find(|&&c| tree.list(c, "body").iter()
                                    .any(|m| visited.contains(&(path.to_string(), m.0))))
                            }) {
                            let mut bases = tree.list(*class, "bases");
                            let mut owner = path;
                            let mut owner_tree = tree;
                            let mut seen = BTreeSet::new();
                            while let [base] = bases.as_slice() {
                                let Some((base_path, base_class)) = self.resolve_expr_symbol(owner, owner_tree, *base)
                                    .and_then(|sym| self.resolve_in_repo_class(owner, &sym)) else { break };
                                if !seen.insert((base_path, base_class.0)) { break; }
                                owner = base_path;
                                owner_tree = self.trees[owner];
                                if let Some(method) = owner_tree.list(base_class, "body").into_iter().rev()
                                    .find(|&m| matches!(owner_tree.ty(m), "FunctionDef" | "AsyncFunctionDef")
                                        && owner_tree.str_of(m, "name") == Some(attr)) {
                                    if depth >= 8 || !owner_tree.list(method, "decorator_list").is_empty()
                                        || visited.contains(&(owner.to_string(), method.0))
                                        || !args.first().is_some_and(|&a| tree.ty(a) == "Name"
                                            && tree.str_of(a, "id") == state.req_param.as_deref()) {
                                        res.unreadable.push(UnreadableSite { path: path.to_string(), line,
                                            reason: format!("{path}:{line}: unresolved parent method invocation") });
                                        return false;
                                    }
                                    let mut parent_state = state.clone();
                                    parent_state.req_param = nth_param_name(owner_tree, method, 1);
                                    let mut parent_visited = BTreeSet::from([(owner.to_string(), method.0)]);
                                    let mut sub = EvalResult::new();
                                    let fallthrough = self.eval_stmts(owner, owner_tree, &owner_tree.list(method, "body"),
                                        parent_state, None, cbv_parent, depth + 1, &mut parent_visited, &mut sub);
                                    let exits = fallthrough.is_none() && sub.normal_return_states.is_empty() && sub.unreadable.is_empty();
                                    state.sf_written_in_route.extend(sub.sf_written_any.iter().cloned());
                                    res.merge(sub);
                                    return exits;
                                }
                                bases = owner_tree.list(base_class, "bases");
                            }
                            if attr == "dispatch" && cbv_parent.is_none() {
                                res.unreadable.push(UnreadableSite { path: path.to_string(), line,
                                    reason: format!("{path}:{line}: delegated framework dispatch selects an unread handler") });
                            }
                        }
                        // 3a. Scoped `super().form_valid(...)` / `super().post(...)` / `super().dispatch(...)`
                        //     STRICTLY when inside a matching stock auth CBV subclass (fixes false positives on FormView!).
                        if matches!(attr, "form_valid" | "post" | "dispatch") && tree.ty(recv) == "Call" {
                            if let Some(sf) = tree.node(recv, "func") {
                                if tree.ty(sf) == "Name" && tree.str_of(sf, "id") == Some("super") {
                                    match cbv_parent {
                                        Some(ParentCbvKind::LoginView) => {
                                            res.session_writes.push(SessionWrite {
                                                path: path.to_string(),
                                                line,
                                                key: self.decl.session_identity_key.clone(),
                                                lib: CredLib::Django,
                                                guarded: state.sf_held,
                                                poisoned_same_route: !state.sf_written_in_route.is_empty() && !state.sf_held,
                                            });
                                            return false;
                                        }
                                        Some(ParentCbvKind::SimpleJwtObtainPair) if attr != "form_valid" => {
                                            res.cred_issues.push(CredIssue {
                                                path: path.to_string(),
                                                line,
                                                lib: CredLib::SimpleJwt,
                                                kind_label: "simplejwt.TokenObtainPairView",
                                                checked: true,
                                            });
                                            return false;
                                        }
                                        Some(ParentCbvKind::DrfObtainAuthToken) if attr != "form_valid" => {
                                            res.cred_issues.push(CredIssue {
                                                path: path.to_string(),
                                                line,
                                                lib: CredLib::Drf,
                                                kind_label: "drf.ObtainAuthToken",
                                                checked: true,
                                            });
                                            return false;
                                        }
                                        _ => {}
                                    }
                                }
                            }
                        }

                        // 3b. Inline or bound signer/serializer
                        if matches!(attr, "sign" | "sign_object" | "dumps") {
                            if let Some(lib) = self.signer_ctor_lib(path, tree, recv) {
                                let label = match lib {
                                    CredLib::Django => "django.core.signing.sign",
                                    CredLib::ItsDangerous => "itsdangerous.dumps",
                                    _ => "signed_token",
                                };
                                res.cred_issues.push(CredIssue {
                                    path: path.to_string(),
                                    line,
                                    lib,
                                    kind_label: label,
                                    checked: state.cred_checked,
                                });
                                return false;
                            }
                            if tree.ty(recv) == "Name" {
                                if let Some(vname) = tree.str_of(recv, "id") {
                                    if let Some(&lib) = state.local_signers.get(vname) {
                                        let label = match lib {
                                            CredLib::Django => "django.core.signing.sign",
                                            CredLib::ItsDangerous => "itsdangerous.dumps",
                                            _ => "signed_token",
                                        };
                                        res.cred_issues.push(CredIssue {
                                            path: path.to_string(),
                                            line,
                                            lib,
                                            kind_label: label,
                                            checked: state.cred_checked,
                                        });
                                        return false;
                                    }
                                }
                            }
                        }

                        // 3c. `request.session.setdefault` / `request.session.update`
                        if self.is_request_session(tree, recv, state) {
                            if attr == "setdefault" {
                                if let Some(&a0) = args.first() {
                                    if let Some(k) = const_str(tree, a0) {
                                        if self.decl.session_sf_keys.contains(k) {
                                            state.sf_written_in_route.insert(k.to_string());
                                            res.sf_written_any.insert(k.to_string());
                                        }
                                        if k == self.decl.session_identity_key {
                                            res.session_writes.push(SessionWrite {
                                                path: path.to_string(),
                                                line,
                                                key: k.to_string(),
                                                lib: CredLib::Django,
                                                guarded: state.sf_held,
                                                poisoned_same_route: !state.sf_written_in_route.is_empty() && !state.sf_held,
                                            });
                                        }
                                    } else {
                                        res.unreadable.push(UnreadableSite {
                                            path: path.to_string(),
                                            line,
                                            reason: format!("{path}:{line}: dynamic request.session.setdefault key"),
                                        });
                                    }
                                }
                                return false;
                            } else if attr == "update" {
                                let mut handled_dynamic = false;
                                for &a in &args {
                                    if tree.ty(a) == "Dict" {
                                        for k_opt in tree.list_holes(a, "keys") {
                                            if let Some(kn) = k_opt {
                                                if let Some(k) = const_str(tree, kn) {
                                                    if self.decl.session_sf_keys.contains(k) {
                                                        state.sf_written_in_route.insert(k.to_string());
                                                        res.sf_written_any.insert(k.to_string());
                                                    }
                                                    if k == self.decl.session_identity_key {
                                                        res.session_writes.push(SessionWrite {
                                                            path: path.to_string(),
                                                            line,
                                                            key: k.to_string(),
                                                            lib: CredLib::Django,
                                                            guarded: state.sf_held,
                                                            poisoned_same_route: !state.sf_written_in_route.is_empty()
                                                                && !state.sf_held,
                                                        });
                                                    }
                                                } else {
                                                    handled_dynamic = true;
                                                }
                                            } else {
                                                handled_dynamic = true;
                                            }
                                        }
                                    } else {
                                        handled_dynamic = true;
                                    }
                                }
                                for &kw in &kws {
                                    if let Some(k) = tree.str_of(kw, "arg") {
                                        if self.decl.session_sf_keys.contains(k) {
                                            state.sf_written_in_route.insert(k.to_string());
                                            res.sf_written_any.insert(k.to_string());
                                        }
                                        if k == self.decl.session_identity_key {
                                            res.session_writes.push(SessionWrite {
                                                path: path.to_string(),
                                                line,
                                                key: k.to_string(),
                                                lib: CredLib::Django,
                                                guarded: state.sf_held,
                                                poisoned_same_route: !state.sf_written_in_route.is_empty() && !state.sf_held,
                                            });
                                        }
                                    } else {
                                        handled_dynamic = true;
                                    }
                                }
                                if handled_dynamic {
                                    res.unreadable.push(UnreadableSite {
                                        path: path.to_string(),
                                        line,
                                        reason: format!("{path}:{line}: dynamic request.session.update argument"),
                                    });
                                }
                                return false;
                            }
                            return false;
                        }
                    }
                }

                // 3d. Computed callee (`HANDLERS[mode](request)`, `get_fn()(...)`, `(a if c else b)(...)`)
                if matches!(tree.ty(func), "Subscript" | "Call" | "IfExp") {
                    res.unreadable.push(UnreadableSite {
                        path: path.to_string(),
                        line,
                        reason: format!("{path}:{line}: dynamic or computed callee in route/helper"),
                    });
                    return false;
                }

                // 4. Resolved in-repo helper function call (cycle/depth bounded -> conservative unread on overflow)
                if let Some((hpath, hnode)) = self.resolve_in_repo_func(path, tree, func) {
                    let key = (hpath.to_string(), hnode.0);
                    if depth >= 4 || visited.contains(&key) {
                        res.unreadable.push(UnreadableSite {
                            path: path.to_string(),
                            line,
                            reason: format!("{path}:{line}: helper call depth/cycle bound reached"),
                        });
                        return false;
                    }
                    visited.insert(key.clone());
                    let mut helper_always_raises = false;
                    if let Some(&htree) = self.trees.get(hpath) {
                        let mut sub = EvalResult::new();
                        self.collect_dyn_sites(hpath, htree, hnode, &mut sub);
                        let hbody = htree.list(hnode, "body");
                        let empty = BTreeMap::new();
                        let h_mod_signers = self.module_signers.get(hpath).unwrap_or(&empty);
                        let hstate = FlowState {
                            req_param: nth_param_name(htree, hnode, 0),
                            sf_held: state.sf_held,
                            sf_local_vars: BTreeSet::new(),
                            sf_none_default_vars: BTreeSet::new(),
                            sf_written_in_route: state.sf_written_in_route.clone(),
                            cred_check_vars: BTreeSet::new(),
                            cred_checked: state.cred_checked,
                            local_signers: h_mod_signers.clone(),
                            session_aliases: BTreeSet::new(),
                            login_aliases: BTreeSet::new(),
                            jwt_encode_aliases: BTreeSet::new(),
                            auth_aliases: BTreeSet::new(),
                        };
                        let fallthrough = self.eval_stmts(
                            hpath,
                            htree,
                            &hbody,
                            hstate,
                            None,
                            None,
                            depth + 1,
                            visited,
                            &mut sub,
                        );
                        state.sf_written_in_route.extend(sub.sf_written_any.iter().cloned());
                        let mut normal_exits = std::mem::take(&mut sub.normal_return_states);
                        if let Some(ft) = fallthrough {
                            normal_exits.push(ft);
                        }
                        if normal_exits.is_empty() && sub.unreadable.is_empty() {
                            helper_always_raises = true;
                        } else if !normal_exits.is_empty() && sub.unreadable.is_empty() {
                            if normal_exits.iter().all(|s| s.sf_held) && sub.sf_written_any.is_empty() {
                                state.sf_held = true;
                            }
                            if normal_exits.iter().all(|s| s.cred_checked) {
                                state.cred_checked = true;
                            }
                        }
                        res.merge(sub);
                    }
                    visited.remove(&key);
                    return helper_always_raises;
                }

                // 5. Unresolved external call receiving `request.session` or `login` -> conservative unread
                let is_safe = sym_opt.as_deref().is_some_and(|s| SAFE_INSPECT_CALLS.contains(&s));
                if !is_safe {
                    let passes_sensitive = args.iter().any(|&a| {
                        self.is_request_session(tree, a, state) || self.is_django_login(path, tree, a, state)
                    }) || kws.iter().any(|&kw| {
                        tree.node(kw, "value").is_some_and(|v| {
                            self.is_request_session(tree, v, state) || self.is_django_login(path, tree, v, state)
                        })
                    });
                    if passes_sensitive {
                        res.unreadable.push(UnreadableSite {
                            path: path.to_string(),
                            line,
                            reason: format!(
                                "{path}:{line}: session or login passed to unresolved callable {}",
                                sym_opt.as_deref().unwrap_or("<expr>")
                            ),
                        });
                    }
                }
                false
            }
            "ListComp" | "SetComp" | "DictComp" | "GeneratorExp" => {
                for kid in tree.kids(expr) {
                    let mut tmp = state.clone();
                    let _ = self.eval_expr(path, tree, *kid, &mut tmp, wrapped_param, cbv_parent, depth, visited, res);
                    state.sf_written_in_route.extend(tmp.sf_written_in_route);
                }
                false
            }
            _ => {
                for kid in tree.kids(expr) {
                    if self.eval_expr(path, tree, *kid, state, wrapped_param, cbv_parent, depth, visited, res) {
                        return true;
                    }
                }
                false
            }
        }
    }

    fn session_get_sf_key(&self, tree: &Tree, expr: NodeId, state: &FlowState) -> Option<String> {
        match tree.ty(expr) {
            "Call" => {
                let func = tree.node(expr, "func")?;
                let attr = tree.str_of(func, "attr")?;
                if tree.ty(func) != "Attribute" || (attr != "get" && attr != "pop") {
                    return None;
                }
                let recv = tree.node(func, "value")?;
                if !self.is_request_session(tree, recv, state) {
                    return None;
                }
                let args = tree.list(expr, "args");
                let a0 = *args.first()?;
                let k = const_str(tree, a0)?;
                if !self.decl.session_sf_keys.contains(k) || state.sf_written_in_route.contains(k) {
                    return None;
                }
                if let Some(&a1) = args.get(1) {
                    if const_bool_truthiness(tree, a1) != Some(false) {
                        return None;
                    }
                }
                for kw in tree.list(expr, "keywords") {
                    if tree.str_of(kw, "arg") == Some("default") {
                        if let Some(v) = tree.node(kw, "value") {
                            if const_bool_truthiness(tree, v) != Some(false) {
                                return None;
                            }
                        }
                    }
                }
                Some(k.to_string())
            }
            "Subscript" => {
                let obj = tree.node(expr, "value")?;
                if !self.is_request_session(tree, obj, state) {
                    return None;
                }
                let slice = tree.node(expr, "slice")?;
                let k = const_str(tree, slice)?;
                if !self.decl.session_sf_keys.contains(k) || state.sf_written_in_route.contains(k) {
                    return None;
                }
                Some(k.to_string())
            }
            _ => None,
        }
    }

    fn sf_none_when_absent(&self, tree: &Tree, expr: NodeId, state: &FlowState) -> bool {
        if tree.ty(expr) == "Name" {
            return tree.str_of(expr, "id").is_some_and(|s| state.sf_none_default_vars.contains(s));
        }
        if self.session_get_sf_key(tree, expr, state).is_none() { return false; }
        if tree.ty(expr) == "Subscript" { return true; }
        tree.list(expr, "args").get(1).is_none_or(|&v| is_none_constant(tree, v))
            && tree.list(expr, "keywords").is_empty()
    }

    fn is_sf_value_expr(&self, tree: &Tree, expr: NodeId, state: &FlowState) -> bool {
        if self.session_get_sf_key(tree, expr, state).is_some() {
            return true;
        }
        if tree.ty(expr) == "Name" {
            if let Some(id) = tree.str_of(expr, "id") {
                return state.sf_local_vars.contains(id);
            }
        }
        false
    }

    fn test_requires_sf_true(&self, path: &str, tree: &Tree, test: NodeId, state: &FlowState) -> bool {
        if self.decl.session_sf_keys.is_empty() {
            return false;
        }
        match tree.ty(test) {
            "Call" | "Subscript" | "Name" => self.is_sf_value_expr(tree, test, state),
            "UnaryOp" => {
                if let Some(op) = tree.node(test, "op") {
                    if tree.ty(op) == "Not" {
                        if let Some(inner) = tree.node(test, "operand") {
                            return self.test_false_guarantees_sf(path, tree, inner, state);
                        }
                    }
                }
                false
            }
            "BoolOp" => {
                let Some(op) = tree.node(test, "op") else { return false };
                let vals = tree.list(test, "values");
                if tree.ty(op) == "And" {
                    vals.iter().any(|&v| self.test_requires_sf_true(path, tree, v, state))
                } else if tree.ty(op) == "Or" {
                    !vals.is_empty() && vals.iter().all(|&v| self.test_requires_sf_true(path, tree, v, state))
                } else {
                    false
                }
            }
            "Compare" => {
                let ops = tree.list(test, "ops");
                let cmps = tree.list(test, "comparators");
                if ops.len() != 1 || cmps.len() != 1 {
                    return false;
                }
                let Some(left) = tree.node(test, "left") else { return false };
                let op_ty = tree.ty(ops[0]);
                let right = cmps[0];
                match op_ty {
                    "In" => {
                        if let Some(k) = const_str(tree, left) {
                            if self.decl.session_sf_keys.contains(k)
                                && !state.sf_written_in_route.contains(k)
                                && self.is_request_session(tree, right, state)
                            {
                                return true;
                            }
                        }
                        false
                    }
                    "IsNot" | "NotEq" => {
                        (self.sf_none_when_absent(tree, left, state) && is_none_constant(tree, right))
                            || (self.sf_none_when_absent(tree, right, state) && is_none_constant(tree, left))
                    }
                    "Is" | "Eq" => {
                        (self.is_sf_value_expr(tree, left, state) && is_truthy_constant(tree, right))
                            || (self.is_sf_value_expr(tree, right, state) && is_truthy_constant(tree, left))
                    }
                    _ => false,
                }
            }
            _ => false,
        }
    }

    fn test_false_guarantees_sf(&self, path: &str, tree: &Tree, test: NodeId, state: &FlowState) -> bool {
        if self.decl.session_sf_keys.is_empty() {
            return false;
        }
        match tree.ty(test) {
            "UnaryOp" => {
                if let Some(op) = tree.node(test, "op") {
                    if tree.ty(op) == "Not" {
                        if let Some(inner) = tree.node(test, "operand") {
                            return self.test_requires_sf_true(path, tree, inner, state);
                        }
                    }
                }
                false
            }
            "BoolOp" => {
                let Some(op) = tree.node(test, "op") else { return false };
                let vals = tree.list(test, "values");
                if tree.ty(op) == "Or" {
                    vals.iter().any(|&v| self.test_false_guarantees_sf(path, tree, v, state))
                } else if tree.ty(op) == "And" {
                    !vals.is_empty() && vals.iter().all(|&v| self.test_false_guarantees_sf(path, tree, v, state))
                } else {
                    false
                }
            }
            "Compare" => {
                let ops = tree.list(test, "ops");
                let cmps = tree.list(test, "comparators");
                if ops.len() != 1 || cmps.len() != 1 {
                    return false;
                }
                let Some(left) = tree.node(test, "left") else { return false };
                let op_ty = tree.ty(ops[0]);
                let right = cmps[0];
                match op_ty {
                    "NotIn" => {
                        if let Some(k) = const_str(tree, left) {
                            if self.decl.session_sf_keys.contains(k)
                                && !state.sf_written_in_route.contains(k)
                                && self.is_request_session(tree, right, state)
                            {
                                return true;
                            }
                        }
                        false
                    }
                    "Is" | "Eq" => {
                        (self.sf_none_when_absent(tree, left, state) && is_none_constant(tree, right))
                            || (self.sf_none_when_absent(tree, right, state) && is_none_constant(tree, left))
                    }
                    "IsNot" | "NotEq" => {
                        (self.is_sf_value_expr(tree, left, state) && is_truthy_constant(tree, right))
                            || (self.is_sf_value_expr(tree, right, state) && is_truthy_constant(tree, left))
                    }
                    _ => false,
                }
            }
            _ => false,
        }
    }

    fn is_cred_value_expr(&self, path: &str, tree: &Tree, expr: NodeId, state: &FlowState) -> bool {
        if self.is_cred_check_call(path, tree, expr, state) {
            return true;
        }
        if tree.ty(expr) == "Name" {
            if let Some(id) = tree.str_of(expr, "id") {
                return state.cred_check_vars.contains(id);
            }
        }
        false
    }

    fn test_requires_cred_true(&self, path: &str, tree: &Tree, test: NodeId, state: &FlowState) -> bool {
        match tree.ty(test) {
            "Call" | "Name" => self.is_cred_value_expr(path, tree, test, state),
            "UnaryOp" => {
                if let Some(op) = tree.node(test, "op") {
                    if tree.ty(op) == "Not" {
                        if let Some(inner) = tree.node(test, "operand") {
                            return self.test_false_guarantees_cred(path, tree, inner, state);
                        }
                    }
                }
                false
            }
            "BoolOp" => {
                let Some(op) = tree.node(test, "op") else { return false };
                let vals = tree.list(test, "values");
                if tree.ty(op) == "And" {
                    vals.iter().any(|&v| self.test_requires_cred_true(path, tree, v, state))
                } else if tree.ty(op) == "Or" {
                    !vals.is_empty() && vals.iter().all(|&v| self.test_requires_cred_true(path, tree, v, state))
                } else {
                    false
                }
            }
            "Compare" => {
                let ops = tree.list(test, "ops");
                let cmps = tree.list(test, "comparators");
                if ops.len() != 1 || cmps.len() != 1 {
                    return false;
                }
                let Some(left) = tree.node(test, "left") else { return false };
                let op_ty = tree.ty(ops[0]);
                let right = cmps[0];
                match op_ty {
                    "IsNot" | "NotEq" => {
                        (self.is_cred_value_expr(path, tree, left, state) && is_none_constant(tree, right))
                            || (self.is_cred_value_expr(path, tree, right, state) && is_none_constant(tree, left))
                    }
                    "Is" | "Eq" => {
                        (self.is_cred_value_expr(path, tree, left, state) && is_truthy_constant(tree, right))
                            || (self.is_cred_value_expr(path, tree, right, state) && is_truthy_constant(tree, left))
                    }
                    _ => false,
                }
            }
            _ => false,
        }
    }

    fn test_false_guarantees_cred(&self, path: &str, tree: &Tree, test: NodeId, state: &FlowState) -> bool {
        match tree.ty(test) {
            "UnaryOp" => {
                if let Some(op) = tree.node(test, "op") {
                    if tree.ty(op) == "Not" {
                        if let Some(inner) = tree.node(test, "operand") {
                            return self.test_requires_cred_true(path, tree, inner, state);
                        }
                    }
                }
                false
            }
            "BoolOp" => {
                let Some(op) = tree.node(test, "op") else { return false };
                let vals = tree.list(test, "values");
                if tree.ty(op) == "Or" {
                    vals.iter().any(|&v| self.test_false_guarantees_cred(path, tree, v, state))
                } else if tree.ty(op) == "And" {
                    !vals.is_empty() && vals.iter().all(|&v| self.test_false_guarantees_cred(path, tree, v, state))
                } else {
                    false
                }
            }
            "Compare" => {
                let ops = tree.list(test, "ops");
                let cmps = tree.list(test, "comparators");
                if ops.len() != 1 || cmps.len() != 1 {
                    return false;
                }
                let Some(left) = tree.node(test, "left") else { return false };
                let op_ty = tree.ty(ops[0]);
                let right = cmps[0];
                match op_ty {
                    "Is" | "Eq" => {
                        (self.is_cred_value_expr(path, tree, left, state) && is_none_constant(tree, right))
                            || (self.is_cred_value_expr(path, tree, right, state) && is_none_constant(tree, left))
                    }
                    "IsNot" | "NotEq" => {
                        (self.is_cred_value_expr(path, tree, left, state) && is_truthy_constant(tree, right))
                            || (self.is_cred_value_expr(path, tree, right, state) && is_truthy_constant(tree, left))
                    }
                    _ => false,
                }
            }
            _ => false,
        }
    }

    fn route_matches_set(r: &RouteReport, set: &BTreeSet<String>) -> bool {
        if set.contains(&r.qualified) {
            return true;
        }
        let norm_route = normalize_route(&r.route_value);
        for item in set {
            if normalize_route(item) == norm_route && !norm_route.is_empty() {
                return true;
            }
        }
        false
    }

    fn route_is_declared_session_issuer(&self, r: &RouteReport) -> bool {
        if !self.decl.session_issuers.is_empty() {
            return Self::route_matches_set(r, &self.decl.session_issuers);
        }
        if !self.decl.top_issuers.is_empty() {
            return Self::route_matches_set(r, &self.decl.top_issuers);
        }
        true
    }

    fn route_is_declared_nonsession_issuer(&self, r: &RouteReport) -> bool {
        Self::route_matches_set(r, &self.decl.nonsession_issuers)
            || Self::route_matches_set(r, &self.decl.top_issuers)
    }

    fn route_is_registration(&self, r: &RouteReport) -> bool {
        Self::route_matches_set(r, &self.decl.registration_routes)
    }

    fn pick_pinned_rel(&self, lib: CredLib) -> Option<String> {
        self.pinned.get(lib.as_str()).cloned()
    }

    /// Only the wrapper is open. The unique declared writer's own body must independently establish the guard.
    fn take_guarded_wrapper(&mut self) -> Option<UnreadableSite> {
        let mut writers = self.routes.iter().enumerate().filter(|(_, r)| !r.session_writes.is_empty());
        let (index, r) = writers.next()?;
        if writers.next().is_some() || self.decl.session_sf_keys.is_empty() || !self.route_is_declared_session_issuer(r)
            || !r.session_writes.iter().all(|w| w.guarded && !w.poisoned_same_route)
            || !r.cred_issues.is_empty() || !r.has_unread_decorator {
            return None;
        }
        let [u] = r.unreadable.as_slice() else { return None };
        if r.wrapper_line != Some(u.line) {
            return None;
        }
        self.routes[index].unreadable.pop()
    }

    fn into_draft(self) -> Draft {
        let routes_read = self.routes.len() as i64;
        let second_factor_declared = !self.decl.session_sf_keys.is_empty();
        let ident3_claimed = self.ident3_claimed;

        let session_writers: Vec<&RouteReport> = self.routes.iter().filter(|r| !r.session_writes.is_empty()).collect();
        let nonsession_issuers: Vec<&RouteReport> = self.routes.iter().filter(|r| !r.cred_issues.is_empty()).collect();
        let sw_count = session_writers.len() as i64;
        let ns_count = nonsession_issuers.len() as i64;

        let mut all_unfooted: BTreeSet<String> = self.global_unfooted.clone();
        for r in &self.routes {
            all_unfooted.extend(r.unfooted_libs.iter().cloned());
        }

        let writers_summary = if session_writers.is_empty() {
            "none".to_string()
        } else {
            session_writers
                .iter()
                .map(|r| format!("{}@{}:{}", r.qualified, r.session_writes[0].path, r.session_writes[0].line))
                .collect::<Vec<_>>()
                .join(", ")
        };
        let issuers_summary = if nonsession_issuers.is_empty() {
            "none".to_string()
        } else {
            nonsession_issuers
                .iter()
                .map(|r| {
                    let c0 = &r.cred_issues[0];
                    format!("{}({})@{}:{}", r.qualified, c0.kind_label, c0.path, c0.line)
                })
                .collect::<Vec<_>>()
                .join(", ")
        };
        let sf_keys_summary = if self.decl.session_sf_keys.is_empty() {
            "none".to_string()
        } else {
            self.decl.session_sf_keys.iter().cloned().collect::<Vec<_>>().join(",")
        };
        let unfooted_summary = if all_unfooted.is_empty() {
            "none".to_string()
        } else {
            all_unfooted.iter().cloned().collect::<Vec<_>>().join(",")
        };

        // 1. Unread non-test Python files stop before any positive claim
        if !self.unread_files.is_empty() {
            let detail = format!(
                "unread file {} | session_writers={} | nonsession_issuers={} | 2fa_keys={} | unfooted={}",
                self.unread_files[0], writers_summary, issuers_summary, sf_keys_summary, unfooted_summary
            );
            return self.make_draft("file_not_read", None, None, routes_read, sw_count, ns_count, 0, 1, None, Some(detail));
        }

        // 2. Incomplete Django URLconf route listing
        if !self.listing_closed {
            let detail = format!(
                "route listing incomplete ({}) | session_writers={} | nonsession_issuers={} | 2fa_keys={} | unfooted={}",
                self.listing_gaps.join(", "),
                writers_summary,
                issuers_summary,
                sf_keys_summary,
                unfooted_summary,
            );
            return self.make_draft("walk_not_read", None, None, routes_read, sw_count, ns_count, 0, 0, None, Some(detail));
        }

        // 3. Evaluate definite contradictions across BOTH halves (Foundation 1 Law 2: skip routes wrapped by unread decorator)
        let mut failures: Vec<(CredLib, String)> = Vec::new();

        // 3a. Half 1 — session credential
        for r in &session_writers {
            if !r.has_unread_decorator && !self.route_is_declared_session_issuer(r) {
                let w = &r.session_writes[0];
                failures.push((
                    w.lib,
                    format!(
                        "{}:{}: undeclared session writer {} writes key {}",
                        w.path, w.line, r.qualified, w.key
                    ),
                ));
            }
        }
        let definite_sw: Vec<&&RouteReport> = session_writers
            .iter()
            .filter(|r| !r.has_unread_decorator)
            .collect();
        if definite_sw.len() > 1 {
            let second = *definite_sw[1];
            let first = *definite_sw[0];
            let w = &second.session_writes[0];
            failures.push((
                w.lib,
                format!(
                    "{}:{}: second route {} also writes session identity key {} (first writer: {})",
                    w.path, w.line, second.qualified, w.key, first.qualified
                ),
            ));
        }
        if second_factor_declared || ident3_claimed {
            for r in &session_writers {
                if r.has_unread_decorator {
                    continue;
                }
                for w in &r.session_writes {
                    if !w.guarded {
                        let msg = if !second_factor_declared {
                            format!(
                                "{}:{}: IDENT-3 claimed with no second_factor_keys declared and route {} writes session key {} unguarded",
                                w.path, w.line, r.qualified, w.key
                            )
                        } else if w.poisoned_same_route {
                            format!(
                                "{}:{}: route {} sets a second-factor key in the same request before writing session key {}",
                                w.path, w.line, r.qualified, w.key
                            )
                        } else {
                            format!(
                                "{}:{}: route {} writes session identity key {} without requiring a declared second-factor key on every path",
                                w.path, w.line, r.qualified, w.key
                            )
                        };
                        failures.push((w.lib, msg));
                    }
                }
            }
        }

        // 3b. Half 2 — non-session credentials
        for r in &nonsession_issuers {
            if r.has_unread_decorator {
                continue;
            }
            let is_reg = self.route_is_registration(r);
            let is_iss = self.route_is_declared_nonsession_issuer(r);
            if !is_iss && !is_reg {
                let c = &r.cred_issues[0];
                failures.push((
                    c.lib,
                    format!(
                        "{}:{}: route {} issues non-session credential ({}) outside declared issuer and registration_routes",
                        c.path, c.line, r.qualified, c.kind_label
                    ),
                ));
            } else if !is_reg {
                for c in &r.cred_issues {
                    if !c.checked {
                        failures.push((
                            c.lib,
                            format!(
                                "{}:{}: issuer route {} issues non-session credential ({}) without reaching a declared credential check denying failure on every path",
                                c.path, c.line, r.qualified, c.kind_label
                            ),
                        ));
                    }
                }
            }
        }

        let mut unreadables: Vec<String> = self.unresolved_views.clone();
        for r in &self.routes {
            for u in &r.unreadable {
                unreadables.push(u.reason.clone());
            }
        }

        if !failures.is_empty() {
            let best = failures
                .iter()
                .find(|(lib, _)| self.pinned.get(lib.as_str()).is_some_and(|r| lib.is_footed_release(r)))
                .unwrap_or(&failures[0]);
            let lib = best.0;
            let rel = self.pick_pinned_rel(lib);
            return self.make_draft(
                "fails",
                Some(lib.as_str()),
                rel,
                routes_read,
                sw_count,
                ns_count,
                failures.len() as i64,
                unreadables.len() as i64,
                Some(best.1.clone()),
                Some(best.1.clone()),
            );
        }

        // 4. Missing context / unreadable / dynamic imports / unfooted libs (NEVER silent holds or no_case!)
        if !self.dynamic_import_files.is_empty() {
            let msg = format!("dynamic import or exec/eval in {}", self.dynamic_import_files[0]);
            return self.make_draft(
                "import_not_modelled",
                None,
                None,
                routes_read,
                sw_count,
                ns_count,
                0,
                self.dynamic_import_files.len() as i64,
                Some(msg.clone()),
                Some(msg),
            );
        }
        if !unreadables.is_empty() {
            let first = unreadables[0].clone();
            return self.make_draft(
                "outside_form",
                None,
                None,
                routes_read,
                sw_count,
                ns_count,
                0,
                unreadables.len() as i64,
                Some(first.clone()),
                Some(first),
            );
        }
        if !all_unfooted.is_empty() {
            let msg = format!("unfooted third-party second-factor or token library present: {unfooted_summary}");
            return self.make_draft(
                "outside_form",
                None,
                None,
                routes_read,
                sw_count,
                ns_count,
                0,
                1,
                Some(msg.clone()),
                Some(msg),
            );
        }

        // 5. Missing writers when second_factor / IDENT-3 / session was explicitly declared
        if second_factor_declared && session_writers.is_empty() {
            let msg = format!("second_factor_keys ({sf_keys_summary}) declared with 0 routes writing session identity key");
            return self.make_draft("outside_form", None, None, routes_read, 0, ns_count, 0, 0, Some(msg.clone()), Some(msg));
        }
        if ident3_claimed && session_writers.is_empty() && nonsession_issuers.is_empty() {
            let msg = "IDENT-3 claimed in requirements with 0 session writers and 0 non-session credential issuers".to_string();
            return self.make_draft("outside_form", None, None, routes_read, 0, 0, 0, 0, Some(msg.clone()), Some(msg));
        }
        if self.decl.has_declared_session && session_writers.is_empty() {
            let msg = format!(
                "session credential declared ({}) with 0 routes writing session identity key",
                self.decl.session_identity_key
            );
            return self.make_draft("outside_form", None, None, routes_read, 0, ns_count, 0, 0, Some(msg.clone()), Some(msg));
        }

        if self.decl.has_declared_nonsession && nonsession_issuers.is_empty() {
            let msg = "Non-session credential declared with no located issuing route".to_string();
            return self.make_draft("outside_form", None, None, routes_read, sw_count, 0, 0, 0, Some(msg.clone()), Some(msg));
        }

        // 6. `no_case`: complete route listing, zero unread views/decorators, zero session writers/declarations and zero non-session issuers
        if session_writers.is_empty() && nonsession_issuers.is_empty() {
            return self.make_draft(
                "no_case",
                Some("none"),
                None,
                routes_read,
                0,
                0,
                0,
                0,
                None,
                Some("complete route listing with 0 session writers and 0 non-session credential issuers".to_string()),
            );
        }

        // 7. HOLDS: bind explicitly to the footed library premise(s)
        let mut used_libs: BTreeSet<CredLib> = BTreeSet::new();
        for r in &session_writers {
            for w in &r.session_writes {
                used_libs.insert(w.lib);
            }
        }
        for r in &nonsession_issuers {
            for c in &r.cred_issues {
                used_libs.insert(c.lib);
            }
        }
        if used_libs.len() == 1 {
            let lib = *used_libs.iter().next().unwrap();
            let rel = self.pick_pinned_rel(lib);
            let detail = format!(
                "session_writers={} | nonsession_issuers={} | 2fa_keys={} | lib={}",
                writers_summary,
                issuers_summary,
                sf_keys_summary,
                lib.as_str()
            );
            return self.make_draft(
                "holds",
                Some(lib.as_str()),
                rel,
                routes_read,
                sw_count,
                ns_count,
                0,
                0,
                None,
                Some(detail),
            );
        }
        let lib_names: Vec<&str> = used_libs.iter().map(|l| l.as_str()).collect();
        let msg = format!("multiple credential libraries active without composite premise: {}", lib_names.join(", "));
        self.make_draft(
            "outside_form",
            Some("multi"),
            None,
            routes_read,
            sw_count,
            ns_count,
            0,
            0,
            Some(msg.clone()),
            Some(msg),
        )
    }

    #[allow(clippy::too_many_arguments)]
    fn make_draft(
        &self,
        outcome: &str,
        primary_library: Option<&str>,
        primary_release: Option<String>,
        routes_read: i64,
        session_writers_seen: i64,
        nonsession_issuers_seen: i64,
        failing_count: i64,
        unreadable_count: i64,
        first_finding: Option<String>,
        detail: Option<String>,
    ) -> Draft {
        Draft::known(
            KIND,
            vec![
                ("doc", str_v("second_factor")),
                ("outcome", str_v(outcome)),
                ("primary_library", primary_library.map_or(Value::Null, str_v)),
                ("primary_release", primary_release.map_or(Value::Null, Value::Str)),
                ("routes_read", int(routes_read)),
                ("session_writers_seen", int(session_writers_seen)),
                ("nonsession_issuers_seen", int(nonsession_issuers_seen)),
                ("failing_count", int(failing_count)),
                ("unreadable_count", int(unreadable_count)),
                ("listing_closed", Value::Bool(self.listing_closed)),
                ("second_factor_declared", Value::Bool(!self.decl.session_sf_keys.is_empty())),
                ("ident3_claimed", Value::Bool(self.ident3_claimed)),
                ("first_finding", first_finding.map_or(Value::Null, Value::Str)),
                ("detail", detail.map_or(Value::Null, Value::Str)),
            ],
        )
    }
}

fn known_exception(name: &str) -> bool {
    matches!(name.strip_prefix("builtins.").unwrap_or(name),
        "BaseException" | "Exception" | "ValueError" | "TypeError" | "LookupError" | "KeyError"
        | "IndexError" | "RuntimeError" | "AssertionError" | "PermissionError" | "OSError"
        | "django.core.exceptions.PermissionDenied")
}

fn exception_matches(thrown: &str, caught: &str) -> Option<bool> {
    let thrown = thrown.strip_prefix("builtins.").unwrap_or(thrown);
    let caught = caught.strip_prefix("builtins.").unwrap_or(caught);
    if thrown == caught { return Some(true); }
    if !known_exception(thrown) || !known_exception(caught) { return None; }
    Some(caught == "BaseException" || (caught == "Exception" && thrown != "BaseException")
        || (caught == "LookupError" && matches!(thrown, "KeyError" | "IndexError"))
        || (caught == "OSError" && thrown == "PermissionError"))
}

fn tree_assigns_any_name(tree: &Tree, stmt: NodeId, names: &[&str]) -> bool {
    match tree.ty(stmt) {
        "Assign" => tree
            .list(stmt, "targets")
            .iter()
            .any(|&t| tree.ty(t) == "Name" && tree.str_of(t, "id").is_some_and(|id| names.contains(&id))),
        "AnnAssign" => tree
            .node(stmt, "target")
            .is_some_and(|t| tree.ty(t) == "Name" && tree.str_of(t, "id").is_some_and(|id| names.contains(&id))),
        _ => false,
    }
}

fn find_func_at_line(tree: &Tree, target_line: i64) -> Option<NodeId> {
    let root = NodeId(0);
    for n in tree.walk(root) {
        let ty = tree.ty(n);
        if (ty == "FunctionDef" || ty == "AsyncFunctionDef") && tree.line(n) == target_line {
            return Some(n);
        }
    }
    None
}

fn find_url_entry_view_arg(
    tree: &Tree,
    entry_line: i64,
    entry_col: Option<i64>,
    route_value: &str,
) -> Option<NodeId> {
    let root = NodeId(0);
    let mut matches: Vec<(Option<i64>, Option<&str>, NodeId)> = Vec::new();
    for n in tree.walk(root) {
        if tree.ty(n) != "Call" || tree.line(n) != entry_line {
            continue;
        }
        let Some(func) = tree.node(n, "func") else { continue };
        let fname = match tree.ty(func) {
            "Name" => tree.str_of(func, "id").unwrap_or(""),
            "Attribute" => tree.str_of(func, "attr").unwrap_or(""),
            _ => "",
        };
        if fname != "path" && fname != "re_path" {
            continue;
        }
        let args = tree.list(n, "args");
        let route_arg = args.first().copied().or_else(|| {
            tree.list(n, "keywords")
                .into_iter()
                .find(|&kw| tree.str_of(kw, "arg") == Some("route"))
                .and_then(|kw| tree.node(kw, "value"))
        });
        let route_lit = route_arg
            .filter(|&r| tree.ty(r) == "Constant")
            .and_then(|r| tree.str_of(r, "value"));
        let view_arg = if args.len() >= 2 {
            Some(args[1])
        } else {
            tree.list(n, "keywords")
                .into_iter()
                .find(|&kw| tree.str_of(kw, "arg") == Some("view"))
                .and_then(|kw| tree.node(kw, "value"))
        };
        if let Some(v) = view_arg {
            let col = tree.pos(n).map(|p| p[1]);
            matches.push((col, route_lit, v));
        }
    }
    if let Some(ec) = entry_col {
        if let Some((_, _, v)) = matches.iter().find(|(c, _, _)| *c == Some(ec)) {
            return Some(*v);
        }
    }
    if let Some((_, _, v)) = matches.iter().find(|(_, rl, _)| *rl == Some(route_value)) {
        return Some(*v);
    }
    if matches.len() == 1 {
        return Some(matches[0].2);
    }
    None
}

fn normalize_route(s: &str) -> String {
    let t = s.trim();
    let t = t.trim_start_matches('^').trim_end_matches('$');
    let t = t.trim_matches('/');
    t.to_string()
}

fn expr_dotted(tree: &Tree, n: NodeId) -> Option<String> {
    match tree.ty(n) {
        "Name" => tree.str_of(n, "id").map(|s| s.to_string()),
        "Attribute" => {
            let base = expr_dotted(tree, tree.node(n, "value")?)?;
            let attr = tree.str_of(n, "attr")?;
            Some(format!("{base}.{attr}"))
        }
        _ => None,
    }
}

fn const_str<'a>(tree: &'a Tree, n: NodeId) -> Option<&'a str> {
    if tree.ty(n) != "Constant" {
        return None;
    }
    match tree.scalar(n, "value") {
        Some(Value::Str(s)) => Some(s.as_str()),
        _ => None,
    }
}

fn const_bool_truthiness(tree: &Tree, n: NodeId) -> Option<bool> {
    match tree.ty(n) {
        "Constant" => match tree.scalar(n, "value") {
            Some(Value::Null) | None => Some(false),
            Some(Value::Bool(b)) => Some(*b),
            Some(Value::Str(s)) => Some(!s.is_empty()),
            Some(Value::Int(s)) => Some(s != "0"),
            _ => None,
        },
        "UnaryOp" => {
            let op = tree.node(n, "op")?;
            if tree.ty(op) == "Not" {
                let inner = tree.node(n, "operand")?;
                return const_bool_truthiness(tree, inner).map(|b| !b);
            }
            None
        }
        "BoolOp" => {
            let op_ty = tree.ty(tree.node(n, "op")?);
            let vals = tree.list(n, "values");
            if vals.is_empty() {
                return None;
            }
            if op_ty == "And" {
                let mut all_true = true;
                for &v in &vals {
                    match const_bool_truthiness(tree, v) {
                        Some(false) => return Some(false),
                        Some(true) => {}
                        None => all_true = false,
                    }
                }
                if all_true { Some(true) } else { None }
            } else if op_ty == "Or" {
                let mut all_false = true;
                for &v in &vals {
                    match const_bool_truthiness(tree, v) {
                        Some(true) => return Some(true),
                        Some(false) => {}
                        None => all_false = false,
                    }
                }
                if all_false { Some(false) } else { None }
            } else {
                None
            }
        }
        _ => None,
    }
}

fn is_none_constant(tree: &Tree, n: NodeId) -> bool {
    tree.ty(n) == "Constant" && matches!(tree.scalar(n, "value"), Some(Value::Null) | None)
}

fn is_truthy_constant(tree: &Tree, n: NodeId) -> bool {
    if tree.ty(n) != "Constant" {
        return false;
    }
    match tree.scalar(n, "value") {
        Some(Value::Bool(b)) => *b,
        Some(Value::Str(s)) => !s.is_empty(),
        Some(Value::Int(s)) => s != "0",
        _ => false,
    }
}

fn nth_param_name(tree: &Tree, fn_node: NodeId, idx: usize) -> Option<String> {
    let args = tree.node(fn_node, "args")?;
    let mut all: Vec<NodeId> = Vec::new();
    all.extend(tree.list(args, "posonlyargs"));
    all.extend(tree.list(args, "args"));
    let node = *all.get(idx)?;
    tree.str_of(node, "arg").map(|s| s.to_string())
}

fn unfooted_lib_of(sym: &str) -> Option<String> {
    let head = sym.split('.').next().unwrap_or(sym);
    for &u in UNFOOTED_2FA_OR_TOKEN_MODULES {
        if head == u {
            return Some(u.to_string());
        }
    }
    let low = sym.to_ascii_lowercase();
    if sym.starts_with("allauth.mfa") || (head == "authlib" && (low.contains("otp") || low.contains("totp") || low.contains("jwt"))) {
        return Some(head.to_string());
    }
    None
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn test_ident3_claim_detection() {
        assert!(text_claims_ident3("- IDENT-3: session identity set only after second-factor key"));
        assert!(text_claims_ident3("- R3: session identity key requires second-factor verification"));
        assert!(!text_claims_ident3("- IDENT-1: every route requires authentication"));
        assert!(!text_claims_ident3("# Second-factor section"));
    }

    #[test]
    fn test_unfooted_lib_detection() {
        assert_eq!(unfooted_lib_of("django_otp.decorators.otp_required"), Some("django_otp".to_string()));
        assert_eq!(unfooted_lib_of("two_factor.views.LoginView"), Some("two_factor".to_string()));
        assert_eq!(unfooted_lib_of("pyotp.TOTP"), Some("pyotp".to_string()));
        assert_eq!(unfooted_lib_of("django.contrib.auth.login"), None);
        assert_eq!(unfooted_lib_of("jwt.encode"), None);
    }

    #[test]
    fn test_normalize_route() {
        assert_eq!(normalize_route("/register/"), "register");
        assert_eq!(normalize_route("register/"), "register");
        assert_eq!(normalize_route("^api/token/$"), "api/token");
    }

    #[test]
    fn test_parse_decl_nested_and_flat() {
        let raw = br#"{
          "credentials": [
            {"kind": "session", "identity_key": "_auth_user_id", "second_factor_keys": ["otp_ok"], "issuer": ["proj.views.finish_login"]},
            {"kind": "signed_bearer", "issuer": "proj.views.issue_jwt"}
          ],
          "registration_routes": ["/register"],
          "credential_checks": ["verify_user_secret"]
        }"#;
        let d = parse_decl(raw);
        assert!(d.has_declared_session);
        assert!(d.session_sf_keys.contains("otp_ok"));
        assert!(d.session_issuers.contains("proj.views.finish_login"));
        assert!(d.nonsession_issuers.contains("proj.views.issue_jwt"));
        assert!(d.registration_routes.contains("/register"));
        assert!(d.credential_checks.contains("verify_user_secret"));
    }
}
