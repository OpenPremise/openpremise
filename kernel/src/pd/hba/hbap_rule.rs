//! The maker of pd.hbap_rule: one fact a record, its values as the file holds them. Its facts are those of the group's
//! one reading of the input (hba/mod.rs, `facts`), of its own kind alone.

use crate::trunk::step::{Handed, Returned};

/// The kind this maker makes.
const KIND: &str = "pd.hbap_rule";

/// Its operands, in the kind's declared order.
const OPERANDS: [&str; 5] = ["hbap_thing", "hbap_rtype", "hbap_addr_form", "hbap_method", "hbap_cc"];

pub fn make(given: &Handed) -> Returned {
    super::step(given, KIND, &OPERANDS)
}
