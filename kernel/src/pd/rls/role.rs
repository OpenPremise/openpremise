//! The maker of the row security group's pd.role: one fact a read row of the snapshot's `roles`, by the profile's one
//! test of that list (pd/mod.rs, `role_rows`, which the built pd.role's maker calls too: the list's word `roles_read`
//! and the rows, each with its name), and each of the four switches by the profile's one reading of a row's truth
//! value (pd/mod.rs, `truth`, as the built maker reads `superuser`). The kind's operands are not those of the built
//! pd.role, so this group's kind takes its own id from the one constant below and has its line of the table of
//! what is built.

use crate::trunk::step::{Handed, Returned};

/// The kind this maker makes: THE ONE CONSTANT to change when the paper gives the group's kind its own id.
pub const KIND: &str = "pd.rls_role";

/// The row's members the four switches are read from.
pub const LOGIN: &str = "rolcanlogin";
pub const SUPERUSER: &str = "rolsuper";
pub const INHERIT: &str = "rolinherit";
pub const BYPASSRLS: &str = "rolbypassrls";

pub fn make(given: &Handed) -> Returned {
    super::of_kind(given, KIND)
}
