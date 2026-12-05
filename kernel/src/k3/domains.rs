//! The sites of each helper table, drawn exactly as oracle/projections/k3.py's domain_sites() (k3.py:105-129, sha256
//! 2607819f) draws them: one ast.walk per tree, and in it a walk of each def's and loop's body (domains.rs:92-107). Every table holds exactly its domain's sites, in order.

use super::common::FUNCS;
use crate::k2::{NodeId, Tree};

/// `LOOPS` (k3.py:77, sha256 2607819f): For and AsyncFor only.
const LOOPS: [&str; 2] = ["For", "AsyncFor"];

/// `REGISTRATION_ATTRS` (k3.py:74-75).
const REGISTRATION_ATTRS: [&str; 12] =
    ["get", "post", "put", "delete", "patch", "options", "head", "trace", "api_route", "add_api_route", "include_router", "mount"];

/// k3.py's own `call_name` (k3.py:93-102): a Name-rooted Attribute chain, iterative.
fn call_name(t: &Tree, call: NodeId) -> Option<String> {
    let mut cur = t.node(call, "func")?;
    let mut parts: Vec<&str> = Vec::new();
    while t.ty(cur) == "Attribute" {
        parts.push(t.str_of(cur, "attr").unwrap_or(""));
        cur = t.node(cur, "value")?;
    }
    if t.ty(cur) != "Name" {
        return None;
    }
    let mut out = vec![t.str_of(cur, "id").unwrap_or("")];
    out.extend(parts.into_iter().rev());
    Some(out.join("."))
}

/// A Call whose func is an Attribute, with the attr.
fn attr_call(t: &Tree, n: NodeId) -> Option<&str> {
    if t.ty(n) != "Call" {
        return None;
    }
    let f = t.node(n, "func")?;
    if t.ty(f) != "Attribute" {
        return None;
    }
    Some(t.str_of(f, "attr").unwrap_or(""))
}

/// A table's site: a node, or a `[def, call]` pair (BC).
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Site {
    Node(NodeId),
    Pair(NodeId, NodeId),
}

/// One tree's eleven domains (k3.py:87).
#[derive(Clone, Debug, Default)]
pub struct Sites {
    /// F: the module-level FunctionDef/AsyncFunctionDef statements (k3.py:108).
    pub f: Vec<NodeId>,
    /// FD: every FunctionDef/AsyncFunctionDef, walk order (k3.py:112-113).
    pub fd: Vec<NodeId>,
    /// DEC: each FD def's decorators, in order (k3.py:114).
    pub dec: Vec<NodeId>,
    /// L: every For/AsyncFor whose body holds an `include_router` or `mount` attribute call (k3.py:117-120).
    pub l: Vec<NodeId>,
    /// RC: every Call on an Attribute naming a registration attribute (k3.py:123-124).
    pub rc: Vec<NodeId>,
    /// DEP: every Call whose dotted name ends `Depends` or `Security` (k3.py:125-126).
    pub dep: Vec<NodeId>,
    /// DK: every `dependencies=` keyword value (k3.py:127).
    pub dk: Vec<NodeId>,
    /// DKN: the DK values that are a bare Name (k3.py:128).
    pub dkn: Vec<NodeId>,
    /// A: the module-level `NAME = <call>` statements (k3.py:109-110).
    pub a: Vec<NodeId>,
    /// C: every Call (k3.py:122).
    pub c: Vec<NodeId>,
    /// BC: `[def, call]` for each FD def and each attribute Call under its body (k3.py:115-116).
    pub bc: Vec<(NodeId, NodeId)>,
}

/// `domain_sites(tree)` (k3.py:105-129).
pub fn domain_sites(t: &Tree) -> Sites {
    let mut out = Sites::default();
    let body = t.list(NodeId(0), "body");
    out.f = body.iter().copied().filter(|n| t.is(*n, &FUNCS)).collect();
    out.a = body
        .iter()
        .copied()
        .filter(|&n| {
            if t.ty(n) != "Assign" {
                return false;
            }
            let targets = t.list(n, "targets");
            targets.len() == 1 && t.ty(targets[0]) == "Name" && t.node(n, "value").is_some_and(|v| t.ty(v) == "Call")
        })
        .collect();
    for n in t.walk(NodeId(0)) {
        if t.is(n, &FUNCS) {
            out.fd.push(n);
            out.dec.extend(t.list(n, "decorator_list"));
            for st in t.list(n, "body") {
                for c in t.walk(st) {
                    if attr_call(t, c).is_some() {
                        out.bc.push((n, c));
                    }
                }
            }
        } else if t.is(n, &LOOPS) {
            let hit = t
                .list(n, "body")
                .into_iter()
                .any(|st| t.walk(st).into_iter().any(|c| matches!(attr_call(t, c), Some("include_router" | "mount"))));
            if hit {
                out.l.push(n);
            }
        } else if t.ty(n) == "Call" {
            out.c.push(n);
            if attr_call(t, n).is_some_and(|a| REGISTRATION_ATTRS.contains(&a)) {
                out.rc.push(n);
            }
            let cn = call_name(t, n).unwrap_or_default();
            if matches!(cn.rsplit('.').next(), Some("Depends" | "Security")) {
                out.dep.push(n);
            }
            for k in t.list(n, "keywords") {
                if t.str_of(k, "arg") == Some("dependencies")
                    && let Some(v) = t.node(k, "value")
                {
                    out.dk.push(v);
                }
            }
            for k in t.list(n, "keywords") {
                if t.str_of(k, "arg") == Some("dependencies")
                    && let Some(v) = t.node(k, "value")
                    && t.ty(v) == "Name"
                {
                    out.dkn.push(v);
                }
            }
        }
    }
    out
}
