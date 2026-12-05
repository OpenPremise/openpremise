//! The Django profile's fact-makers for the settings group, the folder named by its kinds file's prefix `django`: the
//! list of steps (`STEPS`), in the order of making, and one module a maker. The profile's input is the Python half's
//! (`Input::Py`): each maker reads the declaration's bytes (parsed by the tree's refusing parse), the checked
//! vocabulary list and the facts the steps before it made (the Python half's among them, read by kind and by operand
//! name through the checked list), and nothing else: no table, no rule set, no facts document, no file and no clock;
//! the startup and signing readers also inspect supplied syntax trees. A step calls no evaluator, holds no state between calls, and gives no gap
//! an index, and changes no fact an earlier step made. A naming operand's value is given by the one id function of
//! trunk/step.rs. Wherever a maker reads one file's facts for a statement about a launcher or a settings module, it
//! asks that file's syn.file_outcome first, and never reads the silence of a file that was not read as the absence of
//! a thing in it. Nothing the customer wrote stops a maker. A maker stops only on a fault of ours: the driver hands
//! it another stage's input; the checked list holds a kind this code writes with other operands, or does not hold it,
//! or holds no one gap kind; a fact it reads names an operand its kind does not declare; a file the Python half
//! names by a module name has no syn.file_outcome fact.

#![allow(dead_code)] // the facts word reaches the driver; a helper no step of it calls yet is kept

use std::cell::RefCell;
use std::collections::{BTreeMap, HashMap};

use crate::eval::kinds::{KindDecl, KindList, Sort};
use crate::json::{self, Value};
use crate::pysyn::runtime_scope::RuntimeScope;
use crate::trunk::step::{self, Entry, Handed, Input, Made, PyInput, Returned, Status, Stop};

mod second_factor;
mod chain_opt;
mod elevation;
mod asking;
mod decl_settings_module;
mod derived_read;
mod entry_guard;
mod inbody;
mod include_edge;
mod key_form;
mod launcher_default;
mod launcher_start;
mod listing_state;
mod path_component;
mod principal_read;
mod role_guard;
mod route_order;
mod settings_binding;
mod settings_item;
mod settings_state;
mod signout;
mod token_rules;
mod url_entry;
mod urlconf_list;
mod urls_read;
mod view_ref;

/// The steps' names: a closed list in code, never taken from an input.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Name {
    Elevation,
    ChainOpt,
    SecondFactor,
    DeclSettingsModule,
    LauncherDefault,
    LauncherPremises,
    SettingsBinding,
    SettingsItem,
    UrlconfList,
    UrlEntry,
    IncludeEdge,
    ViewRef,
    PathComponent,
    SettingsState,
    KeyForm,
    ListingState,
    RoleGuard,
    TokenExpiry,
    TokenVerifier,
    PrincipalRead,
    SignOut,
    EntryGuard,
}

impl Name {
    /// The step's name as the driver's lines write it.
    pub const fn word(self) -> &'static str {
        match self {
            Name::Elevation => "django_elevation",
            Name::ChainOpt => "django_chain_opt",
            Name::SecondFactor => "django_second_factor",
            Name::DeclSettingsModule => "django_decl_settings_module",
            Name::LauncherDefault => "django_launcher_default",
            Name::LauncherPremises => "django_launcher_premises",
            Name::SettingsBinding => "django_settings_binding",
            Name::SettingsItem => "django_settings_item",
            Name::UrlconfList => "django_urlconf_list",
            Name::UrlEntry => "django_url_entry",
            Name::IncludeEdge => "django_include_edge",
            Name::ViewRef => "django_view_ref",
            Name::PathComponent => "django_path_component",
            Name::SettingsState => "django_settings_state",
            Name::KeyForm => "django_key_form",
            Name::ListingState => "django_listing_state",
            Name::RoleGuard => "django_role_guard",
            Name::TokenExpiry => "django_token_expiry",
            Name::TokenVerifier => "django_token_verifier",
            Name::PrincipalRead => "django_principal_read",
            Name::SignOut => "django_signout",
            Name::EntryGuard => "django_entry_guard",
        }
    }
}

/// The list of steps, in the order of making: one entry a step, its name, its maker's module, its function and the
/// steps whose facts it reads: the Python half's, by their names in kernel/src/pysyn/mod.rs, and the earlier steps
/// of this list. The list is handed after the Python half's. The settings bindings' gaps of extent input are made by
/// the step that makes the bindings, so that no later step's gap leaves a binding out.
pub const STEPS: &[Entry] = &[
    Entry {
        name: Name::DeclSettingsModule.word(),
        module: "django/decl_settings_module.rs",
        step: decl_settings_module::make,
        reads: &[],
    },
    Entry {
        name: Name::LauncherDefault.word(),
        module: "django/launcher_default.rs",
        step: launcher_default::make,
        reads: &["outcome", "scopes", "shape", "bindings_source", "bindings_second_run", "census", "resolve"],
    },
    Entry {
        name: Name::SettingsBinding.word(),
        module: "django/settings_binding.rs",
        step: settings_binding::make,
        reads: &[
            "outcome",
            "modules",
            "scopes",
            "shape",
            "bindings_source",
            "dynamic_spelling",
            "bindings_second_run",
            "dynamic_least_set",
            "census",
            "django_decl_settings_module",
            "django_launcher_default",
        ],
    },
    Entry {
        name: Name::SettingsItem.word(),
        module: "django/settings_item.rs",
        step: settings_item::make,
        reads: &["shape", "django_settings_binding"],
    },
    Entry {
        name: Name::UrlconfList.word(),
        module: "django/urlconf_list.rs",
        step: urlconf_list::make,
        reads: &[
            "outcome",
            "modules",
            "scopes",
            "shape",
            "bindings_source",
            "dynamic_spelling",
            "imports",
            "bindings_second_run",
            "dynamic_least_set",
            "census",
            "resolve",
            "django_settings_binding",
        ],
    },
    Entry {
        name: Name::UrlEntry.word(),
        module: "django/url_entry.rs",
        step: url_entry::make,
        reads: &[
            "outcome",
            "modules",
            "scopes",
            "shape",
            "bindings_source",
            "dynamic_spelling",
            "imports",
            "bindings_second_run",
            "dynamic_least_set",
            "census",
            "resolve",
            "django_urlconf_list",
        ],
    },
    Entry {
        name: Name::IncludeEdge.word(),
        module: "django/include_edge.rs",
        step: include_edge::make,
        reads: &[
            "outcome",
            "modules",
            "scopes",
            "shape",
            "bindings_source",
            "dynamic_spelling",
            "imports",
            "bindings_second_run",
            "dynamic_least_set",
            "census",
            "resolve",
            "django_url_entry",
        ],
    },
    Entry {
        name: Name::ViewRef.word(),
        module: "django/view_ref.rs",
        step: view_ref::make,
        reads: &[
            "outcome",
            "modules",
            "scopes",
            "shape",
            "bindings_source",
            "dynamic_spelling",
            "imports",
            "bindings_second_run",
            "dynamic_least_set",
            "census",
            "resolve",
            "django_url_entry",
        ],
    },
    Entry {
        name: Name::PathComponent.word(),
        module: "django/path_component.rs",
        step: path_component::make,
        reads: &[
            "outcome",
            "modules",
            "scopes",
            "shape",
            "bindings_source",
            "dynamic_spelling",
            "imports",
            "bindings_second_run",
            "dynamic_least_set",
            "census",
            "resolve",
            "django_decl_settings_module",
            "django_launcher_default",
            "django_settings_binding",
            "django_settings_item",
            "django_urlconf_list",
            "django_url_entry",
            "django_include_edge",
            "django_view_ref",
        ],
    },
    Entry {
        name: Name::SettingsState.word(),
        module: "django/settings_state.rs",
        step: settings_state::make,
        reads: &[
            "django_decl_settings_module",
            "django_launcher_default",
            "django_settings_binding",
            "django_settings_item",
            "pinned_package",
        ],
    },
    Entry {
        name: Name::KeyForm.word(),
        module: "django/key_form.rs",
        step: key_form::make,
        reads: &[
            "outcome",
            "modules",
            "scopes",
            "shape",
            "bindings_source",
            "dynamic_spelling",
            "imports",
            "bindings_second_run",
            "dynamic_least_set",
            "census",
            "resolve",
            "control",
            "pinned_package",
            "django_decl_settings_module",
            "django_launcher_default",
            "django_settings_binding",
            "django_settings_item",
        ],
    },
    Entry {
        name: Name::ListingState.word(),
        module: "django/listing_state.rs",
        step: listing_state::make,
        reads: &[
            "outcome",
            "modules",
            "scopes",
            "shape",
            "bindings_source",
            "dynamic_spelling",
            "imports",
            "bindings_second_run",
            "dynamic_least_set",
            "census",
            "resolve",
            "django_decl_settings_module",
            "django_launcher_default",
            "django_settings_binding",
            "django_settings_item",
            "django_urlconf_list",
            "django_url_entry",
            "django_include_edge",
            "django_view_ref",
            "django_path_component",
            "django_settings_state",
            "pinned_package",
        ],
    },
    Entry {
        name: Name::EntryGuard.word(),
        module: "django/entry_guard.rs",
        step: entry_guard::make,
        reads: &[
            "outcome",
            "modules",
            "scopes",
            "shape",
            "bindings_source",
            "dynamic_spelling",
            "imports",
            "bindings_second_run",
            "dynamic_least_set",
            "census",
            "resolve",
            "django_decl_settings_module",
            "django_launcher_default",
            "django_settings_binding",
            "django_settings_item",
            "django_urlconf_list",
            "django_url_entry",
            "django_include_edge",
            "django_view_ref",
            "django_path_component",
            "django_settings_state",
            "django_listing_state",
            "pinned_package",
        ],
    },
    Entry {
        name: Name::RoleGuard.word(),
        module: "django/role_guard.rs",
        step: role_guard::make,
        reads: &[
            "outcome",
            "modules",
            "scopes",
            "shape",
            "bindings_source",
            "dynamic_spelling",
            "imports",
            "bindings_second_run",
            "dynamic_least_set",
            "census",
            "pinned_package",
            "django_decl_settings_module",
            "django_launcher_default",
            "django_settings_binding",
            "django_settings_item",
            "django_urlconf_list",
            "django_url_entry",
            "django_include_edge",
            "django_view_ref",
            "django_settings_state",
            "django_listing_state",
        ],
    },
    Entry {
        name: Name::TokenExpiry.word(),
        module: "django/token_rules.rs",
        step: token_rules::make_expiry,
        reads: &[
            "outcome",
            "modules",
            "scopes",
            "shape",
            "bindings_source",
            "dynamic_spelling",
            "imports",
            "bindings_second_run",
            "dynamic_least_set",
            "census",
            "resolve",
            "pinned_package",
            "django_decl_settings_module",
            "django_launcher_default",
            "django_settings_binding",
            "django_settings_item",
            "django_settings_state",
            "django_urlconf_list",
            "django_url_entry",
            "django_include_edge",
            "django_listing_state",
        ],
    },
    Entry {
        name: Name::TokenVerifier.word(),
        module: "django/token_rules.rs",
        step: token_rules::make_verifier,
        reads: &[
            "outcome",
            "modules",
            "scopes",
            "shape",
            "bindings_source",
            "dynamic_spelling",
            "imports",
            "bindings_second_run",
            "dynamic_least_set",
            "census",
            "resolve",
            "pinned_package",
            "django_decl_settings_module",
            "django_launcher_default",
            "django_settings_binding",
            "django_settings_item",
            "django_settings_state",
            "django_urlconf_list",
            "django_url_entry",
            "django_include_edge",
            "django_listing_state",
        ],
    },
    Entry {
        name: Name::PrincipalRead.word(),
        module: "django/principal_read.rs",
        step: principal_read::make,
        reads: &[
            "outcome",
            "modules",
            "scopes",
            "shape",
            "bindings_source",
            "bindings_second_run",
            "dynamic_spelling",
            "dynamic_least_set",
            "imports",
            "census",
            "control",
            "pinned_package",
            "django_url_entry",
            "django_view_ref",
            "django_path_component",
            "django_listing_state",
            "django_entry_guard",
            "django_settings_binding",
            "django_urlconf_list",
            "django_include_edge",
        ],
    },
    Entry {
        name: Name::SignOut.word(),
        module: "django/signout.rs",
        step: signout::make,
        reads: &[
            "outcome", "modules", "scopes", "shape", "bindings_source", "imports",
            "bindings_second_run", "resolve", "dynamic_spelling", "dynamic_least_set", "pinned_package",
            "django_settings_binding", "django_settings_item",
            "django_urlconf_list", "django_url_entry", "django_include_edge", "django_view_ref",
            "django_settings_state", "django_listing_state",
        ],
    },
    Entry {
        name: Name::SecondFactor.word(),
        module: "django/second_factor.rs",
        step: second_factor::make,
        reads: &[
            "outcome",
            "modules",
            "scopes",
            "shape",
            "bindings_source",
            "dynamic_spelling",
            "imports",
            "bindings_second_run",
            "dynamic_least_set",
            "census",
            "resolve",
            "pinned_package",
            "django_decl_settings_module",
            "django_launcher_default",
            "django_settings_binding",
            "django_settings_item",
            "django_urlconf_list",
            "django_url_entry",
            "django_include_edge",
            "django_view_ref",
            "django_path_component",
            "django_settings_state",
            "django_listing_state",
        ],
    },
    Entry {
        name: Name::ChainOpt.word(),
        module: "django/chain_opt.rs",
        step: chain_opt::make,
        reads: &[
            "outcome",
            "modules",
            "scopes",
            "shape",
            "bindings_source",
            "dynamic_spelling",
            "imports",
            "bindings_second_run",
            "dynamic_least_set",
            "census",
            "django_decl_settings_module",
            "django_launcher_default",
            "django_settings_binding",
            "django_settings_item",
            "django_urlconf_list",
            "django_url_entry",
            "django_include_edge",
            "django_view_ref",
            "django_path_component",
            "django_settings_state",
            "django_listing_state",
            "pinned_package",
        ],
    },
    Entry {
        name: Name::Elevation.word(),
        module: "django/elevation.rs",
        step: elevation::make,
        reads: &[
            "outcome",
            "modules",
            "scopes",
            "shape",
            "bindings_source",
            "dynamic_spelling",
            "imports",
            "bindings_second_run",
            "dynamic_least_set",
            "census",
            "links",
            "resolve",
            "django_decl_settings_module",
            "django_launcher_default",
            "django_settings_binding",
            "django_settings_item",
            "django_urlconf_list",
            "django_url_entry",
            "django_include_edge",
            "django_view_ref",
            "django_path_component",
            "django_settings_state",
            "django_listing_state",
            "pinned_package",
        ],
    },
    // The shared assumption kind belongs to this module in the maker registry.
    // Optional Django groups have already emitted their decision inputs; a group
    // absent from the handed profile contributes no input or condition.
    Entry {
        name: Name::LauncherPremises.word(),
        module: "django/entry_guard.rs",
        step: entry_guard::launcher_premises,
        reads: &["django_launcher_default", "django_decl_settings_module", "django_entry_guard"],
    },
];

/// The gap kind's operand the driver gives and a step does not return.
const INDEX: &str = "index";

/// The one word of a file's outcome that says the file was read.
pub(super) const ACCEPTED: &str = "accepted";

pub(super) const LOGGING_RETURNS: &str = "logging-call-returns";

pub(super) const ASSUMPTION_KIND: &str = "django.withheld_assumption";

#[derive(Clone, Copy, Eq, Ord, PartialEq, PartialOrd)]
pub(super) struct WithheldSite<'a> {
    pub shape: &'static str,
    pub path: &'a str,
    pub line: i64,
}

/// The seven form words of a literal of the closed forms.
pub(super) const CLOSED_FORMS: &[&str] = &["str", "int", "bool", "none", "list", "tuple", "dict"];

/// The profile's input, or a stop where the driver hands another stage's.
pub(super) fn input<'a>(given: &'a Handed) -> Result<&'a PyInput, Stop> {
    match given.input {
        Input::Py(p) => Ok(p),
        Input::Pd(_) => Err(Stop),
        Input::My(_) => Err(Stop),
        Input::Po(_) => Err(Stop),
        Input::Ho(_) => Err(Stop),
        Input::Js(_) | Input::Express { .. } => Err(Stop),
    }
}

/// The declaration's members, where its bytes are one JSON object with no key twice; none otherwise.
pub(super) fn declaration(p: &PyInput) -> Option<Vec<(String, Value)>> {
    match json::parse_unique(&p.declaration) {
        Ok(Value::Obj(m)) => Some(m),
        _ => None,
    }
}

/// The declared roots: the texts of the declaration's `app_roots` list, as they stand.
pub(super) fn roots(p: &PyInput) -> Vec<String> {
    let Some(decl) = declaration(p) else { return Vec::new() };
    match json::get(&decl, "app_roots") {
        Some(Value::Arr(a)) => a.iter().filter_map(Value::as_str).map(str::to_string).collect(),
        _ => Vec::new(),
    }
}

/// Whether a path is under a root: it begins with the root and a slash (a root `.` holds nothing).
pub(super) fn under_root(roots: &[String], path: &str) -> bool {
    roots.iter().any(|r| r != "." && path.len() > r.len() + 1 && path.starts_with(r.as_str()) && path.as_bytes()[r.len()] == b'/')
}

/// Where a library or standard-library module name is shadowed by a file or package in the input.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub(super) enum RepoShadow {
    /// No file or package in the input shadows the module or any enclosing package prefix.
    None,
    /// A file or package under the repository root or a declared import root shadows the module.
    UnderRoots,
    /// A file or package outside the declared import roots (for example beside a nested launcher) shadows the module.
    OutsideRoots,
}

/// Normalize a relative path or root by stripping leading `./` segments and trailing `/`.
fn norm_rel(s: &str) -> &str {
    let mut t = s.trim_end_matches('/');
    while let Some(rest) = t.strip_prefix("./") {
        t = rest;
    }
    if t == "." { "" } else { t }
}

/// Whether a repository path names a Python source, bytecode, or extension module file (not docs, templates, or
/// locale data such as `locale/os/LC_MESSAGES/...`).
fn is_python_module_file(path: &str) -> bool {
    path.ends_with(".py")
        || path.ends_with(".pyi")
        || path.ends_with(".pyc")
        || path.ends_with(".so")
        || path.ends_with(".pyd")
}

/// Whether `rel_path` (normalized, relative to a candidate root) is an exact standalone Python module file
/// (`{slash}.{py,pyi,pyc,so,pyd}` or ABI-tagged `{slash}.*.{so,pyd}`) or a regular package initializer
/// (`{slash}/__init__.{py,pyi,pyc,so,pyd}` or `{slash}/__init__.*.{so,pyd}`) for module path `slash`.
fn matches_exact_module_file(rel_path: &str, slash: &str) -> bool {
    let matches_stem = |path: &str, stem: &str| -> bool {
        let Some(rest) = path.strip_prefix(stem) else {
            return false;
        };
        if matches!(rest, ".py" | ".pyi" | ".pyc" | ".so" | ".pyd") {
            return true;
        }
        // ABI-tagged CPython extension module, e.g. `logging.cpython-314-darwin.so` or `logging.abi3.so`
        rest.starts_with('.') && !rest.contains('/') && (rest.ends_with(".so") || rest.ends_with(".pyd"))
    };
    if matches_stem(rel_path, slash) {
        return true;
    }
    if let Some(after) = rel_path.strip_prefix(slash).and_then(|s| s.strip_prefix('/')) {
        if matches_stem(after, "__init__") {
            return true;
        }
    }
    false
}

/// Whether `rel_path` lies inside directory `{slash}/` (a namespace-package / directory-prefix candidate without
/// establishing regular-package `__init__` or exact submodule import precedence against site-packages).
fn matches_namespace_dir(rel_path: &str, slash: &str) -> bool {
    rel_path.strip_prefix(slash).is_some_and(|s| s.starts_with('/'))
}

fn runtime_module_endings(p: &PyInput) -> Vec<String> {
    let table = p.tables.get("module-file-endings.json").and_then(|bytes| json::parse_unique(bytes).ok());
    match table.as_ref().and_then(|value| value.get("all")) {
        Some(Value::Arr(endings)) => endings.iter().filter_map(Value::as_str).map(str::to_owned).collect(),
        _ => vec![".py".to_owned()],
    }
}

fn matches_runtime_module_file(rel_path: &str, slash: &str, endings: &[String]) -> bool {
    rel_path.strip_prefix(slash).is_some_and(|rest| {
        let suffix = rest.strip_prefix("/__init__").unwrap_or(rest);
        endings.iter().any(|ending| ending == suffix)
    })
}

/// Classify a single repository path against `slashes` (all module prefixes of `module`, ordered from deepest to
/// top-level package so `slashes.last()` is the top-level package/module) and declared roots:
/// - `RepoShadow::UnderRoots` ONLY for a standalone file or regular package initializer with an exact runtime
///   suffix for the top-level module/package
///   directly under a declared root (an installed regular parent package takes precedence over a nested file inside
///   a namespace directory lacking `__init__.*`, so a nested child without its enclosing top-level regular package
///   never promotes to `UnderRoots`);
/// - `RepoShadow::OutsideRoots` for a matching module/package outside declared roots OR a nested/namespace-directory
///   candidate whose enclosing package precedence is unexamined;
/// - `RepoShadow::None` otherwise.
fn classify_repo_path(
    raw: &str,
    slashes: &[String],
    norm_roots: &[String],
    root_includes_repo_top: bool,
    runtime_endings: &[String],
) -> RepoShadow {
    let path = norm_rel(raw);
    if path.is_empty() || !is_python_module_file(path) {
        return RepoShadow::None;
    }
    let Some(top_slash) = slashes.last().map(String::as_str) else {
        return RepoShadow::None;
    };
    let mut found_candidate = false;
    // 1. Check directly under each declared import root (e.g. `src/django/...`).
    for r in norm_roots {
        if let Some(rel) = path.strip_prefix(r.as_str()).and_then(|s| s.strip_prefix('/')) {
            if matches_runtime_module_file(rel, top_slash, runtime_endings) {
                return RepoShadow::UnderRoots;
            }
            if slashes.iter().any(|sl| matches_exact_module_file(rel, sl) || matches_namespace_dir(rel, sl)) {
                found_candidate = true;
            }
        }
    }
    // 2. Check at repository root (`path` directly).
    if matches_runtime_module_file(path, top_slash, runtime_endings) {
        if root_includes_repo_top || norm_roots.is_empty() {
            return RepoShadow::UnderRoots;
        }
        return RepoShadow::OutsideRoots;
    }
    if slashes.iter().any(|sl| matches_exact_module_file(path, sl) || matches_namespace_dir(path, sl)) {
        found_candidate = true;
    }
    // 3. Check nested under any subdirectory (e.g. `scripts/django/urls.py` or `scripts/logging.pyc`).
    for (idx, ch) in path.char_indices() {
        if ch == '/' {
            let tail = &path[idx + 1..];
            if slashes.iter().any(|sl| matches_exact_module_file(tail, sl) || matches_namespace_dir(tail, sl)) {
                found_candidate = true;
                break;
            }
        }
    }
    if found_candidate { RepoShadow::OutsideRoots } else { RepoShadow::None }
}

/// Pure core of [`module_in_repo`]: classifies a target `module` against declared roots, `pysyn.module_name` entries,
/// `syn.file_outcome` paths, and `p.loaded.repo_paths`.
fn classify_module_sources(
    module: &str,
    raw_roots: &[String],
    module_names: &[&str],
    outcome_paths: &[&str],
    repo_paths: &[&str],
    runtime_endings: &[String],
) -> RepoShadow {
    let mut prefixes: Vec<&str> = Vec::new();
    let mut end = module.len();
    loop {
        if end > 0 {
            prefixes.push(&module[..end]);
        }
        match module[..end].rfind('.') {
            Some(dot) => end = dot,
            None => break,
        }
    }
    let Some(&top_mod) = prefixes.last() else {
        return RepoShadow::None;
    };
    let root_includes_repo_top = raw_roots.iter().any(|r| norm_rel(r).is_empty());
    let norm_roots: Vec<String> = raw_roots
        .iter()
        .map(|r| norm_rel(r).to_string())
        .filter(|r| !r.is_empty())
        .collect();
    let mut found_outside = false;
    for &m in module_names {
        if m == top_mod {
            return RepoShadow::UnderRoots;
        }
        if prefixes.contains(&m) {
            found_outside = true;
        }
    }
    let slashes: Vec<String> = prefixes.iter().map(|pref| pref.replace('.', "/")).collect();
    for &path in outcome_paths.iter().chain(repo_paths.iter()) {
        match classify_repo_path(path, &slashes, &norm_roots, root_includes_repo_top, runtime_endings) {
            RepoShadow::UnderRoots => return RepoShadow::UnderRoots,
            RepoShadow::OutsideRoots => found_outside = true,
            RepoShadow::None => {}
        }
    }
    if found_outside { RepoShadow::OutsideRoots } else { RepoShadow::None }
}

/// THE ONE SHADOWING CHECK, asked at every credit of a library or standard-library name: whether `module` or any
/// enclosing package prefix resolves to a Python module or package anywhere in the input (`pysyn.module_name`,
/// `syn.file_outcome`, and every Python file of `p.loaded.repo_paths`). A top-level regular package or standalone
/// module positively resolved under the declared import roots returns `UnderRoots`; a candidate outside declared
/// roots or an unexamined namespace-directory child (without its top-level regular package `__init__.*`) returns
/// `OutsideRoots`; otherwise `None`.
pub(super) fn module_in_repo(facts: &Facts, p: &PyInput, module: &str) -> Result<RepoShadow, Stop> {
    let raw_roots = roots(p);
    let mut module_names: Vec<&str> = Vec::new();
    for f in facts.of("pysyn.module_name") {
        if f.status == Status::Known && let Some(m) = facts.s(f, "module")? {
            module_names.push(m);
        }
    }
    let mut outcome_paths: Vec<&str> = Vec::new();
    for o in facts.of("syn.file_outcome") {
        if let Some(path) = facts.s(o, "path")? {
            outcome_paths.push(path);
        }
    }
    let repo_paths: Vec<&str> = p.loaded.repo_paths.iter().map(String::as_str).collect();
    let runtime_endings = runtime_module_endings(p);
    let shadow = classify_module_sources(module, &raw_roots, &module_names, &outcome_paths, &repo_paths, &runtime_endings);
    if shadow == RepoShadow::None && !facts.import_inventory()?.whole {
        return Ok(RepoShadow::OutsideRoots);
    }
    Ok(shadow)
}

/// Whether `module` or any enclosing package prefix is shadowed anywhere in the input (under or outside declared roots).
pub(super) fn library_shadowed(facts: &Facts, p: &PyInput, module: &str) -> Result<bool, Stop> {
    Ok(module_in_repo(facts, p, module)? != RepoShadow::None)
}

/// Whether a Django framework module (`django` or `django.*`) is shadowed under declared roots (read-contradicts)
/// versus unreached outside declared roots (`local_package_shadow_unreached`, emitted by `entry_guard.rs`). Non-Django
/// modules (such as `os` or `logging`) remain withheld on any repository shadow.
pub(super) fn library_shadowed_hard(facts: &Facts, p: &PyInput, module: &str) -> Result<bool, Stop> {
    let is_django = module == "django" || module.starts_with("django.");
    if !is_django || kind_decl(facts.kinds, ASSUMED_SHAPE_KIND).is_none() {
        return library_shadowed(facts, p, module);
    }
    match module_in_repo(facts, p, module)? {
        RepoShadow::None => Ok(false),
        RepoShadow::UnderRoots => Ok(true),
        // The entry guard can carry this uncertainty only when it can name a source path.
        RepoShadow::OutsideRoots => Ok(outside_root_django_shadow_paths(facts, p)?.is_empty()),
    }
}

/// Repository paths holding a local `django` package or module outside declared import roots (unreached shadow
/// candidates). Empty whenever no local `django` exists or when a local `django` resolves positively under roots
/// (which stays a hard read-contradiction).
pub(super) fn outside_root_django_shadow_paths(facts: &Facts, p: &PyInput) -> Result<Vec<String>, Stop> {
    if module_in_repo(facts, p, "django")? != RepoShadow::OutsideRoots {
        return Ok(Vec::new());
    }
    let raw_roots = roots(p);
    let root_includes_repo_top = raw_roots.iter().any(|r| norm_rel(r).is_empty());
    let norm_roots: Vec<String> = raw_roots
        .iter()
        .map(|r| norm_rel(r).to_string())
        .filter(|r| !r.is_empty())
        .collect();
    let slashes = vec!["django".to_string()];
    let runtime_endings = runtime_module_endings(p);
    let mut out: Vec<String> = Vec::new();
    for o in facts.of("syn.file_outcome") {
        if let Some(path) = facts.s(o, "path")? {
            if classify_repo_path(path, &slashes, &norm_roots, root_includes_repo_top, &runtime_endings) == RepoShadow::OutsideRoots {
                out.push(path.to_string());
            }
        }
    }
    for path in &p.loaded.repo_paths {
        if classify_repo_path(path, &slashes, &norm_roots, root_includes_repo_top, &runtime_endings) == RepoShadow::OutsideRoots {
            out.push(path.clone());
        }
    }
    out.sort();
    out.dedup();
    Ok(out)
}

/// The assumed-shape fact kind declared in `kernel/profiles/python/django/identity/KINDS.maker.json`
/// and wired in `kernel/profiles/python/django/CLAIMS-TABLE.json` (`assumed_shapes`).
pub(super) const ASSUMED_SHAPE_KIND: &str = "django.assumed_shape";

/// Active shape words emitted by the Django reader, each listed in `CLAIMS-TABLE.json`.
pub(super) const SHAPE_DECORATOR_FORM: &str = "django.decorator_form";
pub(super) const SHAPE_VIEW_DEFAULT_EXPR: &str = "django.view_default_expr";
pub(super) const SHAPE_NON_LOCAL_STORE: &str = "django.non_local_store";
pub(super) const SHAPE_DYNAMIC_SITE: &str = "django.dynamic_site";
pub(super) const SHAPE_NAME_HANDED_ON: &str = "django.name_handed_on";
pub(super) const SHAPE_SETTINGS_TOPLEVEL_CALL: &str = "django.settings_toplevel_call";
pub(super) const SHAPE_SETTINGS_NOT_DECLARED: &str = "django.settings_not_declared";
pub(super) const SHAPE_MIDDLEWARE_CUSTOM: &str = "django.middleware_custom";
pub(super) const SHAPE_SESSION_ENGINE_CUSTOM: &str = "django.session_engine_custom";
pub(super) const SHAPE_AUTH_BACKENDS_CUSTOM: &str = "django.auth_backends_custom";
pub(super) const SHAPE_AUXILIARY_FILE_UNREAD: &str = "django.auxiliary_file_unread";
pub(super) const SHAPE_IMPORT_UNREAD: &str = "django.import_unread";
pub(super) const SHAPE_LOCAL_PACKAGE_SHADOW_UNREACHED: &str = "django.local_package_shadow_unreached";

/// One unread-shape site emitted as a `django.assumed_shape` fact anchored to a `django.entry_guard` fact.
#[derive(Clone, Debug, PartialEq, Eq, PartialOrd, Ord)]
pub(super) struct AssumedSite {
    pub shape: &'static str,
    pub path: String,
    pub line: i64,
}

impl AssumedSite {
    pub(super) fn fact_kind(&self) -> &'static str {
        match self.shape {
            "env-mutation" | "local-pkg-shadow" | LOGGING_RETURNS => ASSUMPTION_KIND,
            _ => ASSUMED_SHAPE_KIND,
        }
    }
}

/// Build a premise draft anchored to `on_entry_id` (`django.entry_guard`).
pub(super) fn assumed_shape_draft(site: &AssumedSite, on_entry_id: &str) -> Draft {
    Draft::known(
        site.fact_kind(),
        vec![
            ("shape", Value::Str(site.shape.to_string())),
            ("path", Value::Str(site.path.clone())),
            ("line", Value::Int(site.line.max(0).to_string())),
            ("on_kind", Value::Str(entry_guard::KIND.to_string())),
            ("on", Value::Str(on_entry_id.to_string())),
        ],
    )
}

#[derive(Default)]
struct PlaceRows {
    by_node: HashMap<i64, Vec<usize>>,
    stopped: Option<Stop>,
}

#[derive(Default)]
struct Places {
    by_path: HashMap<String, PlaceRows>,
    stopped: Option<Stop>,
}
#[derive(Default)]
struct IdRows {
    by_id: HashMap<String, usize>,
    stopped: Option<Stop>,
}

#[derive(Default)]
struct NamedBindings {
    rows: HashMap<String, HashMap<String, Vec<usize>>>,
    bad_name: HashMap<String, Stop>,
    bad_path: Option<Stop>,
}

#[derive(Default)]
struct FactIndexes {
    places: HashMap<String, Places>,
    ids: HashMap<String, IdRows>,
}

/// The facts made before a step, read by kind and by operand name through the checked list.
pub(super) struct Facts<'a> {
    pub kinds: &'a KindList,
    given: &'a Handed<'a>,
    inventory: std::cell::OnceCell<Result<crate::pysyn::imports::Listing, Stop>>,
    launchers: std::cell::OnceCell<Result<Vec<usize>, Stop>>,
    by_kind: BTreeMap<&'a str, Vec<&'a Made>>,
    named_bindings: std::cell::OnceCell<NamedBindings>,
    operand_slots: HashMap<&'a str, HashMap<&'a str, usize>>,
    indexes: Option<RefCell<FactIndexes>>,
    scope: RuntimeScope,
}

impl<'a> Facts<'a> {
    pub fn new(given: &'a Handed) -> Facts<'a> {
        Self::with_scope(given, RuntimeScope::default())
    }

    /// The index shared by the production URL readers and route census.
    pub fn runtime(given: &'a Handed) -> Facts<'a> {
        Self::with_scope(given, RuntimeScope::from_handed(given))
    }

    fn with_scope(given: &'a Handed, scope: RuntimeScope) -> Facts<'a> {
        let mut by_kind: BTreeMap<&str, Vec<&Made>> = BTreeMap::new();
        // A maker usually emits runs of a single kind. Preserve their order while
        // looking up the destination bucket once per run.
        for run in given.made.chunk_by(|left, right| left.kind == right.kind) {
            let bucket = by_kind.entry(run[0].kind.as_str()).or_default();
            bucket.extend(run.iter().filter(|row| scope.keeps_fact(row)));
        }
        let mut operand_slots = HashMap::new();
        for decl in given.kinds.files.iter().flat_map(|file| &file.kinds) {
            operand_slots.entry(decl.id.as_str()).or_insert_with(|| {
                let mut slots = HashMap::new();
                for (index, name) in represented_operands(decl).enumerate() {
                    slots.entry(name).or_insert(index);
                }
                slots
            });
        }
        Facts {
            named_bindings: std::cell::OnceCell::new(),
            operand_slots,
            kinds: given.kinds, given, inventory: std::cell::OnceCell::new(),
            launchers: std::cell::OnceCell::new(), by_kind, indexes: None, scope,
        }
    }

    /// Build each requested kind's index on first use by a reader that does repeated lookups.
    pub(super) fn with_indexed_lookups(mut self) -> Self {
        self.indexes = Some(RefCell::new(FactIndexes::default()));
        self
    }

    /// The original predicate reads path for every row and name only in the selected file.
    /// Keep the first errors in that order and all matching rows in maker order.
    pub(super) fn bindings_named(&self, path: &str, name: &str) -> Result<Vec<&'a Made>, Stop> {
        let rows = self.of("syn.binding");
        let bindings = self.named_bindings.get_or_init(|| {
            let mut index = NamedBindings::default();
            for (position, &row) in rows.iter().enumerate() {
                let file = match self.s(row, "path") {
                    Ok(Some(file)) => file,
                    Ok(None) => continue,
                    Err(error) => {
                        index.bad_path = Some(error);
                        break;
                    }
                };
                match self.s(row, "name") {
                    Ok(Some(key)) => {
                        let names = index.rows.entry(file.to_owned()).or_default();
                        names.entry(key.to_owned()).or_default().push(position);
                    }
                    Ok(None) => {}
                    Err(error) => {
                        index.bad_name.entry(file.to_owned()).or_insert(error);
                    }
                }
            }
            index
        });
        if let Some(error) = bindings.bad_name.get(path).or(bindings.bad_path.as_ref()) {
            return Err(error.clone());
        }
        let positions = bindings.rows.get(path).and_then(|names| names.get(name));
        Ok(positions.into_iter().flatten().map(|&i| rows[i]).collect())
    }

    fn index_places(&self, rows: &[&'a Made]) -> Places {
        let mut places = Places::default();
        for (index, &row) in rows.iter().enumerate() {
            let path = match self.s(row, "path") {
                Ok(Some(path)) => path,
                Ok(None) => continue,
                Err(error) => {
                    // Every scan stops here unless it has already stopped on its own path.
                    places.stopped = Some(error);
                    break;
                }
            };
            let place = places.by_path.entry(path.to_owned()).or_default();
            if place.stopped.is_some() {
                continue;
            }
            match self.i(row, "node") {
                Ok(Some(node)) => place.by_node.entry(node).or_default().push(index),
                Ok(None) => {}
                // The scan reads the node operand only for rows at the requested path.
                Err(error) => place.stopped = Some(error),
            }
        }
        places
    }

    fn index_ids(&self, rows: &[&'a Made]) -> IdRows {
        let mut ids = IdRows::default();
        for (index, &row) in rows.iter().enumerate() {
            let id = match self.id(row) {
                Ok(id) => id,
                Err(error) => {
                    // A scan can return a match before this error, but can never reach later rows.
                    ids.stopped = Some(error);
                    break;
                }
            };
            ids.by_id.entry(id).or_insert(index);
        }
        ids
    }

    fn startup_sites(&self) -> Result<Vec<&'a Made>, Stop> {
        match self.launchers.get_or_init(|| launcher_start::active(self, input(self.given)?)) {
            Ok(indices) => {
                let rows = self.of(launcher_default::KIND);
                Ok(indices.iter().map(|&i| rows[i]).collect())
            }
            Err(e) => Err(e.clone()),
        }
    }

    pub(super) fn import_inventory(&self) -> Result<&crate::pysyn::imports::Listing, Stop> {
        self.inventory.get_or_init(|| crate::pysyn::imports::listing(self.given)).as_ref().map_err(Clone::clone)
    }

    pub(super) fn keeps_source_path(&self, path: &str) -> bool {
        self.scope.keeps_source_path(path)
    }

    pub(super) fn retained_partition_source(&self, path: &str) -> bool {
        self.scope.retained_partition_source(path)
    }

    /// The facts of one kind, in the order made.
    pub fn of(&self, kind: &str) -> &[&'a Made] {
        self.by_kind.get(kind).map_or(&[], Vec::as_slice)
    }

    /// The value of a fact's operand by its name; a stop where its kind does not declare it.
    pub fn v(&self, f: &'a Made, name: &str) -> Result<&'a Value, Stop> {
        let slots = self.operand_slots.get(f.kind.as_str()).ok_or(Stop)?;
        let index = slots.get(name).ok_or(Stop)?;
        f.values.get(*index).ok_or(Stop)
    }

    pub fn s(&self, f: &'a Made, name: &str) -> Result<Option<&'a str>, Stop> {
        Ok(self.v(f, name)?.as_str())
    }

    pub fn i(&self, f: &'a Made, name: &str) -> Result<Option<i64>, Stop> {
        Ok(match self.v(f, name)? {
            Value::Int(t) => t.parse::<i64>().ok(),
            _ => None,
        })
    }

    pub fn b(&self, f: &'a Made, name: &str) -> Result<Option<bool>, Stop> {
        Ok(match self.v(f, name)? {
            Value::Bool(b) => Some(*b),
            _ => None,
        })
    }

    /// The fact's id, by the one id function: its kind and its identity operands' values in declared order.
    pub fn id(&self, f: &Made) -> Result<String, Stop> {
        // Driver-produced rows share their validated identity with every reader.
        if let Some(position) = self.given.made.element_offset(f)
            && let Some(prepared) = self.given.prepared.get(position)
            && let Some(id) = prepared.id(f)?
        {
            return Ok(id.to_owned());
        }
        let decl = kind_decl(self.kinds, &f.kind).ok_or(Stop)?;
        let names = operands(self.kinds, &f.kind).ok_or(Stop)?;
        let mut identity = Vec::new();
        for o in decl.operands.iter().filter(|o| o.sort == Sort::Identity) {
            let i = names.iter().position(|n| *n == o.name).ok_or(Stop)?;
            identity.push(f.values.get(i).cloned().ok_or(Stop)?);
        }
        step::fact_id(self.kinds, &f.kind, &identity)
    }

    /// The facts of a kind at a place (path, node).
    pub fn at(&self, kind: &str, path: &str, node: i64) -> Result<Vec<&'a Made>, Stop> {
        if let Some(cache) = &self.indexes {
            let rows = self.of(kind);
            if rows.is_empty() {
                return Ok(Vec::new());
            }
            let mut cache = cache.borrow_mut();
            if !cache.places.contains_key(kind) {
                cache.places.insert(kind.to_owned(), self.index_places(rows));
            }
            let places = cache.places.get(kind).ok_or(Stop)?;
            let place = places.by_path.get(path);
            if let Some(error) = place.and_then(|p| p.stopped.as_ref()).or(places.stopped.as_ref()) {
                return Err(error.clone());
            }
            return Ok(place.and_then(|p| p.by_node.get(&node)).into_iter().flatten().map(|&i| rows[i]).collect());
        }
        let mut out = Vec::new();
        for f in self.of(kind) {
            if self.s(f, "path")? == Some(path) && self.i(f, "node")? == Some(node) {
                out.push(*f);
            }
        }
        Ok(out)
    }

    /// The one fact of a kind at a place; none where none or two stand there.
    pub fn one_at(&self, kind: &str, path: &str, node: i64) -> Result<Option<&'a Made>, Stop> {
        Ok(match self.at(kind, path, node)?.as_slice() {
            [one] => Some(*one),
            _ => None,
        })
    }

    /// The fact of a kind with this id.
    pub fn by_id(&self, kind: &str, id: &str) -> Result<Option<&'a Made>, Stop> {
        if let Some(cache) = &self.indexes {
            let rows = self.of(kind);
            if rows.is_empty() {
                return Ok(None);
            }
            let mut cache = cache.borrow_mut();
            if !cache.ids.contains_key(kind) {
                cache.ids.insert(kind.to_owned(), self.index_ids(rows));
            }
            let ids = cache.ids.get(kind).ok_or(Stop)?;
            return match ids.by_id.get(id) {
                Some(&index) => Ok(Some(rows[index])),
                None => ids.stopped.clone().map_or(Ok(None), Err),
            };
        }
        for f in self.of(kind) {
            if self.id(f)? == id {
                return Ok(Some(f));
            }
        }
        Ok(None)
    }
}

/// A kind's declaration in the checked list.
pub(super) fn kind_decl<'k>(kinds: &'k KindList, kind: &str) -> Option<&'k KindDecl> {
    kinds.files.iter().flat_map(|f| f.kinds.iter()).find(|k| k.id == kind)
}

/// The gap kind: the one kind of the handed list that carries a construct operand (the syntax file's); this
/// profile's kinds file declares its constructs and no gap kind.
pub(super) fn gap_kind(kinds: &KindList) -> Result<&str, Stop> {
    let found: Vec<&KindDecl> = kinds
        .files
        .iter()
        .flat_map(|f| f.kinds.iter())
        .filter(|k| k.operands.iter().any(|o| o.construct_kind_operand.is_some() && o.construct_extent_operand.is_some()))
        .collect();
    match found.as_slice() {
        [one] => Ok(one.id.as_str()),
        _ => Err(Stop),
    }
}

/// The declared operands of a kind as a step returns them: for a gap kind every operand but `index`.
pub(super) fn operands<'k>(kinds: &'k KindList, kind: &str) -> Option<Vec<&'k str>> {
    Some(represented_operands(kind_decl(kinds, kind)?).collect())
}

fn represented_operands(decl: &KindDecl) -> impl Iterator<Item = &str> {
    let is_gap = decl.operands.iter().any(|operand| operand.construct_kind_operand.is_some());
    decl.operands.iter().map(|operand| operand.name.as_str()).filter(move |name| !(is_gap && *name == INDEX))
}

/// A fact as this folder's makers write it before it is returned: its kind and its operands' values by name, its
/// status known. `finish` puts them in the kind's declared order.
pub(super) struct Draft {
    pub kind: String,
    pub values: Vec<(&'static str, Value)>,
}

impl Draft {
    pub fn known(kind: &str, values: Vec<(&'static str, Value)>) -> Draft {
        Draft { kind: kind.to_string(), values }
    }

    pub fn get(&self, name: &str) -> &Value {
        self.values.iter().find(|(n, _)| *n == name).map_or(&Value::Null, |(_, v)| v)
    }
}

/// The drafts in the shared form, their values in declared order, each known; a stop where the checked list does
/// not hold a kind this code writes, or holds it with operands this code does not write.
pub(super) fn finish(kinds: &KindList, drafts: Vec<Draft>) -> Returned {
    let mut out = Vec::with_capacity(drafts.len());
    for d in drafts {
        let names = operands(kinds, &d.kind).ok_or(Stop)?;
        if d.values.len() != names.len() {
            return Err(Stop);
        }
        let mut values = Vec::with_capacity(names.len());
        for n in &names {
            let v = d.values.iter().find(|(k, _)| k == n).ok_or(Stop)?;
            values.push(v.1.clone());
        }
        out.push(Made { kind: d.kind, status: Status::Known, values });
    }
    Ok(out)
}

/// The id of a draft that is no gap, by the one id function.
pub(super) fn draft_id(kinds: &KindList, d: &Draft) -> Result<String, Stop> {
    let decl = kind_decl(kinds, &d.kind).ok_or(Stop)?;
    let identity: Vec<Value> =
        decl.operands.iter().filter(|o| o.sort == Sort::Identity).map(|o| d.get(&o.name).clone()).collect();
    step::fact_id(kinds, &d.kind, &identity)
}

/// A gap of this group: its place (path, node, line, col, end_line, end_col: all null for a gap on the declaration
/// or the whole input), its construct, the kind it withholds and its extent, the keys of its extent (the withheld
/// fact and field for extent fact; the file, the scope and the name for extent name_in_scope; the file for a
/// settings module's file), its ground and its reason word.
pub(super) struct Gap<'a> {
    pub place: [Value; 6],
    pub construct: &'a str,
    pub withholds_kind: &'a str,
    pub extent: &'a str,
    pub withholds_path: Value,
    pub withholds_scope: Value,
    pub withholds_name: Value,
    pub withholds_fact: Value,
    pub withholds_field: Value,
    pub met_by: Option<(&'a str, String)>,
    pub reason: &'a str,
}

/// No place: a gap on the declaration or on the whole input.
pub(super) fn no_place() -> [Value; 6] {
    [Value::Null, Value::Null, Value::Null, Value::Null, Value::Null, Value::Null]
}

/// A gap with no key but its construct, kind, extent and reason; the caller sets the rest.
pub(super) fn bare_gap<'a>(construct: &'a str, withholds_kind: &'a str, extent: &'a str, reason: &'a str) -> Gap<'a> {
    Gap {
        place: no_place(),
        construct,
        withholds_kind,
        extent,
        withholds_path: Value::Null,
        withholds_scope: Value::Null,
        withholds_name: Value::Null,
        withholds_fact: Value::Null,
        withholds_field: Value::Null,
        met_by: None,
        reason,
    }
}

/// The gap's draft, in the gap kind's operands but `index`.
pub(super) fn gap(kinds: &KindList, g: Gap) -> Result<Draft, Stop> {
    let [path, node, line, col, end_line, end_col] = g.place;
    let values = vec![
        ("path", path),
        ("node", node),
        ("line", line),
        ("col", col),
        ("end_line", end_line),
        ("end_col", end_col),
        ("construct", str_v(g.construct)),
        ("withholds_kind", str_v(g.withholds_kind)),
        ("extent", str_v(g.extent)),
        ("withholds_path", g.withholds_path),
        ("withholds_scope", g.withholds_scope),
        ("origin_scope", Value::Null),
        ("withholds_name", g.withholds_name),
        ("withholds_fact", g.withholds_fact),
        ("withholds_field", g.withholds_field),
        ("cap", Value::Null),
        ("met_by_kind", g.met_by.as_ref().map_or(Value::Null, |(k, _)| str_v(k))),
        ("met_by", g.met_by.map_or(Value::Null, |(_, id)| Value::Str(id))),
        ("gap_reason", str_v(g.reason)),
        ("language", str_v("python")),
    ];
    Ok(Draft::known(gap_kind(kinds)?, values))
}

/// An int value.
pub(super) fn int(n: i64) -> Value {
    Value::Int(n.to_string())
}

/// A text value.
pub(super) fn str_v(s: &str) -> Value {
    Value::Str(s.to_string())
}

/// The file's outcome fact (syn.file_outcome, by its path); none where no such fact stands.
pub(super) fn outcome<'a>(facts: &Facts<'a>, path: &str) -> Result<Option<&'a Made>, Stop> {
    for f in facts.of("syn.file_outcome") {
        if facts.s(f, "path")? == Some(path) {
            return Ok(Some(f));
        }
    }
    Ok(None)
}

/// Whether the file was read: its outcome fact carries the passing word. A file of the input with no outcome fact is
/// a fault of ours: a stop.
pub(super) fn file_read(facts: &Facts, path: &str) -> Result<bool, Stop> {
    let o = outcome(facts, path)?.ok_or(Stop)?;
    Ok(facts.s(o, "outcome")? == Some(ACCEPTED))
}

/// The module scope of a file (its syn.scope of scope_kind module): its id; none where the file has none.
pub(super) fn module_scope(facts: &Facts, path: &str) -> Result<Option<String>, Stop> {
    for s in facts.of("syn.scope") {
        if facts.s(s, "path")? == Some(path) && facts.s(s, "scope_kind")? == Some("module") {
            return Ok(Some(facts.id(s)?));
        }
    }
    Ok(None)
}

/// Whether a statement is an element of the module's own body: no owner statement, no owner definition, its body
/// field the module's.
pub(super) fn in_module_body(facts: &Facts, st: &Made) -> Result<bool, Stop> {
    Ok(matches!(facts.v(st, "owner_statement")?, Value::Null)
        && matches!(facts.v(st, "owner_definition")?, Value::Null)
        && facts.s(st, "body_field")? == Some("module"))
}

/// The four place operands of a fact that sits at a node, in the order line, col, end_line, end_col.
pub(super) fn span(facts: &Facts, f: &Made) -> Result<[Option<i64>; 4], Stop> {
    Ok([facts.i(f, "line")?, facts.i(f, "col")?, facts.i(f, "end_line")?, facts.i(f, "end_col")?])
}

/// The value of an assignment statement of one plain-name target, BY FACT. First the statement's class (`Assign`, or
/// `AnnAssign` whose annotation is one plain name: the one syn.reference whose enclosure stands under the statement in
/// the role `annotation` at distance one, of form name and one part). Then the value (`statement_value`): the ONE
/// syn.literal of the file with no parent display whose own node an enclosure fact names as its `inner`, with the
/// statement's node fact as its `ancestor`, the role `value`, the statement's class as `ancestor_class` and distance
/// one. None, or two: no literal, and the caller writes the group's unread gap. A literal that is a part of an
/// expression around it (`N = ~1`, `N = - -1`, `N = not 1`) is enclosed by that expression's node, not by the
/// statement, so it is never the value. The tree's node order and the places facts state are never read for it.
pub(super) fn value_literal<'a>(facts: &Facts<'a>, st: &'a Made) -> Result<Option<&'a Made>, Stop> {
    let path = facts.s(st, "path")?.ok_or(Stop)?;
    let node = facts.i(st, "node")?.ok_or(Stop)?;
    match facts.s(st, "statement_class")? {
        Some("Assign") => {}
        Some("AnnAssign") => {
            let st_node = step::fact_id(facts.kinds, "syn.node", &[str_v(path), int(node)])?;
            let mut found = Vec::new();
            for e in facts.of("syn.enclosure") {
                if facts.s(e, "path")? == Some(path)
                    && facts.s(e, "ancestor")? == Some(st_node.as_str())
                    && facts.s(e, "role")? == Some("annotation")
                    && facts.i(e, "distance")? == Some(1)
                {
                    let Some(n) = facts.i(e, "node")? else { return Ok(None) };
                    found.extend(facts.at("syn.reference", path, n)?);
                }
            }
            let plain = match found.as_slice() {
                [r] => facts.s(r, "form")? == Some("name") && facts.i(r, "parts")? == Some(1),
                _ => false,
            };
            if !plain {
                return Ok(None);
            }
        }
        _ => return Ok(None),
    }
    statement_value(facts, st)
}

/// The literal that IS an assignment statement's value, by the enclosure fact the Python half writes for every
/// literal with no parent display: the one such syn.literal of the statement's file whose node fact (the syn.node of
/// its own path and node) an enclosure names as `inner`, with `ancestor` the statement's node fact, `role` value,
/// `ancestor_class` Assign or AnnAssign, distance 1. None where none or two stand. The one reading of a settings
/// value and of a list display's being a statement's value in this folder.
pub(super) fn statement_value<'a>(facts: &Facts<'a>, st: &'a Made) -> Result<Option<&'a Made>, Stop> {
    let path = facts.s(st, "path")?.ok_or(Stop)?;
    let node = facts.i(st, "node")?.ok_or(Stop)?;
    let st_node = step::fact_id(facts.kinds, "syn.node", &[str_v(path), int(node)])?;
    let mut inner = Vec::new();
    for e in facts.of("syn.enclosure") {
        if facts.s(e, "path")? == Some(path)
            && facts.s(e, "ancestor")? == Some(st_node.as_str())
            && facts.s(e, "role")? == Some("value")
            && matches!(facts.s(e, "ancestor_class")?, Some("Assign") | Some("AnnAssign"))
            && facts.i(e, "distance")? == Some(1)
        {
            if let Some(i) = facts.s(e, "inner")? {
                inner.push(i);
            }
        }
    }
    let mut found = Vec::new();
    for l in facts.of("syn.literal") {
        if facts.s(l, "path")? != Some(path) || !matches!(facts.v(l, "parent")?, Value::Null) {
            continue;
        }
        let Some(ln) = facts.i(l, "node")? else { continue };
        let lid = step::fact_id(facts.kinds, "syn.node", &[str_v(path), int(ln)])?;
        if inner.iter().any(|i| *i == lid.as_str()) {
            found.push(*l);
        }
    }
    Ok(match found.as_slice() {
        [one] => Some(*one),
        _ => None,
    })
}

/// The assignment statement a settings_binding fact was read from, BY FACT: the one syn.binding of the fact's `name`
/// at its file's module scope (written there, or by an assignment expression of a comprehension there, as the
/// binding's step gathers them), and the syn.statement its `statement` names, an element of the module's own body.
/// None where none or two stand.
pub(super) fn binding_statement<'a>(facts: &Facts<'a>, sb: &'a Made) -> Result<Option<&'a Made>, Stop> {
    let path = facts.s(sb, "path")?.ok_or(Stop)?;
    let name = facts.s(sb, "name")?.ok_or(Stop)?;
    let Some(scope) = module_scope(facts, path)? else { return Ok(None) };
    let mut found = Vec::new();
    for b in facts.of("syn.binding") {
        if facts.s(b, "path")? != Some(path) || facts.s(b, "scope")? != Some(scope.as_str()) || facts.s(b, "name")? != Some(name) {
            continue;
        }
        if facts.s(b, "written_in")? == Some(scope.as_str()) || facts.s(b, "via")? == Some("comprehension_assignment") {
            found.push(*b);
        }
    }
    let [b] = found.as_slice() else { return Ok(None) };
    let Some(sid) = facts.s(b, "statement")? else { return Ok(None) };
    let Some(st) = facts.by_id("syn.statement", sid)? else { return Ok(None) };
    Ok(if in_module_body(facts, st)? { Some(st) } else { None })
}

/// The items of a display literal, in the display's order: the syn.literal facts whose parent is the display and that
/// hold an index (a dict's keys hold none), each at its index; none where the items do not stand at the indexes 0 to
/// `items` less one, each once (an item that is no literal has no fact).
pub(super) fn display_items<'a>(facts: &Facts<'a>, display: &'a Made) -> Result<Option<Vec<&'a Made>>, Stop> {
    let id = facts.id(display)?;
    let Some(n) = facts.i(display, "items")? else { return Ok(None) };
    let path = facts.s(display, "path")?;
    let mut at: BTreeMap<i64, Vec<&Made>> = BTreeMap::new();
    for l in facts.of("syn.literal") {
        if facts.s(l, "path")? == path && facts.s(l, "parent")? == Some(id.as_str()) {
            if let Some(i) = facts.i(l, "index")? {
                at.entry(i).or_default().push(*l);
            }
        }
    }
    let mut out = Vec::new();
    for i in 0..n {
        match at.get(&i).map(Vec::as_slice) {
            Some([one]) => out.push(*one),
            _ => return Ok(None),
        }
    }
    if at.len() as i64 != n {
        return Ok(None);
    }
    Ok(Some(out))
}

/// Whether a literal fact is of the closed forms and read whole: known, its form one of the seven, and its value
/// there for str (its text), int (its number, within the fact form's integer range) and bool. An int is "an integer
/// constant, or a minus sign directly before one": a number written with a plus sign before it (`sign_written`
/// `plus`) is of no closed form.
pub(super) fn closed_form<'a>(facts: &Facts<'a>, lit: &'a Made) -> Result<Option<&'a str>, Stop> {
    if !matches!(lit.status, Status::Known) {
        return Ok(None);
    }
    let Some(form) = facts.s(lit, "literal_type")? else { return Ok(None) };
    if !CLOSED_FORMS.contains(&form) {
        return Ok(None);
    }
    let whole = match form {
        "str" => facts.s(lit, "value_str")?.is_some(),
        "int" => facts.i(lit, "value_int")?.is_some() && facts.s(lit, "sign_written")? != Some("plus"),
        "bool" => facts.b(lit, "value_bool")?.is_some(),
        _ => true,
    };
    Ok(if whole { Some(form) } else { None })
}

/// Whether a gap of the Python half withholds one of the facts these kinds read for a statement about one file: of a
/// kind of `kinds`, at extent fact on a fact of `read`, at extent name_in_scope on the name at the file's module
/// scope, at extent scope on that scope, at extent file or module on the file, or at any wider extent. Its reason
/// word where one does.
pub(super) fn python_withheld<'a>(
    facts: &Facts<'a>,
    kinds: &[&str],
    path: &str,
    scope: &str,
    name: Option<&str>,
    read: &[String],
) -> Result<Option<&'a str>, Stop> {
    let gk = gap_kind(facts.kinds)?;
    for g in facts.of(gk) {
        let Some(k) = facts.s(g, "withholds_kind")? else { continue };
        if !kinds.contains(&k) {
            continue;
        }
        let hit = match facts.s(g, "extent")? {
            Some("fact") => facts.s(g, "withholds_fact")?.is_some_and(|f| read.iter().any(|r| r == f)),
            Some("name_in_scope") => {
                facts.s(g, "withholds_scope")? == Some(scope) && name.is_some() && facts.s(g, "withholds_name")? == name
            }
            Some("scope") => facts.s(g, "withholds_scope")? == Some(scope),
            Some("file") | Some("module") => facts.s(g, "withholds_path")? == Some(path),
            _ => true,
        };
        if hit {
            return Ok(Some(facts.s(g, "gap_reason")?.unwrap_or("unread")));
        }
    }
    Ok(None)
}

/// The forms of `syn.dynamic_site` (its kinds file's `form` words) placed as NOT writing a module's namespace, each by
/// its own word: a read by a computed name (`getattr_call`), a code object made and not run (`compile_call`), the
/// import path and its finders (`sys_path_use`, `finder_list_use`, `dunder_path_use`) and a read of `__all__`
/// (`dunder_all_use`). Every other word, and a word this list does not know, is read as namespace-writing.
pub(super) const NOT_NAMESPACE_WRITING: [&str; 6] =
    ["getattr_call", "compile_call", "sys_path_use", "finder_list_use", "dunder_path_use", "dunder_all_use"];

/// Whether a namespace-writing site stands anywhere in the file: a syn.dynamic_site of the file whose form is not one
/// of `NOT_NAMESPACE_WRITING` (its form null or not known included), or a gap of the Python half that withholds the
/// kind over the file (`python_withheld`, every extent but one fact's). The maker observes the site; the caller
/// withholds what the file binds.
pub(super) fn namespace_written(facts: &Facts, path: &str, scope: &str) -> Result<bool, Stop> {
    for d in facts.of("syn.dynamic_site") {
        if facts.s(d, "path")? != Some(path) {
            continue;
        }
        match facts.s(d, "form")? {
            Some(f) if d.status == Status::Known && NOT_NAMESPACE_WRITING.contains(&f) => {}
            _ => return Ok(true),
        }
    }
    Ok(python_withheld(facts, &["syn.dynamic_site"], path, scope, None, &[])?.is_some())
}

/// The two names by which a module answers, and lists, a name it binds nowhere: its own attribute hook and its own
/// listing hook.
pub(super) const MODULE_DUNDERS: [&str; 2] = ["__getattr__", "__dir__"];

/// Whether the file binds `__getattr__` or `__dir__` at its module scope: a syn.binding of the file whose scope is the
/// module's and whose name is one of `MODULE_DUNDERS`, by a def, an assignment or an import alike. Such a module may
/// answer a setting it binds nowhere, so a reader of the settings group reads no setting of it as absent and none as
/// read from its own bindings. The same name bound inside a class or a function is of another scope and is not asked.
pub(super) fn module_dunder_bound(facts: &Facts, path: &str, scope: &str) -> Result<bool, Stop> {
    for b in facts.of("syn.binding") {
        if facts.s(b, "path")? == Some(path)
            && facts.s(b, "scope")? == Some(scope)
            && facts.s(b, "name")?.is_some_and(|n| MODULE_DUNDERS.contains(&n))
        {
            return Ok(true);
        }
    }
    Ok(false)
}

/// Whether a name is upper-case: [A-Z][A-Z0-9_]* whole.
pub(super) fn upper_case(name: &str) -> bool {
    let mut cs = name.chars();
    cs.next().is_some_and(|c| c.is_ascii_uppercase()) && cs.all(|c| c.is_ascii_uppercase() || c.is_ascii_digit() || c == '_')
}

/// Who named the modules of the named set: the declaration, or (where it names none) the launchers' defaults.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub(super) enum NamedBy {
    Declaration,
    Launcher,
}

impl NamedBy {
    /// The word the settings state's `named_by` writes.
    pub(super) const fn word(self) -> &'static str {
        match self {
            NamedBy::Declaration => "declaration",
            NamedBy::Launcher => "launcher",
        }
    }
}

/// One module of the named set: its text, and the first fact, in the order made, that names it (a
/// decl_settings_module fact where the declaration names it, a launcher_default fact otherwise).
pub(super) struct NamedModule<'a> {
    pub module: &'a str,
    pub named_at: &'a Made,
}

/// Explicitly declared modules take precedence. Without a declaration, a usable
/// startup site must actually dispatch and observed defaults must agree. All
/// settings, URL, middleware and derived readers use the same selected set.
pub(super) fn named_set<'a>(facts: &Facts<'a>) -> Result<(Vec<NamedModule<'a>>, NamedBy), Stop> {
    let mut set: Vec<NamedModule<'a>> = Vec::new();
    let decls = facts.of(decl_settings_module::KIND);
    let startup;
    let (kind_facts, operand, by) = if decls.is_empty() {
        { startup = facts.startup_sites()?; (startup.as_slice(), "value_str", NamedBy::Launcher) }
    } else {
        (decls, "module", NamedBy::Declaration)
    };
    for f in kind_facts {
        if let Some(m) = facts.s(f, operand)? {
            if !set.iter().any(|n| n.module == m) {
                set.push(NamedModule { module: m, named_at: *f });
            }
        }
    }
    Ok((set, by))
}

/// THE SETTINGS MODULE READ: the one module of the named set, where that set holds exactly one module and that
/// module's file (`settings_binding::file_of`) is in the input and read (its syn.file_outcome `accepted`, asked
/// first); with its file's path and module scope, and who named it. None otherwise.
pub(super) fn settings_module_read<'a>(
    facts: &Facts<'a>,
    roots: &[String],
) -> Result<Option<(&'a str, &'a str, String, NamedBy)>, Stop> {
    let (set, by) = named_set(facts)?;
    let [one] = set.as_slice() else { return Ok(None) };
    Ok(match urls_read::file_state(facts, roots, one.module)? {
        urls_read::FileState::Read { path, scope } => Some((one.module, path, scope, by)),
        _ => None,
    })
}

#[cfg(test)]
mod tests {
    use super::{RepoShadow, classify_module_sources, classify_repo_path, is_python_module_file};

    #[test]
    fn fact_indexes_match_scan_order_duplicates_and_errors() {
        use super::{Handed, Input, Made, Status, Stop, Value, int, str_v};
        use crate::eval::kinds::{self, Entry};
        use crate::trunk::step::Caps;

        const KIND: &str = "lookup.row";
        let bytes = br#"{"schema":"assure-core.vocab.kind-file/v1","name":"lookup",
            "prefix":"lookup","lean":"LookupKind","max_id_length":64,"kinds":[{
            "id":"lookup.row","lean":"lookupRow","writer":"fact_maker","operands":[
                {"name":"path","type":"string","nullable":false,"sort":"identity"},
                {"name":"node","type":"integer","nullable":false,"sort":"identity"},
                {"name":"label","type":"string","nullable":false,"sort":"identity"}
            ]}]}"#.to_vec();
        let declarations = kinds::check(&[Entry {
            sha256: crate::sha256::hex(&bytes), bytes, open_to_served: false,
        }]).unwrap_or_else(|err| panic!("{}", err.line()));
        let input = Input::Express { sources: Value::Null, declaration: Value::Null };
        let caps = Caps::new();
        let row = |values| Made { kind: KIND.into(), status: Status::Known, values };
        let mut rows = vec![
            row(vec![str_v("one.py"), int(3), str_v("first")]),
            row(vec![str_v("one.py"), int(4), str_v("other node")]),
            row(vec![str_v("one.py"), int(3), str_v("second")]),
            row(vec![str_v("one.py"), int(3), str_v("first")]),
            row(vec![str_v("two.py"), int(3)]),
            row(vec![str_v("broken.py")]),
            row(vec![Value::Null]),
            row(vec![str_v("later.py"), int(2), str_v("after error")]),
        ];
        {
            let given = Handed { input: &input, kinds: &declarations, caps: &caps, made: &rows, prepared: &[] };
            let scan = super::Facts::new(&given);
            let indexed = super::Facts::new(&given).with_indexed_lookups();
            for (kind, path, node) in [
                (KIND, "one.py", 3), (KIND, "one.py", 4), (KIND, "two.py", 3),
                (KIND, "missing.py", 3), (KIND, "one.py", 7), ("missing", "one.py", 3),
            ] {
                let old = scan.at(kind, path, node).unwrap_or_else(|_| panic!("scan stopped"));
                let new = indexed.at(kind, path, node).unwrap_or_else(|_| panic!("index stopped"));
                assert_eq!(old.len(), new.len());
                assert!(old.iter().zip(new).all(|(a, b)| std::ptr::eq(*a, b)));
            }
            assert!(matches!(indexed.one_at(KIND, "one.py", 3), Ok(None)));
            assert!(matches!(scan.at(KIND, "broken.py", 3), Err(Stop)));
            assert!(matches!(indexed.at(KIND, "broken.py", 3), Err(Stop)));

            let first_id = scan.id(&rows[0]).unwrap_or_else(|_| panic!("missing ID"));
            for facts in [&scan, &indexed] {
                assert!(matches!(facts.by_id(KIND, &first_id), Ok(Some(found))
                    if std::ptr::eq(found, &rows[0])));
                assert!(matches!(facts.by_id("missing", &first_id), Ok(None)));
                assert!(matches!(facts.by_id(KIND, "missing"), Err(Stop)));
                let later = rows.last().unwrap();
                let later_id = facts.id(later).unwrap_or_else(|_| panic!("missing ID"));
                assert!(matches!(facts.by_id(KIND, &later_id), Err(Stop)));
            }
        }
        rows.push(row(Vec::new()));
        let given = Handed { input: &input, kinds: &declarations, caps: &caps, made: &rows, prepared: &[] };
        assert!(matches!(super::Facts::new(&given).at(KIND, "one.py", 3), Err(Stop)));
        assert!(matches!(super::Facts::new(&given).with_indexed_lookups().at(KIND, "one.py", 3), Err(Stop)));
    }

    #[test]
    fn python_module_file_filter_excludes_docs_and_locale_data() {
        for py in ["django/__init__.py", "django/http.pyi", "django/auth.pyc", "django/_fast.so", "os.pyd"] {
            assert!(is_python_module_file(py), "expected Python module file: {py}");
        }
        for non_py in [
            "docs/django/README.md",
            "locale/os/LC_MESSAGES/django.po",
            "templates/django/403.html",
            "static/django/admin.css",
        ] {
            assert!(!is_python_module_file(non_py), "expected non-Python file: {non_py}");
        }
    }

    #[test]
    fn repo_shadow_classifier_handles_non_py_suffixes_and_namespace_precedence() {
        let logging_slashes = vec!["logging".to_string()];
        let dj_urls_slashes = vec!["django/urls".to_string(), "django".to_string()];
        let roots = vec!["src".to_string()];
        let endings = [".py", ".pyc", ".cpython-314-x86_64-linux-gnu.so", ".abi3.so", ".so"].map(str::to_owned);
        let classify = |path: &str, slashes: &[String], roots: &[String], top| {
            classify_repo_path(path, slashes, roots, top, &endings)
        };

        // Standalone top-level non-.py suffixes and top-level regular package `__init__.*` under declared root
        // resolve positively (`UnderRoots`).
        assert_eq!(classify("logging.pyc", &logging_slashes, &[], true), RepoShadow::UnderRoots);
        assert_eq!(
            classify("src/logging.cpython-314-x86_64-linux-gnu.so", &logging_slashes, &roots, false),
            RepoShadow::UnderRoots
        );
        assert_eq!(classify("src/django/__init__.pyc", &dj_urls_slashes, &roots, false), RepoShadow::UnderRoots);
        for path in ["src/logging.pyi", "src/logging.cpython-314-darwin.so", "src/logging.pyd"] {
            assert_eq!(classify(path, &logging_slashes, &roots, false), RepoShadow::OutsideRoots);
            assert_eq!(classify(&path[4..], &logging_slashes, &[], true), RepoShadow::OutsideRoots);
        }

        // Nested child under an unresolved namespace parent (without top-level `src/django/__init__.*`) stays
        // `OutsideRoots` (an installed regular `django` package can take precedence over a namespace portion).
        assert_eq!(
            classify("src/django/urls.pyd", &dj_urls_slashes, &roots, false),
            RepoShadow::OutsideRoots
        );
        assert_eq!(
            classify("django/urls.py", &dj_urls_slashes, &[], true),
            RepoShadow::OutsideRoots
        );

        // Standalone non-.py outside declared roots resolves as unexamined candidate (`OutsideRoots`).
        assert_eq!(
            classify("scripts/logging.pyc", &logging_slashes, &roots, false),
            RepoShadow::OutsideRoots
        );
        assert_eq!(
            classify("logging.pyc", &logging_slashes, &roots, false),
            RepoShadow::OutsideRoots
        );

        // Namespace-directory candidate without __init__.* and without matching submodule stays `OutsideRoots` (unexamined).
        assert_eq!(
            classify("src/django/unrelated.py", &dj_urls_slashes, &roots, false),
            RepoShadow::OutsideRoots
        );
        assert_eq!(
            classify("django/unrelated.py", &dj_urls_slashes, &[], true),
            RepoShadow::OutsideRoots
        );

        // Non-Python assets under a matching directory name are never shadows.
        assert_eq!(
            classify("templates/django/403.html", &dj_urls_slashes, &[], true),
            RepoShadow::None
        );
    }

    #[test]
    fn module_in_repo_sources_respect_bytecode_and_namespace_precedence() {
        let roots = vec!["webapp".to_string()];
        let endings = [".py", ".pyc", ".so"].map(str::to_owned);

        // Standalone bytecode under vs outside declared root.
        assert_eq!(
            classify_module_sources("logging", &roots, &[], &[], &["webapp/logging.pyc"], &endings),
            RepoShadow::UnderRoots
        );
        assert_eq!(
            classify_module_sources("logging", &roots, &[], &[], &["logging.pyc"], &endings),
            RepoShadow::OutsideRoots
        );
        assert_eq!(
            classify_module_sources("logging", &roots, &[], &[], &["scripts/logging.so"], &endings),
            RepoShadow::OutsideRoots
        );

        // Nested child without top-level `django/__init__.*` (both repo_paths and pysyn.module_name)
        // stays `OutsideRoots` so an installed regular parent package is not over-promoted to `UnderRoots`.
        assert_eq!(
            classify_module_sources("django.urls", &roots, &[], &[], &["webapp/django/urls.pyd"], &endings),
            RepoShadow::OutsideRoots
        );
        assert_eq!(
            classify_module_sources("django.urls", &roots, &["django.urls"], &[], &[], &endings),
            RepoShadow::OutsideRoots
        );

        // Top-level regular package initializer (`__init__.pyc` or `pysyn.module_name == "django"`) resolves `UnderRoots`.
        assert_eq!(
            classify_module_sources(
                "django.urls",
                &roots,
                &[],
                &[],
                &["webapp/django/__init__.pyc", "webapp/django/urls.pyd"],
                &endings,
            ),
            RepoShadow::UnderRoots
        );
        assert_eq!(
            classify_module_sources("django.urls", &roots, &["django"], &[], &[], &endings),
            RepoShadow::UnderRoots
        );

        // Non-Python files never shadow.
        assert_eq!(
            classify_module_sources("os", &roots, &[], &[], &["locale/os/LC_MESSAGES/django.mo"], &endings),
            RepoShadow::None
        );
    }
}
