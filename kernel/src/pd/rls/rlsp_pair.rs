//! The maker of pd.rlsp_pair of the row security group: one fact a path of the walk and a policy on T, where both lists are whole (mod.rs, `Doc::read`).

use crate::trunk::step::{Handed, Returned};

/// The kind this maker makes.
pub const KIND: &str = "pd.rlsp_pair";

pub fn make(given: &Handed) -> Returned {
    super::of_kind(given, KIND)
}
