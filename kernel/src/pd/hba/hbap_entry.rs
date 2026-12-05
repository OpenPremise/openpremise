//! The maker of pd.hbap_entry: one fact an entry of a record's databases or users field. Its facts are those of the
//! group's one reading of the input (hba/mod.rs, `facts`), of its own kind alone.

use crate::trunk::step::{Handed, Returned};

/// The kind this maker makes.
const KIND: &str = "pd.hbap_entry";

/// Its operands, in the kind's declared order.
const OPERANDS: [&str; 8] = [
    "hbap_thing", "hbap_quoted", "hbap_plain", "hbap_rule", "hbap_field", "hbap_name", "hbap_form", "hbap_same_n",
];

pub fn make(given: &Handed) -> Returned {
    super::step(given, KIND, &OPERANDS)
}
