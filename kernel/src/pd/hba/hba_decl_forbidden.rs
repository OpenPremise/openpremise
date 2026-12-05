//! The maker of pd.hba_decl_forbidden: one fact a declared forbidden method, where the list is `declared`. Its facts
//! are those of the group's one reading of the input (hba/mod.rs, `facts`), of its own kind alone.

use crate::trunk::step::{Handed, Returned};

/// The kind this maker makes.
const KIND: &str = "pd.hba_decl_forbidden";

/// Its operands, in the kind's declared order.
const OPERANDS: [&str; 1] = ["method"];

pub fn make(given: &Handed) -> Returned {
    super::step(given, KIND, &OPERANDS)
}
