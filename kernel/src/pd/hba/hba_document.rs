//! The maker of pd.hba_document: the access group's one document fact, `m2`, with its words. Its facts are those of the
//! group's one reading of the input (hba/mod.rs, `facts`), of its own kind alone.

use crate::trunk::step::{Handed, Returned};

/// The kind this maker makes.
const KIND: &str = "pd.hba_document";

/// Its operands, in the kind's declared order.
const OPERANDS: [&str; 13] = [
    "doc", "major", "loaded", "rules_equal", "snap_errors", "hba_file_read", "snap_errors_held", "flows_listed",
    "domain_read", "flows_read", "domain_files", "rules_equal_held", "parse_errors",
];

pub fn make(given: &Handed) -> Returned {
    super::step(given, KIND, &OPERANDS)
}
