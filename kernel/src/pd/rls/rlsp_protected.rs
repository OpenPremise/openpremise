//! The maker of pd.rlsp_protected of the row security group: one fact a distinct name of the declaration's `protected_tables`, where that list is a list of usable names (mod.rs, `Doc::read`).

use crate::trunk::step::{Handed, Returned};

/// The kind this maker makes.
pub const KIND: &str = "pd.rlsp_protected";

pub fn make(given: &Handed) -> Returned {
    super::of_kind(given, KIND)
}
