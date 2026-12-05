//! The maker of pd.hba_addr_in: one fact an address of the domain that lies in a network of a declared list. Its facts
//! are those of the group's one reading of the input (hba/mod.rs, `facts`), of its own kind alone.

use crate::trunk::step::{Handed, Returned};

/// The kind this maker makes.
const KIND: &str = "pd.hba_addr_in";

/// Its operands, in the kind's declared order.
const OPERANDS: [&str; 2] = ["address", "list"];

pub fn make(given: &Handed) -> Returned {
    super::step(given, KIND, &OPERANDS)
}
