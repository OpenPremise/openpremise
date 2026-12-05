//! THE ASKING LINE over the shared readings and the Django answer-dependency rule, a closed statement over the Python
//! half's facts alone (`syn.call`, `syn.call_argument`, `syn.binding_site`, `syn.binding`, `syn.binding_count`,
//! `syn.import`, `syn.import_target`, `syn.reference`, `syn.enclosure`, `syn.decorator`, `syn.scope`, `syn.definition`,
//! `syn.parameter`, `syn.statement`, `syn.literal`, `syn.dynamic_site`, `syn.gap`, `pysyn.module_name`, and
//! `pysyn.scope_declaration`): no new fact kind. For each view the URL group credits it returns the word
//! `decorators_read` takes in place of `complete`, or none where the line withholds nothing. Every Django decision —
//! both holding views and unguarded failing views — passes through this one gate.
//!
//! 1. THE CUT (`seed_and_store`): preserves the existing reach-seed-plus-store cut over read modules (skipping pure
//!    read-only `getattr(obj, "<non-dunder literal>", ...)` sites so ordinary reads never trigger the cut).
//! 2. CREDITED BINDING READINGS: each view's definition binding, its credited decorator bindings (where all decorators
//!    on the definition are credited), and any matched in-body answering callable binding pass through `writes::stores`,
//!    `writes::handings`, `load_used`, and `reach::reach`.
//! 3. THE CLOSED REFLECTIVE GATEWAY LIST:
//!      - wider-than-fact Python gaps withholding `syn.dynamic_site`, `syn.reference`, `syn.call`, or `syn.import`;
//!      - `syn.dynamic_site` outside `compile_call`, `dunder_all_use`, and `getattr_call` on a non-dunder literal;
//!      - unshadowed loads/calls of `setattr`, `delattr`, `exec`, `eval`, `vars`, `globals`, `locals`, `__import__`,
//!        or `type` (comparing lexical scope);
//!      - imports/uses of `sys.modules`, `importlib` dynamic imports, or `builtins`;
//!      - reflective dunder attributes reaching a class, module table, function globals/closure/code/defaults, or
//!        attribute-mutation dunders.
//! 4. THE THINGS AND THE USES THE READER READS (NO BLANKET STORE TEST):
//!    Tracks only what the answer rests on — the view, the guard and what it calls, the URL listing (`urlpatterns`),
//!    the settings sequences and guarded settings keys, URLconf error handlers for raised denials, and every module,
//!    package, library module/class/function, and settings object through which one of them is reached. Any store,
//!    call, or deletion touching none of those things and standing at no reflective gateway leaves the answer plain.
//!    Code that runs at import is a module's top level and every class body in it. A settings-module import-time call
//!    bears on the answer only where it takes, yields, or could reach a sequence the reader reads.
//! 5. VIEW PARAMETER DEFAULTS: allows literal defaults and plain module-level closed-literal constants (`DEFAULT = 1`);
//!    withholds call defaults and other non-literal default expressions.
//!
//! The modules the answer reads are the accepted `.py` files of the input.

use std::collections::{BTreeMap, BTreeSet};

use super::{gap_kind, module_scope, operands, span, str_v, Facts, ACCEPTED};
use crate::json::Value;
use crate::pysyn::reach::{self, HANDS_BACK_BUILTINS, REACH_ATTRIBUTES, REACH_BUILTINS, REACH_MODULES};
use crate::pysyn::writes::{self, Lists, STDLIB_W2B};
use crate::trunk::step::{self, Made, PyInput, Status, Stop};

/// The words `decorators_read` takes in place of `complete`, each a reason the scope reader words.
pub(super) const CUT: &str = "seed_and_store";
pub(super) const STORE_OUTSIDE: &str = "store_outside";
pub(super) const PARTS_USED: &str = "parts_used";
pub(super) const HANDED_ON: &str = "handed_on";
pub(super) const NAME_USED: &str = "name_used";

/// Django's part of W2b: what the release reads off a view.
const DJANGO_W2B: [&str; 13] = [
    "view_class",
    "_non_atomic_requests",
    "csrf_exempt",
    "login_required",
    "login_url",
    "redirect_field_name",
    "should_append_slash",
    "func",
    "get_absolute_url",
    "__func__",
    "__code__",
    "co_flags",
    "_is_coroutine_marker",
];

/// OFF Django's W2b: names the release reads off a view only to name it.
const W2B_OFF: [&str; 3] = ["__name__", "__module__", "__qualname__"];

/// The registration forms.
const REGISTRATION: [&str; 3] = ["path", "re_path", "url"];

/// Python syntax kinds whose wider-than-fact gaps can hide a gateway, import, reference, or call.
const GATEWAY_GAP_KINDS: [&str; 4] = ["syn.dynamic_site", "syn.reference", "syn.call", "syn.import"];

/// Python syntax kinds checked at the exact `(path, scope, name)` before granting a lexical shadow exception.
const EXCEPTION_GATE_KINDS: [&str; 5] = [
    "syn.binding",
    "syn.binding_site",
    "syn.binding_count",
    "syn.scope",
    "syn.parameter",
];

/// Closed list of `sys` reflective attributes inside the Python half's gateway list.
const SYS_GATEWAY_ATTRS: [&str; 1] = ["modules"];

/// Closed list of reflective gateway modules inside the Python half's gateway list.
const GATEWAY_MODULES: [&str; 1] = ["builtins"];

/// Closed list of reflective gateway builtin names whose unshadowed load/call withholds.
const GATEWAY_BUILTINS: [&str; 9] = [
    "setattr",
    "delattr",
    "exec",
    "eval",
    "vars",
    "globals",
    "locals",
    "__import__",
    "type",
];

/// Closed list of reflective dunder attributes reaching a class, module namespace, function internals, or
/// attribute-mutation hooks. Ordinary metadata names (`__file__`, `__name__`, `__qualname__`, `__module__`,
/// `__doc__`, `__all__`, `__init__`) are intentionally outside this list.
const GATEWAY_DUNDERS: [&str; 17] = [
    "__class__",
    "__bases__",
    "__subclasses__",
    "__mro__",
    "__dict__",
    "__globals__",
    "__builtins__",
    "__closure__",
    "__code__",
    "__defaults__",
    "__kwdefaults__",
    "__func__",
    "__self__",
    "__setattr__",
    "__delattr__",
    "__getattribute__",
    "__import__",
];

/// Settings names the reader reads (sequences and guarded settings keys).
const SETTINGS_GUARDED_NAMES: [&str; 8] = [
    "MIDDLEWARE",
    "AUTHENTICATION_BACKENDS",
    "SESSION_ENGINE",
    "ROOT_URLCONF",
    "INSTALLED_APPS",
    "ALLOWED_HOSTS",
    "LOGIN_URL",
    "SECRET_KEY",
];

/// In-place mutating list methods resolved on `urlpatterns` and guarded list settings.
const LIST_MUTATORS: [&str; 8] = ["append", "extend", "insert", "clear", "pop", "remove", "reverse", "sort"];

/// Plain call methods on the `logging` module (direct call callees only).
const LOGGING_CALL_METHODS: [&str; 7] = ["getLogger", "debug", "info", "warning", "error", "critical", "exception"];

/// Plain numeric log-level constants on `logging`.
const LOGGING_LEVEL_CONSTS: [&str; 7] = ["DEBUG", "INFO", "WARNING", "WARN", "ERROR", "CRITICAL", "NOTSET"];

/// In-place mutating methods on `os.environ`.
const OS_ENVIRON_MUTATORS: [&str; 4] = ["update", "clear", "pop", "popitem"];

/// Environment keys that select Django settings or Python module resolution; mutations to other literal keys
/// (such as `TZ`, `LC_ALL`, or `APP_ENV`) do not affect the Django answer.
const ENV_RELEVANT_KEYS: [&str; 4] = ["DJANGO_SETTINGS_MODULE", "PYTHONPATH", "PYTHONHOME", "PYTHONNOUSERSITE"];

/// Pure read-only builtins allowed inside an independent local settings helper.
const PURE_SETTINGS_BUILTINS: [&str; 16] = [
    "str", "int", "float", "bool", "bytes", "len", "tuple", "list", "dict", "set", "frozenset", "min", "max",
    "sorted", "abs", "round",
];

fn span_within(inner: [Option<i64>; 4], outer: [Option<i64>; 4]) -> bool {
    match (inner, outer) {
        ([Some(il), Some(ic), Some(iel), Some(iec)], [Some(ol), Some(oc), Some(oel), Some(oec)]) => {
            (il, ic) >= (ol, oc) && (iel, iec) <= (oel, oec)
        }
        _ => false,
    }
}

/// Whether an attribute store `fq` under `django.*` writes non-dunder metadata onto a leaf callable object
/// (e.g. `django.contrib.auth.decorators.login_required.note = 'off'` or `login_required.tag = 1`), rather than
/// replacing a module binding (`decorators.login_required = ...`), class attribute (`AnonymousUser.is_authenticated`),
/// or `django.conf.settings` attribute. Writing metadata onto a leaf function does not establish disabling the guard.
fn is_metadata_store_on_django_callable(fq: &str) -> bool {
    let Some((parent, attr)) = fq.rsplit_once('.') else {
        return false;
    };
    if attr.starts_with("__") && attr.ends_with("__") {
        return false;
    }
    if parent == "django.conf.settings" || is_django_module_itself(parent) {
        return false;
    }
    // A class attribute mutation (e.g. `AnonymousUser.is_authenticated`, `HttpResponseForbidden.status_code`,
    // `LoginRequiredMiddleware.process_view`) has an uppercase class name as parent's last segment.
    let parent_last = parent.rsplit('.').next().unwrap_or("");
    if parent_last.as_bytes().first().is_some_and(|b| b.is_ascii_uppercase()) {
        return false;
    }
    // Parent is a lowercase leaf callable under a Django module (e.g. `django.contrib.auth.decorators.login_required`).
    parent.contains('.')
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
enum EnvEffect {
    /// Established mutation of a Django-settings or Python-import environment key (outcome 2).
    RelevantWrite,
    /// Relevant effect could not be ruled out statically (uninvoked alias or dynamic key; outcome 3).
    Unread,
    /// An established call with a parameter for its affected key or mapping.
    Conditional,
    /// Established mutation of an unrelated literal environment key (e.g. `TZ`, `APP_ENV`; stays plain).
    Unrelated,
}

fn env_parameter<'a>(
    facts: &Facts<'a>,
    ix: &GateIndex<'a>,
    call: &'a Made,
    argument: &'a Made,
) -> Result<bool, Stop> {
    if argument.status != Status::Known || facts.s(argument, "form")? != Some("name") {
        return Ok(false);
    }
    let (Some(scope), Some(name)) = (facts.s(call, "scope")?, facts.s(argument, "dotted")?)
    else {
        return Ok(false);
    };
    let Some([binding]) = ix.bindings_by_scope_name.get(&(scope, name)).map(Vec::as_slice) else {
        return Ok(false);
    };
    Ok(binding.status == Status::Known && facts.s(binding, "construct")? == Some("parameter"))
}

/// Classify a reference `r` resolving to `os.putenv`, `os.unsetenv`, or `os.environ.<mutator>` by checking both
/// direct invocation (`call_of_callee`) and the affected environment key(s).
fn classify_env_mutator<'a>(
    facts: &Facts<'a>,
    ix: &GateIndex<'a>,
    path: &'a str,
    r: &'a Made,
    fq: &str,
) -> Result<EnvEffect, Stop> {
    let Some(call) = call_of_callee(facts, ix, r)? else {
        // Not directly invoked (e.g. `fn = os.putenv` handed on / aliased): unread (outcome 3), not (2).
        return Ok(EnvEffect::Unread);
    };
    if !matches!(call.status, Status::Known) {
        return Ok(EnvEffect::Unread);
    }
    let (Some(pos_count), Some(kw_count)) = (facts.i(call, "positional")?, facts.i(call, "keywords")?) else {
        return Ok(EnvEffect::Unread);
    };
    let no_stars = facts.b(call, "has_star")? == Some(false) && facts.b(call, "has_double_star")? == Some(false);
    if fq == "os.environ.clear" {
        return Ok(if no_stars && pos_count == 0 && kw_count == 0 {
            EnvEffect::RelevantWrite
        } else {
            EnvEffect::Unread
        });
    }
    if fq == "os.environ.popitem" {
        return Ok(EnvEffect::Unread);
    }
    let call_id = facts.id(call)?;
    let mut call_args: Vec<&Made> = Vec::new();
    for a in facts.of("syn.call_argument") {
        if facts.s(a, "path")? == Some(path) && facts.s(a, "call")? == Some(call_id.as_str()) {
            call_args.push(*a);
        }
    }
    if call_args.len() as i64 != pos_count + kw_count {
        return Ok(EnvEffect::Unread);
    }
    if matches!(fq, "os.putenv" | "os.unsetenv" | "os.environ.pop") {
        // Validate exact invocation arity before equating recognized call+key with a write or unrelated write:
        // `os.putenv(key, value)` takes 2 positionals, `os.unsetenv(key)` takes 1, `os.environ.pop(key[, default])` 1..=2.
        let valid_arity = no_stars
            && kw_count == 0
            && match fq {
                "os.putenv" => pos_count == 2,
                "os.unsetenv" => pos_count == 1,
                "os.environ.pop" => matches!(pos_count, 1 | 2),
                _ => false,
            };
        if !valid_arity {
            return Ok(EnvEffect::Unread);
        }
        if fq == "os.putenv" && !text_environment_value(facts, &call_args)? {
            return Ok(EnvEffect::Unread);
        }
        let key_arg = call_args.iter().copied().find(|a| {
            facts.i(a, "position").ok().flatten() == Some(0) && facts.s(a, "keyword").ok().flatten().is_none()
        });
        let Some(ka) = key_arg else {
            return Ok(EnvEffect::Unread);
        };
        if matches!(ka.status, Status::Known) && facts.s(ka, "form")? == Some("literal") {
            if let Some(lid) = facts.s(ka, "literal")? {
                if let Some(lit) = facts.by_id("syn.literal", lid)? {
                    if matches!(lit.status, Status::Known) && facts.s(lit, "literal_type")? == Some("str") {
                        if let Some(k) = facts.s(lit, "value_str")? {
                            return Ok(if ENV_RELEVANT_KEYS.contains(&k) {
                                EnvEffect::RelevantWrite
                            } else {
                                EnvEffect::Unrelated
                            });
                        }
                    }
                }
            }
        }
        if (call_args.len() == 1 || text_environment_value(facts, &call_args)?)
            && env_parameter(facts, ix, call, ka)?
        {
            return Ok(EnvEffect::Conditional);
        }
        return Ok(EnvEffect::Unread);
    }
    if fq == "os.environ.update" {
        // `os.environ.update([m, ]**kwargs)` accepts at most 1 positional mapping; validate invocation before
        // equating any keyword or dict entry with a relevant write.
        if !no_stars || pos_count > 1 {
            return Ok(EnvEffect::Unread);
        }
        if let [mapping] = call_args.as_slice()
            && pos_count == 1
            && kw_count == 0
            && env_parameter(facts, ix, call, mapping)?
        {
            return Ok(EnvEffect::Conditional);
        }
        let mut has_relevant = false;
        let mut has_unread = false;
        let mut pos_invalid_or_unread = false;
        for a in &call_args {
            if !matches!(a.status, Status::Known)
                || facts.b(a, "is_star")? != Some(false)
                || facts.b(a, "is_double_star")? != Some(false)
            {
                has_unread = true;
                continue;
            }
            if let Some(kw) = facts.s(a, "keyword")? {
                if ENV_RELEVANT_KEYS.contains(&kw) {
                    has_relevant = true;
                }
                continue;
            }
            // Positional argument to `os.environ.update(...)`: must be a known dict literal to validate invocation.
            if matches!(facts.s(a, "form")?, Some("literal" | "container_literal")) {
                if let Some(lid) = facts.s(a, "literal")? {
                    if let Some(lit) = facts.by_id("syn.literal", lid)? {
                        if matches!(lit.status, Status::Known) && facts.s(lit, "literal_type")? == Some("dict") {
                            let expected_items = facts.i(lit, "items")?.unwrap_or(-1);
                            if facts.b(lit, "has_spread")? != Some(false) || expected_items < 0 {
                                pos_invalid_or_unread = true;
                                has_unread = true;
                                continue;
                            }
                            let mut known_key_slots: BTreeSet<i64> = BTreeSet::new();
                            let mut bare_key_lits = 0i64;
                            for child in facts.of("syn.literal") {
                                if facts.s(child, "path")? != Some(path) || facts.s(child, "parent")? != Some(lid) {
                                    continue;
                                }
                                if let Some(idx) = facts.i(child, "index")? {
                                    // Dict value entry carries `key_str` and `key_form`.
                                    if let Some(ks) = facts.s(child, "key_str")? {
                                        if ENV_RELEVANT_KEYS.contains(&ks) {
                                            has_relevant = true;
                                        }
                                        if facts.s(child, "key_form")? == Some("literal") {
                                            known_key_slots.insert(idx);
                                        } else {
                                            has_unread = true;
                                        }
                                    } else {
                                        has_unread = true;
                                    }
                                } else if facts.s(child, "literal_type")? == Some("str") {
                                    // Dict key literal itself (emitted with `parent == dict_id, index == None`).
                                    if let Some(ks) = facts.s(child, "value_str")? {
                                        if ENV_RELEVANT_KEYS.contains(&ks) {
                                            has_relevant = true;
                                        }
                                        bare_key_lits += 1;
                                    }
                                }
                            }
                            if (known_key_slots.len() as i64) < expected_items && bare_key_lits < expected_items {
                                has_unread = true;
                            }
                            continue;
                        }
                    }
                }
            }
            pos_invalid_or_unread = true;
            has_unread = true;
        }
        return Ok(if pos_invalid_or_unread {
            EnvEffect::Unread
        } else if has_relevant {
            EnvEffect::RelevantWrite
        } else if has_unread {
            EnvEffect::Unread
        } else {
            EnvEffect::Unrelated
        });
    }
    Ok(EnvEffect::Unread)
}

fn text_environment_value<'a>(facts: &Facts<'a>, arguments: &[&'a Made]) -> Result<bool, Stop> {
    for &arg in arguments {
        if facts.i(arg, "position")? != Some(1) || arg.status != Status::Known {
            continue;
        }
        if let Some(literal) = facts.s(arg, "literal")?
            && let Some(value) = facts.by_id("syn.literal", literal)?
            && value.status == Status::Known
            && let Some(text) = facts.s(value, "value_str")?
        {
            return Ok(!text.contains('\0'));
        }
    }
    Ok(false)
}

/// Django library module prefixes whose symbols are decorators credited only in decorator lists.
const DJANGO_DECORATOR_PREFIXES: [&str; 4] = [
    "django.contrib.auth.decorators.",
    "django.contrib.admin.views.decorators.",
    "django.views.decorators.",
    "django.utils.decorators.",
];

/// Django library module prefixes whose symbols are URL constructors credited as direct call callees.
const DJANGO_URL_CONSTRUCTOR_NAMES: [&str; 4] = [
    "django.urls.path",
    "django.urls.re_path",
    "django.urls.url",
    "django.urls.include",
];

/// Django library module prefixes whose symbols are response/redirect/exception callables credited as direct call
/// callees or raise targets.
const DJANGO_CALLABLE_PREFIXES: [&str; 4] = [
    "django.http.",
    "django.shortcuts.",
    "django.core.exceptions.",
    "django.contrib.auth.views.",
];

/// Known Django response constructors, default HTTP status, safe positional slots (before any positional `status`),
/// required parameter slots (no default in Django 5.2), and allowed keyword names for URLconf error-handler reading.
struct ErrorHandlerCtor {
    fq: &'static str,
    default_status: i64,
    pos_slots: &'static [&'static str],
    required_slots: &'static [&'static str],
    allowed_kws: &'static [&'static str],
}

const HTTP_RESP_KWS: &[&str] = &["content", "content_type", "status", "reason", "charset", "headers"];
const RENDER_KWS: &[&str] = &["request", "template_name", "context", "content_type", "status", "using"];
const JSON_RESP_KWS: &[&str] = &["data", "safe", "content_type", "status", "reason", "charset", "headers"];

const ERROR_HANDLER_RESPONSES: [ErrorHandlerCtor; 7] = [
    ErrorHandlerCtor {
        fq: "django.shortcuts.render",
        default_status: 200,
        pos_slots: &["request", "template_name", "context"],
        required_slots: &["request", "template_name"],
        allowed_kws: RENDER_KWS,
    },
    ErrorHandlerCtor {
        fq: "django.http.HttpResponse",
        default_status: 200,
        pos_slots: &["content"],
        required_slots: &[],
        allowed_kws: HTTP_RESP_KWS,
    },
    ErrorHandlerCtor {
        fq: "django.http.JsonResponse",
        default_status: 200,
        pos_slots: &["data"],
        required_slots: &["data"],
        allowed_kws: JSON_RESP_KWS,
    },
    ErrorHandlerCtor {
        fq: "django.http.HttpResponseForbidden",
        default_status: 403,
        pos_slots: &["content"],
        required_slots: &[],
        allowed_kws: HTTP_RESP_KWS,
    },
    ErrorHandlerCtor {
        fq: "django.http.HttpResponseNotFound",
        default_status: 404,
        pos_slots: &["content"],
        required_slots: &[],
        allowed_kws: HTTP_RESP_KWS,
    },
    ErrorHandlerCtor {
        fq: "django.http.HttpResponseBadRequest",
        default_status: 400,
        pos_slots: &["content"],
        required_slots: &[],
        allowed_kws: HTTP_RESP_KWS,
    },
    ErrorHandlerCtor {
        fq: "django.http.HttpResponseServerError",
        default_status: 500,
        pos_slots: &["content"],
        required_slots: &[],
        allowed_kws: HTTP_RESP_KWS,
    },
];

/// Known Django library modules/packages that are themselves containers/modules (not leaf callables).
const DJANGO_MODULE_NAMES: [&str; 17] = [
    "django",
    "django.conf",
    "django.contrib",
    "django.contrib.auth",
    "django.contrib.auth.decorators",
    "django.contrib.auth.middleware",
    "django.contrib.auth.models",
    "django.contrib.auth.views",
    "django.contrib.sessions",
    "django.contrib.sessions.middleware",
    "django.core",
    "django.core.exceptions",
    "django.http",
    "django.shortcuts",
    "django.urls",
    "django.utils",
    "django.utils.decorators",
];

/// Additional Django sub-packages that are containers/modules.
const DJANGO_EXTRA_MODULE_NAMES: [&str; 2] = [
    "django.views",
    "django.views.decorators",
];
const DJANGO_VIEWS_DEC_HTTP: &str = "django.views.decorators.http";

/// One credited view as the line asks of it.
pub(super) struct Asked<'a> {
    pub id: String,
    pub path: &'a str,
    pub def_id: &'a str,
    pub qualified: &'a str,
    pub line: i64,
    pub name: &'a str,
    pub guard_on_def: bool,
    pub has_uncredited_decorators: bool,
    pub fails_candidate: bool,
    pub inbody_default_caught: bool,
    pub inbody_answer_local: Option<String>,
    pub inbody_error_handler: Option<(&'static str, i64)>,
    pub logging_assumptions: Vec<super::WithheldSite<'a>>,
}

/// How a credited binding's loads are permitted to appear inside its defining module.
#[derive(Clone, Copy, PartialEq, Eq)]
enum LoadRule {
    /// Decorated view function: allowed in a decorator list, as a URL registration argument, or as a direct call
    /// callee (call enters guard).
    ViewGuarded,
    /// Unguarded view function: allowed in a decorator list or as a URL registration argument.
    ViewUnguarded,
    /// A class can form a resolved as_view target or a class base.
    ClassGuarded,
    /// Credited decorator binding: allowed directly in a decorator list or as the callee of a call whose own parent
    /// is a decorator list.
    Decorator,
    /// In-body answering callable or exception: allowed as a direct call callee or raise target.
    InbodyAnswer,
}

/// One lexical binding target recorded for `(scope, local_name)`.
#[derive(Clone)]
enum ScopeBinding {
    /// Bound by an import (`from M import N [as local]`, `import M as local`, or `import M`).
    Import { target: String, whole_path: bool },
    /// Bound locally by a non-import construct (def, class, assign, parameter, etc.).
    Local,
}

/// Pre-indexed known syntax facts over the read paths, avoiding repeated scans and never calling `Facts::id` on an
/// uncertain fact.
struct GateIndex<'a> {
    scopes_by_id: BTreeMap<String, &'a Made>,
    scope_path: BTreeMap<String, &'a str>,
    bindings_by_id: BTreeMap<String, &'a Made>,
    defs_by_id: BTreeMap<String, &'a Made>,
    calls_by_id: BTreeMap<String, &'a Made>,
    refs_by_id: BTreeMap<String, &'a Made>,
    refs_by_path: BTreeMap<&'a str, Vec<&'a Made>>,
    bindings_by_path: BTreeMap<&'a str, Vec<&'a Made>>,
    nodes_by_id: BTreeMap<String, &'a Made>,
    stmts_by_id: BTreeMap<String, &'a Made>,
    enclosures_by_id: BTreeMap<String, &'a Made>,
    enclosures_by_inner: BTreeMap<&'a str, Vec<&'a Made>>,
    sites_by_ref: BTreeMap<&'a str, Vec<&'a Made>>,
    bindings_by_scope_name: BTreeMap<(&'a str, &'a str), Vec<&'a Made>>,
    decs_by_def: BTreeMap<&'a str, Vec<&'a Made>>,
    call_args_by_value: BTreeMap<&'a str, Vec<&'a Made>>,
    safe_getattr_nodes: BTreeSet<(&'a str, i64)>,
    scope_bindings: BTreeMap<(&'a str, &'a str), Vec<ScopeBinding>>,
}

impl<'a> GateIndex<'a> {
    fn build(facts: &Facts<'a>, paths: &[&str]) -> Result<Self, Stop> {
        let mut scopes_by_id = BTreeMap::new();
        let mut scope_path = BTreeMap::new();
        for s in facts.of("syn.scope") {
            let Some(p) = facts.s(s, "path")? else { continue };
            if !paths.contains(&p) || !matches!(s.status, Status::Known) {
                continue;
            }
            let id = facts.id(s)?;
            scope_path.insert(id.clone(), p);
            scopes_by_id.insert(id, *s);
        }

        let mut bindings_by_id = BTreeMap::new();
        let mut bindings_by_scope_name: BTreeMap<(&str, &str), Vec<&Made>> = BTreeMap::new();
        let mut bindings_by_path: BTreeMap<&str, Vec<&Made>> = BTreeMap::new();
        for b in facts.of("syn.binding") {
            let Some(p) = facts.s(b, "path")? else { continue };
            if !paths.contains(&p) {
                continue;
            }
            bindings_by_path.entry(p).or_default().push(*b);
            if let (Some(sc), Some(nm)) = (facts.s(b, "scope")?, facts.s(b, "name")?) {
                bindings_by_scope_name.entry((sc, nm)).or_default().push(*b);
            }
            if matches!(b.status, Status::Known) {
                bindings_by_id.insert(facts.id(b)?, *b);
            }
        }

        let mut defs_by_id = BTreeMap::new();
        for d in facts.of("syn.definition") {
            let Some(p) = facts.s(d, "path")? else { continue };
            if !paths.contains(&p) || !matches!(d.status, Status::Known) {
                continue;
            }
            defs_by_id.insert(facts.id(d)?, *d);
        }

        let mut calls_by_id = BTreeMap::new();
        for c in facts.of("syn.call") {
            let Some(p) = facts.s(c, "path")? else { continue };
            if !paths.contains(&p) || !matches!(c.status, Status::Known) {
                continue;
            }
            calls_by_id.insert(facts.id(c)?, *c);
        }

        let mut refs_by_id = BTreeMap::new();
        let mut refs_by_path: BTreeMap<&str, Vec<&Made>> = BTreeMap::new();
        for r in facts.of("syn.reference") {
            let Some(p) = facts.s(r, "path")? else { continue };
            if !paths.contains(&p) {
                continue;
            }
            refs_by_path.entry(p).or_default().push(*r);
            if matches!(r.status, Status::Known) {
                refs_by_id.insert(facts.id(r)?, *r);
            }
        }

        let mut nodes_by_id = BTreeMap::new();
        for nd in facts.of("syn.node") {
            let Some(p) = facts.s(nd, "path")? else { continue };
            if !paths.contains(&p) || !matches!(nd.status, Status::Known) {
                continue;
            }
            nodes_by_id.insert(facts.id(nd)?, *nd);
        }

        let mut stmts_by_id = BTreeMap::new();
        for st in facts.of("syn.statement") {
            let Some(p) = facts.s(st, "path")? else { continue };
            if !paths.contains(&p) || !matches!(st.status, Status::Known) {
                continue;
            }
            stmts_by_id.insert(facts.id(st)?, *st);
        }

        let mut enclosures_by_id = BTreeMap::new();
        let mut enclosures_by_inner: BTreeMap<&str, Vec<&Made>> = BTreeMap::new();
        for e in facts.of("syn.enclosure") {
            let Some(p) = facts.s(e, "path")? else { continue };
            if !paths.contains(&p) || !matches!(e.status, Status::Known) {
                continue;
            }
            if let Some(inner) = facts.s(e, "inner")? {
                enclosures_by_inner.entry(inner).or_default().push(*e);
            }
            enclosures_by_id.insert(facts.id(e)?, *e);
        }

        let mut sites_by_ref: BTreeMap<&str, Vec<&Made>> = BTreeMap::new();
        for bs in facts.of("syn.binding_site") {
            let Some(p) = facts.s(bs, "path")? else { continue };
            if !paths.contains(&p) {
                continue;
            }
            if let Some(r) = facts.s(bs, "reference")? {
                sites_by_ref.entry(r).or_default().push(*bs);
            }
        }

        let mut decs_by_def: BTreeMap<&str, Vec<&Made>> = BTreeMap::new();
        for d in facts.of("syn.decorator") {
            let Some(p) = facts.s(d, "path")? else { continue };
            if !paths.contains(&p) {
                continue;
            }
            if let Some(def) = facts.s(d, "definition")? {
                decs_by_def.entry(def).or_default().push(*d);
            }
        }

        let mut call_args_by_value: BTreeMap<&str, Vec<&Made>> = BTreeMap::new();
        for a in facts.of("syn.call_argument") {
            let Some(p) = facts.s(a, "path")? else { continue };
            if !paths.contains(&p) {
                continue;
            }
            if let Some(val) = facts.s(a, "value")? {
                call_args_by_value.entry(val).or_default().push(*a);
            }
        }

        let mut safe_getattr_nodes: BTreeSet<(&str, i64)> = BTreeSet::new();
        for d in facts.of("syn.dynamic_site") {
            let Some(p) = facts.s(d, "path")? else { continue };
            if !paths.contains(&p) || !matches!(d.status, Status::Known) {
                continue;
            }
            if facts.s(d, "form")? == Some("getattr_call")
                && is_safe_getattr_literal(facts.s(d, "name_literal")?)
            {
                if let Some(node) = facts.i(d, "node")? {
                    safe_getattr_nodes.insert((p, node));
                }
            }
        }

        // Index lexical bindings (import vs local) per (scope, name) across all read files.
        let mut import_targets: BTreeMap<(&str, i64), &str> = BTreeMap::new();
        for it in facts.of("syn.import_target") {
            if let (Some(sp), Some(nd), Some(m)) =
                (facts.s(it, "site_path")?, facts.i(it, "node")?, facts.s(it, "module")?)
            {
                if paths.contains(&sp) {
                    import_targets.insert((sp, nd), m);
                }
            }
        }
        let mut imports_by_place: BTreeMap<(&str, i64), Vec<&Made>> = BTreeMap::new();
        for imp in facts.of("syn.import") {
            if let (Some(p), Some(nd)) = (facts.s(imp, "path")?, facts.i(imp, "node")?) {
                if paths.contains(&p) {
                    imports_by_place.entry((p, nd)).or_default().push(*imp);
                }
            }
        }
        let mut scope_bindings: BTreeMap<(&str, &str), Vec<ScopeBinding>> = BTreeMap::new();
        for (&(sc, nm), blist) in &bindings_by_scope_name {
            for &b in blist {
                if !matches!(b.status, Status::Known) {
                    continue;
                }
                let Some(p) = facts.s(b, "path")? else { continue };
                let Some(nd) = facts.i(b, "node")? else {
                    scope_bindings.entry((sc, nm)).or_default().push(ScopeBinding::Local);
                    continue;
                };
                match facts.s(b, "construct")? {
                    Some("import_from") => {
                        let mut added = false;
                        if let Some(imps) = imports_by_place.get(&(p, nd)) {
                            for &imp in imps {
                                if facts.s(imp, "local")? != Some(nm) {
                                    continue;
                                }
                                let from_mod = import_targets
                                    .get(&(p, nd))
                                    .copied()
                                    .or(facts.s(imp, "module")?);
                                if let (Some(from_m), Some(imported)) = (from_mod, facts.s(imp, "imported")?) {
                                    scope_bindings.entry((sc, nm)).or_default().push(ScopeBinding::Import {
                                        target: format!("{from_m}.{imported}"),
                                        whole_path: false,
                                    });
                                    added = true;
                                }
                            }
                        }
                        if !added {
                            scope_bindings.entry((sc, nm)).or_default().push(ScopeBinding::Local);
                        }
                    }
                    Some("import" | "import_dotted_head") => {
                        let mut added = false;
                        if let Some(imps) = imports_by_place.get(&(p, nd)) {
                            for &imp in imps {
                                if facts.s(imp, "local")? != Some(nm) {
                                    continue;
                                }
                                if let Some(m) = facts.s(imp, "module")? {
                                    let whole_path = facts.s(imp, "form")? == Some("import");
                                    scope_bindings.entry((sc, nm)).or_default().push(ScopeBinding::Import {
                                        target: m.to_string(),
                                        whole_path,
                                    });
                                    added = true;
                                }
                            }
                        }
                        if !added {
                            scope_bindings.entry((sc, nm)).or_default().push(ScopeBinding::Local);
                        }
                    }
                    _ => {
                        scope_bindings.entry((sc, nm)).or_default().push(ScopeBinding::Local);
                    }
                }
            }
        }

        Ok(Self {
            scopes_by_id,
            scope_path,
            bindings_by_id,
            defs_by_id,
            calls_by_id,
            refs_by_id,
            refs_by_path,
            bindings_by_path,
            nodes_by_id,
            stmts_by_id,
            enclosures_by_id,
            enclosures_by_inner,
            sites_by_ref,
            bindings_by_scope_name,
            decs_by_def,
            call_args_by_value,
            safe_getattr_nodes,
            scope_bindings,
        })
    }
}

/// Whether `name_literal` is a safe non-dunder string literal for read-only `getattr(obj, lit, ...)`.
/// Allows ordinary attributes like `"user"` while withholding all dunder attributes (`__dict__`, `__class__`, etc.).
fn is_safe_getattr_literal(name_literal: Option<&str>) -> bool {
    match name_literal {
        Some(lit) if !lit.is_empty() => !(lit.len() >= 4 && lit.starts_with("__") && lit.ends_with("__")),
        _ => false,
    }
}

/// Whether a known `syn.dynamic_site` form is outside the reflective gateway list.
fn is_safe_dynamic_site(form: &str, name_literal: Option<&str>) -> bool {
    match form {
        "compile_call" | "dunder_all_use" => true,
        "getattr_call" => is_safe_getattr_literal(name_literal),
        _ => false,
    }
}

/// Whether a dotted attribute chain or name mentions a reflective gateway dunder attribute.
fn is_gateway_dunder(attr: &str) -> bool {
    GATEWAY_DUNDERS.contains(&attr)
}

/// Whether a qualified name names a known Django module/package container itself (not a leaf symbol).
fn is_django_module_itself(q: &str) -> bool {
    DJANGO_MODULE_NAMES.contains(&q) || DJANGO_EXTRA_MODULE_NAMES.contains(&q) || q == DJANGO_VIEWS_DEC_HTTP
}

/// Insert `module` and every enclosing dotted package prefix of `module` into `set`.
fn insert_module_prefixes(set: &mut BTreeSet<String>, module: &str) {
    let mut end = module.len();
    loop {
        if end > 0 {
            set.insert(module[..end].to_string());
        }
        match module[..end].rfind('.') {
            Some(dot) => end = dot,
            None => break,
        }
    }
}

/// The modules the answer reads: every accepted `.py` file.
fn read_paths<'a>(facts: &Facts<'a>) -> Result<Vec<&'a str>, Stop> {
    let mut out = Vec::new();
    for o in facts.of("syn.file_outcome") {
        if let (Some(p), Some(ACCEPTED)) = (facts.s(o, "path")?, facts.s(o, "outcome")?) {
            if p.ends_with(".py") && !out.contains(&p) {
                out.push(p);
            }
        }
    }
    Ok(out)
}

/// Whether `target_scope` lies on the lexical enclosing scope chain starting at `start_scope` (skipping enclosing
/// `class` scopes per Python LEGB scoping, while keeping `start_scope` itself even if it is a `class` scope).
fn scope_encloses<'a>(
    facts: &Facts<'a>,
    ix: &GateIndex<'a>,
    start_scope: &str,
    target_scope: &str,
) -> Result<bool, Stop> {
    let mut cur = start_scope;
    let mut at_start = true;
    let limit = ix.scopes_by_id.len().saturating_add(1);
    for _ in 0..limit {
        let Some(sc) = ix.scopes_by_id.get(cur).copied() else {
            return Ok(false);
        };
        let is_class = facts.s(sc, "scope_kind")? == Some("class");
        if (at_start || !is_class) && cur == target_scope {
            return Ok(true);
        }
        match facts.s(sc, "parent")? {
            Some(parent) => {
                cur = parent;
                at_start = false;
            }
            None => break,
        }
    }
    Ok(false)
}

/// Whether `name` is directly bound (not imported) in `start_scope` or a lexical enclosing scope (skipping enclosing
/// `class` scopes). Used by `cut()` so a binding inside an unrelated function never masks a module-level seed call.
fn bound_in_enclosing_scope<'a>(
    facts: &Facts<'a>,
    ix: &GateIndex<'a>,
    start_scope: &str,
    name: &str,
) -> Result<bool, Stop> {
    let mut cur = start_scope;
    let mut at_start = true;
    let limit = ix.scopes_by_id.len().saturating_add(1);
    for _ in 0..limit {
        let Some(sc) = ix.scopes_by_id.get(cur).copied() else {
            return Ok(false);
        };
        let is_class = facts.s(sc, "scope_kind")? == Some("class");
        if at_start || !is_class {
            if let Some(list) = ix.bindings_by_scope_name.get(&(cur, name)) {
                for &b in list {
                    if matches!(b.status, Status::Known)
                        && facts.s(b, "via")? == Some("direct")
                        && !matches!(
                            facts.s(b, "construct")?,
                            Some("import" | "import_from" | "import_dotted_head" | "import_submodule_side")
                        )
                    {
                        return Ok(true);
                    }
                }
            }
        }
        match facts.s(sc, "parent")? {
            Some(parent) => {
                cur = parent;
                at_start = false;
            }
            None => break,
        }
    }
    Ok(false)
}

/// Walk the lexical scope chain from `start_scope` (skipping enclosing `class` scopes per LEGB) and return the first
/// enclosing scope's binding entries for `name`, if any.
fn resolve_lexical_bindings<'a, 'b>(
    facts: &Facts<'a>,
    ix: &'b GateIndex<'a>,
    start_scope: &'a str,
    name: &'a str,
) -> Result<Option<(&'a str, &'b [ScopeBinding])>, Stop> {
    let mut cur = start_scope;
    let mut at_start = true;
    let limit = ix.scopes_by_id.len().saturating_add(1);
    for _ in 0..limit {
        let Some(sc) = ix.scopes_by_id.get(cur).copied() else {
            return Ok(None);
        };
        let is_class = facts.s(sc, "scope_kind")? == Some("class");
        if at_start || !is_class {
            if let Some(entry) = ix.scope_bindings.get_key_value(&(cur, name)) {
                return Ok(Some((entry.0 .0, entry.1.as_slice())));
            }
        }
        match facts.s(sc, "parent")? {
            Some(parent) => {
                cur = parent;
                at_start = false;
            }
            None => break,
        }
    }
    Ok(None)
}

/// Structured result of the asking line: hard-withheld views (Outcome 2 read-contradicts and explicitly withheld
/// classes) and assumed-shape sites for surviving views (Outcome 3, empty whenever a view is hard-withheld).
pub(super) struct AskResult {
    pub withheld: BTreeMap<String, &'static str>,
    pub assumed: BTreeMap<String, Vec<super::AssumedSite>>,
}

/// THE CUT's test over the half's facts of the modules read: a seed taken in any, and a store in any.
/// Skips pure read-only `getattr(obj, "<non-dunder literal>", ...)` calls so ordinary reads never trigger the cut.
/// Returns the store sites (`non_local_store`) when both a seed and a store stand, else empty.
fn cut_sites<'a>(facts: &Facts<'a>, ix: &GateIndex<'a>, paths: &[&str]) -> Result<Vec<super::AssumedSite>, Stop> {
    let mut seed = false;
    let mut stores: Vec<super::AssumedSite> = Vec::new();
    for c in facts.of("syn.call") {
        let Some(p) = facts.s(c, "path")? else { continue };
        if !paths.contains(&p) || facts.s(c, "callee_form")? != Some("name") {
            continue;
        }
        let Some(n) = facts.s(c, "dotted")? else { continue };
        if !(REACH_BUILTINS.contains(&n) || HANDS_BACK_BUILTINS.contains(&n)) {
            continue;
        }
        if !matches!(c.status, Status::Known) {
            seed = true;
            continue;
        }
        if n == "getattr" && facts.i(c, "node")?.is_some_and(|nd| ix.safe_getattr_nodes.contains(&(p, nd))) {
            continue;
        }
        let bound = match facts.s(c, "scope")? {
            Some(sc) => bound_in_enclosing_scope(facts, ix, sc, n)?,
            None => false,
        };
        seed |= !bound;
    }
    for i in facts.of("syn.import") {
        let Some(p) = facts.s(i, "path")? else { continue };
        if !paths.contains(&p) || facts.i(i, "level")?.unwrap_or(0) != 0 {
            continue;
        }
        let m = facts.s(i, "module")?.or(facts.s(i, "dotted")?).unwrap_or("");
        let top = m.split('.').next().unwrap_or(m);
        if top == "logging" {
            continue;
        }
        seed |= REACH_MODULES.contains(&top);
    }
    for r in facts.of("syn.reference") {
        let Some(p) = facts.s(r, "path")? else { continue };
        if !paths.contains(&p) {
            continue;
        }
        let (ctx, form) = (facts.s(r, "context")?, facts.s(r, "form")?);
        match form {
            Some("attribute_chain" | "subscript_on_chain") => {
                let dotted = facts.s(r, "dotted")?.unwrap_or("");
                let mut parts: Vec<&str> = dotted.split('.').skip(1).collect();
                if form == Some("attribute_chain") && ctx != Some("load") {
                    parts.pop();
                }
                seed |= parts.iter().any(|a| REACH_ATTRIBUTES.contains(a));
            }
            Some("other_root") if ctx == Some("load") => {
                seed |= facts.s(r, "last")?.is_some_and(|a| REACH_ATTRIBUTES.contains(&a));
            }
            _ => {}
        }
        if matches!(ctx, Some("store" | "update" | "delete"))
            && matches!(form, Some("attribute_chain" | "subscript_on_chain" | "other_root"))
        {
            let line = facts.i(r, "line")?.unwrap_or(0).max(0);
            stores.push(super::AssumedSite {
                shape: super::SHAPE_NON_LOCAL_STORE,
                path: p.to_string(),
                line,
            });
        }
    }
    if seed && !stores.is_empty() {
        stores.sort();
        stores.dedup();
        Ok(stores)
    } else {
        Ok(Vec::new())
    }
}

/// Whether a load of a gateway builtin name is strictly shadowed in its lexical scope chain by a non-fallthrough
/// input binding that does not resolve into `builtins`.
fn is_shadowed_in_scope<'a>(facts: &Facts<'a>, ix: &GateIndex<'a>, r: &'a Made) -> Result<bool, Stop> {
    let (Some(r_path), Some(r_scope)) = (facts.s(r, "path")?, facts.s(r, "scope")?) else { return Ok(false) };
    let nm = facts.s(r, "root")?.or(facts.s(r, "dotted")?);
    if super::python_withheld(facts, &EXCEPTION_GATE_KINDS, r_path, r_scope, nm, &[])?.is_some() {
        return Ok(false);
    }
    let r_id = facts.id(r)?;
    let Some(sites) = ix.sites_by_ref.get(r_id.as_str()) else { return Ok(false) };
    let [bs] = sites.as_slice() else { return Ok(false) };
    let bs = *bs;
    if !matches!(bs.status, Status::Known) {
        return Ok(false);
    }
    if facts.s(bs, "target")? != Some("binding_in_input") || facts.b(bs, "falls_through")? != Some(false) {
        return Ok(false);
    }
    if let Some(q) = facts.s(bs, "qualified")? {
        if q == "builtins" || q.starts_with("builtins.") {
            return Ok(false);
        }
    }
    let Some(site_id) = facts.s(bs, "site")? else { return Ok(false) };
    let Some(b) = ix.bindings_by_id.get(site_id).copied() else { return Ok(false) };
    if !matches!(b.status, Status::Known) {
        return Ok(false);
    }
    let Some(b_scope) = facts.s(b, "scope")? else { return Ok(false) };
    scope_encloses(facts, ix, r_scope, b_scope)
}

/// THE CLOSED REFLECTIVE GATEWAY CHECK, stated once and applied to every Django credit:
///   - wider-than-fact Python gaps withholding a gateway kind or uncertain facts stay hard-withheld (`hard`);
///   - known dynamic sites, gateway builtins, gateway dunders, `builtins`/`sys.modules`, and dynamic `importlib`
///     collect Outcome-3 assumption sites (`dynamic_site`, `import_unread`, or `non_local_store` on dunder stores).
fn reflective_gateway_analyze<'a>(
    facts: &Facts<'a>,
    ix: &GateIndex<'a>,
    paths: &[&str],
) -> Result<(Option<&'static str>, Vec<super::AssumedSite>), Stop> {
    let mut assumed: Vec<super::AssumedSite> = Vec::new();
    let mut import_dynamic_files: BTreeSet<&str> = BTreeSet::new();

    // 0. Wider-than-fact Python gaps withholding any gateway kind over read files or wider extent -> hard withhold.
    let gk = gap_kind(facts.kinds)?;
    for g in facts.of(gk) {
        let Some(k) = facts.s(g, "withholds_kind")? else { continue };
        if !GATEWAY_GAP_KINDS.contains(&k) {
            continue;
        }
        let hit = match facts.s(g, "extent")? {
            Some("fact") => false,
            Some("file" | "module") => facts.s(g, "withholds_path")?.is_some_and(|p| paths.contains(&p)),
            Some("scope" | "name_in_scope") => match facts.s(g, "withholds_scope")? {
                Some(sc) => ix.scope_path.get(sc).copied().is_none_or(|p| paths.contains(&p)),
                None => true,
            },
            _ => true,
        };
        if hit {
            return Ok((Some(STORE_OUTSIDE), Vec::new()));
        }
    }

    // 1. Dynamic sites outside forms known not to write a namespace.
    for d in facts.of("syn.dynamic_site") {
        let Some(p) = facts.s(d, "path")? else { continue };
        if !paths.contains(&p) {
            continue;
        }
        if !matches!(d.status, Status::Known) {
            return Ok((Some(STORE_OUTSIDE), Vec::new()));
        }
        let form = facts.s(d, "form")?;
        let ok = match form {
            Some("builtin_name_load") => {
                match facts.i(d, "node")?.and_then(|nd| facts.one_at("syn.reference", p, nd).ok().flatten()) {
                    Some(r) => is_shadowed_in_scope(facts, ix, r)?,
                    None => false,
                }
            }
            Some(f) => is_safe_dynamic_site(f, facts.s(d, "name_literal")?),
            None => false,
        };
        if !ok {
            let line = facts.i(d, "line")?.unwrap_or(0).max(0);
            let shape = if matches!(form, Some("import_module_call" | "dunder_import_call")) {
                import_dynamic_files.insert(p);
                super::SHAPE_IMPORT_UNREAD
            } else {
                super::SHAPE_DYNAMIC_SITE
            };
            assumed.push(super::AssumedSite { shape, path: p.to_string(), line });
        }
    }

    // 2. Reflective module imports inside the Python half's closed gateway list (`builtins`, `from sys import modules`,
    //    or dynamic `importlib` imports).
    for imp in facts.of("syn.import") {
        let Some(p) = facts.s(imp, "path")? else { continue };
        if !paths.contains(&p) {
            continue;
        }
        if !matches!(imp.status, Status::Known) {
            return Ok((Some(STORE_OUTSIDE), Vec::new()));
        }
        if facts.i(imp, "level")?.unwrap_or(0) != 0 {
            continue;
        }
        let m = facts.s(imp, "module")?.unwrap_or("");
        let top = m.split('.').next().unwrap_or(m);
        let imported = facts.s(imp, "imported")?.unwrap_or("");
        let line = facts.i(imp, "line")?.unwrap_or(0).max(0);
        if m == "importlib" && matches!(imported, "import_module" | "reload" | "__import__") {
            if !import_dynamic_files.contains(p) {
                assumed.push(super::AssumedSite {
                    shape: super::SHAPE_IMPORT_UNREAD,
                    path: p.to_string(),
                    line,
                });
            }
        } else if GATEWAY_MODULES.contains(&top) || (m == "sys" && SYS_GATEWAY_ATTRS.contains(&imported)) {
            assumed.push(super::AssumedSite {
                shape: super::SHAPE_DYNAMIC_SITE,
                path: p.to_string(),
                line,
            });
        }
    }

    // 3. Calls: uncertain calls -> hard withhold; calls touching a reflective gateway dunder -> dynamic_site.
    for c in facts.of("syn.call") {
        let Some(p) = facts.s(c, "path")? else { continue };
        if !paths.contains(&p) {
            continue;
        }
        if !matches!(c.status, Status::Known) {
            return Ok((Some(NAME_USED), Vec::new()));
        }
        if facts.s(c, "attr")?.is_some_and(is_gateway_dunder)
            || facts.s(c, "last")?.is_some_and(is_gateway_dunder)
            || facts.s(c, "dotted")?.is_some_and(|d| d.split('.').any(is_gateway_dunder))
        {
            let line = facts.i(c, "line")?.unwrap_or(0).max(0);
            assumed.push(super::AssumedSite {
                shape: super::SHAPE_DYNAMIC_SITE,
                path: p.to_string(),
                line,
            });
        }
    }

    // 4. References: uncertain references -> hard withhold; unshadowed gateway builtin loads, gateway dunders, `sys.modules`.
    for &r in facts.of("syn.reference") {
        let Some(p) = facts.s(r, "path")? else { continue };
        if !paths.contains(&p) {
            continue;
        }
        if !matches!(r.status, Status::Known) {
            return Ok((Some(NAME_USED), Vec::new()));
        }
        let line = facts.i(r, "line")?.unwrap_or(0).max(0);
        let ctx = facts.s(r, "context")?;
        match facts.s(r, "form")? {
            Some("name") => {
                if ctx == Some("load") {
                    let nm = facts.s(r, "root")?.or(facts.s(r, "dotted")?);
                    if nm.is_some_and(|n| GATEWAY_BUILTINS.contains(&n)) && !is_shadowed_in_scope(facts, ix, r)? {
                        let shape = if nm == Some("__import__") {
                            super::SHAPE_IMPORT_UNREAD
                        } else {
                            super::SHAPE_DYNAMIC_SITE
                        };
                        assumed.push(super::AssumedSite { shape, path: p.to_string(), line });
                    }
                }
            }
            Some("attribute_chain" | "subscript_on_chain") => {
                let dotted = facts.s(r, "dotted")?.unwrap_or("");
                if dotted.split('.').skip(1).any(is_gateway_dunder) {
                    let shape = if ctx != Some("load") {
                        super::SHAPE_NON_LOCAL_STORE
                    } else {
                        super::SHAPE_DYNAMIC_SITE
                    };
                    assumed.push(super::AssumedSite { shape, path: p.to_string(), line });
                }
                if dotted.split('.').skip(1).any(|seg| SYS_GATEWAY_ATTRS.contains(&seg)) {
                    let r_id = facts.id(r)?;
                    let hits_sys_site = ix.sites_by_ref.get(r_id.as_str()).is_some_and(|sites| {
                        sites.iter().any(|bs| facts.s(bs, "qualified").ok().flatten() == Some("sys"))
                    });
                    let hits_sys_lex = match (facts.s(r, "scope")?, facts.s(r, "root")?) {
                        (Some(sc), Some(rt)) => resolve_lexical_bindings(facts, ix, sc, rt)?.is_some_and(|(_, b)| {
                            b.iter().any(|sb| matches!(sb, ScopeBinding::Import { target, .. } if target == "sys"))
                        }),
                        _ => false,
                    };
                    if hits_sys_site || hits_sys_lex {
                        assumed.push(super::AssumedSite {
                            shape: super::SHAPE_DYNAMIC_SITE,
                            path: p.to_string(),
                            line,
                        });
                    }
                }
            }
            Some("other_root") => {
                if facts.s(r, "last")?.is_some_and(is_gateway_dunder) {
                    let shape = if ctx != Some("load") {
                        super::SHAPE_NON_LOCAL_STORE
                    } else {
                        super::SHAPE_DYNAMIC_SITE
                    };
                    assumed.push(super::AssumedSite { shape, path: p.to_string(), line });
                }
            }
            _ => {}
        }
    }

    assumed.sort();
    assumed.dedup();
    Ok((None, assumed))
}

/// Whether `enclosure` `e` sits directly in a definition's `decorator_list`.
fn is_decorator_list_enclosure<'a>(facts: &Facts<'a>, e: &'a Made) -> Result<bool, Stop> {
    Ok(matches!(
        facts.s(e, "ancestor_class")?,
        Some("FunctionDef" | "AsyncFunctionDef" | "ClassDef")
    ) && facts.s(e, "role")? == Some("decorator_list"))
}

/// Whether reference `r` in `path` stands directly as a value argument of a `django.url_entry` call.
fn is_url_entry_arg<'a>(
    facts: &Facts<'a>,
    ix: &GateIndex<'a>,
    path: &'a str,
    r: &'a Made,
    url_entry_spans: &BTreeSet<(&'a str, [Option<i64>; 4])>,
) -> Result<bool, Stop> {
    let Some(r_node) = facts.i(r, "node")? else { return Ok(false) };
    let node_id = step::fact_id(facts.kinds, "syn.node", &[str_v(path), Value::Int(r_node.to_string())])?;
    Ok(match ix.call_args_by_value.get(node_id.as_str()).map(Vec::as_slice) {
        Some([arg]) if matches!(arg.status, Status::Known) => match facts.s(*arg, "call")? {
            Some(cid) => match ix.calls_by_id.get(cid).copied() {
                Some(c) => url_entry_spans.contains(&(path, span(facts, c)?)),
                None => false,
            },
            None => false,
        },
        _ => false,
    })
}

/// Match the exact registration operand instead of a nearby or nested call.
fn registration_for_value<'a>(
    facts: &Facts<'a>, ix: &GateIndex<'a>, value: &str,
) -> Result<Option<&'a Made>, Stop> {
    let Some([arg]) = ix.call_args_by_value.get(value).map(Vec::as_slice) else { return Ok(None) };
    if arg.status != Status::Known || facts.i(arg, "position")? != Some(1) {
        return Ok(None);
    }
    let Some(id) = facts.s(arg, "call")? else { return Ok(None) };
    let Some(call) = ix.calls_by_id.get(id).copied() else { return Ok(None) };
    let pos = span(facts, call)?;
    let path = facts.s(call, "path")?;
    for &entry in facts.of(super::url_entry::KIND) {
        if entry.status == Status::Known && facts.s(entry, "path")? == path && span(facts, entry)? == pos {
            return Ok(Some(entry));
        }
    }
    Ok(None)
}

fn is_bound_child_include<'a>(
    facts: &Facts<'a>, ix: &GateIndex<'a>, path: &'a str, reference: &Made, module: &str,
) -> Result<bool, Stop> {
    let Some(ref_node) = facts.i(reference, "node")? else { return Ok(false) };
    let ref_id = step::fact_id(facts.kinds, "syn.node", &[str_v(path), super::int(ref_node)])?;
    let Some([arg]) = ix.call_args_by_value.get(ref_id.as_str()).map(Vec::as_slice) else { return Ok(false) };
    if arg.status != Status::Known || facts.i(arg, "position")? != Some(0) {
        return Ok(false);
    }
    let Some(call) = facts.s(arg, "call")?.and_then(|id| ix.calls_by_id.get(id).copied()) else { return Ok(false) };
    if call.status != Status::Known || facts.s(call, "dotted")? != Some("include") { return Ok(false); }
    let call_node = step::fact_id(facts.kinds, "syn.node", &[str_v(path), facts.v(call, "node")?.clone()])?;
    let Some(entry) = registration_for_value(facts, ix, &call_node)? else { return Ok(false) };
    let id = facts.id(entry)?;
    for &edge in facts.of(super::include_edge::KIND) {
        if edge.status == Status::Known && facts.s(edge, "entry")? == Some(id.as_str())
            && facts.s(edge, "child_module")? == Some(module)
        { return Ok(true); }
    }
    Ok(false)
}

fn is_read_class_registration<'a>(
    facts: &Facts<'a>, ix: &GateIndex<'a>, reference: &Made, path: &'a str,
) -> Result<bool, Stop> {
    if facts.s(reference, "last")? != Some("as_view") || facts.s(reference, "form")? != Some("attribute_chain") {
        return Ok(false);
    }
    let Some(e) = facts.s(reference, "parent_role")?.and_then(|id| ix.enclosures_by_id.get(id).copied())
        else { return Ok(false) };
    if facts.s(e, "ancestor_class")? != Some("Call") || facts.s(e, "role")? != Some("func") {
        return Ok(false);
    }
    let Some(call) = facts.s(e, "ancestor")? else { return Ok(false) };
    let Some(entry) = registration_for_value(facts, ix, call)? else { return Ok(false) };
    if facts.s(entry, "path")? != Some(path) { return Ok(false); }
    let id = facts.id(entry)?;
    for &view in facts.of(super::view_ref::KIND) {
        if view.status == Status::Known && facts.s(view, "entry")? == Some(id.as_str())
            && facts.s(view, "view_kind")? == Some("class_def")
        { return Ok(true); }
    }
    Ok(false)
}

/// Whether `name` resolves to the Python builtin at `scope` in `path`: no direct or imported lexical binding in
/// `scope` or an enclosing non-class scope (LEGB), and no star import in `path` that could shadow the builtin.
fn is_builtin_unshadowed<'a>(
    facts: &Facts<'a>,
    ix: &GateIndex<'a>,
    path: &'a str,
    scope: &'a str,
    name: &'a str,
) -> Result<bool, Stop> {
    if resolve_lexical_bindings(facts, ix, scope, name)?.is_some() {
        return Ok(false);
    }
    for imp in facts.of("syn.import") {
        if facts.s(imp, "path")? == Some(path) && facts.s(imp, "form")? == Some("star") {
            return Ok(false);
        }
    }
    Ok(true)
}

/// Whether reference `r` in `path` is a pure read-only load passed as the sole positional argument to an unshadowed
/// call of builtin `len(...)`.
fn is_len_read_ref<'a>(facts: &Facts<'a>, ix: &GateIndex<'a>, path: &'a str, r: &'a Made) -> Result<bool, Stop> {
    if !matches!(r.status, Status::Known) || facts.s(r, "context")? != Some("load") {
        return Ok(false);
    }
    let Some(r_node) = facts.i(r, "node")? else { return Ok(false) };
    let val_id = step::fact_id(facts.kinds, "syn.node", &[str_v(path), Value::Int(r_node.to_string())])?;
    let Some([arg]) = ix.call_args_by_value.get(val_id.as_str()).map(Vec::as_slice) else {
        return Ok(false);
    };
    let arg = *arg;
    if !matches!(arg.status, Status::Known)
        || facts.i(arg, "position")? != Some(0)
        || facts.s(arg, "keyword")?.is_some()
        || facts.b(arg, "is_star")? != Some(false)
        || facts.b(arg, "is_double_star")? != Some(false)
    {
        return Ok(false);
    }
    let Some(cid) = facts.s(arg, "call")? else { return Ok(false) };
    let Some(c) = ix.calls_by_id.get(cid).copied() else { return Ok(false) };
    if !(matches!(c.status, Status::Known)
        && facts.s(c, "callee_form")? == Some("name")
        && facts.i(c, "parts")? == Some(1)
        && facts.s(c, "dotted")? == Some("len")
        && facts.i(c, "positional")? == Some(1)
        && facts.i(c, "keywords")? == Some(0)
        && facts.b(c, "has_star")? == Some(false)
        && facts.b(c, "has_double_star")? == Some(false))
    {
        return Ok(false);
    }
    let Some(c_scope) = facts.s(c, "scope")?.or(facts.s(r, "scope")?) else {
        return Ok(false);
    };
    is_builtin_unshadowed(facts, ix, path, c_scope, "len")
}

/// Whether reference `r` sits directly in a decorator list or is the callee of a call sitting directly in a decorator list.
fn is_decorator_use<'a>(facts: &Facts<'a>, ix: &GateIndex<'a>, r: &'a Made) -> Result<bool, Stop> {
    let Some(pe) = facts.s(r, "parent_role")?.and_then(|id| ix.enclosures_by_id.get(id).copied()) else {
        return Ok(false);
    };
    if is_decorator_list_enclosure(facts, pe)? {
        return Ok(true);
    }
    if facts.s(pe, "ancestor_class")? == Some("Call") && facts.s(pe, "role")? == Some("func") {
        if let Some(call_node) = facts.s(pe, "ancestor")? {
            return Ok(ix.enclosures_by_inner.get(call_node).is_some_and(|list| {
                list.iter().copied().any(|e2| {
                    facts.i(e2, "distance").ok().flatten() == Some(1)
                        && is_decorator_list_enclosure(facts, e2).unwrap_or(false)
                })
            }));
        }
    }
    Ok(false)
}

/// Whether reference `r` stands as the direct callee of a `Call` (`Call.func`).
fn is_call_callee<'a>(facts: &Facts<'a>, ix: &GateIndex<'a>, r: &'a Made) -> Result<bool, Stop> {
    let Some(pe) = facts.s(r, "parent_role")?.and_then(|id| ix.enclosures_by_id.get(id).copied()) else {
        return Ok(false);
    };
    Ok(facts.s(pe, "ancestor_class")? == Some("Call") && facts.s(pe, "role")? == Some("func"))
}

/// Whether reference `r` stands as the direct exception of a `Raise` (`Raise.exc`).
fn is_raise_exc<'a>(facts: &Facts<'a>, ix: &GateIndex<'a>, r: &'a Made) -> Result<bool, Stop> {
    let Some(pe) = facts.s(r, "parent_role")?.and_then(|id| ix.enclosures_by_id.get(id).copied()) else {
        return Ok(false);
    };
    Ok(facts.s(pe, "ancestor_class")? == Some("Raise") && facts.s(pe, "role")? == Some("exc"))
}

/// Return the enclosing `syn.call` fact when reference `r` stands as its direct callee (`Call.func`).
fn call_of_callee<'a>(facts: &Facts<'a>, ix: &GateIndex<'a>, r: &'a Made) -> Result<Option<&'a Made>, Stop> {
    let Some(pe) = facts.s(r, "parent_role")?.and_then(|id| ix.enclosures_by_id.get(id).copied()) else {
        return Ok(None);
    };
    if facts.s(pe, "ancestor_class")? != Some("Call") || facts.s(pe, "role")? != Some("func") {
        return Ok(None);
    }
    let Some(anc_id) = facts.s(pe, "ancestor")? else { return Ok(None) };
    let Some(anc_node) = ix.nodes_by_id.get(anc_id).copied() else { return Ok(None) };
    let (Some(cp), Some(cn)) = (facts.s(anc_node, "path")?, facts.i(anc_node, "node")?) else {
        return Ok(None);
    };
    facts.one_at("syn.call", cp, cn)
}

/// Whether reference `r` stands as the second positional argument (type arg) of an unshadowed builtin call
/// `isinstance(x, T)` or `issubclass(x, T)` (lexically unshadowed at the call site).
fn is_isinstance_type_arg<'a>(facts: &Facts<'a>, ix: &GateIndex<'a>, path: &'a str, r: &'a Made) -> Result<bool, Stop> {
    if !matches!(r.status, Status::Known) || facts.s(r, "context")? != Some("load") {
        return Ok(false);
    }
    let Some(r_node) = facts.i(r, "node")? else { return Ok(false) };
    let val_id = step::fact_id(facts.kinds, "syn.node", &[str_v(path), Value::Int(r_node.to_string())])?;
    let Some([arg]) = ix.call_args_by_value.get(val_id.as_str()).map(Vec::as_slice) else {
        return Ok(false);
    };
    let arg = *arg;
    if !matches!(arg.status, Status::Known)
        || facts.i(arg, "position")? != Some(1)
        || facts.s(arg, "keyword")?.is_some()
        || facts.b(arg, "is_star")? != Some(false)
        || facts.b(arg, "is_double_star")? != Some(false)
    {
        return Ok(false);
    }
    let Some(cid) = facts.s(arg, "call")? else { return Ok(false) };
    let Some(c) = ix.calls_by_id.get(cid).copied() else { return Ok(false) };
    if !(matches!(c.status, Status::Known)
        && facts.s(c, "callee_form")? == Some("name")
        && facts.i(c, "parts")? == Some(1)
        && facts.i(c, "positional")? == Some(2)
        && facts.i(c, "keywords")? == Some(0)
        && facts.b(c, "has_star")? == Some(false)
        && facts.b(c, "has_double_star")? == Some(false))
    {
        return Ok(false);
    }
    let Some(callee_name @ ("isinstance" | "issubclass")) = facts.s(c, "dotted")? else {
        return Ok(false);
    };
    let Some(c_scope) = facts.s(c, "scope")?.or(facts.s(r, "scope")?) else {
        return Ok(false);
    };
    is_builtin_unshadowed(facts, ix, path, c_scope, callee_name)
}

/// Whether reference `r` stands as a class base (`ClassDef.bases`), exception handler type (`ExceptHandler.type`),
/// or type annotation (`arg.annotation`, `FunctionDef.returns`, `AnnAssign.annotation`).
fn is_type_or_base_use<'a>(facts: &Facts<'a>, ix: &GateIndex<'a>, r: &'a Made) -> Result<bool, Stop> {
    let Some(pe) = facts.s(r, "parent_role")?.and_then(|id| ix.enclosures_by_id.get(id).copied()) else {
        return Ok(false);
    };
    Ok(matches!(
        (facts.s(pe, "ancestor_class")?, facts.s(pe, "role")?),
        (Some("ClassDef"), Some("bases"))
            | (Some("ExceptHandler"), Some("type"))
            | (Some("arg" | "AnnAssign"), Some("annotation"))
            | (Some("FunctionDef" | "AsyncFunctionDef"), Some("returns"))
    ))
}

/// Whether `name` has any `global` or `nonlocal` scope declaration in `path`.
fn has_scope_declaration(facts: &Facts<'_>, path: &str, name: &str) -> Result<bool, Stop> {
    for d in facts.of("pysyn.scope_declaration") {
        if facts.s(d, "path")? == Some(path) && facts.s(d, "name")? == Some(name) {
            return Ok(true);
        }
    }
    Ok(false)
}

/// Whether `name` has exactly one known binding at module scope `mod_scope` in `path`, with no `global`/`nonlocal`.
fn is_single_mod_binding(facts: &Facts<'_>, path: &str, mod_scope: &str, name: &str) -> Result<bool, Stop> {
    if has_scope_declaration(facts, path, name)? {
        return Ok(false);
    }
    let mut count = 0usize;
    for b in facts.of("syn.binding") {
        if facts.s(b, "path")? == Some(path) && facts.s(b, "scope")? == Some(mod_scope) && facts.s(b, "name")? == Some(name) {
            if !matches!(b.status, Status::Known) {
                return Ok(false);
            }
            count += 1;
        }
    }
    Ok(count == 1)
}

/// Whether `st` is an `Expr` statement whose direct value is one known string literal (a docstring).
fn is_expr_docstring<'a>(facts: &Facts<'a>, path: &str, st: &'a Made) -> Result<bool, Stop> {
    if facts.s(st, "statement_class")? != Some("Expr") {
        return Ok(false);
    }
    let Some(sn) = facts.i(st, "node")? else { return Ok(false) };
    let st_node = step::fact_id(facts.kinds, "syn.node", &[str_v(path), Value::Int(sn.to_string())])?;
    let mut found = Vec::new();
    for l in facts.of("syn.literal") {
        if facts.s(l, "path")? != Some(path) || !matches!(facts.v(l, "parent")?, Value::Null) {
            continue;
        }
        let Some(ln) = facts.i(l, "node")? else { continue };
        for e in facts.at("syn.enclosure", path, ln)? {
            if facts.s(e, "ancestor")? == Some(st_node.as_str())
                && facts.s(e, "role")? == Some("value")
                && facts.s(e, "ancestor_class")? == Some("Expr")
                && facts.i(e, "distance")? == Some(1)
            {
                found.push(*l);
            }
        }
    }
    Ok(matches!(found.as_slice(), [l] if matches!(l.status, Status::Known) && facts.s(*l, "literal_type")? == Some("str")))
}

/// Whether `name` in `(path, mod_scope)` is a single module-body closed-literal constant (`str`/`int`/`bool`/`none`).
fn is_module_closed_literal<'a>(
    facts: &Facts<'a>,
    ix: &GateIndex<'a>,
    path: &str,
    mod_scope: &str,
    name: &str,
) -> Result<bool, Stop> {
    if has_scope_declaration(facts, path, name)? {
        return Ok(false);
    }
    let Some(blist) = ix.bindings_by_scope_name.get(&(mod_scope, name)) else {
        return Ok(false);
    };
    let [b] = blist.as_slice() else { return Ok(false) };
    if !matches!(b.status, Status::Known)
        || facts.s(*b, "path")? != Some(path)
        || facts.s(*b, "written_in")? != Some(mod_scope)
        || !matches!(facts.s(*b, "construct")?, Some("assign" | "annotated_assign"))
    {
        return Ok(false);
    }
    let Some(sid) = facts.s(*b, "statement")? else { return Ok(false) };
    let Some(st) = ix.stmts_by_id.get(sid).copied() else { return Ok(false) };
    if !super::in_module_body(facts, st)? {
        return Ok(false);
    }
    let Some(lit) = super::value_literal(facts, st)? else { return Ok(false) };
    Ok(matches!(super::closed_form(facts, lit)?, Some("str" | "int" | "bool" | "none")))
}

/// Whether reference `r` in `path` is the direct assignment RHS of `handler403 = ...` or `handler404 = ...` in the
/// root URLconf module (where the error-handler check reads the target directly).
fn is_root_handler_rhs<'a>(
    facts: &Facts<'a>,
    ix: &GateIndex<'a>,
    root_urlconf: Option<(&'a str, &str)>,
    path: &str,
    r: &'a Made,
) -> Result<bool, Stop> {
    let Some((rp, rsc)) = root_urlconf else { return Ok(false) };
    if path != rp {
        return Ok(false);
    }
    let Some(pe) = facts.s(r, "parent_role")?.and_then(|id| ix.enclosures_by_id.get(id).copied()) else {
        return Ok(false);
    };
    if facts.s(pe, "role")? != Some("value")
        || facts.i(pe, "distance")? != Some(1)
        || !matches!(facts.s(pe, "ancestor_class")?, Some("Assign" | "AnnAssign"))
    {
        return Ok(false);
    }
    let Some(anc_node_id) = facts.s(pe, "ancestor")? else { return Ok(false) };
    for b in facts.of("syn.binding") {
        if facts.s(b, "path")? != Some(rp)
            || facts.s(b, "scope")? != Some(rsc)
            || !matches!(facts.s(b, "name")?, Some("handler403" | "handler404"))
        {
            continue;
        }
        let Some(sid) = facts.s(b, "statement")? else { continue };
        let Some(st) = ix.stmts_by_id.get(sid).copied() else { continue };
        let Some(sn) = facts.i(st, "node")? else { continue };
        let st_node_id = step::fact_id(facts.kinds, "syn.node", &[str_v(rp), Value::Int(sn.to_string())])?;
        if st_node_id == anc_node_id {
            return Ok(true);
        }
    }
    Ok(false)
}

/// Resolve a root URLconf error-handler binding (`handler403` / `handler404`) to its target function `(path, def_id)`
/// in a read file: supports `def handler403(...)`, `from mod import fn as handler403`, `handler403 = "pkg.mod.fn"`,
/// `handler403 = fn`, and `handler403 = views.fn`. Returns `Ok(None)` when the binding is absent, multiple, shadowed,
/// or unreadable.
fn resolve_error_handler_target<'a>(
    facts: &Facts<'a>,
    ix: &GateIndex<'a>,
    paths: &[&'a str],
    root_path: &'a str,
    root_scope: &'a str,
    handler_name: &str,
) -> Result<Option<(&'a str, String)>, Stop> {
    if has_scope_declaration(facts, root_path, handler_name)? {
        return Ok(None);
    }
    let mut found: Vec<&Made> = Vec::new();
    for b in facts.of("syn.binding") {
        if facts.s(b, "path")? == Some(root_path)
            && facts.s(b, "scope")? == Some(root_scope)
            && facts.s(b, "name")? == Some(handler_name)
        {
            found.push(*b);
        }
    }
    let [b] = found.as_slice() else { return Ok(None) };
    if !matches!(b.status, Status::Known) {
        return Ok(None);
    }

    let find_mod_def = |mod_name: &str, sym_name: &str| -> Result<Option<(&'a str, String)>, Stop> {
        let mut target_paths = Vec::new();
        for mn in facts.of("pysyn.module_name") {
            if matches!(mn.status, Status::Known) && facts.s(mn, "module")? == Some(mod_name) {
                if let Some(mp) = facts.s(mn, "path")? {
                    if paths.contains(&mp) && !target_paths.contains(&mp) {
                        target_paths.push(mp);
                    }
                }
            }
        }
        let [tp] = target_paths.as_slice() else { return Ok(None) };
        let Some(t_sc) = module_scope(facts, tp)? else { return Ok(None) };
        if !is_single_mod_binding(facts, tp, t_sc.as_str(), sym_name)? {
            return Ok(None);
        }
        let mut defs = Vec::new();
        for d in facts.of("syn.definition") {
            if matches!(d.status, Status::Known)
                && facts.s(d, "path")? == Some(*tp)
                && facts.s(d, "bound_in")? == Some(t_sc.as_str())
                && facts.s(d, "name")? == Some(sym_name)
                && facts.s(d, "definition_kind")? == Some("function")
            {
                defs.push(*d);
            }
        }
        let [d] = defs.as_slice() else { return Ok(None) };
        Ok(Some((*tp, facts.id(d)?)))
    };

    match facts.s(b, "construct")? {
        Some("function_def") => {
            let Some(nd) = facts.i(b, "node")? else { return Ok(None) };
            let Some(d) = facts.one_at("syn.definition", root_path, nd)? else { return Ok(None) };
            if !matches!(d.status, Status::Known) || facts.s(d, "definition_kind")? != Some("function") {
                return Ok(None);
            }
            Ok(Some((root_path, facts.id(d)?)))
        }
        Some("import_from") => {
            let Some((_, binds)) = resolve_lexical_bindings(facts, ix, root_scope, handler_name)? else {
                return Ok(None);
            };
            let [ScopeBinding::Import { target, whole_path: false }] = binds else { return Ok(None) };
            let Some((m, s)) = target.rsplit_once('.') else { return Ok(None) };
            find_mod_def(m, s)
        }
        Some("assign" | "annotated_assign") => {
            let Some(sid) = facts.s(b, "statement")? else { return Ok(None) };
            let Some(st) = ix.stmts_by_id.get(sid).copied() else { return Ok(None) };
            if !super::in_module_body(facts, st)? {
                return Ok(None);
            }
            // Subcase 1: dotted string literal `"pkg.mod.fn"`.
            if let Some(lit) = super::value_literal(facts, st)? {
                if matches!(lit.status, Status::Known) && facts.s(lit, "literal_type")? == Some("str") {
                    if let Some(dotted_s) = facts.s(lit, "value_str")? {
                        if let Some((m, s)) = dotted_s.rsplit_once('.') {
                            return find_mod_def(m, s);
                        }
                    }
                }
                return Ok(None);
            }
            // Subcase 2: direct name or attribute_chain value reference (`handler403 = views.custom_403` / `custom_403`).
            let Some(sn) = facts.i(st, "node")? else { return Ok(None) };
            let st_node_id = step::fact_id(facts.kinds, "syn.node", &[str_v(root_path), Value::Int(sn.to_string())])?;
            let mut val_refs = Vec::new();
            for &r in facts.of("syn.reference") {
                if facts.s(r, "path")? != Some(root_path)
                    || facts.s(r, "context")? != Some("load")
                    || !matches!(r.status, Status::Known)
                {
                    continue;
                }
                let Some(pe) = facts.s(r, "parent_role")?.and_then(|id| ix.enclosures_by_id.get(id).copied()) else {
                    continue;
                };
                if facts.s(pe, "ancestor")? == Some(st_node_id.as_str())
                    && facts.s(pe, "role")? == Some("value")
                    && facts.i(pe, "distance")? == Some(1)
                {
                    val_refs.push(r);
                }
            }
            let [vr] = val_refs.as_slice() else { return Ok(None) };
            let (Some(rt), Some(dotted), form) = (facts.s(vr, "root")?, facts.s(vr, "dotted")?, facts.s(vr, "form")?)
            else {
                return Ok(None);
            };
            let Some((_, binds)) = resolve_lexical_bindings(facts, ix, root_scope, rt)? else {
                return Ok(None);
            };
            match binds {
                [ScopeBinding::Local] if form == Some("name") => {
                    if !is_single_mod_binding(facts, root_path, root_scope, rt)? {
                        return Ok(None);
                    }
                    let mut defs = Vec::new();
                    for d in facts.of("syn.definition") {
                        if matches!(d.status, Status::Known)
                            && facts.s(d, "path")? == Some(root_path)
                            && facts.s(d, "bound_in")? == Some(root_scope)
                            && facts.s(d, "name")? == Some(rt)
                            && facts.s(d, "definition_kind")? == Some("function")
                        {
                            defs.push(*d);
                        }
                    }
                    let [d] = defs.as_slice() else { return Ok(None) };
                    Ok(Some((root_path, facts.id(d)?)))
                }
                [ScopeBinding::Import { target, whole_path }] => {
                    let Some(full_q) = expand_import_target(target, *whole_path, form, dotted) else {
                        return Ok(None);
                    };
                    let Some((m, s)) = full_q.rsplit_once('.') else { return Ok(None) };
                    find_mod_def(m, s)
                }
                _ => Ok(None),
            }
        }
        _ => Ok(None),
    }
}

/// Inspect the root URLconf's binding of `handler403` (for raised `PermissionDenied`) or `handler404` (for raised
/// `Http404`):
///   - No binding on root URLconf -> `Ok(None)` (framework's own handler -> PLAIN).
///   - Single binding resolved to a plain response-returning function returning `expected_status` -> `Ok(None)` (PLAIN).
///   - Single binding resolved to a response-returning function returning another status (or library shadowed under
///     roots) -> `Ok(Some(STORE_OUTSIDE))` (READ-CONTRADICTS).
///   - Any unreadable binding, target, positional-status form, or body -> `Ok(Some(NAME_USED))` (OPEN-TIER-UNREAD,
///     kind subject).
/// A JSON value of the read subset. The literal summary alone does not establish
/// that dictionary keys are texts or that nested values are serializable.
fn closed_json_value<'a>(
    facts: &Facts<'a>,
    literal: &'a Made,
    depth: u8,
    remaining: &mut usize,
) -> Result<bool, Stop> {
    if depth == 0 || *remaining == 0 || literal.status != Status::Known {
        return Ok(false);
    }
    *remaining -= 1;
    match facts.s(literal, "literal_type")? {
        Some("str") => return Ok(facts.s(literal, "value_str")?.is_some()),
        Some("int") => {
            return Ok(matches!(facts.v(literal, "value_int")?, Value::Int(n) if n.len() <= 640));
        }
        Some("float") => return Ok(facts.s(literal, "text")?.is_some()),
        Some("bool") => return Ok(facts.b(literal, "value_bool")?.is_some()),
        Some("none") => return Ok(true),
        Some("dict" | "list" | "tuple") => {}
        _ => return Ok(false),
    }
    let dict = facts.s(literal, "literal_type")? == Some("dict");
    let Some(count) = facts.i(literal, "items")? else { return Ok(false) };
    if count < 0 || count as usize > *remaining || facts.b(literal, "has_spread")? != Some(false) {
        return Ok(false);
    }
    let id = facts.id(literal)?;
    let mut indexes = BTreeSet::new();
    for &child in facts.of("syn.literal") {
        if facts.s(child, "parent")? != Some(id.as_str()) {
            continue;
        }
        // The maker gives literal dictionary keys the same parent but no value index.
        let Some(index) = facts.i(child, "index")? else { continue };
        if index < 0
            || index >= count
            || !indexes.insert(index)
            || (dict && facts.s(child, "key_str")?.is_none())
            || !closed_json_value(facts, child, depth - 1, remaining)?
        {
            return Ok(false);
        }
    }
    Ok(indexes.len() as i64 == count)
}

#[derive(Default)]
struct ResponseHeaders<'a> {
    content_type: Option<&'a str>,
}

/// Read valid header pairs and the content type supplied through that mapping.
fn closed_response_headers<'a>(facts: &Facts<'a>, literal: &'a Made) -> Result<Option<ResponseHeaders<'a>>, Stop> {
    if facts.s(literal, "literal_type")? == Some("none") {
        return Ok(Some(ResponseHeaders::default()));
    }
    let mut remaining = 128;
    if facts.s(literal, "literal_type")? != Some("dict") || !closed_json_value(facts, literal, 2, &mut remaining)? {
        return Ok(None);
    }
    let id = facts.id(literal)?;
    let mut headers = ResponseHeaders::default();
    for &child in facts.of("syn.literal") {
        if facts.s(child, "parent")? != Some(id.as_str()) || facts.i(child, "index")?.is_none() {
            continue;
        }
        let (Some(name), Some(value)) = (facts.s(child, "key_str")?, facts.s(child, "value_str")?) else {
            return Ok(None);
        };
        if name.is_empty()
            || !name.bytes().all(|byte| byte.is_ascii_alphanumeric() || b"!#$%&'*+-.^`_|~".contains(&byte))
            || !header_text(value)
        {
            return Ok(None);
        }
        if name.eq_ignore_ascii_case("content-type") && headers.content_type.replace(value).is_some() {
            return Ok(None);
        }
    }
    Ok(Some(headers))
}

fn header_text(text: &str) -> bool {
    text.bytes().all(|byte| byte == b'\t' || (0x20..=0x7e).contains(&byte))
}

/// The first charset on a read ASCII Content-Type, following Django's parameter lookup.
fn media_type_charset(content_type: &str) -> Option<String> {
    content_type.split(';').skip(1).find_map(|part| {
        let part = part.trim_start_matches([' ', '\t']);
        let name = part.get(..8)?;
        if !name.eq_ignore_ascii_case("charset=") || part[8..].starts_with([' ', '\t']) {
            return None;
        }
        part[8..].split_ascii_whitespace().next().map(|value| value.replace('"', ""))
    })
}

/// The stock charset is UTF-8. A visible override must establish the same supported codec.
fn default_response_charset_is_read(facts: &Facts<'_>) -> Result<bool, Stop> {
    const NAME: &str = "DEFAULT_CHARSET";
    for &binding in facts.of(super::settings_binding::KIND) {
        if facts.s(binding, "name")? == Some(NAME)
            && (binding.status != Status::Known
                || !facts.s(binding, "value_str")?.is_some_and(|s| s.eq_ignore_ascii_case("utf-8")))
        {
            return Ok(false);
        }
    }
    for &gap in facts.of("syn.gap") {
        if facts.s(gap, "withholds_kind")? == Some(super::settings_binding::KIND)
            && facts.s(gap, "withholds_name")? == Some(NAME)
        {
            return Ok(false);
        }
    }
    for &reference in facts.of("syn.reference") {
        if matches!(facts.s(reference, "context")?, Some("store" | "delete"))
            && facts.s(reference, "form")? == Some("attribute_chain")
            && facts.s(reference, "dotted")?.and_then(|s| s.rsplit_once('.')).is_some_and(|(_, member)| member == NAME)
        {
            return Ok(false);
        }
    }
    Ok(true)
}

fn check_error_handler<'a>(
    facts: &Facts<'a>,
    p: &PyInput,
    ix: &GateIndex<'a>,
    paths: &[&'a str],
    root_urlconf: Option<(&'a str, &'a str)>,
    handler_name: &str,
    expected_status: i64,
) -> Result<Option<&'static str>, Stop> {
    let Some((root_path, root_scope)) = root_urlconf else {
        return Ok(Some(NAME_USED));
    };
    let mut binding_count = 0usize;
    for b in facts.of("syn.binding") {
        if facts.s(b, "path")? == Some(root_path)
            && facts.s(b, "scope")? == Some(root_scope)
            && facts.s(b, "name")? == Some(handler_name)
        {
            binding_count += 1;
        }
    }
    if binding_count == 0 {
        return Ok(None);
    }
    if binding_count > 1 {
        return Ok(Some(NAME_USED));
    }
    let Some((h_path, h_def_id)) = resolve_error_handler_target(facts, ix, paths, root_path, root_scope, handler_name)?
    else {
        return Ok(Some(NAME_USED));
    };
    let Some(h_def) = ix.defs_by_id.get(h_def_id.as_str()).copied() else {
        return Ok(Some(NAME_USED));
    };
    if facts.b(h_def, "is_async")? != Some(false)
        || facts.b(h_def, "is_generator")? != Some(false)
        || ix.decs_by_def.get(h_def_id.as_str()).is_some_and(|ds| !ds.is_empty())
        || has_non_literal_default(facts, ix, h_path, h_def_id.as_str())?
    {
        return Ok(Some(NAME_USED));
    }
    if module_scope(facts, h_path)?.is_none() {
        return Ok(Some(NAME_USED));
    }
    // Verify callability & arity against Django 5.2's `callback(request, exception=exc)` invocation
    // (`django/core/handlers/exception.py:164`): must accept 1 positional arg (`request`) plus keyword
    // `exception=exc` without missing required parameters or duplicate-argument collision.
    let mut h_params: Vec<(i64, &str, &str, bool)> = Vec::new();
    for prm in facts.of("syn.parameter") {
        if facts.s(prm, "path")? != Some(h_path) || facts.s(prm, "definition")? != Some(h_def_id.as_str()) {
            continue;
        }
        if !matches!(prm.status, Status::Known) {
            return Ok(Some(NAME_USED));
        }
        let (Some(pidx), Some(pname), Some(pkind), Some(has_def)) = (
            facts.i(prm, "index")?,
            facts.s(prm, "name")?,
            facts.s(prm, "parameter_kind")?,
            facts.b(prm, "has_default")?,
        ) else {
            return Ok(Some(NAME_USED));
        };
        h_params.push((pidx, pname, pkind, has_def));
    }
    h_params.sort_by_key(|(idx, _, _, _)| *idx);
    let pos_params: Vec<(&str, &str, bool)> = h_params
        .iter()
        .filter(|(_, _, k, _)| matches!(*k, "positional_only" | "positional_or_keyword"))
        .map(|(_, n, k, d)| (*n, *k, *d))
        .collect();
    let kw_only_params: Vec<(&str, bool)> = h_params
        .iter()
        .filter(|(_, _, k, _)| *k == "keyword_only")
        .map(|(_, n, _, d)| (*n, *d))
        .collect();
    let has_varargs = h_params.iter().any(|(_, _, k, _)| *k == "var_positional");
    let has_varkw = h_params.iter().any(|(_, _, k, _)| *k == "var_keyword");
    // 1. Positional arg 0 (`request`) must be accepted.
    let mut pos0_name: Option<&str> = None;
    if let Some(&(n0, k0, _)) = pos_params.first() {
        if n0 == "exception" && k0 != "positional_only" {
            // Calling `callback(request, exception=exc)` would raise TypeError: multiple values for 'exception'.
            // A positional-only first parameter (`def h(exception, /, **kwargs)`) does NOT collide with `exception=exc`.
            return Ok(Some(NAME_USED));
        }
        pos0_name = Some(n0);
    } else if !has_varargs {
        return Ok(Some(NAME_USED));
    }
    // 2. Keyword arg `exception=exc` must bind to a non-positional-only param named `exception` or `**kwargs`.
    let mut exception_bound_pos_idx: Option<usize> = None;
    let mut exception_bound_kw = false;
    for (i, &(nm, kind, _)) in pos_params.iter().enumerate().skip(1) {
        if nm == "exception" {
            if kind == "positional_or_keyword" {
                exception_bound_pos_idx = Some(i);
            } else if !has_varkw {
                return Ok(Some(NAME_USED));
            }
        }
    }
    for &(nm, _) in &kw_only_params {
        if nm == "exception" {
            exception_bound_kw = true;
        }
    }
    if exception_bound_pos_idx.is_none() && !exception_bound_kw && !has_varkw {
        return Ok(Some(NAME_USED));
    }
    // 3. Every remaining parameter (other than pos0 and `exception`) must have a default value.
    for (i, &(_, _, has_def)) in pos_params.iter().enumerate().skip(1) {
        if exception_bound_pos_idx != Some(i) && !has_def {
            return Ok(Some(NAME_USED));
        }
    }
    for &(nm, has_def) in &kw_only_params {
        if nm != "exception" && !has_def {
            return Ok(Some(NAME_USED));
        }
    }
    let _ = pos0_name;

    // Collect top-level statements owned by the handler function body in index order.
    let mut body_stmts: Vec<(i64, &Made)> = Vec::new();
    for s in facts.of("syn.statement") {
        if facts.s(s, "path")? == Some(h_path)
            && facts.s(s, "owner_definition")? == Some(h_def_id.as_str())
            && matches!(facts.v(s, "owner_statement")?, Value::Null)
            && facts.s(s, "body_field")? == Some("body")
        {
            let idx = facts.i(s, "index")?.unwrap_or(i64::MAX);
            body_stmts.push((idx, *s));
        }
    }
    body_stmts.sort_by_key(|(idx, _)| *idx);
    // Allow optional leading string docstring followed by one Return statement.
    let ret_st = match body_stmts.as_slice() {
        [(_, st)] if facts.s(*st, "statement_class")? == Some("Return") => *st,
        [(_, first), (_, st)]
            if is_expr_docstring(facts, h_path, *first)? && facts.s(*st, "statement_class")? == Some("Return") =>
        {
            *st
        }
        _ => return Ok(Some(NAME_USED)),
    };
    let ret_st_id = facts.id(ret_st)?;
    // Require `syn.exit` to confirm the return expression is directly the call itself (not a BinOp/BoolOp around it).
    let mut exit_is_direct_call = false;
    for ex in facts.of("syn.exit") {
        if facts.s(ex, "path")? == Some(h_path) && facts.s(ex, "statement")? == Some(ret_st_id.as_str()) {
            if matches!(ex.status, Status::Known)
                && facts.s(ex, "exit_kind")? == Some("return")
                && facts.s(ex, "value_form")? == Some("call")
            {
                exit_is_direct_call = true;
            }
        }
    }
    if !exit_is_direct_call {
        return Ok(Some(NAME_USED));
    }
    let Some(ret_sn) = facts.i(ret_st, "node")? else { return Ok(Some(NAME_USED)) };
    let ret_node_id = step::fact_id(facts.kinds, "syn.node", &[str_v(h_path), Value::Int(ret_sn.to_string())])?;
    let mut direct_calls = Vec::new();
    let mut all_calls = 0usize;
    for c in facts.of("syn.call") {
        if facts.s(c, "path")? != Some(h_path) || facts.s(c, "statement")? != Some(ret_st_id.as_str()) {
            continue;
        }
        all_calls += 1;
        if let Some(cn) = facts.i(c, "node")? {
            for e in facts.at("syn.enclosure", h_path, cn)? {
                if facts.s(e, "ancestor")? == Some(ret_node_id.as_str())
                    && facts.s(e, "role")? == Some("value")
                    && facts.i(e, "distance")? == Some(1)
                {
                    direct_calls.push(*c);
                }
            }
        }
    }
    if all_calls != 1 {
        return Ok(Some(NAME_USED));
    }
    let [call] = direct_calls.as_slice() else { return Ok(Some(NAME_USED)) };
    if !matches!(call.status, Status::Known)
        || facts.b(call, "has_star")? != Some(false)
        || facts.b(call, "has_double_star")? != Some(false)
    {
        return Ok(Some(NAME_USED));
    }
    let (callee_form, callee_dotted, callee_root) = (
        facts.s(call, "callee_form")?,
        facts.s(call, "dotted")?,
        facts.s(call, "root")?.or(facts.s(call, "dotted")?.and_then(|d| d.split('.').next())),
    );
    let (Some(cf), Some(cd), Some(cr)) = (callee_form, callee_dotted, callee_root) else {
        return Ok(Some(NAME_USED));
    };
    let Some(call_sc) = facts.s(call, "scope")? else { return Ok(Some(NAME_USED)) };
    let Some((_, binds)) = resolve_lexical_bindings(facts, ix, call_sc, cr)? else {
        return Ok(Some(NAME_USED));
    };
    let [ScopeBinding::Import { target, whole_path }] = binds else { return Ok(Some(NAME_USED)) };
    let ref_form = match cf {
        "name" => Some("name"),
        "attribute_chain" => Some("attribute_chain"),
        _ => return Ok(Some(NAME_USED)),
    };
    let Some(callee_fq) = expand_import_target(target, *whole_path, ref_form, cd) else {
        return Ok(Some(NAME_USED));
    };
    let Some((callee_mod, _)) = callee_fq.rsplit_once('.') else {
        return Ok(Some(NAME_USED));
    };
    match super::module_in_repo(facts, p, callee_mod)? {
        super::RepoShadow::UnderRoots => return Ok(Some(STORE_OUTSIDE)),
        super::RepoShadow::OutsideRoots => return Ok(Some(NAME_USED)),
        super::RepoShadow::None => {}
    }
    let Some(ctor) = ERROR_HANDLER_RESPONSES.iter().find(|c| c.fq == callee_fq.as_str()) else {
        return Ok(Some(NAME_USED));
    };
    // The supplied code does not establish template selection, existence or rendering.
    if ctor.fq == "django.shortcuts.render" {
        return Ok(Some(NAME_USED));
    }
    // Guard against positional status smuggling (`HttpResponseForbidden("ok", None, 200)` / `render(..., 200)`),
    // missing required constructor args, and positional+keyword collision on the same parameter slot.
    let (Some(pos_count), Some(kw_count)) = (facts.i(call, "positional")?, facts.i(call, "keywords")?) else {
        return Ok(Some(NAME_USED));
    };
    if pos_count < 0 || pos_count > ctor.pos_slots.len() as i64 || kw_count < 0 {
        return Ok(Some(NAME_USED));
    }
    // Bind each slot, then read the value contract of that specific constructor.
    // A direct parameter load can be non-raising on its own but fail inside the constructor.
    let call_id = facts.id(call)?;
    let mut actual_status = ctor.default_status;
    let mut bound_slots: BTreeSet<&str> = BTreeSet::new();
    let mut json_data = None;
    let mut json_safe = true;
    let is_json = ctor.fq == "django.http.JsonResponse";
    let mut content_type = is_json.then_some("application/json");
    let mut headers = ResponseHeaders::default();
    let mut has_charset = false;
    let mut encodes_content = is_json;
    let mut literal_items = 128;
    let mut seen_args = 0i64;
    for a in facts.of("syn.call_argument") {
        if facts.s(a, "path")? != Some(h_path) || facts.s(a, "call")? != Some(call_id.as_str()) {
            continue;
        }
        seen_args += 1;
        if !matches!(a.status, Status::Known)
            || facts.b(a, "is_star")? != Some(false)
            || facts.b(a, "is_double_star")? != Some(false)
        {
            return Ok(Some(NAME_USED));
        }
        let slot = if let Some(kw) = facts.s(a, "keyword")? {
            if !ctor.allowed_kws.contains(&kw) {
                return Ok(Some(NAME_USED));
            }
            kw
        } else {
            let Some(pos_idx) = facts.i(a, "position")? else {
                return Ok(Some(NAME_USED));
            };
            if pos_idx < 0 || pos_idx >= pos_count || (pos_idx as usize) >= ctor.pos_slots.len() {
                return Ok(Some(NAME_USED));
            }
            ctor.pos_slots[pos_idx as usize]
        };
        if !bound_slots.insert(slot) || !matches!(facts.s(a, "form")?, Some("literal" | "container_literal")) {
            return Ok(Some(NAME_USED));
        }
        let Some(lid) = facts.s(a, "literal")? else { return Ok(Some(NAME_USED)) };
        let Some(lit) = facts.by_id("syn.literal", lid)? else { return Ok(Some(NAME_USED)) };
        if lit.status != Status::Known {
            return Ok(Some(NAME_USED));
        }
        let ltype = facts.s(lit, "literal_type")?;
        let valid = match slot {
            "status" => {
                let Some(status @ 100..=599) = facts.i(lit, "value_int")? else { return Ok(Some(NAME_USED)) };
                actual_status = status;
                ltype == Some("int") && facts.s(lit, "sign_written")? == Some("none")
            }
            "safe" => {
                let Some(safe) = facts.b(lit, "value_bool")? else { return Ok(Some(NAME_USED)) };
                json_safe = safe;
                ltype == Some("bool")
            }
            "data" => {
                json_data = ltype;
                closed_json_value(facts, lit, 16, &mut literal_items)?
            }
            "content" => {
                encodes_content = ltype != Some("bytes");
                if encodes_content {
                    closed_json_value(facts, lit, 16, &mut literal_items)?
                } else {
                    facts.s(lit, "text")?.is_some()
                }
            }
            "headers" => {
                let Some(read) = closed_response_headers(facts, lit)? else { return Ok(Some(NAME_USED)) };
                headers = read;
                true
            }
            "charset" => {
                has_charset = facts.s(lit, "value_str")?.is_some_and(|s| s.eq_ignore_ascii_case("utf-8"));
                ltype == Some("none") || has_charset
            }
            "content_type" => {
                content_type = facts.s(lit, "value_str")?;
                ltype == Some("none") || content_type.is_some_and(header_text)
            }
            "reason" => ltype == Some("none")
                || facts.s(lit, "value_str")?.is_some_and(header_text),
            _ => false,
        };
        if !valid {
            return Ok(Some(NAME_USED));
        }
    }
    if seen_args != pos_count + kw_count {
        return Ok(Some(NAME_USED));
    }
    // Every required constructor parameter must be supplied exactly once.
    if !ctor.required_slots.iter().all(|req| bound_slots.contains(req)) {
        return Ok(Some(NAME_USED));
    }
    if is_json && json_safe && json_data != Some("dict") {
        return Ok(Some(NAME_USED));
    }
    if headers.content_type.is_some() && content_type.is_some_and(|s| !s.is_empty()) {
        return Ok(Some(NAME_USED));
    }
    if encodes_content && !has_charset {
        let charset = headers.content_type.or(content_type).and_then(media_type_charset);
        let known = match charset {
            Some(charset) => charset.eq_ignore_ascii_case("utf-8"),
            None => default_response_charset_is_read(facts)?,
        };
        if !known {
            return Ok(Some(NAME_USED));
        }
    }
    // The remaining caller-visible values are literals. Any other load is unread.
    let ret_span = span(facts, ret_st)?;
    let call_node_id = match facts.i(call, "node")? {
        Some(cn) => Some(step::fact_id(facts.kinds, "syn.node", &[str_v(h_path), Value::Int(cn.to_string())])?),
        None => None,
    };
    for &r in facts.of("syn.reference") {
        if facts.s(r, "path")? != Some(h_path) || !span_within(span(facts, r)?, ret_span) {
            continue;
        }
        let is_this_callee = facts
            .s(r, "parent_role")?
            .and_then(|id| ix.enclosures_by_id.get(id).copied())
            .is_some_and(|pe| {
                facts.s(pe, "ancestor_class").ok().flatten() == Some("Call")
                    && facts.s(pe, "role").ok().flatten() == Some("func")
                    && facts.s(pe, "ancestor").ok().flatten() == call_node_id.as_deref()
            });
        if !is_this_callee {
            return Ok(Some(NAME_USED));
        }
    }
    if actual_status == expected_status {
        Ok(None)
    } else {
        Ok(Some(STORE_OUTSIDE))
    }
}

/// Compute the resolved full qualified name for reference `r` given an import binding `(target, whole_path)`.
fn expand_import_target(target: &str, whole_path: bool, form: Option<&str>, dotted: &str) -> Option<String> {
    match form {
        Some("name") => {
            if whole_path {
                // `import a.b` binds `a`; a bare load `a` addresses package `a`.
                Some(target.split('.').next().unwrap_or(target).to_string())
            } else {
                Some(target.to_string())
            }
        }
        Some("attribute_chain" | "subscript_on_chain") => {
            let parts: Vec<&str> = dotted.split('.').collect();
            if parts.is_empty() {
                return None;
            }
            if whole_path {
                // `import django.http`: `dotted` is e.g. `django.http.HttpResponse` -> keep as-is when head matches.
                let head = target.split('.').next().unwrap_or(target);
                if parts[0] == head {
                    Some(dotted.to_string())
                } else {
                    None
                }
            } else if parts.len() == 1 {
                Some(target.to_string())
            } else {
                Some(format!("{target}.{}", parts[1..].join(".")))
            }
        }
        _ => None,
    }
}

/// Whether reference `r` in `path` is the sole RHS of a single local assignment (`x = django`, `u = urls`) whose
/// bound target name is never referenced, imported, or exported anywhere across the read files (a dead alias).
fn is_inert_dead_alias<'a>(
    facts: &Facts<'a>,
    ix: &GateIndex<'a>,
    paths: &[&'a str],
    path: &str,
    r: &'a Made,
) -> Result<bool, Stop> {
    if !matches!(facts.s(r, "form")?, Some("name" | "attribute_chain")) {
        return Ok(false);
    }
    let Some(pe) = facts.s(r, "parent_role")?.and_then(|id| ix.enclosures_by_id.get(id).copied()) else {
        return Ok(false);
    };
    if facts.s(pe, "role")? != Some("value")
        || facts.i(pe, "distance")? != Some(1)
        || !matches!(facts.s(pe, "ancestor_class")?, Some("Assign" | "AnnAssign"))
    {
        return Ok(false);
    }
    let Some(anc_node_id) = facts.s(pe, "ancestor")? else { return Ok(false) };
    let mut lhs_bindings = Vec::new();
    for b in facts.of("syn.binding") {
        if facts.s(b, "path")? != Some(path) {
            continue;
        }
        let Some(sid) = facts.s(b, "statement")? else { continue };
        let Some(st) = ix.stmts_by_id.get(sid).copied() else { continue };
        let Some(sn) = facts.i(st, "node")? else { continue };
        let st_node_id = step::fact_id(facts.kinds, "syn.node", &[str_v(path), Value::Int(sn.to_string())])?;
        if st_node_id == anc_node_id {
            lhs_bindings.push(*b);
        }
    }
    let [b] = lhs_bindings.as_slice() else { return Ok(false) };
    if !matches!(b.status, Status::Known)
        || !matches!(facts.s(b, "construct")?, Some("assign" | "annotated_assign"))
    {
        return Ok(false);
    }
    let (Some(lhs_sc), Some(lhs_name), Some(b_node)) =
        (facts.s(b, "scope")?, facts.s(b, "name")?, facts.i(b, "node")?)
    else {
        return Ok(false);
    };
    if facts.s(b, "written_in")? != Some(lhs_sc)
        || has_scope_declaration(facts, path, lhs_name)?
        || SETTINGS_GUARDED_NAMES.contains(&lhs_name)
        || matches!(lhs_name, "urlpatterns" | "handler403" | "handler404" | "__all__" | "__getattr__" | "__dir__")
    {
        return Ok(false);
    }
    if ix.bindings_by_scope_name.get(&(lhs_sc, lhs_name)).is_none_or(|v| v.len() != 1) {
        return Ok(false);
    }
    let is_mod_scope = module_scope(facts, path)?.as_deref() == Some(lhs_sc);
    for &other in facts.of("syn.reference") {
        let Some(op) = facts.s(other, "path")? else { continue };
        if !paths.contains(&op) {
            continue;
        }
        if op == path && facts.s(other, "context")? == Some("store") && facts.i(other, "node")? == Some(b_node) {
            continue;
        }
        let hits_name = facts.s(other, "root")? == Some(lhs_name)
            || facts.s(other, "dotted")?.is_some_and(|d| d.split('.').any(|s| s == lhs_name));
        if hits_name && (op == path || is_mod_scope) {
            return Ok(false);
        }
    }
    for c in facts.of("syn.call") {
        let Some(cp) = facts.s(c, "path")? else { continue };
        if !paths.contains(&cp) {
            continue;
        }
        let hits_name = facts.s(c, "root")? == Some(lhs_name)
            || facts.s(c, "dotted")?.is_some_and(|d| d.split('.').any(|s| s == lhs_name));
        if hits_name && (cp == path || is_mod_scope) {
            return Ok(false);
        }
    }
    if is_mod_scope {
        for imp in facts.of("syn.import") {
            let Some(ip) = facts.s(imp, "path")? else { continue };
            if !paths.contains(&ip) {
                continue;
            }
            if facts.s(imp, "form")? == Some("star") || facts.s(imp, "imported")? == Some(lhs_name) {
                return Ok(false);
            }
        }
    }
    Ok(true)
}

/// Global thing-tracking results across the read files.
struct ThingCheck<'a> {
    /// Resolved read-contradiction word (outcome 2): direct store/delete on a resolved thing, resolved mutating list
    /// method call on `urlpatterns` or a guarded setting, `settings.configure`/`_setup`, or `os.environ` mutation.
    contradiction: Option<&'static str>,
    env_sites: BTreeSet<super::WithheldSite<'a>>,
    /// Explicitly withheld classes that remain `not_established` (e.g. `env-mutation`: dynamic/bare `os.environ`).
    hard_withhold: Option<&'static str>,
    /// App-wide Outcome-3 assumption sites (`non_local_store`, `name_handed_on`, `dynamic_site`, `import_unread`,
    /// `auxiliary_file_unread`). Empty/unused whenever any hard withhold fires.
    global_assumed: Vec<super::AssumedSite>,
    /// Per-view Outcome-3 assumption sites (keyed by view qualified name), so an unread reference to one view does not
    /// attach assumptions to another unrelated view in the same module.
    per_view_assumed: BTreeMap<String, Vec<super::AssumedSite>>,
    /// Unsafe import-time calls in the declared settings module `(path, line)` -> `settings_toplevel_call`.
    settings_import_calls: Vec<(String, i64)>,
    /// Root URLconf `(path, module_scope)` from `ROOT_URLCONF`, for per-view error-handler checks.
    root_urlconf: Option<(&'a str, String)>,
}

/// Classification of a resolved thing reference passed directly as an argument to an unshadowed gateway builtin call.
#[derive(Clone, Copy, PartialEq, Eq)]
enum DynamicCallArg {
    None,
    /// Positional arg 0 of unshadowed `setattr`, `delattr`, or `vars`: direct mutation/namespace exposure of a
    /// statically resolved thing module or object -> Outcome 2 read-contradicts (PS5).
    Mutating,
    /// Any other argument to an unshadowed gateway builtin (already emitted as `dynamic_site`).
    Other,
}

/// Classify whether reference `r` in `path` is a direct argument to an unshadowed gateway builtin call
/// (or `type.__setattr__` / `type.__delattr__` / `object.__setattr__` / `object.__delattr__`).
fn classify_dynamic_builtin_call_arg<'a>(
    facts: &Facts<'a>,
    ix: &GateIndex<'a>,
    path: &'a str,
    r: &'a Made,
) -> Result<DynamicCallArg, Stop> {
    let Some(r_node) = facts.i(r, "node")? else { return Ok(DynamicCallArg::None) };
    let val_id = step::fact_id(facts.kinds, "syn.node", &[str_v(path), Value::Int(r_node.to_string())])?;
    let Some([arg]) = ix.call_args_by_value.get(val_id.as_str()).map(Vec::as_slice) else {
        return Ok(DynamicCallArg::None);
    };
    let Some(cid) = facts.s(*arg, "call")? else { return Ok(DynamicCallArg::None) };
    let Some(c) = ix.calls_by_id.get(cid).copied() else { return Ok(DynamicCallArg::None) };
    if !matches!(c.status, Status::Known) {
        return Ok(DynamicCallArg::None);
    }
    let Some(c_scope) = facts.s(c, "scope")?.or(facts.s(r, "scope")?) else {
        return Ok(DynamicCallArg::None);
    };
    let is_pos0 = facts.i(*arg, "position")? == Some(0) && facts.s(*arg, "keyword")?.is_none();
    match facts.s(c, "callee_form")? {
        Some("name") => {
            let Some(callee) = facts.s(c, "dotted")? else { return Ok(DynamicCallArg::None) };
            if !GATEWAY_BUILTINS.contains(&callee) || !is_builtin_unshadowed(facts, ix, path, c_scope, callee)? {
                return Ok(DynamicCallArg::None);
            }
            if is_pos0 && matches!(callee, "setattr" | "delattr" | "vars") {
                Ok(DynamicCallArg::Mutating)
            } else {
                Ok(DynamicCallArg::Other)
            }
        }
        Some("attribute_chain") => {
            let Some(dotted) = facts.s(c, "dotted")? else { return Ok(DynamicCallArg::None) };
            let root_builtin = match dotted {
                "type.__setattr__" | "type.__delattr__" => Some("type"),
                "object.__setattr__" | "object.__delattr__" => Some("object"),
                _ => None,
            };
            let Some(rb) = root_builtin else { return Ok(DynamicCallArg::None) };
            if !is_builtin_unshadowed(facts, ix, path, c_scope, rb)? {
                return Ok(DynamicCallArg::None);
            }
            if is_pos0 {
                Ok(DynamicCallArg::Mutating)
            } else {
                Ok(DynamicCallArg::Other)
            }
        }
        _ => Ok(DynamicCallArg::None),
    }
}

/// If reference `r` (a thing module/class/view load) feeds an indirect attribute or subscript store:
///   (a) sits inside a non-load `other_root` reference on the same statement (`[v][0].lr = ...`),
///   (b) is assigned to a local alias `x = v` that has an attribute/subscript store `x.lr = ...`, or
///   (c) is passed as a positional argument to a local function `def f(m): m.lr = ...`,
/// returns `Some((store_path, store_line))` for `non_local_store`.
fn indirect_store_site<'a>(
    facts: &Facts<'a>,
    ix: &GateIndex<'a>,
    path: &'a str,
    r: &'a Made,
) -> Result<Option<(String, i64)>, Stop> {
    let r_sp = span(facts, r)?;
    let path_refs = ix.refs_by_path.get(path).map_or(&[][..], Vec::as_slice);
    let path_bindings = ix.bindings_by_path.get(path).map_or(&[][..], Vec::as_slice);
    // (a) Enclosing non-load `other_root` reference (`[v][0].lr = ...`, `[AnonymousUser][0].is_authenticated = ...`).
    for &st_ref in path_refs {
        if facts.s(st_ref, "context")? == Some("load")
            || facts.s(st_ref, "form")? != Some("other_root")
        {
            continue;
        }
        if span_within(r_sp, span(facts, st_ref)?) {
            let line = facts.i(st_ref, "line")?.unwrap_or(0).max(0);
            return Ok(Some((path.to_string(), line)));
        }
    }
    // (b) Local alias `x = v` followed by `x.attr = ...` or `x[k] = ...` in the same scope.
    if let Some(pe) = facts.s(r, "parent_role")?.and_then(|id| ix.enclosures_by_id.get(id).copied()) {
        if facts.s(pe, "role")? == Some("value")
            && facts.i(pe, "distance")? == Some(1)
            && matches!(facts.s(pe, "ancestor_class")?, Some("Assign" | "AnnAssign"))
        {
            if let Some(anc_node_id) = facts.s(pe, "ancestor")? {
                for &b in path_bindings {
                    let Some(sid) = facts.s(b, "statement")? else { continue };
                    let Some(st) = ix.stmts_by_id.get(sid).copied() else { continue };
                    let Some(sn) = facts.i(st, "node")? else { continue };
                    let st_node_id = step::fact_id(facts.kinds, "syn.node", &[str_v(path), Value::Int(sn.to_string())])?;
                    if st_node_id != anc_node_id {
                        continue;
                    }
                    if let (Some(lhs_sc), Some(lhs_name)) = (facts.s(b, "scope")?, facts.s(b, "name")?) {
                        for &other in path_refs {
                            if facts.s(other, "scope")? == Some(lhs_sc)
                                && facts.s(other, "context")? != Some("load")
                                && matches!(facts.s(other, "form")?, Some("attribute_chain" | "subscript_on_chain"))
                                && facts.s(other, "root")? == Some(lhs_name)
                            {
                                let line = facts.i(other, "line")?.unwrap_or(0).max(0);
                                return Ok(Some((path.to_string(), line)));
                            }
                        }
                    }
                }
            }
        }
    }
    // (c) Positional argument to a local function whose corresponding parameter has an attribute/subscript store.
    if let Some(r_node) = facts.i(r, "node")? {
        let val_id = step::fact_id(facts.kinds, "syn.node", &[str_v(path), Value::Int(r_node.to_string())])?;
        if let Some([arg]) = ix.call_args_by_value.get(val_id.as_str()).map(Vec::as_slice) {
            if let (Some(pos), None, Some(cid)) =
                (facts.i(*arg, "position")?, facts.s(*arg, "keyword")?, facts.s(*arg, "call")?)
            {
                if let Some(c) = ix.calls_by_id.get(cid).copied() {
                    if facts.s(c, "callee_form")? == Some("name") {
                        if let Some(fname) = facts.s(c, "dotted")? {
                            for (did, d) in &ix.defs_by_id {
                                if facts.s(*d, "path")? != Some(path)
                                    || facts.s(*d, "definition_kind")? != Some("function")
                                    || facts.s(*d, "name")? != Some(fname)
                                {
                                    continue;
                                }
                                let Some(opens) = facts.s(*d, "opens")? else { continue };
                                let mut pname = None;
                                for prm in facts.of("syn.parameter") {
                                    if facts.s(prm, "path")? == Some(path)
                                        && facts.s(prm, "definition")? == Some(did.as_str())
                                        && facts.i(prm, "index")? == Some(pos)
                                    {
                                        pname = facts.s(prm, "name")?;
                                        break;
                                    }
                                }
                                if let Some(pn) = pname {
                                    for &other in facts.of("syn.reference") {
                                        if facts.s(other, "path")? == Some(path)
                                            && facts.s(other, "scope")? == Some(opens)
                                            && facts.s(other, "context")? != Some("load")
                                            && matches!(
                                                facts.s(other, "form")?,
                                                Some("attribute_chain" | "subscript_on_chain")
                                            )
                                            && facts.s(other, "root")? == Some(pn)
                                        {
                                            let line = facts.i(other, "line")?.unwrap_or(0).max(0);
                                            return Ok(Some((path.to_string(), line)));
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
    Ok(None)
}

/// Check every reference, star import, unread outside-root Python file, and settings import-time call across all read
/// files: tracks ONLY what the answer rests on (the view, the guard and what it calls, `urlpatterns`, guarded settings
/// sequences/keys, and every module/package/library object/settings object through which one of them is reached).
fn check_things<'a>(
    facts: &Facts<'a>,
    p_in: &PyInput,
    ix: &GateIndex<'a>,
    paths: &[&'a str],
    views: &[Asked<'a>],
    url_entry_spans: &BTreeSet<(&'a str, [Option<i64>; 4])>,
    can_assume: bool,
) -> Result<ThingCheck<'a>, Stop> {
    // 1. Identify declared settings module, its file path, and its module scope.
    let mut settings_mod: Option<&str> = None;
    for ss in facts.of("django.settings_state") {
        if let Some(m) = facts.s(ss, "settings_module")? {
            settings_mod = Some(m);
        }
    }
    let mut settings_path: Option<&str> = None;
    if let Some(sm) = settings_mod {
        for mn in facts.of("pysyn.module_name") {
            if facts.s(mn, "module")? == Some(sm) {
                if let Some(p) = facts.s(mn, "path")? {
                    settings_path = Some(p);
                    break;
                }
            }
        }
    }
    let settings_scope = match settings_path {
        Some(sp) => module_scope(facts, sp)?,
        None => None,
    };

    // 2. Collect read URLconf paths, module names, and module scopes.
    let mut urlconf_paths: BTreeSet<&str> = BTreeSet::new();
    let mut urlconf_mods: BTreeSet<&str> = BTreeSet::new();
    for ul in facts.of("django.urlconf_list") {
        if let Some(p) = facts.s(ul, "path")? {
            urlconf_paths.insert(p);
        }
        if let Some(m) = facts.s(ul, "module")? {
            urlconf_mods.insert(m);
        }
    }
    for mn in facts.of("pysyn.module_name") {
        if let (Some(p), Some(m)) = (facts.s(mn, "path")?, facts.s(mn, "module")?) {
            if urlconf_paths.contains(p) {
                urlconf_mods.insert(m);
            }
        }
    }
    let mut urlconf_mod_scopes: BTreeMap<&str, String> = BTreeMap::new();
    for &up in &urlconf_paths {
        if let Some(sc) = module_scope(facts, up)? {
            urlconf_mod_scopes.insert(up, sc);
        }
    }
    let mut root_urlconf_mod: Option<&str> = None;
    if let Some(sm) = settings_mod {
        for sb in facts.of(super::settings_binding::KIND) {
            if facts.s(sb, "name")? == Some(super::urls_read::ROOT_URLCONF)
                && facts.s(sb, "settings_module")? == Some(sm)
                && facts.s(sb, "form")? == Some("str")
            {
                root_urlconf_mod = facts.s(sb, "value_str")?;
                break;
            }
        }
    }
    let mut root_urlconf: Option<(&'a str, String)> = None;
    if let Some(rm) = root_urlconf_mod {
        for ul in facts.of("django.urlconf_list") {
            if facts.s(ul, "module")? == Some(rm) {
                if let Some(rp) = facts.s(ul, "path")? {
                    if let Some(rsc) = urlconf_mod_scopes.get(rp) {
                        root_urlconf = Some((rp, rsc.clone()));
                        break;
                    }
                }
            }
        }
    }

    // 3. Collect all THING modules/packages (app modules holding views, urlconfs, settings, error handlers, plus
    //    enclosing packages) and all credited views with whether calling them runs a guard.
    let mut thing_app_mods: BTreeSet<String> = BTreeSet::new();
    if let Some(sm) = settings_mod {
        insert_module_prefixes(&mut thing_app_mods, sm);
    }
    for &um in &urlconf_mods {
        insert_module_prefixes(&mut thing_app_mods, um);
    }
    let mut view_qualified_to_guarded: BTreeMap<&str, bool> = BTreeMap::new();
    for v in views {
        let guarded = v.guard_on_def || v.inbody_answer_local.is_some();
        view_qualified_to_guarded.insert(v.qualified, guarded);
        if let Some((vmod, _)) = v.qualified.rsplit_once('.') {
            insert_module_prefixes(&mut thing_app_mods, vmod);
        }
        if let (Some((hname, _)), Some((rp, rsc))) = (v.inbody_error_handler, root_urlconf.as_ref()) {
            if let Some((h_path, _)) = resolve_error_handler_target(facts, ix, paths, *rp, rsc.as_str(), hname)? {
                for mn in facts.of("pysyn.module_name") {
                    if facts.s(mn, "path")? == Some(h_path) {
                        if let Some(hm) = facts.s(mn, "module")? {
                            insert_module_prefixes(&mut thing_app_mods, hm);
                        }
                    }
                }
            }
        }
    }
    // Map each read app thing module to its `(path, module_scope)` so cross-file attribute loads can unwrap imports.
    let mut app_mod_to_path_scope: BTreeMap<String, (&'a str, String)> = BTreeMap::new();
    for mn in facts.of("pysyn.module_name") {
        if let (Some(p), Some(m)) = (facts.s(mn, "path")?, facts.s(mn, "module")?) {
            if paths.contains(&p) && thing_app_mods.contains(m) {
                if let Some(sc) = module_scope(facts, p)? {
                    app_mod_to_path_scope.insert(m.to_string(), (p, sc));
                }
            }
        }
    }

    // 4. Settings module import-time call check (module top-level AND every class body in settings.py).
    //    Allows non-guarded assignment RHS calls (e.g. `BASE_DIR = Path(__file__).resolve().parent.parent`,
    //    `DEBUG = os.environ.get("DEBUG", "0") == "1"`), pure local settings helpers computing unrelated display
    //    settings (`SITE_TITLE = build_site_title()`), and unrelated standalone calls on local non-guarded data
    //    (`EXTRA_FLAGS.append("analytics")`). Withholds import-time calls that assign to or touch any guarded
    //    setting (or alias of one), call a non-independent local helper, or invoke an opaque external call standalone.
    let mut settings_import_calls: Vec<(String, i64)> = Vec::new();
    if let (Some(sp), Some(ss_sc)) = (settings_path, settings_scope.as_deref()) {
        let mut import_scopes: BTreeSet<&str> = BTreeSet::new();
        import_scopes.insert(ss_sc);
        for (sid, sc) in &ix.scopes_by_id {
            if facts.s(sc, "path")? == Some(sp) && facts.s(sc, "scope_kind")? == Some("class") {
                import_scopes.insert(sid.as_str());
            }
        }
        let mut local_settings_defs: BTreeMap<&str, Vec<(&str, &Made)>> = BTreeMap::new();
        for (did, d) in &ix.defs_by_id {
            if facts.s(d, "path")? == Some(sp) && facts.s(d, "definition_kind")? == Some("function") {
                if let Some(nm) = facts.s(d, "name")? {
                    local_settings_defs.entry(nm).or_default().push((did.as_str(), *d));
                }
            }
        }
        let mut stmt_targets: BTreeMap<&str, Vec<&str>> = BTreeMap::new();
        let mut local_non_import_bindings: BTreeSet<&str> = BTreeSet::new();
        for b in facts.of("syn.binding") {
            if facts.s(b, "path")? == Some(sp) && facts.s(b, "scope")? == Some(ss_sc) {
                if let (Some(sid), Some(nm)) = (facts.s(b, "statement")?, facts.s(b, "name")?) {
                    stmt_targets.entry(sid).or_default().push(nm);
                }
                if let Some(nm) = facts.s(b, "name")? {
                    if !matches!(
                        facts.s(b, "construct")?,
                        Some("import" | "import_from" | "import_dotted_head" | "import_submodule_side")
                    ) {
                        local_non_import_bindings.insert(nm);
                    }
                }
            }
        }
        // Track module-level aliases initialized from any guarded setting (e.g. `mw = MIDDLEWARE`).
        let mut guarded_setting_names: BTreeSet<&str> = SETTINGS_GUARDED_NAMES.iter().copied().collect();
        for _ in 0..3 {
            let mut added = false;
            for (sid, targets) in &stmt_targets {
                let Some(st) = ix.stmts_by_id.get(*sid).copied() else { continue };
                let st_sp = span(facts, st)?;
                let sp_refs = ix.refs_by_path.get(sp).map_or(&[][..], Vec::as_slice);
                let touches_guarded = sp_refs.iter().any(|r| {
                    facts.s(r, "context").ok().flatten() == Some("load")
                        && span(facts, r).ok().is_some_and(|rs| span_within(rs, st_sp))
                        && facts.s(r, "root").ok().flatten().is_some_and(|rt| guarded_setting_names.contains(rt))
                });
                if touches_guarded {
                    for t in targets {
                        if guarded_setting_names.insert(*t) {
                            added = true;
                        }
                    }
                }
            }
            if !added {
                break;
            }
        }
        // Check whether a local function defined in `settings.py` is demonstrably independent of guarded settings
        // and thing modules (pure/local helper that cannot reach or mutate guarded settings or runtime things).
        // Composes across acyclic calls to other transparent local helpers defined in the same settings module.
        fn is_local_settings_fn_independent<'a>(
            facts: &Facts<'a>,
            ix: &GateIndex<'a>,
            sp: &'a str,
            ss_sc: &str,
            local_settings_defs: &BTreeMap<&'a str, Vec<(&'a str, &'a Made)>>,
            guarded_setting_names: &BTreeSet<&'a str>,
            fn_name: &str,
            visiting: &mut BTreeSet<String>,
            memo: &mut BTreeMap<String, bool>,
        ) -> Result<bool, Stop> {
            if let Some(&cached) = memo.get(fn_name) {
                return Ok(cached);
            }
            if !visiting.insert(fn_name.to_string()) {
                return Ok(false);
            }
            let result = (|| -> Result<bool, Stop> {
                let Some(defs) = local_settings_defs.get(fn_name) else { return Ok(false) };
                let [(did, def)] = defs.as_slice() else { return Ok(false) };
                if !matches!(def.status, Status::Known)
                    || facts.b(def, "is_async")? != Some(false)
                    || facts.b(def, "is_generator")? != Some(false)
                    || ix.decs_by_def.get(*did).is_some_and(|ds| !ds.is_empty())
                {
                    return Ok(false);
                }
                let Some(opens) = facts.s(def, "opens")? else { return Ok(false) };
                let mut fn_scopes: BTreeSet<&str> = BTreeSet::new();
                fn_scopes.insert(opens);
                loop {
                    let mut grew = false;
                    for (sid, sc) in &ix.scopes_by_id {
                        if facts.s(sc, "path")? == Some(sp)
                            && facts.s(sc, "parent")?.is_some_and(|par| fn_scopes.contains(par))
                            && fn_scopes.insert(sid.as_str())
                        {
                            grew = true;
                        }
                    }
                    if !grew {
                        break;
                    }
                }
                for sd in facts.of("pysyn.scope_declaration") {
                    if facts.s(sd, "path")? == Some(sp)
                        && facts.s(sd, "scope")?.is_some_and(|s| fn_scopes.contains(s))
                    {
                        return Ok(false);
                    }
                }
                for &r in facts.of("syn.reference") {
                    if facts.s(r, "path")? != Some(sp) {
                        continue;
                    }
                    if !facts.s(r, "scope")?.is_some_and(|s| fn_scopes.contains(s)) {
                        continue;
                    }
                    if !matches!(r.status, Status::Known) {
                        return Ok(false);
                    }
                    let r_ctx = facts.s(r, "context")?;
                    let r_form = facts.s(r, "form")?;
                    let r_root = facts.s(r, "root")?.or(facts.s(r, "dotted")?);
                    if r_ctx != Some("load") && r_form != Some("name") {
                        return Ok(false);
                    }
                    if r_root.is_some_and(|rt| guarded_setting_names.contains(rt) || GATEWAY_BUILTINS.contains(&rt)) {
                        return Ok(false);
                    }
                    if let (Some(rsc), Some(rt)) = (facts.s(r, "scope")?, r_root) {
                        if let Some((b_sc, binds)) = resolve_lexical_bindings(facts, ix, rsc, rt)? {
                            if b_sc == ss_sc {
                                for sb in binds {
                                    match sb {
                                        ScopeBinding::Import { target, .. } => {
                                            let allowed_imp = target == "pathlib"
                                                || target.starts_with("pathlib.")
                                                || target == "os"
                                                || target.starts_with("os.path")
                                                || target == "os.getenv";
                                            if !allowed_imp {
                                                return Ok(false);
                                            }
                                        }
                                        ScopeBinding::Local => {
                                            if is_module_closed_literal(facts, ix, sp, ss_sc, rt)? {
                                                // Closed literal constant in settings.py
                                            } else if local_settings_defs.contains_key(rt)
                                                && is_call_callee(facts, ix, r)?
                                                && is_local_settings_fn_independent(
                                                    facts,
                                                    ix,
                                                    sp,
                                                    ss_sc,
                                                    local_settings_defs,
                                                    guarded_setting_names,
                                                    rt,
                                                    visiting,
                                                    memo,
                                                )?
                                            {
                                                // Direct call to another transparent local settings helper
                                            } else {
                                                return Ok(false);
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
                for c in facts.of("syn.call") {
                    if facts.s(c, "path")? != Some(sp) {
                        continue;
                    }
                    if !facts.s(c, "scope")?.is_some_and(|s| fn_scopes.contains(s)) {
                        continue;
                    }
                    if !matches!(c.status, Status::Known) {
                        return Ok(false);
                    }
                    let cf = facts.s(c, "callee_form")?;
                    let cd = facts.s(c, "dotted")?.unwrap_or("");
                    let ok_call = (cf == Some("name")
                        && PURE_SETTINGS_BUILTINS.contains(&cd)
                        && is_builtin_unshadowed(facts, ix, sp, facts.s(c, "scope")?.unwrap_or(opens), cd)?)
                        || (cf == Some("name")
                            && local_settings_defs.contains_key(cd)
                            && is_local_settings_fn_independent(
                                facts,
                                ix,
                                sp,
                                ss_sc,
                                local_settings_defs,
                                guarded_setting_names,
                                cd,
                                visiting,
                                memo,
                            )?)
                        || matches!(cd, "os.environ.get" | "os.getenv")
                        || cd.starts_with("os.path.");
                    if !ok_call {
                        return Ok(false);
                    }
                }
                Ok(true)
            })();
            visiting.remove(fn_name);
            if let Ok(v) = result {
                memo.insert(fn_name.to_string(), v);
            }
            result
        }
        let mut fn_indep_visiting: BTreeSet<String> = BTreeSet::new();
        let mut fn_indep_memo: BTreeMap<String, bool> = BTreeMap::new();

        for c in facts.of("syn.call") {
            if facts.s(c, "path")? != Some(sp) {
                continue;
            }
            let Some(csc) = facts.s(c, "scope")? else { continue };
            if !import_scopes.contains(csc) {
                continue;
            }
            let c_line = facts.i(c, "line")?.unwrap_or(0).max(0);
            if !matches!(c.status, Status::Known) {
                settings_import_calls.push((sp.to_string(), c_line));
                continue;
            }
            let c_span = span(facts, c)?;
            let sp_refs = ix.refs_by_path.get(sp).map_or(&[][..], Vec::as_slice);
            let call_touches_guarded = sp_refs.iter().any(|r| {
                span(facts, r).ok().is_some_and(|rs| span_within(rs, c_span))
                    && facts.s(r, "root").ok().flatten().is_some_and(|rt| guarded_setting_names.contains(rt))
            });
            if call_touches_guarded {
                settings_import_calls.push((sp.to_string(), c_line));
                continue;
            }
            if facts.s(c, "callee_form")? == Some("name")
                && facts.s(c, "dotted")?.is_some_and(|n| local_settings_defs.contains_key(n))
            {
                let fname = facts.s(c, "dotted")?.unwrap_or("");
                if !is_local_settings_fn_independent(
                    facts,
                    ix,
                    sp,
                    ss_sc,
                    &local_settings_defs,
                    &guarded_setting_names,
                    fname,
                    &mut fn_indep_visiting,
                    &mut fn_indep_memo,
                )? {
                    settings_import_calls.push((sp.to_string(), c_line));
                    continue;
                }
            }
            let Some(sid) = facts.s(c, "statement")? else {
                settings_import_calls.push((sp.to_string(), c_line));
                continue;
            };
            let Some(st) = ix.stmts_by_id.get(sid).copied() else {
                settings_import_calls.push((sp.to_string(), c_line));
                continue;
            };
            let st_cls = facts.s(st, "statement_class")?;
            if matches!(st_cls, Some("Assign" | "AnnAssign")) {
                if csc == ss_sc
                    && stmt_targets
                        .get(sid)
                        .is_some_and(|ts| ts.iter().any(|t| SETTINGS_GUARDED_NAMES.contains(t)))
                {
                    settings_import_calls.push((sp.to_string(), c_line));
                    continue;
                }
                continue;
            }
            let callee_form = facts.s(c, "callee_form")?;
            let callee_dotted = facts.s(c, "dotted")?.unwrap_or("");
            let callee_root = facts.s(c, "root")?.or_else(|| callee_dotted.split('.').next()).unwrap_or("");
            let safe_standalone = (callee_form == Some("name")
                && local_settings_defs.contains_key(callee_dotted)
                && is_local_settings_fn_independent(
                    facts,
                    ix,
                    sp,
                    ss_sc,
                    &local_settings_defs,
                    &guarded_setting_names,
                    callee_dotted,
                    &mut fn_indep_visiting,
                    &mut fn_indep_memo,
                )?)
                || (callee_form == Some("name")
                    && (PURE_SETTINGS_BUILTINS.contains(&callee_dotted) || callee_dotted == "print")
                    && is_builtin_unshadowed(facts, ix, sp, csc, callee_dotted)?)
                || (callee_form == Some("attribute_chain")
                    && local_non_import_bindings.contains(callee_root)
                    && !guarded_setting_names.contains(callee_root)
                    && resolve_lexical_bindings(facts, ix, csc, callee_root)?.is_some_and(|(_, bs)| {
                        bs.iter().all(|b| matches!(b, ScopeBinding::Local))
                    }));
            if !safe_standalone {
                settings_import_calls.push((sp.to_string(), c_line));
            }
        }
    }
    settings_import_calls.sort();
    settings_import_calls.dedup();

    let mut contradiction: Option<&'static str> = None;
    let mut env_sites = BTreeSet::new();
    let mut hard_withhold: Option<&'static str> = None;
    let mut global_assumed: Vec<super::AssumedSite> = Vec::new();
    let mut per_view_assumed: BTreeMap<String, Vec<super::AssumedSite>> = BTreeMap::new();

    // 4a. Any Python file of the repository outside the declared import roots is unread by the Python stage:
    //     local `django/` paths outside roots are handled by `entry_guard.rs` as `local_package_shadow_unreached`;
    //     other outside-root `.py` files emit `auxiliary_file_unread`.
    let outside_django_shadows: BTreeSet<String> =
        super::outside_root_django_shadow_paths(facts, p_in)?.into_iter().collect();
    for row in &p_in.loaded.sources.rows {
        if !row.in_root && row.path.ends_with(".py") && facts.keeps_source_path(&row.path) && !outside_django_shadows.contains(&row.path) {
            global_assumed.push(super::AssumedSite {
                shape: super::SHAPE_AUXILIARY_FILE_UNREAD,
                path: row.path.clone(),
                line: 0,
            });
        }
    }

    // 4b. Star imports from any thing module (`from django.contrib.auth.models import *`, `from webapp.views import *`,
    //     etc.) bind names invisibly to `syn.binding` -> outcome 3 (`import_unread`).
    let mut star_targets: BTreeMap<(&str, i64), &str> = BTreeMap::new();
    for it in facts.of("syn.import_target") {
        if let (Some(sp), Some(nd), Some(m)) =
            (facts.s(it, "site_path")?, facts.i(it, "node")?, facts.s(it, "module")?)
        {
            if paths.contains(&sp) {
                star_targets.insert((sp, nd), m);
            }
        }
    }
    for imp in facts.of("syn.import") {
        let Some(p) = facts.s(imp, "path")? else { continue };
        if !paths.contains(&p) || facts.s(imp, "form")? != Some("star") {
            continue;
        }
        let target_mod = facts
            .i(imp, "node")?
            .and_then(|nd| star_targets.get(&(p, nd)).copied())
            .or(facts.s(imp, "module")?);
        if let Some(tm) = target_mod {
            let is_thing_star = thing_app_mods.contains(tm)
                || tm == "django"
                || tm.starts_with("django.")
                || tm == "logging"
                || tm.starts_with("logging.")
                || tm == "os"
                || tm.starts_with("os.");
            if is_thing_star {
                let line = facts.i(imp, "line")?.unwrap_or(0).max(0);
                global_assumed.push(super::AssumedSite {
                    shape: super::SHAPE_IMPORT_UNREAD,
                    path: p.to_string(),
                    line,
                });
            }
        }
    }

    // 5. Inspect every reference in every read file against THE THINGS and THE USES THE READER READS.
    //    Per-view URLconf error handlers (`handler403`/`handler404`) are checked per view by `check_error_handler`.
    let root_uc_ref = root_urlconf.as_ref().map(|(rp, rsc)| (*rp, rsc.as_str()));
    for &r in facts.of("syn.reference") {
        let Some(p) = facts.s(r, "path")? else { continue };
        if !paths.contains(&p) {
            continue;
        }
        let form = facts.s(r, "form")?;
        let ctx = facts.s(r, "context")?;
        let dotted = facts.s(r, "dotted")?.unwrap_or("");
        let root = facts.s(r, "root")?;
        let r_scope = facts.s(r, "scope")?;
        let r_line = facts.i(r, "line")?.unwrap_or(0).max(0);

        // 5a. Inside settings.py: direct references to guarded settings names (module scope or class/function bodies).
        if settings_path == Some(p) {
            if let (Some(rt), Some(sc), Some(ss_sc)) = (root, r_scope, settings_scope.as_deref()) {
                if SETTINGS_GUARDED_NAMES.contains(&rt) {
                    let resolves_to_mod = resolve_lexical_bindings(facts, ix, sc, rt)?
                        .is_none_or(|(b_sc, _)| b_sc == ss_sc);
                    if resolves_to_mod {
                        let is_top_def = form == Some("name") && ctx == Some("store") && sc == ss_sc;
                        let is_len = form == Some("name") && ctx == Some("load") && is_len_read_ref(facts, ix, p, r)?;
                        if !is_top_def && !is_len {
                            let is_mutator_call = ctx == Some("load")
                                && form == Some("attribute_chain")
                                && is_call_callee(facts, ix, r)?
                                && dotted.split('.').nth(1).is_some_and(|m| LIST_MUTATORS.contains(&m));
                            if ctx != Some("load") || is_mutator_call {
                                contradiction = Some(STORE_OUTSIDE);
                            } else {
                                global_assumed.push(super::AssumedSite {
                                    shape: super::SHAPE_NAME_HANDED_ON,
                                    path: p.to_string(),
                                    line: r_line,
                                });
                            }
                        }
                    }
                }
            }
        }

        // 5b. Inside a read URLconf file: direct references to `urlpatterns`.
        if urlconf_paths.contains(p) {
            if let (Some(rt), Some(sc), Some(u_sc)) = (root, r_scope, urlconf_mod_scopes.get(p).map(String::as_str)) {
                if rt == "urlpatterns" {
                    let resolves_to_mod = resolve_lexical_bindings(facts, ix, sc, rt)?
                        .is_none_or(|(b_sc, _)| b_sc == u_sc);
                    if resolves_to_mod {
                        let is_top_def = form == Some("name") && ctx == Some("store") && sc == u_sc;
                        let is_len = form == Some("name") && ctx == Some("load") && is_len_read_ref(facts, ix, p, r)?;
                        if !is_top_def && !is_len {
                            let is_mutator_call = ctx == Some("load")
                                && form == Some("attribute_chain")
                                && is_call_callee(facts, ix, r)?
                                && dotted.split('.').nth(1).is_some_and(|m| LIST_MUTATORS.contains(&m));
                            if ctx != Some("load") || is_mutator_call {
                                contradiction = Some(STORE_OUTSIDE);
                            } else {
                                global_assumed.push(super::AssumedSite {
                                    shape: super::SHAPE_NAME_HANDED_ON,
                                    path: p.to_string(),
                                    line: r_line,
                                });
                            }
                        }
                    }
                }
            }
        }

        // 5c. Resolve `r`'s root through lexical imports (respecting inner-scope non-import shadowing!).
        let (Some(rt), Some(sc)) = (root, r_scope) else { continue };
        let Some((_, lex_binds)) = resolve_lexical_bindings(facts, ix, sc, rt)? else {
            continue;
        };
        let mut targets: Vec<String> = Vec::new();
        for sb in lex_binds {
            if let ScopeBinding::Import { target, whole_path } = sb {
                if let Some(full_q) = expand_import_target(target, *whole_path, form, dotted) {
                    targets.push(full_q);
                }
            }
        }
        if targets.is_empty() {
            continue;
        }

        // Check each resolved target against THE THINGS, unwrapping re-exported imports on app thing modules
        // (e.g. `views.HttpResponseForbidden` -> `django.http.HttpResponseForbidden`, `views.lr` -> `login_required`).
        for init_q in &targets {
            let mut cur_q = init_q.clone();
            for _hop in 0..4 {
                if view_qualified_to_guarded.contains_key(cur_q.as_str())
                    || thing_app_mods.contains(cur_q.as_str())
                    || cur_q == "django"
                    || cur_q.starts_with("django.")
                    || cur_q == "logging"
                    || cur_q.starts_with("logging.")
                    || cur_q == "os"
                    || cur_q.starts_with("os.")
                {
                    break;
                }
                let mut unwrapped = None;
                for (am, (_, am_sc)) in &app_mod_to_path_scope {
                    if let Some(rest) = cur_q.strip_prefix(am.as_str()).and_then(|s| s.strip_prefix('.')) {
                        let (attr, tail) = match rest.split_once('.') {
                            Some((a, t)) => (a, Some(t)),
                            None => (rest, None),
                        };
                        if let Some(blist) = ix.scope_bindings.get(&(am_sc.as_str(), attr)) {
                            if let [ScopeBinding::Import { target, whole_path }] = blist.as_slice() {
                                let synth_form = if tail.is_some() { Some("attribute_chain") } else { Some("name") };
                                let synth_dotted = match tail {
                                    Some(t) => format!("{attr}.{t}"),
                                    None => attr.to_string(),
                                };
                                if let Some(next_q) =
                                    expand_import_target(target, *whole_path, synth_form, &synth_dotted)
                                {
                                    if next_q != cur_q {
                                        unwrapped = Some(next_q);
                                    }
                                }
                            }
                        }
                        break;
                    }
                }
                match unwrapped {
                    Some(nq) => cur_q = nq,
                    None => break,
                }
            }

            let fq = cur_q.as_str();
            let is_app_mod = thing_app_mods.contains(fq);
            let is_app_mod_child = thing_app_mods
                .iter()
                .any(|m| fq.strip_prefix(m.as_str()).is_some_and(|rest| rest.starts_with('.')));
            let is_django = fq == "django" || fq.starts_with("django.");
            let is_logging = fq == "logging" || fq.starts_with("logging.");
            let is_os = fq == "os" || fq.starts_with("os.");
            let is_view = view_qualified_to_guarded.contains_key(fq);
            let is_urlpatterns = urlconf_mods.iter().any(|um| {
                fq.strip_prefix(*um)
                    .is_some_and(|rest| rest == ".urlpatterns" || rest.starts_with(".urlpatterns."))
            });
            let is_settings_obj = fq == "django.conf.settings" || settings_mod == Some(fq);
            let settings_attr_rest: Option<&str> = fq
                .strip_prefix("django.conf.settings.")
                .or_else(|| settings_mod.and_then(|sm| fq.strip_prefix(sm).and_then(|rest| rest.strip_prefix('.'))));

            if !(is_app_mod
                || is_app_mod_child
                || is_django
                || is_logging
                || is_os
                || is_view
                || is_urlpatterns
                || is_settings_obj
                || settings_attr_rest.is_some())
            {
                continue;
            }

            // RULE 1: Attribute/subscript store, update, or deletion on a resolved thing (or `del urlpatterns`):
            //   - `os.environ[K] = ...` / `del os.environ[K]`: relevant keys -> read-contradicts (outcome 2);
            //     dynamic keys -> withheld `env-mutation` (no assumed_shape); unrelated literal keys stay plain.
            //   - Non-dunder metadata store on a leaf Django callable (`lr.note = 'off'`, `login_required.tag = 1`)
            //     -> Outcome 3 `non_local_store`.
            //   - Any other attribute/subscript store or deletion on a resolved module/class/settings/urlpatterns
            //     is read-contradicts (outcome 2). Local `name` rebindings (`redirect = print`) are checked per view.
            if ctx != Some("load") {
                if fq == "os.environ" && form == Some("subscript_on_chain") {
                    match facts.s(r, "key_str")? {
                        Some(k) if ENV_RELEVANT_KEYS.contains(&k) => contradiction = Some(STORE_OUTSIDE),
                        Some(_) => {}
                        None => {
                            hard_withhold.get_or_insert(NAME_USED);
                        }
                    }
                    continue;
                }
                if form != Some("name") || is_urlpatterns {
                    if is_django && form == Some("attribute_chain") && is_metadata_store_on_django_callable(fq) {
                        global_assumed.push(super::AssumedSite {
                            shape: super::SHAPE_NON_LOCAL_STORE,
                            path: p.to_string(),
                            line: r_line,
                        });
                    } else {
                        contradiction = Some(STORE_OUTSIDE);
                    }
                }
                continue;
            }

            // RULE 1b: Direct mutating call on a resolved thing's `__dict__` (`ad.__dict__.update(...)`, `.clear()`,
            //          `.pop(...)`, `.popitem()`, `.setdefault(...)`) directly mutates that resolved namespace (PS5).
            if form == Some("attribute_chain") && is_call_callee(facts, ix, r)? {
                let mut segs = dotted.split('.');
                let dict_mutator = segs.any(|s| s == "__dict__")
                    && matches!(
                        dotted.rsplit('.').next(),
                        Some("update" | "clear" | "pop" | "popitem" | "setdefault")
                    );
                if dict_mutator {
                    contradiction = Some(STORE_OUTSIDE);
                    continue;
                }
            }

            // RULE 2: A bare load of a thing module/package/settings object itself hands the object on, aliases it,
            //         or places it in a container -> direct mutating dynamic builtin arg (`setattr(ad, ...)`,
            //         `vars(ad)[...] = ...`, `type.__setattr__(Cls, ...)`) is Outcome 2 read-contradicts (PS5),
            //         checked FIRST before indirect_store_site; else `non_local_store` when feeding an indirect
            //         store, skipped if other gateway dynamic call arg, else `name_handed_on` (save for an inert
            //         dead alias whose bound name is never referenced or exported anywhere across read files).
            if is_app_mod || is_settings_obj || is_django_module_itself(fq) || fq == "logging" || fq == "os" {
                if is_app_mod && is_bound_child_include(facts, ix, p, r, fq)? {
                    continue;
                }
                if !is_inert_dead_alias(facts, ix, paths, p, r)? {
                    match classify_dynamic_builtin_call_arg(facts, ix, p, r)? {
                        DynamicCallArg::Mutating => contradiction = Some(STORE_OUTSIDE),
                        DynamicCallArg::Other => {}
                        DynamicCallArg::None => {
                            if let Some((sp, sl)) = indirect_store_site(facts, ix, p, r)? {
                                global_assumed.push(super::AssumedSite {
                                    shape: super::SHAPE_NON_LOCAL_STORE,
                                    path: sp,
                                    line: sl,
                                });
                            } else {
                                global_assumed.push(super::AssumedSite {
                                    shape: super::SHAPE_NAME_HANDED_ON,
                                    path: p.to_string(),
                                    line: r_line,
                                });
                            }
                        }
                    }
                }
                continue;
            }

            // RULE 3: `urlpatterns` (or `urls.urlpatterns.append(...)`, etc.): mutating method call -> outcome 2;
            //         pure `len(...)` read -> plain; any other use (alias/argument to unread call) -> `name_handed_on`.
            if is_urlpatterns {
                let mutator_call = urlconf_mods.iter().any(|um| {
                    fq.strip_prefix(*um)
                        .and_then(|rest| rest.strip_prefix(".urlpatterns."))
                        .is_some_and(|m| !m.contains('.') && LIST_MUTATORS.contains(&m))
                }) && is_call_callee(facts, ix, r)?;
                if mutator_call {
                    contradiction = Some(STORE_OUTSIDE);
                    continue;
                }
                let exact_list = urlconf_mods.iter().any(|um| fq.strip_prefix(*um) == Some(".urlpatterns"));
                let ok = exact_list
                    && matches!(form, Some("name" | "attribute_chain"))
                    && is_len_read_ref(facts, ix, p, r)?;
                if !ok {
                    global_assumed.push(super::AssumedSite {
                        shape: super::SHAPE_NAME_HANDED_ON,
                        path: p.to_string(),
                        line: r_line,
                    });
                }
                continue;
            }

            // RULE 4: Attribute access on `django.conf.settings` or declared `settings_mod`.
            if let Some(rest) = settings_attr_rest {
                let (attr, sub) = match rest.split_once('.') {
                    Some((a, s)) => (a, Some(s)),
                    None => (rest, None),
                };
                if attr == "configure" || attr == "_setup" {
                    contradiction = Some(STORE_OUTSIDE);
                    continue;
                }
                if SETTINGS_GUARDED_NAMES.contains(&attr) {
                    if sub.is_some_and(|m| !m.contains('.') && LIST_MUTATORS.contains(&m))
                        && is_call_callee(facts, ix, r)?
                    {
                        contradiction = Some(STORE_OUTSIDE);
                    } else if sub.is_none()
                        && matches!(form, Some("name" | "attribute_chain"))
                        && is_len_read_ref(facts, ix, p, r)?
                    {
                        // Plain `len(settings.MIDDLEWARE)` read.
                    } else {
                        global_assumed.push(super::AssumedSite {
                            shape: super::SHAPE_NAME_HANDED_ON,
                            path: p.to_string(),
                            line: r_line,
                        });
                    }
                    continue;
                }
                if attr.starts_with('_') {
                    let inner_mutator = sub.is_some_and(|s| {
                        let mut parts = s.split('.');
                        parts.next().is_some_and(|g| SETTINGS_GUARDED_NAMES.contains(&g))
                            && parts.next().is_some_and(|m| LIST_MUTATORS.contains(&m))
                    }) && is_call_callee(facts, ix, r)?;
                    if inner_mutator {
                        contradiction = Some(STORE_OUTSIDE);
                    } else {
                        global_assumed.push(super::AssumedSite {
                            shape: super::SHAPE_DYNAMIC_SITE,
                            path: p.to_string(),
                            line: r_line,
                        });
                    }
                    continue;
                }
                if is_call_callee(facts, ix, r)? {
                    global_assumed.push(super::AssumedSite {
                        shape: super::SHAPE_NAME_HANDED_ON,
                        path: p.to_string(),
                        line: r_line,
                    });
                    continue;
                }
                // Non-guarded settings attribute reads (`settings.DEBUG`, `settings.STATIC_URL`) stay plain.
                continue;
            }

            // RULE 5: Credited view (`views.inside` or `inside`), tracked per view so an unread use of one view
            //         does not attach assumptions to another unrelated view in the same module.
            if let Some(&guarded) = view_qualified_to_guarded.get(fq) {
                let ok = is_url_entry_arg(facts, ix, p, r, url_entry_spans)?
                    || is_decorator_use(facts, ix, r)?
                    || (guarded && matches!(form, Some("name" | "attribute_chain")) && is_call_callee(facts, ix, r)?);
                if !ok {
                    let site = if dotted.split('.').skip(1).any(|a| a == "__wrapped__") {
                        Some(super::AssumedSite {
                            shape: super::SHAPE_DYNAMIC_SITE,
                            path: p.to_string(),
                            line: r_line,
                        })
                    } else {
                        match classify_dynamic_builtin_call_arg(facts, ix, p, r)? {
                            DynamicCallArg::Mutating => {
                                contradiction = Some(STORE_OUTSIDE);
                                None
                            }
                            DynamicCallArg::Other => None,
                            DynamicCallArg::None => {
                                if let Some((sp, sl)) = indirect_store_site(facts, ix, p, r)? {
                                    Some(super::AssumedSite {
                                        shape: super::SHAPE_NON_LOCAL_STORE,
                                        path: sp,
                                        line: sl,
                                    })
                                } else {
                                    Some(super::AssumedSite {
                                        shape: super::SHAPE_NAME_HANDED_ON,
                                        path: p.to_string(),
                                        line: r_line,
                                    })
                                }
                            }
                        }
                    };
                    if let Some(site) = site {
                        per_view_assumed.entry(fq.to_string()).or_default().push(site);
                    }
                }
                continue;
            }

            // RULE 6: Django library symbols (`django.*`).
            if is_django {
                if DJANGO_DECORATOR_PREFIXES.iter().any(|pref| fq.starts_with(pref)) {
                    if !is_decorator_use(facts, ix, r)? {
                        match classify_dynamic_builtin_call_arg(facts, ix, p, r)? {
                            DynamicCallArg::Mutating => contradiction = Some(STORE_OUTSIDE),
                            DynamicCallArg::Other => {}
                            DynamicCallArg::None => {
                                if let Some((sp, sl)) = indirect_store_site(facts, ix, p, r)? {
                                    global_assumed.push(super::AssumedSite {
                                        shape: super::SHAPE_NON_LOCAL_STORE,
                                        path: sp,
                                        line: sl,
                                    });
                                } else {
                                    global_assumed.push(super::AssumedSite {
                                        shape: super::SHAPE_NAME_HANDED_ON,
                                        path: p.to_string(),
                                        line: r_line,
                                    });
                                }
                            }
                        }
                    }
                    continue;
                }
                if DJANGO_URL_CONSTRUCTOR_NAMES.contains(&fq) {
                    if !is_call_callee(facts, ix, r)? {
                        match classify_dynamic_builtin_call_arg(facts, ix, p, r)? {
                            DynamicCallArg::Mutating => contradiction = Some(STORE_OUTSIDE),
                            DynamicCallArg::Other => {}
                            DynamicCallArg::None => {
                                if let Some((sp, sl)) = indirect_store_site(facts, ix, p, r)? {
                                    global_assumed.push(super::AssumedSite {
                                        shape: super::SHAPE_NON_LOCAL_STORE,
                                        path: sp,
                                        line: sl,
                                    });
                                } else {
                                    global_assumed.push(super::AssumedSite {
                                        shape: super::SHAPE_NAME_HANDED_ON,
                                        path: p.to_string(),
                                        line: r_line,
                                    });
                                }
                            }
                        }
                    }
                    continue;
                }
                if DJANGO_CALLABLE_PREFIXES.iter().any(|pref| fq.starts_with(pref)) {
                    if !(is_call_callee(facts, ix, r)?
                        || is_raise_exc(facts, ix, r)?
                        || is_isinstance_type_arg(facts, ix, p, r)?
                        || is_type_or_base_use(facts, ix, r)?)
                    {
                        match classify_dynamic_builtin_call_arg(facts, ix, p, r)? {
                            DynamicCallArg::Mutating => contradiction = Some(STORE_OUTSIDE),
                            DynamicCallArg::Other => {}
                            DynamicCallArg::None => {
                                if let Some((sp, sl)) = indirect_store_site(facts, ix, p, r)? {
                                    global_assumed.push(super::AssumedSite {
                                        shape: super::SHAPE_NON_LOCAL_STORE,
                                        path: sp,
                                        line: sl,
                                    });
                                } else {
                                    global_assumed.push(super::AssumedSite {
                                        shape: super::SHAPE_NAME_HANDED_ON,
                                        path: p.to_string(),
                                        line: r_line,
                                    });
                                }
                            }
                        }
                    }
                    continue;
                }
                if !(is_call_callee(facts, ix, r)?
                    || is_raise_exc(facts, ix, r)?
                    || is_isinstance_type_arg(facts, ix, p, r)?
                    || is_type_or_base_use(facts, ix, r)?)
                {
                    match classify_dynamic_builtin_call_arg(facts, ix, p, r)? {
                        DynamicCallArg::Mutating => contradiction = Some(STORE_OUTSIDE),
                        DynamicCallArg::Other => {}
                        DynamicCallArg::None => {
                            if let Some((sp, sl)) = indirect_store_site(facts, ix, p, r)? {
                                global_assumed.push(super::AssumedSite {
                                    shape: super::SHAPE_NON_LOCAL_STORE,
                                    path: sp,
                                    line: sl,
                                });
                            } else {
                                global_assumed.push(super::AssumedSite {
                                    shape: super::SHAPE_NAME_HANDED_ON,
                                    path: p.to_string(),
                                    line: r_line,
                                });
                            }
                        }
                    }
                }
                continue;
            }

            // RULE 7: `logging.*`: direct calls to logging methods and reads of numeric level constants stay plain;
            //         aliasing/handing `logging.Logger`, `logging.root`, `logging.getLogger`, etc. emits assumption.
            if is_logging {
                let rest = fq.strip_prefix("logging.").unwrap_or("");
                let ok = (LOGGING_CALL_METHODS.contains(&rest) && is_call_callee(facts, ix, r)?)
                    || LOGGING_LEVEL_CONSTS.contains(&rest);
                if !ok {
                    match classify_dynamic_builtin_call_arg(facts, ix, p, r)? {
                        DynamicCallArg::Mutating => contradiction = Some(STORE_OUTSIDE),
                        DynamicCallArg::Other => {}
                        DynamicCallArg::None => {
                            if let Some((sp, sl)) = indirect_store_site(facts, ix, p, r)? {
                                global_assumed.push(super::AssumedSite {
                                    shape: super::SHAPE_NON_LOCAL_STORE,
                                    path: sp,
                                    line: sl,
                                });
                            } else {
                                global_assumed.push(super::AssumedSite {
                                    shape: super::SHAPE_NAME_HANDED_ON,
                                    path: p.to_string(),
                                    line: r_line,
                                });
                            }
                        }
                    }
                }
                continue;
            }

            // RULE 8: `os.*`: mutating `os.environ` calls / `putenv` / `unsetenv` are classified by invocation AND
            //         affected key: established write to `DJANGO_SETTINGS_MODULE`/`PYTHONPATH` (or `clear()`) ->
            //         outcome 2; uninvoked alias or dynamic/unread key -> hard_withhold (`env-mutation`);
            //         bare `os.environ` -> hard_withhold (`env-mutation`); unrelated literal key / reads stay plain.
            if is_os {
                if fq == "os.environ" {
                    // Looking up an unrelated literal key reads a string. It does
                    // not hand the mutable environment mapping to other code.
                    let reads_unrelated_key = r.status == Status::Known
                        && form == Some("subscript_on_chain")
                        && facts.s(r, "key_str")?.is_some_and(|key| !ENV_RELEVANT_KEYS.contains(&key))
                        && !super::library_shadowed(facts, p_in, "os")?;
                    if !reads_unrelated_key {
                        hard_withhold.get_or_insert(HANDED_ON);
                    }
                    continue;
                }
                if fq == "os.putenv"
                    || fq == "os.unsetenv"
                    || fq
                        .strip_prefix("os.environ.")
                        .is_some_and(|m| OS_ENVIRON_MUTATORS.contains(&m))
                {
                    let effect = classify_env_mutator(facts, ix, p, r, fq)?;
                    match effect {
                        EnvEffect::RelevantWrite => contradiction = Some(STORE_OUTSIDE),
                        EnvEffect::Unread | EnvEffect::Conditional => {
                            let eligible = can_assume
                                && r.status == Status::Known
                                && super::module_in_repo(facts, p_in, "os")? == super::RepoShadow::None
                                && (effect == EnvEffect::Conditional || is_inert_dead_alias(facts, ix, paths, p, r)?);
                            if eligible && let Some(line @ 1..) = facts.i(r, "line")? {
                                env_sites.insert(super::WithheldSite { shape: "env-mutation", path: p, line });
                            } else {
                                hard_withhold.get_or_insert(NAME_USED);
                            }
                        }
                        EnvEffect::Unrelated => {}
                    }
                    continue;
                }
                continue;
            }

            // RULE 9: Other attribute loads off an app thing module (after unwrapping any re-exported imports above):
            //         plain where it is the RHS of `handler403`/`handler404` on root URLconf, a decorator use (which
            //         `path_component` credits or marks `decorator_not_credited` per view), a closed-literal module
            //         constant (`views.DEFAULT_PAGE`), or a direct call/type/base use of a local helper/class.
            if is_app_mod_child {
                let mut plain_app_attr = is_root_handler_rhs(facts, ix, root_uc_ref, p, r)?
                    || is_decorator_use(facts, ix, r)?
                    || is_call_callee(facts, ix, r)?
                    || is_type_or_base_use(facts, ix, r)?
                    || is_isinstance_type_arg(facts, ix, p, r)?;
                if !plain_app_attr {
                    for (am, (am_path, am_sc)) in &app_mod_to_path_scope {
                        if let Some(attr) = fq.strip_prefix(am.as_str()).and_then(|s| s.strip_prefix('.')) {
                            if !attr.contains('.')
                                && is_module_closed_literal(facts, ix, am_path, am_sc.as_str(), attr)?
                            {
                                plain_app_attr = true;
                            }
                            break;
                        }
                    }
                }
                if !plain_app_attr {
                    match classify_dynamic_builtin_call_arg(facts, ix, p, r)? {
                        DynamicCallArg::Mutating => contradiction = Some(STORE_OUTSIDE),
                        DynamicCallArg::Other => {}
                        DynamicCallArg::None => {
                            if let Some((sp, sl)) = indirect_store_site(facts, ix, p, r)? {
                                global_assumed.push(super::AssumedSite {
                                    shape: super::SHAPE_NON_LOCAL_STORE,
                                    path: sp,
                                    line: sl,
                                });
                            } else {
                                global_assumed.push(super::AssumedSite {
                                    shape: super::SHAPE_NAME_HANDED_ON,
                                    path: p.to_string(),
                                    line: r_line,
                                });
                            }
                        }
                    }
                }
            }
        }
    }

    global_assumed.sort();
    global_assumed.dedup();
    for v in per_view_assumed.values_mut() {
        v.sort();
        v.dedup();
    }

    Ok(ThingCheck {
        contradiction,
        env_sites,
        hard_withhold,
        global_assumed,
        per_view_assumed,
        settings_import_calls,
        root_urlconf,
    })
}

/// Collect uncertain `syn.binding_site` fact ids in `paths` whose ONLY withholding gap(s) come from an Outcome-3
/// construct already emitted as an assumed-shape site (`pysyn.attribute_write_dynamic`, `pysyn.import_dynamic`, or
/// `pysyn.import_of_unread_file_of_input` / `pysyn.module_below_top` on a `django.*` import when an unreached local
/// `django/` package exists outside declared roots).
/// Empty whenever `ASSUMED_SHAPE_KIND` is not declared in the active profile.
fn deferred_uncertain_binding_sites<'a>(
    facts: &Facts<'a>,
    p_in: &PyInput,
    ix: &GateIndex<'a>,
    paths: &[&str],
) -> Result<BTreeSet<String>, Stop> {
    let mut deferred: BTreeSet<String> = BTreeSet::new();
    if super::kind_decl(facts.kinds, super::ASSUMED_SHAPE_KIND).is_none() {
        return Ok(deferred);
    }
    let gk = gap_kind(facts.kinds)?;
    let mut gaps_by_bs: BTreeMap<&str, Vec<&str>> = BTreeMap::new();
    for g in facts.of(gk) {
        if facts.s(g, "withholds_kind")? != Some("syn.binding_site") || facts.s(g, "extent")? != Some("fact") {
            continue;
        }
        let (Some(wf), Some(c)) = (facts.s(g, "withholds_fact")?, facts.s(g, "construct")?) else {
            continue;
        };
        gaps_by_bs.entry(wf).or_default().push(c);
    }
    if gaps_by_bs.is_empty() {
        return Ok(deferred);
    }
    let outside_django = super::module_in_repo(facts, p_in, "django")? == super::RepoShadow::OutsideRoots;
    let outside_logging = super::module_in_repo(facts, p_in, "logging")? == super::RepoShadow::OutsideRoots
        && facts.import_inventory()?.whole;
    for bs in facts.of("syn.binding_site") {
        if matches!(bs.status, Status::Known) {
            continue;
        }
        let Some(p) = facts.s(bs, "path")? else { continue };
        if !paths.contains(&p) {
            continue;
        }
        let Ok(bs_id) = facts.id(bs) else { continue };
        let Some(constructs) = gaps_by_bs.get(bs_id.as_str()) else { continue };
        if constructs.is_empty() {
            continue;
        }
        let mut all_ok = true;
        let mut shadow_django_ok = false;
        let mut shadow_logging_ok = false;
        for &c in constructs {
            match c {
                "pysyn.attribute_write_dynamic" | "pysyn.import_dynamic" => {}
                "pysyn.import_of_unread_file_of_input" | "pysyn.module_below_top" if outside_django || outside_logging => {
                    if outside_django {
                        shadow_django_ok = true;
                    }
                    if outside_logging {
                        shadow_logging_ok = true;
                    }
                }
                _ => {
                    all_ok = false;
                    break;
                }
            }
        }
        if !all_ok {
            continue;
        }
        let Some(nd) = facts.i(bs, "node")? else { continue };
        let Some(r) = facts.one_at("syn.reference", p, nd)? else { continue };
        if !matches!(r.status, Status::Known) {
            continue;
        }
        let (Some(r_sc), Some(r_root)) = (facts.s(r, "scope")?, facts.s(r, "root")?.or(facts.s(r, "dotted")?)) else {
            continue;
        };
        if shadow_django_ok || shadow_logging_ok {
            let is_allowed_shadow_import = resolve_lexical_bindings(facts, ix, r_sc, r_root)?.is_some_and(|(_, sbs)| {
                !sbs.is_empty()
                    && sbs.iter().all(|sb| {
                        matches!(
                            sb,
                            ScopeBinding::Import { target, .. }
                                if (shadow_django_ok && (target == "django" || target.starts_with("django.")))
                                    || (shadow_logging_ok
                                        && target == "logging"
                                        && facts.s(r, "dotted").ok().flatten() == Some("logging.getLogger"))
                        )
                    })
            });
            if !is_allowed_shadow_import {
                continue;
            }
        }
        deferred.insert(bs_id);
    }
    Ok(deferred)
}

/// The facts the shared readings read, as the facts document's list: each fact's id, kind, status and values.
/// For uncertain `syn.binding_site` facts in `deferred_bs`, reconstructs the lexical `syn.binding_site` values from
/// the known `syn.reference` at the same `(path, node)` so `writes` and `reach` still check every store, handing, and
/// reach seed without aborting on an already-emitted Outcome-3 construct.
fn as_list_with_deferred<'a>(
    facts: &Facts<'a>,
    ix: &GateIndex<'a>,
    deferred_bs: &BTreeSet<String>,
) -> Result<Vec<Value>, Stop> {
    let mut known_mods: BTreeSet<&str> = BTreeSet::new();
    let mut global_scope: Option<String> = None;
    if !deferred_bs.is_empty() {
        for m in facts.of("pysyn.module_name") {
            if let Some(mn) = facts.s(m, "module")? {
                known_mods.insert(mn);
            }
        }
        for sc in facts.of("syn.scope") {
            if matches!(sc.status, Status::Known) && facts.s(sc, "scope_kind")? == Some("global") {
                if let Ok(id) = facts.id(sc) {
                    global_scope = Some(id);
                    break;
                }
            }
        }
    }
    let mut out = Vec::new();
    let mut n = 0usize;
    for (kind, list) in &facts.by_kind {
        // the kinds the shared readings read; the half's gaps are of their own kind, which no reading asks
        if !(kind.starts_with("syn.") || *kind == "pysyn.module_name") || *kind == "syn.gap" {
            continue;
        }
        let names = operands(facts.kinds, kind).ok_or(Stop)?;
        for f in list {
            let known = matches!(f.status, Status::Known);
            let id = match facts.id(f) {
                Ok(id) => id,
                Err(_) if !known => {
                    n += 1;
                    format!("{kind}:not-known-{n}")
                }
                Err(e) => return Err(e),
            };
            if !known && *kind == "syn.binding_site" && deferred_bs.contains(&id) {
                if let (Some(p), Some(nd)) = (facts.s(f, "path")?, facts.i(f, "node")?) {
                    if let Some(r) = facts.one_at("syn.reference", p, nd)? {
                        if matches!(r.status, Status::Known) {
                            if let (Some(r_sc), Some(r_root)) =
                                (facts.s(r, "scope")?, facts.s(r, "root")?.or(facts.s(r, "dotted")?))
                            {
                                let r_id = facts.id(r)?;
                                let (scope_found_val, site_val, sites_val, module_val, qualified_val, target_word) =
                                    match resolve_lexical_bindings(facts, ix, r_sc, r_root)? {
                                        Some((b_sc, sbs)) => {
                                            let (site_v, sites_v) = match ix.bindings_by_scope_name.get(&(b_sc, r_root))
                                            {
                                                Some(bs_list) => {
                                                    let cnt = super::int(bs_list.len() as i64);
                                                    let one = match bs_list.as_slice() {
                                                        [b] if matches!(b.status, Status::Known) => {
                                                            Value::Str(facts.id(b)?)
                                                        }
                                                        _ => Value::Null,
                                                    };
                                                    (one, cnt)
                                                }
                                                None => (Value::Null, Value::Null),
                                            };
                                            let (tw, mod_v, qual_v) = match sbs {
                                                [ScopeBinding::Import { target, .. }] => {
                                                    if known_mods.contains(target.as_str()) {
                                                        (
                                                            "module_in_input",
                                                            Value::Str(target.clone()),
                                                            Value::Str(target.clone()),
                                                        )
                                                    } else if let Some((pref, _)) = target
                                                        .rsplit_once('.')
                                                        .filter(|(pr, _)| known_mods.contains(*pr))
                                                    {
                                                        (
                                                            "binding_in_input",
                                                            Value::Str(pref.to_string()),
                                                            Value::Str(target.clone()),
                                                        )
                                                    } else {
                                                        ("outside_input", Value::Null, Value::Str(target.clone()))
                                                    }
                                                }
                                                _ => ("binding_in_input", Value::Null, Value::Null),
                                            };
                                            (Value::Str(b_sc.to_string()), site_v, sites_v, mod_v, qual_v, tw)
                                        }
                                        None => (
                                            Value::Str(global_scope.as_deref().unwrap_or(r_sc).to_string()),
                                            Value::Null,
                                            Value::Null,
                                            Value::Null,
                                            Value::Null,
                                            "builtin_name",
                                        ),
                                    };
                                let values = vec![
                                    ("path".to_string(), Value::Str(p.to_string())),
                                    ("node".to_string(), super::int(nd)),
                                    ("line".to_string(), facts.v(r, "line")?.clone()),
                                    ("col".to_string(), facts.v(r, "col")?.clone()),
                                    ("end_line".to_string(), facts.v(r, "end_line")?.clone()),
                                    ("end_col".to_string(), facts.v(r, "end_col")?.clone()),
                                    ("reference".to_string(), Value::Str(r_id)),
                                    ("scope_found".to_string(), scope_found_val),
                                    ("name".to_string(), Value::Str(r_root.to_string())),
                                    ("site".to_string(), site_val),
                                    ("sites".to_string(), sites_val),
                                    ("module".to_string(), module_val),
                                    ("qualified".to_string(), qualified_val),
                                    ("target".to_string(), Value::Str(target_word.to_string())),
                                    ("implicit_form".to_string(), Value::Null),
                                    ("falls_through".to_string(), Value::Bool(false)),
                                    ("link".to_string(), Value::Null),
                                    ("language".to_string(), Value::Str("python".to_string())),
                                ];
                                out.push(Value::Obj(vec![
                                    ("id".to_string(), Value::Str(id)),
                                    ("kind".to_string(), Value::Str(kind.to_string())),
                                    ("status".to_string(), Value::Str("known".to_string())),
                                    ("values".to_string(), Value::Obj(values)),
                                ]));
                                continue;
                            }
                        }
                    }
                }
            }
            let values = names.iter().zip(f.values.iter()).map(|(k, v)| (k.to_string(), v.clone())).collect();
            out.push(Value::Obj(vec![
                ("id".to_string(), Value::Str(id)),
                ("kind".to_string(), Value::Str(kind.to_string())),
                ("status".to_string(), Value::Str(if known { "known" } else { "uncertain" }.to_string())),
                ("values".to_string(), Value::Obj(values)),
            ]));
        }
    }
    Ok(out)
}

/// Unique known binding of `name` in `path`, optionally pinned to `line` or `scope`.
/// Returns `Ok(None)` if zero, two or more, or uncertain.
fn unique_known_binding(
    facts: &Facts<'_>,
    path: &str,
    name: &str,
    line: Option<i64>,
    scope: Option<&str>,
) -> Result<Option<String>, Stop> {
    let mut found: Option<&Made> = None;
    for b in facts.of("syn.binding") {
        if facts.s(b, "path")? != Some(path) || facts.s(b, "name")? != Some(name) {
            continue;
        }
        if line.is_some() && facts.i(b, "line")? != line {
            continue;
        }
        if scope.is_some() && facts.s(b, "scope")? != scope {
            continue;
        }
        if !matches!(b.status, Status::Known) || found.is_some() {
            return Ok(None);
        }
        found = Some(*b);
    }
    match found {
        Some(b) => Ok(Some(facts.id(b)?)),
        None => Ok(None),
    }
}

/// THE LINE's OWN LOAD TEST for one credited binding: returns `Err(NAME_USED)` on uncertain/missing facts
/// (hard withhold), or `Ok(sites)` where each `(path, line, is_wrapped)` is an unread load of `credited`.
fn load_used_sites<'a>(
    facts: &Facts<'a>,
    ix: &GateIndex<'a>,
    paths: &[&str],
    credited: &str,
    name: &str,
    rule: LoadRule,
    url_entry_spans: &BTreeSet<(&'a str, [Option<i64>; 4])>,
    deferred_bs: &BTreeSet<String>,
) -> Result<Result<Vec<(String, i64, bool)>, &'static str>, Stop> {
    let mut sites: Vec<(String, i64, bool)> = Vec::new();
    for bs in facts.of("syn.binding_site") {
        let Some(p) = facts.s(bs, "path")? else { continue };
        if !paths.contains(&p) {
            continue;
        }
        let r = if matches!(bs.status, Status::Known) {
            if facts.s(bs, "site")? != Some(credited) {
                continue;
            }
            let Some(r) = facts.s(bs, "reference")?.and_then(|id| ix.refs_by_id.get(id).copied()) else {
                return Ok(Err(NAME_USED));
            };
            r
        } else {
            let Ok(bs_id) = facts.id(bs) else {
                return Ok(Err(NAME_USED));
            };
            if !deferred_bs.contains(&bs_id) {
                return Ok(Err(NAME_USED));
            }
            let Some(nd) = facts.i(bs, "node")? else {
                return Ok(Err(NAME_USED));
            };
            let Some(r) = facts.one_at("syn.reference", p, nd)? else {
                return Ok(Err(NAME_USED));
            };
            if !matches!(r.status, Status::Known) {
                return Ok(Err(NAME_USED));
            }
            let (Some(r_sc), Some(r_root)) = (facts.s(r, "scope")?, facts.s(r, "root")?.or(facts.s(r, "dotted")?)) else {
                return Ok(Err(NAME_USED));
            };
            let Some((b_sc, _)) = resolve_lexical_bindings(facts, ix, r_sc, r_root)? else {
                continue;
            };
            let site_id = match ix.bindings_by_scope_name.get(&(b_sc, r_root)).map(Vec::as_slice) {
                Some([b]) if matches!(b.status, Status::Known) => Some(facts.id(b)?),
                _ => None,
            };
            if site_id.as_deref() != Some(credited) {
                continue;
            }
            r
        };
        if !matches!(r.status, Status::Known) {
            return Ok(Err(NAME_USED));
        }
        if facts.s(r, "context")? != Some("load") {
            continue;
        }
        let r_line = facts.i(r, "line")?.unwrap_or(0).max(0);
        // a load of `__wrapped__` on the credited name: the decorator's own way back to the bare function;
        // a load of `__closure__` alongside any `.cell_contents` write in the file directly rewrites closure cells (PS5).
        if facts.s(r, "form")? == Some("attribute_chain") && facts.s(r, "root")? == Some(name) {
            let dotted = facts.s(r, "dotted")?.unwrap_or("");
            if dotted.split('.').skip(1).any(|a| a == "__closure__") {
                let writes_cell = facts.of("syn.reference").iter().any(|wr| {
                    facts.s(wr, "path").ok().flatten() == Some(p)
                        && facts.s(wr, "context").ok().flatten() != Some("load")
                        && facts
                            .s(wr, "dotted")
                            .ok()
                            .flatten()
                            .is_some_and(|d| d.split('.').next_back() == Some("cell_contents"))
                });
                if writes_cell {
                    return Ok(Err(STORE_OUTSIDE));
                }
            }
            if dotted.split('.').skip(1).any(|a| a == "__wrapped__") {
                sites.push((p.to_string(), r_line, true));
                continue;
            }
        }
        let parent = match facts.s(r, "parent_role")? {
            Some(e) => ix.enclosures_by_id.get(e).copied(),
            None => None,
        };
        let Some(pe) = parent else {
            sites.push((p.to_string(), r_line, false));
            continue;
        };
        if is_decorator_list_enclosure(facts, pe)? {
            continue;
        }
        let (class, role) = (facts.s(pe, "ancestor_class")?, facts.s(pe, "role")?);
        let is_plain_name = facts.s(r, "form")? == Some("name");
        match rule {
            LoadRule::ViewGuarded => {
                if (class == Some("Call") && role == Some("func") && is_plain_name)
                    || is_url_entry_arg(facts, ix, p, r, url_entry_spans)?
                {
                    continue;
                }
            }
            LoadRule::ViewUnguarded => {
                if is_url_entry_arg(facts, ix, p, r, url_entry_spans)? {
                    continue;
                }
            }
            LoadRule::ClassGuarded => {
                if (class == Some("ClassDef") && role == Some("bases"))
                    || is_read_class_registration(facts, ix, r, p)?
                { continue; }
            }
            LoadRule::Decorator => {
                if class == Some("Call") && role == Some("func") {
                    if let Some(call_node) = facts.s(pe, "ancestor")? {
                        let in_dec = ix.enclosures_by_inner.get(call_node).is_some_and(|list| {
                            list.iter().copied().any(|e2| {
                                facts.i(e2, "distance").ok().flatten() == Some(1)
                                    && is_decorator_list_enclosure(facts, e2).unwrap_or(false)
                            })
                        });
                        if in_dec {
                            continue;
                        }
                    }
                }
            }
            LoadRule::InbodyAnswer => {
                if is_plain_name
                    && ((class == Some("Call") && role == Some("func"))
                        || (class == Some("Raise") && role == Some("exc")))
                {
                    continue;
                }
            }
        }
        sites.push((p.to_string(), r_line, false));
    }
    Ok(Ok(sites))
}

/// Whether a parameter with `default_form == "name"` names a module-level closed-literal constant bound once in
/// `path` (e.g., `DEFAULT_PAGE = 1; def inside(request, page=DEFAULT_PAGE): ...`).
fn is_named_constant_default<'a>(facts: &Facts<'a>, ix: &GateIndex<'a>, path: &str, prm: &'a Made) -> Result<bool, Stop> {
    let Some(def_node_id) = facts.s(prm, "default")? else { return Ok(false) };
    let Some(nd) = ix.nodes_by_id.get(def_node_id).copied() else { return Ok(false) };
    let Some(n) = facts.i(nd, "node")? else { return Ok(false) };
    let Some(r) = facts.one_at("syn.reference", path, n)? else { return Ok(false) };
    if !matches!(r.status, Status::Known)
        || facts.s(r, "form")? != Some("name")
        || facts.i(r, "parts")? != Some(1)
    {
        return Ok(false);
    }
    let Some(cname) = facts.s(r, "dotted")? else { return Ok(false) };
    let Some(mod_sc) = module_scope(facts, path)? else { return Ok(false) };
    for imp in facts.of("syn.import") {
        if facts.s(imp, "path")? == Some(path) && facts.s(imp, "form")? == Some("star") {
            return Ok(false);
        }
    }
    for d in facts.of("pysyn.scope_declaration") {
        if facts.s(d, "path")? == Some(path) && facts.s(d, "name")? == Some(cname) {
            return Ok(false);
        }
    }
    let mut found = Vec::new();
    for b in facts.of("syn.binding") {
        if facts.s(b, "path")? == Some(path) && facts.s(b, "name")? == Some(cname) {
            found.push(*b);
        }
    }
    let [b] = found.as_slice() else { return Ok(false) };
    if !matches!(b.status, Status::Known)
        || facts.s(b, "scope")? != Some(mod_sc.as_str())
        || facts.s(b, "written_in")? != Some(mod_sc.as_str())
        || !matches!(facts.s(b, "construct")?, Some("assign" | "annotated_assign"))
    {
        return Ok(false);
    }
    let Some(sid) = facts.s(b, "statement")? else { return Ok(false) };
    let Some(st) = ix.stmts_by_id.get(sid).copied() else { return Ok(false) };
    if !super::in_module_body(facts, st)? {
        return Ok(false);
    }
    let Some(lit) = super::value_literal(facts, st)? else { return Ok(false) };
    Ok(super::closed_form(facts, lit)?.is_some())
}

/// Non-literal default parameter sites `(path, line)` on `def_id` (excluding closed literal constants).
/// Returns `Err(NAME_USED)` when any parameter fact is uncertain (hard withhold).
fn non_literal_default_sites<'a>(
    facts: &Facts<'a>,
    ix: &GateIndex<'a>,
    path: &str,
    def_id: &str,
) -> Result<Result<Vec<(String, i64)>, &'static str>, Stop> {
    let mut out = Vec::new();
    for prm in facts.of("syn.parameter") {
        if facts.s(prm, "path")? != Some(path) || facts.s(prm, "definition")? != Some(def_id) {
            continue;
        }
        if !matches!(prm.status, Status::Known) {
            return Ok(Err(NAME_USED));
        }
        if facts.b(prm, "has_default")? == Some(false) {
            continue;
        }
        match facts.s(prm, "default_form")? {
            Some("literal") => continue,
            Some("name") if is_named_constant_default(facts, ix, path, prm)? => continue,
            _ => {
                let line = facts.i(prm, "line")?.unwrap_or(0).max(0);
                out.push((path.to_string(), line));
            }
        }
    }
    Ok(Ok(out))
}

/// Whether any parameter of `def_id` in `path` has a non-literal default expression outside a module-level named
/// constant (used by `check_error_handler`).
fn has_non_literal_default<'a>(facts: &Facts<'a>, ix: &GateIndex<'a>, path: &str, def_id: &str) -> Result<bool, Stop> {
    match non_literal_default_sites(facts, ix, path, def_id)? {
        Ok(sites) => Ok(!sites.is_empty()),
        Err(_) => Ok(true),
    }
}

/// Collect parameter default sites `(path, line)` for an in-body guarded view whose `ib_read == "default_not_read"`.
pub(super) fn inbody_default_sites(facts: &Facts<'_>, path: &str, def_id: &str) -> Result<Vec<(String, i64)>, Stop> {
    let mut out = Vec::new();
    for prm in facts.of("syn.parameter") {
        if facts.s(prm, "path")? == Some(path)
            && facts.s(prm, "definition")? == Some(def_id)
            && facts.b(prm, "has_default")? != Some(false)
            && facts.s(prm, "default_form")? != Some("literal")
        {
            let line = facts.i(prm, "line")?.unwrap_or(0).max(0);
            out.push((path.to_string(), line));
        }
    }
    out.sort();
    out.dedup();
    Ok(out)
}

/// Analyze every view with strict PS5 read-contradicts-first ordering:
/// - Any Outcome-2 contradiction, uncertain/missing syntax fact, or explicitly withheld boundary (`error-handler-unread`,
///   `env-mutation`) inserts the view into `withheld` and emits ZERO assumed sites for it.
/// - Surviving views collect every bearing Outcome-3 assumption site into `assumed`.
pub(super) fn analyze<'a>(
    facts: &Facts<'a>,
    p: &PyInput,
    views: &[Asked<'a>],
    signin: &str,
    can_assume: bool,
) -> Result<AskResult, Stop> {
    let mut out = AskResult { withheld: BTreeMap::new(), assumed: BTreeMap::new() };
    if views.is_empty() {
        return Ok(out);
    }
    let paths = read_paths(facts)?;
    let ix = GateIndex::build(facts, &paths)?;
    let cut_assumed = cut_sites(facts, &ix, &paths)?;
    let deferred_bs = deferred_uncertain_binding_sites(facts, p, &ix, &paths)?;

    let list = as_list_with_deferred(facts, &ix, &deferred_bs)?;
    let w2b: Vec<&str> = STDLIB_W2B
        .iter()
        .map(|(a, _)| *a)
        .chain(DJANGO_W2B.iter().copied())
        .filter(|a| !W2B_OFF.contains(a))
        .collect();
    let marked = reach::reach(&list, &paths);
    let (gateway_hard, gateway_assumed) = reflective_gateway_analyze(facts, &ix, &paths)?;

    let mut url_entry_spans: BTreeSet<(&str, [Option<i64>; 4])> = BTreeSet::new();
    for ue in facts.of("django.url_entry") {
        if let Some(p) = facts.s(ue, "path")? {
            url_entry_spans.insert((p, span(facts, ue)?));
        }
    }

    let thing_check = check_things(facts, p, &ix, &paths, views, &url_entry_spans, can_assume)?;

    let short = signin.rsplit('.').next().unwrap_or(signin);
    for v in views {
        let mut hard: Option<&'static str> = None;
        let mut view_sites: Vec<super::AssumedSite> = Vec::new();
        let mut credited: Vec<(String, String, LoadRule)> = Vec::new();
        let mut seen_bindings: BTreeSet<String> = BTreeSet::new();

        // PS5 FIRST: app-wide read-contradictions, intentionally withheld boundaries (`env-mutation`),
        // uncertain reflective-gateway facts/gaps, and reach errors ALWAYS withhold with zero assumed shapes.
        if let Some(w) = thing_check.contradiction {
            hard = Some(w);
        } else if let Some(w) = thing_check.hard_withhold {
            hard = Some(w);
        } else if let Some(w) = gateway_hard {
            hard = Some(w);
        } else if marked.is_err() {
            hard = Some(NAME_USED);
        }

        // Per-view error-handler check (both `STORE_OUTSIDE` contradiction and `NAME_USED` unread stay withheld).
        if hard.is_none() {
            if let Some((handler_name, expected_status)) = v.inbody_error_handler {
                let root_uc = thing_check.root_urlconf.as_ref().map(|(rp, rsc)| (*rp, rsc.as_str()));
                if let Some(eh_w) = check_error_handler(facts, p, &ix, &paths, root_uc, handler_name, expected_status)? {
                    hard = Some(eh_w);
                }
            }
        }

        // 1. View's own definition binding (missing, duplicate, or uncertain withholds).
        if hard.is_none() {
            match unique_known_binding(facts, v.path, v.name, Some(v.line), None)? {
                Some(b) => {
                    seen_bindings.insert(b.clone());
                    let is_class = facts.by_id("syn.definition", v.def_id)?
                        .map(|d| facts.s(d, "definition_kind")).transpose()?.flatten() == Some("class");
                    let rule = if is_class {
                        LoadRule::ClassGuarded
                    } else if v.guard_on_def || v.inbody_answer_local.is_some() {
                        LoadRule::ViewGuarded
                    } else {
                        LoadRule::ViewUnguarded
                    };
                    credited.push((b, v.name.to_string(), rule));
                }
                None => hard = Some(NAME_USED),
            }
        }

        // 2. Credited decorator bindings on this view's definition.
        //    When uncredited decorators are also present (e.g. `@login_required(login_url=...)` or `@trace @login_required`),
        //    still inspect the sign-in decorator binding so direct rebinds of `login_required` are caught first (PS5).
        if hard.is_none() {
            let v_mod_scope = module_scope(facts, v.path)?;
            let mut found_any_dec_binding = false;
            if !v.has_uncredited_decorators {
                if let Some(decs) = ix.decs_by_def.get(v.def_id) {
                    for &d in decs {
                        if !matches!(d.status, Status::Known) {
                            hard = Some(NAME_USED);
                            break;
                        }
                        let Some(root) = facts.s(d, "root")? else {
                            hard = Some(NAME_USED);
                            break;
                        };
                        match unique_known_binding(facts, v.path, root, None, v_mod_scope.as_deref())? {
                            Some(b) => {
                                found_any_dec_binding = true;
                                if seen_bindings.insert(b.clone()) {
                                    credited.push((b, root.to_string(), LoadRule::Decorator));
                                }
                            }
                            None => {
                                hard = Some(NAME_USED);
                                break;
                            }
                        }
                    }
                }
            } else if v.guard_on_def {
                // Find the decorator(s) whose root resolves to `SIGNIN_DECORATOR` via lexical import binding.
                if let Some(decs) = ix.decs_by_def.get(v.def_id) {
                    for &d in decs {
                        if !matches!(d.status, Status::Known) {
                            continue;
                        }
                        let Some(root) = facts.s(d, "root")? else { continue };
                        let is_signin_root = match v_mod_scope.as_deref() {
                            Some(sc) => resolve_lexical_bindings(facts, &ix, sc, root)?.is_some_and(|(_, bs)| {
                                bs.iter().any(|sb| {
                                    matches!(sb, ScopeBinding::Import { target, .. } if target == signin || target == "django.contrib.auth.decorators" || target == "django.contrib.auth")
                                })
                            }),
                            None => root == short,
                        };
                        if is_signin_root {
                            match unique_known_binding(facts, v.path, root, None, v_mod_scope.as_deref())? {
                                Some(b) => {
                                    found_any_dec_binding = true;
                                    if seen_bindings.insert(b.clone()) {
                                        credited.push((b, root.to_string(), LoadRule::Decorator));
                                    }
                                }
                                None => {
                                    hard = Some(NAME_USED);
                                    break;
                                }
                            }
                        }
                    }
                }
            }
            if hard.is_none() && v.guard_on_def && !found_any_dec_binding {
                match unique_known_binding(facts, v.path, short, None, v_mod_scope.as_deref())? {
                    Some(b) => {
                        if seen_bindings.insert(b.clone()) {
                            credited.push((b, short.to_string(), LoadRule::Decorator));
                        }
                    }
                    None => hard = Some(NAME_USED),
                }
            }
        }

        // 3. Matched in-body answering callable or exception binding.
        if hard.is_none() {
            if let Some(local) = v.inbody_answer_local.as_deref() {
                let v_mod_scope = module_scope(facts, v.path)?;
                match unique_known_binding(facts, v.path, local, None, v_mod_scope.as_deref())? {
                    Some(b) => {
                        if seen_bindings.insert(b.clone()) {
                            credited.push((b, local.to_string(), LoadRule::InbodyAnswer));
                        }
                    }
                    None => hard = Some(NAME_USED),
                }
            }
        }

        // 4. Inspect stores, handings, and unread loads on each credited binding.
        let read_places: Vec<(&str, i64)> = Vec::new();
        let lists =
            Lists { w2b: &w2b, registration: &REGISTRATION, read_places: &read_places, paths: &paths, form_names: &[] };
        let mut store_places: BTreeSet<(String, i64)> = BTreeSet::new();
        for (b, name, rule) in &credited {
            if hard.is_some() {
                break;
            }
            let s = writes::stores(&list, b, &lists);
            let h = writes::handings(&list, b, &lists);
            match (s, h) {
                (Err(_), _) | (_, Err(_)) => {
                    hard = Some(NAME_USED);
                    break;
                }
                (Ok(stores), Ok(handings)) => {
                    for st in stores {
                        if st.w2a {
                            if st.root == writes::Root::Module
                                || (st.root == writes::Root::Credited
                                    && (is_gateway_dunder(&st.attribute) || st.attribute == "cell_contents"))
                            {
                                hard = Some(STORE_OUTSIDE);
                                break;
                            } else if st.root == writes::Root::ModuleTable {
                                view_sites.push(super::AssumedSite {
                                    shape: super::SHAPE_DYNAMIC_SITE,
                                    path: st.path.clone(),
                                    line: st.line.max(0),
                                });
                            } else {
                                store_places.insert((st.path.clone(), st.line.max(0)));
                                view_sites.push(super::AssumedSite {
                                    shape: super::SHAPE_NON_LOCAL_STORE,
                                    path: st.path,
                                    line: st.line.max(0),
                                });
                            }
                        } else if st.w2b || st.w3 {
                            store_places.insert((st.path.clone(), st.line.max(0)));
                            view_sites.push(super::AssumedSite {
                                shape: super::SHAPE_NON_LOCAL_STORE,
                                path: st.path,
                                line: st.line.max(0),
                            });
                        }
                    }
                    if hard.is_some() {
                        break;
                    }
                    let mut handing_places: BTreeSet<(String, i64)> = BTreeSet::new();
                    for hd in handings {
                        let pt = (hd.path.clone(), hd.line.max(0));
                        handing_places.insert(pt.clone());
                        if !store_places.contains(&pt) {
                            view_sites.push(super::AssumedSite {
                                shape: super::SHAPE_NAME_HANDED_ON,
                                path: hd.path,
                                line: hd.line.max(0),
                            });
                        }
                    }
                    match load_used_sites(facts, &ix, &paths, b, name, *rule, &url_entry_spans, &deferred_bs)? {
                        Err(w) => {
                            hard = Some(w);
                            break;
                        }
                        Ok(lsites) => {
                            for (lp, ll, is_wrapped) in lsites {
                                if is_wrapped {
                                    view_sites.push(super::AssumedSite {
                                        shape: super::SHAPE_DYNAMIC_SITE,
                                        path: lp,
                                        line: ll,
                                    });
                                } else if !handing_places.contains(&(lp.clone(), ll))
                                    && !store_places.contains(&(lp.clone(), ll))
                                {
                                    view_sites.push(super::AssumedSite {
                                        shape: super::SHAPE_NAME_HANDED_ON,
                                        path: lp,
                                        line: ll,
                                    });
                                }
                            }
                        }
                    }
                }
            }
        }

        // 5. Non-literal parameter defaults on the view definition (`view_default_expr`).
        if hard.is_none() && !v.inbody_default_caught {
            match non_literal_default_sites(facts, &ix, v.path, v.def_id)? {
                Err(w) => hard = Some(w),
                Ok(dsites) => {
                    for (dp, dl) in dsites {
                        view_sites.push(super::AssumedSite {
                            shape: super::SHAPE_VIEW_DEFAULT_EXPR,
                            path: dp,
                            line: dl,
                        });
                    }
                }
            }
        }

        if let Some(w) = hard {
            out.withheld.insert(v.id.clone(), w);
            continue;
        }

        // 6. No hard withhold fired for this view: assemble all bearing Outcome-3 assumption sites.
        view_sites.extend(thing_check.global_assumed.iter().cloned());
        view_sites.extend(gateway_assumed.iter().cloned());
        if let Ok(marks) = &marked {
            for m in marks {
                view_sites.push(super::AssumedSite {
                    shape: super::SHAPE_NON_LOCAL_STORE,
                    path: m.path.clone(),
                    line: m.line.max(0),
                });
            }
        }
        view_sites.extend(cut_assumed.iter().cloned());
        if let Some(pv) = thing_check.per_view_assumed.get(v.qualified) {
            view_sites.extend(pv.iter().cloned());
        }
        let env_sites = &thing_check.env_sites;
        if !env_sites.is_empty() || !v.logging_assumptions.is_empty() {
            let read_guard = !v.fails_candidate && !v.has_uncredited_decorators
                && (v.guard_on_def || v.inbody_answer_local.is_some());
            // Each environment site passed the application-wide mutator checks. Each logging
            // site belongs to this view's guard. A relevant write already withheld the entry.
            if !read_guard {
                out.withheld.insert(v.id.clone(), NAME_USED);
                continue;
            }
            for site in env_sites.iter().chain(&v.logging_assumptions) {
                view_sites.push(super::AssumedSite { shape: site.shape, path: site.path.to_owned(), line: site.line });
            }
        }
        for (sp, sl) in &thing_check.settings_import_calls {
            view_sites.push(super::AssumedSite {
                shape: super::SHAPE_SETTINGS_TOPLEVEL_CALL,
                path: sp.clone(),
                line: *sl,
            });
        }
        // If `non_local_store` already covers a site on `(path, line)` (e.g. `[v][0].lr = ...`), drop any duplicate
        // `name_handed_on` at that exact same `(path, line)`.
        let nl_lines: BTreeSet<(String, i64)> = view_sites
            .iter()
            .filter(|s| s.shape == super::SHAPE_NON_LOCAL_STORE || s.shape == super::SHAPE_DYNAMIC_SITE)
            .map(|s| (s.path.clone(), s.line))
            .collect();
        view_sites.retain(|s| {
            !(s.shape == super::SHAPE_NAME_HANDED_ON && nl_lines.contains(&(s.path.clone(), s.line)))
        });
        view_sites.sort();
        view_sites.dedup();
        if !view_sites.is_empty() {
            out.assumed.insert(v.id.clone(), view_sites);
        }
    }
    Ok(out)
}

/// Backwards-compatible wrapper returning the withheld map alone.
pub(super) fn withheld(
    facts: &Facts<'_>,
    p: &PyInput,
    views: &[Asked<'_>],
    signin: &str,
) -> Result<BTreeMap<String, &'static str>, Stop> {
    Ok(analyze(facts, p, views, signin, false)?.withheld)
}

#[cfg(test)]
mod tests {
    use super::{
        ENV_RELEVANT_KEYS, ERROR_HANDLER_RESPONSES, LIST_MUTATORS, LOGGING_CALL_METHODS, LOGGING_LEVEL_CONSTS,
        OS_ENVIRON_MUTATORS, expand_import_target, is_gateway_dunder, is_metadata_store_on_django_callable,
        is_safe_dynamic_site, is_safe_getattr_literal,
    };

    #[test]
    fn metadata_store_classifier_distinguishes_callable_metadata_from_module_and_class_stores() {
        // Non-dunder metadata stores on leaf Django callables belong to (3), not (2).
        assert!(is_metadata_store_on_django_callable("django.contrib.auth.decorators.login_required.note"));
        assert!(is_metadata_store_on_django_callable("django.contrib.auth.decorators.login_required.tag"));
        // Module-level replacements and class-attribute mutations remain (2).
        assert!(!is_metadata_store_on_django_callable("django.contrib.auth.decorators.login_required"));
        assert!(!is_metadata_store_on_django_callable("django.contrib.auth.models.AnonymousUser.is_authenticated"));
        assert!(!is_metadata_store_on_django_callable("django.http.HttpResponseForbidden.status_code"));
        assert!(!is_metadata_store_on_django_callable("django.conf.settings.MIDDLEWARE"));
        assert!(!is_metadata_store_on_django_callable("django.contrib.auth.decorators.login_required.__code__"));
        assert!(ENV_RELEVANT_KEYS.contains(&"DJANGO_SETTINGS_MODULE"));
        assert!(!ENV_RELEVANT_KEYS.contains(&"TZ"));
    }

    #[test]
    fn error_handler_response_positional_limits_reject_status_smuggling() {
        let by_name: std::collections::BTreeMap<&str, (i64, usize, &[&str])> = ERROR_HANDLER_RESPONSES
            .iter()
            .map(|c| (c.fq, (c.default_status, c.pos_slots.len(), c.required_slots)))
            .collect();
        assert_eq!(by_name.get("django.http.HttpResponseForbidden"), Some(&(403, 1, &[][..])));
        assert_eq!(by_name.get("django.http.HttpResponseNotFound"), Some(&(404, 1, &[][..])));
        assert_eq!(by_name.get("django.http.HttpResponse"), Some(&(200, 1, &[][..])));
        assert_eq!(
            by_name.get("django.shortcuts.render"),
            Some(&(200, 3, &["request", "template_name"][..]))
        );
        assert_eq!(by_name.get("django.http.JsonResponse"), Some(&(200, 1, &["data"][..])));
    }

    #[test]
    fn thing_use_tables_distinguish_mutators_and_plain_logging_reads() {
        for m in ["append", "extend", "insert", "pop", "remove", "clear", "reverse", "sort"] {
            assert!(LIST_MUTATORS.contains(&m));
        }
        assert!(!LIST_MUTATORS.contains(&"copy"));
        for m in ["clear", "pop", "popitem", "update"] {
            assert!(OS_ENVIRON_MUTATORS.contains(&m));
        }
        assert!(!OS_ENVIRON_MUTATORS.contains(&"get"));
        assert!(LOGGING_CALL_METHODS.contains(&"getLogger"));
        assert!(!LOGGING_CALL_METHODS.contains(&"Logger"));
        assert!(LOGGING_LEVEL_CONSTS.contains(&"INFO"));
        assert!(!LOGGING_LEVEL_CONSTS.contains(&"root"));
    }

    #[test]
    fn gateway_dunders_block_reflective_internals_and_allow_metadata() {
        for blocked in [
            "__class__",
            "__dict__",
            "__globals__",
            "__code__",
            "__defaults__",
            "__setattr__",
            "__delattr__",
            "__mro__",
            "__subclasses__",
        ] {
            assert!(is_gateway_dunder(blocked), "expected gateway dunder: {blocked}");
        }
        for allowed in ["__file__", "__name__", "__qualname__", "__module__", "__doc__", "__all__", "__init__", "__wrapped__"] {
            assert!(!is_gateway_dunder(allowed), "expected ordinary dunder outside gateway: {allowed}");
        }
    }

    #[test]
    fn safe_dynamic_sites_allow_non_dunder_getattr_including_user() {
        assert!(is_safe_dynamic_site("compile_call", None));
        assert!(is_safe_dynamic_site("dunder_all_use", None));
        assert!(is_safe_getattr_literal(Some("user")));
        assert!(is_safe_dynamic_site("getattr_call", Some("user")));
        assert!(is_safe_dynamic_site("getattr_call", Some("label")));
        assert!(!is_safe_dynamic_site("getattr_call", None));
        assert!(!is_safe_dynamic_site("getattr_call", Some("")));
        assert!(!is_safe_dynamic_site("getattr_call", Some("__dict__")));
        assert!(!is_safe_dynamic_site("getattr_call", Some("__setattr__")));
        assert!(!is_safe_dynamic_site("getattr_call", Some("__class__")));
        for writing in [
            "dict_use",
            "namespace_mapping_call",
            "setattr_call",
            "delattr_call",
            "exec_call",
            "eval_call",
            "attr_method_use",
            "builtin_name_load",
            "sys_modules_use",
            "import_module_call",
            "dunder_import_call",
        ] {
            assert!(!is_safe_dynamic_site(writing, None), "expected gateway dynamic site: {writing}");
        }
    }

    #[test]
    fn import_target_expansion_handles_from_import_and_dotted_import() {
        assert_eq!(
            expand_import_target("webapp.views", false, Some("attribute_chain"), "views.inside").as_deref(),
            Some("webapp.views.inside")
        );
        assert_eq!(
            expand_import_target("webapp.views", false, Some("name"), "views").as_deref(),
            Some("webapp.views")
        );
        assert_eq!(
            expand_import_target("django.http", true, Some("attribute_chain"), "django.http.HttpResponseForbidden")
                .as_deref(),
            Some("django.http.HttpResponseForbidden")
        );
        assert_eq!(
            expand_import_target("django.conf.settings", false, Some("attribute_chain"), "_conf.MIDDLEWARE").as_deref(),
            Some("django.conf.settings.MIDDLEWARE")
        );
    }
}
