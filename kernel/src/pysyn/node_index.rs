//! The node index of one file's tree: the pre-order index of each node, the root 0, children in the order
//! `ast.iter_child_nodes` yields them, every node counted (the context and operator nodes included). The second
//! stage's arena numbers its nodes in `ast.walk` order, which is not this index: an id never carries an arena index.

use std::collections::BTreeMap;

use crate::k2::tree::Tree;
use crate::k2::NodeId;

/// Each arena node's pre-order index, by its arena number; none where the count does not fit its type.
pub fn number(t: &Tree) -> Option<BTreeMap<u32, u32>> {
    let mut out = BTreeMap::new();
    let mut next: u32 = 0;
    let mut stack: Vec<NodeId> = vec![NodeId(0)];
    while let Some(n) = stack.pop() {
        out.insert(n.0, next);
        next = next.checked_add(1)?;
        stack.extend(t.kids(n).iter().rev().copied());
    }
    Some(out)
}
