//! The maker of the row security group's pd.membership: one fact a row of the snapshot's `memberships` where that
//! list is shown (pd/mod.rs, `shown`), `row` its place (0 first). Where the profile's one test of the list reads the
//! row (pd/mod.rs, `memberships`, which the built pd.membership's maker calls too), `role` is the role it gives;
//! otherwise `role` is the row's `roleid` where it is a text, null where not. `member` the row's `member` where a text,
//! the two options their truth values, null where not. The kind's operands are not those of the built pd.membership,
//! so this group's kind takes its own id from the one constant below and has its line of the table of what is built.

use crate::trunk::step::{Handed, Returned};

/// The kind this maker makes: THE ONE CONSTANT to change when the paper gives the group's kind its own id.
pub const KIND: &str = "pd.rls_membership";

pub fn make(given: &Handed) -> Returned {
    super::of_kind(given, KIND)
}
