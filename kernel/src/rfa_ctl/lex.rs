//! FA-056, the lexical swallow tests (x:1728-1756, x:1835-1847): a try, try*, with or async with in a guard's own
//! scope, in a scope nested in it, or anywhere in a reached helper.

use super::At;
use crate::k2::tree::SCOPES;
use crate::k2::{NodeId, Tree};

const SWALLOW: [&str; 4] = ["Try", "TryStar", "With", "AsyncWith"];

pub fn holds_swallow(t: &Tree, n: NodeId) -> bool {
    t.is(n, &SWALLOW)
}

/// First user: the k4a module.
#[allow(dead_code)]
pub fn swallow_anywhere(t: &Tree, f: NodeId) -> bool {
    t.walk(f).into_iter().any(|n| holds_swallow(t, n))
}

/// First user: the k4a module.
#[allow(dead_code)]
pub fn swallow_nested(t: &Tree, f: NodeId) -> bool {
    let mut todo: Vec<NodeId> = t.kids(f).to_vec();
    while let Some(n) = todo.pop() {
        if t.is(n, &SCOPES) {
            if swallow_anywhere(t, n) {
                return true;
            }
            continue;
        }
        todo.extend(t.kids(n).iter().copied());
    }
    false
}

/// `h is not fn` is K2's identity: the same tree (by content digest) and the same index.
/// First user: the k4a module.
#[allow(dead_code)]
pub fn swallow_path(f: At, near: &[At]) -> bool {
    swallow_nested(f.0, f.1) || near.iter().any(|h| !(h.0.id == f.0.id && h.1 == f.1) && swallow_anywhere(h.0, h.1))
}

pub fn swallow_capable(t: &Tree, f: NodeId) -> bool {
    let mut todo: Vec<NodeId> = t.kids(f).to_vec();
    while let Some(n) = todo.pop() {
        if t.is(n, &SCOPES) {
            continue;
        }
        if holds_swallow(t, n) {
            return true;
        }
        todo.extend(t.kids(n).iter().copied());
    }
    false
}
