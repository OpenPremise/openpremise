//! The maker of pd.rls_required of the row security group: one fact a distinct name of the declaration's `required_policies`, where that list is a list of usable names, with the policy list's word (mod.rs, `Doc::read`).

use crate::trunk::step::{Handed, Returned};

/// The kind this maker makes.
pub const KIND: &str = "pd.rls_required";

pub fn make(given: &Handed) -> Returned {
    super::of_kind(given, KIND)
}
