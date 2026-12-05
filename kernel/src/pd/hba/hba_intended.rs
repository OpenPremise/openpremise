//! The maker of pd.hba_intended: one fact an entry of `intended_flows` that is an object, with its first matches. Its
//! facts are those of the group's one reading of the input (hba/mod.rs, `facts`), of its own kind alone.

use crate::trunk::step::{Handed, Returned};

/// The kind this maker makes.
const KIND: &str = "pd.hba_intended";

/// Its operands, in the kind's declared order.
const OPERANDS: [&str; 8] = [
    "index", "method", "hit_excl", "rule_excl", "hit_incl", "rule_incl", "by_self", "flow_form",
];

pub fn make(given: &Handed) -> Returned {
    super::step(given, KIND, &OPERANDS)
}
