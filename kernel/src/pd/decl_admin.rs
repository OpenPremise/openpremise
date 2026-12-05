//! The maker of pd.decl_admin, step 1: one fact a distinct text name of the declaration's `administrators`, the name as
//! written, where the list's state is `declared` (mod.rs, `declared_list`): ONLY WHERE EVERY ITEM OF THE LIST BECOMES A
//! FACT. No fact where the key is left out, where its value is not of its published type (a value that is no list, or
//! a list one of whose members is no text: no fact from any member, the texts among them), or where an item is
//! longer than the kind's id allows (no fact from any item of the list).

use crate::trunk::step::{Handed, Returned};

/// The kind this maker makes.
const KIND: &str = "pd.decl_admin";

/// The declaration's key it reads.
const KEY: &str = "administrators";

pub fn make(given: &Handed) -> Returned {
    super::declared_names(given, KIND, KEY)
}
