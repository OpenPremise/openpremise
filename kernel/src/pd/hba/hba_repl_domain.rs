//! The maker of pd.hba_repl_domain: the access group's one fact, `m2`, that says whether the connection domain holds
//! the replication keyword's database, so that a tuple of it stands. Its facts are those of the group's one reading
//! of the input (hba/mod.rs, `facts`), of its own kind alone.

use crate::trunk::step::{Handed, Returned};

/// The kind this maker makes.
const KIND: &str = "pd.hba_repl_domain";

/// Its operands, in the kind's declared order.
const OPERANDS: [&str; 2] = ["doc", "replication"];

pub fn make(given: &Handed) -> Returned {
    super::step(given, KIND, &OPERANDS)
}
