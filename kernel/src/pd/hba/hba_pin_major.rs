//! The maker of pd.hba_pin_major: the pinned table: one fact an obligation at the declared major, none where the major
//! is `outside`. Its facts are those of the group's one reading of the input (hba/mod.rs, `facts`), of its own kind
//! alone.

use crate::trunk::step::{Handed, Returned};

/// The kind this maker makes.
const KIND: &str = "pd.hba_pin_major";

/// Its operands, in the kind's declared order.
const OPERANDS: [&str; 2] = ["obligation", "major"];

pub fn make(given: &Handed) -> Returned {
    super::step(given, KIND, &OPERANDS)
}
