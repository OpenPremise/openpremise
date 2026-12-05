//! Django non-session credential rules: `django.token_expiry` (IDENT-7) and `django.token_verifier` (IDENT-9).
//!
//! Credential-level facts over the Python syntax facts and Django settings facts (no route listing required):
//! - Excludes test-only paths (`tests/`, `test/`, `test_*.py`, `*_test.py`, `conftest.py`, `tests.py`) from the
//!   non-test credential and decode-site census, while counting excluded test decode sites separately.
//! - Resolves every credential issuer and verifier strictly through file imports (`syn.import`) and local bindings
//!   (`syn.binding`) so unrelated classes sharing a bare name (e.g. a gRPC `Signer`) never trigger false findings.
//! - Recognizes six non-session credential families with archive-footed premises:
//!   1. `rest_framework_simplejwt` (`SIMPLE_JWT`, `JWTAuthentication`, `AccessToken`, `RefreshToken`, `SlidingToken`,
//!      `UntypedToken`, `TokenBackend`),
//!   2. `rest_framework.authtoken` (stock `TokenAuthentication` vs custom expiring subclass overriding
//!      `authenticate_credentials`),
//!   3. Direct PyJWT (`jwt.encode` / `jwt.decode`) and `authlib.jose` (`jwt.encode` / `jwt.decode` + `validate()`),
//!   4. `django.core.signing` (`Signer`, `TimestampSigner`, `dumps`, `loads`),
//!   5. `itsdangerous` (`URLSafeTimedSerializer`, `TimedSerializer`, `URLSafeSerializer`, `Serializer`, `TimestampSigner`, `Signer`),
//!   6. `django.contrib.auth.tokens` (`PasswordResetTokenGenerator`, `default_token_generator`, `PASSWORD_RESET_TIMEOUT`).
//! - Never invents unfooted library defaults: records `primary_library` and `primary_release` from
//!   `pysyn.pinned_package` so `claims.rs` binds each decided answer strictly to the footed library premise for the
//!   library actually used; emits `outside_form` for unrecognized third-party token libraries, dynamic expressions,
//!   or multiple distinct libraries where no single-library premise claim applies.

mod flow;

use std::collections::{BTreeMap, BTreeSet};

use super::{Draft, Facts, ACCEPTED, finish, int, settings_module_read, str_v};
use crate::json::Value;
use crate::trunk::step::{self, Handed, Made, Returned, Status, Stop};

pub const EXPIRY_KIND: &str = "django.token_expiry";
pub const VERIFIER_KIND: &str = "django.token_verifier";

/// Libraries with archive-footed premises in `kernel/profiles/python/django/CLAIMS-TABLE.json`.
const FOOTED_LIBS: &[&str] = &[
    "django",
    "pyjwt",
    "djangorestframework",
    "djangorestframework-simplejwt",
    "itsdangerous",
    "authlib",
];

/// Dynamic forms that can hide arbitrary module imports or token decoding.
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

/// Token/signing module prefixes whose star-import or dynamic dispatch is unmodelled.
const TOKEN_MODULE_PREFIXES: &[&str] = &[
    "jwt",
    "django.core.signing",
    "django.contrib.auth.tokens",
    "rest_framework_simplejwt",
    "rest_framework.authtoken",
    "rest_framework.authentication",
    "itsdangerous",
    "authlib.jose",
    "jose",
];

/// Step for `django.token_expiry` (IDENT-7).
pub fn make_expiry(given: &Handed) -> Returned {
    if super::kind_decl(given.kinds, EXPIRY_KIND).is_none() {
        return Ok(Vec::new());
    }
    let p = super::input(given)?;
    let facts = Facts::new(given);
    let analysis = analyze(&facts, &super::roots(p), given)?;
    let (outcome, primary_lib, primary_rel, detail) = analysis.expiry_verdict();
    let detail = evidence_detail(detail, outcome, primary_lib, primary_rel.as_deref());
    let draft = Draft::known(
        EXPIRY_KIND,
        vec![
            ("doc", str_v("tokens")),
            ("outcome", str_v(outcome)),
            ("primary_library", primary_lib.map_or(Value::Null, str_v)),
            ("primary_release", primary_rel.map_or(Value::Null, |s| Value::Str(s))),
            ("credentials_seen", int(analysis.credentials_seen as i64)),
            ("failing_count", int(i64::from(outcome == "fails"))),
            ("gap_count", int((analysis.expiry_gaps.len() as i64).max(i64::from(outcome == "outside_form")))),
            ("detail", detail.map_or(Value::Null, Value::Str)),
        ],
    );
    finish_token(given, &analysis, EXPIRY_KIND, outcome, draft)
}

/// Step for `django.token_verifier` (IDENT-9).
pub fn make_verifier(given: &Handed) -> Returned {
    if super::kind_decl(given.kinds, VERIFIER_KIND).is_none() {
        return Ok(Vec::new());
    }
    let p = super::input(given)?;
    let facts = Facts::new(given);
    let analysis = analyze(&facts, &super::roots(p), given)?;
    let (outcome, primary_lib, primary_rel, collisions, detail) = analysis.verifier_verdict();
    let detail = evidence_detail(detail, outcome, primary_lib, primary_rel.as_deref());
    let draft = Draft::known(
        VERIFIER_KIND,
        vec![
            ("doc", str_v("tokens")),
            ("outcome", str_v(outcome)),
            ("primary_library", primary_lib.map_or(Value::Null, str_v)),
            ("primary_release", primary_rel.map_or(Value::Null, |s| Value::Str(s))),
            ("decode_sites", int(analysis.decode_sites.len() as i64)),
            ("test_decode_sites", int(analysis.test_decode_sites as i64)),
            ("colliding_keys", int(collisions as i64)),
            ("detail", detail.map_or(Value::Null, Value::Str)),
        ],
    );
    finish_token(given, &analysis, VERIFIER_KIND, outcome, draft)
}

fn finish_token(given: &Handed, analysis: &Analysis, kind: &str, outcome: &str, summary: Draft) -> Returned {
    let mut rows = Vec::new();
    if matches!(outcome, "holds" | "fails") && !analysis.assumptions.is_empty() {
        let on = super::draft_id(given.kinds, &summary)?;
        for (shape, path, line) in &analysis.assumptions {
            rows.push(Draft::known("django.token_assumption", vec![
                ("shape", str_v(shape)), ("path", str_v(path)), ("line", int(*line)),
                ("on_kind", str_v(kind)), ("on", Value::Str(on.clone())),
            ]));
        }
    }
    rows.push(summary);
    finish(given.kinds, rows)
}

fn evidence_detail(detail: Option<String>, outcome: &str, lib: Option<&str>, release: Option<&str>) -> Option<String> {
    let action = if matches!(outcome, "holds" | "fails") && lib.is_some_and(|l| release.is_none_or(|r| !Analysis::is_footed_release(l,r))) {
        "identify the installed library release and replay its verification behavior."
    } else { match outcome {
        "file_not_read" => "read the named file and trace its active token bindings.",
        "import_not_modelled" => "resolve the named import in the deployed application.",
        "outside_form" => "trace the issuer, the verifier input, and the first use of the result.",
        _ => return detail,
    }};
    let detail = detail.unwrap_or_default();
    if detail.contains("On Enterprise:") { Some(detail) } else { Some(format!("{detail} On Enterprise: {action}")) }
}

/// Whether a repository path is test-only (`tests/`, `test/`, `test_*.py`, `*_test.py`, `conftest.py`, `tests.py`).
pub(crate) fn is_test_path(path: &str) -> bool {
    let parts: Vec<&str> = path.split('/').filter(|s| !s.is_empty()).collect();
    if parts.is_empty() {
        return false;
    }
    for dir in &parts[..parts.len() - 1] {
        if *dir == "tests" || *dir == "test" {
            return true;
        }
    }
    let file = parts[parts.len() - 1];
    file == "tests.py"
        || file == "conftest.py"
        || (file.starts_with("test_") && file.ends_with(".py"))
        || file.ends_with("_test.py")
}

/// Whether a module string belongs to a recognized token/signing library.
fn is_token_module(module: &str) -> bool {
    TOKEN_MODULE_PREFIXES
        .iter()
        .any(|p| module == *p || module.strip_prefix(p).is_some_and(|r| r.starts_with('.')))
}

/// Canonical signing/verification key identity for IDENT-9 partitioning.
#[derive(Clone, Debug, PartialEq, Eq, PartialOrd, Ord)]
enum KeyId {
    Named(String),
    Literal(String),
    Var(String, String),
    Dynamic,
}

/// Literal claim / salt discriminator at a decode site.
#[derive(Clone, Debug, PartialEq, Eq)]
enum Discriminator {
    None,
    Literal(String),
    Dynamic,
}

/// One non-test decode/unsign/lookup site recorded for IDENT-9.
#[derive(Clone, Debug)]
struct DecodeSite {
    path: String,
    line: i64,
    library: &'static str,
    namespace: &'static str,
    key: KeyId,
    disc: Discriminator,
    label: String,
}

/// One expiry failure recorded for IDENT-7.
#[derive(Clone, Debug)]
struct ExpiryFailure {
    library: &'static str,
    note: String,
}

/// One gap recorded for IDENT-7 or IDENT-9.
#[derive(Clone, Debug)]
struct TokenGap {
    kind: &'static str, // "file_not_read" | "import_not_modelled" | "library_release_unfooted" | "outside_form"
    note: String,
}

/// Pre-indexed facts per file for fast, clean lookups without quadratic scans over the full facts vector.
struct FileIndex<'a> {
    path: &'a str,
    module_scope: Option<String>,
    imports: Vec<&'a Made>,
    calls: Vec<&'a Made>,
    call_args_by_call: BTreeMap<String, Vec<&'a Made>>,
    literals_by_id: BTreeMap<String, &'a Made>,
    literals_by_node: BTreeMap<i64, &'a Made>,
    literals_by_parent: BTreeMap<String, Vec<&'a Made>>,
    statements_by_id: BTreeMap<String, &'a Made>,
    statements_by_owner_def: BTreeMap<String, Vec<&'a Made>>,
    statements_by_owner_stmt: BTreeMap<String, Vec<&'a Made>>,
    bindings: Vec<&'a Made>,
    refs_by_node: BTreeMap<i64, &'a Made>,
    refs: Vec<&'a Made>,
    enclosures_by_ancestor: BTreeMap<String, Vec<&'a Made>>,
    defs: Vec<&'a Made>,
    class_bases_by_class: BTreeMap<String, Vec<&'a Made>>,
    exits_by_stmt: BTreeMap<String, Vec<&'a Made>>,
    dynamic_sites: Vec<&'a Made>,
}

/// Resolved imported symbol table for one file.
struct ImportEnv {
    /// Local name -> fully qualified module (from `import M` / `import M as local`).
    modules: BTreeMap<String, String>,
    /// Local name -> `(module, imported_name)` (from `from M import N [as local]`).
    symbols: BTreeMap<String, (String, String)>,
    /// Whether this file imports any token/signing library.
    imports_token_lib: bool,
    /// Whether this file has a star-import of a token/signing library.
    has_token_star_import: bool,
    /// Unrecognized third-party token library imported (e.g. `python-jose`).
    unfooted_lib_imports: BTreeSet<&'static str>,
}

/// Local variable binding to a token signer/serializer instance.
#[derive(Clone, Debug)]
struct LocalInstance {
    kind: InstanceKind,
    key: KeyId,
    salt: Discriminator,
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
enum InstanceKind {
    DjangoSigner,
    DjangoTimestampSigner,
    ItsdangerousUntimed,
    ItsdangerousTimed,
    DjangoResetGen,
    AuthlibJwt,
}

/// Result of full repository token analysis.
struct Analysis {
    issuers: Vec<flow::Endpoint>,
    verifiers: Vec<flow::Endpoint>,
    pinned: BTreeMap<String, String>,
    credentials_seen: usize,
    used_libs: BTreeSet<&'static str>,
    unfooted_libs_used: BTreeSet<&'static str>,
    expiry_failures: Vec<ExpiryFailure>,
    expiry_gaps: Vec<TokenGap>,
    verifier_gaps: Vec<TokenGap>,
    decode_sites: Vec<DecodeSite>,
    test_decode_sites: usize,
    test_places: BTreeSet<(String, i64)>,
    assumptions: BTreeSet<(&'static str, String, i64)>,
    unread_files: Vec<String>,
    dynamic_import_files: Vec<String>,
}

impl Analysis {
    fn note_test_verifier(&mut self, path: &str, line: i64) {
        self.test_decode_sites += 1;
        self.test_places.insert((path.to_owned(), line));
    }

    fn pick_lib_and_release(&self, lib: &'static str) -> (Option<&'static str>, Option<String>) {
        if FOOTED_LIBS.contains(&lib) {
            (Some(lib), self.pinned.get(lib).cloned())
        } else {
            (None, None)
        }
    }

    fn is_footed_release(lib: &str, rel: &str) -> bool {
        match lib {
            "django" => rel == "5.2" || (1..=19).any(|n| rel == format!("5.2.{n}")),
            "pyjwt" => rel == "2.15.1",
            "djangorestframework" => rel == "3.16.1" || rel == "3.18.3",
            "djangorestframework-simplejwt" => rel == "5.5.1",
            "itsdangerous" => rel == "2.2.0",
            "authlib" => rel == "1.9.1",
            _ => false,
        }
    }

    fn unlinked(&self) -> Option<String> {
        if let Some(site) = self.decode_sites.iter().find(|s| s.key == KeyId::Dynamic || s.disc == Discriminator::Dynamic) {
            return Some(format!("{}:{}: the {} verifier domain is unresolved. On Enterprise: bind its key and credential kind.", site.path, site.line, site.namespace));
        }
        if let Some(site) = self.verifiers.iter().find(|v| !flow::reached(v)) {
            return Some(format!("The consumer at {} has no established invocation for this credential. On Enterprise: trace the configured application entry and its actual arguments to this verifier.", flow::site_note(site)));
        }
        if flow::complete(&self.issuers, &self.verifiers, self.credentials_seen)
            && self.verifiers.len() == self.decode_sites.len() {
            return None;
        }
        let at = self.decode_sites.first().map(|s| format!(" at {}:{}", s.path, s.line)).unwrap_or_default();
        Some(format!("the credential's issuing and consuming bindings are unresolved{at}. On Enterprise: follow the issued value to the verifier and its result to the caller."))
    }

    fn expiry_verdict(&self) -> (&'static str, Option<&'static str>, Option<String>, Option<String>) {
        // 2. Unread files / unmodelled imports / unfooted library / outside-form gaps prevent claiming holds/no_case.
        if !self.unread_files.is_empty() {
            return (
                "file_not_read",
                None,
                None,
                Some(format!("unread file {}", self.unread_files[0])),
            );
        }
        if let Some(g) = self.expiry_gaps.iter().find(|g| g.kind == "import_not_modelled") {
            return ("import_not_modelled", None, None, Some(g.note.clone()));
        }
        if !self.dynamic_import_files.is_empty() {
            return (
                "import_not_modelled",
                None,
                None,
                Some(format!("dynamic import in {}", self.dynamic_import_files[0])),
            );
        }
        if !self.unfooted_libs_used.is_empty() {
            let lib = self.unfooted_libs_used.iter().next().copied().unwrap_or("unknown");
            return (
                "outside_form",
                None,
                None,
                Some(format!("unfooted token library {lib}")),
            );
        }
        if let Some(g) = self.expiry_gaps.iter().find(|g| g.kind == "outside_form") {
            return ("outside_form", None, None, Some(g.note.clone()));
        }
        // 3. No non-session credentials at all -> no_case.
        if self.credentials_seen == 0 {
            return ("no_case", Some("none"), None, None);
        }
        if let Some(note) = self.unlinked() {
            return ("outside_form", None, None, Some(note));
        }
        // 1. Definite contradiction (fails) takes precedence, preferring a footed failing library if multiple exist.
        if !self.expiry_failures.is_empty() {
            let best = self
                .expiry_failures
                .iter()
                .find(|f| self.pinned.get(f.library).is_some_and(|r| Self::is_footed_release(f.library, r)))
                .unwrap_or(&self.expiry_failures[0]);
            if !FOOTED_LIBS.contains(&best.library) {
                return (
                    "outside_form",
                    None,
                    None,
                    Some(format!("unfooted library {} ({})", best.library, best.note)),
                );
            }
            let (lib, rel) = self.pick_lib_and_release(best.library);
            return ("fails", lib, rel, Some(best.note.clone()));
        }
        // 4. Holds: require exactly one footed library so rested_on carries every library premise.
        if self.used_libs.len() == 1 {
            let lib = *self.used_libs.iter().next().unwrap();
            let (l, r) = self.pick_lib_and_release(lib);
            if l.is_none() {
                return ("outside_form", None, None, Some(format!("unfooted library {lib}")));
            }
            return ("holds", l, r, Some(format!("{} credential(s) bounded under {}", self.credentials_seen, lib)));
        }
        let libs: Vec<&str> = self.used_libs.iter().copied().collect();
        (
            "outside_form",
            Some("multi"),
            None,
            Some(format!("multiple token libraries active: {}", libs.join(", "))),
        )
    }

    fn verifier_verdict(&self) -> (&'static str, Option<&'static str>, Option<String>, usize, Option<String>) {
        // 2. Unread files / unmodelled imports / gaps.
        if !self.unread_files.is_empty() {
            return (
                "file_not_read",
                None,
                None,
                0,
                Some(format!("unread file {}", self.unread_files[0])),
            );
        }
        if let Some(g) = self.verifier_gaps.iter().find(|g| g.kind == "import_not_modelled") {
            return ("import_not_modelled", None, None, 0, Some(g.note.clone()));
        }
        if !self.dynamic_import_files.is_empty() {
            return (
                "import_not_modelled",
                None,
                None,
                0,
                Some(format!("dynamic import in {}", self.dynamic_import_files[0])),
            );
        }
        if !self.unfooted_libs_used.is_empty() {
            let lib = self.unfooted_libs_used.iter().next().copied().unwrap_or("unknown");
            return ("outside_form", None, None, 0, Some(format!("unfooted token library {lib}")));
        }
        if let Some(g) = self.verifier_gaps.iter().find(|g| g.kind == "outside_form") {
            return ("outside_form", None, None, 0, Some(g.note.clone()));
        }
        // 3. No non-session credentials and no decode sites -> no_case.
        if self.credentials_seen == 0 && self.decode_sites.is_empty() {
            return ("no_case", Some("none"), None, 0, None);
        }
        if let Some(note) = self.unlinked() {
            return ("outside_form", None, None, 0, Some(note));
        }
        for (index, site) in self.verifiers.iter().enumerate() {
            for other in &self.verifiers[..index] {
                if flow::overlap(site, other) {
                    let (lib, rel) = self.pick_lib_and_release("django");
                    return ("fails", lib, rel, 1, Some(format!(
                        "one issued token reaches independent verifier sites at {} and {}", flow::site_note(site), flow::site_note(other))));
                }
                if !flow::separate(site, other) {
                    return ("outside_form", None, None, 0, Some(format!(
                        "verifier roles at {} and {} need a shared credential kind or disjoint acceptance conditions. On Enterprise: trace both entries to the credential they accept.",
                        flow::site_note(site), flow::site_note(other))));
                }
            }
        }
        // 5. Holds: all non-test decode sites cleanly partitioned under one footed library.
        let mut libs: BTreeSet<&'static str> = self.decode_sites.iter().map(|s| s.library).collect();
        libs.extend(self.used_libs.iter().copied());
        if libs.len() == 1 {
            let lib = *libs.iter().next().unwrap();
            let (l, r) = self.pick_lib_and_release(lib);
            if l.is_none() {
                return ("outside_form", None, None, 0, Some(format!("unfooted library {lib}")));
            }
            return (
                "holds",
                l,
                r,
                0,
                Some(format!("{} non-test decode site(s) unique/discriminated under {}", self.decode_sites.len(), lib)),
            );
        }
        let names: Vec<&str> = libs.into_iter().collect();
        (
            "outside_form",
            Some("multi"),
            None,
            0,
            Some(format!("multiple token libraries active: {}", names.join(", "))),
        )
    }
}

/// Core analysis over all syntax and Django settings facts.
fn analyze(facts: &Facts, roots: &[String], given: &Handed) -> Result<Analysis, Stop> {
    let mut pinned: BTreeMap<String, String> = BTreeMap::new();
    for f in facts.of("pysyn.pinned_package") {
        if f.status == Status::Known {
            if let (Some(pkg), Some(rel)) = (facts.s(f, "package")?, facts.s(f, "release")?) {
                pinned.insert(pkg.to_string(), rel.to_string());
            }
        }
    }

    let mut analysis = Analysis {
        issuers: Vec::new(),
        verifiers: Vec::new(),
        pinned,
        credentials_seen: 0,
        used_libs: BTreeSet::new(),
        unfooted_libs_used: BTreeSet::new(),
        expiry_failures: Vec::new(),
        expiry_gaps: Vec::new(),
        verifier_gaps: Vec::new(),
        decode_sites: Vec::new(),
        test_decode_sites: 0,
        test_places: BTreeSet::new(),
        assumptions: BTreeSet::new(),
        unread_files: Vec::new(),
        dynamic_import_files: Vec::new(),
    };

    // 1. Gather every Python file's outcome first (never treat unread file silence as absence).
    let mut accepted_non_test: Vec<&str> = Vec::new();
    let mut accepted_test: Vec<&str> = Vec::new();
    for o in facts.of("syn.file_outcome") {
        let Some(path) = facts.s(o, "path")? else {
            analysis.unread_files.push("<unnamed>".to_string());
            continue;
        };
        let test = is_test_path(path);
        if facts.s(o, "outcome")? == Some(ACCEPTED) {
            if test {
                accepted_test.push(path);
            } else {
                accepted_non_test.push(path);
            }
        } else {
            analysis.unread_files.push(path.to_string());
        }
    }
    accepted_non_test.sort_unstable();
    accepted_test.sort_unstable();

    // Also check input-level Python gaps that withhold files/walk.
    let gk = super::gap_kind(facts.kinds)?;
    for g in facts.of(gk) {
        let Some(c) = facts.s(g, "construct")? else { continue };
        if matches!(c, "pysyn.walk_left_out" | "pysyn.file_not_read" | "pysyn.file_parse_failed" | "pysyn.file_not_decoded") {
            let p = facts.s(g, "withholds_path")?.unwrap_or("<input>");
            if !analysis.unread_files.iter().any(|x| x == p) {
                analysis.unread_files.push(p.to_string());
            }
        }
    }

    // 2. Build per-file indexes for accepted files (one single pass over each syntax kind).
    let mut by_file: BTreeMap<&str, FileIndex> = BTreeMap::new();
    for &p in accepted_non_test.iter().chain(accepted_test.iter()) {
        by_file.insert(
            p,
            FileIndex {
                path: p,
                module_scope: None,
                imports: Vec::new(),
                calls: Vec::new(),
                call_args_by_call: BTreeMap::new(),
                literals_by_id: BTreeMap::new(),
                literals_by_node: BTreeMap::new(),
                literals_by_parent: BTreeMap::new(),
                statements_by_id: BTreeMap::new(),
                statements_by_owner_def: BTreeMap::new(),
                statements_by_owner_stmt: BTreeMap::new(),
                bindings: Vec::new(),
                refs_by_node: BTreeMap::new(),
                refs: Vec::new(),
                enclosures_by_ancestor: BTreeMap::new(),
                defs: Vec::new(),
                class_bases_by_class: BTreeMap::new(),
                exits_by_stmt: BTreeMap::new(),
                dynamic_sites: Vec::new(),
            },
        );
    }

    for s in facts.of("syn.scope") {
        if let (Some(p), Some("module")) = (facts.s(s, "path")?, facts.s(s, "scope_kind")?) {
            if let Some(fi) = by_file.get_mut(p) {
                fi.module_scope = Some(facts.id(s)?);
            }
        }
    }
    for i in facts.of("syn.import") {
        if let Some(p) = facts.s(i, "path")? {
            if let Some(fi) = by_file.get_mut(p) {
                fi.imports.push(*i);
            }
        }
    }
    for c in facts.of("syn.call") {
        if let Some(p) = facts.s(c, "path")? {
            if let Some(fi) = by_file.get_mut(p) {
                fi.calls.push(*c);
            }
        }
    }
    for a in facts.of("syn.call_argument") {
        if let (Some(p), Some(cid)) = (facts.s(a, "path")?, facts.s(a, "call")?) {
            if let Some(fi) = by_file.get_mut(p) {
                fi.call_args_by_call.entry(cid.to_string()).or_default().push(*a);
            }
        }
    }
    for l in facts.of("syn.literal") {
        if let Some(p) = facts.s(l, "path")? {
            if let Some(fi) = by_file.get_mut(p) {
                let lid = facts.id(l)?;
                if let Some(n) = facts.i(l, "node")? {
                    fi.literals_by_node.insert(n, *l);
                }
                if let Some(par) = facts.s(l, "parent")? {
                    fi.literals_by_parent.entry(par.to_string()).or_default().push(*l);
                }
                fi.literals_by_id.insert(lid, *l);
            }
        }
    }
    for st in facts.of("syn.statement") {
        if let Some(p) = facts.s(st, "path")? {
            if let Some(fi) = by_file.get_mut(p) {
                let sid = facts.id(st)?;
                if let Some(od) = facts.s(st, "owner_definition")? {
                    if matches!(facts.v(st, "owner_statement")?, Value::Null) {
                        fi.statements_by_owner_def.entry(od.to_string()).or_default().push(*st);
                    }
                }
                if let Some(os) = facts.s(st, "owner_statement")? {
                    fi.statements_by_owner_stmt.entry(os.to_string()).or_default().push(*st);
                }
                fi.statements_by_id.insert(sid, *st);
            }
        }
    }
    for b in facts.of("syn.binding") {
        if let Some(p) = facts.s(b, "path")? {
            if let Some(fi) = by_file.get_mut(p) {
                fi.bindings.push(*b);
            }
        }
    }
    for r in facts.of("syn.reference") {
        if let Some(p) = facts.s(r, "path")? {
            if let Some(fi) = by_file.get_mut(p) {
                if let Some(n) = facts.i(r, "node")? {
                    fi.refs_by_node.insert(n, *r);
                }
                fi.refs.push(*r);
            }
        }
    }
    for e in facts.of("syn.enclosure") {
        if let (Some(p), Some(anc)) = (facts.s(e, "path")?, facts.s(e, "ancestor")?) {
            if let Some(fi) = by_file.get_mut(p) {
                fi.enclosures_by_ancestor.entry(anc.to_string()).or_default().push(*e);
            }
        }
    }
    for d in facts.of("syn.definition") {
        if let Some(p) = facts.s(d, "path")? {
            if let Some(fi) = by_file.get_mut(p) {
                fi.defs.push(*d);
            }
        }
    }
    for cb in facts.of("syn.class_base") {
        if let (Some(p), Some(cls)) = (facts.s(cb, "path")?, facts.s(cb, "class")?) {
            if let Some(fi) = by_file.get_mut(p) {
                fi.class_bases_by_class.entry(cls.to_string()).or_default().push(*cb);
            }
        }
    }
    for x in facts.of("syn.exit") {
        if let (Some(p), Some(st)) = (facts.s(x, "path")?, facts.s(x, "statement")?) {
            if let Some(fi) = by_file.get_mut(p) {
                fi.exits_by_stmt.entry(st.to_string()).or_default().push(*x);
            }
        }
    }
    for ds in facts.of("syn.dynamic_site") {
        if let Some(p) = facts.s(ds, "path")? {
            if let Some(fi) = by_file.get_mut(p) {
                fi.dynamic_sites.push(*ds);
            }
        }
    }

    // Build module_name -> path map (for resolving dotted class strings in REST_FRAMEWORK).
    let mut module_to_path: BTreeMap<String, String> = BTreeMap::new();
    for m in facts.of("pysyn.module_name") {
        if let (Some(mn), Some(p)) = (facts.s(m, "module")?, facts.s(m, "path")?) {
            if !is_test_path(p) {
                module_to_path.insert(mn.to_string(), p.to_string());
            }
        }
    }

    for name in module_to_path.keys() {
        if is_token_module(name) {
            let note = format!("local module {name} may provide the token implementation. On Enterprise: resolve its active import and release.");
            analysis.expiry_gaps.push(TokenGap { kind: "import_not_modelled", note: note.clone() });
            analysis.verifier_gaps.push(TokenGap { kind: "import_not_modelled", note });
        }
    }
    // Build ImportEnv for every indexed file.
    let mut envs: BTreeMap<&str, ImportEnv> = BTreeMap::new();
    for (&p, fi) in &by_file {
        let env = build_import_env(facts, fi)?;
        if env.imports_token_lib {
            let mut callee_nodes = BTreeSet::new();
            for call in &fi.calls {
                if let Some(node) = facts.i(call, "node")? {
                    let id = node_id(facts, fi.path, node)?;
                    for edge in fi.enclosures_by_ancestor.get(&id).into_iter().flatten() {
                        if facts.i(edge, "distance")? == Some(1) && facts.s(edge, "role")? == Some("func") {
                            if let Some(n) = facts.i(edge, "node")? { callee_nodes.insert(n); }
                        }
                    }
                }
            }
            for reference in &fi.refs {
                let Some(dotted) = facts.s(reference, "dotted")? else { continue };
                if !is_token_module(&resolve_dotted(&env, dotted)) { continue }
                if !facts.i(reference, "node")?.is_some_and(|n| callee_nodes.contains(&n)) {
                    let at = facts.i(reference, "line")?.unwrap_or(0);
                    let note = format!("{p}:{at}: a token binding is used indirectly. On Enterprise: resolve its consuming caller and verification role.");
                    analysis.expiry_gaps.push(TokenGap { kind: "outside_form", note: note.clone() });
                    analysis.verifier_gaps.push(TokenGap { kind: "outside_form", note });
                    break;
                }
            }
        }
        envs.insert(p, env);
    }

    // Check non-test files for dynamic imports / star imports of token modules.
    for &p in &accepted_non_test {
        let fi = &by_file[p];
        let env = &envs[p];
        if env.has_token_star_import {
            let note = format!("star import of token module in {p}");
            analysis.expiry_gaps.push(TokenGap { kind: "import_not_modelled", note: note.clone() });
            analysis.verifier_gaps.push(TokenGap { kind: "import_not_modelled", note });
        }
        for lib in &env.unfooted_lib_imports {
            analysis.unfooted_libs_used.insert(*lib);
        }
        for ds in &fi.dynamic_sites {
            let form = facts.s(ds, "form")?.unwrap_or("");
            if DYNAMIC_IMPORT_FORMS.contains(&form) {
                // If this file imports a token library, or calls exec/eval/import_module dynamically,
                // record dynamic import gap.
                if env.imports_token_lib || matches!(form, "exec_call" | "eval_call" | "dunder_import_call" | "import_module_call") {
                    if !analysis.dynamic_import_files.iter().any(|x| x == p) {
                        analysis.dynamic_import_files.push(p.to_string());
                    }
                }
            } else if env.imports_token_lib && form == "getattr_call" {
                let note = format!("dynamic getattr in token-importing file {p}");
                analysis.expiry_gaps.push(TokenGap { kind: "import_not_modelled", note: note.clone() });
                analysis.verifier_gaps.push(TokenGap { kind: "import_not_modelled", note });
            }
        }
    }

    // 3. Analyze active Django settings module (SIMPLE_JWT, REST_FRAMEWORK, PASSWORD_RESET_TIMEOUT).
    let settings_info = settings_module_read(facts, roots)?;
    let mut simplejwt_active = false;
    let mut simplejwt_key = KeyId::Named("settings:SECRET_KEY".to_string());
    let mut simplejwt_token_type_claim: Option<String> = Some("token_type".to_string());
    let mut password_reset_timeout: Option<TimeoutState> = None;

    if let Some((_, spath, _, _)) = &settings_info {
        if let Some(sfi) = by_file.get(*spath) {
            let senv = &envs[*spath];
            analyze_settings_file(
                facts,
                sfi,
                senv,
                &by_file,
                &envs,
                &module_to_path,
                &mut analysis,
                &mut simplejwt_active,
                &mut simplejwt_key,
                &mut simplejwt_token_type_claim,
                &mut password_reset_timeout,
            )?;
        }
    }

    // 4. Analyze every non-test Python file for token issuers, verifiers, and subclasses.
    let mut reset_token_used = false;
    let mut seen_drf_subclasses: BTreeSet<(String, String)> = BTreeSet::new();
    for s in &analysis.decode_sites {
        if let Some(name) = s.label.strip_prefix("DRF:custom:") {
            seen_drf_subclasses.insert((s.path.clone(), name.to_string()));
        }
    }
    for &p in &accepted_non_test {
        let fi = &by_file[p];
        let env = &envs[p];
        // Also detect any non-test class subclassing DRF TokenAuthentication even if REST_FRAMEWORK lived in a star-imported base settings file.
        if env.imports_token_lib {
            for &d in &fi.defs {
                if facts.s(d, "definition_kind")? == Some("class") {
                    if let Some(cname) = facts.s(d, "name")? {
                        if !seen_drf_subclasses.contains(&(p.to_string(), cname.to_string())) {
                            inspect_custom_token_auth_class(facts, fi, env, cname, &mut analysis)?;
                            seen_drf_subclasses.insert((p.to_string(), cname.to_string()));
                        }
                    }
                }
            }
        }
        let seen_before = analysis.credentials_seen;
        analyze_code_file(
            facts,
            fi,
            env,
            false,
            &mut analysis,
            &mut simplejwt_active,
            &simplejwt_key,
            &simplejwt_token_type_claim,
            &mut reset_token_used,
        )?;
        if env.imports_token_lib && seen_before == analysis.credentials_seen {
            let note = format!("{p}: token imports without a resolved credential site. On Enterprise: establish their use in the deployed application.");
            analysis.expiry_gaps.push(TokenGap { kind: "outside_form", note: note.clone() });
            analysis.verifier_gaps.push(TokenGap { kind: "outside_form", note });
        }
    }

    // An unselected configuration file supplies no runtime settings. A
    // declaratively selected verifier can exist without a direct use in a view;
    // a timeout alone matters only when the reset-token family is actually used.
    if settings_info.is_none() {
        for &path in &accepted_non_test {
            let file = &by_file[path];
            if has_top_level_setting(facts, file, "REST_FRAMEWORK")?
                || simplejwt_active && has_top_level_setting(facts, file, "SIMPLE_JWT")?
                || reset_token_used && has_top_level_setting(facts, file, "PASSWORD_RESET_TIMEOUT")?
            {
                let gap = TokenGap { kind: "outside_form", note: format!(
                    "The active settings module for the token configuration at {path} is unknown. On Enterprise: identify the settings module used by the running application."
                ) };
                analysis.expiry_gaps.push(gap.clone());
                analysis.verifier_gaps.push(gap);
                break;
            }
        }
    }

    // 5. Count excluded test-only decode sites separately for auditability.
    for &p in &accepted_test {
        let prior = analysis.test_decode_sites;
        let fi = &by_file[p];
        let env = &envs[p];
        let mut dummy_sj = false;
        let mut dummy_rt = false;
        analyze_code_file(
            facts,
            fi,
            env,
            true,
            &mut analysis,
            &mut dummy_sj,
            &simplejwt_key,
            &simplejwt_token_type_claim,
            &mut dummy_rt,
        )?;
        if analysis.test_decode_sites > prior {
            let modules: Vec<_> = facts.of("pysyn.module_name").iter()
                .filter(|m| facts.s(m, "path").ok().flatten() == Some(p))
                .filter_map(|m| facts.s(m,"module").ok().flatten()).collect();
            let imported = modules.iter().any(|&test_module| accepted_non_test.iter().any(|file| {
                let env = &envs[file];
                env.modules.values().any(|m| m == test_module)
                    || env.symbols.values().any(|(m,n)| m == test_module || format!("{m}.{n}") == test_module)
            }));
            if modules.len() != 1 || imported || analysis.issuers.is_empty() {
                let note = format!("The application entry of the verifier in {p} is unresolved. On Enterprise: trace its imports from the deployed application.");
                analysis.expiry_gaps.push(TokenGap { kind: "outside_form", note: note.clone() });
                analysis.verifier_gaps.push(TokenGap { kind: "outside_form", note });
            } else {
                for (path, line) in &analysis.test_places {
                    if path == p {
                        analysis.assumptions.insert(("django.token_test_entry", path.clone(), *line));
                    }
                }
            }
        }
    }

    if (reset_token_used || analysis.used_libs.contains("django")) && !analysis.issuers.is_empty() {
        let mut stable = false;
        if let Some((_, path, _, _)) = &settings_info {
            if let Some(file) = by_file.get(*path) {
                stable = simple_signing_settings(facts, file)?;
                if !stable && !super::library_shadowed(facts, super::input(given)?, "os")?
                    && let Some(line) = external_key_line(facts, file, &envs[*path])? {
                    analysis.assumptions.insert(("django.token_settings", file.path.to_owned(), line));
                    stable = true;
                }
            }
        }
        if !stable {
            let note = "The effective Django signing settings are unresolved. On Enterprise: identify the active settings module, signing key binding and token timeout.".to_string();
            analysis.expiry_gaps.push(TokenGap { kind: "outside_form", note: note.clone() });
            analysis.verifier_gaps.push(TokenGap { kind: "outside_form", note });
        }
    }
    // 6. If PasswordResetTokenGenerator / default_token_generator is used, check PASSWORD_RESET_TIMEOUT.
    if reset_token_used {
        analysis.used_libs.insert("django");
        match password_reset_timeout {
            None | Some(TimeoutState::Bounded) => {}
            Some(TimeoutState::Unbounded(note)) => {
                analysis.expiry_gaps.push(TokenGap { kind: "outside_form", note });
            }
            Some(TimeoutState::Dynamic(note)) => {
                analysis.expiry_gaps.push(TokenGap { kind: "outside_form", note });
            }
        }
    }

    // Configured verifier classes need a resolved application entry and issuer.
    if simplejwt_active {
        analysis.used_libs.insert("djangorestframework-simplejwt");
        if analysis.credentials_seen == 0 {
            analysis.credentials_seen = 1;
        }
        if !analysis.decode_sites.iter().any(|s| s.library == "djangorestframework-simplejwt") {
            let note = "SimpleJWT is configured. On Enterprise: identify the installed token issuer and each selected authentication entry.".to_string();
            analysis.expiry_gaps.push(TokenGap { kind: "outside_form", note: note.clone() });
            analysis.verifier_gaps.push(TokenGap { kind: "outside_form", note });
        }
    }

    if !analysis.verifiers.is_empty() {
        let calls = super::signout::consumer_calls(given)?;
        let declaration = super::declaration(super::input(given)?).unwrap_or_default();
        flow::bind_consumers(&mut analysis.verifiers, &calls, crate::json::get(&declaration, "credentials"));
    }
    Ok(analysis)
}

#[derive(Clone, Debug)]
enum TimeoutState {
    Bounded,
    Unbounded(String),
    Dynamic(String),
}

fn build_import_env(facts: &Facts, fi: &FileIndex) -> Result<ImportEnv, Stop> {
    let mut env = ImportEnv {
        modules: BTreeMap::new(),
        symbols: BTreeMap::new(),
        imports_token_lib: false,
        has_token_star_import: false,
        unfooted_lib_imports: BTreeSet::new(),
    };
    for imp in &fi.imports {
        let form = facts.s(imp, "form")?.unwrap_or("");
        let module = facts.s(imp, "module")?.unwrap_or("");
        let level = facts.i(imp, "level")?.unwrap_or(0);
        if level != 0 {
            continue;
        }
        if is_token_module(module) {
            env.imports_token_lib = true;
            if module == "jose" || module.starts_with("jose.") {
                env.unfooted_lib_imports.insert("python-jose");
            }
        }
        match form {
            "star" => {
                if is_token_module(module) {
                    env.has_token_star_import = true;
                }
            }
            "import" | "import_as" => {
                if let Some(local) = facts.s(imp, "local")? {
                    env.modules.insert(local.to_string(), module.to_string());
                }
            }
            "from_import" | "from_import_as" => {
                if let (Some(imported), Some(local)) = (facts.s(imp, "imported")?, facts.s(imp, "local")?) {
                    let full = format!("{module}.{imported}");
                    if is_token_module(&full) {
                        env.imports_token_lib = true;
                    }
                    env.symbols.insert(local.to_string(), (module.to_string(), imported.to_string()));
                }
            }
            _ => {}
        }
    }
    Ok(env)
}

// Establish the active signing configuration for the direct Django flow.
// Indirect settings composition or contradictory bindings require another read.
fn simple_signing_settings(facts: &Facts, fi: &FileIndex) -> Result<bool, Stop> {
    for st in fi.statements_by_id.values() {
        if facts.s(st, "statement_class")? != Some("Assign")
            || !super::in_module_body(facts, st)? || stmt_rhs_literal(facts, fi, st)?.is_none() {
            return Ok(false);
        }
    }
    let mut key = false;
    let mut timeout = false;
    for b in &fi.bindings {
        match facts.s(b, "name")? {
            Some("SECRET_KEY") if !key => {
                let Some(st) = facts.s(b, "statement")?.and_then(|id| fi.statements_by_id.get(id)) else { return Ok(false) };
                let Some(lit) = stmt_rhs_literal(facts, fi, st)? else { return Ok(false) };
                if facts.s(lit, "literal_type")? != Some("str") || facts.s(lit, "value_str")?.is_none_or(str::is_empty) {
                    return Ok(false);
                }
                key = true;
            }
            Some("PASSWORD_RESET_TIMEOUT") if !timeout => { timeout = true; }
            Some("SECRET_KEY" | "PASSWORD_RESET_TIMEOUT" | "SECRET_KEY_FALLBACKS") => return Ok(false),
            _ => (),
        }
    }
    Ok(key && fi.calls.is_empty())
}

/// One active settings module, with a single direct environment lookup for the key.
fn external_key_line(facts: &Facts, fi: &FileIndex, env: &ImportEnv) -> Result<Option<i64>, Stop> {
    if fi.calls.len() != 1 || !fi.dynamic_sites.is_empty() { return Ok(None); }
    let call = fi.calls[0];
    if facts.s(call,"dotted")?.is_none_or(|n| resolve_dotted(env, n) != "os.getenv")
        || !flow::root_read(facts, fi, call)?
        || facts.i(call,"positional")? != Some(1) || facts.i(call,"keywords")? != Some(0)
        || facts.b(call,"has_star")? != Some(false) || facts.b(call,"has_double_star")? != Some(false) {
        return Ok(None);
    }
    let Some(args) = fi.call_args_by_call.get(&facts.id(call)?) else { return Ok(None) };
    if args.len() != 1 || flow::literal_text(facts, fi, args[0])?.is_none_or(str::is_empty) { return Ok(None); }
    let keys: Vec<_> = fi.bindings.iter().filter(|b| facts.s(b,"name").ok().flatten()==Some("SECRET_KEY")).collect();
    if keys.len()!=1 || facts.s(keys[0],"statement")? != facts.s(call,"statement")? { return Ok(None); }
    for st in fi.statements_by_id.values() {
        if !super::in_module_body(facts, st)? { return Ok(None); }
        match facts.s(st,"statement_class")? {
            Some("Import") => (),
            Some("Assign") if facts.s(call,"statement")? == Some(facts.id(st)?.as_str()) => {
                let Some(node) = facts.i(call,"node")? else { return Ok(None) };
                if !flow::direct_value(facts,fi,st,node)? { return Ok(None); }
            }
            Some("Assign") if stmt_rhs_literal(facts,fi,st)?.is_some() => (),
            _ => return Ok(None),
        }
    }
    if has_top_level_setting(facts,fi,"SECRET_KEY_FALLBACKS")? { return Ok(None); }
    facts.i(call,"line")
}

fn has_top_level_setting(facts: &Facts, fi: &FileIndex, name: &str) -> Result<bool, Stop> {
    let Some(ms) = fi.module_scope.as_deref() else { return Ok(false) };
    for b in &fi.bindings {
        if facts.s(b, "scope")? == Some(ms) && facts.s(b, "name")? == Some(name) {
            return Ok(true);
        }
    }
    Ok(false)
}

/// Find the direct RHS `syn.literal` of a top-level assignment `NAME = <literal>` in a file.
fn top_level_setting_stmt<'a>(facts: &Facts<'a>, fi: &FileIndex<'a>, name: &str) -> Result<Option<&'a Made>, Stop> {
    let Some(ms) = fi.module_scope.as_deref() else { return Ok(None) };
    let mut found = Vec::new();
    for b in &fi.bindings {
        if facts.s(b, "scope")? == Some(ms)
            && facts.s(b, "written_in")? == Some(ms)
            && facts.s(b, "name")? == Some(name)
            && matches!(facts.s(b, "construct")?, Some("assign") | Some("annotated_assign"))
        {
            if let Some(sid) = facts.s(b, "statement")? {
                if let Some(&st) = fi.statements_by_id.get(sid) {
                    if super::in_module_body(facts, st)? {
                        found.push(st);
                    }
                }
            }
        }
    }
    Ok(found.last().copied())
}

fn node_id(facts: &Facts, path: &str, node: i64) -> Result<String, Stop> {
    step::fact_id(facts.kinds, "syn.node", &[str_v(path), int(node)])
}

/// Find the direct RHS literal (if any) of an assignment statement.
fn stmt_rhs_literal<'a>(facts: &Facts<'a>, fi: &FileIndex<'a>, st: &Made) -> Result<Option<&'a Made>, Stop> {
    let Some(sn) = facts.i(st, "node")? else { return Ok(None) };
    let sid = node_id(facts, fi.path, sn)?;
    let Some(encs) = fi.enclosures_by_ancestor.get(&sid) else { return Ok(None) };
    for e in encs {
        if facts.s(e, "role")? == Some("value") && facts.i(e, "distance")? == Some(1) {
            if let Some(n) = facts.i(e, "node")? {
                if let Some(&lit) = fi.literals_by_node.get(&n) {
                    if matches!(facts.v(lit, "parent")?, Value::Null) {
                        return Ok(Some(lit));
                    }
                }
            }
        }
    }
    Ok(None)
}

/// Extract ordered string keys of a Dict `syn.literal` (index -> key_str).
/// Returns `(keys_by_index, has_spread, complete_keys)`.
fn dict_keys(facts: &Facts, fi: &FileIndex, dict_lit: &Made) -> Result<(BTreeMap<i64, String>, bool, bool), Stop> {
    let has_spread = facts.b(dict_lit, "has_spread")? != Some(false);
    let n_items = facts.i(dict_lit, "items")?.unwrap_or(0);
    let did = facts.id(dict_lit)?;
    let mut keys: Vec<(i64, i64, String)> = Vec::new();
    let mut by_idx: BTreeMap<i64, String> = BTreeMap::new();
    if let Some(children) = fi.literals_by_parent.get(&did) {
        for c in children {
            if let Some(idx) = facts.i(c, "index")? {
                if let Some(ks) = facts.s(c, "key_str")? {
                    by_idx.insert(idx, ks.to_string());
                }
            } else if facts.s(c, "literal_type")? == Some("str") {
                if let Some(s) = facts.s(c, "value_str")? {
                    let line = facts.i(c, "line")?.unwrap_or(0);
                    let col = facts.i(c, "col")?.unwrap_or(0);
                    keys.push((line, col, s.to_string()));
                }
            }
        }
    }
    keys.sort_by_key(|(l, c, _)| (*l, *c));
    let complete = !has_spread && keys.len() as i64 == n_items;
    if complete {
        for (i, (_, _, k)) in keys.into_iter().enumerate() {
            by_idx.entry(i as i64).or_insert(k);
        }
    }
    Ok((by_idx, has_spread, complete))
}

/// Find a literal value for key `want` in a Dict `syn.literal`.
fn dict_literal_value<'a>(
    facts: &Facts<'a>,
    fi: &FileIndex<'a>,
    dict_lit: &Made,
    want: &str,
) -> Result<Option<&'a Made>, Stop> {
    let did = facts.id(dict_lit)?;
    if let Some(children) = fi.literals_by_parent.get(&did) {
        for c in children {
            if facts.i(c, "index")?.is_some() && facts.s(c, "key_str")? == Some(want) {
                return Ok(Some(*c));
            }
        }
    }
    Ok(None)
}

/// Find the direct call (distance 1) or enclosed calls (any distance) at dict value index `idx`.
fn dict_value_calls<'a>(
    facts: &Facts<'a>,
    fi: &FileIndex<'a>,
    dict_lit: &Made,
    idx: i64,
) -> Result<Vec<(&'a Made, i64)>, Stop> {
    let Some(dn) = facts.i(dict_lit, "node")? else { return Ok(Vec::new()) };
    let dnid = node_id(facts, fi.path, dn)?;
    let mut call_nodes: BTreeMap<i64, i64> = BTreeMap::new();
    if let Some(encs) = fi.enclosures_by_ancestor.get(&dnid) {
        for e in encs {
            if facts.s(e, "role")? == Some("values") && facts.i(e, "field_index")? == Some(idx) {
                if let (Some(cn), Some(dist)) = (facts.i(e, "node")?, facts.i(e, "distance")?) {
                    call_nodes.insert(cn, dist);
                }
            }
        }
    }
    let mut out = Vec::new();
    for c in &fi.calls {
        if let Some(cn) = facts.i(c, "node")? {
            if let Some(&dist) = call_nodes.get(&cn) {
                out.push((*c, dist));
            }
        }
    }
    Ok(out)
}

/// Find the direct reference (distance 1) at dict value index `idx`.
fn dict_value_ref<'a>(
    facts: &Facts<'a>,
    fi: &FileIndex<'a>,
    dict_lit: &Made,
    idx: i64,
) -> Result<Option<&'a Made>, Stop> {
    let Some(dn) = facts.i(dict_lit, "node")? else { return Ok(None) };
    let dnid = node_id(facts, fi.path, dn)?;
    if let Some(encs) = fi.enclosures_by_ancestor.get(&dnid) {
        for e in encs {
            if facts.s(e, "role")? == Some("values")
                && facts.i(e, "field_index")? == Some(idx)
                && facts.i(e, "distance")? == Some(1)
            {
                if let Some(rn) = facts.i(e, "node")? {
                    if let Some(&r) = fi.refs_by_node.get(&rn) {
                        return Ok(Some(r));
                    }
                }
            }
        }
    }
    Ok(None)
}

/// Extract numeric value (`f64`) of an int or float `syn.literal`.
fn literal_number(facts: &Facts, lit: &Made) -> Result<Option<f64>, Stop> {
    match facts.s(lit, "literal_type")? {
        Some("int") => Ok(facts.i(lit, "value_int")?.map(|v| v as f64)),
        Some("float") => Ok(facts.s(lit, "text")?.and_then(|t| t.parse::<f64>().ok())),
        _ => Ok(None),
    }
}

/// Evaluate a `timedelta(...)` call's duration in seconds where every argument is a numeric literal.
/// Returns `Some(secs)` if fully constant, `None` if not a timedelta call or has non-literal arguments.
fn eval_timedelta_call(facts: &Facts, fi: &FileIndex, env: &ImportEnv, call: &Made) -> Result<Option<f64>, Stop> {
    let is_td = match facts.s(call, "callee_form")? {
        Some("name") => {
            let name = facts.s(call, "dotted")?.unwrap_or("");
            env.symbols
                .get(name)
                .is_some_and(|(m, i)| m == "datetime" && i == "timedelta")
        }
        Some("attribute_chain") => {
            let root = facts.s(call, "root")?.unwrap_or("");
            let last = facts.s(call, "last")?.unwrap_or("");
            last == "timedelta" && env.modules.get(root).is_some_and(|m| m == "datetime")
        }
        _ => false,
    };
    if !is_td {
        return Ok(None);
    }
    if facts.b(call, "has_star")? != Some(false) || facts.b(call, "has_double_star")? != Some(false) {
        return Ok(None);
    }
    let cid = facts.id(call)?;
    let args = fi.call_args_by_call.get(&cid).map_or(&[][..], Vec::as_slice);
    let mut total_secs = 0.0f64;
    for a in args {
        if facts.s(a, "form")? != Some("literal") {
            return Ok(None);
        }
        let Some(lid) = facts.s(a, "literal")? else { return Ok(None) };
        let Some(&lit) = fi.literals_by_id.get(lid) else { return Ok(None) };
        let Some(val) = literal_number(facts, lit)? else { return Ok(None) };
        if !val.is_finite() {
            return Ok(None);
        }
        let mult = match facts.s(a, "keyword")? {
            Some("weeks") => 604800.0,
            Some("days") => 86400.0,
            Some("hours") => 3600.0,
            Some("minutes") => 60.0,
            Some("seconds") => 1.0,
            Some("milliseconds") => 1e-3,
            Some("microseconds") => 1e-6,
            None => match facts.i(a, "position")? {
                Some(0) => 86400.0, // days
                Some(1) => 1.0,     // seconds
                Some(2) => 1e-6,    // microseconds
                Some(3) => 1e-3,    // milliseconds
                Some(4) => 60.0,    // minutes
                Some(5) => 3600.0,  // hours
                Some(6) => 604800.0, // weeks
                _ => return Ok(None),
            },
            _ => return Ok(None),
        };
        total_secs += val * mult;
    }
    Ok(Some(total_secs))
}

#[allow(clippy::too_many_arguments)]
fn analyze_settings_file(
    facts: &Facts,
    sfi: &FileIndex,
    senv: &ImportEnv,
    by_file: &BTreeMap<&str, FileIndex>,
    envs: &BTreeMap<&str, ImportEnv>,
    module_to_path: &BTreeMap<String, String>,
    analysis: &mut Analysis,
    simplejwt_active: &mut bool,
    simplejwt_key: &mut KeyId,
    simplejwt_token_type_claim: &mut Option<String>,
    password_reset_timeout: &mut Option<TimeoutState>,
) -> Result<(), Stop> {
    // 1. Check PASSWORD_RESET_TIMEOUT
    if let Some(st) = top_level_setting_stmt(facts, sfi, "PASSWORD_RESET_TIMEOUT")? {
        let line = facts.i(st, "line")?.unwrap_or(0);
        if let Some(lit) = stmt_rhs_literal(facts, sfi, st)? {
            match facts.s(lit, "literal_type")? {
                Some("none") => {
                    *password_reset_timeout = Some(TimeoutState::Unbounded(format!(
                        "{}:{line}: PASSWORD_RESET_TIMEOUT is None",
                        sfi.path
                    )));
                }
                Some("int") | Some("float") => {
                    if let Some(v) = literal_number(facts, lit)? {
                        if v.is_finite() && v > 0.0 {
                            *password_reset_timeout = Some(TimeoutState::Bounded);
                        } else {
                            *password_reset_timeout = Some(TimeoutState::Unbounded(format!(
                                "{}:{line}: PASSWORD_RESET_TIMEOUT <= 0",
                                sfi.path
                            )));
                        }
                    } else {
                        *password_reset_timeout = Some(TimeoutState::Dynamic(format!(
                            "{}:{line}: PASSWORD_RESET_TIMEOUT unread",
                            sfi.path
                        )));
                    }
                }
                _ => {
                    *password_reset_timeout = Some(TimeoutState::Dynamic(format!(
                        "{}:{line}: PASSWORD_RESET_TIMEOUT non-numeric",
                        sfi.path
                    )));
                }
            }
        } else {
            *password_reset_timeout = Some(TimeoutState::Dynamic(format!(
                "{}:{line}: PASSWORD_RESET_TIMEOUT dynamic expression",
                sfi.path
            )));
        }
    }

    // 2. Check REST_FRAMEWORK["DEFAULT_AUTHENTICATION_CLASSES"]
    if let Some(st) = top_level_setting_stmt(facts, sfi, "REST_FRAMEWORK")? {
        let st_line = facts.i(st, "line")?.unwrap_or(0);
        if let Some(rf_lit) = stmt_rhs_literal(facts, sfi, st)? {
            if facts.s(rf_lit, "literal_type")? == Some("dict") {
                if let Some(dac_lit) = dict_literal_value(facts, sfi, rf_lit, "DEFAULT_AUTHENTICATION_CLASSES")? {
                    if matches!(facts.s(dac_lit, "literal_type")?, Some("list") | Some("tuple")) {
                        let dac_id = facts.id(dac_lit)?;
                        if let Some(items) = fi_list_strings(facts, sfi, &dac_id)? {
                            for cls_path in items {
                                inspect_drf_auth_class(
                                    facts,
                                    sfi.path,
                                    st_line,
                                    &cls_path,
                                    by_file,
                                    envs,
                                    module_to_path,
                                    analysis,
                                    simplejwt_active,
                                )?;
                            }
                        } else {
                            analysis.expiry_gaps.push(TokenGap {
                                kind: "outside_form",
                                note: format!("{}:{st_line}: non-literal DEFAULT_AUTHENTICATION_CLASSES", sfi.path),
                            });
                        }
                    }
                }
            }
        }
    }

    // 3. Check SIMPLE_JWT
    if let Some(st) = top_level_setting_stmt(facts, sfi, "SIMPLE_JWT")? {
        *simplejwt_active = true;
        analysis.credentials_seen += 1;
        analysis.used_libs.insert("djangorestframework-simplejwt");
        let st_line = facts.i(st, "line")?.unwrap_or(0);
        if let Some(sj_lit) = stmt_rhs_literal(facts, sfi, st)? {
            if facts.s(sj_lit, "literal_type")? == Some("dict") {
                let (keys, has_spread, complete) = dict_keys(facts, sfi, sj_lit)?;
                if has_spread || !complete {
                    let note = format!("{}:{st_line}: SIMPLE_JWT dict has spread or non-string key", sfi.path);
                    analysis.expiry_gaps.push(TokenGap { kind: "outside_form", note: note.clone() });
                    analysis.verifier_gaps.push(TokenGap { kind: "outside_form", note });
                }
                for (idx, key) in &keys {
                    if matches!(
                        key.as_str(),
                        "ACCESS_TOKEN_LIFETIME"
                            | "REFRESH_TOKEN_LIFETIME"
                            | "SLIDING_TOKEN_LIFETIME"
                            | "SLIDING_TOKEN_REFRESH_LIFETIME"
                    ) {
                        if let Some(lit) = dict_literal_value(facts, sfi, sj_lit, key)? {
                            if facts.s(lit, "literal_type")? == Some("none") {
                                analysis.expiry_failures.push(ExpiryFailure {
                                    library: "djangorestframework-simplejwt",
                                    note: format!("{}:{st_line}: SIMPLE_JWT[{key:?}] is None", sfi.path),
                                });
                            } else if let Some(n) = literal_number(facts, lit)? {
                                if !(n.is_finite() && n > 0.0) {
                                    analysis.expiry_failures.push(ExpiryFailure {
                                        library: "djangorestframework-simplejwt",
                                        note: format!("{}:{st_line}: SIMPLE_JWT[{key:?}] <= 0", sfi.path),
                                    });
                                }
                            } else {
                                analysis.expiry_gaps.push(TokenGap {
                                    kind: "outside_form",
                                    note: format!("{}:{st_line}: SIMPLE_JWT[{key:?}] unsupported literal", sfi.path),
                                });
                            }
                        } else {
                            let calls = dict_value_calls(facts, sfi, sj_lit, *idx)?;
                            let direct: Vec<&Made> = calls.into_iter().filter(|(_, d)| *d == 1).map(|(c, _)| c).collect();
                            if let [c] = direct.as_slice() {
                                match eval_timedelta_call(facts, sfi, senv, c)? {
                                    Some(secs) if secs > 0.0 => {}
                                    Some(_) => {
                                        analysis.expiry_failures.push(ExpiryFailure {
                                            library: "djangorestframework-simplejwt",
                                            note: format!("{}:{st_line}: SIMPLE_JWT[{key:?}] timedelta <= 0", sfi.path),
                                        });
                                    }
                                    None => {
                                        analysis.expiry_gaps.push(TokenGap {
                                            kind: "outside_form",
                                            note: format!("{}:{st_line}: SIMPLE_JWT[{key:?}] dynamic call", sfi.path),
                                        });
                                    }
                                }
                            } else {
                                analysis.expiry_gaps.push(TokenGap {
                                    kind: "outside_form",
                                    note: format!("{}:{st_line}: SIMPLE_JWT[{key:?}] dynamic expression", sfi.path),
                                });
                            }
                        }
                    } else if key == "SIGNING_KEY" {
                        if let Some(lit) = dict_literal_value(facts, sfi, sj_lit, key)? {
                            if facts.s(lit, "literal_type")? == Some("str") {
                                if let Some(sv) = facts.s(lit, "value_str")? {
                                    *simplejwt_key = KeyId::Literal(sv.to_string());
                                }
                            } else {
                                *simplejwt_key = KeyId::Dynamic;
                            }
                        } else if let Some(r) = dict_value_ref(facts, sfi, sj_lit, *idx)? {
                            *simplejwt_key = canonical_key_from_ref(facts, sfi, r, true)?;
                        } else {
                            *simplejwt_key = KeyId::Dynamic;
                        }
                    } else if key == "TOKEN_TYPE_CLAIM" {
                        if let Some(lit) = dict_literal_value(facts, sfi, sj_lit, key)? {
                            match facts.s(lit, "literal_type")? {
                                Some("none") => *simplejwt_token_type_claim = None,
                                Some("str") => {
                                    let s = facts.s(lit, "value_str")?.unwrap_or("");
                                    if s.is_empty() {
                                        *simplejwt_token_type_claim = None;
                                    } else {
                                        *simplejwt_token_type_claim = Some(s.to_string());
                                    }
                                }
                                _ => {
                                    analysis.verifier_gaps.push(TokenGap {
                                        kind: "outside_form",
                                        note: format!("{}:{st_line}: SIMPLE_JWT[TOKEN_TYPE_CLAIM] non-string", sfi.path),
                                    });
                                }
                            }
                        } else {
                            analysis.verifier_gaps.push(TokenGap {
                                kind: "outside_form",
                                note: format!("{}:{st_line}: SIMPLE_JWT[TOKEN_TYPE_CLAIM] dynamic", sfi.path),
                            });
                        }
                    }
                }
            } else {
                let note = format!("{}:{st_line}: SIMPLE_JWT is not a dict literal", sfi.path);
                analysis.expiry_gaps.push(TokenGap { kind: "outside_form", note: note.clone() });
                analysis.verifier_gaps.push(TokenGap { kind: "outside_form", note });
            }
        } else {
            let note = format!("{}:{st_line}: SIMPLE_JWT value is dynamic", sfi.path);
            analysis.expiry_gaps.push(TokenGap { kind: "outside_form", note: note.clone() });
            analysis.verifier_gaps.push(TokenGap { kind: "outside_form", note });
        }
    }

    Ok(())
}

fn fi_list_strings(facts: &Facts, fi: &FileIndex, list_id: &str) -> Result<Option<Vec<String>>, Stop> {
    let Some(lit) = fi.literals_by_id.get(list_id) else { return Ok(None) };
    if facts.b(lit, "has_spread")? != Some(false) {
        return Ok(None);
    }
    let Some(n) = facts.i(lit, "items")? else { return Ok(None) };
    let mut by_idx: BTreeMap<i64, String> = BTreeMap::new();
    if let Some(children) = fi.literals_by_parent.get(list_id) {
        for c in children {
            if let Some(i) = facts.i(c, "index")? {
                if facts.s(c, "literal_type")? != Some("str") {
                    return Ok(None);
                }
                let Some(sv) = facts.s(c, "value_str")? else { return Ok(None) };
                by_idx.insert(i, sv.to_string());
            }
        }
    }
    if by_idx.len() as i64 != n {
        return Ok(None);
    }
    let mut out = Vec::with_capacity(n as usize);
    for i in 0..n {
        let Some(v) = by_idx.get(&i) else { return Ok(None) };
        out.push(v.clone());
    }
    Ok(Some(out))
}

#[allow(clippy::too_many_arguments)]
fn inspect_drf_auth_class(
    facts: &Facts,
    src_path: &str,
    src_line: i64,
    cls_path: &str,
    by_file: &BTreeMap<&str, FileIndex>,
    envs: &BTreeMap<&str, ImportEnv>,
    module_to_path: &BTreeMap<String, String>,
    analysis: &mut Analysis,
    simplejwt_active: &mut bool,
) -> Result<(), Stop> {
    // 1. SimpleJWT authentication class
    if cls_path == "rest_framework_simplejwt.authentication.JWTAuthentication"
        || cls_path == "rest_framework_simplejwt.authentication.JWTTokenUserAuthentication"
    {
        *simplejwt_active = true;
        analysis.credentials_seen += 1;
        analysis.used_libs.insert("djangorestframework-simplejwt");
        return Ok(());
    }
    // 2. Stock DRF TokenAuthentication (both canonical module paths)
    if cls_path == "rest_framework.authentication.TokenAuthentication"
        || cls_path == "rest_framework.authtoken.authentication.TokenAuthentication"
    {
        analysis.credentials_seen += 1;
        analysis.used_libs.insert("djangorestframework");
        analysis.expiry_failures.push(ExpiryFailure {
            library: "djangorestframework",
            note: format!("{src_path}:{src_line}: stock DRF {cls_path} has no expiry"),
        });
        analysis.decode_sites.push(DecodeSite {
            path: src_path.to_string(),
            line: src_line,
            library: "djangorestframework",
            namespace: "drf_authtoken",
            key: KeyId::Named("drf:authtoken.Token".to_string()),
            disc: Discriminator::None,
            label: "DRF:TokenAuthentication".to_string(),
        });
        return Ok(());
    }
    // 3. Stock non-token DRF classes (SessionAuthentication, BasicAuthentication) -> ignore.
    if cls_path.starts_with("rest_framework.authentication.") {
        return Ok(());
    }
    // 4. Custom in-repo authentication class: check if it subclasses DRF TokenAuthentication.
    if let Some((mod_name, cls_name)) = cls_path.rsplit_once('.') {
        if let Some(target_path) = module_to_path.get(mod_name) {
            if let Some(tfi) = by_file.get(target_path.as_str()) {
                let tenv = &envs[target_path.as_str()];
                inspect_custom_token_auth_class(facts, tfi, tenv, cls_name, analysis)?;
            } else {
                analysis.expiry_gaps.push(TokenGap {
                    kind: "outside_form",
                    note: format!("{src_path}:{src_line}: unread DRF auth class {cls_path}"),
                });
            }
        }
    }
    Ok(())
}

/// Inspect a custom in-repo class: if it subclasses DRF `TokenAuthentication`, inspect whether it overrides
/// `authenticate_credentials` with an explicit bounded TTL comparison.
fn inspect_custom_token_auth_class(
    facts: &Facts,
    fi: &FileIndex,
    env: &ImportEnv,
    cls_name: &str,
    analysis: &mut Analysis,
) -> Result<(), Stop> {
    let Some(cls_def) = fi.defs.iter().copied().find(|d| {
        facts.s(d, "definition_kind").ok().flatten() == Some("class")
            && facts.s(d, "name").ok().flatten() == Some(cls_name)
    }) else {
        return Ok(());
    };
    let cls_id = facts.id(cls_def)?;
    let bases = fi.class_bases_by_class.get(&cls_id).map_or(&[][..], Vec::as_slice);
    let mut subclasses_drf_token = false;
    for b in bases {
        let dotted = facts.s(b, "dotted")?.unwrap_or("");
        let resolved = resolve_dotted(env, dotted);
        if resolved == "rest_framework.authentication.TokenAuthentication"
            || resolved == "rest_framework.authtoken.authentication.TokenAuthentication"
        {
            subclasses_drf_token = true;
        }
    }
    if !subclasses_drf_token {
        return Ok(());
    }

    let cls_line = facts.i(cls_def, "line")?.unwrap_or(0);
    let cls_scope = facts.s(cls_def, "opens")?.unwrap_or("");
    analysis.credentials_seen += 1;
    analysis.used_libs.insert("djangorestframework");
    analysis.decode_sites.push(DecodeSite {
        path: fi.path.to_string(),
        line: cls_line,
        library: "djangorestframework",
        namespace: "drf_authtoken",
        key: KeyId::Named("drf:authtoken.Token".to_string()),
        disc: Discriminator::None,
        label: format!("DRF:custom:{cls_name}"),
    });

    // Check if the class overrides `authenticate_credentials`.
    let method_def = fi.defs.iter().copied().find(|d| {
        facts.s(d, "definition_kind").ok().flatten() == Some("function")
            && facts.s(d, "name").ok().flatten() == Some("authenticate_credentials")
            && facts.s(d, "written_in").ok().flatten() == Some(cls_scope)
    });
    let Some(mdef) = method_def else {
        // Subclasses TokenAuthentication without overriding authenticate_credentials -> no expiry!
        analysis.expiry_failures.push(ExpiryFailure {
            library: "djangorestframework",
            note: format!("{}:{cls_line}: subclass {cls_name} does not override authenticate_credentials", fi.path),
        });
        return Ok(());
    };

    // Inspect the body of `authenticate_credentials` for an explicit positive literal `timedelta(...)`
    // comparison on `token.created` paired with a `raise`.
    let mscope = facts.s(mdef, "opens")?.unwrap_or("");
    let mline = facts.i(mdef, "line")?.unwrap_or(cls_line);
    let has_created_ref = fi.refs.iter().any(|r| {
        facts.s(r, "scope").ok().flatten() == Some(mscope)
            && facts.s(r, "last").ok().flatten() == Some("created")
    });
    let mut has_pos_timedelta = false;
    let mut has_nonpos_timedelta = false;
    for c in &fi.calls {
        if facts.s(c, "scope")? == Some(mscope) {
            if let Some(secs) = eval_timedelta_call(facts, fi, env, c)? {
                if secs > 0.0 {
                    has_pos_timedelta = true;
                } else {
                    has_nonpos_timedelta = true;
                }
            }
        }
    }
    let has_raise = fi.exits_by_stmt.values().flatten().any(|x| {
        facts.s(x, "exit_kind").ok().flatten() == Some("raise")
            && facts
                .s(x, "statement")
                .ok()
                .flatten()
                .and_then(|sid| fi.statements_by_id.get(sid))
                .is_some_and(|st| facts.s(st, "scope").ok().flatten() == Some(mscope))
    });

    if has_nonpos_timedelta {
        analysis.expiry_failures.push(ExpiryFailure {
            library: "djangorestframework",
            note: format!("{}:{mline}: {cls_name}.authenticate_credentials uses non-positive timedelta", fi.path),
        });
    } else if has_created_ref && has_pos_timedelta && has_raise {
        // Explicit bounded TTL check on token.created with rejection raise -> holds!
    } else {
        // Custom override delegating to helper (e.g. `access_expired(user)`) or dynamic bound -> outside_form.
        analysis.expiry_gaps.push(TokenGap {
            kind: "outside_form",
            note: format!(
                "{}:{mline}: {cls_name}.authenticate_credentials uses custom/dynamic expiry check",
                fi.path
            ),
        });
    }
    Ok(())
}

/// Resolve a dotted name through a file's imports (`from M import N` / `import M`).
fn resolve_dotted(env: &ImportEnv, dotted: &str) -> String {
    if let Some((head, rest)) = dotted.split_once('.') {
        if let Some((m, i)) = env.symbols.get(head) {
            return format!("{m}.{i}.{rest}");
        }
        if let Some(m) = env.modules.get(head) {
            return format!("{m}.{rest}");
        }
    } else {
        if let Some((m, i)) = env.symbols.get(dotted) {
            return format!("{m}.{i}");
        }
        if let Some(m) = env.modules.get(dotted) {
            return m.clone();
        }
    }
    dotted.to_string()
}

/// Canonicalize a `syn.reference` to a `KeyId`.
fn canonical_key_from_ref(facts: &Facts, fi: &FileIndex, r: &Made, in_settings: bool) -> Result<KeyId, Stop> {
    let form = facts.s(r, "form")?.unwrap_or("");
    let dotted = facts.s(r, "dotted")?.unwrap_or("");
    if form == "attribute_chain" {
        if let Some(attr) = dotted.strip_prefix("settings.") {
            return Ok(KeyId::Named(format!("settings:{attr}")));
        }
        if let Some(attr) = dotted.strip_prefix("django.conf.settings.") {
            return Ok(KeyId::Named(format!("settings:{attr}")));
        }
        return Ok(KeyId::Named(dotted.to_string()));
    }
    if form == "name" {
        if in_settings && super::upper_case(dotted) {
            return Ok(KeyId::Named(format!("settings:{dotted}")));
        }
        if dotted == "SECRET_KEY" {
            return Ok(KeyId::Named("settings:SECRET_KEY".to_string()));
        }
        // Check if bound once at module scope to a string literal or `settings.<ATTR>`.
        if let Some(st) = top_level_setting_stmt(facts, fi, dotted)? {
            if let Some(lit) = stmt_rhs_literal(facts, fi, st)? {
                if facts.s(lit, "literal_type")? == Some("str") {
                    if let Some(sv) = facts.s(lit, "value_str")? {
                        return Ok(KeyId::Literal(sv.to_string()));
                    }
                }
            }
            if let Some(sn) = facts.i(st, "node")? {
                let sid = node_id(facts, fi.path, sn)?;
                if let Some(encs) = fi.enclosures_by_ancestor.get(&sid) {
                    for e in encs {
                        if facts.s(e, "role")? == Some("value") && facts.i(e, "distance")? == Some(1) {
                            if let Some(rn) = facts.i(e, "node")? {
                                if let Some(&rhs_r) = fi.refs_by_node.get(&rn) {
                                    let rd = facts.s(rhs_r, "dotted")?.unwrap_or("");
                                    if let Some(attr) = rd.strip_prefix("settings.") {
                                        return Ok(KeyId::Named(format!("settings:{attr}")));
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
        return Ok(KeyId::Var(fi.path.to_string(), dotted.to_string()));
    }
    Ok(KeyId::Dynamic)
}

/// Extract a `KeyId` from a `syn.call_argument`.
fn key_from_arg(facts: &Facts, fi: &FileIndex, arg: &Made) -> Result<KeyId, Stop> {
    match facts.s(arg, "form")? {
        Some("literal") => {
            if let Some(lid) = facts.s(arg, "literal")? {
                if let Some(&lit) = fi.literals_by_id.get(lid) {
                    match facts.s(lit, "literal_type")? {
                        Some("str") => {
                            if let Some(sv) = facts.s(lit, "value_str")? {
                                return Ok(KeyId::Literal(sv.to_string()));
                            }
                        }
                        Some("bytes") => {
                            if let Some(tv) = facts.s(lit, "text")? {
                                return Ok(KeyId::Literal(tv.to_string()));
                            }
                        }
                        _ => {}
                    }
                }
            }
            Ok(KeyId::Dynamic)
        }
        Some("name") | Some("attribute_chain") => {
            if let Some(n) = facts.i(arg, "node")? {
                if let Some(&r) = fi.refs_by_node.get(&n) {
                    return canonical_key_from_ref(facts, fi, r, false);
                }
            }
            let dotted = facts.s(arg, "dotted")?.unwrap_or("");
            if let Some(attr) = dotted.strip_prefix("settings.") {
                Ok(KeyId::Named(format!("settings:{attr}")))
            } else if dotted == "SECRET_KEY" {
                Ok(KeyId::Named("settings:SECRET_KEY".to_string()))
            } else if !dotted.is_empty() {
                Ok(KeyId::Var(fi.path.to_string(), dotted.to_string()))
            } else {
                Ok(KeyId::Dynamic)
            }
        }
        _ => Ok(KeyId::Dynamic),
    }
}

/// Extract a literal `salt` discriminator from a call's keyword `salt=` (or optional positional index).
fn salt_from_call(
    facts: &Facts,
    fi: &FileIndex,
    args: &[&Made],
    pos_idx: Option<i64>,
    default_salt: &str,
) -> Result<Discriminator, Stop> {
    let found = args.iter().copied().find(|a| {
        facts.s(a, "keyword").ok().flatten() == Some("salt")
            || (pos_idx.is_some()
                && facts.s(a, "keyword").ok().flatten().is_none()
                && facts.i(a, "position").ok().flatten() == pos_idx)
    });
    let Some(arg) = found else {
        return Ok(Discriminator::Literal(format!("salt:{default_salt}")));
    };
    if facts.s(arg, "form")? == Some("literal") {
        if let Some(lid) = facts.s(arg, "literal")? {
            if let Some(&lit) = fi.literals_by_id.get(lid) {
                match facts.s(lit, "literal_type")? {
                    Some("str") => {
                        let s = facts.s(lit, "value_str")?.unwrap_or("");
                        if s.is_empty() {
                            return Ok(Discriminator::None);
                        }
                        return Ok(Discriminator::Literal(format!("salt:{s}")));
                    }
                    Some("none") => return Ok(Discriminator::Literal(format!("salt:{default_salt}"))),
                    _ => return Ok(Discriminator::Dynamic),
                }
            }
        }
    }
    // Check single module-level string constant binding.
    if facts.s(arg, "form")? == Some("name") {
        if let Some(name) = facts.s(arg, "dotted")? {
            if let Some(st) = top_level_setting_stmt(facts, fi, name)? {
                if let Some(lit) = stmt_rhs_literal(facts, fi, st)? {
                    if facts.s(lit, "literal_type")? == Some("str") {
                        let s = facts.s(lit, "value_str")?.unwrap_or("");
                        if !s.is_empty() {
                            return Ok(Discriminator::Literal(format!("salt:{s}")));
                        }
                    }
                }
            }
        }
    }
    Ok(Discriminator::Dynamic)
}

/// Evaluate a `max_age` argument for `TimestampSigner.unsign` / `signing.loads` / `itsdangerous.loads`.
enum MaxAgeState {
    MissingOrNone,
    NonPositive,
    Bounded,
    Dynamic,
}

fn eval_max_age_arg(
    facts: &Facts,
    fi: &FileIndex,
    env: &ImportEnv,
    args: &[&Made],
    pos_idx: Option<i64>,
) -> Result<MaxAgeState, Stop> {
    let found = args.iter().copied().find(|a| {
        facts.s(a, "keyword").ok().flatten() == Some("max_age")
            || (pos_idx.is_some()
                && facts.s(a, "keyword").ok().flatten().is_none()
                && facts.i(a, "position").ok().flatten() == pos_idx)
    });
    let Some(arg) = found else {
        return Ok(MaxAgeState::MissingOrNone);
    };
    match facts.s(arg, "form")? {
        Some("literal") => {
            if let Some(lid) = facts.s(arg, "literal")? {
                if let Some(&lit) = fi.literals_by_id.get(lid) {
                    if facts.s(lit, "literal_type")? == Some("none") {
                        return Ok(MaxAgeState::MissingOrNone);
                    }
                    if let Some(v) = literal_number(facts, lit)? {
                        return Ok(if v.is_finite() && v > 0.0 {
                            MaxAgeState::Bounded
                        } else {
                            MaxAgeState::NonPositive
                        });
                    }
                }
            }
            Ok(MaxAgeState::Dynamic)
        }
        Some("call") => {
            if let Some(n) = facts.i(arg, "node")? {
                if let Some(&c) = fi.calls.iter().find(|c| facts.i(c, "node").ok().flatten() == Some(n)) {
                    if let Some(secs) = eval_timedelta_call(facts, fi, env, c)? {
                        return Ok(if secs > 0.0 {
                            MaxAgeState::Bounded
                        } else {
                            MaxAgeState::NonPositive
                        });
                    }
                }
            }
            Ok(MaxAgeState::Dynamic)
        }
        Some("name") => {
            if let Some(name) = facts.s(arg, "dotted")? {
                if let Some(st) = top_level_setting_stmt(facts, fi, name)? {
                    if let Some(lit) = stmt_rhs_literal(facts, fi, st)? {
                        if facts.s(lit, "literal_type")? == Some("none") {
                            return Ok(MaxAgeState::MissingOrNone);
                        }
                        if let Some(v) = literal_number(facts, lit)? {
                            return Ok(if v.is_finite() && v > 0.0 {
                                MaxAgeState::Bounded
                            } else {
                                MaxAgeState::NonPositive
                            });
                        }
                    }
                }
            }
            Ok(MaxAgeState::Dynamic)
        }
        _ => Ok(MaxAgeState::Dynamic),
    }
}

/// Find a dict `syn.literal` passed as a call argument (either inline `container_literal` or a single-assigned local var).
fn resolve_dict_arg<'a>(
    facts: &Facts<'a>,
    fi: &FileIndex<'a>,
    scope: &str,
    arg: &Made,
) -> Result<Option<&'a Made>, Stop> {
    if matches!(facts.s(arg, "form")?, Some("container_literal") | Some("literal")) {
        if let Some(lid) = facts.s(arg, "literal")? {
            if let Some(&lit) = fi.literals_by_id.get(lid) {
                if facts.s(lit, "literal_type")? == Some("dict") {
                    return Ok(Some(lit));
                }
            }
        }
    }
    if facts.s(arg, "form")? == Some("name") {
        if let Some(name) = facts.s(arg, "dotted")? {
            let mut stmts = Vec::new();
            for b in &fi.bindings {
                if facts.s(b, "name")? == Some(name)
                    && (facts.s(b, "scope")? == Some(scope)
                        || fi.module_scope.as_deref().is_some_and(|ms| facts.s(b, "scope").ok().flatten() == Some(ms)))
                    && matches!(facts.s(b, "construct")?, Some("assign") | Some("annotated_assign"))
                {
                    if let Some(sid) = facts.s(b, "statement")? {
                        if let Some(&st) = fi.statements_by_id.get(sid) {
                            stmts.push(st);
                        }
                    }
                }
            }
            if let [st] = stmts.as_slice() {
                if let Some(lit) = stmt_rhs_literal(facts, fi, st)? {
                    if facts.s(lit, "literal_type")? == Some("dict") {
                        return Ok(Some(lit));
                    }
                }
            }
        }
    }
    Ok(None)
}

/// Try to resolve a constructor call to a recognized `LocalInstance`.
fn parse_constructor_call(
    facts: &Facts,
    fi: &FileIndex,
    env: &ImportEnv,
    call: &Made,
) -> Result<Option<LocalInstance>, Stop> {
    let dotted = match facts.s(call, "callee_form")? {
        Some("name") | Some("attribute_chain") => facts.s(call, "dotted")?.unwrap_or(""),
        _ => return Ok(None),
    };
    let resolved = resolve_dotted(env, dotted);
    let cid = facts.id(call)?;
    let args = fi.call_args_by_call.get(&cid).map_or(&[][..], Vec::as_slice);

    let find_arg = |kw: &str, pos: Option<i64>| -> Option<&Made> {
        args.iter().copied().find(|a| {
            facts.s(a, "keyword").ok().flatten() == Some(kw)
                || (pos.is_some()
                    && facts.s(a, "keyword").ok().flatten().is_none()
                    && facts.i(a, "position").ok().flatten() == pos)
        })
    };

    match resolved.as_str() {
        "django.core.signing.Signer" => {
            let key = match find_arg("key", Some(0)) {
                Some(a) => key_from_arg(facts, fi, a)?,
                None => KeyId::Named("settings:SECRET_KEY".to_string()),
            };
            let salt = salt_from_call(facts, fi, args, Some(2), "django.core.signing")?;
            Ok(Some(LocalInstance { kind: InstanceKind::DjangoSigner, key, salt }))
        }
        "django.core.signing.TimestampSigner" => {
            let key = match find_arg("key", Some(0)) {
                Some(a) => key_from_arg(facts, fi, a)?,
                None => KeyId::Named("settings:SECRET_KEY".to_string()),
            };
            let salt = salt_from_call(facts, fi, args, Some(2), "django.core.signing")?;
            Ok(Some(LocalInstance { kind: InstanceKind::DjangoTimestampSigner, key, salt }))
        }
        "itsdangerous.URLSafeTimedSerializer"
        | "itsdangerous.url_safe.URLSafeTimedSerializer"
        | "itsdangerous.TimedSerializer"
        | "itsdangerous.timed.TimedSerializer"
        | "itsdangerous.TimestampSigner"
        | "itsdangerous.timed.TimestampSigner" => {
            let key = match find_arg("secret_key", Some(0)) {
                Some(a) => key_from_arg(facts, fi, a)?,
                None => KeyId::Dynamic,
            };
            let salt = salt_from_call(facts, fi, args, Some(1), "itsdangerous")?;
            Ok(Some(LocalInstance { kind: InstanceKind::ItsdangerousTimed, key, salt }))
        }
        "itsdangerous.URLSafeSerializer"
        | "itsdangerous.url_safe.URLSafeSerializer"
        | "itsdangerous.Serializer"
        | "itsdangerous.serializer.Serializer"
        | "itsdangerous.Signer"
        | "itsdangerous.signer.Signer" => {
            let key = match find_arg("secret_key", Some(0)) {
                Some(a) => key_from_arg(facts, fi, a)?,
                None => KeyId::Dynamic,
            };
            let salt = salt_from_call(facts, fi, args, Some(1), "itsdangerous")?;
            Ok(Some(LocalInstance { kind: InstanceKind::ItsdangerousUntimed, key, salt }))
        }
        "django.contrib.auth.tokens.PasswordResetTokenGenerator" => Ok(Some(LocalInstance {
            kind: InstanceKind::DjangoResetGen,
            key: KeyId::Named("settings:SECRET_KEY".to_string()),
            salt: Discriminator::Literal("salt:django.contrib.auth.tokens.PasswordResetTokenGenerator".to_string()),
        })),
        "authlib.jose.JsonWebToken" | "authlib.jose.rfc7519.jwt.JsonWebToken" => Ok(Some(LocalInstance {
            kind: InstanceKind::AuthlibJwt,
            key: KeyId::Dynamic,
            salt: Discriminator::None,
        })),
        _ => Ok(None),
    }
}

/// Find the inner constructor call of a chained call like `Signer().unsign(...)` or `TimestampSigner(salt="a").unsign(...)`.
fn chained_receiver_call<'a>(facts: &Facts<'a>, fi: &FileIndex<'a>, outer: &Made) -> Result<Option<&'a Made>, Stop> {
    if facts.s(outer, "receiver_form")? != Some("call") {
        return Ok(None);
    }
    let Some(on) = facts.i(outer, "node")? else { return Ok(None) };
    let onid = node_id(facts, fi.path, on)?;
    let Some(encs) = fi.enclosures_by_ancestor.get(&onid) else { return Ok(None) };
    let mut inner_nodes = Vec::new();
    for e in encs {
        if facts.s(e, "role")? == Some("func") && facts.i(e, "distance")? == Some(2) {
            if let Some(n) = facts.i(e, "node")? {
                inner_nodes.push(n);
            }
        }
    }
    for c in &fi.calls {
        if let Some(cn) = facts.i(c, "node")? {
            if inner_nodes.contains(&cn) {
                return Ok(Some(*c));
            }
        }
    }
    Ok(None)
}

#[allow(clippy::too_many_arguments)]
fn analyze_code_file(
    facts: &Facts,
    fi: &FileIndex,
    env: &ImportEnv,
    test_only: bool,
    analysis: &mut Analysis,
    simplejwt_active: &mut bool,
    simplejwt_key: &KeyId,
    simplejwt_token_type_claim: &Option<String>,
    reset_token_used: &mut bool,
) -> Result<(), Stop> {
    if !env.imports_token_lib {
        return Ok(());
    }

    // 1. Collect local instance bindings: `(scope, var_name) -> LocalInstance`
    let mut instances: BTreeMap<(String, String), LocalInstance> = BTreeMap::new();
    for b in &fi.bindings {
        if !matches!(facts.s(b, "construct")?, Some("assign") | Some("annotated_assign")) {
            continue;
        }
        let (Some(scope), Some(name), Some(sid)) = (facts.s(b, "scope")?, facts.s(b, "name")?, facts.s(b, "statement")?)
        else {
            continue;
        };
        let Some(&st) = fi.statements_by_id.get(sid) else { continue };
        let Some(sn) = facts.i(st, "node")? else { continue };
        let st_nid = node_id(facts, fi.path, sn)?;
        let Some(encs) = fi.enclosures_by_ancestor.get(&st_nid) else { continue };
        for e in encs {
            if facts.s(e, "role")? == Some("value") && facts.i(e, "distance")? == Some(1) {
                if let Some(cn) = facts.i(e, "node")? {
                    if let Some(&c) = fi.calls.iter().find(|c| facts.i(c, "node").ok().flatten() == Some(cn)) {
                        if let Some(inst) = parse_constructor_call(facts, fi, env, c)? {
                            instances.insert((scope.to_string(), name.to_string()), inst);
                        }
                    }
                }
            }
        }
    }

    // Also detect `default_token_generator` imported directly from `django.contrib.auth.tokens`.
    if let Some(ms) = &fi.module_scope {
        for (local, (m, i)) in &env.symbols {
            if m == "django.contrib.auth.tokens" && i == "default_token_generator" {
                instances.insert(
                    (ms.clone(), local.clone()),
                    LocalInstance {
                        kind: InstanceKind::DjangoResetGen,
                        key: KeyId::Named("settings:SECRET_KEY".to_string()),
                        salt: Discriminator::Literal(
                            "salt:django.contrib.auth.tokens.PasswordResetTokenGenerator".to_string(),
                        ),
                    },
                );
            }
        }
    }

    let lookup_instance = |scope: &str, name: &str| -> Option<&LocalInstance> {
        instances.get(&(scope.to_string(), name.to_string())).or_else(|| {
            fi.module_scope
                .as_deref()
                .and_then(|ms| instances.get(&(ms.to_string(), name.to_string())))
        })
    };

    // 2. Check class-level DRF `authentication_classes = [TokenAuthentication, ...]` on non-test views/classes.
    if !test_only {
        for b in &fi.bindings {
            if facts.s(b, "name")? == Some("authentication_classes") {
                if let Some(sid) = facts.s(b, "statement")? {
                    if let Some(&st) = fi.statements_by_id.get(sid) {
                        let line = facts.i(st, "line")?.unwrap_or(0);
                        if let Some(sn) = facts.i(st, "node")? {
                            let st_nid = node_id(facts, fi.path, sn)?;
                            if let Some(encs) = fi.enclosures_by_ancestor.get(&st_nid) {
                                for e in encs {
                                    if facts.s(e, "role")? == Some("value") && facts.i(e, "distance")? == Some(1) {
                                        if let Some(ln) = facts.i(e, "node")? {
                                            if let Some(&lit) = fi.literals_by_node.get(&ln) {
                                                if matches!(facts.s(lit, "literal_type")?, Some("list") | Some("tuple")) {
                                                    let l_nid = node_id(facts, fi.path, ln)?;
                                                    if let Some(lencs) = fi.enclosures_by_ancestor.get(&l_nid) {
                                                        for le in lencs {
                                                            if facts.s(le, "role")? == Some("elts") {
                                                                if let Some(rn) = facts.i(le, "node")? {
                                                                    if let Some(&r) = fi.refs_by_node.get(&rn) {
                                                                        let rd = resolve_dotted(
                                                                            env,
                                                                            facts.s(r, "dotted")?.unwrap_or(""),
                                                                        );
                                                                        if rd == "rest_framework.authentication.TokenAuthentication"
                                                                            || rd == "rest_framework.authtoken.authentication.TokenAuthentication"
                                                                        {
                                                                            analysis.credentials_seen += 1;
                                                                            analysis.used_libs.insert("djangorestframework");
                                                                            analysis.expiry_failures.push(ExpiryFailure {
                                                                                library: "djangorestframework",
                                                                                note: format!(
                                                                                    "{}:{line}: stock DRF TokenAuthentication in authentication_classes",
                                                                                    fi.path
                                                                                ),
                                                                            });
                                                                            analysis.decode_sites.push(DecodeSite {
                                                                                path: fi.path.to_string(),
                                                                                line,
                                                                                library: "djangorestframework",
                                                                                namespace: "drf_authtoken",
                                                                                key: KeyId::Named("drf:authtoken.Token".to_string()),
                                                                                disc: Discriminator::None,
                                                                                label: "DRF:TokenAuthentication".to_string(),
                                                                            });
                                                                        }
                                                                    }
                                                                }
                                                            }
                                                        }
                                                    }
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    // 3. Scan every call in this file.
    for &call in &fi.calls {
        let line = facts.i(call, "line")?.unwrap_or(0);
        let scope = facts.s(call, "scope")?.unwrap_or("");
        let callee_form = facts.s(call, "callee_form")?.unwrap_or("");
        let cid = facts.id(call)?;
        let args = fi.call_args_by_call.get(&cid).map_or(&[][..], Vec::as_slice);

        // First: handle direct/imported function & class calls.
        if matches!(callee_form, "name" | "attribute_chain") {
            let dotted = facts.s(call, "dotted")?.unwrap_or("");
            let resolved = resolve_dotted(env, dotted);
            if !test_only { flow::record(facts, fi, call, args, &resolved, analysis)?; }

            // (A) PyJWT: jwt.encode / jwt.decode
            if resolved == "jwt.encode" {
                if !test_only {
                    analysis.credentials_seen += 1;
                    analysis.used_libs.insert("pyjwt");
                    inspect_jwt_encode(facts, fi, env, scope, line, args, "pyjwt", analysis)?;
                }
                continue;
            }
            if resolved == "jwt.decode" {
                if test_only {
                    analysis.note_test_verifier(fi.path, line);
                } else {
                    analysis.credentials_seen += 1;
                    analysis.used_libs.insert("pyjwt");
                    inspect_jwt_decode(facts, fi, scope, line, call, args, "pyjwt", analysis)?;
                }
                continue;
            }

            // (B) authlib.jose: jwt.encode / jwt.decode
            if resolved == "authlib.jose.jwt.encode" {
                if !test_only {
                    analysis.credentials_seen += 1;
                    analysis.used_libs.insert("authlib");
                    inspect_authlib_encode(facts, fi, env, scope, line, args, analysis)?;
                }
                continue;
            }
            if resolved == "authlib.jose.jwt.decode" {
                if test_only {
                    analysis.note_test_verifier(fi.path, line);
                } else {
                    analysis.credentials_seen += 1;
                    analysis.used_libs.insert("authlib");
                    inspect_authlib_decode(facts, fi, scope, line, call, args, analysis)?;
                }
                continue;
            }

            // (C) django.core.signing: dumps / loads
            if resolved == "django.core.signing.dumps" {
                if !test_only {
                    analysis.credentials_seen += 1;
                    analysis.used_libs.insert("django");
                }
                continue;
            }
            if resolved == "django.core.signing.loads" {
                if test_only {
                    analysis.note_test_verifier(fi.path, line);
                } else {
                    analysis.credentials_seen += 1;
                    analysis.used_libs.insert("django");
                    let key_arg = args.iter().copied().find(|a| {
                        facts.s(a, "keyword").ok().flatten() == Some("key")
                            || (facts.s(a, "keyword").ok().flatten().is_none()
                                && facts.i(a, "position").ok().flatten() == Some(1))
                    });
                    let key = match key_arg {
                        Some(a) => key_from_arg(facts, fi, a)?,
                        None => KeyId::Named("settings:SECRET_KEY".to_string()),
                    };
                    let salt = salt_from_call(facts, fi, args, Some(2), "django.core.signing")?;
                    let disc = salt;
                    match eval_max_age_arg(facts, fi, env, args, Some(4))? {
                        MaxAgeState::Bounded => {}
                        MaxAgeState::MissingOrNone => {
                            analysis.expiry_failures.push(ExpiryFailure {
                                library: "django",
                                note: format!("{}:{line}: django.core.signing.loads without max_age", fi.path),
                            });
                        }
                        MaxAgeState::NonPositive => {
                            analysis.expiry_failures.push(ExpiryFailure {
                                library: "django",
                                note: format!("{}:{line}: django.core.signing.loads with max_age <= 0", fi.path),
                            });
                        }
                        MaxAgeState::Dynamic => {
                            analysis.expiry_gaps.push(TokenGap {
                                kind: "outside_form",
                                note: format!("{}:{line}: django.core.signing.loads with dynamic max_age", fi.path),
                            });
                        }
                    }
                    analysis.decode_sites.push(DecodeSite {
                        path: fi.path.to_string(),
                        line,
                        library: "django",
                        namespace: "django_signing",
                        key,
                        disc,
                        label: "signing.loads".to_string(),
                    });
                }
                continue;
            }

            // (D) Direct SimpleJWT token calls: AccessToken / RefreshToken / SlidingToken / UntypedToken
            if matches!(
                resolved.as_str(),
                "rest_framework_simplejwt.tokens.AccessToken"
                    | "rest_framework_simplejwt.tokens.RefreshToken"
                    | "rest_framework_simplejwt.tokens.SlidingToken"
                    | "rest_framework_simplejwt.tokens.UntypedToken"
            ) {
                let kind_name = resolved.rsplit('.').next().unwrap_or("");
                if test_only {
                    if !args.is_empty() {
                        analysis.note_test_verifier(fi.path, line);
                    }
                } else {
                    *simplejwt_active = true;
                    analysis.credentials_seen += 1;
                    analysis.used_libs.insert("djangorestframework-simplejwt");
                    // Check `verify=False`
                    if let Some(va) = args.iter().copied().find(|a| facts.s(a, "keyword").ok().flatten() == Some("verify")) {
                        if let Some(lid) = facts.s(va, "literal")? {
                            if let Some(&lit) = fi.literals_by_id.get(lid) {
                                if facts.b(lit, "value_bool")? == Some(false) {
                                    analysis.expiry_failures.push(ExpiryFailure {
                                        library: "djangorestframework-simplejwt",
                                        note: format!("{}:{line}: {kind_name}(verify=False)", fi.path),
                                    });
                                }
                            }
                        }
                    }
                    // If passed a raw token argument, it's a decode site.
                    let has_token_arg = args.iter().any(|a| {
                        facts.i(a, "position").ok().flatten() == Some(0)
                            || facts.s(a, "keyword").ok().flatten() == Some("token")
                    });
                    if has_token_arg {
                        let disc = if kind_name == "UntypedToken" {
                            Discriminator::None
                        } else if let Some(claim) = simplejwt_token_type_claim {
                            let tt = match kind_name {
                                "AccessToken" => "access",
                                "RefreshToken" => "refresh",
                                "SlidingToken" => "sliding",
                                _ => "other",
                            };
                            Discriminator::Literal(format!("claim:{claim}={tt}"))
                        } else {
                            Discriminator::None
                        };
                        analysis.decode_sites.push(DecodeSite {
                            path: fi.path.to_string(),
                            line,
                            library: "djangorestframework-simplejwt",
                            namespace: "jwt",
                            key: simplejwt_key.clone(),
                            disc,
                            label: format!("SimpleJWT:{kind_name}"),
                        });
                    }
                }
                continue;
            }

            if resolved == "rest_framework.authtoken.models.Token.objects.get"
                || resolved == "rest_framework.authtoken.models.Token.objects.filter" {
                if !test_only {
                    analysis.verifier_gaps.push(TokenGap {
                        kind: "outside_form",
                        note: format!("{}:{line}: token storage lookup has no established verification role. On Enterprise: identify its caller and the authentication entry.", fi.path),
                    });
                    analysis.expiry_gaps.push(TokenGap {
                        kind: "outside_form",
                        note: format!("{}:{line}: token storage lookup. On Enterprise: trace issuance and expiry enforcement.", fi.path),
                    });
                }
            }
        }

        // Second: handle method calls on local instances (`s.unsign(...)`, `s.loads(...)`, `g.check_token(...)`)
        // AND inline chained calls (`Signer().unsign(...)`, `TimestampSigner(salt="a").unsign(...)`, where
        // `callee_form` is `"other"`, `receiver_form` is `"call"`, and `attr` is the method name).
        if let Some(method) = facts.s(call, "attr")? {
            let inst_opt: Option<LocalInstance> = if let Some(inner) = chained_receiver_call(facts, fi, call)? {
                parse_constructor_call(facts, fi, env, inner)?
            } else if callee_form == "attribute_chain" && facts.s(call, "receiver_form")? == Some("name") {
                let recv = facts.s(call, "root")?.unwrap_or("");
                lookup_instance(scope, recv).cloned()
            } else {
                None
            };

            if let Some(inst) = inst_opt {
                handle_instance_method(
                    facts,
                    fi,
                    env,
                    &inst,
                    method,
                    scope,
                    line,
                    call,
                    args,
                    test_only,
                    analysis,
                    reset_token_used,
                )?;
            }
        }
    }

    Ok(())
}

#[allow(clippy::too_many_arguments)]
fn handle_instance_method(
    facts: &Facts,
    fi: &FileIndex,
    env: &ImportEnv,
    inst: &LocalInstance,
    method: &str,
    scope: &str,
    line: i64,
    call: &Made,
    args: &[&Made],
    test_only: bool,
    analysis: &mut Analysis,
    reset_token_used: &mut bool,
) -> Result<(), Stop> {
    match inst.kind {
        InstanceKind::DjangoSigner => {
            if matches!(method, "sign" | "sign_object" | "unsign" | "unsign_object") {
                if test_only {
                    if matches!(method, "unsign" | "unsign_object") {
                        analysis.note_test_verifier(fi.path, line);
                    }
                } else {
                    analysis.credentials_seen += 1;
                    analysis.used_libs.insert("django");
                    analysis.expiry_failures.push(ExpiryFailure {
                        library: "django",
                        note: format!("{}:{line}: plain django.core.signing.Signer.{method} has no timestamp/expiry", fi.path),
                    });
                    if matches!(method, "unsign" | "unsign_object") {
                        analysis.decode_sites.push(DecodeSite {
                            path: fi.path.to_string(),
                            line,
                            library: "django",
                            namespace: "django_signing",
                            key: inst.key.clone(),
                            disc: inst.salt.clone(),
                            label: format!("Signer.{method}"),
                        });
                    }
                }
            }
        }
        InstanceKind::DjangoTimestampSigner => {
            if matches!(method, "sign" | "sign_object") {
                if !test_only {
                    analysis.credentials_seen += 1;
                    analysis.used_libs.insert("django");
                }
            } else if matches!(method, "unsign" | "unsign_object") {
                if test_only {
                    analysis.note_test_verifier(fi.path, line);
                } else {
                    analysis.credentials_seen += 1;
                    analysis.used_libs.insert("django");
                    match eval_max_age_arg(facts, fi, env, args, Some(1))? {
                        MaxAgeState::Bounded => {}
                        MaxAgeState::MissingOrNone => {
                            analysis.expiry_failures.push(ExpiryFailure {
                                library: "django",
                                note: format!("{}:{line}: TimestampSigner.{method} without max_age", fi.path),
                            });
                        }
                        MaxAgeState::NonPositive => {
                            analysis.expiry_failures.push(ExpiryFailure {
                                library: "django",
                                note: format!("{}:{line}: TimestampSigner.{method} with max_age <= 0", fi.path),
                            });
                        }
                        MaxAgeState::Dynamic => {
                            analysis.expiry_gaps.push(TokenGap {
                                kind: "outside_form",
                                note: format!("{}:{line}: TimestampSigner.{method} with dynamic max_age", fi.path),
                            });
                        }
                    }
                    analysis.decode_sites.push(DecodeSite {
                        path: fi.path.to_string(),
                        line,
                        library: "django",
                        namespace: "django_signing",
                        key: inst.key.clone(),
                        disc: inst.salt.clone(),
                        label: format!("TimestampSigner.{method}"),
                    });
                }
            }
        }
        InstanceKind::ItsdangerousUntimed => {
            if matches!(method, "dumps" | "loads" | "sign" | "unsign") {
                if test_only {
                    if matches!(method, "loads" | "unsign") {
                        analysis.note_test_verifier(fi.path, line);
                    }
                } else {
                    analysis.credentials_seen += 1;
                    analysis.used_libs.insert("itsdangerous");
                    analysis.expiry_failures.push(ExpiryFailure {
                        library: "itsdangerous",
                        note: format!("{}:{line}: untimed itsdangerous serializer/signer.{method} has no expiry", fi.path),
                    });
                    if matches!(method, "loads" | "unsign") {
                        let disc = if args.iter().any(|a| facts.s(a, "keyword").ok().flatten() == Some("salt")) {
                            salt_from_call(facts, fi, args, None, "itsdangerous")?
                        } else {
                            inst.salt.clone()
                        };
                        analysis.decode_sites.push(DecodeSite {
                            path: fi.path.to_string(),
                            line,
                            library: "itsdangerous",
                            namespace: "itsdangerous",
                            key: inst.key.clone(),
                            disc,
                            label: format!("itsdangerous.{method}"),
                        });
                    }
                }
            }
        }
        InstanceKind::ItsdangerousTimed => {
            if matches!(method, "dumps" | "sign") {
                if !test_only {
                    analysis.credentials_seen += 1;
                    analysis.used_libs.insert("itsdangerous");
                }
            } else if matches!(method, "loads" | "unsign") {
                if test_only {
                    analysis.note_test_verifier(fi.path, line);
                } else {
                    analysis.credentials_seen += 1;
                    analysis.used_libs.insert("itsdangerous");
                    match eval_max_age_arg(facts, fi, env, args, Some(1))? {
                        MaxAgeState::Bounded => {}
                        MaxAgeState::MissingOrNone => {
                            analysis.expiry_failures.push(ExpiryFailure {
                                library: "itsdangerous",
                                note: format!("{}:{line}: itsdangerous.{method} without max_age", fi.path),
                            });
                        }
                        MaxAgeState::NonPositive => {
                            analysis.expiry_failures.push(ExpiryFailure {
                                library: "itsdangerous",
                                note: format!("{}:{line}: itsdangerous.{method} with max_age <= 0", fi.path),
                            });
                        }
                        MaxAgeState::Dynamic => {
                            analysis.expiry_gaps.push(TokenGap {
                                kind: "outside_form",
                                note: format!("{}:{line}: itsdangerous.{method} with dynamic max_age", fi.path),
                            });
                        }
                    }
                    let disc = if args.iter().any(|a| facts.s(a, "keyword").ok().flatten() == Some("salt")) {
                        salt_from_call(facts, fi, args, None, "itsdangerous")?
                    } else {
                        inst.salt.clone()
                    };
                    analysis.decode_sites.push(DecodeSite {
                        path: fi.path.to_string(),
                        line,
                        library: "itsdangerous",
                        namespace: "itsdangerous",
                        key: inst.key.clone(),
                        disc,
                        label: format!("itsdangerous.{method}"),
                    });
                }
            }
        }
        InstanceKind::DjangoResetGen => {
            if matches!(method, "make_token" | "check_token") {
                if test_only {
                    if method == "check_token" {
                        analysis.note_test_verifier(fi.path, line);
                    }
                } else {
                    analysis.credentials_seen += 1;
                    *reset_token_used = true;
                    if method == "check_token" {
                        analysis.decode_sites.push(DecodeSite {
                            path: fi.path.to_string(),
                            line,
                            library: "django",
                            namespace: "django_reset",
                            key: inst.key.clone(),
                            disc: inst.salt.clone(),
                            label: "PasswordResetTokenGenerator.check_token".to_string(),
                        });
                    }
                }
            }
        }
        InstanceKind::AuthlibJwt => {
            if method == "encode" && !test_only {
                analysis.credentials_seen += 1;
                analysis.used_libs.insert("authlib");
                inspect_authlib_encode(facts, fi, env, scope, line, args, analysis)?;
            } else if method == "decode" {
                if test_only {
                    analysis.note_test_verifier(fi.path, line);
                } else {
                    analysis.credentials_seen += 1;
                    analysis.used_libs.insert("authlib");
                    inspect_authlib_decode(facts, fi, scope, line, call, args, analysis)?;
                }
            }
        }
    }
    Ok(())
}

#[allow(clippy::too_many_arguments)]
fn inspect_jwt_encode(
    facts: &Facts,
    fi: &FileIndex,
    env: &ImportEnv,
    scope: &str,
    line: i64,
    args: &[&Made],
    lib: &'static str,
    analysis: &mut Analysis,
) -> Result<(), Stop> {
    let payload_arg = args.iter().copied().find(|a| {
        facts.s(a, "keyword").ok().flatten() == Some("payload")
            || (facts.s(a, "keyword").ok().flatten().is_none() && facts.i(a, "position").ok().flatten() == Some(0))
    });
    let Some(parg) = payload_arg else {
        analysis.expiry_gaps.push(TokenGap {
            kind: "outside_form",
            note: format!("{}:{line}: jwt.encode missing payload arg", fi.path),
        });
        return Ok(());
    };
    inspect_payload_dict_exp(facts, fi, env, scope, line, parg, lib, analysis)
}

#[allow(clippy::too_many_arguments)]
fn inspect_authlib_encode(
    facts: &Facts,
    fi: &FileIndex,
    env: &ImportEnv,
    scope: &str,
    line: i64,
    args: &[&Made],
    analysis: &mut Analysis,
) -> Result<(), Stop> {
    // authlib: jwt.encode(header, payload, key)
    let payload_arg = args.iter().copied().find(|a| {
        facts.s(a, "keyword").ok().flatten() == Some("payload")
            || (facts.s(a, "keyword").ok().flatten().is_none() && facts.i(a, "position").ok().flatten() == Some(1))
    });
    let Some(parg) = payload_arg else {
        analysis.expiry_gaps.push(TokenGap {
            kind: "outside_form",
            note: format!("{}:{line}: authlib jwt.encode missing payload arg", fi.path),
        });
        return Ok(());
    };
    inspect_payload_dict_exp(facts, fi, env, scope, line, parg, "authlib", analysis)
}

#[allow(clippy::too_many_arguments)]
fn inspect_payload_dict_exp(
    facts: &Facts,
    fi: &FileIndex,
    _env: &ImportEnv,
    scope: &str,
    line: i64,
    parg: &Made,
    lib: &'static str,
    analysis: &mut Analysis,
) -> Result<(), Stop> {
    if !matches!(facts.s(parg, "form")?, Some("literal" | "container_literal")) {
        analysis.expiry_gaps.push(TokenGap { kind: "outside_form", note: format!("{}:{line}: On Enterprise: read the final payload at this issuance.", fi.path) });
        return Ok(());
    }
    let Some(dict_lit) = resolve_dict_arg(facts, fi, scope, parg)? else {
        analysis.expiry_gaps.push(TokenGap {
            kind: "outside_form",
            note: format!("{}:{line}: {lib} encode payload is not a static dict", fi.path),
        });
        return Ok(());
    };
    let (keys, has_spread, complete) = dict_keys(facts, fi, dict_lit)?;
    if has_spread || !complete || keys.values().filter(|k| k.as_str() == "exp").count() > 1 {
        analysis.expiry_gaps.push(TokenGap {kind: "outside_form", note: format!("{}:{line}: On Enterprise: resolve the effective expiry entry of this payload.", fi.path)});
        return Ok(());
    }
    if !keys.values().any(|k| k == "exp") {
        analysis.expiry_failures.push(ExpiryFailure {
            library: lib,
            note: format!("{}:{line}: {lib} encode payload omits exp claim", fi.path),
        });
        return Ok(());
    };

    // Inspect the `exp` value expression.
    if let Some(lit) = dict_literal_value(facts, fi, dict_lit, "exp")? {
        match facts.s(lit, "literal_type")? {
            Some("none") => {
                analysis.expiry_failures.push(ExpiryFailure {
                    library: lib,
                    note: format!("{}:{line}: {lib} encode exp claim is None", fi.path),
                });
            }
            Some("int") | Some("float") => {
                if let Some(v) = literal_number(facts, lit)? {
                    if !(v.is_finite() && v > 0.0) {
                        analysis.expiry_failures.push(ExpiryFailure {
                            library: lib,
                            note: format!("{}:{line}: {lib} encode exp claim <= 0", fi.path),
                        });
                    }
                } else {
                    analysis.expiry_gaps.push(TokenGap {
                        kind: "outside_form",
                        note: format!("{}:{line}: {lib} encode exp unreadable number", fi.path),
                    });
                }
            }
            _ => {
                analysis.expiry_gaps.push(TokenGap {
                    kind: "outside_form",
                    note: format!("{}:{line}: {lib} encode exp unsupported literal", fi.path),
                });
            }
        }
        return Ok(());
    }

    analysis.expiry_gaps.push(TokenGap { kind: "outside_form",
        note: format!("{}:{line}: expiry is an expression. On Enterprise: establish the complete expression's finite positive bound.", fi.path) });
    Ok(())
}

#[allow(clippy::too_many_arguments)]
fn inspect_jwt_decode(
    facts: &Facts,
    fi: &FileIndex,
    scope: &str,
    line: i64,
    _call: &Made,
    args: &[&Made],
    lib: &'static str,
    analysis: &mut Analysis,
) -> Result<(), Stop> {
    // 1. Check `verify_exp=False` or `verify=False`
    for kw in ["verify_exp", "verify"] {
        if let Some(a) = args.iter().copied().find(|a| facts.s(a, "keyword").ok().flatten() == Some(kw)) {
            if facts.s(a, "form")? == Some("literal") {
                if let Some(lid) = facts.s(a, "literal")? {
                    if let Some(&lit) = fi.literals_by_id.get(lid) {
                        if facts.b(lit, "value_bool")? == Some(false) {
                            analysis.expiry_failures.push(ExpiryFailure {
                                library: lib,
                                note: format!("{}:{line}: jwt.decode({kw}=False)", fi.path),
                            });
                        }
                    }
                }
            } else {
                analysis.expiry_gaps.push(TokenGap {
                    kind: "outside_form",
                    note: format!("{}:{line}: jwt.decode({kw}=<dynamic>)", fi.path),
                });
            }
        }
    }
    // 2. Check `options={"verify_exp": False}` / `{"verify_signature": False}`
    if let Some(opt_arg) = args.iter().copied().find(|a| facts.s(a, "keyword").ok().flatten() == Some("options")) {
        if let Some(dict_lit) = resolve_dict_arg(facts, fi, scope, opt_arg)? {
            for k in ["verify_exp", "verify_signature"] {
                if let Some(vlit) = dict_literal_value(facts, fi, dict_lit, k)? {
                    if facts.b(vlit, "value_bool")? == Some(false) {
                        analysis.expiry_failures.push(ExpiryFailure {
                            library: lib,
                            note: format!("{}:{line}: jwt.decode options[{k:?}] is False", fi.path),
                        });
                    }
                }
            }
            if facts.b(dict_lit, "has_spread")? != Some(false) {
                analysis.expiry_gaps.push(TokenGap {
                    kind: "outside_form",
                    note: format!("{}:{line}: jwt.decode options has spread", fi.path),
                });
            }
        } else if facts.s(opt_arg, "form")? != Some("literal")
            || facts
                .s(opt_arg, "literal")?
                .and_then(|id| fi.literals_by_id.get(id))
                .and_then(|l| facts.s(l, "literal_type").ok().flatten())
                != Some("none")
        {
            analysis.expiry_gaps.push(TokenGap {
                kind: "outside_form",
                note: format!("{}:{line}: jwt.decode options is dynamic", fi.path),
            });
        }
    }

    // 3. Key & discriminator for IDENT-9
    let key_arg = args.iter().copied().find(|a| {
        facts.s(a, "keyword").ok().flatten() == Some("key")
            || (facts.s(a, "keyword").ok().flatten().is_none() && facts.i(a, "position").ok().flatten() == Some(1))
    });
    let key = match key_arg {
        Some(a) => key_from_arg(facts, fi, a)?,
        None => KeyId::Dynamic,
    };
    let disc = Discriminator::None;
    analysis.decode_sites.push(DecodeSite {
        path: fi.path.to_string(),
        line,
        library: lib,
        namespace: "jwt",
        key,
        disc,
        label: "jwt.decode".to_string(),
    });
    Ok(())
}

#[allow(clippy::too_many_arguments)]
fn inspect_authlib_decode(
    facts: &Facts,
    fi: &FileIndex,
    _scope: &str,
    line: i64,
    _call: &Made,
    args: &[&Made],
    analysis: &mut Analysis,
) -> Result<(), Stop> {
    // The consuming assignment, immediately following validation, and return are
    // checked by flow::endpoint. A missing validation path remains unread.
    let key_arg = args.iter().copied().find(|a| {
        facts.s(a, "keyword").ok().flatten() == Some("key")
            || (facts.s(a, "keyword").ok().flatten().is_none() && facts.i(a, "position").ok().flatten() == Some(1))
    });
    let key = match key_arg {
        Some(a) => key_from_arg(facts, fi, a)?,
        None => KeyId::Dynamic,
    };
    let disc = Discriminator::None;
    analysis.decode_sites.push(DecodeSite {
        path: fi.path.to_string(),
        line,
        library: "authlib",
        namespace: "jwt",
        key,
        disc,
        label: "authlib.jwt.decode".to_string(),
    });
    Ok(())
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn test_path_classification() {
        assert!(is_test_path("tests/test_tokens.py"));
        assert!(is_test_path("app/tests/helpers.py"));
        assert!(is_test_path("app/test/foo.py"));
        assert!(is_test_path("app/test_views.py"));
        assert!(is_test_path("app/tokens_test.py"));
        assert!(is_test_path("conftest.py"));
        assert!(is_test_path("app/tests.py"));

        assert!(!is_test_path("app/views.py"));
        assert!(!is_test_path("api/authentication.py"));
        assert!(!is_test_path("members/models.py"));
        assert!(!is_test_path("src/shop/apps/basket/middleware.py"));
        assert!(!is_test_path("attestation/tokens.py"));
    }

    #[test]
    fn token_module_prefix_matching() {
        assert!(is_token_module("jwt"));
        assert!(is_token_module("django.core.signing"));
        assert!(is_token_module("rest_framework_simplejwt.tokens"));
        assert!(is_token_module("itsdangerous.url_safe"));
        assert!(is_token_module("authlib.jose"));
        assert!(!is_token_module("jwt_unrelated"));
        assert!(!is_token_module("django.contrib.sessions"));
    }

    #[test]
    fn footed_releases_match_ledger() {
        assert!(Analysis::is_footed_release("django", "5.2"));
        assert!(Analysis::is_footed_release("django", "5.2.7"));
        assert!(Analysis::is_footed_release("django", "5.2.19"));
        assert!(!Analysis::is_footed_release("django", "4.2.0"));
        assert!(Analysis::is_footed_release("pyjwt", "2.15.1"));
        assert!(Analysis::is_footed_release("djangorestframework", "3.16.1"));
        assert!(Analysis::is_footed_release("djangorestframework", "3.18.3"));
        assert!(Analysis::is_footed_release("djangorestframework-simplejwt", "5.5.1"));
        assert!(Analysis::is_footed_release("itsdangerous", "2.2.0"));
        assert!(Analysis::is_footed_release("authlib", "1.9.1"));
        assert!(!Analysis::is_footed_release("python-jose", "3.3.0"));
    }
}
