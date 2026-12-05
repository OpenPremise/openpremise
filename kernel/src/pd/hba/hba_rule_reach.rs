//! The maker of pd.hba_rule_reach: one fact a record, a reading and what it reaches (`matched`, `first`). Its facts are
//! those of the group's one reading of the input (hba/mod.rs, `facts`), of its own kind alone.

use crate::trunk::step::{Handed, Returned};

/// The kind this maker makes.
const KIND: &str = "pd.hba_rule_reach";

/// Its operands, in the kind's declared order.
const OPERANDS: [&str; 3] = ["rule", "reading", "what"];

pub fn make(given: &Handed) -> Returned {
    super::step(given, KIND, &OPERANDS)
}
