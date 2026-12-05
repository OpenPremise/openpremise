//! The maker of pd.rls_pin_letter of the row security group: one fact each of the four row commands where the letters are pinned at the major, read from our pinned table, the input's `pins` (mod.rs, `Doc::read`, the kinds page's section on the pins); no fact where the table is not handed or the letters are `unpinned`.

use crate::trunk::step::{Handed, Returned};

/// The kind this maker makes.
pub const KIND: &str = "pd.rls_pin_letter";

pub fn make(given: &Handed) -> Returned {
    super::of_kind(given, KIND)
}
