//! The maker of pd.hba_rule_user: one fact a distinct name of a record's users field. Its facts are those of the
//! group's one reading of the input (hba/mod.rs, `facts`), of its own kind alone.

use crate::trunk::step::{Handed, Returned};

/// The kind this maker makes.
const KIND: &str = "pd.hba_rule_user";

/// Its operands, in the kind's declared order.
const OPERANDS: [&str; 2] = ["rule", "name"];

pub fn make(given: &Handed) -> Returned {
    super::step(given, KIND, &OPERANDS)
}
