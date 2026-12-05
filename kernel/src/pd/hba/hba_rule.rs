//! The maker of pd.hba_rule: one fact a record of the access file. Its facts are those of the group's one reading of
//! the input (hba/mod.rs, `facts`), of its own kind alone.

use crate::trunk::step::{Handed, Returned};

/// The kind this maker makes.
const KIND: &str = "pd.hba_rule";

/// Its operands, in the kind's declared order.
const OPERANDS: [&str; 7] = ["rule", "rtype", "method", "clientcert", "shadow_listed", "tuples_read", "self_reach"];

pub fn make(given: &Handed) -> Returned {
    super::step(given, KIND, &OPERANDS)
}
