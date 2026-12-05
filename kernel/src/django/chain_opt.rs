//! Filter-chain discipline (`IDENT-10`) and optional-guard route listing (`IDENT-11`) fact-maker for Django:
//! emits `django.filter_chain_item`, `django.filter_chain_summary`, `django.opt_guard_item`, and
//! `django.opt_guard_listing`.
//!
//! Reads only the handed `PyInput` declaration bytes, the checked vocabulary list, and facts produced by earlier
//! steps (`syn.*`, `pysyn.*`, `django.*`). Opens no files, invokes no evaluator, holds no state across calls, and
//! uses deterministic `BTreeMap`/`BTreeSet` collections throughout.

use std::collections::{BTreeMap, BTreeSet};

use super::urls_read;
use super::{Draft, Facts, finish, int, module_scope, str_v};
use crate::json::{self, Value};
use crate::trunk::step::{Handed, Made, PyInput, Returned, Status, Stop};

pub const CHAIN_ITEM_KIND: &str = "django.filter_chain_item";
pub const CHAIN_SUMMARY_KIND: &str = "django.filter_chain_summary";
pub const CHAIN_ASSUMPTION_KIND: &str = "django.filter_chain_assumption";
pub const OPT_ITEM_KIND: &str = "django.opt_guard_item";
pub const OPT_LISTING_KIND: &str = "django.opt_guard_listing";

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

/// Built-in Django 5.2 middlewares that implement neither a path `filter_chain` nor a route-level optional guard.
const STOCK_NON_CHAIN_MIDDLEWARE: &[&str] = &[
    "django.middleware.security.SecurityMiddleware",
    "django.contrib.sessions.middleware.SessionMiddleware",
    "django.middleware.common.CommonMiddleware",
    "django.middleware.csrf.CsrfViewMiddleware",
    "django.contrib.auth.middleware.AuthenticationMiddleware",
    "django.contrib.messages.middleware.MessageMiddleware",
    "django.middleware.clickjacking.XFrameOptionsMiddleware",
    "django.middleware.locale.LocaleMiddleware",
    "django.middleware.gzip.GZipMiddleware",
    "django.middleware.http.ConditionalGetMiddleware",
    "django.middleware.cache.UpdateCacheMiddleware",
    "django.middleware.cache.FetchFromCacheMiddleware",
    "django.middleware.cache.CacheMiddleware",
    "django.contrib.sites.middleware.CurrentSiteMiddleware",
    "django.contrib.flatpages.middleware.FlatpageFallbackMiddleware",
    "django.contrib.redirects.middleware.RedirectFallbackMiddleware",
];

const LOGIN_REQUIRED_MW: &str = "django.contrib.auth.middleware.LoginRequiredMiddleware";

const BENIGN_DECORATORS: &[(&str, &str)] = &[
    ("django.views.decorators.csrf", "csrf_exempt"),
    ("django.views.decorators.csrf", "csrf_protect"),
    ("django.views.decorators.csrf", "ensure_csrf_cookie"),
    ("django.views.decorators.csrf", "requires_csrf_token"),
    ("django.views.decorators.http", "require_GET"),
    ("django.views.decorators.http", "require_POST"),
    ("django.views.decorators.http", "require_safe"),
    ("django.views.decorators.http", "require_http_methods"),
    ("django.views.decorators.http", "condition"),
    ("django.views.decorators.cache", "cache_page"),
    ("django.views.decorators.cache", "never_cache"),
    ("django.views.decorators.cache", "cache_control"),
    ("django.views.decorators.vary", "vary_on_headers"),
    ("django.views.decorators.vary", "vary_on_cookie"),
    ("django.views.decorators.gzip", "gzip_page"),
    ("django.views.decorators.debug", "sensitive_variables"),
    ("django.views.decorators.debug", "sensitive_post_parameters"),
    ("django.views.decorators.clickjacking", "xframe_options_exempt"),
    ("django.views.decorators.clickjacking", "xframe_options_deny"),
    ("django.views.decorators.clickjacking", "xframe_options_sameorigin"),
    ("django.db.transaction", "atomic"),
    ("django.db.transaction", "non_atomic_requests"),
];

const SAFE_METHODS: &[&str] = &["GET", "HEAD", "OPTIONS"];

const CBV_HTTP_METHODS: &[&str] = &["get", "post", "put", "patch", "delete", "head", "options"];

/// Action of a rule in an ordered path `filter_chain`.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub(crate) enum RuleAction {
    Permit,
    Deny,
}

/// Normalized path pattern of a rule in a `filter_chain`.
#[derive(Clone, Debug, PartialEq, Eq)]
pub(crate) enum ChainPattern {
    Exact(String),
    /// Segment-boundary prefix (`"/api"` matches `"/api"` and `"/api/..."`, not `"/api_v2"`).
    Prefix(String),
    /// Character-level prefix from `request.path.startswith(s)`.
    RawPrefix(String),
    /// Shell-style wildcard glob (`fnmatch`), e.g. `"/api/*"`, `"/*"`, `"/**"`.
    Glob(String),
    /// Regular expression pattern (`re.match` or anchored regex).
    Regex(String),
    /// Unconditional catch-all rule (`else:` / post-loop default).
    Unconditional,
}

impl ChainPattern {
    pub(crate) fn display(&self) -> String {
        match self {
            ChainPattern::Exact(s) => format!("exact:{s}"),
            ChainPattern::Prefix(s) => format!("prefix:{s}"),
            ChainPattern::RawPrefix(s) => format!("startswith:{s}"),
            ChainPattern::Glob(s) => format!("glob:{s}"),
            ChainPattern::Regex(s) => format!("regex:{s}"),
            ChainPattern::Unconditional => "default:*".to_string(),
        }
    }

    /// Whether this pattern matches every rooted Django URL path (`/...`).
    pub(crate) fn is_terminal_catchall(&self) -> bool {
        match self {
            ChainPattern::Unconditional => true,
            ChainPattern::Prefix(s) => s == "/" || s.is_empty(),
            ChainPattern::RawPrefix(s) => s == "/" || s.is_empty(),
            ChainPattern::Glob(s) => matches!(s.as_str(), "*" | "**" | "/*" | "/**"),
            ChainPattern::Regex(s) => {
                matches!(
                    s.as_str(),
                    ".*" | "^.*" | "^.*$" | "/.*" | "^/.*" | "^/.*$" | "/" | "^/"
                )
            }
            ChainPattern::Exact(_) => false,
        }
    }
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub(crate) enum Subsumption {
    Yes,
    No,
    Undecided,
}

fn pure_glob_prefix(g: &str) -> Option<&str> {
    let trimmed = g.trim_end_matches('*');
    if trimmed.len() == g.len() {
        return None;
    }
    if trimmed.contains('*') || trimmed.contains('?') || trimmed.contains('[') {
        return None;
    }
    Some(trimmed)
}

fn simple_glob_matches(pat: &str, text: &str) -> Option<bool> {
    if pat.contains('[') || pat.contains(']') {
        return None;
    }
    let p: Vec<char> = pat.chars().collect();
    let t: Vec<char> = text.chars().collect();
    let mut dp = vec![false; t.len() + 1];
    dp[0] = true;
    for &pc in &p {
        if pc == '*' {
            for j in 1..=t.len() {
                dp[j] = dp[j] || dp[j - 1];
            }
        } else {
            let mut next = vec![false; t.len() + 1];
            for j in 0..t.len() {
                if dp[j] && (pc == '?' || pc == t[j]) {
                    next[j + 1] = true;
                }
            }
            dp = next;
        }
    }
    Some(dp[t.len()])
}

/// Lower singleton fnmatch classes without turning a quoted glob operator back into syntax.
fn lower_singleton_glob(pattern: &str) -> Option<ChainPattern> {
    if !pattern.contains('[') {
        return None;
    }
    let mut chars = pattern.chars().peekable();
    let mut pieces = Vec::new();
    let mut has_pattern = false;
    let mut changed = false;
    while let Some(c) = chars.next() {
        if c != '[' {
            has_pattern |= matches!(c, '*' | '?');
            pieces.push((c, false));
            continue;
        }
        let member = chars.next()?;
        if matches!(member, '!' | ']') || chars.next()? != ']' {
            return None;
        }
        changed = true;
        pieces.push((member, true));
    }
    if !changed {
        return None;
    }
    let mut normalized = String::new();
    for (c, quoted) in pieces {
        if has_pattern && quoted && matches!(c, '*' | '?' | '[') {
            // This needs a tokenized matcher; keeping it undecided is safe.
            return None;
        }
        normalized.push(c);
    }
    Some(if has_pattern { ChainPattern::Glob(normalized) } else { ChainPattern::Exact(normalized) })
}

fn glob_literal_head(g: &str) -> &str {
    let idx = g.find(['*', '?', '[']).unwrap_or(g.len());
    &g[..idx]
}

fn segment_prefix_matches(pref: &str, text: &str) -> bool {
    if pref.is_empty() || pref == "/" {
        return text.starts_with('/');
    }
    if pref.ends_with('/') {
        text.starts_with(pref)
    } else {
        text == pref || text.starts_with(&format!("{pref}/"))
    }
}

fn lower_simple_regex(rx: &str) -> Option<ChainPattern> {
    if matches!(rx, ".*" | "^.*" | "^.*$" | "/.*" | "^/.*" | "^/.*$" | "/" | "^/") {
        return Some(ChainPattern::Unconditional);
    }
    let body = rx.strip_prefix('^').unwrap_or(rx);
    if let Some(exact) = body.strip_suffix('$') {
        if is_plain_regex_literal(exact) {
            return Some(ChainPattern::Exact(exact.to_string()));
        }
    }
    if let Some(pref) = body.strip_suffix(".*") {
        if is_plain_regex_literal(pref) {
            return Some(ChainPattern::RawPrefix(pref.to_string()));
        }
    }
    if is_plain_regex_literal(body) && !rx.ends_with('$') {
        return Some(ChainPattern::RawPrefix(body.to_string()));
    }
    None
}

fn is_plain_regex_literal(s: &str) -> bool {
    !s.is_empty()
        && !s
            .chars()
            .any(|c| matches!(c, '.' | '*' | '+' | '?' | '(' | ')' | '[' | ']' | '{' | '}' | '|' | '\\' | '^' | '$'))
}

fn regex_leading_prefix(rx: &str) -> Option<&str> {
    let body = rx.strip_prefix('^').unwrap_or(rx);
    if !body.starts_with('/') || body.contains('|') {
        return None;
    }
    let end = body
        .find(['.', '*', '+', '?', '(', ')', '[', ']', '{', '}', '|', '\\', '^', '$'])
        .unwrap_or(body.len());
    // A quantifier can make the preceding literal optional.
    if end == 0 || body[end..].starts_with(['*', '?', '{']) { None } else { Some(&body[..end]) }
}

fn prefixes_definitely_disjoint(a: &str, b: &str) -> bool {
    !a.starts_with(b) && !b.starts_with(a)
}

/// Decide whether earlier `permit` pattern `a` subsumes later `deny` pattern `b` (`L(b) <= L(a)` over rooted URLs).
pub(crate) fn pattern_subsumes(a: &ChainPattern, b: &ChainPattern) -> Subsumption {
    if a.is_terminal_catchall() {
        return Subsumption::Yes;
    }
    if let ChainPattern::Glob(g) = a {
        if let Some(normalized) = lower_singleton_glob(g) {
            return pattern_subsumes(&normalized, b);
        }
    }
    if let ChainPattern::Glob(g) = b {
        if let Some(normalized) = lower_singleton_glob(g) {
            return pattern_subsumes(a, &normalized);
        }
    }
    if let ChainPattern::Regex(ra) = a {
        if let Some(low_a) = lower_simple_regex(ra) {
            return pattern_subsumes(&low_a, b);
        }
    }
    if let ChainPattern::Regex(rb) = b {
        if let Some(low_b) = lower_simple_regex(rb) {
            return pattern_subsumes(a, &low_b);
        }
    }

    match (a, b) {
        (ChainPattern::Exact(sa), ChainPattern::Exact(sb)) => {
            if sa == sb { Subsumption::Yes } else { Subsumption::No }
        }
        (ChainPattern::Exact(_), ChainPattern::Prefix(_) | ChainPattern::RawPrefix(_) | ChainPattern::Unconditional) => {
            Subsumption::No
        }
        (ChainPattern::Exact(sa), ChainPattern::Glob(gb)) => {
            if gb.contains('[') {
                Subsumption::Undecided
            } else if !gb.contains(['*', '?']) {
                if sa == gb { Subsumption::Yes } else { Subsumption::No }
            } else {
                Subsumption::No
            }
        }

        (ChainPattern::Prefix(pa), ChainPattern::Exact(sb)) => {
            if segment_prefix_matches(pa, sb) { Subsumption::Yes } else { Subsumption::No }
        }
        (ChainPattern::Prefix(pa), ChainPattern::Prefix(pb)) => {
            if segment_prefix_matches(pa, pb) { Subsumption::Yes } else { Subsumption::No }
        }
        (ChainPattern::Prefix(pa), ChainPattern::RawPrefix(pb)) => {
            let norm = if pa.ends_with('/') { pa.clone() } else { format!("{pa}/") };
            if pb.starts_with(&norm) { Subsumption::Yes } else { Subsumption::No }
        }
        (ChainPattern::Prefix(pa), ChainPattern::Glob(gb)) => {
            let head = glob_literal_head(gb);
            let norm = if pa.ends_with('/') { pa.clone() } else { format!("{pa}/") };
            if head.starts_with(&norm) || (!gb.contains(['*', '?', '[']) && segment_prefix_matches(pa, gb)) {
                Subsumption::Yes
            } else if gb.contains('[') {
                Subsumption::Undecided
            } else {
                Subsumption::No
            }
        }
        (ChainPattern::Prefix(_), ChainPattern::Unconditional) => Subsumption::No,

        (ChainPattern::RawPrefix(pa), ChainPattern::Exact(sb)) => {
            if sb.starts_with(pa.as_str()) { Subsumption::Yes } else { Subsumption::No }
        }
        (ChainPattern::RawPrefix(pa), ChainPattern::Prefix(pb) | ChainPattern::RawPrefix(pb)) => {
            if pb.starts_with(pa.as_str()) { Subsumption::Yes } else { Subsumption::No }
        }
        (ChainPattern::RawPrefix(pa), ChainPattern::Glob(gb)) => {
            let head = glob_literal_head(gb);
            if head.starts_with(pa.as_str()) { Subsumption::Yes } else if gb.contains('[') { Subsumption::Undecided } else { Subsumption::No }
        }
        (ChainPattern::RawPrefix(_), ChainPattern::Unconditional) => Subsumption::No,

        (ChainPattern::Glob(ga), tb) => {
            if let Some(pa) = pure_glob_prefix(ga) {
                return pattern_subsumes(&ChainPattern::RawPrefix(pa.to_string()), tb);
            }
            if !ga.contains(['*', '?', '[']) {
                return pattern_subsumes(&ChainPattern::Exact(ga.clone()), tb);
            }
            match tb {
                ChainPattern::Exact(sb) => match simple_glob_matches(ga, sb) {
                    Some(true) => Subsumption::Yes,
                    Some(false) => Subsumption::No,
                    None => Subsumption::Undecided,
                },
                ChainPattern::Glob(gb) if ga == gb => Subsumption::Yes,
                ChainPattern::Prefix(pb) | ChainPattern::RawPrefix(pb) => {
                    let ha = glob_literal_head(ga);
                    if prefixes_definitely_disjoint(ha, pb) {
                        Subsumption::No
                    } else {
                        Subsumption::Undecided
                    }
                }
                ChainPattern::Glob(gb) => {
                    let ha = glob_literal_head(ga);
                    let hb = glob_literal_head(gb);
                    if prefixes_definitely_disjoint(ha, hb) {
                        Subsumption::No
                    } else {
                        Subsumption::Undecided
                    }
                }
                ChainPattern::Unconditional => terminal_coverage(a),
                ChainPattern::Regex(rb) => {
                    let ha = glob_literal_head(ga);
                    if let Some(hb) = regex_leading_prefix(rb) {
                        if prefixes_definitely_disjoint(ha, hb) {
                            return Subsumption::No;
                        }
                    }
                    Subsumption::Undecided
                }
            }
        }

        (ChainPattern::Regex(ra), tb) => {
            if let ChainPattern::Regex(rb) = tb {
                if ra == rb {
                    return Subsumption::Yes;
                }
            }
            if let Some(ha) = regex_leading_prefix(ra) {
                let hb_opt = match tb {
                    ChainPattern::Exact(s) | ChainPattern::Prefix(s) | ChainPattern::RawPrefix(s) => Some(s.as_str()),
                    ChainPattern::Glob(g) => Some(glob_literal_head(g)),
                    ChainPattern::Regex(rb) => regex_leading_prefix(rb),
                    ChainPattern::Unconditional => None,
                };
                if let Some(hb) = hb_opt {
                    if prefixes_definitely_disjoint(ha, hb) {
                        return Subsumption::No;
                    }
                }
            }
            Subsumption::Undecided
        }
        (_, ChainPattern::Regex(rb)) => {
            let ha_opt = match a {
                ChainPattern::Exact(s) | ChainPattern::Prefix(s) | ChainPattern::RawPrefix(s) => Some(s.as_str()),
                ChainPattern::Glob(g) => Some(glob_literal_head(g)),
                _ => None,
            };
            if let (Some(ha), Some(hb)) = (ha_opt, regex_leading_prefix(rb)) {
                if prefixes_definitely_disjoint(ha, hb) {
                    return Subsumption::No;
                }
            }
            Subsumption::Undecided
        }
        (ChainPattern::Unconditional, _) => Subsumption::Yes,
    }
}

/// Absence from a whitelist cannot establish a missed path. A false result
/// needs a witness (or a literal language known to omit some rooted path).
fn terminal_coverage(pattern: &ChainPattern) -> Subsumption {
    if pattern.is_terminal_catchall() {
        return Subsumption::Yes;
    }
    match pattern {
        ChainPattern::Regex(rx) => match lower_simple_regex(rx) {
            Some(lowered) => terminal_coverage(&lowered),
            None if regex_leading_prefix(rx).is_some_and(|s| s != "/") => Subsumption::No,
            None => Subsumption::Undecided,
        },
        ChainPattern::Glob(g) => {
            if let Some(lowered) = lower_singleton_glob(g) {
                return terminal_coverage(&lowered);
            }
            if ["/", "/a", "/b", "/a/b"].iter().any(|p| simple_glob_matches(g, p) == Some(false))
                || glob_literal_head(g).chars().count() > 1 {
                Subsumption::No
            } else {
                Subsumption::Undecided
            }
        }
        _ => Subsumption::No,
    }
}

#[derive(Clone, Debug)]
pub(crate) struct ChainRule {
    pub action: RuleAction,
    pub pattern: ChainPattern,
    pub line: Option<i64>,
}

#[derive(Clone, Debug)]
struct ChainEval {
    chain_id: String,
    source_kind: &'static str,
    chain_state: &'static str,
    def_path: Option<String>,
    def_line: Option<i64>,
    rule_count: i64,
    permit_index: Option<i64>,
    permit_pattern: Option<String>,
    permit_line: Option<i64>,
    deny_index: Option<i64>,
    deny_pattern: Option<String>,
    deny_line: Option<i64>,
    detail: Option<String>,
}

fn evaluate_chain_rules(
    chain_id: String,
    source_kind: &'static str,
    def_path: Option<String>,
    def_line: Option<i64>,
    rules: &[ChainRule],
    implicit_terminal_deny: bool,
) -> ChainEval {
    let mut effective: Vec<ChainRule> = rules.to_vec();
    if implicit_terminal_deny && !effective.last().is_some_and(|r| r.pattern.is_terminal_catchall()) {
        effective.push(ChainRule {
            action: RuleAction::Deny,
            pattern: ChainPattern::Unconditional,
            line: def_line,
        });
    }

    let rc = effective.len() as i64;
    let loc_label = match (&def_path, def_line) {
        (Some(p), Some(l)) => format!("{p}:{l}"),
        (Some(p), None) => p.clone(),
        _ => chain_id.clone(),
    };

    // 1. Check permit-subsumes-later-deny across all (i < j) pairs first (Node 13 (a) read-contradicts).
    let mut saw_undecided = false;
    for i in 0..effective.len() {
        if effective[i].action != RuleAction::Permit {
            continue;
        }
        for j in (i + 1)..effective.len() {
            if effective[j].action != RuleAction::Deny {
                continue;
            }
            match pattern_subsumes(&effective[i].pattern, &effective[j].pattern) {
                Subsumption::Yes => {
                    let pp = effective[i].pattern.display();
                    let dp = effective[j].pattern.display();
                    let pl = effective[i].line;
                    let dl = effective[j].line;
                    let pl_s = pl.map_or_else(|| "declared".to_string(), |n| format!("line {n}"));
                    let dl_s = dl.map_or_else(|| "declared".to_string(), |n| format!("line {n}"));
                    return ChainEval {
                        chain_id,
                        source_kind,
                        chain_state: "disproven_subsumed",
                        def_path,
                        def_line,
                        rule_count: rc,
                        permit_index: Some(i as i64),
                        permit_pattern: Some(pp.clone()),
                        permit_line: pl,
                        deny_index: Some(j as i64),
                        deny_pattern: Some(dp.clone()),
                        deny_line: dl,
                        detail: Some(format!(
                            "{loc_label}: permit rule {i} ({pp}, {pl_s}) subsumes later deny rule {j} ({dp}, {dl_s})"
                        )),
                    };
                }
                Subsumption::Undecided => {
                    saw_undecided = true;
                }
                Subsumption::No => {}
            }
        }
    }

    // 2. Check terminal catch-all rule at the end of the chain.
    let coverage = effective.last().map_or(Subsumption::No, |r| terminal_coverage(&r.pattern));
    saw_undecided |= coverage == Subsumption::Undecided;
    if coverage == Subsumption::No {
        let last_desc = effective
            .last()
            .map_or_else(|| "empty rule list".to_string(), |r| r.pattern.display());
        return ChainEval {
            chain_id,
            source_kind,
            chain_state: "disproven_no_terminal",
            def_path,
            def_line,
            rule_count: rc,
            permit_index: None,
            permit_pattern: None,
            permit_line: None,
            deny_index: None,
            deny_pattern: None,
            deny_line: None,
            detail: Some(format!("{loc_label}: filter_chain lacks a catch-all terminal rule (ends at {last_desc})")),
        };
    }

    if saw_undecided {
        return ChainEval {
            chain_id,
            source_kind,
            chain_state: "unread_chain",
            def_path,
            def_line,
            rule_count: rc,
            permit_index: None,
            permit_pattern: None,
            permit_line: None,
            deny_index: None,
            deny_pattern: None,
            deny_line: None,
            detail: Some(format!("{loc_label}: pattern inclusion or terminal coverage is undecided")),
        };
    }

    ChainEval {
        chain_id,
        source_kind,
        chain_state: "holds",
        def_path,
        def_line,
        rule_count: rc,
        permit_index: None,
        permit_pattern: None,
        permit_line: None,
        deny_index: None,
        deny_pattern: None,
        deny_line: None,
        detail: None,
    }
}

/// Entrypoint for the `django_chain_opt` maker step.
pub fn make(given: &Handed) -> Returned {
    if super::kind_decl(given.kinds, CHAIN_SUMMARY_KIND).is_none() {
        return Ok(Vec::new());
    }
    let p = super::input(given)?;
    let facts = Facts::runtime(given).with_indexed_lookups();
    let roots = super::roots(p);
    let decl = super::declaration(p);

    let mut drafts = Vec::new();

    // --- PART A & SHARED MIDDLEWARE CENSUS (IDENT-10) ---
    let mw_census = analyze_middleware_and_chains(&facts, &roots, decl.as_deref())?;
    if mw_census.chain_items.is_empty() {
        drafts.push(Draft::known(
            CHAIN_ITEM_KIND,
            vec![
                ("chain_id", str_v("__none__")),
                ("source_kind", str_v("middleware")),
                ("chain_state", str_v("no_case")),
                ("def_path", Value::Null),
                ("def_line", Value::Null),
                ("rule_count", int(0)),
                ("permit_index", Value::Null),
                ("permit_pattern", Value::Null),
                ("permit_line", Value::Null),
                ("deny_index", Value::Null),
                ("deny_pattern", Value::Null),
                ("deny_line", Value::Null),
                ("detail", Value::Null),
            ],
        ));
    } else {
        for item in &mw_census.chain_items {
            drafts.push(Draft::known(
                CHAIN_ITEM_KIND,
                vec![
                    ("chain_id", str_v(&item.chain_id)),
                    ("source_kind", str_v(item.source_kind)),
                    ("chain_state", str_v(item.chain_state)),
                    ("def_path", item.def_path.as_deref().map_or(Value::Null, str_v)),
                    ("def_line", item.def_line.map_or(Value::Null, int)),
                    ("rule_count", int(item.rule_count)),
                    ("permit_index", item.permit_index.map_or(Value::Null, int)),
                    ("permit_pattern", item.permit_pattern.as_deref().map_or(Value::Null, str_v)),
                    ("permit_line", item.permit_line.map_or(Value::Null, int)),
                    ("deny_index", item.deny_index.map_or(Value::Null, int)),
                    ("deny_pattern", item.deny_pattern.as_deref().map_or(Value::Null, str_v)),
                    ("deny_line", item.deny_line.map_or(Value::Null, int)),
                    ("detail", item.detail.as_deref().map_or(Value::Null, str_v)),
                ],
            ));
        }
    }
    let summary = Draft::known(
        CHAIN_SUMMARY_KIND,
        vec![
            ("doc", str_v("filter_chain")),
            ("census_state", str_v(mw_census.summary_state)),
            ("chains_total", int(mw_census.chain_items.len() as i64)),
            ("disproven_count", int(mw_census.disproven_count)),
            ("unread_count", int(mw_census.unread_count)),
            ("detail", mw_census.detail.as_deref().map_or(Value::Null, str_v)),
        ],
    );
    if let Some((path, line)) = &mw_census.assumption {
        drafts.push(Draft::known(
            CHAIN_ASSUMPTION_KIND,
            vec![
                ("shape", str_v("external_chain_middleware")),
                ("path", str_v(path)),
                ("line", int(*line)),
                ("on_kind", str_v(CHAIN_SUMMARY_KIND)),
                ("on", Value::Str(super::draft_id(given.kinds, &summary)?)),
            ],
        ));
    }
    drafts.push(summary);

    // --- PART B: OPTIONAL-GUARD ROUTE CENSUS (IDENT-11) ---
    let opt_res = analyze_optional_routes(&facts, p, &roots, decl.as_deref(), &mw_census)?;
    if opt_res.items.is_empty() {
        drafts.push(Draft::known(
            OPT_ITEM_KIND,
            vec![
                ("item_id", str_v("__none__")),
                ("entry", str_v("__none__")),
                ("route", str_v("")),
                ("view_qualified", Value::Null),
                ("guard_state", str_v("no_case")),
                ("guard_form", str_v("unknown")),
                ("unlisted_methods", Value::Null),
                ("def_path", Value::Null),
                ("def_line", Value::Null),
                ("detail", Value::Null),
            ],
        ));
    } else {
        for item in &opt_res.items {
            drafts.push(Draft::known(
                OPT_ITEM_KIND,
                vec![
                    ("item_id", str_v(&item.item_id)),
                    ("entry", str_v(&item.entry)),
                    ("route", str_v(&item.route)),
                    ("view_qualified", item.view_qualified.as_deref().map_or(Value::Null, str_v)),
                    ("guard_state", str_v(item.guard_state)),
                    ("guard_form", str_v(item.guard_form)),
                    ("unlisted_methods", item.unlisted_methods.as_deref().map_or(Value::Null, str_v)),
                    ("def_path", item.def_path.as_deref().map_or(Value::Null, str_v)),
                    ("def_line", item.def_line.map_or(Value::Null, int)),
                    ("detail", item.detail.as_deref().map_or(Value::Null, str_v)),
                ],
            ));
        }
    }
    drafts.push(Draft::known(
        OPT_LISTING_KIND,
        vec![
            ("doc", str_v("opt_guard")),
            ("listing_state", str_v(opt_res.listing_state)),
            ("primary_library", str_v(opt_res.primary_library)),
            ("primary_release", opt_res.primary_release.as_deref().map_or(Value::Null, str_v)),
            ("entries_total", int(opt_res.entries_total)),
            ("optional_only_count", int(opt_res.optional_only_count)),
            ("disproven_count", int(opt_res.disproven_count)),
            ("unread_count", int(opt_res.unread_count)),
            ("detail", opt_res.detail.as_deref().map_or(Value::Null, str_v)),
        ],
    ));

    finish(given.kinds, drafts)
}

// ====================================================================================================
// PART A: MIDDLEWARE & DECLARED FILTER-CHAIN ANALYSIS
// ====================================================================================================

struct MiddlewareCensus {
    chain_items: Vec<ChainEval>,
    summary_state: &'static str,
    disproven_count: i64,
    unread_count: i64,
    detail: Option<String>,
    assumption: Option<(String, i64)>,
    /// Global middleware status for IDENT-11 (`Ok(())` when MIDDLEWARE is completely read, `Err(state)` otherwise).
    mw_clean_for_routes: Result<(), &'static str>,
    has_login_required_middleware: bool,
    has_optional_middleware: bool,
}

/// Anchor the single external class to its own string literal in the settings list.
/// A missing sibling of a local package is unread local code, not an external dependency.
fn external_chain_site<'a>(facts: &Facts<'a>, roots: &[String], binding: &'a Made, index: i64, class: &str)
    -> Result<Option<(String, i64)>, Stop> {
    let Some((package, _)) = class.split_once('.') else { return Ok(None) };
    if package == "django" || !class.split('.').all(|part| {
        let mut chars = part.chars();
        chars.next().is_some_and(|c| c == '_' || c.is_ascii_alphabetic())
            && chars.all(|c| c == '_' || c.is_ascii_alphanumeric())
    }) || repo_shadows_top_package(facts, roots, package)? {
        return Ok(None);
    }
    let Some(st) = super::binding_statement(facts, binding)? else { return Ok(None) };
    let Some(display) = super::value_literal(facts, st)? else { return Ok(None) };
    let Some(items) = super::display_items(facts, display)? else { return Ok(None) };
    let Some(&item) = usize::try_from(index).ok().and_then(|i| items.get(i)) else { return Ok(None) };
    if facts.s(item, "value_str")? != Some(class) {
        return Ok(None);
    }
    Ok(facts.s(item, "path")?.zip(facts.i(item, "line")?).map(|(p, l)| (p.to_string(), l)))
}

fn analyze_middleware_and_chains(
    facts: &Facts,
    roots: &[String],
    decl: Option<&[(String, Value)]>,
) -> Result<MiddlewareCensus, Stop> {
    let mut chain_items: Vec<ChainEval> = Vec::new();
    let mut decl_undecided = false;

    // 1. Check declared `refusals` (`chain_order_undecided`) and `guards` (`form == "filter_chain"`) in declaration.
    if let Some(d) = decl {
        if let Some(Value::Arr(refs)) = json::get(d, "refusals") {
            for r in refs {
                if let Value::Obj(m) = r {
                    if json::get(m, "class").and_then(Value::as_str) == Some("chain_order_undecided") {
                        decl_undecided = true;
                    }
                }
            }
        }
        if let Some(Value::Arr(gs)) = json::get(d, "guards") {
            for (idx, g) in gs.iter().enumerate() {
                let Value::Obj(gm) = g else { continue };
                if json::get(gm, "form").and_then(Value::as_str) != Some("filter_chain") {
                    continue;
                }
                let gid = json::get(gm, "id")
                    .or_else(|| json::get(gm, "name"))
                    .and_then(Value::as_str)
                    .map_or_else(|| format!("declared:{idx}"), |s| format!("declared:{s}"));
                let loc = json::get(gm, "locator").and_then(Value::as_str).map(str::to_string);
                if json::get(gm, "refusal").is_some_and(|v| !matches!(v, Value::Null)) {
                    chain_items.push(ChainEval {
                        chain_id: gid,
                        source_kind: "declared",
                        chain_state: "unread_chain",
                        def_path: loc,
                        def_line: None,
                        rule_count: 0,
                        permit_index: None,
                        permit_pattern: None,
                        permit_line: None,
                        deny_index: None,
                        deny_pattern: None,
                        deny_line: None,
                        detail: Some("declared filter_chain carries a refusal".to_string()),
                    });
                    continue;
                }
                match parse_declared_chain_rules(gm) {
                    Ok(rules) => {
                        chain_items.push(evaluate_chain_rules(gid, "declared", loc, None, &rules, false));
                    }
                    Err(why) => {
                        chain_items.push(ChainEval {
                            chain_id: gid,
                            source_kind: "declared",
                            chain_state: why,
                            def_path: loc,
                            def_line: None,
                            rule_count: 0,
                            permit_index: None,
                            permit_pattern: None,
                            permit_line: None,
                            deny_index: None,
                            deny_pattern: None,
                            deny_line: None,
                            detail: Some("declared filter_chain rules unread or non-literal".to_string()),
                        });
                    }
                }
            }
        }
    }

    // 2. Check Django settings and MIDDLEWARE binding.
    let django_shadowed = repo_shadows_top_package(facts, roots, "django")?;
    let mut gap_count = 0;
    let mut external_site = None;
    let mut mw_gap: Option<(&'static str, String)> = None;
    let mut has_login_required_mw = false;
    let mut has_optional_mw = false;

    if django_shadowed {
        mw_gap = Some(("import_not_modelled", "repository shadows django package".to_string()));
    } else {
        let ss_opt = facts.of(super::settings_state::KIND).first().copied();
        let settings_ok = match ss_opt {
            Some(ss) => facts.s(ss, "settings_read")? == Some("complete"),
            None => false,
        };
        if !settings_ok {
            mw_gap = Some(("settings_not_read", "Django settings module not completely read".to_string()));
        } else {
            let ss = ss_opt.ok_or(Stop)?;
            let smod = facts.s(ss, "settings_module")?.unwrap_or("");
            let mut mw_binding: Option<&Made> = None;
            for b in facts.of(super::settings_binding::KIND) {
                if facts.s(b, "settings_module")? == Some(smod) && facts.s(b, "name")? == Some("MIDDLEWARE") {
                    mw_binding = Some(*b);
                    break;
                }
            }
            let gk = super::gap_kind(facts.kinds)?;
            let mut mw_unread_gap = false;
            for g in facts.of(gk) {
                if facts.s(g, "construct")? == Some("django.settings_value_unread")
                    && facts.s(g, "withholds_name")? == Some("MIDDLEWARE")
                {
                    mw_unread_gap = true;
                }
            }
            match mw_binding {
                _ if mw_unread_gap => {
                    mw_gap = Some((
                        "middleware_not_read",
                        format!("MIDDLEWARE in {smod} is mutated, conditional, or unread"),
                    ));
                }
                None => {
                    mw_gap = Some((
                        "middleware_unbound",
                        format!("MIDDLEWARE is not bound in settings module {smod}"),
                    ));
                }
                Some(b) => {
                    let form = facts.s(b, "form")?.unwrap_or("");
                    if !matches!(form, "list" | "tuple") {
                        mw_gap = Some(("middleware_not_read", "MIDDLEWARE is not a list or tuple".to_string()));
                    } else {
                        let bid = facts.id(b)?;
                        let mut items: Vec<(i64, Option<&str>, Option<&str>)> = Vec::new();
                        for it in facts.of(super::settings_item::KIND) {
                            if facts.s(it, "binding")? == Some(bid.as_str()) {
                                let idx = facts.i(it, "index")?.unwrap_or(0);
                                items.push((idx, facts.s(it, "value_form")?, facts.s(it, "value_str")?));
                            }
                        }
                        items.sort_by_key(|(i, _, _)| *i);
                        for &(_idx, vf, vs) in &items {
                            if vf == Some("str") && vs == Some(LOGIN_REQUIRED_MW) {
                                has_login_required_mw = true;
                            }
                        }
                        for (idx, vf, vs) in items {
                            if vf != Some("str") {
                                gap_count += 1;
                                if mw_gap.is_none() {
                                    mw_gap = Some((
                                        "middleware_not_read",
                                        format!("MIDDLEWARE[{idx}] is not a string literal"),
                                    ));
                                }
                                continue;
                            }
                            let mw_cls = vs.unwrap_or("");
                            if STOCK_NON_CHAIN_MIDDLEWARE.contains(&mw_cls) || mw_cls == LOGIN_REQUIRED_MW {
                                continue;
                            }
                            match inspect_repo_middleware(facts, roots, idx, mw_cls, has_login_required_mw)? {
                                RepoMwKind::NonChain => {}
                                RepoMwKind::OptionalAuth => {
                                    has_optional_mw = true;
                                }
                                RepoMwKind::FilterChain(eval) => {
                                    chain_items.push(eval);
                                }
                                RepoMwKind::Gap(gword, gwhy) => {
                                    gap_count += 1;
                                    if gword == "middleware_not_stock" && gap_count == 1 {
                                        external_site = external_chain_site(facts, roots, b, idx, mw_cls)?;
                                    }
                                    if mw_gap.is_none() {
                                        mw_gap = Some((gword, gwhy));
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    if decl_undecided && mw_gap.is_none() {
        mw_gap = Some(("middleware_not_read", "chain_order_undecided in declaration".to_string()));
    }

    let mut disproven_count = 0i64;
    let mut unread_count = 0i64;
    let mut first_fail_detail: Option<String> = None;
    let mut first_unread_detail: Option<String> = None;
    for it in &chain_items {
        match it.chain_state {
            "disproven_subsumed" | "disproven_no_terminal" => {
                disproven_count += 1;
                if first_fail_detail.is_none() {
                    first_fail_detail = it.detail.clone();
                }
            }
            "unread_pattern" | "unread_chain" => {
                unread_count += 1;
                if first_unread_detail.is_none() {
                    first_unread_detail = it.detail.clone();
                }
            }
            _ => {}
        }
    }

    let assumption = if !decl_undecided && gap_count == 1 && disproven_count == 0 && unread_count == 0
        && chain_items.iter().any(|item| item.source_kind == "middleware" && item.chain_state == "holds") {
        external_site
    } else {
        None
    };
    // Node 13 (a) read-contradicts always takes precedence over missing-context gaps.
    let (summary_state, detail) = if disproven_count > 0 {
        ("fails", first_fail_detail)
    } else if assumption.is_some() {
        ("holds", mw_gap.as_ref().map(|(_, detail)| detail.clone()))
    } else if let Some((gw, gd)) = &mw_gap {
        (*gw, Some(gd.clone()))
    } else if unread_count > 0 {
        let st = if chain_items.iter().any(|c| c.chain_state == "unread_pattern") {
            "middleware_not_read"
        } else {
            "outside_form"
        };
        (st, first_unread_detail)
    } else if !chain_items.is_empty() {
        ("holds", None)
    } else {
        ("no_case", None)
    };

    let mw_clean_for_routes = if let Some((gw, _)) = mw_gap {
        Err(gw)
    } else {
        Ok(())
    };

    Ok(MiddlewareCensus {
        chain_items,
        summary_state,
        disproven_count,
        unread_count,
        detail,
        assumption,
        mw_clean_for_routes,
        has_login_required_middleware: has_login_required_mw,
        has_optional_middleware: has_optional_mw,
    })
}

fn parse_declared_chain_rules(gm: &[(String, Value)]) -> Result<Vec<ChainRule>, &'static str> {
    let Some(rules_val) = json::get(gm, "rules").or_else(|| json::get(gm, "chain")) else {
        return Err("unread_chain");
    };
    let Value::Arr(arr) = rules_val else {
        return Err("unread_chain");
    };
    let mut out = Vec::new();
    for item in arr {
        let Value::Obj(rm) = item else {
            return Err("unread_pattern");
        };
        if matches!(json::get(rm, "computed"), Some(Value::Bool(true))) {
            return Err("unread_pattern");
        }
        let act_str = json::get(rm, "action")
            .or_else(|| json::get(rm, "effect"))
            .or_else(|| json::get(rm, "decision"))
            .and_then(Value::as_str)
            .ok_or("unread_pattern")?;
        let action = match act_str {
            "permit" | "allow" | "public" | "exempt" => RuleAction::Permit,
            "deny" | "require_auth" | "authenticated" | "forbid" | "block" | "redirect_login" => RuleAction::Deny,
            _ => return Err("unread_pattern"),
        };
        let line = json::get(rm, "line").and_then(|v| match v {
            Value::Int(s) => s.parse::<i64>().ok(),
            _ => None,
        });
        let match_kind = json::get(rm, "match").or_else(|| json::get(rm, "kind")).and_then(Value::as_str);
        let pat_str = json::get(rm, "pattern").and_then(Value::as_str).ok_or("unread_pattern")?;
        if pat_str.is_empty() {
            return Err("unread_pattern");
        }
        let pattern = match match_kind {
            Some("exact") => ChainPattern::Exact(pat_str.to_string()),
            Some("prefix") => ChainPattern::Prefix(pat_str.to_string()),
            Some("startswith") => ChainPattern::RawPrefix(pat_str.to_string()),
            Some("glob") => ChainPattern::Glob(pat_str.to_string()),
            Some("regex") => ChainPattern::Regex(pat_str.to_string()),
            Some("default" | "all" | "any") => ChainPattern::Unconditional,
            None => {
                if pat_str.contains('*') || pat_str.contains('?') {
                    ChainPattern::Glob(pat_str.to_string())
                } else {
                    ChainPattern::Exact(pat_str.to_string())
                }
            }
            Some(_) => return Err("unread_pattern"),
        };
        out.push(ChainRule { action, pattern, line });
    }
    Ok(out)
}

enum RepoMwKind {
    NonChain,
    OptionalAuth,
    FilterChain(ChainEval),
    Gap(&'static str, String),
}

enum CleanFile {
    NotRead,
    StarOrDynamic,
    Clean(String),
}

fn check_repo_file_clean(facts: &Facts, path: &str) -> Result<CleanFile, Stop> {
    if !super::file_read(facts, path)? {
        return Ok(CleanFile::NotRead);
    }
    let scope = module_scope(facts, path)?.ok_or(Stop)?;
    for imp in facts.of("syn.import") {
        if facts.s(imp, "path")? == Some(path)
            && facts.s(imp, "scope")? == Some(scope.as_str())
            && facts.s(imp, "form")? == Some("star")
        {
            return Ok(CleanFile::StarOrDynamic);
        }
    }
    if super::namespace_written(facts, path, &scope)? {
        return Ok(CleanFile::StarOrDynamic);
    }
    Ok(CleanFile::Clean(scope))
}

fn inspect_repo_middleware(
    facts: &Facts,
    roots: &[String],
    mw_index: i64,
    mw_dotted: &str,
    has_login_required_mw: bool,
) -> Result<RepoMwKind, Stop> {
    let Some((mod_name, cls_name)) = mw_dotted.rsplit_once('.') else {
        return Ok(RepoMwKind::Gap(
            "middleware_not_read",
            format!("invalid middleware path {mw_dotted}"),
        ));
    };

    let mut matches: Vec<&str> = Vec::new();
    for m in facts.of("pysyn.module_name") {
        if facts.s(m, "module")? == Some(mod_name) {
            if let Some(p) = facts.s(m, "path")? {
                if roots.is_empty() || super::under_root(roots, p) || find_file_outcome(facts, p)?.is_some() {
                    matches.push(p);
                }
            }
        }
    }
    if matches.is_empty() {
        return Ok(RepoMwKind::Gap(
            "middleware_not_stock",
            format!("external or unread middleware {mw_dotted}"),
        ));
    }
    if matches.len() > 1 {
        return Ok(RepoMwKind::Gap(
            "import_not_modelled",
            format!("ambiguous module for middleware {mw_dotted}"),
        ));
    }
    let path = matches[0];
    let mscope = match check_repo_file_clean(facts, path)? {
        CleanFile::NotRead => {
            return Ok(RepoMwKind::Gap(
                "file_not_read",
                format!("middleware file {path} was not accepted"),
            ));
        }
        CleanFile::StarOrDynamic => {
            return Ok(RepoMwKind::Gap(
                "import_not_modelled",
                format!("middleware file {path} has star-import or dynamic namespace write"),
            ));
        }
        CleanFile::Clean(s) => s,
    };

    if bound_once(facts, path, &mscope, cls_name)?.is_none() {
        return Ok(RepoMwKind::Gap(
            "middleware_not_read",
            format!("middleware class {cls_name} not uniquely bound in {path}"),
        ));
    }
    let Some(cls_def) = find_def_in_scope(facts, path, &mscope, cls_name, "class")? else {
        return Ok(RepoMwKind::Gap(
            "middleware_not_read",
            format!("middleware {cls_name} in {path} is not a class definition"),
        ));
    };

    let cls_scope = facts.s(cls_def, "opens")?.ok_or(Stop)?;
    let cls_line = facts.i(cls_def, "line")?;
    let chain_id = format!("middleware:{mw_index}:{mw_dotted}");

    // 1. Check class attributes for explicit `(action, pattern)` `RULES` / `FILTER_CHAIN` / `PATH_RULES` table.
    for attr_name in ["RULES", "FILTER_CHAIN", "PATH_RULES"] {
        if has_binding_in_scope(facts, path, cls_scope, attr_name)? {
            return analyze_table_driven_middleware(facts, path, cls_scope, cls_line, chain_id, attr_name);
        }
    }

    // 2. Check exemption list (`EXEMPT_PATHS` / `EXEMPT_URLS` / `PUBLIC_PATHS` / `IGNORE_URL`) combined with
    // `LoginRequiredMiddleware` or an in-method auth denial.
    for ex_attr in ["EXEMPT_PATHS", "EXEMPT_URLS", "PUBLIC_PATHS", "IGNORE_URL"] {
        if has_binding_in_scope(facts, path, cls_scope, ex_attr)? {
            return analyze_exempt_list_middleware(
                facts,
                path,
                cls_scope,
                cls_line,
                chain_id,
                ex_attr,
                has_login_required_mw,
            );
        }
    }

    // 3. Check hook methods (`process_request`, `process_view`, `__call__`).
    let mut hook_methods: Vec<(&str, &Made)> = Vec::new();
    for mname in ["process_request", "process_view", "__call__"] {
        if let Some(mdef) = find_def_in_scope(facts, path, cls_scope, mname, "function")? {
            hook_methods.push((mname, mdef));
        }
    }
    if hook_methods.is_empty() {
        return Ok(RepoMwKind::NonChain);
    }

    for &(mname, mdef) in &hook_methods {
        let touches_path = body_mentions_request_path(facts, path, mdef)?;
        let has_denial = body_has_auth_denial_or_redirect(facts, path, &mscope, mdef)?;
        let touches_auth = body_mentions_auth_or_headers(facts, path, mdef)?;

        if touches_path && (has_denial || touches_auth || has_login_required_mw) {
            return analyze_if_chain_middleware(
                facts,
                path,
                &mscope,
                mname,
                mdef,
                cls_line,
                chain_id,
                has_login_required_mw,
            );
        }
        if !touches_path && touches_auth && !has_denial && mname == "__call__" {
            if wrapper_unconditionally_forwards_to_get_response(facts, path, mdef)? {
                return Ok(RepoMwKind::OptionalAuth);
            }
        }
    }

    Ok(RepoMwKind::NonChain)
}

fn analyze_exempt_list_middleware(
    facts: &Facts,
    path: &str,
    cls_scope: &str,
    cls_line: Option<i64>,
    chain_id: String,
    attr_name: &str,
    has_login_required_mw: bool,
) -> Result<RepoMwKind, Stop> {
    let mscope = module_scope(facts, path)?.ok_or(Stop)?;
    let Some(b) = bound_once(facts, path, cls_scope, attr_name)? else {
        return Ok(RepoMwKind::FilterChain(unread_chain_eval(
            chain_id,
            path,
            cls_line,
            "unread_pattern",
            format!("{attr_name} bound multiple times"),
        )));
    };
    let Some(st_id) = facts.s(b, "statement")? else {
        return Ok(RepoMwKind::FilterChain(unread_chain_eval(
            chain_id,
            path,
            cls_line,
            "unread_pattern",
            format!("{attr_name} has no statement"),
        )));
    };
    let Some(st) = facts.by_id("syn.statement", st_id)? else {
        return Ok(RepoMwKind::FilterChain(unread_chain_eval(
            chain_id,
            path,
            cls_line,
            "unread_pattern",
            format!("{attr_name} statement not found"),
        )));
    };
    let snode = facts.i(st, "node")?.ok_or(Stop)?;
    let snid = node_fact_id(facts, path, snode)?;
    let Some(val_node) = child_node_by_role(facts, path, &snid, "value")? else {
        return Ok(RepoMwKind::FilterChain(unread_chain_eval(
            chain_id,
            path,
            cls_line,
            "unread_pattern",
            format!("{attr_name} value expression unread"),
        )));
    };
    let Some(outer_lit) = facts.one_at("syn.literal", path, val_node)? else {
        return Ok(RepoMwKind::FilterChain(unread_chain_eval(
            chain_id,
            path,
            cls_line,
            "unread_pattern",
            format!("{attr_name} is not a literal list or tuple"),
        )));
    };
    if !matches!(facts.s(outer_lit, "literal_type")?, Some("list" | "tuple"))
        || facts.b(outer_lit, "has_spread")? == Some(true)
        || facts.b(outer_lit, "all_items_literal")? != Some(true)
    {
        return Ok(RepoMwKind::FilterChain(unread_chain_eval(
            chain_id,
            path,
            cls_line,
            "unread_pattern",
            format!("{attr_name} contains non-literal or spread elements"),
        )));
    }
    let outer_id = facts.id(outer_lit)?;
    let elems = literal_children(facts, path, &outer_id)?;
    let mut rules: Vec<ChainRule> = Vec::new();
    for el in elems {
        let el_line = facts.i(el, "line")?;
        let Some(pat_str) = facts.s(el, "value_str")? else {
            return Ok(RepoMwKind::FilterChain(unread_chain_eval(
                chain_id,
                path,
                el_line.or(cls_line),
                "unread_pattern",
                format!("{attr_name} item is not a literal string"),
            )));
        };
        let pattern = if pat_str.contains('*') || pat_str.contains('?') {
            ChainPattern::Glob(pat_str.to_string())
        } else if pat_str.ends_with('/') && pat_str != "/" {
            ChainPattern::RawPrefix(pat_str.to_string())
        } else {
            ChainPattern::Exact(pat_str.to_string())
        };
        rules.push(ChainRule {
            action: RuleAction::Permit,
            pattern,
            line: el_line,
        });
    }

    let mut method_denies = has_login_required_mw;
    let mut attr_referenced = false;
    for mname in ["process_request", "process_view", "__call__"] {
        if let Some(mdef) = find_def_in_scope(facts, path, cls_scope, mname, "function")? {
            if body_mentions_attr(facts, path, mdef, attr_name)? {
                attr_referenced = true;
            }
            if body_has_auth_denial_or_redirect(facts, path, &mscope, mdef)? {
                method_denies = true;
            }
        }
    }
    if !attr_referenced {
        return Ok(RepoMwKind::FilterChain(unread_chain_eval(
            chain_id,
            path,
            cls_line,
            "unread_chain",
            format!("{attr_name} is unreferenced in middleware hook methods"),
        )));
    }

    Ok(RepoMwKind::FilterChain(evaluate_chain_rules(
        chain_id,
        "middleware",
        Some(path.to_string()),
        cls_line,
        &rules,
        method_denies,
    )))
}

fn analyze_table_driven_middleware(
    facts: &Facts,
    path: &str,
    cls_scope: &str,
    cls_line: Option<i64>,
    chain_id: String,
    attr_name: &str,
) -> Result<RepoMwKind, Stop> {
    let mscope = module_scope(facts, path)?.ok_or(Stop)?;
    let Some(b) = bound_once(facts, path, cls_scope, attr_name)? else {
        return Ok(RepoMwKind::FilterChain(unread_chain_eval(
            chain_id,
            path,
            cls_line,
            "unread_pattern",
            format!("{attr_name} bound multiple times"),
        )));
    };
    let Some(st_id) = facts.s(b, "statement")? else {
        return Ok(RepoMwKind::FilterChain(unread_chain_eval(
            chain_id,
            path,
            cls_line,
            "unread_pattern",
            format!("{attr_name} has no statement"),
        )));
    };
    let Some(st) = facts.by_id("syn.statement", st_id)? else {
        return Ok(RepoMwKind::FilterChain(unread_chain_eval(
            chain_id,
            path,
            cls_line,
            "unread_pattern",
            format!("{attr_name} statement not found"),
        )));
    };
    let snode = facts.i(st, "node")?.ok_or(Stop)?;
    let snid = node_fact_id(facts, path, snode)?;
    let Some(val_node) = child_node_by_role(facts, path, &snid, "value")? else {
        return Ok(RepoMwKind::FilterChain(unread_chain_eval(
            chain_id,
            path,
            cls_line,
            "unread_pattern",
            format!("{attr_name} value expression unread"),
        )));
    };
    let Some(outer_lit) = facts.one_at("syn.literal", path, val_node)? else {
        return Ok(RepoMwKind::FilterChain(unread_chain_eval(
            chain_id,
            path,
            cls_line,
            "unread_pattern",
            format!("{attr_name} is not a literal list or tuple"),
        )));
    };
    if !matches!(facts.s(outer_lit, "literal_type")?, Some("list" | "tuple"))
        || facts.b(outer_lit, "has_spread")? == Some(true)
        || facts.b(outer_lit, "all_items_literal")? != Some(true)
    {
        return Ok(RepoMwKind::FilterChain(unread_chain_eval(
            chain_id,
            path,
            cls_line,
            "unread_pattern",
            format!("{attr_name} contains non-literal or spread elements"),
        )));
    }

    let outer_id = facts.id(outer_lit)?;
    let elems = literal_children(facts, path, &outer_id)?;
    let mut rules: Vec<ChainRule> = Vec::new();
    for el in elems {
        let el_line = facts.i(el, "line")?;
        if !matches!(facts.s(el, "literal_type")?, Some("tuple" | "list"))
            || facts.b(el, "all_items_literal")? != Some(true)
        {
            return Ok(RepoMwKind::FilterChain(unread_chain_eval(
                chain_id,
                path,
                el_line.or(cls_line),
                "unread_pattern",
                "filter rule entry is not a literal tuple".to_string(),
            )));
        }
        let el_id = facts.id(el)?;
        let parts = literal_children(facts, path, &el_id)?;
        let (act_s, kind_opt, pat_s) = match parts.as_slice() {
            [p0, p1] => (facts.s(p0, "value_str")?, None, facts.s(p1, "value_str")?),
            [p0, p1, p2] => (
                facts.s(p0, "value_str")?,
                facts.s(p1, "value_str")?,
                facts.s(p2, "value_str")?,
            ),
            _ => {
                return Ok(RepoMwKind::FilterChain(unread_chain_eval(
                    chain_id,
                    path,
                    el_line.or(cls_line),
                    "unread_pattern",
                    "filter rule tuple must have 2 or 3 string elements".to_string(),
                )));
            }
        };
        let (Some(act_str), Some(pat_str)) = (act_s, pat_s) else {
            return Ok(RepoMwKind::FilterChain(unread_chain_eval(
                chain_id,
                path,
                el_line.or(cls_line),
                "unread_pattern",
                "filter rule action or pattern is not a literal string".to_string(),
            )));
        };
        let action = match act_str {
            "permit" | "allow" | "public" | "exempt" => RuleAction::Permit,
            "deny" | "require_auth" | "authenticated" | "forbid" | "block" => RuleAction::Deny,
            _ => {
                return Ok(RepoMwKind::FilterChain(unread_chain_eval(
                    chain_id,
                    path,
                    el_line.or(cls_line),
                    "unread_pattern",
                    format!("unrecognized rule action {act_str}"),
                )));
            }
        };
        let pattern = match kind_opt {
            Some("exact") => ChainPattern::Exact(pat_str.to_string()),
            Some("prefix") => ChainPattern::Prefix(pat_str.to_string()),
            Some("startswith") => ChainPattern::RawPrefix(pat_str.to_string()),
            Some("glob") => ChainPattern::Glob(pat_str.to_string()),
            Some("regex") => ChainPattern::Regex(pat_str.to_string()),
            None => {
                if pat_str.contains('*') || pat_str.contains('?') {
                    ChainPattern::Glob(pat_str.to_string())
                } else {
                    ChainPattern::Exact(pat_str.to_string())
                }
            }
            Some(_) => {
                return Ok(RepoMwKind::FilterChain(unread_chain_eval(
                    chain_id,
                    path,
                    el_line.or(cls_line),
                    "unread_pattern",
                    "unrecognized match kind in rule tuple".to_string(),
                )));
            }
        };
        rules.push(ChainRule {
            action,
            pattern,
            line: el_line,
        });
    }

    // Foundation 1 Law 1: verify an active hook method actually reads the rule table (never credit dead class attributes).
    let mut active_hook: Option<(&str, &Made)> = None;
    for mname in ["__call__", "process_request", "process_view"] {
        if let Some(mdef) = find_def_in_scope(facts, path, cls_scope, mname, "function")? {
            if body_mentions_attr(facts, path, mdef, attr_name)? {
                active_hook = Some((mname, mdef));
                break;
            }
        }
    }
    let Some((hook_name, hook_def)) = active_hook else {
        return Ok(RepoMwKind::FilterChain(unread_chain_eval(
            chain_id,
            path,
            cls_line,
            "unread_chain",
            format!("{attr_name} is dead or unreferenced in middleware hook methods"),
        )));
    };

    let has_for = def_has_stmt_class(facts, path, hook_def, "For")?;
    let has_denial = body_has_auth_denial_or_redirect(facts, path, &mscope, hook_def)?;
    let table_has_deny = rules.iter().any(|r| r.action == RuleAction::Deny);
    if !has_for || (table_has_deny && !has_denial) {
        return Ok(RepoMwKind::FilterChain(unread_chain_eval(
            chain_id,
            path,
            cls_line,
            "unread_chain",
            format!("{attr_name} is not enforced by a loop with denial in {hook_name}"),
        )));
    }

    let mut post_loop_denies = false;
    let stmts = def_body_statements(facts, &facts.id(hook_def)?)?;
    if let Some(&last_st) = stmts.last() {
        let lcls = facts.s(last_st, "statement_class")?.unwrap_or("");
        if stmt_is_unconditional_denial(facts, path, &mscope, last_st)? {
            post_loop_denies = true;
        } else if lcls == "Return" && !branch_returns_permit(facts, path, hook_name, &[last_st])? {
            return Ok(RepoMwKind::FilterChain(unread_chain_eval(
                chain_id,
                path,
                facts.i(last_st, "line")?.or(cls_line),
                "unread_chain",
                "trailing return in table-driven middleware is neither permit nor recognized denial".to_string(),
            )));
        }
    }

    Ok(RepoMwKind::FilterChain(evaluate_chain_rules(
        chain_id,
        "middleware",
        Some(path.to_string()),
        cls_line,
        &rules,
        post_loop_denies,
    )))
}

fn collect_if_stmt_rules<'a>(
    facts: &Facts<'a>,
    path: &str,
    mscope: &str,
    method_name: &str,
    if_st: &'a Made,
    rules: &mut Vec<ChainRule>,
) -> Result<Result<(), (&'static str, String, Option<i64>)>, Stop> {
    let sline = facts.i(if_st, "line")?;
    let snode = facts.i(if_st, "node")?.ok_or(Stop)?;
    let snid = node_fact_id(facts, path, snode)?;
    let Some(test_node) = child_node_by_role(facts, path, &snid, "test")? else {
        return Ok(Err(("unread_pattern", "if-statement test unread".to_string(), sline)));
    };
    let sid = facts.id(if_st)?;
    let body = stmt_children(facts, &sid, "body")?;
    let orelse = stmt_children(facts, &sid, "orelse")?;

    if is_not_authenticated_test(facts, path, test_node)? && orelse.is_empty() {
        if branch_returns_denial(facts, path, mscope, &body)? {
            rules.push(ChainRule {
                action: RuleAction::Deny,
                pattern: ChainPattern::Unconditional,
                line: sline,
            });
            return Ok(Ok(()));
        }
    }

    let Some(pats) = extract_path_condition_patterns(facts, path, test_node)? else {
        return Ok(Err((
            "unread_pattern",
            "dynamic or unsupported path condition in middleware".to_string(),
            sline,
        )));
    };
    let Some(act) = classify_mw_branch_action(facts, path, mscope, method_name, &body)? else {
        return Ok(Err((
            "unread_chain",
            "middleware branch neither clearly permits nor denies".to_string(),
            sline,
        )));
    };
    for pat in pats {
        rules.push(ChainRule {
            action: act,
            pattern: pat,
            line: sline,
        });
    }

    if !orelse.is_empty() {
        if let [elif_st] = orelse.as_slice() {
            if facts.s(elif_st, "statement_class")? == Some("If") {
                return collect_if_stmt_rules(facts, path, mscope, method_name, elif_st, rules);
            }
        }
        let eline = orelse.first().and_then(|s| facts.i(s, "line").ok().flatten()).or(sline);
        if let Some(else_act) = classify_mw_branch_action(facts, path, mscope, method_name, &orelse)? {
            rules.push(ChainRule {
                action: else_act,
                pattern: ChainPattern::Unconditional,
                line: eline,
            });
        } else {
            return Ok(Err(("unread_chain", "middleware else-branch unread".to_string(), eline)));
        }
    }
    Ok(Ok(()))
}

fn analyze_if_chain_middleware<'a>(
    facts: &Facts<'a>,
    path: &str,
    mscope: &str,
    method_name: &str,
    mdef: &'a Made,
    cls_line: Option<i64>,
    chain_id: String,
    has_login_required_mw: bool,
) -> Result<RepoMwKind, Stop> {
    let mid = facts.id(mdef)?;
    let stmts = def_body_statements(facts, &mid)?;
    let mut idx = 0;
    if stmts
        .get(idx)
        .is_some_and(|s| is_docstring_stmt(facts, path, s).unwrap_or(false))
    {
        idx += 1;
    }

    let mut rules: Vec<ChainRule> = Vec::new();
    let implicit_terminal_deny = has_login_required_mw;

    while idx < stmts.len() {
        let st = stmts[idx];
        let scls = facts.s(st, "statement_class")?.unwrap_or("");
        let sline = facts.i(st, "line")?;
        if scls == "If" {
            if let Err((est, ewhy, eline)) = collect_if_stmt_rules(facts, path, mscope, method_name, st, &mut rules)? {
                return Ok(RepoMwKind::FilterChain(unread_chain_eval(
                    chain_id,
                    path,
                    eline.or(cls_line),
                    est,
                    ewhy,
                )));
            }
            idx += 1;
            continue;
        }

        if scls == "Return" {
            if stmt_is_unconditional_denial(facts, path, mscope, st)? {
                rules.push(ChainRule {
                    action: RuleAction::Deny,
                    pattern: ChainPattern::Unconditional,
                    line: sline,
                });
                break;
            }
            if branch_returns_permit(facts, path, method_name, &[st])? {
                break;
            }
            return Ok(RepoMwKind::FilterChain(unread_chain_eval(
                chain_id,
                path,
                sline.or(cls_line),
                "unread_chain",
                "trailing return in filter-chain middleware is neither permit nor recognized denial".to_string(),
            )));
        }

        return Ok(RepoMwKind::FilterChain(unread_chain_eval(
            chain_id,
            path,
            sline.or(cls_line),
            "unread_chain",
            format!("unsupported statement {scls} in filter-chain middleware"),
        )));
    }

    Ok(RepoMwKind::FilterChain(evaluate_chain_rules(
        chain_id,
        "middleware",
        Some(path.to_string()),
        cls_line,
        &rules,
        implicit_terminal_deny,
    )))
}

fn unread_chain_eval(
    chain_id: String,
    path: &str,
    line: Option<i64>,
    state: &'static str,
    why: String,
) -> ChainEval {
    ChainEval {
        chain_id,
        source_kind: "middleware",
        chain_state: state,
        def_path: Some(path.to_string()),
        def_line: line,
        rule_count: 0,
        permit_index: None,
        permit_pattern: None,
        permit_line: None,
        deny_index: None,
        deny_pattern: None,
        deny_line: None,
        detail: Some(format!("{path}: {why}")),
    }
}

fn extract_path_condition_patterns(
    facts: &Facts,
    path: &str,
    test_node: i64,
) -> Result<Option<Vec<ChainPattern>>, Stop> {
    // 1. `request.path.startswith('/foo/')`, `fnmatch.fnmatch(request.path, '/foo/*')`, `re.match('^/foo', request.path)`
    if let Some(call) = facts.one_at("syn.call", path, test_node)? {
        let dotted = facts.s(call, "dotted")?.unwrap_or("");
        let last = facts.s(call, "last")?.unwrap_or("");
        let args = call_args(facts, call)?;
        if (dotted.ends_with(".path.startswith") || dotted.ends_with(".path_info.startswith")) && args.len() == 1 {
            if let Some(a0) = positional_arg(facts, &args, 0)? {
                if let Some(anode) = arg_value_node(facts, a0)? {
                    if let Some(s) = str_literal_at(facts, path, anode)? {
                        return Ok(Some(vec![ChainPattern::RawPrefix(s)]));
                    }
                    if let Some(lit) = facts.one_at("syn.literal", path, anode)? {
                        if facts.s(lit, "literal_type")? == Some("tuple") {
                            let lid = facts.id(lit)?;
                            let mut out = Vec::new();
                            for item in literal_children(facts, path, &lid)? {
                                let Some(s) = facts.s(item, "value_str")? else { return Ok(None) };
                                out.push(ChainPattern::RawPrefix(s.to_string()));
                            }
                            if !out.is_empty() {
                                return Ok(Some(out));
                            }
                        }
                    }
                }
            }
            return Ok(None);
        }
        if last == "fnmatch" && args.len() == 2 {
            if let Some(a1) = positional_arg(facts, &args, 1)? {
                if let Some(anode) = arg_value_node(facts, a1)? {
                    if let Some(s) = str_literal_at(facts, path, anode)? {
                        return Ok(Some(vec![ChainPattern::Glob(s)]));
                    }
                }
            }
            return Ok(None);
        }
        if matches!(last, "match" | "fullmatch") && args.len() >= 2 {
            if let Some(a0) = positional_arg(facts, &args, 0)? {
                if let Some(anode) = arg_value_node(facts, a0)? {
                    if let Some(s) = str_literal_at(facts, path, anode)? {
                        let pat = if last == "fullmatch" && !s.ends_with('$') {
                            format!("^{s}$")
                        } else {
                            s
                        };
                        return Ok(Some(vec![ChainPattern::Regex(pat)]));
                    }
                }
            }
            return Ok(None);
        }
    }

    // 2. `request.path == '/foo'` or `request.path in ('/foo', '/bar')`
    if let Some(cmp) = facts.one_at("pysyn.comparison", path, test_node)? {
        if facts.s(cmp, "test_form")? == Some("compare") && facts.i(cmp, "operators")? == Some(1) {
            let op = facts.s(cmp, "first_operator")?;
            if let (Some(lid), Some(rid)) = (facts.s(cmp, "left")?, facts.s(cmp, "right")?) {
                if let (Some((_, ln)), Some((_, rn))) = (resolve_node_id(facts, lid)?, resolve_node_id(facts, rid)?) {
                    if op == Some("Eq") {
                        if is_request_path_ref(facts, path, ln)? {
                            if let Some(s) = str_literal_at(facts, path, rn)? {
                                return Ok(Some(vec![ChainPattern::Exact(s)]));
                            }
                        }
                        if is_request_path_ref(facts, path, rn)? {
                            if let Some(s) = str_literal_at(facts, path, ln)? {
                                return Ok(Some(vec![ChainPattern::Exact(s)]));
                            }
                        }
                    } else if op == Some("In") && is_request_path_ref(facts, path, ln)? {
                        if let Some(lit) = facts.one_at("syn.literal", path, rn)? {
                            if matches!(facts.s(lit, "literal_type")?, Some("list" | "tuple" | "set"))
                                && facts.b(lit, "has_spread")? != Some(true)
                                && facts.b(lit, "all_items_literal")? == Some(true)
                            {
                                let cid = facts.id(lit)?;
                                let mut out = Vec::new();
                                for item in literal_children(facts, path, &cid)? {
                                    let Some(s) = facts.s(item, "value_str")? else { return Ok(None) };
                                    out.push(ChainPattern::Exact(s.to_string()));
                                }
                                if !out.is_empty() {
                                    return Ok(Some(out));
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    Ok(None)
}

fn classify_mw_branch_action<'a>(
    facts: &Facts<'a>,
    path: &str,
    mscope: &str,
    method_name: &str,
    stmts: &[&'a Made],
) -> Result<Option<RuleAction>, Stop> {
    if branch_returns_permit(facts, path, method_name, stmts)? {
        return Ok(Some(RuleAction::Permit));
    }
    if branch_returns_denial(facts, path, mscope, stmts)? {
        return Ok(Some(RuleAction::Deny));
    }
    if let [first] = stmts {
        if facts.s(first, "statement_class")? == Some("If") {
            let snode = facts.i(first, "node")?.ok_or(Stop)?;
            let snid = node_fact_id(facts, path, snode)?;
            if let Some(tn) = child_node_by_role(facts, path, &snid, "test")? {
                let sid = facts.id(first)?;
                let inner_body = stmt_children(facts, &sid, "body")?;
                if is_not_authenticated_test(facts, path, tn)? && branch_returns_denial(facts, path, mscope, &inner_body)? {
                    return Ok(Some(RuleAction::Deny));
                }
            }
        }
    }
    Ok(None)
}

fn branch_returns_permit<'a>(facts: &Facts<'a>, path: &str, method_name: &str, stmts: &[&'a Made]) -> Result<bool, Stop> {
    let [st] = stmts else { return Ok(false) };
    if facts.s(st, "statement_class")? != Some("Return") {
        return Ok(false);
    }
    let snode = facts.i(st, "node")?.ok_or(Stop)?;
    let snid = node_fact_id(facts, path, snode)?;
    let vn_opt = child_node_by_role(facts, path, &snid, "value")?;
    if method_name == "__call__" {
        let Some(vn) = vn_opt else { return Ok(false) };
        let Some(call) = facts.one_at("syn.call", path, vn)? else { return Ok(false) };
        Ok(facts.s(call, "last")? == Some("get_response"))
    } else {
        // `process_request` / `process_view` permits by bare `return` or `return None`
        match vn_opt {
            None => Ok(true),
            Some(vn) => Ok(facts
                .one_at("syn.literal", path, vn)?
                .is_some_and(|l| facts.s(l, "literal_type").ok().flatten() == Some("none"))),
        }
    }
}

/// Foundation 1 Law 1: a denial branch must consist solely of one pure unconditional denial statement
/// with zero preceding side-effect statements or conditional returns.
fn branch_returns_denial<'a>(facts: &Facts<'a>, path: &str, mscope: &str, stmts: &[&'a Made]) -> Result<bool, Stop> {
    let [only_st] = stmts else { return Ok(false) };
    stmt_is_unconditional_denial(facts, path, mscope, only_st)
}

fn stmt_is_unconditional_denial<'a>(facts: &Facts<'a>, path: &str, mscope: &str, st: &'a Made) -> Result<bool, Stop> {
    let scls = facts.s(st, "statement_class")?.unwrap_or("");
    let snode = facts.i(st, "node")?.ok_or(Stop)?;
    let snid = node_fact_id(facts, path, snode)?;
    if scls == "Raise" {
        let Some(en) = child_node_by_role(facts, path, &snid, "exc")? else {
            return Ok(false);
        };
        let dotted_opt = if let Some(c) = facts.one_at("syn.call", path, en)? {
            facts.s(c, "dotted")?
        } else if let Some(r) = facts.one_at("syn.reference", path, en)? {
            facts.s(r, "dotted")?
        } else {
            None
        };
        let Some(dotted) = dotted_opt else { return Ok(false) };
        if let Some((om, on)) = resolve_import_origin(facts, path, mscope, dotted)? {
            if (om == "django.core.exceptions" && on == "PermissionDenied")
                || (om == "django.http" && on == "Http404")
                || (om.starts_with("rest_framework.exceptions")
                    && matches!(on.as_str(), "NotAuthenticated" | "AuthenticationFailed" | "PermissionDenied"))
            {
                return Ok(true);
            }
        }
        return Ok(false);
    }
    if scls != "Return" {
        return Ok(false);
    }
    let Some(vn) = child_node_by_role(facts, path, &snid, "value")? else {
        return Ok(false);
    };
    let Some(call) = facts.one_at("syn.call", path, vn)? else {
        return Ok(false);
    };
    let dotted = facts.s(call, "dotted")?.unwrap_or("");
    if dotted == "self.handle_no_permission" {
        return Ok(true);
    }
    let Some((om, on)) = resolve_import_origin(facts, path, mscope, dotted)? else {
        return Ok(false);
    };
    if (om.starts_with("django.http")
        && matches!(
            on.as_str(),
            "HttpResponseForbidden" | "HttpResponseRedirect" | "HttpResponsePermanentRedirect"
        ))
        || (om == "django.shortcuts" && on == "redirect")
        || (om == "django.contrib.auth.views" && on == "redirect_to_login")
    {
        return Ok(true);
    }
    if (om.starts_with("django.http") && matches!(on.as_str(), "HttpResponse" | "JsonResponse"))
        || (om.starts_with("rest_framework.response") && on == "Response")
    {
        let args = call_args(facts, call)?;
        if let Some(st_arg) = keyword_arg(facts, &args, "status")? {
            if let Some(anode) = arg_value_node(facts, st_arg)? {
                if let Some(code) = int_literal_at(facts, path, anode)? {
                    return Ok(matches!(code, 401 | 403 | 301 | 302 | 303 | 307 | 308));
                }
            }
        }
    }
    Ok(false)
}

// ====================================================================================================
// PART B: OPTIONAL-GUARD ROUTE LISTING ANALYSIS (IDENT-11)
// ====================================================================================================

struct OptItemOut {
    item_id: String,
    entry: String,
    route: String,
    view_qualified: Option<String>,
    guard_state: &'static str,
    guard_form: &'static str,
    unlisted_methods: Option<String>,
    def_path: Option<String>,
    def_line: Option<i64>,
    detail: Option<String>,
}

struct OptRoutesOut {
    items: Vec<OptItemOut>,
    listing_state: &'static str,
    primary_library: &'static str,
    primary_release: Option<String>,
    entries_total: i64,
    optional_only_count: i64,
    disproven_count: i64,
    unread_count: i64,
    detail: Option<String>,
}

#[derive(Clone, Debug)]
enum GuardEffect {
    Transparent,
    Mandatory,
    Optional(&'static str),
    /// Optional on `SAFE_METHODS` (`GET`, `HEAD`, `OPTIONS`), mandatory on unsafe methods.
    SafeMethodOptional(&'static str),
    LoginNotRequired,
    Unread(&'static str),
}

struct RouteAccum {
    effects: Vec<GuardEffect>,
    explicit_methods: Option<Vec<String>>,
    uses_drf: bool,
}

struct OptEnv<'env, 'facts> {
    facts: &'env Facts<'facts>,
    roots: &'env [String],
    decl_guards: &'env BTreeMap<String, DeclGuardInfo>,
    drf_defaults: &'env DrfSettingsDefaults,
}

struct DeclaredRouteLists {
    ids: BTreeSet<(String, String)>,
    any_method_paths: BTreeSet<String>,
    view_names: BTreeSet<String>,
}

impl DeclaredRouteLists {
    fn from_decl(decl: Option<&[(String, Value)]>) -> Self {
        let mut out = DeclaredRouteLists {
            ids: BTreeSet::new(),
            any_method_paths: BTreeSet::new(),
            view_names: BTreeSet::new(),
        };
        let Some(d) = decl else { return out };
        for key in ["optional_identity_routes", "public_routes"] {
            let Some(Value::Arr(arr)) = json::get(d, key) else { continue };
            for entry in arr {
                match entry {
                    Value::Obj(m) => {
                        let p_opt = json::get(m, "path").or_else(|| json::get(m, "route")).and_then(Value::as_str);
                        let m_opt = json::get(m, "method").and_then(Value::as_str);
                        if let Some(p) = p_opt {
                            let np = normalize_route_pattern(p);
                            if let Some(mv) = m_opt {
                                if mv.eq_ignore_ascii_case("ANY") || mv == "*" {
                                    out.any_method_paths.insert(np);
                                } else {
                                    out.ids.insert((mv.to_ascii_uppercase(), np));
                                }
                            } else {
                                out.any_method_paths.insert(np);
                            }
                        }
                        if let Some(v) = json::get(m, "view").and_then(Value::as_str) {
                            out.view_names.insert(v.to_string());
                        }
                    }
                    Value::Str(s) => {
                        if let Some((m, p)) = s.split_once(' ') {
                            let np = normalize_route_pattern(p.trim());
                            let mu = m.trim().to_ascii_uppercase();
                            if mu == "ANY" || mu == "*" {
                                out.any_method_paths.insert(np);
                            } else {
                                out.ids.insert((mu, np));
                            }
                        } else if s.starts_with('/') {
                            out.any_method_paths.insert(normalize_route_pattern(s));
                        } else {
                            out.view_names.insert(s.clone());
                        }
                    }
                    _ => {}
                }
            }
        }
        out
    }

    fn admits(&self, method: &str, mounted_path: &str, view_qual: Option<&str>) -> bool {
        let np = normalize_route_pattern(mounted_path);
        if self.any_method_paths.contains(&np) {
            return true;
        }
        let mu = method.to_ascii_uppercase();
        if self.ids.contains(&(mu, np.clone())) || self.ids.contains(&("ANY".to_string(), np)) {
            return true;
        }
        if let Some(vq) = view_qual {
            if self.view_names.contains(vq) {
                return true;
            }
            if let Some((_, short)) = vq.rsplit_once('.') {
                if self.view_names.contains(short) {
                    return true;
                }
            }
        }
        false
    }
}

/// Normalize a Django route pattern (`/items/<int:pk>/` -> `/items/{pk}/`) with leading `/`.
pub(crate) fn normalize_route_pattern(raw: &str) -> String {
    let mut s = if raw.starts_with('/') {
        raw.to_string()
    } else {
        format!("/{raw}")
    };
    while s.contains("//") {
        s = s.replace("//", "/");
    }
    let mut out = String::with_capacity(s.len());
    let chars: Vec<char> = s.chars().collect();
    let mut i = 0;
    while i < chars.len() {
        if chars[i] == '<' {
            if let Some(rel_end) = chars[i + 1..].iter().position(|&c| c == '>') {
                let inner: String = chars[i + 1..i + 1 + rel_end].iter().collect();
                let name = inner.rsplit_once(':').map_or(inner.as_str(), |(_, n)| n);
                out.push('{');
                out.push_str(name);
                out.push('}');
                i += rel_end + 2;
                continue;
            }
        }
        out.push(chars[i]);
        i += 1;
    }
    out
}

fn analyze_optional_routes(
    facts: &Facts,
    p: &PyInput,
    roots: &[String],
    decl: Option<&[(String, Value)]>,
    mw_census: &MiddlewareCensus,
) -> Result<OptRoutesOut, Stop> {
    let django_rel = pinned_release_of(facts, "django")?;
    let drf_rel = pinned_release_of(facts, "djangorestframework")?;
    let drf_shadowed = repo_shadows_top_package(facts, roots, "rest_framework")?;

    if let Err(mw_err) = mw_census.mw_clean_for_routes {
        return Ok(OptRoutesOut {
            items: Vec::new(),
            listing_state: mw_err,
            primary_library: "django",
            primary_release: django_rel,
            entries_total: 0,
            optional_only_count: 0,
            disproven_count: 0,
            unread_count: 0,
            detail: mw_census.detail.clone(),
        });
    }

    let listing_read = compute_listing_read(facts)?;
    if listing_read != "complete" {
        let lst = match listing_read {
            "settings_gap" => "settings_not_read",
            "file_gap" => "file_not_read",
            "import_gap" => "import_not_modelled",
            _ => "walk_not_read",
        };
        return Ok(OptRoutesOut {
            items: Vec::new(),
            listing_state: lst,
            primary_library: "django",
            primary_release: django_rel,
            entries_total: 0,
            optional_only_count: 0,
            disproven_count: 0,
            unread_count: 0,
            detail: Some(format!("URLconf route listing incomplete ({listing_read})")),
        });
    }

    let listed = DeclaredRouteLists::from_decl(decl);
    let decl_guards = parse_declared_guards_map(decl);
    let dispatch = super::route_order::mounts(facts)?;
    let drf_defaults = read_drf_settings_defaults(facts)?;
    let env = OptEnv {
        facts,
        roots,
        decl_guards: &decl_guards,
        drf_defaults: &drf_defaults,
    };

    let mut items: Vec<OptItemOut> = Vec::new();
    let mut entries_total = 0i64;
    let mut optional_only_count = 0i64;
    let mut disproven_count = 0i64;
    let mut unread_count = 0i64;
    let mut uses_drf = false;

    for en in facts.of(super::url_entry::KIND) {
        if facts.s(en, "target")? != Some("view") {
            continue;
        }
        let entry_id = facts.id(en)?;
        let m = facts.s(en, "module")?.ok_or(Stop)?;
        let index = facts.i(en, "index")?.ok_or(Stop)?;
        let raw_route = facts.s(en, "route_value")?.unwrap_or("");
        let path = facts.s(en, "path")?.ok_or(Stop)?;
        let scope = module_scope(facts, path)?.ok_or(Stop)?;

        let ordinal = usize::try_from(index).map_err(|_| Stop)?;
        let Some(mounts) = dispatch.get(&(m, ordinal)) else {
            unread_count += 1;
            continue;
        };
        let mut prefixes = Vec::new();
        for (prefix, state) in mounts {
            match state {
                super::route_order::Dispatch::Reached => prefixes.push(prefix),
                super::route_order::Dispatch::Shadowed => {}
                super::route_order::Dispatch::Unread => unread_count += 1,
            }
        }
        if prefixes.is_empty() {
            continue;
        }

        let list = match urls_read::read_list(facts, path, &scope)? {
            Ok(l) => l,
            Err(_) => {
                unread_count += 1;
                items.push(OptItemOut {
                    item_id: format!("{entry_id}:0"),
                    entry: entry_id,
                    route: normalize_route_pattern(raw_route),
                    view_qualified: None,
                    guard_state: "unread_view",
                    guard_form: "unknown",
                    unlisted_methods: None,
                    def_path: Some(path.to_string()),
                    def_line: None,
                    detail: Some("urlpatterns unreadable".to_string()),
                });
                continue;
            }
        };
        let Some(item_lit) = list.items.get(index as usize) else {
            return Err(Stop);
        };
        let Ok(e) = urls_read::read_entry(facts, p, path, &scope, item_lit)? else {
            unread_count += 1;
            items.push(OptItemOut {
                item_id: format!("{entry_id}:0"),
                entry: entry_id,
                route: normalize_route_pattern(raw_route),
                view_qualified: None,
                guard_state: "unread_view",
                guard_form: "unknown",
                unlisted_methods: None,
                def_path: Some(path.to_string()),
                def_line: None,
                detail: Some("URL entry unreadable".to_string()),
            });
            continue;
        };

        let Some(arg_node) = arg_value_node(facts, e.arg1)? else {
            return Err(Stop);
        };
        let mut acc = RouteAccum {
            effects: Vec::new(),
            explicit_methods: None,
            uses_drf: false,
        };

        let target = resolve_url_target_opt(&env, m, path, &scope, arg_node, &mut acc, 0)?;

        let (view_qual, def_path, def_line, inbody_mandatory) = match target {
            Ok(t) => {
                let inbody_mand = if t.kind == "function_def" {
                    analyze_function_view_opt(&env, t.path, t.def, &mut acc)?
                } else {
                    analyze_class_view_opt(&env, t.path, t.def, &mut acc)?
                };
                (Some(t.qualified), Some(t.path.to_string()), Some(t.line), inbody_mand)
            }
            Err(err_state) => {
                entries_total += prefixes.len() as i64;
                unread_count += 1;
                items.push(OptItemOut {
                    item_id: format!("{entry_id}:0"),
                    entry: entry_id,
                    route: normalize_route_pattern(&format!("{}{raw_route}", prefixes[0])),
                    view_qualified: None,
                    guard_state: err_state,
                    guard_form: "unknown",
                    unlisted_methods: None,
                    def_path: Some(path.to_string()),
                    def_line: facts.i(en, "line").ok().flatten(),
                    detail: Some(format!("route target unread ({err_state})")),
                });
                continue;
            }
        };

        if acc.uses_drf {
            if drf_shadowed {
                acc.effects.push(GuardEffect::Unread("unread_import"));
            } else {
                uses_drf = true;
            }
        }

        let has_login_exempt = acc.effects.iter().any(|ef| matches!(ef, GuardEffect::LoginNotRequired));
        if mw_census.has_login_required_middleware && !has_login_exempt {
            acc.effects.push(GuardEffect::Mandatory);
        }
        if mw_census.has_optional_middleware {
            acc.effects.push(GuardEffect::Optional("optional_middleware"));
        }

        if let Some(unread_kind) = acc.effects.iter().find_map(|ef| match ef {
            GuardEffect::Unread(k) => Some(*k),
            _ => None,
        }) {
            entries_total += prefixes.len() as i64;
            unread_count += 1;
            items.push(OptItemOut {
                item_id: format!("{entry_id}:0"),
                entry: entry_id,
                route: normalize_route_pattern(&format!("{}{raw_route}", prefixes[0])),
                view_qualified: view_qual,
                guard_state: unread_kind,
                guard_form: "unknown",
                unlisted_methods: None,
                def_path,
                def_line,
                detail: Some("unread guard or decorator on route".to_string()),
            });
            continue;
        }

        let methods = acc.explicit_methods.unwrap_or_else(|| vec!["ANY".to_string()]);
        for (pidx, pref) in prefixes.iter().enumerate() {
            entries_total += 1;
            let mounted = normalize_route_pattern(&format!("{pref}{raw_route}"));
            let mut opt_methods: Vec<String> = Vec::new();
            let mut chosen_form: &'static str = "unknown";

            if !inbody_mandatory {
                for mth in &methods {
                    let mut has_mand = false;
                    let mut has_opt = false;
                    let mut m_form = "unknown";
                    let is_safe = mth != "ANY" && SAFE_METHODS.contains(&mth.as_str());
                    for ef in &acc.effects {
                        match ef {
                            GuardEffect::Mandatory => has_mand = true,
                            GuardEffect::Optional(f) => {
                                has_opt = true;
                                m_form = f;
                            }
                            GuardEffect::SafeMethodOptional(f) => {
                                if is_safe || mth == "ANY" {
                                    has_opt = true;
                                    m_form = f;
                                } else {
                                    has_mand = true;
                                }
                            }
                            GuardEffect::Transparent | GuardEffect::LoginNotRequired | GuardEffect::Unread(_) => {}
                        }
                    }
                    if has_opt && !has_mand {
                        opt_methods.push(mth.clone());
                        chosen_form = m_form;
                    }
                }
            }

            if opt_methods.is_empty() {
                continue;
            }

            optional_only_count += 1;
            let unlisted: Vec<String> = opt_methods
                .iter()
                .filter(|mth| !listed.admits(mth, &mounted, view_qual.as_deref()))
                .cloned()
                .collect();

            if unlisted.is_empty() {
                items.push(OptItemOut {
                    item_id: format!("{entry_id}:{pidx}"),
                    entry: entry_id.clone(),
                    route: mounted,
                    view_qualified: view_qual.clone(),
                    guard_state: "listed",
                    guard_form: chosen_form,
                    unlisted_methods: None,
                    def_path: def_path.clone(),
                    def_line,
                    detail: None,
                });
            } else if mw_census.unread_count > 0 {
                unread_count += 1;
                items.push(OptItemOut {
                    item_id: format!("{entry_id}:{pidx}"),
                    entry: entry_id.clone(),
                    route: mounted,
                    view_qualified: view_qual.clone(),
                    guard_state: "unread_decorator",
                    guard_form: chosen_form,
                    unlisted_methods: Some(unlisted.join(",")),
                    def_path: def_path.clone(),
                    def_line,
                    detail: Some("unlisted optional-guarded route under filter_chain with unread pattern".to_string()),
                });
            } else {
                disproven_count += 1;
                let ul = unlisted.join(",");
                let loc_s = match (&def_path, def_line) {
                    (Some(dp), Some(dl)) => format!("{dp}:{dl}"),
                    (Some(dp), None) => dp.clone(),
                    _ => mounted.clone(),
                };
                items.push(OptItemOut {
                    item_id: format!("{entry_id}:{pidx}"),
                    entry: entry_id.clone(),
                    route: mounted.clone(),
                    view_qualified: view_qual.clone(),
                    guard_state: "disproven_unlisted",
                    guard_form: chosen_form,
                    unlisted_methods: Some(ul.clone()),
                    def_path: def_path.clone(),
                    def_line,
                    detail: Some(format!(
                        "{loc_s}: optional-only route {mounted} (methods {ul}, guard {chosen_form}) is omitted from optional_identity_routes and public_routes"
                    )),
                });
            }
        }
    }

    let (primary_library, primary_release) = if entries_total == 0 {
        ("none", None)
    } else if uses_drf {
        ("djangorestframework", drf_rel)
    } else {
        ("django", django_rel)
    };

    let (listing_state, detail) = if disproven_count > 0 {
        let first_d = items
            .iter()
            .find(|i| i.guard_state == "disproven_unlisted")
            .and_then(|i| i.detail.clone());
        ("fails", first_d)
    } else if unread_count > 0 {
        let st = if items.iter().any(|i| i.guard_state == "unread_decorator") {
            "decorator_not_credited"
        } else if items.iter().any(|i| i.guard_state == "unread_file") {
            "file_not_read"
        } else if items.iter().any(|i| i.guard_state == "unread_import") {
            "import_not_modelled"
        } else {
            "outside_form"
        };
        (st, Some("one or more routes carry an unread guard or view".to_string()))
    } else if entries_total == 0 {
        ("no_case", None)
    } else {
        ("holds", None)
    };

    Ok(OptRoutesOut {
        items,
        listing_state,
        primary_library,
        primary_release,
        entries_total,
        optional_only_count,
        disproven_count,
        unread_count,
        detail,
    })
}

#[derive(Clone, Debug)]
struct DeclGuardInfo {
    optional: bool,
    refused: bool,
    methods_exempt: Vec<String>,
}

fn parse_declared_guards_map(decl: Option<&[(String, Value)]>) -> BTreeMap<String, DeclGuardInfo> {
    let mut map = BTreeMap::new();
    let Some(d) = decl else { return map };
    let Some(Value::Arr(gs)) = json::get(d, "guards") else { return map };
    for g in gs {
        let Value::Obj(gm) = g else { continue };
        if json::get(gm, "form").and_then(Value::as_str) == Some("filter_chain") {
            continue;
        }
        let refused = json::get(gm, "refusal").is_some_and(|v| !matches!(v, Value::Null))
            || matches!(json::get(gm, "recognised"), Some(Value::Bool(false)));
        let optional = matches!(json::get(gm, "optional"), Some(Value::Bool(true)));
        let methods_exempt = match json::get(gm, "methods_exempt") {
            Some(Value::Arr(a)) => a.iter().filter_map(Value::as_str).map(|s| s.to_ascii_uppercase()).collect(),
            _ => Vec::new(),
        };
        let info = DeclGuardInfo {
            optional,
            refused,
            methods_exempt,
        };
        for key in ["id", "name", "definition", "decorator"] {
            if let Some(s) = json::get(gm, key).and_then(Value::as_str) {
                if !s.is_empty() {
                    map.insert(s.to_string(), info.clone());
                }
            }
        }
    }
    map
}

#[derive(Clone, Debug)]
struct DrfSettingsDefaults {
    has_auth_default: bool,
    default_perm_effects: Vec<GuardEffect>,
}

fn read_drf_settings_defaults(facts: &Facts) -> Result<DrfSettingsDefaults, Stop> {
    let mut out = DrfSettingsDefaults {
        has_auth_default: true,
        default_perm_effects: vec![GuardEffect::Optional("drf_allow_any")],
    };
    let Some(ss) = facts.of(super::settings_state::KIND).first().copied() else {
        return Ok(out);
    };
    let Some(smod) = facts.s(ss, "settings_module")? else {
        return Ok(out);
    };
    for b in facts.of(super::settings_binding::KIND) {
        if facts.s(b, "settings_module")? == Some(smod) && facts.s(b, "name")? == Some("REST_FRAMEWORK") {
            let Some(st) = super::binding_statement(facts, b)? else { break };
            let Some(lit) = super::value_literal(facts, st)? else { break };
            if facts.s(lit, "literal_type")? != Some("dict") {
                out.default_perm_effects = vec![GuardEffect::Unread("unread_decorator")];
                return Ok(out);
            }
            let lid = facts.id(lit)?;
            for child in literal_children(facts, facts.s(lit, "path")?.unwrap_or(""), &lid)? {
                let k = facts.s(child, "key_str")?.unwrap_or("");
                if k == "DEFAULT_AUTHENTICATION_CLASSES" {
                    if matches!(facts.s(child, "literal_type")?, Some("list" | "tuple")) {
                        out.has_auth_default = facts.i(child, "items")?.unwrap_or(0) > 0;
                    }
                } else if k == "DEFAULT_PERMISSION_CLASSES" {
                    if matches!(facts.s(child, "literal_type")?, Some("list" | "tuple")) {
                        let cid = facts.id(child)?;
                        let pitems = literal_children(facts, facts.s(child, "path")?.unwrap_or(""), &cid)?;
                        let mut effs = Vec::new();
                        for pi in pitems {
                            if let Some(ps) = facts.s(pi, "value_str")? {
                                effs.push(classify_drf_perm_dotted(ps, out.has_auth_default));
                            } else {
                                effs.push(GuardEffect::Unread("unread_decorator"));
                            }
                        }
                        if !effs.is_empty() {
                            out.default_perm_effects = effs;
                        }
                    } else {
                        out.default_perm_effects = vec![GuardEffect::Unread("unread_decorator")];
                    }
                }
            }
        }
    }
    Ok(out)
}

fn classify_drf_perm_dotted(dotted: &str, has_auth: bool) -> GuardEffect {
    let short = dotted.rsplit_once('.').map_or(dotted, |(_, s)| s);
    match short {
        "AllowAny" => {
            if has_auth {
                GuardEffect::Optional("drf_allow_any")
            } else {
                GuardEffect::LoginNotRequired
            }
        }
        "IsAuthenticated" | "IsAdminUser" | "DjangoModelPermissions" | "DjangoObjectPermissions" => {
            GuardEffect::Mandatory
        }
        "IsAuthenticatedOrReadOnly" => GuardEffect::SafeMethodOptional("drf_is_authenticated_or_read_only"),
        "DjangoModelPermissionsOrAnonReadOnly" => {
            GuardEffect::SafeMethodOptional("drf_model_permissions_or_anon_read_only")
        }
        _ => GuardEffect::Unread("unread_decorator"),
    }
}

struct ResolvedTarget<'a> {
    def: &'a Made,
    kind: &'static str,
    path: &'a str,
    qualified: String,
    line: i64,
}

fn resolve_url_target_opt<'a>(
    env: &OptEnv<'_, 'a>,
    url_module: &str,
    path: &'a str,
    scope: &str,
    node: i64,
    acc: &mut RouteAccum,
    depth: usize,
) -> Result<Result<ResolvedTarget<'a>, &'static str>, Stop> {
    if depth > 8 {
        return Ok(Err("unread_view"));
    }
    let facts = env.facts;

    if let Some(call) = facts.one_at("syn.call", path, node)? {
        if !matches!(call.status, Status::Known) {
            return Ok(Err("unread_view"));
        }
        let callee_form = facts.s(call, "callee_form")?;
        let last = facts.s(call, "last")?;

        if callee_form == Some("attribute_chain") && last == Some("as_view") {
            let dotted = facts.s(call, "dotted")?.unwrap_or("");
            let prefix = dotted.strip_suffix(".as_view").unwrap_or("");
            if prefix.is_empty() {
                return Ok(Err("unread_view"));
            }
            return resolve_dotted_def(facts, env.roots, url_module, path, scope, prefix, true);
        }

        let call_node_id = node_fact_id(facts, path, node)?;
        if let Some(func_node) = child_node_by_role(facts, path, &call_node_id, "func")? {
            if let Some(inner_call) = facts.one_at("syn.call", path, func_node)? {
                classify_decorator_call_opt(env, path, scope, inner_call, false, acc)?;
                let args = call_args(facts, call)?;
                if let Some(a0) = positional_arg(facts, &args, 0)? {
                    if let Some(inner_node) = arg_value_node(facts, a0)? {
                        return resolve_url_target_opt(env, url_module, path, scope, inner_node, acc, depth + 1);
                    }
                }
                return Ok(Err("unread_view"));
            }
        }

        if matches!(callee_form, Some("name" | "attribute_chain")) {
            let args = call_args(facts, call)?;
            if let Some(a0) = positional_arg(facts, &args, 0)? {
                let callee_dotted = facts.s(call, "dotted")?.unwrap_or("");
                classify_bare_decorator_opt(env, path, scope, callee_dotted, acc)?;
                if let Some(inner_node) = arg_value_node(facts, a0)? {
                    return resolve_url_target_opt(env, url_module, path, scope, inner_node, acc, depth + 1);
                }
            }
        }

        return Ok(Err("unread_view"));
    }

    if let Some(r) = facts.one_at("syn.reference", path, node)? {
        if let Some(dotted) = facts.s(r, "dotted")? {
            return resolve_dotted_def(facts, env.roots, url_module, path, scope, dotted, false);
        }
    }

    if let Some(arg) = facts.one_at("syn.call_argument", path, node)? {
        if let Some(dotted) = facts.s(arg, "dotted")? {
            return resolve_dotted_def(facts, env.roots, url_module, path, scope, dotted, false);
        }
    }

    Ok(Err("unread_view"))
}

fn analyze_function_view_opt<'a>(
    env: &OptEnv<'_, 'a>,
    path: &'a str,
    def: &'a Made,
    acc: &mut RouteAccum,
) -> Result<bool, Stop> {
    let facts = env.facts;
    let scope = module_scope(facts, path)?.ok_or(Stop)?;
    let def_id = facts.id(def)?;

    let mut decs: Vec<&Made> = Vec::new();
    for d in facts.of("syn.decorator") {
        if facts.s(d, "definition")? == Some(def_id.as_str()) {
            decs.push(*d);
        }
    }
    decs.sort_by_key(|d| facts.i(d, "index").ok().flatten().unwrap_or(0));

    let mut api_view_idx: Option<usize> = None;
    let mut perm_classes_idx: Option<usize> = None;
    let mut auth_classes_nonempty: Option<bool> = None;
    let mut drf_perm_effects: Vec<GuardEffect> = Vec::new();

    for (pos_idx, d) in decs.iter().enumerate() {
        let dnode = facts.i(d, "node")?.ok_or(Stop)?;
        let is_call = facts.b(d, "is_call")?.unwrap_or(false);
        if is_call {
            if let Some(call) = facts.one_at("syn.call", path, dnode)? {
                let dotted = facts.s(call, "dotted")?.unwrap_or("");
                if let Some(origin) = resolve_import_origin(facts, path, &scope, dotted)? {
                    if origin.0 == "rest_framework.decorators" && origin.1 == "api_view" {
                        acc.uses_drf = true;
                        api_view_idx = Some(pos_idx);
                        acc.explicit_methods = Some(parse_api_view_methods(facts, path, call)?);
                        continue;
                    }
                    if origin.0 == "rest_framework.decorators" && origin.1 == "permission_classes" {
                        acc.uses_drf = true;
                        perm_classes_idx = Some(pos_idx);
                        drf_perm_effects.extend(parse_drf_perm_call(
                            facts,
                            path,
                            &scope,
                            call,
                            auth_classes_nonempty.unwrap_or(env.drf_defaults.has_auth_default),
                        )?);
                        continue;
                    }
                    if origin.0 == "rest_framework.decorators" && origin.1 == "authentication_classes" {
                        acc.uses_drf = true;
                        auth_classes_nonempty = Some(parse_nonempty_list_arg(facts, path, call)?);
                        continue;
                    }
                }
                classify_decorator_call_opt(env, path, &scope, call, false, acc)?;
            } else {
                acc.effects.push(GuardEffect::Unread("unread_decorator"));
            }
        } else {
            let dotted = facts.s(d, "dotted")?.unwrap_or("");
            classify_bare_decorator_opt(env, path, &scope, dotted, acc)?;
        }
    }

    if let Some(av_i) = api_view_idx {
        if let Some(pc_i) = perm_classes_idx {
            if pc_i < av_i {
                acc.effects.push(GuardEffect::Unread("unread_decorator"));
            }
        }
        let auth_on = auth_classes_nonempty.unwrap_or(env.drf_defaults.has_auth_default);
        if drf_perm_effects.is_empty() {
            if auth_on {
                acc.effects.extend(env.drf_defaults.default_perm_effects.iter().cloned());
            }
        } else if !auth_on {
            for ef in drf_perm_effects {
                if !matches!(ef, GuardEffect::Optional("drf_allow_any")) {
                    acc.effects.push(ef);
                }
            }
        } else {
            acc.effects.extend(drf_perm_effects);
        }
    }

    has_mandatory_inbody_auth_denial_at_param(facts, path, &scope, def, 0)
}

struct CbvFlags<'a> {
    visited: BTreeSet<String>,
    chain: Vec<(&'a str, &'a Made)>,
    saw_view_base: bool,
    is_drf_view: bool,
    has_login_mixin: bool,
    has_perm_mixin: bool,
    has_upt_mixin: bool,
    has_opt_mixin: bool,
    has_unread_base: bool,
}

fn analyze_class_view_opt<'a>(
    env: &OptEnv<'_, 'a>,
    path: &'a str,
    def: &'a Made,
    acc: &mut RouteAccum,
) -> Result<bool, Stop> {
    let facts = env.facts;
    let scope = module_scope(facts, path)?.ok_or(Stop)?;
    let def_id = facts.id(def)?;

    for d in facts.of("syn.decorator") {
        if facts.s(d, "definition")? != Some(def_id.as_str()) {
            continue;
        }
        let dnode = facts.i(d, "node")?.ok_or(Stop)?;
        if facts.b(d, "is_call")?.unwrap_or(false) {
            if let Some(call) = facts.one_at("syn.call", path, dnode)? {
                classify_decorator_call_opt(env, path, &scope, call, true, acc)?;
            } else {
                acc.effects.push(GuardEffect::Unread("unread_decorator"));
            }
        } else {
            let dotted = facts.s(d, "dotted")?.unwrap_or("");
            classify_bare_decorator_opt(env, path, &scope, dotted, acc)?;
        }
    }

    let mut cbv = CbvFlags {
        visited: BTreeSet::new(),
        chain: Vec::new(),
        saw_view_base: false,
        is_drf_view: false,
        has_login_mixin: false,
        has_perm_mixin: false,
        has_upt_mixin: false,
        has_opt_mixin: false,
        has_unread_base: false,
    };

    collect_cbv_hierarchy(env, path, def, &mut cbv)?;

    if cbv.has_unread_base {
        acc.effects.push(GuardEffect::Unread("unread_decorator"));
    }

    let all_dispatches = find_all_class_methods(facts, &cbv.chain, "dispatch")?;
    let all_dispatches_call_super = {
        let mut ok = true;
        for &(dpath, ddef) in &all_dispatches {
            if !dispatch_unconditionally_calls_super(facts, dpath, ddef)? {
                ok = false;
                break;
            }
        }
        ok
    };
    let custom_dispatch = all_dispatches.first().copied();
    if cbv.has_login_mixin {
        if all_dispatches_call_super {
            acc.effects.push(GuardEffect::Mandatory);
        } else {
            acc.effects.push(GuardEffect::Unread("unread_decorator"));
        }
    }
    if cbv.has_perm_mixin {
        if find_class_method(facts, &cbv.chain, "has_permission")?.is_none()
            && find_class_method(facts, &cbv.chain, "get_permission_required")?.is_none()
            && all_dispatches_call_super
            && class_has_nonempty_perm_attr(facts, &cbv.chain)?
        {
            acc.effects.push(GuardEffect::Mandatory);
        } else {
            acc.effects.push(GuardEffect::Unread("unread_decorator"));
        }
    }
    if cbv.has_upt_mixin {
        acc.effects.push(GuardEffect::Unread("unread_decorator"));
    }
    if cbv.has_opt_mixin {
        acc.effects.push(GuardEffect::Optional("optional_mixin"));
    }

    // Inspect decorators on `dispatch` (applies to all verbs) and on HTTP verb methods (`get`, `post`, ...)
    if let Some((dpath, ddef)) = custom_dispatch {
        let dscope = module_scope(facts, dpath)?.ok_or(Stop)?;
        let did = facts.id(ddef)?;
        for d in facts.of("syn.decorator") {
            if facts.s(d, "definition")? != Some(did.as_str()) {
                continue;
            }
            let dnode = facts.i(d, "node")?.ok_or(Stop)?;
            if facts.b(d, "is_call")?.unwrap_or(false) {
                if let Some(call) = facts.one_at("syn.call", dpath, dnode)? {
                    classify_decorator_call_opt(env, dpath, &dscope, call, false, acc)?;
                } else {
                    acc.effects.push(GuardEffect::Unread("unread_decorator"));
                }
            } else {
                let dotted = facts.s(d, "dotted")?.unwrap_or("");
                classify_bare_decorator_opt(env, dpath, &dscope, dotted, acc)?;
            }
        }
    }

    let mut methods_found: Vec<String> = Vec::new();
    for &m in CBV_HTTP_METHODS {
        if let Some((mpath, mdef)) = find_class_method(facts, &cbv.chain, m)? {
            methods_found.push(m.to_ascii_uppercase());
            let mid = facts.id(mdef)?;
            for d in facts.of("syn.decorator") {
                if facts.s(d, "definition")? == Some(mid.as_str()) {
                    acc.effects.push(GuardEffect::Unread("unread_decorator"));
                }
            }
            let _ = mpath;
        }
    }
    if !methods_found.is_empty() && acc.explicit_methods.is_none() {
        acc.explicit_methods = Some(methods_found);
    }

    if cbv.is_drf_view {
        acc.uses_drf = true;
        if find_class_method(facts, &cbv.chain, "get_permissions")?.is_some()
            || find_class_method(facts, &cbv.chain, "check_permissions")?.is_some()
        {
            acc.effects.push(GuardEffect::Unread("unread_decorator"));
        } else {
            let auth_on = find_class_list_nonempty(facts, &cbv.chain, "authentication_classes")?
                .unwrap_or(env.drf_defaults.has_auth_default);
            match find_drf_class_permissions(facts, &cbv.chain, auth_on)? {
                Some(peffs) => acc.effects.extend(peffs),
                None => {
                    if auth_on {
                        acc.effects.extend(env.drf_defaults.default_perm_effects.iter().cloned());
                    }
                }
            }
        }
    }

    if let Some((dpath, ddef)) = custom_dispatch {
        let dscope = module_scope(facts, dpath)?.ok_or(Stop)?;
        return has_mandatory_inbody_auth_denial_at_param(facts, dpath, &dscope, ddef, 1);
    }
    Ok(false)
}

fn collect_cbv_hierarchy<'a>(
    env: &OptEnv<'_, 'a>,
    path: &'a str,
    cls_def: &'a Made,
    cbv: &mut CbvFlags<'a>,
) -> Result<(), Stop> {
    let facts = env.facts;
    let cid = facts.id(cls_def)?;
    if !cbv.visited.insert(cid.clone()) {
        return Ok(());
    }
    cbv.chain.push((path, cls_def));
    let scope = module_scope(facts, path)?.ok_or(Stop)?;
    let cur_mod = module_name_of_path(facts, path)?.unwrap_or("");

    let mut bases: Vec<&Made> = Vec::new();
    for cb in facts.of("syn.class_base") {
        if facts.s(cb, "class")? == Some(cid.as_str()) && facts.b(cb, "is_keyword")? == Some(false) {
            bases.push(*cb);
        }
    }
    bases.sort_by_key(|cb| facts.i(cb, "index").ok().flatten().unwrap_or(0));

    for cb in bases {
        let dotted = facts.s(cb, "dotted")?.unwrap_or("");
        if dotted.is_empty() {
            cbv.has_unread_base = true;
            continue;
        }
        if let Some(ginfo) = env.decl_guards.get(dotted) {
            if ginfo.refused {
                cbv.has_unread_base = true;
            } else if ginfo.optional {
                cbv.has_opt_mixin = true;
            } else if !cbv.saw_view_base {
                cbv.has_login_mixin = true;
            }
            continue;
        }
        if let Some((orig_mod, orig_name)) = resolve_import_origin(facts, path, &scope, dotted)? {
            if orig_mod == "django.contrib.auth.mixins" {
                if !cbv.saw_view_base {
                    match orig_name.as_str() {
                        "LoginRequiredMixin" => cbv.has_login_mixin = true,
                        "PermissionRequiredMixin" => cbv.has_perm_mixin = true,
                        "UserPassesTestMixin" => cbv.has_upt_mixin = true,
                        _ => {}
                    }
                }
                continue;
            }
            if orig_mod.starts_with("django.views") {
                cbv.saw_view_base = true;
                continue;
            }
            if orig_mod.starts_with("rest_framework") {
                cbv.is_drf_view = true;
                cbv.saw_view_base = true;
                continue;
            }
        }
        if let Ok(t) = resolve_dotted_def(facts, env.roots, cur_mod, path, &scope, dotted, true)? {
            let bscope = facts.s(t.def, "opens")?.ok_or(Stop)?;
            let bmscope = module_scope(facts, t.path)?.ok_or(Stop)?;
            if !cbv.saw_view_base {
                if let Some(ddef) = find_def_in_scope(facts, t.path, bscope, "dispatch", "function")? {
                    if body_mentions_auth_or_headers(facts, t.path, ddef)?
                        && !body_has_auth_denial_or_redirect(facts, t.path, &bmscope, ddef)?
                        && dispatch_unconditionally_calls_super(facts, t.path, ddef)?
                    {
                        cbv.has_opt_mixin = true;
                    }
                }
            }
            collect_cbv_hierarchy(env, t.path, t.def, cbv)?;
        } else {
            cbv.has_unread_base = true;
        }
    }
    Ok(())
}

fn classify_bare_decorator_opt<'a>(
    env: &OptEnv<'_, 'a>,
    path: &'a str,
    scope: &str,
    dotted: &str,
    acc: &mut RouteAccum,
) -> Result<(), Stop> {
    let facts = env.facts;
    if dotted.is_empty() {
        acc.effects.push(GuardEffect::Unread("unread_decorator"));
        return Ok(());
    }
    let short = dotted.rsplit_once('.').map_or(dotted, |(_, s)| s);
    if let Some(ginfo) = env.decl_guards.get(dotted).or_else(|| env.decl_guards.get(short)) {
        acc.effects.push(effect_from_decl_guard(ginfo));
        return Ok(());
    }

    if let Some((orig_mod, orig_name)) = resolve_import_origin(facts, path, scope, dotted)? {
        if orig_mod == "django.contrib.auth.decorators" && orig_name == "login_required" {
            acc.effects.push(GuardEffect::Mandatory);
            return Ok(());
        }
        if orig_mod == "django.contrib.auth.decorators" && orig_name == "login_not_required" {
            acc.effects.push(GuardEffect::LoginNotRequired);
            return Ok(());
        }
        if orig_mod == "django.contrib.admin.views.decorators" && orig_name == "staff_member_required" {
            acc.effects.push(GuardEffect::Mandatory);
            return Ok(());
        }
        if orig_mod == "django.views.decorators.http" {
            match orig_name.as_str() {
                "require_GET" => acc.explicit_methods = Some(vec!["GET".to_string()]),
                "require_POST" => acc.explicit_methods = Some(vec!["POST".to_string()]),
                "require_safe" => acc.explicit_methods = Some(vec!["GET".to_string(), "HEAD".to_string()]),
                _ => {}
            }
            return Ok(());
        }
        if BENIGN_DECORATORS
            .iter()
            .any(|(m, n)| *m == orig_mod && *n == orig_name)
        {
            return Ok(());
        }
    }

    let cur_mod = module_name_of_path(facts, path)?.unwrap_or("");
    match resolve_dotted_def(facts, env.roots, cur_mod, path, scope, dotted, false)? {
        Ok(t) => {
            acc.effects.push(analyze_repo_decorator_fn(facts, t.path, t.def)?);
        }
        Err(err_kind) => {
            let ek = if err_kind == "unread_file" {
                "unread_file"
            } else {
                "unread_decorator"
            };
            acc.effects.push(GuardEffect::Unread(ek));
        }
    }
    Ok(())
}

fn classify_decorator_call_opt<'a>(
    env: &OptEnv<'_, 'a>,
    path: &'a str,
    scope: &str,
    call: &'a Made,
    on_class: bool,
    acc: &mut RouteAccum,
) -> Result<(), Stop> {
    let facts = env.facts;
    let dotted = facts.s(call, "dotted")?.unwrap_or("");
    if dotted.is_empty() {
        acc.effects.push(GuardEffect::Unread("unread_decorator"));
        return Ok(());
    }
    let short = dotted.rsplit_once('.').map_or(dotted, |(_, s)| s);
    if let Some(ginfo) = env.decl_guards.get(dotted).or_else(|| env.decl_guards.get(short)) {
        acc.effects.push(effect_from_decl_guard(ginfo));
        return Ok(());
    }

    if let Some((orig_mod, orig_name)) = resolve_import_origin(facts, path, scope, dotted)? {
        if orig_mod == "django.contrib.auth.decorators" && orig_name == "login_required" {
            acc.effects.push(GuardEffect::Mandatory);
            return Ok(());
        }
        if orig_mod == "django.contrib.admin.views.decorators" && orig_name == "staff_member_required" {
            acc.effects.push(GuardEffect::Mandatory);
            return Ok(());
        }
        if orig_mod == "django.contrib.auth.decorators" && orig_name == "permission_required" {
            let args = call_args(facts, call)?;
            let perm_arg = positional_arg(facts, &args, 0)?.or(keyword_arg(facts, &args, "perm")?);
            if let Some(a) = perm_arg {
                if let Some(anode) = arg_value_node(facts, a)? {
                    if is_nonempty_perm_literal(facts, path, anode)? {
                        acc.effects.push(GuardEffect::Mandatory);
                        return Ok(());
                    }
                }
            }
            acc.effects.push(GuardEffect::Unread("unread_decorator"));
            return Ok(());
        }
        if orig_mod == "django.contrib.auth.decorators" && orig_name == "user_passes_test" {
            let args = call_args(facts, call)?;
            if let Some(a0) = positional_arg(facts, &args, 0)?.or(keyword_arg(facts, &args, "test_func")?) {
                if let Some(anode) = arg_value_node(facts, a0)? {
                    acc.effects.push(classify_upt_predicate(facts, path, anode)?);
                    return Ok(());
                }
            }
            acc.effects.push(GuardEffect::Unread("unread_decorator"));
            return Ok(());
        }
        if orig_mod == "django.views.decorators.http" && orig_name == "require_http_methods" {
            if let Some(ms) = parse_str_list_first_arg(facts, path, call)? {
                acc.explicit_methods = Some(ms.into_iter().map(|s| s.to_ascii_uppercase()).collect());
            }
            return Ok(());
        }
        if orig_mod == "django.utils.decorators" && orig_name == "method_decorator" {
            let args = call_args(facts, call)?;
            if on_class {
                let target_arg = keyword_arg(facts, &args, "name")?.or(positional_arg(facts, &args, 1)?);
                let is_dispatch = match target_arg {
                    Some(ta) => match arg_value_node(facts, ta)? {
                        Some(tn) => str_literal_at(facts, path, tn)?.as_deref() == Some("dispatch"),
                        None => false,
                    },
                    None => false,
                };
                if !is_dispatch {
                    acc.effects.push(GuardEffect::Unread("unread_decorator"));
                    return Ok(());
                }
            }
            if let Some(a0) = positional_arg(facts, &args, 0)? {
                if let Some(anode) = arg_value_node(facts, a0)? {
                    if let Some(inner_call) = facts.one_at("syn.call", path, anode)? {
                        return classify_decorator_call_opt(env, path, scope, inner_call, false, acc);
                    }
                    if let Some(r) = facts.one_at("syn.reference", path, anode)? {
                        if let Some(d) = facts.s(r, "dotted")? {
                            return classify_bare_decorator_opt(env, path, scope, d, acc);
                        }
                    }
                }
            }
            acc.effects.push(GuardEffect::Unread("unread_decorator"));
            return Ok(());
        }
        if BENIGN_DECORATORS
            .iter()
            .any(|(m, n)| *m == orig_mod && *n == orig_name)
        {
            return Ok(());
        }
    }

    // A call to a decorator factory returns a decorator, not the actual view wrapper.
    acc.effects.push(GuardEffect::Unread("unread_decorator"));
    Ok(())
}

fn effect_from_decl_guard(ginfo: &DeclGuardInfo) -> GuardEffect {
    if ginfo.refused {
        GuardEffect::Unread("unread_decorator")
    } else if ginfo.optional {
        GuardEffect::Optional("declared_optional")
    } else if ginfo.methods_exempt.iter().any(|m| SAFE_METHODS.contains(&m.as_str())) {
        GuardEffect::SafeMethodOptional("declared_optional")
    } else {
        GuardEffect::Mandatory
    }
}

fn analyze_repo_decorator_fn<'a>(facts: &Facts<'a>, path: &str, dec_def: &'a Made) -> Result<GuardEffect, Stop> {
    let mscope = module_scope(facts, path)?.ok_or(Stop)?;
    let dec_id = facts.id(dec_def)?;
    let unread = GuardEffect::Unread("unread_decorator");
    let Some(fn_param) = nth_param_name(facts, &dec_id, 0)? else {
        return Ok(unread);
    };
    // Walk the factory's straight-line, reachable statements. Only the name
    // actually returned can install a wrapper. An unchanged input is neutral.
    let mut created = BTreeMap::new();
    let mut installed = None;
    for st in def_body_statements(facts, &dec_id)? {
        let node = facts.i(st, "node")?.ok_or(Stop)?;
        match facts.s(st, "statement_class")? {
            Some("Pass") => {}
            Some("Expr") if is_docstring_stmt(facts, path, st)? => {}
            Some("FunctionDef") => {
                let Some(inner) = facts.one_at("syn.definition", path, node)? else { return Ok(unread) };
                let Some(name) = facts.s(inner, "name")? else { return Ok(unread) };
                if name == fn_param || created.insert(name, inner).is_some() {
                    return Ok(unread);
                }
                let inner_id = facts.id(inner)?;
                for parameter in facts.of("syn.parameter") {
                    if facts.s(parameter, "definition")? == Some(inner_id.as_str())
                        && facts.b(parameter, "has_default")? == Some(true) {
                        return Ok(unread);
                    }
                }
                for decorator in facts.of("syn.decorator") {
                    if facts.s(decorator, "definition")? != Some(inner_id.as_str()) {
                        continue;
                    }
                    let dotted = facts.s(decorator, "dotted")?.unwrap_or("");
                    let origin = resolve_import_origin(facts, path, &mscope, dotted)?;
                    if !origin.is_some_and(|(module, name)| module == "functools" && name == "wraps")
                        || repo_shadows_top_package(facts, &[], "functools")?
                        || !facts.b(decorator, "is_call")?.unwrap_or(false) {
                        return Ok(unread);
                    }
                    let node = facts.i(decorator, "node")?.ok_or(Stop)?;
                    let Some(call) = facts.one_at("syn.call", path, node)? else { return Ok(unread) };
                    let args = call_args(facts, call)?;
                    let Some(arg) = positional_arg(facts, &args, 0)? else { return Ok(unread) };
                    let Some(v) = arg_value_node(facts, arg)? else { return Ok(unread) };
                    let Some(r) = facts.one_at("syn.reference", path, v)? else { return Ok(unread) };
                    if args.len() != 1 || facts.s(r, "dotted")? != Some(fn_param.as_str()) {
                        return Ok(unread);
                    }
                }
            }
            Some("Return") => {
                let nid = node_fact_id(facts, path, node)?;
                let Some(v) = child_node_by_role(facts, path, &nid, "value")? else { return Ok(unread) };
                let Some(r) = facts.one_at("syn.reference", path, v)? else { return Ok(unread) };
                let Some(name) = facts.s(r, "dotted")? else { return Ok(unread) };
                if name == fn_param {
                    return Ok(GuardEffect::Transparent);
                }
                installed = created.get(name).copied();
                break;
            }
            _ => return Ok(unread),
        }
    }
    let Some(wrapper) = installed else { return Ok(unread) };

    if has_mandatory_inbody_auth_denial_at_param(facts, path, &mscope, wrapper, 0)? {
        return Ok(GuardEffect::Mandatory);
    }

    let touches_req = body_mentions_auth_or_headers(facts, path, wrapper)?;
    // Foundation 1 Law 2: classify custom wrapper as Optional ONLY when top-level control flow
    // unconditionally returns `fn_param(...)` with zero nested Return/Raise exits.
    if touches_req && wrapper_unconditionally_calls_view(facts, path, wrapper, &fn_param)? {
        return Ok(GuardEffect::Optional("optional_decorator"));
    }
    Ok(GuardEffect::Unread("unread_decorator"))
}

fn classify_upt_predicate(facts: &Facts, path: &str, anode: i64) -> Result<GuardEffect, Stop> {
    if let Some(lam) = facts.one_at("syn.definition", path, anode)? {
        if facts.s(lam, "definition_kind")? == Some("lambda") {
            let lid = facts.id(lam)?;
            if let Some(uparam) = nth_param_name(facts, &lid, 0)? {
                let lnid = node_fact_id(facts, path, anode)?;
                if let Some(bnode) = child_node_by_role(facts, path, &lnid, "body")? {
                    if let Some(r) = facts.one_at("syn.reference", path, bnode)? {
                        if let Some(d) = facts.s(r, "dotted")? {
                            if d == format!("{uparam}.is_authenticated")
                                || d == format!("{uparam}.is_staff")
                                || d == format!("{uparam}.is_superuser")
                            {
                                return Ok(GuardEffect::Mandatory);
                            }
                        }
                    }
                    if let Some(c) = facts.one_at("syn.call", path, bnode)? {
                        if let Some(d) = facts.s(c, "dotted")? {
                            if d == format!("{uparam}.has_perm") {
                                let args = call_args(facts, c)?;
                                if let Some(a0) = positional_arg(facts, &args, 0)? {
                                    if let Some( vn) = arg_value_node(facts, a0)? {
                                        if str_literal_at(facts, path, vn)?.is_some_and(|s| !s.is_empty()) {
                                            return Ok(GuardEffect::Mandatory);
                                        }
                                    }
                                }
                            }
                            if d.starts_with(&format!("{uparam}.groups.filter")) && d.ends_with(".exists") {
                                return Ok(GuardEffect::Mandatory);
                            }
                        }
                    }
                }
            }
        }
    }
    Ok(GuardEffect::Unread("unread_decorator"))
}

fn has_mandatory_inbody_auth_denial_at_param<'a>(
    facts: &Facts<'a>,
    path: &str,
    mscope: &str,
    def: &'a Made,
    param_idx: usize,
) -> Result<bool, Stop> {
    let def_id = facts.id(def)?;
    let Some(req_param) = nth_param_name(facts, &def_id, param_idx)? else {
        return Ok(false);
    };
    let stmts = def_body_statements(facts, &def_id)?;
    let mut idx = 0;
    if stmts
        .get(idx)
        .is_some_and(|s| is_docstring_stmt(facts, path, s).unwrap_or(false))
    {
        idx += 1;
    }
    let Some(&first_st) = stmts.get(idx) else {
        return Ok(false);
    };
    if facts.s(first_st, "statement_class")? != Some("If") {
        return Ok(false);
    }
    let snode = facts.i(first_st, "node")?.ok_or(Stop)?;
    let snid = node_fact_id(facts, path, snode)?;
    let Some(test_node) = child_node_by_role(facts, path, &snid, "test")? else {
        return Ok(false);
    };
    let sid = facts.id(first_st)?;
    let body = stmt_children(facts, &sid, "body")?;
    let orelse = stmt_children(facts, &sid, "orelse")?;

    if is_negated_req_auth(facts, path, test_node, &req_param)? {
        return branch_returns_denial(facts, path, mscope, &body);
    }
    if is_positive_req_auth(facts, path, test_node, &req_param)? && !orelse.is_empty() {
        return branch_returns_denial(facts, path, mscope, &orelse);
    }
    Ok(false)
}

fn is_negated_req_auth(facts: &Facts, path: &str, test_node: i64, req_param: &str) -> Result<bool, Stop> {
    if let Some(cmp) = facts.one_at("pysyn.comparison", path, test_node)? {
        if facts.s(cmp, "test_form")? == Some("not") {
            if let Some(lid) = facts.s(cmp, "left")? {
                if let Some((_, lnode)) = resolve_node_id(facts, lid)? {
                    return is_positive_req_auth(facts, path, lnode, req_param);
                }
            }
        }
    }
    Ok(false)
}

fn is_positive_req_auth(facts: &Facts, path: &str, node: i64, req_param: &str) -> Result<bool, Stop> {
    if let Some(r) = facts.one_at("syn.reference", path, node)? {
        if let Some(d) = facts.s(r, "dotted")? {
            if d == format!("{req_param}.user.is_authenticated") {
                return Ok(true);
            }
        }
    }
    Ok(false)
}

fn is_not_authenticated_test(facts: &Facts, path: &str, test_node: i64) -> Result<bool, Stop> {
    if let Some(cmp) = facts.one_at("pysyn.comparison", path, test_node)? {
        if facts.s(cmp, "test_form")? == Some("not") {
            if let Some(lid) = facts.s(cmp, "left")? {
                if let Some((_, lnode)) = resolve_node_id(facts, lid)? {
                    if let Some(r) = facts.one_at("syn.reference", path, lnode)? {
                        if let Some(d) = facts.s(r, "dotted")? {
                            return Ok(d.ends_with(".user.is_authenticated"));
                        }
                    }
                }
            }
        }
    }
    Ok(false)
}

// ====================================================================================================
// DRF & URLCONF HELPERS
// ====================================================================================================

fn parse_api_view_methods<'a>(facts: &Facts<'a>, path: &str, call: &'a Made) -> Result<Vec<String>, Stop> {
    if let Some(ms) = parse_str_list_first_arg(facts, path, call)? {
        if !ms.is_empty() {
            return Ok(ms.into_iter().map(|s| s.to_ascii_uppercase()).collect());
        }
    }
    Ok(vec!["GET".to_string()])
}

fn parse_str_list_first_arg<'a>(facts: &Facts<'a>, path: &str, call: &'a Made) -> Result<Option<Vec<String>>, Stop> {
    let args = call_args(facts, call)?;
    let Some(a0) = positional_arg(facts, &args, 0)? else {
        return Ok(None);
    };
    let Some(anode) = arg_value_node(facts, a0)? else {
        return Ok(None);
    };
    let Some(lit) = facts.one_at("syn.literal", path, anode)? else {
        return Ok(None);
    };
    if !matches!(facts.s(lit, "literal_type")?, Some("list" | "tuple")) {
        return Ok(None);
    }
    let lid = facts.id(lit)?;
    let mut out = Vec::new();
    for item in literal_children(facts, path, &lid)? {
        if let Some(s) = facts.s(item, "value_str")? {
            out.push(s.to_string());
        } else {
            return Ok(None);
        }
    }
    Ok(Some(out))
}

fn parse_nonempty_list_arg<'a>(facts: &Facts<'a>, path: &str, call: &'a Made) -> Result<bool, Stop> {
    let args = call_args(facts, call)?;
    let Some(a0) = positional_arg(facts, &args, 0)? else {
        return Ok(false);
    };
    let Some(anode) = arg_value_node(facts, a0)? else {
        return Ok(false);
    };
    if let Some(lit) = facts.one_at("syn.literal", path, anode)? {
        if matches!(facts.s(lit, "literal_type")?, Some("list" | "tuple")) {
            return Ok(facts.i(lit, "items")?.unwrap_or(0) > 0);
        }
    }
    let anid = node_fact_id(facts, path, anode)?;
    let elts = child_nodes_by_role(facts, path, &anid, "elts")?;
    Ok(!elts.is_empty())
}

fn parse_drf_perm_call<'a>(
    facts: &Facts<'a>,
    path: &str,
    scope: &str,
    call: &'a Made,
    has_auth: bool,
) -> Result<Vec<GuardEffect>, Stop> {
    let args = call_args(facts, call)?;
    let Some(a0) = positional_arg(facts, &args, 0)? else {
        return Ok(vec![GuardEffect::Unread("unread_decorator")]);
    };
    let Some(anode) = arg_value_node(facts, a0)? else {
        return Ok(vec![GuardEffect::Unread("unread_decorator")]);
    };
    parse_drf_perm_container(facts, path, scope, anode, has_auth)
}

fn parse_drf_perm_container(
    facts: &Facts,
    path: &str,
    scope: &str,
    cnode: i64,
    has_auth: bool,
) -> Result<Vec<GuardEffect>, Stop> {
    if let Some(lit) = facts.one_at("syn.literal", path, cnode)? {
        if matches!(facts.s(lit, "literal_type")?, Some("list" | "tuple")) && facts.i(lit, "items")? == Some(0) {
            return Ok(Vec::new());
        }
    }
    let cnid = node_fact_id(facts, path, cnode)?;
    let elts = child_nodes_by_role(facts, path, &cnid, "elts")?;
    if elts.is_empty() {
        return Ok(vec![GuardEffect::Unread("unread_decorator")]);
    }
    let mut out = Vec::new();
    for enode in elts {
        if let Some(r) = facts.one_at("syn.reference", path, enode)? {
            let d = facts.s(r, "dotted")?.unwrap_or("");
            if let Some((om, on)) = resolve_import_origin(facts, path, scope, d)? {
                if om.starts_with("rest_framework") {
                    out.push(classify_drf_perm_dotted(&on, has_auth));
                    continue;
                }
            }
        }
        out.push(GuardEffect::Unread("unread_decorator"));
    }
    Ok(out)
}

fn find_drf_class_permissions<'a>(
    facts: &Facts<'a>,
    chain: &[(&str, &'a Made)],
    has_auth: bool,
) -> Result<Option<Vec<GuardEffect>>, Stop> {
    for &(cpath, cdef) in chain {
        let cscope = facts.s(cdef, "opens")?.ok_or(Stop)?;
        let mscope = module_scope(facts, cpath)?.ok_or(Stop)?;
        if !has_binding_in_scope(facts, cpath, cscope, "permission_classes")? {
            continue;
        }
        let Some(b) = bound_once(facts, cpath, cscope, "permission_classes")? else {
            return Ok(Some(vec![GuardEffect::Unread("unread_decorator")]));
        };
        let Some(sid) = facts.s(b, "statement")? else {
            return Ok(Some(vec![GuardEffect::Unread("unread_decorator")]));
        };
        let Some(st) = facts.by_id("syn.statement", sid)? else {
            return Ok(Some(vec![GuardEffect::Unread("unread_decorator")]));
        };
        let snode = facts.i(st, "node")?.ok_or(Stop)?;
        let snid = node_fact_id(facts, cpath, snode)?;
        let Some(vn) = child_node_by_role(facts, cpath, &snid, "value")? else {
            return Ok(Some(vec![GuardEffect::Unread("unread_decorator")]));
        };
        return Ok(Some(parse_drf_perm_container(facts, cpath, &mscope, vn, has_auth)?));
    }
    Ok(None)
}

fn find_class_list_nonempty<'a>(facts: &Facts<'a>, chain: &[(&str, &'a Made)], attr: &str) -> Result<Option<bool>, Stop> {
    for &(cpath, cdef) in chain {
        let cscope = facts.s(cdef, "opens")?.ok_or(Stop)?;
        if !has_binding_in_scope(facts, cpath, cscope, attr)? {
            continue;
        }
        let Some(b) = bound_once(facts, cpath, cscope, attr)? else {
            return Ok(None);
        };
        let Some(sid) = facts.s(b, "statement")? else { return Ok(None) };
        let Some(st) = facts.by_id("syn.statement", sid)? else { return Ok(None) };
        let snode = facts.i(st, "node")?.ok_or(Stop)?;
        let snid = node_fact_id(facts, cpath, snode)?;
        let Some(vn) = child_node_by_role(facts, cpath, &snid, "value")? else { return Ok(None) };
        if let Some(lit) = facts.one_at("syn.literal", cpath, vn)? {
            if matches!(facts.s(lit, "literal_type")?, Some("list" | "tuple")) {
                return Ok(Some(facts.i(lit, "items")?.unwrap_or(0) > 0));
            }
        }
        let vnid = node_fact_id(facts, cpath, vn)?;
        let elts = child_nodes_by_role(facts, cpath, &vnid, "elts")?;
        return Ok(Some(!elts.is_empty()));
    }
    Ok(None)
}

fn compute_listing_read(facts: &Facts) -> Result<&'static str, Stop> {
    if let Some(ss) = facts.of(super::settings_state::KIND).first().copied() {
        if facts.s(ss, "settings_read")? != Some("complete") {
            return Ok("settings_gap");
        }
    }
    if let Some(ls) = facts.of(super::listing_state::KIND).first().copied() {
        if facts.i(ls, "files_not_read")?.unwrap_or(0) > 0 {
            return Ok("file_gap");
        }
        if facts.i(ls, "imports_not_modelled")?.unwrap_or(0) > 0 {
            return Ok("import_gap");
        }
    }
    let gk = super::gap_kind(facts.kinds)?;
    for g in facts.of(gk) {
        if let Some(c) = facts.s(g, "construct")? {
            if LISTING_GAPS.contains(&c) {
                if c.contains("settings") || c.contains("declared_module") || c.contains("launcher") {
                    return Ok("settings_gap");
                }
                return Ok("walk_gap");
            }
        }
    }
    if facts.of(super::urlconf_list::KIND).is_empty() {
        return Ok("walk_gap");
    }
    Ok("complete")
}

// ====================================================================================================
// SHARED AST / FACT PRIMITIVES
// ====================================================================================================

fn pinned_release_of(facts: &Facts, pkg: &str) -> Result<Option<String>, Stop> {
    if super::kind_decl(facts.kinds, "pysyn.pinned_package").is_none() {
        return Ok(None);
    }
    for f in facts.of("pysyn.pinned_package") {
        if matches!(f.status, Status::Known) && facts.s(f, "package")? == Some(pkg) {
            if let Some(r) = facts.s(f, "release")? {
                return Ok(Some(r.to_string()));
            }
        }
    }
    Ok(None)
}

fn repo_shadows_top_package(facts: &Facts, _roots: &[String], top_pkg: &str) -> Result<bool, Stop> {
    let prefix = format!("{top_pkg}.");
    for m in facts.of("pysyn.module_name") {
        if let Some(mn) = facts.s(m, "module")? {
            if mn == top_pkg || mn.starts_with(&prefix) {
                return Ok(true);
            }
        }
    }
    Ok(false)
}

fn find_file_outcome<'a>(facts: &Facts<'a>, path: &str) -> Result<Option<&'a Made>, Stop> {
    for o in facts.of("syn.file_outcome") {
        if facts.s(o, "path")? == Some(path) {
            return Ok(Some(*o));
        }
    }
    Ok(None)
}

fn has_binding_in_scope(facts: &Facts, path: &str, scope: &str, name: &str) -> Result<bool, Stop> {
    for b in facts.of("syn.binding") {
        if facts.s(b, "path")? == Some(path)
            && facts.s(b, "scope")? == Some(scope)
            && facts.s(b, "name")? == Some(name)
        {
            return Ok(true);
        }
    }
    Ok(false)
}

fn bound_once<'a>(facts: &Facts<'a>, path: &str, scope: &str, name: &str) -> Result<Option<&'a Made>, Stop> {
    let mut found: Option<&Made> = None;
    for b in facts.of("syn.binding") {
        if facts.s(b, "path")? == Some(path)
            && facts.s(b, "scope")? == Some(scope)
            && facts.s(b, "name")? == Some(name)
            && facts.s(b, "via")? == Some("direct")
        {
            if found.is_some() {
                return Ok(None);
            }
            found = Some(*b);
        }
    }
    for bc in facts.of("syn.binding_count") {
        if facts.s(bc, "scope")? == Some(scope) && facts.s(bc, "name")? == Some(name) {
            if facts.i(bc, "count")? != Some(1) {
                return Ok(None);
            }
        }
    }
    Ok(found)
}

fn find_def_in_scope<'a>(
    facts: &Facts<'a>,
    path: &str,
    scope: &str,
    name: &str,
    def_kind: &str,
) -> Result<Option<&'a Made>, Stop> {
    let mut out: Option<&Made> = None;
    for d in facts.of("syn.definition") {
        if facts.s(d, "path")? == Some(path)
            && facts.s(d, "bound_in")? == Some(scope)
            && facts.s(d, "name")? == Some(name)
            && facts.s(d, "definition_kind")? == Some(def_kind)
        {
            if out.is_some() {
                return Ok(None);
            }
            out = Some(*d);
        }
    }
    Ok(out)
}

fn find_class_method<'a>(
    facts: &Facts<'a>,
    chain: &[(&'a str, &'a Made)],
    method_name: &str,
) -> Result<Option<(&'a str, &'a Made)>, Stop> {
    for &(cpath, cdef) in chain {
        let cscope = facts.s(cdef, "opens")?.ok_or(Stop)?;
        if let Some(mdef) = find_def_in_scope(facts, cpath, cscope, method_name, "function")? {
            return Ok(Some((cpath, mdef)));
        }
    }
    Ok(None)
}

fn find_all_class_methods<'a>(
    facts: &Facts<'a>,
    chain: &[(&'a str, &'a Made)],
    method_name: &str,
) -> Result<Vec<(&'a str, &'a Made)>, Stop> {
    let mut out = Vec::new();
    for &(cpath, cdef) in chain {
        let cscope = facts.s(cdef, "opens")?.ok_or(Stop)?;
        if let Some(mdef) = find_def_in_scope(facts, cpath, cscope, method_name, "function")? {
            out.push((cpath, mdef));
        }
    }
    Ok(out)
}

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
            let Some(b) = bound_once(facts, path, scope, name)? else {
                return Ok(Err("unread_view"));
            };
            let kind_word = if want_class { "class" } else { "function" };
            let kind_out = if want_class { "class_def" } else { "function_def" };
            match facts.s(b, "construct")? {
                Some("function_def") if !want_class => {
                    if let Some(d) = find_def_in_scope(facts, path, scope, name, kind_word)? {
                        let line = facts.i(d, "line")?.unwrap_or(0);
                        return Ok(Ok(ResolvedTarget {
                            def: d,
                            kind: kind_out,
                            path,
                            qualified: format!("{cur_module}.{name}"),
                            line,
                        }));
                    }
                }
                Some("class_def") if want_class => {
                    if let Some(d) = find_def_in_scope(facts, path, scope, name, kind_word)? {
                        let line = facts.i(d, "line")?.unwrap_or(0);
                        return Ok(Ok(ResolvedTarget {
                            def: d,
                            kind: kind_out,
                            path,
                            qualified: format!("{cur_module}.{name}"),
                            line,
                        }));
                    }
                }
                Some("import_from") => {
                    if let Some((tmod, orig)) = import_from_target(facts, cur_module, path, b, name)? {
                        return load_module_member_def(facts, roots, &tmod, &orig, want_class);
                    }
                    return Ok(Err("unread_import"));
                }
                _ => {}
            }
            Ok(Err("unread_view"))
        }
        [mod_alias, member] => {
            let Some(b) = bound_once(facts, path, scope, mod_alias)? else {
                return Ok(Err("unread_import"));
            };
            let bnode = facts.i(b, "node")?.ok_or(Stop)?;
            match facts.s(b, "construct")? {
                Some("import_from") => {
                    if let Some((base_mod, orig_sub)) = import_from_target(facts, cur_module, path, b, mod_alias)? {
                        let full_mod = if base_mod.is_empty() {
                            orig_sub
                        } else {
                            format!("{base_mod}.{orig_sub}")
                        };
                        return load_module_member_def(facts, roots, &full_mod, member, want_class);
                    }
                }
                Some("import" | "import_dotted_head") => {
                    for imp in facts.at("syn.import", path, bnode)? {
                        if facts.s(imp, "local")? == Some(mod_alias) {
                            if let Some(m) = facts.s(imp, "module")? {
                                return load_module_member_def(facts, roots, m, member, want_class);
                            }
                        }
                    }
                }
                _ => {}
            }
            Ok(Err("unread_import"))
        }
        _ => Ok(Err("unread_view")),
    }
}

fn load_module_member_def<'a>(
    facts: &Facts<'a>,
    roots: &[String],
    target_mod: &str,
    member: &str,
    want_class: bool,
) -> Result<Result<ResolvedTarget<'a>, &'static str>, Stop> {
    let mut found_path: Option<&str> = None;
    for m in facts.of("pysyn.module_name") {
        if facts.s(m, "module")? == Some(target_mod) {
            if let Some(p) = facts.s(m, "path")? {
                if roots.is_empty() || super::under_root(roots, p) || find_file_outcome(facts, p)?.is_some() {
                    if found_path.is_some() {
                        return Ok(Err("unread_import"));
                    }
                    found_path = Some(p);
                }
            }
        }
    }
    let Some(tpath) = found_path else {
        return Ok(Err("unread_import"));
    };
    let tscope = match check_repo_file_clean(facts, tpath)? {
        CleanFile::NotRead => return Ok(Err("unread_file")),
        CleanFile::StarOrDynamic => return Ok(Err("unread_import")),
        CleanFile::Clean(s) => s,
    };
    if bound_once(facts, tpath, &tscope, member)?.is_none() {
        return Ok(Err("unread_view"));
    }
    let kind_word = if want_class { "class" } else { "function" };
    let kind_out = if want_class { "class_def" } else { "function_def" };
    if let Some(d) = find_def_in_scope(facts, tpath, &tscope, member, kind_word)? {
        let line = facts.i(d, "line")?.unwrap_or(0);
        return Ok(Ok(ResolvedTarget {
            def: d,
            kind: kind_out,
            path: tpath,
            qualified: format!("{target_mod}.{member}"),
            line,
        }));
    }
    Ok(Err("unread_view"))
}

fn resolve_import_origin(
    facts: &Facts,
    path: &str,
    scope: &str,
    dotted: &str,
) -> Result<Option<(String, String)>, Stop> {
    let cur_mod = module_name_of_path(facts, path)?.unwrap_or("");
    let parts: Vec<&str> = dotted.split('.').collect();
    if parts.is_empty() {
        return Ok(None);
    }
    let head = parts[0];
    let Some(b) = bound_once(facts, path, scope, head)? else {
        return Ok(None);
    };
    let bnode = facts.i(b, "node")?.ok_or(Stop)?;
    match facts.s(b, "construct")? {
        Some("import_from") => {
            if let Some((tmod, orig)) = import_from_target(facts, cur_mod, path, b, head)? {
                if parts.len() == 1 {
                    return Ok(Some((tmod, orig)));
                }
                let mut full_mod = if tmod.is_empty() {
                    orig
                } else {
                    format!("{tmod}.{orig}")
                };
                for seg in &parts[1..parts.len() - 1] {
                    full_mod.push('.');
                    full_mod.push_str(seg);
                }
                return Ok(Some((full_mod, parts[parts.len() - 1].to_string())));
            }
        }
        Some("import" | "import_dotted_head") if parts.len() >= 2 => {
            for imp in facts.at("syn.import", path, bnode)? {
                if facts.s(imp, "local")? == Some(head) {
                    if let Some(m) = facts.s(imp, "module")? {
                        let base = if facts.s(imp, "form")? == Some("import_as") {
                            let mut s = m.to_string();
                            for seg in &parts[1..parts.len() - 1] {
                                s.push('.');
                                s.push_str(seg);
                            }
                            s
                        } else {
                            parts[..parts.len() - 1].join(".")
                        };
                        return Ok(Some((base, parts[parts.len() - 1].to_string())));
                    }
                }
            }
        }
        _ => {}
    }
    Ok(None)
}

fn import_from_target<'a>(
    facts: &Facts<'a>,
    cur_module: &str,
    path: &str,
    b: &'a Made,
    bound_name: &str,
) -> Result<Option<(String, String)>, Stop> {
    let Some(imp) = urls_read::from_import_at(facts, path, b, bound_name)? else {
        return Ok(None);
    };
    let orig_name = facts.s(imp, "imported")?.unwrap_or(bound_name);
    if let Some(target_mod) = urls_read::import_module(facts, path, imp)? {
        return Ok(Some((target_mod.to_string(), orig_name.to_string())));
    }
    let level = facts.i(imp, "level")?.unwrap_or(0);
    let rel_mod = facts.s(imp, "module")?.unwrap_or("");
    let resolved_mod = if level == 0 {
        if rel_mod.is_empty() {
            return Ok(None);
        }
        rel_mod.to_string()
    } else {
        let mut pkg_parts: Vec<&str> = cur_module.split('.').collect();
        if !path.ends_with("/__init__.py") && path != "__init__.py" && !pkg_parts.is_empty() {
            pkg_parts.pop();
        }
        for _ in 1..level {
            if !pkg_parts.is_empty() {
                pkg_parts.pop();
            }
        }
        let base = pkg_parts.join(".");
        if base.is_empty() {
            rel_mod.to_string()
        } else if rel_mod.is_empty() {
            base
        } else {
            format!("{base}.{rel_mod}")
        }
    };
    Ok(Some((resolved_mod, orig_name.to_string())))
}

fn literal_children<'a>(facts: &Facts<'a>, path: &str, parent_id: &str) -> Result<Vec<&'a Made>, Stop> {
    let mut items: Vec<(i64, &'a Made)> = Vec::new();
    for l in facts.of("syn.literal") {
        if facts.s(l, "path")? == Some(path) && facts.s(l, "parent")? == Some(parent_id) {
            if let Some(idx) = facts.i(l, "index")? {
                items.push((idx, *l));
            }
        }
    }
    items.sort_by_key(|(i, _)| *i);
    Ok(items.into_iter().map(|(_, l)| l).collect())
}

fn str_literal_at(facts: &Facts, path: &str, node: i64) -> Result<Option<String>, Stop> {
    if let Some(lit) = facts.one_at("syn.literal", path, node)? {
        if facts.s(lit, "literal_type")? == Some("str") {
            if let Some(s) = facts.s(lit, "value_str")? {
                return Ok(Some(s.to_string()));
            }
        }
    }
    Ok(None)
}

fn int_literal_at(facts: &Facts, path: &str, node: i64) -> Result<Option<i64>, Stop> {
    if let Some(lit) = facts.one_at("syn.literal", path, node)? {
        if facts.s(lit, "literal_type")? == Some("int") {
            return facts.i(lit, "value_int");
        }
    }
    Ok(None)
}

fn is_nonempty_perm_literal(facts: &Facts, path: &str, node: i64) -> Result<bool, Stop> {
    let Some(lit) = facts.one_at("syn.literal", path, node)? else {
        return Ok(false);
    };
    match facts.s(lit, "literal_type")? {
        Some("str") => Ok(facts.s(lit, "value_str")?.is_some_and(|s| !s.is_empty())),
        Some("tuple" | "list") => {
            let lid = facts.id(lit)?;
            let ch = literal_children(facts, path, &lid)?;
            Ok(!ch.is_empty()
                && ch
                    .iter()
                    .all(|c| facts.s(c, "value_str").ok().flatten().is_some_and(|s| !s.is_empty())))
        }
        _ => Ok(false),
    }
}

fn is_request_path_ref(facts: &Facts, path: &str, node: i64) -> Result<bool, Stop> {
    if let Some(r) = facts.one_at("syn.reference", path, node)? {
        if let Some(d) = facts.s(r, "dotted")? {
            return Ok(d.ends_with(".path") || d.ends_with(".path_info"));
        }
    }
    Ok(false)
}

fn body_mentions_request_path<'a>(facts: &Facts<'a>, path: &str, def: &'a Made) -> Result<bool, Stop> {
    let lo = facts.i(def, "line")?.unwrap_or(0);
    let hi = facts.i(def, "end_line")?.unwrap_or(0);
    for r in facts.of("syn.reference") {
        if facts.s(r, "path")? == Some(path) {
            let ln = facts.i(r, "line")?.unwrap_or(-1);
            if ln >= lo && ln <= hi {
                if let Some(d) = facts.s(r, "dotted")? {
                    if d.ends_with(".path")
                        || d.ends_with(".path_info")
                        || d.contains(".path.")
                        || d.contains(".path_info.")
                    {
                        return Ok(true);
                    }
                }
            }
        }
    }
    Ok(false)
}

fn body_mentions_auth_or_headers<'a>(facts: &Facts<'a>, path: &str, def: &'a Made) -> Result<bool, Stop> {
    let lo = facts.i(def, "line")?.unwrap_or(0);
    let hi = facts.i(def, "end_line")?.unwrap_or(0);
    for r in facts.of("syn.reference") {
        if facts.s(r, "path")? == Some(path) {
            let ln = facts.i(r, "line")?.unwrap_or(-1);
            if ln >= lo && ln <= hi {
                if let Some(d) = facts.s(r, "dotted")? {
                    if d.contains(".user")
                        || d.contains(".headers")
                        || d.contains(".META")
                        || d.contains(".COOKIES")
                        || d.contains(".session")
                        || d.contains(".auth")
                    {
                        return Ok(true);
                    }
                }
            }
        }
    }
    Ok(false)
}

fn body_mentions_attr<'a>(facts: &Facts<'a>, path: &str, def: &'a Made, attr: &str) -> Result<bool, Stop> {
    let lo = facts.i(def, "line")?.unwrap_or(0);
    let hi = facts.i(def, "end_line")?.unwrap_or(0);
    let suffix = format!(".{attr}");
    for r in facts.of("syn.reference") {
        if facts.s(r, "path")? == Some(path) {
            let ln = facts.i(r, "line")?.unwrap_or(-1);
            if ln >= lo && ln <= hi {
                if let Some(d) = facts.s(r, "dotted")? {
                    if d == attr || d.ends_with(&suffix) {
                        return Ok(true);
                    }
                }
            }
        }
    }
    Ok(false)
}

fn body_has_auth_denial_or_redirect<'a>(facts: &Facts<'a>, path: &str, mscope: &str, def: &'a Made) -> Result<bool, Stop> {
    let def_scope = facts.s(def, "opens")?.ok_or(Stop)?;
    for st in facts.of("syn.statement") {
        if facts.s(st, "path")? == Some(path) && facts.s(st, "scope")? == Some(def_scope) {
            if stmt_is_unconditional_denial(facts, path, mscope, st)? {
                return Ok(true);
            }
        }
    }
    Ok(false)
}

fn def_has_stmt_class<'a>(facts: &Facts<'a>, path: &str, def: &'a Made, want_cls: &str) -> Result<bool, Stop> {
    let def_scope = facts.s(def, "opens")?.ok_or(Stop)?;
    for st in facts.of("syn.statement") {
        if facts.s(st, "path")? == Some(path)
            && facts.s(st, "scope")? == Some(def_scope)
            && facts.s(st, "statement_class")? == Some(want_cls)
        {
            return Ok(true);
        }
    }
    Ok(false)
}

/// Foundation 1 Law 2: true iff `def` contains NO nested `Return` or `Raise` statement inside any
/// `If`/`For`/`While`/`Try`/`With` block (`owner_statement != Null`).
fn has_no_nested_exit<'a>(facts: &Facts<'a>, path: &str, def: &'a Made) -> Result<bool, Stop> {
    let def_scope = facts.s(def, "opens")?.ok_or(Stop)?;
    for st in facts.of("syn.statement") {
        if facts.s(st, "path")? == Some(path)
            && facts.s(st, "scope")? == Some(def_scope)
            && !matches!(facts.v(st, "owner_statement")?, Value::Null)
        {
            if matches!(facts.s(st, "statement_class")?, Some("Return" | "Raise")) {
                return Ok(false);
            }
        }
    }
    Ok(true)
}

fn wrapper_unconditionally_calls_view<'a>(facts: &Facts<'a>, path: &str, def: &'a Made, fn_param: &str) -> Result<bool, Stop> {
    if !has_no_nested_exit(facts, path, def)? {
        return Ok(false);
    }
    let stmts = def_body_statements(facts, &facts.id(def)?)?;
    let Some(&last_st) = stmts.last() else {
        return Ok(false);
    };
    for &earlier in &stmts[..stmts.len() - 1] {
        if matches!(facts.s(earlier, "statement_class")?, Some("Return" | "Raise")) {
            return Ok(false);
        }
    }
    if facts.s(last_st, "statement_class")? != Some("Return") {
        return Ok(false);
    }
    let snode = facts.i(last_st, "node")?.ok_or(Stop)?;
    let snid = node_fact_id(facts, path, snode)?;
    let Some(vn) = child_node_by_role(facts, path, &snid, "value")? else {
        return Ok(false);
    };
    let Some(call) = facts.one_at("syn.call", path, vn)? else {
        return Ok(false);
    };
    Ok(facts.s(call, "dotted")? == Some(fn_param))
}

fn wrapper_unconditionally_forwards_to_get_response<'a>(facts: &Facts<'a>, path: &str, def: &'a Made) -> Result<bool, Stop> {
    if !has_no_nested_exit(facts, path, def)? {
        return Ok(false);
    }
    let stmts = def_body_statements(facts, &facts.id(def)?)?;
    let Some(&last_st) = stmts.last() else {
        return Ok(false);
    };
    for &earlier in &stmts[..stmts.len() - 1] {
        if matches!(facts.s(earlier, "statement_class")?, Some("Return" | "Raise")) {
            return Ok(false);
        }
    }
    branch_returns_permit(facts, path, "__call__", &[last_st])
}

fn dispatch_unconditionally_calls_super<'a>(facts: &Facts<'a>, path: &str, def: &'a Made) -> Result<bool, Stop> {
    if !has_no_nested_exit(facts, path, def)? {
        return Ok(false);
    }
    let stmts = def_body_statements(facts, &facts.id(def)?)?;
    let Some(&last_st) = stmts.last() else {
        return Ok(false);
    };
    for &earlier in &stmts[..stmts.len() - 1] {
        if matches!(facts.s(earlier, "statement_class")?, Some("Return" | "Raise")) {
            return Ok(false);
        }
    }
    if facts.s(last_st, "statement_class")? != Some("Return") {
        return Ok(false);
    }
    let snode = facts.i(last_st, "node")?.ok_or(Stop)?;
    let snid = node_fact_id(facts, path, snode)?;
    let Some(vn) = child_node_by_role(facts, path, &snid, "value")? else {
        return Ok(false);
    };
    let Some(call) = facts.one_at("syn.call", path, vn)? else {
        return Ok(false);
    };
    if facts.s(call, "attr")? == Some("dispatch") && facts.s(call, "receiver_form")? == Some("call") {
        let outer_nid = node_fact_id(facts, path, vn)?;
        for e in facts.of("syn.enclosure") {
            if facts.s(e, "path")? == Some(path)
                && facts.s(e, "ancestor")? == Some(outer_nid.as_str())
                && facts.s(e, "role")? == Some("func")
                && facts.i(e, "distance")? == Some(2)
            {
                if let Some(inner_id) = facts.s(e, "inner")? {
                    if let Some((_, inode)) = resolve_node_id(facts, inner_id)? {
                        if let Some(icall) = facts.one_at("syn.call", path, inode)? {
                            if facts.s(icall, "dotted")? == Some("super") {
                                return Ok(true);
                            }
                        }
                    }
                }
            }
        }
    }
    Ok(false)
}

fn class_has_nonempty_perm_attr<'a>(facts: &Facts<'a>, chain: &[(&str, &'a Made)]) -> Result<bool, Stop> {
    for &(cpath, cdef) in chain {
        let cscope = facts.s(cdef, "opens")?.ok_or(Stop)?;
        if !has_binding_in_scope(facts, cpath, cscope, "permission_required")? {
            continue;
        }
        let Some(b) = bound_once(facts, cpath, cscope, "permission_required")? else {
            return Ok(false);
        };
        let Some(sid) = facts.s(b, "statement")? else { return Ok(false) };
        let Some(st) = facts.by_id("syn.statement", sid)? else { return Ok(false) };
        let snode = facts.i(st, "node")?.ok_or(Stop)?;
        let snid = node_fact_id(facts, cpath, snode)?;
        let Some(vn) = child_node_by_role(facts, cpath, &snid, "value")? else { return Ok(false) };
        return is_nonempty_perm_literal(facts, cpath, vn);
    }
    Ok(false)
}

fn arg_value_node<'a>(facts: &Facts<'a>, arg: &'a Made) -> Result<Option<i64>, Stop> {
    if let Some(vid) = facts.s(arg, "value")? {
        if let Some((_, vnode)) = resolve_node_id(facts, vid)? {
            return Ok(Some(vnode));
        }
    }
    facts.i(arg, "node")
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

fn child_nodes_by_role(facts: &Facts, path: &str, ancestor_nid: &str, role: &str) -> Result<Vec<i64>, Stop> {
    if ancestor_nid.is_empty() {
        return Ok(Vec::new());
    }
    let mut items: Vec<(i64, i64)> = Vec::new();
    for e in facts.of("syn.enclosure") {
        if facts.s(e, "path")? == Some(path)
            && facts.s(e, "ancestor")? == Some(ancestor_nid)
            && facts.s(e, "role")? == Some(role)
            && facts.i(e, "distance")? == Some(1)
        {
            let idx = facts.i(e, "field_index")?.unwrap_or(0);
            if let Some(inner_id) = facts.s(e, "inner")? {
                if let Some((_, inode)) = resolve_node_id(facts, inner_id)? {
                    items.push((idx, inode));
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
        if facts.s(a, "call")? == Some(cid.as_str()) {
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

fn nth_param_name(facts: &Facts, def_id: &str, idx: usize) -> Result<Option<String>, Stop> {
    let mut ps: Vec<(i64, String)> = Vec::new();
    for p in facts.of("syn.parameter") {
        if facts.s(p, "definition")? == Some(def_id) {
            if let (Some(i), Some(n)) = (facts.i(p, "index")?, facts.s(p, "name")?) {
                ps.push((i, n.to_string()));
            }
        }
    }
    ps.sort_by_key(|(i, _)| *i);
    Ok(ps.into_iter().nth(idx).map(|(_, n)| n))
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

fn is_docstring_stmt<'a>(facts: &Facts<'a>, path: &str, st: &'a Made) -> Result<bool, Stop> {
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
mod tests {
    use super::*;

    #[test]
    fn subsumption_and_terminal_rules_unit_tests() {
        // Honest 1: [deny "/admin/*", permit "/public/*", deny "/*"] -> holds
        let h1 = evaluate_chain_rules(
            "mw:0".to_string(),
            "middleware",
            Some("webapp/middleware.py".to_string()),
            Some(5),
            &[
                ChainRule {
                    action: RuleAction::Deny,
                    pattern: ChainPattern::Glob("/admin/*".to_string()),
                    line: Some(7),
                },
                ChainRule {
                    action: RuleAction::Permit,
                    pattern: ChainPattern::Glob("/public/*".to_string()),
                    line: Some(8),
                },
                ChainRule {
                    action: RuleAction::Deny,
                    pattern: ChainPattern::Glob("/*".to_string()),
                    line: Some(9),
                },
            ],
            false,
        );
        assert_eq!(h1.chain_state, "holds");

        // Break 1: [permit "/api/*", deny "/api/admin/*", deny "/*"] -> disproven_subsumed (rule 0 -> rule 1)
        let b1 = evaluate_chain_rules(
            "mw:0".to_string(),
            "middleware",
            Some("webapp/middleware.py".to_string()),
            Some(5),
            &[
                ChainRule {
                    action: RuleAction::Permit,
                    pattern: ChainPattern::Glob("/api/*".to_string()),
                    line: Some(7),
                },
                ChainRule {
                    action: RuleAction::Deny,
                    pattern: ChainPattern::Glob("/api/admin/*".to_string()),
                    line: Some(8),
                },
                ChainRule {
                    action: RuleAction::Deny,
                    pattern: ChainPattern::Glob("/*".to_string()),
                    line: Some(9),
                },
            ],
            false,
        );
        assert_eq!(b1.chain_state, "disproven_subsumed");
        assert_eq!(b1.permit_index, Some(0));
        assert_eq!(b1.deny_index, Some(1));
        assert_eq!(b1.permit_line, Some(7));
        assert_eq!(b1.deny_line, Some(8));

        // Break 2: [permit "/public/*", deny "/admin/*"] with no terminal rule -> disproven_no_terminal
        let b2 = evaluate_chain_rules(
            "mw:0".to_string(),
            "middleware",
            Some("webapp/middleware.py".to_string()),
            Some(5),
            &[
                ChainRule {
                    action: RuleAction::Permit,
                    pattern: ChainPattern::Glob("/public/*".to_string()),
                    line: Some(7),
                },
                ChainRule {
                    action: RuleAction::Deny,
                    pattern: ChainPattern::Glob("/admin/*".to_string()),
                    line: Some(8),
                },
            ],
            false,
        );
        assert_eq!(b2.chain_state, "disproven_no_terminal");

        // Segment-boundary prefix("/api") does NOT subsume exact("/api_v2/users"), DOES subsume exact("/api/users")
        assert_eq!(
            pattern_subsumes(
                &ChainPattern::Prefix("/api".to_string()),
                &ChainPattern::Exact("/api_v2/users".to_string())
            ),
            Subsumption::No
        );
        assert_eq!(
            pattern_subsumes(
                &ChainPattern::Prefix("/api".to_string()),
                &ChainPattern::Exact("/api/users".to_string())
            ),
            Subsumption::Yes
        );

        // Non-disjoint unlowered regex -> Undecided -> unread_chain (never guesses holds!)
        let amb = evaluate_chain_rules(
            "mw:0".to_string(),
            "middleware",
            None,
            None,
            &[
                ChainRule {
                    action: RuleAction::Permit,
                    pattern: ChainPattern::Regex("^/api/(v1|v2)/.*".to_string()),
                    line: Some(1),
                },
                ChainRule {
                    action: RuleAction::Deny,
                    pattern: ChainPattern::Exact("/api/v1/admin".to_string()),
                    line: Some(2),
                },
                ChainRule {
                    action: RuleAction::Deny,
                    pattern: ChainPattern::Glob("/**".to_string()),
                    line: Some(3),
                },
            ],
            false,
        );
        assert_eq!(amb.chain_state, "unread_chain");

        // Route converter normalization: `/items/<int:pk>/` -> `/items/{pk}/`
        assert_eq!(normalize_route_pattern("items/<int:pk>/"), "/items/{pk}/");
        assert_eq!(normalize_route_pattern("/sitemap-<section>.xml"), "/sitemap-{section}.xml");
    }
}
