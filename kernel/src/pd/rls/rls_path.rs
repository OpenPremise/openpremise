//! The maker of pd.rls_path of the row security group: one fact a path of the walk from a login to T (direct, by a view over T, by a role the login may set, and by a view as that role), where the walk is whole: its login and whether the declaration exempts it (mod.rs, `Doc::read`).

use crate::trunk::step::{Handed, Returned};

/// The kind this maker makes.
pub const KIND: &str = "pd.rls_path";

pub fn make(given: &Handed) -> Returned {
    super::of_kind(given, KIND)
}
