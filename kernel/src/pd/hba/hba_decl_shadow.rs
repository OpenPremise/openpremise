//! The maker of pd.hba_decl_shadow: one fact a declared shadow allowance, where the list is `declared`. Its facts are
//! those of the group's one reading of the input (hba/mod.rs, `facts`), of its own kind alone.

use crate::trunk::step::{Handed, Returned};

/// The kind this maker makes.
const KIND: &str = "pd.hba_decl_shadow";

/// Its operands, in the kind's declared order.
const OPERANDS: [&str; 1] = ["rule"];

pub fn make(given: &Handed) -> Returned {
    super::step(given, KIND, &OPERANDS)
}
