//! The maker of pd.hba_decl_role: one fact a name of the three declared role lists, where its list is `declared`. Its
//! facts are those of the group's one reading of the input (hba/mod.rs, `facts`), of its own kind alone.

use crate::trunk::step::{Handed, Returned};

/// The kind this maker makes.
const KIND: &str = "pd.hba_decl_role";

/// Its operands, in the kind's declared order.
const OPERANDS: [&str; 2] = ["list", "name"];

pub fn make(given: &Handed) -> Returned {
    super::step(given, KIND, &OPERANDS)
}
