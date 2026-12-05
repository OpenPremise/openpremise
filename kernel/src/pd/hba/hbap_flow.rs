//! The maker of pd.hbap_flow: one fact an entry of `intended_flows` that is an object, its values as the customer wrote
//! them. Its facts are those of the group's one reading of the input (hba/mod.rs, `facts`), of its own kind alone.

use crate::trunk::step::{Handed, Returned};

/// The kind this maker makes.
const KIND: &str = "pd.hbap_flow";

/// Its operands, in the kind's declared order.
const OPERANDS: [&str; 10] = [
    "hbap_thing", "hbap_transport", "hbap_user_json", "hbap_db_json", "hbap_addr_json", "hbap_addr_form", "hbap_method",
    "hbap_rid_json", "hbap_rid", "hbap_rid_plain",
];

pub fn make(given: &Handed) -> Returned {
    super::step(given, KIND, &OPERANDS)
}
