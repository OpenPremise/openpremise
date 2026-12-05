//! The maker of pd.rls_tuple of the row security group: sixteen facts a path, one for each row command and each pair of the model's two tenants for the old and the new row, with what the path's effective role is (mod.rs, `Doc::read`).

use crate::trunk::step::{Handed, Returned};

/// The kind this maker makes.
pub const KIND: &str = "pd.rls_tuple";

pub fn make(given: &Handed) -> Returned {
    super::of_kind(given, KIND)
}
