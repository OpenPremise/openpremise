//! The maker of pd.hbap_user: one fact a user name the file or the declaration writes, the stand-in and a group's
//! unnamed members left out. Its facts are those of the group's one reading of the input (hba/mod.rs, `facts`), of its
//! own kind alone.

use crate::trunk::step::{Handed, Returned};

/// The kind this maker makes.
const KIND: &str = "pd.hbap_user";

/// Its operands, in the kind's declared order.
const OPERANDS: [&str; 2] = ["hbap_thing", "hbap_plain"];

pub fn make(given: &Handed) -> Returned {
    super::step(given, KIND, &OPERANDS)
}
