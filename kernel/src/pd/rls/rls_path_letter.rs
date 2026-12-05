//! The maker of pd.rls_path_letter of the row security group: one fact a row letter a path's effective role holds on T, through the view where the path is by one (mod.rs, `Doc::read`).

use crate::trunk::step::{Handed, Returned};

/// The kind this maker makes.
pub const KIND: &str = "pd.rls_path_letter";

pub fn make(given: &Handed) -> Returned {
    super::of_kind(given, KIND)
}
