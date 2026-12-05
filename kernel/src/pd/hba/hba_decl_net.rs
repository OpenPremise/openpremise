//! The maker of pd.hba_decl_net: one fact an item of the declared trusted and standby networks, where its list is
//! `declared`. Its facts are those of the group's one reading of the input (hba/mod.rs, `facts`), of its own kind
//! alone.

use crate::trunk::step::{Handed, Returned};

/// The kind this maker makes.
const KIND: &str = "pd.hba_decl_net";

/// Its operands, in the kind's declared order.
const OPERANDS: [&str; 2] = ["list", "network"];

pub fn make(given: &Handed) -> Returned {
    super::step(given, KIND, &OPERANDS)
}
