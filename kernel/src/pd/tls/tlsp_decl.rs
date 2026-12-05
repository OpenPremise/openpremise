//! The maker of pd.tlsp_decl: one fact a document where the declaration is read, its three values as pd.tls_decl
//! writes them (mod.rs, `decl_three`); the plain stop where the declaration is not read (mod.rs, `Doc::read`).

use super::{made, word, Doc};
use crate::trunk::step::{Handed, Returned};

/// The kind this maker makes.
const KIND: &str = "pd.tlsp_decl";

/// Its operands, in the kind's declared order.
const OPERANDS: [&str; 5] = ["thing", "item", "floor", "key_mode", "key_owner"];

pub fn make(given: &Handed) -> Returned {
    let p = super::start(given, KIND, &OPERANDS)?;
    let doc = Doc::read(p)?;
    let d = &doc.decl;
    let [floor, key_mode, key_owner] = super::decl_three(d);
    Ok(vec![made(KIND, vec![word("declaration"), word("self"), floor, key_mode, key_owner])])
}
