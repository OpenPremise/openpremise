//! The maker of pd.hba_membership: one fact a row of the snapshot's shown membership list; its place and granted role
//! by the profile's one test (pd/mod.rs `memberships`). Its facts are those of the group's one reading of the input
//! (hba/mod.rs, `facts`), of its own kind alone.

use crate::trunk::step::{Handed, Returned};

/// The kind this maker makes.
const KIND: &str = "pd.hba_membership";

/// Its operands, in the kind's declared order.
const OPERANDS: [&str; 3] = ["row", "member", "role"];

pub fn make(given: &Handed) -> Returned {
    super::step(given, KIND, &OPERANDS)
}
