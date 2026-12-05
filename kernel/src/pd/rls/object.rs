//! The maker of the row security group's pd.object: one fact a row of the snapshot's `objects` whose `schema` and
//! `relname` are usable texts and whose pair stands on no other row; `owner`, `obj_kind` (the row's `relkind` as a
//! word) and the list's word `objects_read`. Another group's file declares pd.object with other operands, so this
//! group's kind takes its own id from the one constant below and has its line of the table of what is built.

use crate::trunk::step::{Handed, Returned};

/// The kind this maker makes: THE ONE CONSTANT to change when the paper gives the group's kind its own id.
pub const KIND: &str = "pd.rls_object";

pub fn make(given: &Handed) -> Returned {
    super::of_kind(given, KIND)
}
