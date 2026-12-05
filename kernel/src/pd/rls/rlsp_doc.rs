//! The maker of pd.rlsp_doc of the row security group: one fact a document (name `rls_table`): the declared major where it is one of 14 to 18, the protected list's shape and count, and how many rows of the relations list are T (mod.rs, `Doc::read`).

use crate::trunk::step::{Handed, Returned};

/// The kind this maker makes.
pub const KIND: &str = "pd.rlsp_doc";

pub fn make(given: &Handed) -> Returned {
    super::of_kind(given, KIND)
}
