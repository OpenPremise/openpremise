//! The maker of pd.rls_policy of the row security group: one fact a read policy row on T, named once, of its type: its command's word, whether it is ALL, and its two expressions' words by the grammar (mod.rs, `Doc::read`).

use crate::trunk::step::{Handed, Returned};

/// The kind this maker makes.
pub const KIND: &str = "pd.rls_policy";

pub fn make(given: &Handed) -> Returned {
    super::of_kind(given, KIND)
}
