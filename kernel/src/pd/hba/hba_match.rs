//! The maker of pd.hba_match: one fact a record and a tuple it matches, or may match, under a reading. Its facts are
//! those of the group's one reading of the input (hba/mod.rs, `facts`), of its own kind alone.

use crate::trunk::step::{Handed, Returned};

/// The kind this maker makes.
const KIND: &str = "pd.hba_match";

/// Its operands, in the kind's declared order.
const OPERANDS: [&str; 11] = [
    "rule", "transport", "database", "user", "address", "auth_ok", "in_excl", "in_incl", "sens_listed", "cert_listed",
    "by_self",
];

pub fn make(given: &Handed) -> Returned {
    super::step(given, KIND, &OPERANDS)
}
