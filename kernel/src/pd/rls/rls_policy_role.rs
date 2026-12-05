//! The maker of pd.rls_policy_role of the row security group: one fact a policy on T and each distinct role it is given to (`public` written `PUBLIC`), with the policy's switch, command, its two words and the word a new row is checked by (mod.rs, `Doc::read`).

use crate::trunk::step::{Handed, Returned};

/// The kind this maker makes.
pub const KIND: &str = "pd.rls_policy_role";

pub fn make(given: &Handed) -> Returned {
    super::of_kind(given, KIND)
}
