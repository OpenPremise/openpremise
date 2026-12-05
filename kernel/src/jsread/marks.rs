//! What the reader computes from its closed sets (sets.rs), for the load's hooks: a record's missing nodes (M1, T7)
//! and error marks (M2, T10) from its node table, a node's parent kind and member held to DOUBLE-HELD's pairs
//! (T26 c), and a
//! `members_unread` name held to MEMBERS-UNREAD (H6). Each takes a record's node table, or a name, and the sets, and
//! gives TsIngest's offsets or the load's refusal; it reads no file. The listing then does the rest by TsIngest as
//! written: reason 8 with the record's least diagnostic where it holds one, else reason 9 with the least error mark,
//! else reason 10 with the least missing position.

use super::load::Stop;
use super::sets::Sets;

/// The columns of a node the marks read (the form's node: kind number, flags, pos, start, end).
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct NodeRow {
    pub kind: usize,
    pub flags: usize,
    pub pos: usize,
    pub start: usize,
    pub end: usize,
}

/// M1: TsIngest's missingNodes of a record, in its node table's order: every zero-width node (pos equals end) whose
/// kind is outside ZERO-WIDTH-KINDS, at its pos (equal to its end; a position of the record's positions by D6).
pub fn missing_nodes(nodes: &[NodeRow], sets: &Sets) -> Vec<usize> {
    nodes
        .iter()
        .filter(|n| n.pos == n.end && !sets.zero_width_kinds().iter().any(|(_, k)| *k == n.kind))
        .map(|n| n.pos)
        .collect()
}

/// M2: TsIngest's errorMarks of a record, in its node table's order: every node whose flags carry ERROR-FLAG's bit,
/// at its start.
pub fn error_marks(nodes: &[NodeRow], sets: &Sets) -> Vec<usize> {
    let (_, bit) = sets.error_flag();
    nodes.iter().filter(|n| n.flags & bit != 0).map(|n| n.start).collect()
}

/// T26 (c): a node whose parent's kind and member make a pair of DOUBLE-HELD is frameUnreadable; the same member
/// under a parent of another kind (a JSX element's `attributes`) is read.
pub fn double_held_member(parent_kind: usize, member: &str, sets: &Sets) -> Result<(), Stop> {
    if sets.double_held().iter().any(|(_, k, m)| *k == parent_kind && m == member) {
        Err(Stop::FrameUnreadable)
    } else {
        Ok(())
    }
}

/// H6: a `members_unread` name outside MEMBERS-UNREAD is otherRelease.
pub fn unread_name(name: &str, sets: &Sets) -> Result<(), Stop> {
    if sets.members_unread().iter().any(|u| u == name) {
        Ok(())
    } else {
        Err(Stop::OtherRelease)
    }
}
