//! FA-055, extract's dispatch into the guard denial rule (x:1703-1725), with `_module_of_node` (x:1850-1864) and the
//! module construction x:1719-1722 builds for the rule.

use std::collections::HashSet;

use super::guard_denial::denies_directly;
use super::lex::swallow_capable;
use super::{At, ModuleCtx};
use crate::k2::tree::FUNCS;
use crate::k2::{Loaded, NodeId, PyDict, Tree};

/// First user: the k4a module.
#[allow(dead_code)]
pub fn denies(t: &Tree, f: NodeId) -> bool {
    t.walk(f).into_iter().any(|n| match t.ty(n) {
        "Raise" => true,
        "Return" => t.node(n, "value").is_some_and(|v| t.is(v, &["Call", "Await"])),
        _ => false,
    })
}

pub fn denies_directly_guard(v: &Loaded, t: &Tree, f: NodeId) -> bool {
    if !swallow_capable(t, f) {
        return true;
    }
    let m = module_ctx(v, (t, f));
    // x:1724-1725: the rule raising reads as no denial
    denies_directly(t, f, false, Some(&m)).unwrap_or(false)
}

/// The cache x:1853-1863 builds keys every FunctionDef and AsyncFunctionDef by identity over `view.trees` in path
/// order, so a shared tree's later path overwrites an earlier one.
pub fn module_of_node<'a>(v: &'a Loaded, f: At) -> Option<(String, &'a Tree)> {
    let (ft, node) = f;
    if !ft.is(node, &FUNCS) {
        return None;
    }
    let mut found = None;
    for (path, tid) in v.view.trees.iter() {
        if *tid == ft.id {
            found = Some(path);
        }
    }
    let path = found?;
    v.arenas.get(&ft.id).map(|t| (path.clone(), t))
}

pub fn module_ctx<'a>(v: &'a Loaded, f: At) -> ModuleCtx<'a> {
    match module_of_node(v, f) {
        Some((p, t)) => module_ctx_at(v, Some(&p), Some(t)),
        None => module_ctx_at(v, None, None),
    }
}

/// The context x:1719-1722 builds, for the module at `path` with its tree (both None for a node no parsed path
/// holds). `module_ctx` gives it the last path holding a def's tree; the document gives each path's rows its own.
pub fn module_ctx_at<'a>(v: &'a Loaded, path: Option<&str>, tree: Option<&'a Tree>) -> ModuleCtx<'a> {
    let parsed: HashSet<&str> = v.view.trees.iter().map(|(p, _)| p.as_str()).collect();
    let complete = v.repo_paths.iter().filter(|p| p.ends_with(".py")).all(|p| parsed.contains(p.as_str()));
    let repo: Vec<(String, &'a Tree)> =
        v.view.trees.iter().filter_map(|(p, tid)| v.arenas.get(tid).map(|t| (p.clone(), t))).collect();
    let mut names = PyDict::new();
    for (p, _) in v.view.trees.iter() {
        names.insert(p.clone(), v.view.module_of(p));
    }
    ModuleCtx {
        tree,
        name: path.map(|p| v.view.module_of(p)),
        repo: Some(repo),
        complete,
        names: Some(names),
    }
}
