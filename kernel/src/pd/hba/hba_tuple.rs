//! The maker of pd.hba_tuple: one fact a tuple of the connection domain, with its first match under each reading of
//! `all`. Its facts are those of the group's one reading of the input (hba/mod.rs, `facts`), of its own kind alone.

use crate::trunk::step::{Handed, Returned};

/// The kind this maker makes.
const KIND: &str = "pd.hba_tuple";

/// Its operands, in the kind's declared order.
const OPERANDS: [&str; 17] = [
    "transport", "database", "user", "address", "auth_ok", "db_kind", "hit_excl", "rule_excl", "acc_excl", "hit_incl",
    "rule_incl", "acc_incl", "trusted_listed", "standby_listed", "forbidden_listed", "repl_listed", "by_self",
];

pub fn make(given: &Handed) -> Returned {
    super::step(given, KIND, &OPERANDS)
}
