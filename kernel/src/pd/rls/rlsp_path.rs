//! The maker of pd.rlsp_path of the row security group: one fact a path of the walk with its view mode (mod.rs, `Doc::read`).

use crate::trunk::step::{Handed, Returned};

/// The kind this maker makes.
pub const KIND: &str = "pd.rlsp_path";

pub fn make(given: &Handed) -> Returned {
    super::of_kind(given, KIND)
}
