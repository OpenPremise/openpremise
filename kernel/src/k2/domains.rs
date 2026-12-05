//! The projection's domains N, S and D_gap, drawn from the input exactly as oracle/projections/k2.py's domains() draws
//! them (with identifiers(), declared_names() and attribute_chains()).

use std::collections::{BTreeMap, BTreeSet};

use super::tree::SCOPES;
use super::{ABSENT, Domains, NodeId, Tree, TreeId, View};
use crate::json::Value;
use crate::k1::Fail;

/// `for x in (v or [])` over a JSON value: a list's items, a dict's keys, a str's characters (a truthy int or bool is
/// refused before this runs).
fn py_iter(v: Option<&Value>) -> Vec<Value> {
    match v {
        Some(v) if v.truthy() => match v {
            Value::Arr(a) => a.clone(),
            Value::Obj(m) => m.iter().map(|(k, _)| Value::Str(k.clone())).collect(),
            Value::Str(s) => s.chars().map(|c| Value::Str(c.to_string())).collect(),
            _ => Vec::new(),
        },
        _ => Vec::new(),
    }
}

/// declared_names(declaration): guards[].definition, then each credential's verifier and its issuers' str entries.
pub(super) fn declared_names(decl: &Value) -> Vec<String> {
    let mut out = Vec::new();
    for g in py_iter(decl.get("guards")) {
        if let Some(Value::Str(d)) = g.get("definition") {
            out.push(d.clone());
        }
    }
    for c in py_iter(decl.get("credentials")) {
        if let Value::Obj(_) = c {
            if let Some(Value::Str(v)) = c.get("verifier") {
                out.push(v.clone());
            }
            for n in py_iter(c.get("issuers")) {
                if let Value::Str(s) = n {
                    out.push(s);
                }
            }
        }
    }
    out
}

/// identifiers(tree).
fn identifiers(t: &Tree) -> BTreeSet<String> {
    let mut out = BTreeSet::new();
    let mut add = |s: Option<&str>| {
        if let Some(s) = s {
            out.insert(s.to_string());
        }
    };
    for n in t.walk(NodeId(0)) {
        match t.ty(n) {
            "Name" => add(t.str_of(n, "id")),
            "arg" => add(t.str_of(n, "arg")),
            "FunctionDef" | "AsyncFunctionDef" | "ClassDef" => add(t.str_of(n, "name")),
            "alias" => {
                let local = match t.str_of(n, "asname") {
                    Some(a) if !a.is_empty() => a,
                    _ => t.str_of(n, "name").unwrap_or("").split('.').next().unwrap_or(""),
                };
                add(Some(local));
            }
            "Global" | "Nonlocal" => t.strs(n, "names").into_iter().for_each(|s| add(Some(s))),
            "ExceptHandler" | "MatchAs" | "MatchStar" => add(t.str_of(n, "name").filter(|s| !s.is_empty())),
            "MatchMapping" => add(t.str_of(n, "rest").filter(|s| !s.is_empty())),
            _ => {}
        }
    }
    out
}

/// attribute_chains(tree): every Name-rooted Attribute chain as a dotted name.
fn attribute_chains(t: &Tree) -> BTreeSet<String> {
    let mut out = BTreeSet::new();
    for n in t.walk(NodeId(0)) {
        let mut parts: Vec<&str> = Vec::new();
        let mut cur = n;
        while t.ty(cur) == "Attribute" {
            parts.push(t.str_of(cur, "attr").unwrap_or(""));
            match t.node(cur, "value") {
                Some(v) => cur = v,
                None => break,
            }
        }
        if !parts.is_empty() && t.ty(cur) == "Name" {
            parts.push(t.str_of(cur, "id").unwrap_or(""));
            parts.reverse();
            out.insert(parts.join("."));
        }
    }
    out
}

/// domains(trees, declaration, defs, module_imports, module_of). Refuses an input whose identifiers include ABSENT.
pub(super) fn domains(view: &View, arenas: &BTreeMap<TreeId, Tree>, decl: &Value) -> Result<Domains, Fail> {
    let declared = declared_names(decl);
    let heads: BTreeSet<String> = declared.iter().map(|n| n.split('.').next().unwrap_or("").to_string()).collect();
    let mut d = Domains { n: BTreeMap::new(), s: BTreeMap::new(), d_gap: Vec::new() };
    let mut gap: BTreeSet<String> = BTreeSet::new();
    for (p, tid) in view.trees.iter() {
        let t = &arenas[tid];
        let mut ids = identifiers(t);
        if ids.contains(ABSENT) {
            return Err(Fail(format!("k2: input: an identifier is the reserved name {ABSENT}")));
        }
        ids.extend(heads.iter().cloned());
        ids.insert(ABSENT.to_string());
        d.n.insert(p.clone(), ids.into_iter().collect());
        d.s.insert(p.clone(), t.walk(NodeId(0)).into_iter().filter(|&n| t.is(n, &SCOPES)).collect());
        let m = view.module_of(p);
        let imports = view.module_imports.get(&m);
        for chain in attribute_chains(t) {
            let (head, rest) = match chain.split_once('.') {
                Some((h, r)) => (h.to_string(), r.to_string()),
                None => (chain.clone(), String::new()),
            };
            if let Some(target) = imports.and_then(|i| i.get(&head)) {
                gap.insert(if rest.is_empty() { target.clone() } else { format!("{target}.{rest}") });
            }
            gap.insert(chain);
        }
    }
    gap.extend(declared);
    gap.extend(view.defs.iter().map(|(q, _)| q.clone()));
    for (m, pairs) in view.module_imports.iter() {
        gap.extend(pairs.iter().map(|(_, t)| t.clone()));
        gap.insert(format!("{m}.{ABSENT}"));
        gap.extend(pairs.iter().map(|(l, _)| format!("{m}.{l}")));
    }
    d.d_gap = gap.into_iter().filter(|x| !x.is_empty()).collect();
    Ok(d)
}
