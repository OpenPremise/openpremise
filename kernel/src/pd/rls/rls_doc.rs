//! The maker of pd.rls_doc of the row security group: one fact a document (section `rls_table`): whether the protected table T is found, its two row security switches, the declaration's completeness word and predicate, the grammar's word over T's policies, the two pins' words, and the four lists' words of the walk, the policies, the required names and the pairs (mod.rs, `Doc::read`).

use crate::trunk::step::{Handed, Returned};

/// The kind this maker makes.
pub const KIND: &str = "pd.rls_doc";

pub fn make(given: &Handed) -> Returned {
    super::of_kind(given, KIND)
}
