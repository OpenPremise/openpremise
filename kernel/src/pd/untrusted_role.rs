//! The maker of pd.untrusted_role: one fact a name of the declaration's `untrusted_roles`, in the list's order, where
//! the list's word (mod.rs, `untrusted`) is `declared`; no fact from any item in every other state (`absent`,
//! `not_of_type`, `item_empty`, `item_over_length`, `name_twice`); a declaration that is not one JSON object with no
//! key twice is the plain stop (mod.rs, `declaration`).

use crate::trunk::step::{Handed, Returned};

/// The kind this maker makes.
const KIND: &str = "pd.untrusted_role";

pub fn make(given: &Handed) -> Returned {
    super::known(given.kinds, KIND, &["name"])?;
    let p = super::input(given.input)?;
    let decl = super::declaration(p)?;
    let (_, names) = super::untrusted(&decl);
    Ok(names.into_iter().map(|n| super::made(KIND, vec![super::word(n)])).collect())
}
