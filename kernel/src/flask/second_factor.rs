//! Flask second-factor identity-write rule maker: `flask.second_factor` (AUTH-3).
//!
//! Verbatim requirement:
//!   "The signed-in identity is set only after second-factor verification."
//!
//! Route-level path-sensitive analysis over Python AST trees (`PyInput.loaded.arenas`),
//! Python syntax facts (`syn.*`, `pysyn.*`), declaration JSON (`PyInput.declaration`),
//! `requirements.md` (`PyInput.loaded.sources`), and `flask.route` / `syn.gap`:
//! - Obeys Foundation 1 canonical guard-dominance & necessary-condition semantics:
//!   * Constant-condition dead-branch elimination (`if False:` / `if True:` / `while False:`),
//!   * Sound `try`/`except`/`finally` flow (`finally` always executes from pre-try state joined with body),
//!   * Structured expression evaluation (`IfExp`, `BoolOp` short-circuiting, `Lambda` isolation),
//!   * Strict decorator return-value verification (dead wrapper returning `view` never grants credit),
//!   * Stacked decorator dominance (an effective inner guard protects even beneath a noop outer wrapper;
//!     an over-denying decorator making the body unreachable never causes a false `disproven`),
//!   * Inter-procedural helper propagation (`sf_written_in_route`, `sf_held`, unconditional abort/raise,
//!     and conservative `unreadable` on depth/cycle bounds or unresolved external decorators/aliases).

use std::collections::{BTreeMap, BTreeSet};

use super::{Draft, Facts, finish, input, route};
use crate::pysyn::node_index;
use crate::guard_dominance::{Outcome, Step, chain};
use crate::json::{self, Value};
use crate::k2::tree::Tree;
use crate::k2::NodeId;
use crate::trunk::step::{Handed, PyInput, Returned, Stop, fact_id};

pub const KIND: &str = "flask.second_factor";

const ASSUMPTION: &str = "flask.second_factor_assumption";

/// Closed set of known external decorators that neither write identity keys nor enforce second-factor keys.
const KNOWN_BENIGN_EXT_DECORATORS: &[&str] = &[
    "functools.wraps",
    "flask_login.login_required",
    "flask_login.utils.login_required",
];

/// Small closed set of pure stdlib/Flask calls that do not mutate `session` or call `login_user`.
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
    "flask.jsonify",
    "flask.make_response",
    "flask.render_template",
];

/// Third-party 2FA/OTP libraries with no archive-footed premise (D-0482: never invent defaults).
const UNFOOTED_2FA_MODULES: &[&str] = &[
    "pyotp",
    "flask_security",
    "flask_security_too",
    "onetimepass",
    "otpauth",
    "django_otp",
    "two_factor",
    "webauthn",
    "fido2",
];

const READS: &[(&str, &[&str])] = &[
    ("syn.file_outcome", &["path", "outcome"]),
    ("syn.gap", &["withholds_path", "withholds_kind", "construct", "extent", "withholds_field"]),
    ("syn.dynamic_site", &["path", "line", "scope"]),
    ("pysyn.module_name", &["path", "module"]),
    ("pysyn.pinned_package", &["package", "release"]),
    ("syn.import", &["path", "form", "module", "imported", "local", "level"]),
    ("syn.definition", &["path", "node", "line", "end_line", "definition_kind", "name", "bound_in", "written_in", "opens"]),
    ("syn.decorator", &["path", "node", "line", "col", "definition", "index", "is_call", "dotted", "root", "last", "form"]),
    ("flask.route", &["at", "listed", "view_form"]),
];

pub fn make(given: &Handed) -> Returned {
    super::with_factory_condition(given, read(given), "flask.second_factor_assumption")
}

fn read(given: &Handed) -> Returned {
    let py = input(given.input)?;
    let kinds = given.kinds;
    if !kinds.files.iter().flat_map(|f| f.kinds.iter()).any(|k| k.id == KIND) {
        return Ok(Vec::new());
    }
    let x = Facts::from_handed(given)?;
    for (k, ops) in READS {
        x.knows(k, ops)?;
    }

    let listing = route::principal_listing(given)?;
    let may_assume = x.knows(ASSUMPTION, &["shape", "path", "line", "on_kind", "on"]).is_ok();
    let analysis = Analysis::run(&x, py, &listing, may_assume)?;
    let summary = analysis.into_draft();
    let conditional = summary.values.iter().any(|(key, value)| {
        *key == "outcome" && matches!(value, Value::Str(word) if word == "holds")
    });
    let mut drafts = vec![summary];
    if conditional && may_assume {
        let on = fact_id(kinds, KIND, &[Value::Str("second_factor".into())])?;
        let sites: BTreeSet<_> = analysis.routes.iter().flat_map(|r| &r.wrapper_assumptions)
            .map(|site| (&site.path, site.line)).collect();
        for (path, line) in sites {
            drafts.push(Draft {
                kind: ASSUMPTION,
                values: vec![
                    ("shape", Value::Str("factor_wrapper_noninterference".into())),
                    ("path", Value::Str(path.to_owned())),
                    ("line", Value::Int(line.to_string())),
                    ("on_kind", Value::Str(KIND.into())),
                    ("on", Value::Str(on.clone())),
                ],
            });
        }
    }
    finish(kinds, drafts)
}

/// Classify test-only Python paths excluded from route analysis.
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
    let fname = parts[parts.len() - 1];
    fname == "conftest.py"
        || fname == "tests.py"
        || fname.starts_with("test_")
        || fname.ends_with("_test.py")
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
enum WriteLib {
    Flask,
    FlaskLogin,
}

impl WriteLib {
    fn as_str(self) -> &'static str {
        match self {
            WriteLib::Flask => "flask",
            WriteLib::FlaskLogin => "flask-login",
        }
    }
}

#[derive(Clone, Debug)]
struct WriteSite {
    path: String,
    line: i64,
    key: String,
    lib: WriteLib,
    guarded: bool,
    poisoned_same_route: bool,
}

#[derive(Clone, Debug)]
struct UnreadableSite {
    path: String,
    line: i64,
    reason: String,
}

#[derive(Clone, Debug)]
struct FlowState {
    sf_held: bool,
    sf_local_vars: BTreeSet<String>,
    sf_null_default_vars: BTreeSet<String>,
    sf_written_in_route: BTreeSet<String>,
    session_aliases: BTreeSet<String>,
    login_aliases: BTreeSet<String>,
}

impl FlowState {
    fn initial(sf_held: bool) -> Self {
        FlowState {
            sf_held,
            sf_local_vars: BTreeSet::new(),
            sf_null_default_vars: BTreeSet::new(),
            sf_written_in_route: BTreeSet::new(),
            session_aliases: BTreeSet::new(),
            login_aliases: BTreeSet::new(),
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
        let session_aliases = self
            .session_aliases
            .union(&other.session_aliases)
            .cloned()
            .collect();
        let login_aliases = self
            .login_aliases
            .union(&other.login_aliases)
            .cloned()
            .collect();
        FlowState {
            sf_held: self.sf_held && other.sf_held,
            sf_local_vars,
            sf_null_default_vars: self.sf_null_default_vars.intersection(&other.sf_null_default_vars).cloned().collect(),
            sf_written_in_route,
            session_aliases,
            login_aliases,
        }
    }
}

#[derive(Clone, Debug)]
struct EvalResult {
    writes: Vec<WriteSite>,
    unreadable: Vec<UnreadableSite>,
    unfooted_libs: BTreeSet<String>,
    /// Whether any path inside this body called a wrapped view parameter (`fn_param(...)`).
    called_wrapped: bool,
    /// Whether EVERY call to `fn_param(...)` happened with `sf_held == true`.
    wrapped_always_guarded: bool,
    /// Every declared second-factor key written on ANY path inside this body.
    sf_written_any: BTreeSet<String>,
    /// FlowState at every normal `return` statement inside this body (used by helper propagation).
    normal_return_states: Vec<FlowState>,
}

impl EvalResult {
    fn new() -> Self {
        EvalResult {
            writes: Vec::new(),
            unreadable: Vec::new(),
            unfooted_libs: BTreeSet::new(),
            called_wrapped: false,
            wrapped_always_guarded: true,
            sf_written_any: BTreeSet::new(),
            normal_return_states: Vec::new(),
        }
    }

    fn merge(&mut self, other: EvalResult) {
        self.writes.extend(other.writes);
        self.unreadable.extend(other.unreadable);
        self.unfooted_libs.extend(other.unfooted_libs);
        self.sf_written_any.extend(other.sf_written_any);
        if other.called_wrapped {
            self.called_wrapped = true;
            if !other.wrapped_always_guarded {
                self.wrapped_always_guarded = false;
            }
        }
    }
}

struct DecoratorInfo {
    guards_sf: bool,
    always_denies: bool,
    writes: Vec<WriteSite>,
    unreadable: Vec<UnreadableSite>,
    unfooted_libs: BTreeSet<String>,
}

#[derive(Clone, Debug)]
struct DeclInfo {
    session_identity_key: Option<String>,
    identity_writers: Option<BTreeSet<String>>,
    second_factor_keys: BTreeSet<String>,
    requirements_file: String,
    declared_libraries: BTreeSet<String>,
    declared_non_2fa_guards: BTreeSet<String>,
}

fn parse_decl(bytes: &[u8]) -> DeclInfo {
    let mut info = DeclInfo {
        session_identity_key: None,
        identity_writers: None,
        second_factor_keys: BTreeSet::new(),
        requirements_file: "requirements.md".to_string(),
        declared_libraries: BTreeSet::new(),
        declared_non_2fa_guards: BTreeSet::new(),
    };
    let Ok(Value::Obj(obj)) = json::parse(bytes) else {
        return info;
    };
    if let Some(Value::Str(s)) = json::get(&obj, "session_identity_key") {
        if !s.is_empty() {
            info.session_identity_key = Some(s.clone());
        }
    }
    if let Some(Value::Arr(arr)) = json::get(&obj, "identity_writers") {
        let mut set = BTreeSet::new();
        for item in arr {
            if let Value::Str(s) = item {
                if !s.is_empty() {
                    set.insert(s.clone());
                }
            }
        }
        info.identity_writers = Some(set);
    }
    if let Some(Value::Arr(arr)) = json::get(&obj, "second_factor_keys") {
        for item in arr {
            if let Value::Str(s) = item {
                if !s.is_empty() {
                    info.second_factor_keys.insert(s.clone());
                }
            }
        }
    }
    if let Some(Value::Str(s)) = json::get(&obj, "requirements_file") {
        if !s.is_empty() {
            info.requirements_file = s.clone();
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
    if let Some(Value::Arr(arr)) = json::get(&obj, "guards") {
        for item in arr {
            let Value::Obj(m) = item else { continue };
            let req = match json::get(m, "requires") {
                Some(Value::Str(s)) => s.as_str(),
                _ => "",
            };
            let key = match json::get(m, "key") {
                Some(Value::Str(s)) => Some(s.as_str()),
                _ => None,
            };
            let is_2fa_guard = req == "session_key_present"
                && key.is_some_and(|k| info.second_factor_keys.contains(k));
            if !is_2fa_guard {
                if let Some(Value::Str(def)) = json::get(m, "definition") {
                    if !def.is_empty() {
                        info.declared_non_2fa_guards.insert(def.clone());
                    }
                }
            }
        }
    }
    info
}

fn check_auth3_claimed(py: &PyInput, req_file: &str) -> bool {
    for row in &py.loaded.sources.rows {
        if row.path == req_file {
            if let Some(bytes) = &row.bytes {
                if let Ok(text) = std::str::from_utf8(bytes) {
                    return text_claims_auth3(text);
                }
            }
        }
    }
    false
}

/// Detect whether a requirements.md document claims Flask AUTH-3 (second-factor identity-write rule).
pub fn text_claims_auth3(text: &str) -> bool {
    for raw in text.lines() {
        let line = raw.trim().to_ascii_lowercase();
        if line.is_empty() || line.starts_with('#') {
            continue;
        }
        if contains_token(&line, "auth-3") {
            return true;
        }
        if (line.contains("second-factor") || line.contains("second factor"))
            && (line.contains("identity") || line.contains("sign") || line.contains("verif"))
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
struct RouteReport {
    qualified: String,
    registration: (String, i64, i64, String),
    writes: Vec<WriteSite>,
    unreadable: Vec<UnreadableSite>,
    unfooted_libs: BTreeSet<String>,
    bad_decorator_order: bool,
    has_unread_inner_decorator: bool,
    wrapper_assumptions: Vec<UnreadableSite>,
}

struct Analysis<'a> {
    decl: DeclInfo,
    auth3_claimed: bool,
    pinned: BTreeMap<String, String>,
    path_to_mod: BTreeMap<&'a str, &'a str>,
    mod_to_path: BTreeMap<&'a str, &'a str>,
    imports: BTreeMap<&'a str, BTreeMap<String, String>>,
    /// path -> fn_name -> NodeId (top-level functions in AST)
    top_funcs: BTreeMap<&'a str, BTreeMap<String, NodeId>>,
    /// path -> Tree reference
    trees: BTreeMap<&'a str, &'a Tree>,
    /// path -> list of syn.dynamic_site line numbers
    dyn_lines_by_file: BTreeMap<&'a str, Vec<i64>>,

    application: Option<String>,
    listing_closed: bool,
    listing_gaps: Vec<String>,
    global_unfooted_2fa: BTreeSet<String>,

    routes: Vec<RouteReport>,
}

impl<'a> Analysis<'a> {
    fn run(x: &Facts<'a>, py: &'a PyInput, listing: &route::PrincipalListing, may_assume: bool) -> Result<Self, Stop> {
        let decl = parse_decl(&py.declaration);
        let auth3_claimed = check_auth3_claimed(py, &decl.requirements_file);
        let mut a = Analysis {
            decl,
            auth3_claimed,
            pinned: BTreeMap::new(),
            path_to_mod: BTreeMap::new(),
            mod_to_path: BTreeMap::new(),
            imports: BTreeMap::new(),
            top_funcs: BTreeMap::new(),
            trees: BTreeMap::new(),
            dyn_lines_by_file: BTreeMap::new(),
            application: listing.application.as_ref().map(|(binding, _)| binding.clone()),
            listing_closed: listing.application.is_some(),
            listing_gaps: Vec::new(),
            global_unfooted_2fa: BTreeSet::new(),
            routes: Vec::new(),
        };
        a.ingest(x, py);
        a.scan_routes(x, listing, may_assume)?;
        Ok(a)
    }

    fn ingest(&mut self, x: &Facts<'a>, py: &'a PyInput) {
        for (_, f) in x.of("pysyn.pinned_package") {
            if let (Some(pkg), Some(rel)) = (x.s(f, "package"), x.s(f, "release")) {
                self.pinned.entry(norm_pkg(pkg)).or_insert_with(|| rel.to_string());
            }
        }

        for (_, f) in x.of("pysyn.module_name") {
            if let (Some(p), Some(m)) = (x.s(f, "path"), x.s(f, "module")) {
                self.path_to_mod.insert(p, m);
                self.mod_to_path.insert(m, p);
            }
        }

        for (_, f) in x.of("syn.file_outcome") {
            if let (Some(p), Some(out)) = (x.s(f, "path"), x.s(f, "outcome")) {
                if !is_test_path(p) && out != "accepted" {
                    self.listing_closed = false;
                    self.listing_gaps.push(format!("file_outcome:{out}:{p}"));
                }
            }
        }

        for (_, f) in x.of("syn.gap") {
            if x.s(f, "withholds_kind") == Some("flask.route")
                && x.s(f, "extent") != Some("fact")
                && x.s(f, "withholds_field").is_none()
            {
                self.listing_closed = false;
                if let Some(c) = x.s(f, "construct") {
                    if !self.listing_gaps.iter().any(|g| g == c) {
                        self.listing_gaps.push(c.to_owned());
                    }
                }
            }
        }

        for (_, f) in x.of("syn.dynamic_site") {
            if let (Some(p), Some(line)) = (x.s(f, "path"), x.i(f, "line")) {
                if !is_test_path(p) {
                    self.dyn_lines_by_file.entry(p).or_default().push(line);
                }
            }
        }

        for (_, f) in x.of("syn.import") {
            let Some(path) = x.s(f, "path") else { continue };
            if is_test_path(path) {
                continue;
            }
            let form = x.s(f, "form").unwrap_or("");
            let module = x.s(f, "module").unwrap_or("");
            let imported = x.s(f, "imported").unwrap_or("");
            let local = x.s(f, "local").unwrap_or("");
            let level = x.i(f, "level").unwrap_or(0);
            let resolved_mod = self.resolve_relative_module(path, module, level);
            let is_from = matches!(form, "from_import" | "from_import_as");
            let target = if is_from {
                if resolved_mod.is_empty() {
                    imported.to_string()
                } else {
                    format!("{resolved_mod}.{imported}")
                }
            } else if matches!(form, "import" | "import_as") {
                resolved_mod
            } else {
                continue;
            };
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
                if let Some(u) = unfooted_2fa_of(&target) {
                    self.global_unfooted_2fa.insert(u);
                }
                if form == "import" && module.contains('.') {
                    self.imports.entry(path).or_default().insert(module.to_string(), module.to_string());
                    self.imports.entry(path).or_default().insert(local_name.clone(), local_name);
                } else {
                    self.imports.entry(path).or_default().insert(local_name, target);
                }
            }
        }

        for lib in &self.decl.declared_libraries {
            let underscored = lib.replace('-', "_");
            if let Some(u) = unfooted_2fa_of(&underscored) {
                self.global_unfooted_2fa.insert(u);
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
                let ty = tree.ty(stmt);
                if ty == "FunctionDef" || ty == "AsyncFunctionDef" {
                    if let Some(name) = tree.str_of(stmt, "name") {
                        self.top_funcs
                            .entry(path.as_str())
                            .or_default()
                            .insert(name.to_string(), stmt);
                    }
                }
            }
        }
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

    fn resolve_expr_symbol(&self, path: &str, tree: &Tree, n: NodeId) -> Option<String> {
        let dotted = expr_dotted(tree, n)?;
        Some(self.resolve_dotted(path, &dotted))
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

    fn is_flask_session(&self, path: &str, tree: &Tree, n: NodeId, state: &FlowState) -> bool {
        if tree.ty(n) == "Name" {
            if let Some(id) = tree.str_of(n, "id") {
                if state.session_aliases.contains(id) {
                    return true;
                }
            }
        }
        let Some(sym) = self.resolve_expr_symbol(path, tree, n) else {
            return false;
        };
        sym == "flask.session"
    }

    fn is_flask_abort(&self, path: &str, tree: &Tree, n: NodeId) -> bool {
        let Some(sym) = self.resolve_expr_symbol(path, tree, n) else {
            return false;
        };
        sym == "flask.abort" || sym == "werkzeug.exceptions.abort"
    }

    fn is_flask_login_user(&self, path: &str, tree: &Tree, n: NodeId, state: &FlowState) -> bool {
        if tree.ty(n) == "Name" {
            if let Some(id) = tree.str_of(n, "id") {
                if state.login_aliases.contains(id) {
                    return true;
                }
            }
        }
        let Some(sym) = self.resolve_expr_symbol(path, tree, n) else {
            return false;
        };
        sym == "flask_login.login_user" || sym == "flask_login.utils.login_user"
    }

    fn resolve_in_repo_func(&self, path: &str, tree: &Tree, callee: NodeId) -> Option<(&'a str, NodeId)> {
        let dotted = expr_dotted(tree, callee)?;
        // 1. Same-file top-level function
        if !dotted.contains('.') {
            if let Some(fmap) = self.top_funcs.get(path) {
                if let Some(&nid) = fmap.get(&dotted) {
                    if let Some((&kpath, _)) = self.trees.get_key_value(path) {
                        return Some((kpath, nid));
                    }
                }
            }
        }
        // 2. Imported in-repo function (with 1-hop re-export resolution)
        let mut cur = self.resolve_dotted(path, &dotted);
        for _ in 0..2 {
            if let Some((mod_part, fn_name)) = cur.rsplit_once('.') {
                if let Some(&tpath) = self.mod_to_path.get(mod_part) {
                    if let Some(fmap) = self.top_funcs.get(tpath) {
                        if let Some(&nid) = fmap.get(fn_name) {
                            return Some((tpath, nid));
                        }
                    }
                    // Follow 1-hop re-export inside `tpath`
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

    fn is_known_benign_ext_decorator(&self, sym: &str) -> bool {
        KNOWN_BENIGN_EXT_DECORATORS.contains(&sym) || self.decl.declared_non_2fa_guards.contains(sym)
    }

    fn is_identity_key(&self, key: &str) -> bool {
        if let Some(decl_key) = &self.decl.session_identity_key {
            return key == decl_key;
        }
        key == "_user_id" || key == "user_id"
    }

    fn identity_key_label(&self) -> String {
        self.decl
            .session_identity_key
            .clone()
            .unwrap_or_else(|| "user_id".to_string())
    }

    fn scan_routes(&mut self, x: &Facts, listing: &route::PrincipalListing, may_assume: bool) -> Result<(), Stop> {
        // A route is keyed by HTTP method and rule. The route inventory binds that
        // key to its actual Python definition and the decorator Flask registered.
        let paths: BTreeSet<_> = listing.views.values().map(|reg| &reg.path)
            .chain(listing.hooks.values().flatten().map(|(path, _)| path)).collect();
        let mut indexes = BTreeMap::new();
        for path in paths {
            if let Some((&source, &tree)) = self.trees.get_key_value(&path[..]) {
                let nodes = node_index::number(tree).ok_or(Stop)?.into_iter()
                    .map(|(raw, index)| (i64::from(index), NodeId(raw))).collect::<BTreeMap<_, _>>();
                indexes.insert(source, (tree, nodes));
            }
        }
        let locate = |path: &str, number: i64| {
            let (&source, (tree, nodes)) = indexes.get_key_value(path)?;
            Some((source, *tree, *nodes.get(&number)?))
        };
        let mut entries = BTreeSet::new();
        for (_, route) in x.of("flask.route") {
            if x.s(route, "listed") != Some("closed") {
                self.listing_closed = false;
            }
            let Some(at) = x.s(route, "at") else {
                self.listing_closed = false;
                continue;
            };
            let hooks = if listing.hooks_unread || listing.unread_hook_routes.contains(at) {
                Outcome::Unread
            } else {
                let steps = listing.hooks.get(at).into_iter().flatten().map(|(path, node)| {
                    locate(path, *node).map_or(Step::Unresolved, |(_, tree, id)| hook_step(tree, id))
                });
                chain(steps, Outcome::Reaches)
            };
            match hooks {
                Outcome::Denied => continue,
                Outcome::Unread => {
                    self.listing_closed = false;
                    self.listing_gaps.push(format!("{at}: pre-view hook effects unread"));
                    continue;
                }
                Outcome::Reaches => {}
            }
            if x.s(route, "view_form") == Some("release") { continue; }
            if let (Some(reg), Some((_, rule))) = (listing.views.get(at), at.split_once(' ')) {
                entries.insert((reg.path.clone(), reg.node, reg.registration, rule.to_owned(), reg.registration_indices.clone()));
            } else {
                self.listing_closed = false;
            }
        }
        for (file, node, route_idx, rule, registrations) in entries {
            let Some((path, tree, fn_node)) = locate(&file, node) else {
                self.listing_closed = false;
                continue;
            };
            let fn_name = tree.str_of(fn_node, "name").unwrap_or("<anon>");
            let mod_name = self.path_to_mod.get(path).copied().unwrap_or("");
            let qualified = if mod_name.is_empty() {
                fn_name.to_string()
            } else {
                format!("{mod_name}.{fn_name}")
            };

            let decs = tree.list(fn_node, "decorator_list");
            let mut dec_sf_held = false;
            let mut dec_always_denies = false;
            let mut bad_decorator_order = false;
            let mut has_unread_inner_decorator = false;
            let mut wrapper_assumptions = Vec::new();
            let mut res = EvalResult::new();

            for (idx, &dec) in decs.iter().enumerate() {
                let idx = idx as i64;
                if registrations.contains(&idx) {
                    continue;
                }
                let is_call = tree.ty(dec) == "Call";
                let callee = if is_call {
                    tree.node(dec, "func").unwrap_or(dec)
                } else {
                    dec
                };
                let dec_line = tree.line(dec);
                let sym_opt = self.resolve_expr_symbol(path, tree, callee);
                if let Some(sym) = &sym_opt {
                    if let Some(u) = unfooted_2fa_of(sym) {
                        res.unfooted_libs.insert(u);
                    }
                }
                if let Some((dpath, dnode)) = self.resolve_in_repo_func(path, tree, callee) {
                    let dinfo = self.inspect_in_repo_decorator(dpath, dnode, is_call);
                    res.writes.extend(dinfo.writes);
                    res.unreadable.extend(dinfo.unreadable);
                    res.unfooted_libs.extend(dinfo.unfooted_libs);
                    if idx > route_idx {
                        if dinfo.guards_sf {
                            dec_sf_held = true;
                        }
                        if dinfo.always_denies {
                            dec_always_denies = true;
                        }
                    } else if dinfo.guards_sf {
                        bad_decorator_order = true;
                    }
                } else {
                    let benign = sym_opt
                        .as_deref()
                        .is_some_and(|s| self.is_known_benign_ext_decorator(s));
                    if !benign {
                        let imported = expr_dotted(tree, callee)
                            .and_then(|s| s.split('.').next().map(str::to_owned))
                            .is_some_and(|name| self.imports.get(path).is_some_and(|imports| imports.contains_key(&name)));
                        let pinned = sym_opt.as_deref().and_then(|s| s.split('.').next())
                            .is_some_and(|module| self.pinned.contains_key(&norm_pkg(module)));
                        let label = sym_opt.unwrap_or_else(|| "<dynamic>".to_string());
                        let site = UnreadableSite {
                            path: path.to_string(),
                            line: dec_line,
                            reason: format!("{path}:{dec_line}: unread external decorator {label}"),
                        };
                        if idx > route_idx {
                            has_unread_inner_decorator = true;
                            if imported && pinned && may_assume {
                                wrapper_assumptions.push(site);
                            } else {
                                res.unreadable.push(site);
                            }
                        }
                    }
                }
            }

            // Foundation 1 Law 2: if an effective decorator beneath @app.route denies EVERY caller
            // without ever calling the wrapped view, the view body is unreachable!
            if !dec_always_denies {
                let mut visited = BTreeSet::new();
                visited.insert((path.to_string(), fn_node.0));
                let init_state = FlowState::initial(dec_sf_held);
                self.collect_dyn_sites(path, tree, fn_node, &mut res);
                let body = tree.list(fn_node, "body");
                let _ = self.eval_stmts(path, tree, &body, init_state, None, 0, &mut visited, &mut res);
            }

            // Condition only the wrapper's noninterference. The writer itself must
            // have a pre-write check, independent of an inferred wrapper guard.
            if dec_sf_held || res.writes.is_empty() || res.writes.iter().any(|w| !w.guarded)
                || !self.route_is_declared_writer(&qualified) {
                res.unreadable.append(&mut wrapper_assumptions);
            }
            self.routes.push(RouteReport {
                qualified,
                registration: (path.to_owned(), node, route_idx, rule),
                writes: res.writes,
                unreadable: res.unreadable,
                unfooted_libs: res.unfooted_libs,
                bad_decorator_order,
                has_unread_inner_decorator,
                wrapper_assumptions,
            });
        }
        Ok(())
    }

    fn collect_dyn_sites(&self, path: &str, tree: &Tree, fn_node: NodeId, res: &mut EvalResult) {
        let Some(lines) = self.dyn_lines_by_file.get(path) else {
            return;
        };
        let Some([start_l, _, end_l, _]) = tree.pos(fn_node) else {
            return;
        };
        for &l in lines {
            if l >= start_l && l <= end_l {
                res.unreadable.push(UnreadableSite {
                    path: path.to_string(),
                    line: l,
                    reason: format!("{path}:{l}: dynamic call or lookup in route/helper"),
                });
            }
        }
    }

    /// Verify that a decorator function's return statements ALWAYS return `Name(target_name)`
    /// (and never fall off the end or return the unwrapped view).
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
                    // Reject any nested return inside if/try returning something else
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

    /// Inspect an in-repo decorator function (`@dec` or `@dec(...)`), ALWAYS checking wrapper writes,
    /// unreadable forms, unfooted libs, return-value integrity (Foundation 1 Law 1), and over-denial (Law 2).
    fn inspect_in_repo_decorator(
        &self,
        path: &'a str,
        dec_node: NodeId,
        is_call: bool,
    ) -> DecoratorInfo {
        let empty = DecoratorInfo {
            guards_sf: false,
            always_denies: false,
            writes: Vec::new(),
            unreadable: Vec::new(),
            unfooted_libs: BTreeSet::new(),
        };
        let Some(&tree) = self.trees.get(path) else {
            return empty;
        };

        let wrapper_pair: Option<(NodeId, String)> = if !is_call {
            let view_param = first_param_name(tree, dec_node);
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
            // 2-level decorator factory: `def outer(...): def dec(view): def wrapper(...): ... return wrapper; return dec`
            let mut found = None;
            for stmt in tree.list(dec_node, "body") {
                let ty = tree.ty(stmt);
                if ty == "FunctionDef" || ty == "AsyncFunctionDef" {
                    let Some(dname) = tree.str_of(stmt, "name") else { continue };
                    if !Self::fn_strictly_returns_name(tree, dec_node, dname) {
                        continue;
                    }
                    let Some(vp) = first_param_name(tree, stmt) else { continue };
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
            // Decorator did not cleanly return a nested wrapper (e.g. returned `view` directly, or dynamic).
            return empty;
        };

        let mut res = EvalResult::new();
        // Check wrapper's own decorators (e.g. @functools.wraps(view) is benign; unknown decorator -> unreadable)
        for wdec in tree.list(w_node, "decorator_list") {
            let wcallee = if tree.ty(wdec) == "Call" {
                tree.node(wdec, "func").unwrap_or(wdec)
            } else {
                wdec
            };
            let wsym = self.resolve_expr_symbol(path, tree, wcallee);
            if !wsym.as_deref().is_some_and(|s| self.is_known_benign_ext_decorator(s)) {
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
        let body = tree.list(w_node, "body");
        let fallthrough = self.eval_stmts(
            path,
            tree,
            &body,
            FlowState::initial(false),
            Some(wrapped_name.as_str()),
            0,
            &mut visited,
            &mut res,
        );
        let guards_sf = !self.decl.second_factor_keys.is_empty()
            && res.called_wrapped
            && res.wrapped_always_guarded
            && res.unreadable.is_empty();
        let always_denies = !res.called_wrapped && fallthrough.is_none() && res.unreadable.is_empty();
        DecoratorInfo {
            guards_sf,
            always_denies,
            writes: res.writes,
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
                        if self.eval_expr(path, tree, val, &mut state, wrapped_param, depth, visited, res) {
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
                        if self.eval_expr(path, tree, val, &mut state, wrapped_param, depth, visited, res) {
                            return None;
                        }
                    }
                    if let Some(tgt) = tree.node(stmt, "target") {
                        self.handle_assign_target(path, tree, tgt, val_opt, &mut state, res);
                    }
                }
                "AugAssign" => {
                    if let Some(val) = tree.node(stmt, "value") {
                        if self.eval_expr(path, tree, val, &mut state, wrapped_param, depth, visited, res) {
                            return None;
                        }
                    }
                    if let Some(tgt) = tree.node(stmt, "target") {
                        self.handle_assign_target(path, tree, tgt, None, &mut state, res);
                    }
                }
                "Expr" => {
                    if let Some(val) = tree.node(stmt, "value") {
                        if self.eval_expr(path, tree, val, &mut state, wrapped_param, depth, visited, res) {
                            return None;
                        }
                    }
                }
                "Return" => {
                    if let Some(val) = tree.node(stmt, "value") {
                        if self.eval_expr(path, tree, val, &mut state, wrapped_param, depth, visited, res) {
                            return None;
                        }
                    }
                    res.normal_return_states.push(state);
                    return None;
                }
                "Raise" => {
                    if let Some(exc) = tree.node(stmt, "exc") {
                        let _ = self.eval_expr(path, tree, exc, &mut state, wrapped_param, depth, visited, res);
                    }
                    return None;
                }
                "If" => {
                    let test_opt = tree.node(stmt, "test");
                    if let Some(t) = test_opt {
                        if self.eval_expr(path, tree, t, &mut state, wrapped_param, depth, visited, res) {
                            return None;
                        }
                    }
                    let body = tree.list(stmt, "body");
                    let orelse = tree.list(stmt, "orelse");

                    // Foundation 1 Laws 1 & 2: prune provably unreachable dead branches on constant conditions.
                    if let Some(t) = test_opt {
                        if let Some(const_b) = const_bool_truthiness(tree, t) {
                            if const_b {
                                match self.eval_stmts(path, tree, &body, state, wrapped_param, depth, visited, res) {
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
                                match self.eval_stmts(path, tree, &orelse, state, wrapped_param, depth, visited, res) {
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
                    }
                    let b_after = self.eval_stmts(
                        path,
                        tree,
                        &body,
                        body_state,
                        wrapped_param,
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
                    let b_after = self.eval_stmts(
                        path,
                        tree,
                        &body,
                        pre_state.clone(),
                        wrapped_param,
                        depth,
                        visited,
                        res,
                    );
                    let try_after = match b_after {
                        Some(bs) if !orelse.is_empty() => self.eval_stmts(
                            path,
                            tree,
                            &orelse,
                            bs,
                            wrapped_param,
                            depth,
                            visited,
                            res,
                        ),
                        other => other,
                    };
                    let mut joined = try_after;
                    for h in handlers {
                        let hbody = tree.list(h, "body");
                        let h_after = self.eval_stmts(
                            path,
                            tree,
                            &hbody,
                            pre_state.clone(),
                            wrapped_param,
                            depth,
                            visited,
                            res,
                        );
                        joined = match (joined, h_after) {
                            (None, x) | (x, None) => x,
                            (Some(a), Some(b)) => Some(a.join(&b)),
                        };
                    }
                    if !finalbody.is_empty() {
                        // Foundation 1 Law 1: `finally` executes on BOTH normal exit AND exception/abort exit
                        // from inside `try`! Therefore `f_in` MUST include `pre_state` (never `joined` alone).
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
                            if self.eval_expr(path, tree, ctx, &mut state, wrapped_param, depth, visited, res) {
                                return None;
                            }
                        }
                    }
                    let body = tree.list(stmt, "body");
                    match self.eval_stmts(path, tree, &body, state, wrapped_param, depth, visited, res) {
                        None => return None,
                        Some(s) => state = s,
                    }
                }
                "For" | "AsyncFor" | "While" => {
                    let test_opt = tree.node(stmt, "test");
                    if let Some(t) = test_opt {
                        if self.eval_expr(path, tree, t, &mut state, wrapped_param, depth, visited, res) {
                            return None;
                        }
                    }
                    if let Some(it) = tree.node(stmt, "iter") {
                        if self.eval_expr(path, tree, it, &mut state, wrapped_param, depth, visited, res) {
                            return None;
                        }
                    }
                    let body = tree.list(stmt, "body");
                    let orelse = tree.list(stmt, "orelse");
                    let skip_body = tree.ty(stmt) == "While"
                        && test_opt.is_some_and(|t| const_bool_truthiness(tree, t) == Some(false));
                    if !skip_body {
                        let _ = self.eval_stmts(path, tree, &body, state.clone(), wrapped_param, depth, visited, res);
                    }
                    let _ = self.eval_stmts(path, tree, &orelse, state.clone(), wrapped_param, depth, visited, res);
                }
                _ => {
                    for kid in tree.kids(stmt) {
                        let _ = self.eval_expr(path, tree, *kid, &mut state, wrapped_param, depth, visited, res);
                    }
                }
            }
        }
        Some(state)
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
                    if self.is_flask_session(path, tree, obj, state) {
                        let line = tree.line(tgt);
                        if let Some(slice) = tree.node(tgt, "slice") {
                            if let Some(k) = const_str(tree, slice) {
                                if self.decl.second_factor_keys.contains(k) {
                                    state.sf_written_in_route.insert(k.to_string());
                                    res.sf_written_any.insert(k.to_string());
                                }
                                if self.is_identity_key(k) {
                                    res.writes.push(WriteSite {
                                        path: path.to_string(),
                                        line,
                                        key: k.to_string(),
                                        lib: WriteLib::Flask,
                                        guarded: state.sf_held,
                                        poisoned_same_route: !state.sf_written_in_route.is_empty() && !state.sf_held,
                                    });
                                }
                            } else {
                                res.unreadable.push(UnreadableSite {
                                    path: path.to_string(),
                                    line,
                                    reason: format!("{path}:{line}: dynamic session key write"),
                                });
                            }
                        }
                    }
                }
            }
            "Name" => {
                if let Some(name) = tree.str_of(tgt, "id") {
                    let non_null = val_opt.is_some_and(|v| self.requires_present_non_null(path, tree, v, state));
                    state.sf_null_default_vars.remove(name);
                    if non_null { state.sf_null_default_vars.insert(name.to_owned()); }
                    state.sf_local_vars.remove(name);
                    state.session_aliases.remove(name);
                    state.login_aliases.remove(name);
                    if let Some(val) = val_opt {
                        if self.session_get_sf_key(path, tree, val, state).is_some() {
                            state.sf_local_vars.insert(name.to_string());
                        }
                        if self.is_flask_session(path, tree, val, state) {
                            state.session_aliases.insert(name.to_string());
                        }
                        if self.is_flask_login_user(path, tree, val, state) {
                            state.login_aliases.insert(name.to_string());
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

    /// Structured Python expression evaluator. Returns `true` iff this expression unconditionally aborts/raises.
    #[allow(clippy::too_many_arguments)]
    fn eval_expr(
        &self,
        path: &'a str,
        tree: &'a Tree,
        expr: NodeId,
        state: &mut FlowState,
        wrapped_param: Option<&str>,
        depth: usize,
        visited: &mut BTreeSet<(String, u32)>,
        res: &mut EvalResult,
    ) -> bool {
        match tree.ty(expr) {
            "Lambda" => {
                // Foundation 1 Law 2: lambda body does NOT execute at definition time!
                // If it references session/login_user, mark conservative unread `(b)` rather than false `disproven`.
                if let Some(body) = tree.node(expr, "body") {
                    for n in tree.walk(body) {
                        if self.is_flask_session(path, tree, n, state)
                            || self.is_flask_login_user(path, tree, n, state)
                        {
                            let l = tree.line(expr);
                            res.unreadable.push(UnreadableSite {
                                path: path.to_string(),
                                line: l,
                                reason: format!("{path}:{l}: lambda referencing session or login_user"),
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
                    if self.eval_expr(path, tree, t, state, wrapped_param, depth, visited, res) {
                        return true;
                    }
                    if let Some(cb) = const_bool_truthiness(tree, t) {
                        let branch = if cb { tree.node(expr, "body") } else { tree.node(expr, "orelse") };
                        return branch.is_some_and(|b| {
                            self.eval_expr(path, tree, b, state, wrapped_param, depth, visited, res)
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
                }
                let b_exit = tree.node(expr, "body").is_some_and(|b| {
                    self.eval_expr(path, tree, b, &mut body_state, wrapped_param, depth, visited, res)
                });
                let e_exit = tree.node(expr, "orelse").is_some_and(|e| {
                    self.eval_expr(path, tree, e, &mut else_state, wrapped_param, depth, visited, res)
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
                if self.eval_expr(path, tree, vals[0], state, wrapped_param, depth, visited, res) {
                    return true;
                }
                let mut cur = state.clone();
                for i in 0..vals.len().saturating_sub(1) {
                    if op_ty == "And" && self.test_requires_sf_true(path, tree, vals[i], &cur) {
                        cur.sf_held = true;
                    } else if op_ty == "Or" && self.test_false_guarantees_sf(path, tree, vals[i], &cur) {
                        cur.sf_held = true;
                    }
                    let _ = self.eval_expr(path, tree, vals[i + 1], &mut cur, wrapped_param, depth, visited, res);
                    state.sf_written_in_route.extend(cur.sf_written_in_route.iter().cloned());
                }
                false
            }
            "Call" => {
                let Some(func) = tree.node(expr, "func") else {
                    return false;
                };
                let line = tree.line(expr);
                // Evaluate callee expression first (if nested), then arguments left-to-right
                if !matches!(tree.ty(func), "Name" | "Attribute") {
                    if self.eval_expr(path, tree, func, state, wrapped_param, depth, visited, res) {
                        return true;
                    }
                } else if tree.ty(func) == "Attribute" {
                    if let Some(recv) = tree.node(func, "value") {
                        if self.eval_expr(path, tree, recv, state, wrapped_param, depth, visited, res) {
                            return true;
                        }
                    }
                }
                let args = tree.list(expr, "args");
                let kws = tree.list(expr, "keywords");
                for &a in &args {
                    if self.eval_expr(path, tree, a, state, wrapped_param, depth, visited, res) {
                        return true;
                    }
                }
                for &kw in &kws {
                    if let Some(v) = tree.node(kw, "value") {
                        if self.eval_expr(path, tree, v, state, wrapped_param, depth, visited, res) {
                            return true;
                        }
                    }
                }

                // 0. `flask.abort(...)`
                if self.is_flask_abort(path, tree, func) {
                    return true;
                }

                // 1. Wrapped view call in a decorator wrapper
                if let Some(wp) = wrapped_param {
                    if tree.ty(func) == "Name" && tree.str_of(func, "id") == Some(wp) {
                        res.called_wrapped = true;
                        if !state.sf_held {
                            res.wrapped_always_guarded = false;
                        }
                    }
                }

                // 2. Unfooted 2FA library call
                let sym_opt = self.resolve_expr_symbol(path, tree, func);
                if let Some(sym) = &sym_opt {
                    if let Some(u) = unfooted_2fa_of(sym) {
                        res.unfooted_libs.insert(u);
                    }
                }

                // 3. `flask_login.login_user(...)` (or local alias)
                if self.is_flask_login_user(path, tree, func, state) {
                    res.writes.push(WriteSite {
                        path: path.to_string(),
                        line,
                        key: self.identity_key_label(),
                        lib: WriteLib::FlaskLogin,
                        guarded: state.sf_held,
                        poisoned_same_route: !state.sf_written_in_route.is_empty() && !state.sf_held,
                    });
                    return false;
                }

                // 4. `session.setdefault(k, ...)` and `session.update(...)`
                if tree.ty(func) == "Attribute" {
                    let attr = tree.str_of(func, "attr").unwrap_or("");
                    if let Some(recv) = tree.node(func, "value") {
                        if self.is_flask_session(path, tree, recv, state) {
                            if attr == "setdefault" {
                                if let Some(&a0) = args.first() {
                                    if let Some(k) = const_str(tree, a0) {
                                        if self.decl.second_factor_keys.contains(k) {
                                            state.sf_written_in_route.insert(k.to_string());
                                            res.sf_written_any.insert(k.to_string());
                                        }
                                        if self.is_identity_key(k) {
                                            res.writes.push(WriteSite {
                                                path: path.to_string(),
                                                line,
                                                key: k.to_string(),
                                                lib: WriteLib::Flask,
                                                guarded: state.sf_held,
                                                poisoned_same_route: !state.sf_written_in_route.is_empty()
                                                    && !state.sf_held,
                                            });
                                        }
                                    } else {
                                        res.unreadable.push(UnreadableSite {
                                            path: path.to_string(),
                                            line,
                                            reason: format!("{path}:{line}: dynamic session.setdefault key"),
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
                                                    if self.decl.second_factor_keys.contains(k) {
                                                        state.sf_written_in_route.insert(k.to_string());
                                                        res.sf_written_any.insert(k.to_string());
                                                    }
                                                    if self.is_identity_key(k) {
                                                        res.writes.push(WriteSite {
                                                            path: path.to_string(),
                                                            line,
                                                            key: k.to_string(),
                                                            lib: WriteLib::Flask,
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
                                        if self.decl.second_factor_keys.contains(k) {
                                            state.sf_written_in_route.insert(k.to_string());
                                            res.sf_written_any.insert(k.to_string());
                                        }
                                        if self.is_identity_key(k) {
                                            res.writes.push(WriteSite {
                                                path: path.to_string(),
                                                line,
                                                key: k.to_string(),
                                                lib: WriteLib::Flask,
                                                guarded: state.sf_held,
                                                poisoned_same_route: !state.sf_written_in_route.is_empty()
                                                    && !state.sf_held,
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
                                        reason: format!("{path}:{line}: dynamic session.update argument"),
                                    });
                                }
                                return false;
                            }
                            return false;
                        }
                    }
                }

                // 4b. Computed callee (`HANDLERS[name](...)`, `get_fn()(...)`, `(a if c else b)(...)`)
                if matches!(tree.ty(func), "Subscript" | "Call" | "IfExp") {
                    res.unreadable.push(UnreadableSite {
                        path: path.to_string(),
                        line,
                        reason: format!("{path}:{line}: dynamic or computed callee in route/helper"),
                    });
                    return false;
                }

                // 5. Resolved in-repo helper function call (cycle/depth bounded -> conservative unread on overflow)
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
                    let mut helper_always_exits = false;
                    if let Some(&htree) = self.trees.get(hpath) {
                        let mut sub = EvalResult::new();
                        self.collect_dyn_sites(hpath, htree, hnode, &mut sub);
                        let hbody = htree.list(hnode, "body");
                        let hstate = FlowState {
                            sf_held: state.sf_held,
                            sf_local_vars: BTreeSet::new(),
                            sf_null_default_vars: BTreeSet::new(),
                            sf_written_in_route: state.sf_written_in_route.clone(),
                            session_aliases: BTreeSet::new(),
                            login_aliases: BTreeSet::new(),
                        };
                        let fallthrough = self.eval_stmts(
                            hpath,
                            htree,
                            &hbody,
                            hstate,
                            None,
                            depth + 1,
                            visited,
                            &mut sub,
                        );
                        // Propagate any 2FA key written inside the helper back to caller (prevents poisoning bypass!)
                        state.sf_written_in_route.extend(sub.sf_written_any.iter().cloned());
                        let mut normal_exits = std::mem::take(&mut sub.normal_return_states);
                        if let Some(ft) = fallthrough {
                            normal_exits.push(ft);
                        }
                        if normal_exits.is_empty() && sub.unreadable.is_empty() {
                            helper_always_exits = true;
                        } else if !normal_exits.is_empty()
                            && normal_exits.iter().all(|s| s.sf_held)
                            && sub.sf_written_any.is_empty()
                            && sub.unreadable.is_empty()
                        {
                            state.sf_held = true;
                        }
                        res.merge(sub);
                    }
                    visited.remove(&key);
                    return helper_always_exits;
                }

                // 6. Unresolved external call receiving `session` or `login_user` as an argument -> conservative unread
                let is_safe_inspect = sym_opt
                    .as_deref()
                    .is_some_and(|s| SAFE_INSPECT_CALLS.contains(&s));
                if !is_safe_inspect {
                    let passes_sensitive = args.iter().any(|&a| {
                        self.is_flask_session(path, tree, a, state)
                            || self.is_flask_login_user(path, tree, a, state)
                    }) || kws.iter().any(|&kw| {
                        tree.node(kw, "value").is_some_and(|v| {
                            self.is_flask_session(path, tree, v, state)
                                || self.is_flask_login_user(path, tree, v, state)
                        })
                    });
                    if passes_sensitive {
                        res.unreadable.push(UnreadableSite {
                            path: path.to_string(),
                            line,
                            reason: format!(
                                "{path}:{line}: session or login_user passed to unresolved callable {}",
                                sym_opt.as_deref().unwrap_or("<expr>")
                            ),
                        });
                    }
                }
                false
            }
            "ListComp" | "SetComp" | "DictComp" | "GeneratorExp" => {
                // Evaluate only outer iterable(s) and inner expressions without letting comprehension exits kill outer flow.
                for kid in tree.kids(expr) {
                    let mut tmp = state.clone();
                    let _ = self.eval_expr(path, tree, *kid, &mut tmp, wrapped_param, depth, visited, res);
                    state.sf_written_in_route.extend(tmp.sf_written_in_route);
                }
                false
            }
            _ => {
                for kid in tree.kids(expr) {
                    if self.eval_expr(path, tree, *kid, state, wrapped_param, depth, visited, res) {
                        return true;
                    }
                }
                false
            }
        }
    }

    /// If `expr` is `session.get(sf_key)`, `session.pop(sf_key, falsy)`, or `session[sf_key]`
    /// where `sf_key` is a declared second-factor key NOT written earlier in the same route,
    /// return `Some(sf_key)`.
    fn session_get_sf_key(&self, path: &str, tree: &Tree, expr: NodeId, state: &FlowState) -> Option<String> {
        match tree.ty(expr) {
            "Call" => {
                let func = tree.node(expr, "func")?;
                let attr = tree.str_of(func, "attr")?;
                if tree.ty(func) != "Attribute" || (attr != "get" && attr != "pop") {
                    return None;
                }
                let recv = tree.node(func, "value")?;
                if !self.is_flask_session(path, tree, recv, state) {
                    return None;
                }
                let args = tree.list(expr, "args");
                let a0 = *args.first()?;
                let k = const_str(tree, a0)?;
                if !self.decl.second_factor_keys.contains(k) || state.sf_written_in_route.contains(k) {
                    return None;
                }
                if let Some(&a1) = args.get(1) {
                    if !is_falsy_constant(tree, a1) {
                        return None;
                    }
                }
                for kw in tree.list(expr, "keywords") {
                    if tree.str_of(kw, "arg") == Some("default") {
                        if let Some(v) = tree.node(kw, "value") {
                            if !is_falsy_constant(tree, v) {
                                return None;
                            }
                        }
                    }
                }
                Some(k.to_string())
            }
            "Subscript" => {
                let obj = tree.node(expr, "value")?;
                if !self.is_flask_session(path, tree, obj, state) {
                    return None;
                }
                let slice = tree.node(expr, "slice")?;
                let k = const_str(tree, slice)?;
                if !self.decl.second_factor_keys.contains(k) || state.sf_written_in_route.contains(k) {
                    return None;
                }
                Some(k.to_string())
            }
            _ => None,
        }
    }

    fn is_sf_value_expr(&self, path: &str, tree: &Tree, expr: NodeId, state: &FlowState) -> bool {
        if self.session_get_sf_key(path, tree, expr, state).is_some() {
            return true;
        }
        if tree.ty(expr) == "Name" {
            if let Some(id) = tree.str_of(expr, "id") {
                return state.sf_local_vars.contains(id);
            }
        }
        false
    }

    fn requires_present_non_null(&self, path: &str, tree: &Tree, expr: NodeId, state: &FlowState) -> bool {
        if tree.ty(expr) == "Name" {
            return tree.str_of(expr, "id").is_some_and(|id| state.sf_null_default_vars.contains(id));
        }
        if self.session_get_sf_key(path, tree, expr, state).is_none() { return false; }
        if tree.ty(expr) == "Subscript" { return true; }
        let args = tree.list(expr, "args");
        args.get(1).is_none_or(|&v| is_none_constant(tree, v))
            && tree.list(expr, "keywords").iter().all(|&kw|
                tree.str_of(kw, "arg") == Some("default")
                    && tree.node(kw, "value").is_some_and(|v| is_none_constant(tree, v)))
    }

    fn test_requires_sf_true(&self, path: &str, tree: &Tree, test: NodeId, state: &FlowState) -> bool {
        if self.decl.second_factor_keys.is_empty() {
            return false;
        }
        match tree.ty(test) {
            "Call" | "Subscript" | "Name" => self.is_sf_value_expr(path, tree, test, state),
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
                            if self.decl.second_factor_keys.contains(k)
                                && !state.sf_written_in_route.contains(k)
                                && self.is_flask_session(path, tree, right, state)
                            {
                                return true;
                            }
                        }
                        false
                    }
                    "IsNot" | "NotEq" => {
                        (self.requires_present_non_null(path, tree, left, state) && is_none_constant(tree, right))
                            || (self.requires_present_non_null(path, tree, right, state) && is_none_constant(tree, left))
                    }
                    "Is" | "Eq" => {
                        (self.is_sf_value_expr(path, tree, left, state) && is_truthy_constant(tree, right))
                            || (self.is_sf_value_expr(path, tree, right, state) && is_truthy_constant(tree, left))
                    }
                    _ => false,
                }
            }
            _ => false,
        }
    }

    fn test_false_guarantees_sf(&self, path: &str, tree: &Tree, test: NodeId, state: &FlowState) -> bool {
        if self.decl.second_factor_keys.is_empty() {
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
                            if self.decl.second_factor_keys.contains(k)
                                && !state.sf_written_in_route.contains(k)
                                && self.is_flask_session(path, tree, right, state)
                            {
                                return true;
                            }
                        }
                        false
                    }
                    "Is" | "Eq" => {
                        (self.requires_present_non_null(path, tree, left, state) && is_none_constant(tree, right))
                            || (self.requires_present_non_null(path, tree, right, state) && is_none_constant(tree, left))
                    }
                    "IsNot" | "NotEq" => {
                        (self.is_sf_value_expr(path, tree, left, state) && is_truthy_constant(tree, right))
                            || (self.is_sf_value_expr(path, tree, right, state) && is_truthy_constant(tree, left))
                    }
                    _ => false,
                }
            }
            _ => false,
        }
    }

    fn route_is_declared_writer(&self, qualified: &str) -> bool {
        let Some(set) = &self.decl.identity_writers else {
            return true;
        };
        set.contains(qualified)
    }

    fn into_draft(&self) -> Draft {
        let routes_read = self.routes.len() as i64;
        let second_factor_declared = !self.decl.second_factor_keys.is_empty();
        let auth3_claimed = self.auth3_claimed;
        let writers: Vec<&RouteReport> = self.routes.iter().filter(|r| !r.writes.is_empty()).collect();
        let writer_routes_seen = writers.len() as i64;

        let mut all_unfooted: BTreeSet<String> = self.global_unfooted_2fa.clone();
        for r in &self.routes {
            all_unfooted.extend(r.unfooted_libs.iter().cloned());
        }

        let writers_summary: String = if writers.is_empty() {
            "none".to_string()
        } else {
            writers
                .iter()
                .map(|r| {
                    let w0 = &r.writes[0];
                    format!("{}@{}:{}", r.qualified, w0.path, w0.line)
                })
                .collect::<Vec<_>>()
                .join(", ")
        };
        let sf_keys_summary: String = if self.decl.second_factor_keys.is_empty() {
            "none".to_string()
        } else {
            self.decl.second_factor_keys.iter().cloned().collect::<Vec<_>>().join(",")
        };
        let unfooted_summary: String = if all_unfooted.is_empty() {
            "none".to_string()
        } else {
            all_unfooted.iter().cloned().collect::<Vec<_>>().join(",")
        };

        // 1. If route listing is NOT closed:
        //    Only a confirmed `flask.route` with zero unread inner decorators and a self-contained violation may fail.
        if !self.listing_closed {
            let mut confirmed_fail: Option<(WriteLib, String)> = None;
            for r in &writers {
                if r.has_unread_inner_decorator {
                    continue;
                }
                if !self.route_is_declared_writer(&r.qualified) {
                    let w = &r.writes[0];
                    confirmed_fail = Some((
                        w.lib,
                        format!(
                            "{}:{}: undeclared identity writer {} sets session key {}",
                            w.path, w.line, r.qualified, w.key
                        ),
                    ));
                    break;
                }
                if second_factor_declared || auth3_claimed {
                    if let Some(w) = r.writes.iter().find(|w| !w.guarded) {
                        confirmed_fail = Some((
                            w.lib,
                            format!(
                                "{}:{}: route {} writes session identity key {} without declared second-factor key",
                                w.path, w.line, r.qualified, w.key
                            ),
                        ));
                        break;
                    }
                }
            }
            if let Some((lib, msg)) = confirmed_fail {
                let lib_s = lib.as_str();
                let rel = self.pinned.get(lib_s).cloned();
                return self.make_draft(
                    "fails",
                    Some(lib_s),
                    rel,
                    routes_read,
                    writer_routes_seen,
                    1,
                    0,
                    Some(msg.clone()),
                    Some(msg),
                );
            }
            let detail = format!(
                "route listing not closed: {} | writers={} | 2fa_keys={} | unfooted_2fa={}",
                self.listing_gaps.join(", "),
                writers_summary,
                sf_keys_summary,
                unfooted_summary,
            );
            return self.make_draft(
                "route_form_unread",
                None,
                None,
                routes_read,
                writer_routes_seen,
                0,
                0,
                None,
                Some(detail),
            );
        }

        // 2. Route listing IS closed: evaluate all routes cleanly.
        let mut failures: Vec<(WriteLib, String)> = Vec::new();
        let mut unreadables: Vec<String> = Vec::new();

        // 2a. Undeclared identity writer check (Foundation 1 Law 2: skip routes wrapped by an unread inner decorator)
        for r in &writers {
            if !r.has_unread_inner_decorator && !self.route_is_declared_writer(&r.qualified) {
                let w = &r.writes[0];
                failures.push((
                    w.lib,
                    format!(
                        "{}:{}: undeclared identity writer {} sets session key {}",
                        w.path, w.line, r.qualified, w.key
                    ),
                ));
            }
        }

        // 2b. Collect all unreadable / dynamic / unread-decorator sites
        for r in &self.routes {
            for u in &r.unreadable {
                unreadables.push(u.reason.clone());
            }
            if writer_routes_seen != 1 {
                unreadables.extend(r.wrapper_assumptions.iter().map(|site| site.reason.clone()));
            }
        }

        // 2c. When neither second_factor_keys nor AUTH-3 claim is present:
        if !second_factor_declared && !auth3_claimed {
            if let Some((lib, msg)) = failures.first() {
                let lib_s = lib.as_str();
                let rel = self.pinned.get(lib_s).cloned();
                return self.make_draft(
                    "fails",
                    Some(lib_s),
                    rel,
                    routes_read,
                    writer_routes_seen,
                    failures.len() as i64,
                    unreadables.len() as i64,
                    Some(msg.clone()),
                    Some(msg.clone()),
                );
            }
            // Foundation 1 Law 3: never emit unearned `no_case` when any route has an unread decorator or dynamic site
            if !unreadables.is_empty() {
                let first = unreadables[0].clone();
                return self.make_draft(
                    "guard_form_outside_subset",
                    None,
                    None,
                    routes_read,
                    writer_routes_seen,
                    0,
                    unreadables.len() as i64,
                    Some(first.clone()),
                    Some(first),
                );
            }
            return self.make_draft(
                "no_case",
                None,
                None,
                routes_read,
                writer_routes_seen,
                0,
                0,
                None,
                Some(format!(
                    "no second_factor_keys declared, AUTH-3 unclaimed, no undeclared identity writer (writers={})",
                    writers_summary
                )),
            );
        }

        // 2d. `second_factor_declared || auth3_claimed`:
        //     Second writer route (only when both routes have no unread inner decorator that could deny all callers)
        let mut definite_writers = writers.iter().copied().filter(|r| !r.has_unread_inner_decorator);
        if let Some(first) = definite_writers.next()
            && let Some(second) = definite_writers.find(|r| {
                let target = self.application.as_ref();
                crate::guard_dominance::repeated_on_target(
                    target.map(|app| (&first.registration, app)), target.map(|app| (&r.registration, app)))
            })
        {
            let w = &second.writes[0];
            failures.push((
                w.lib,
                format!(
                    "{}:{}: second route {} also writes session identity key {} (first writer: {})",
                    w.path, w.line, second.qualified, w.key, first.qualified
                ),
            ));
        }

        //     Check every write site on every writer route without an unread inner decorator
        for r in &writers {
            if r.has_unread_inner_decorator {
                continue;
            }
            for w in &r.writes {
                if !w.guarded {
                    let why = if !second_factor_declared {
                        format!(
                            "{}:{}: AUTH-3 claimed with no second_factor_keys declared and route {} writes session key {} unguarded",
                            w.path, w.line, r.qualified, w.key
                        )
                    } else if w.poisoned_same_route {
                        format!(
                            "{}:{}: route {} sets a second-factor key in the same request before writing session key {}",
                            w.path, w.line, r.qualified, w.key
                        )
                    } else if r.bad_decorator_order {
                        format!(
                            "{}:{}: route {} places second-factor guard decorator above route decorator before writing session key {}",
                            w.path, w.line, r.qualified, w.key
                        )
                    } else {
                        format!(
                            "{}:{}: route {} writes session identity key {} without requiring a declared second-factor key on every path",
                            w.path, w.line, r.qualified, w.key
                        )
                    };
                    failures.push((w.lib, why));
                }
            }
        }

        if let Some((lib, msg)) = failures.first() {
            let lib_s = lib.as_str();
            let rel = self.pinned.get(lib_s).cloned();
            return self.make_draft(
                "fails",
                Some(lib_s),
                rel,
                routes_read,
                writer_routes_seen,
                failures.len() as i64,
                unreadables.len() as i64,
                Some(msg.clone()),
                Some(msg.clone()),
            );
        }

        // 2e. Missing context / unreadable / D-0482 unfooted 2FA library (NEVER silent `holds`!)
        if !unreadables.is_empty() {
            let first = unreadables[0].clone();
            return self.make_draft(
                "guard_form_outside_subset",
                None,
                None,
                routes_read,
                writer_routes_seen,
                0,
                unreadables.len() as i64,
                Some(first.clone()),
                Some(first),
            );
        }

        if !all_unfooted.is_empty() {
            let msg = format!(
                "unfooted third-party second-factor library present: {}",
                unfooted_summary
            );
            return self.make_draft(
                "guard_form_outside_subset",
                None,
                None,
                routes_read,
                writer_routes_seen,
                0,
                1,
                Some(msg.clone()),
                Some(msg),
            );
        }

        if writers.is_empty() {
            let msg = if !second_factor_declared {
                "AUTH-3 claimed in requirements with no second_factor_keys declared and 0 identity writers".to_string()
            } else {
                format!(
                    "second_factor_keys ({}) declared with 0 routes writing session identity key",
                    sf_keys_summary
                )
            };
            return self.make_draft(
                "guard_form_outside_subset",
                None,
                None,
                routes_read,
                0,
                0,
                0,
                Some(msg.clone()),
                Some(msg),
            );
        }

        // 2f. HOLDS: single declared writer route, every write site guarded on every path!
        let mut used_libs: BTreeSet<WriteLib> = BTreeSet::new();
        for r in &writers {
            for w in &r.writes {
                used_libs.insert(w.lib);
            }
        }
        let primary_lib = if used_libs.contains(&WriteLib::FlaskLogin) {
            WriteLib::FlaskLogin.as_str()
        } else {
            WriteLib::Flask.as_str()
        };
        let primary_rel = self.pinned.get(primary_lib).cloned();
        let detail = format!(
            "1 guarded identity writer ({}) requiring declared second_factor_keys ({}) under {}",
            writers_summary, sf_keys_summary, primary_lib
        );
        self.make_draft(
            "holds",
            Some(primary_lib),
            primary_rel,
            routes_read,
            writer_routes_seen,
            0,
            0,
            None,
            Some(detail),
        )
    }

    #[allow(clippy::too_many_arguments)]
    fn make_draft(
        &self,
        outcome: &str,
        primary_library: Option<&str>,
        primary_release: Option<String>,
        routes_read: i64,
        writer_routes_seen: i64,
        failing_routes: i64,
        unreadable_routes: i64,
        first_finding: Option<String>,
        detail: Option<String>,
    ) -> Draft {
        Draft {
            kind: KIND,
            values: vec![
                ("doc", Value::Str("second_factor".to_string())),
                ("outcome", Value::Str(outcome.to_string())),
                (
                    "primary_library",
                    primary_library.map_or(Value::Null, |s| Value::Str(s.to_string())),
                ),
                (
                    "primary_release",
                    primary_release.map_or(Value::Null, Value::Str),
                ),
                ("routes_read", Value::Int(routes_read.to_string())),
                ("writer_routes_seen", Value::Int(writer_routes_seen.to_string())),
                ("failing_routes", Value::Int(failing_routes.to_string())),
                ("unreadable_routes", Value::Int(unreadable_routes.to_string())),
                ("listing_closed", Value::Bool(self.listing_closed)),
                (
                    "second_factor_declared",
                    Value::Bool(!self.decl.second_factor_keys.is_empty()),
                ),
                ("auth3_claimed", Value::Bool(self.auth3_claimed)),
                (
                    "first_finding",
                    first_finding.map_or(Value::Null, Value::Str),
                ),
                ("detail", detail.map_or(Value::Null, Value::Str)),
            ],
        }
    }
}

// Only a side-effect-free hook body may contribute an unconditional dispatch
// result. A writer inside a more complex hook must stay in the open census.
fn hook_step(tree: &Tree, function: NodeId) -> Step {
    let Some(args) = tree.node(function, "args") else { return Step::Unresolved };
    if tree.ty(function) != "FunctionDef"
        || ["posonlyargs", "args", "kwonlyargs"].iter().any(|field| !tree.list(args, field).is_empty())
        || tree.node(args, "vararg").is_some() || tree.node(args, "kwarg").is_some() {
        return Step::Unresolved;
    }
    for stmt in tree.list(function, "body") {
        match tree.ty(stmt) {
            "Pass" => {}
            "Expr" if tree.node(stmt, "value").is_some_and(|v| const_str(tree, v).is_some()) => {}
            "Return" => {
                let Some(value) = tree.node(stmt, "value") else { return Step::Forward };
                if is_none_constant(tree, value) { return Step::Forward; }
                if tree.ty(value) == "Tuple" {
                    let parts = tree.list(value, "elts");
                    if let [body, status] = parts.as_slice()
                        && const_str(tree, *body).is_some()
                        && tree.ty(*status) == "Constant"
                        && matches!(tree.scalar(*status, "value"), Some(Value::Int(code)) if code == "401" || code == "403") {
                        return Step::Deny;
                    }
                }
                return Step::Unresolved;
            }
            _ => return Step::Unresolved,
        }
    }
    Step::Forward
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
        "Constant" => crate::pysyn::control::constant_truth(tree, n),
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

fn is_falsy_constant(tree: &Tree, n: NodeId) -> bool {
    if tree.ty(n) != "Constant" {
        return false;
    }
    match tree.scalar(n, "value") {
        Some(Value::Null) | None => true,
        Some(Value::Bool(b)) => !*b,
        Some(Value::Str(s)) => s.is_empty(),
        Some(Value::Int(s)) => s == "0",
        _ => false,
    }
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

fn first_param_name(tree: &Tree, fn_node: NodeId) -> Option<String> {
    let args = tree.node(fn_node, "args")?;
    for field in ["posonlyargs", "args"] {
        let list = tree.list(args, field);
        if let Some(&first) = list.first() {
            if let Some(a) = tree.str_of(first, "arg") {
                return Some(a.to_string());
            }
        }
    }
    None
}

fn unfooted_2fa_of(sym: &str) -> Option<String> {
    let head = sym.split('.').next().unwrap_or(sym);
    for &u in UNFOOTED_2FA_MODULES {
        if head == u {
            return Some(u.to_string());
        }
    }
    let low = sym.to_ascii_lowercase();
    if head == "authlib" && (low.contains("otp") || low.contains("totp") || low.contains("hotp")) {
        return Some("authlib-otp".to_string());
    }
    None
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn test_claims_auth3_detection() {
        assert!(text_claims_auth3("- R3 [auth]: The signed-in identity is set only after second-factor verification."));
        assert!(text_claims_auth3("- AUTH-3: required for all logins"));
        assert!(!text_claims_auth3("- R1: No route outside public routes is reachable without signing in."));
        assert!(!text_claims_auth3("# Second-factor heading only"));
    }

    #[test]
    fn test_unfooted_2fa_detection() {
        assert_eq!(unfooted_2fa_of("pyotp.TOTP"), Some("pyotp".to_string()));
        assert_eq!(unfooted_2fa_of("flask_security.utils"), Some("flask_security".to_string()));
        assert_eq!(unfooted_2fa_of("authlib.jose.otp"), Some("authlib-otp".to_string()));
        assert_eq!(unfooted_2fa_of("flask.session"), None);
        assert_eq!(unfooted_2fa_of("flask_login.login_user"), None);
    }

    #[test]
    fn test_is_test_path() {
        assert!(is_test_path("tests/test_login.py"));
        assert!(is_test_path("pkg/test_auth_flow.py"));
        assert!(!is_test_path("powerdnsadmin/routes/index.py"));
        assert!(!is_test_path("app/__init__.py"));
    }

    #[test]
    fn test_norm_pkg() {
        assert_eq!(norm_pkg("Flask_Login"), "flask-login");
        assert_eq!(norm_pkg("Flask"), "flask");
    }
}
