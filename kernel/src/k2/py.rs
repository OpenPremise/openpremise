//! The old core's small ast helpers (FA-005), from assure/checkers/identity/adapters/python_fastapi/extract.py at
//! 343cd51a: dotted names of Name and Attribute chains, a call's name, a keyword's value and a str constant. Shared by
//! K2's own readers and the units above it.

use super::{NodeId, Tree};

/// `_name(node)` (extract.py:64-71): the dotted name of a Name, or of an Attribute chain rooted at a Name whose id is
/// non-empty; None for anything else (None included). Consumer: K2's settings readers, K3, rfa_cred.
pub(crate) fn name(t: &Tree, n: Option<NodeId>) -> Option<String> {
    let mut cur = n?;
    let mut attrs: Vec<&str> = Vec::new();
    while t.ty(cur) == "Attribute" {
        attrs.push(t.str_of(cur, "attr").unwrap_or(""));
        cur = t.node(cur, "value")?;
    }
    if t.ty(cur) != "Name" {
        return None;
    }
    let mut out = t.str_of(cur, "id").unwrap_or("").to_string();
    // `f"{base}.{node.attr}" if base else None`: once one attribute is joined, base is never empty again
    for a in attrs.iter().rev() {
        if out.is_empty() {
            return None;
        }
        out.push('.');
        out.push_str(a);
    }
    Some(out)
}

/// `_call_name(node)` (extract.py:74-75): `_name(node.func)` for a Call, else None. Consumer: K3, rfa_cred.
#[allow(dead_code)]
pub(crate) fn call_name(t: &Tree, n: Option<NodeId>) -> Option<String> {
    match n {
        Some(c) if t.ty(c) == "Call" => name(t, t.node(c, "func")),
        _ => None,
    }
}

/// `_kw(call, key)` (extract.py:78-82): the value of the first keyword of `call` whose arg is `key`. Consumer: K2's
/// settings readers, K3, rfa_cred.
pub(crate) fn kw(t: &Tree, call: NodeId, key: &str) -> Option<NodeId> {
    t.list(call, "keywords").into_iter().find(|&k| t.str_of(k, "arg") == Some(key)).and_then(|k| t.node(k, "value"))
}

/// `_str(node)` (extract.py:85-86): a str Constant's value, else None. Consumer: K3, rfa_cred.
#[allow(dead_code)]
pub(crate) fn str_const(t: &Tree, n: Option<NodeId>) -> Option<String> {
    let n = n.filter(|&x| t.ty(x) == "Constant")?;
    t.str_of(n, "value").map(str::to_string)
}

/// `_dotted_name(node)` (extract.py:8368-8374): the same body as `_name`, kept as its own function as the old core
/// keeps it. Consumer: K3, rfa_cred.
#[allow(dead_code)]
pub(crate) fn dotted_name(t: &Tree, n: Option<NodeId>) -> Option<String> {
    name(t, n)
}
