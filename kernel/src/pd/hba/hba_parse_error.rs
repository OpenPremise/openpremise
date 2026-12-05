//! The maker of pd.hba_parse_error: one fact a line of the access file not read as a record. Its facts are those of the
//! group's one reading of the input (hba/mod.rs, `facts`), of its own kind alone.

use crate::trunk::step::{Handed, Returned};

/// The kind this maker makes.
const KIND: &str = "pd.hba_parse_error";

/// Its operands, in the kind's declared order.
const OPERANDS: [&str; 2] = ["file", "line"];

pub fn make(given: &Handed) -> Returned {
    super::step(given, KIND, &OPERANDS)
}
