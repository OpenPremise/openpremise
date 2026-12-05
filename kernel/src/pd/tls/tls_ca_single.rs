//! The maker of pd.tls_ca_single: one fact for each declared channel whose root file's CA reads `single` (its root
//! file, as written, bound for that channel to exactly one server) or `near` (a binding of the root file's base name
//! that is another text), its reading the operand `reading` (mod.rs, `ca_reading`), over the same channels and
//! bindings pd.tls_channel and pd.tls_ca_binding are made from; none for another.

use super::{made, word, Doc};
use crate::trunk::step::{Handed, Returned};

/// The kind this maker makes.
const KIND: &str = "pd.tls_ca_single";

/// Its operands, in the kind's declared order.
const OPERANDS: [&str; 2] = ["channel", "reading"];

pub fn make(given: &Handed) -> Returned {
    let p = super::start(given, KIND, &OPERANDS)?;
    let d = Doc::read(p)?;
    let decl = &d.decl;
    Ok(d.channels
        .iter()
        .filter_map(|c| super::ca_reading(c, &decl.binds).map(|r| made(KIND, vec![word(&c.name), word(r)])))
        .collect())
}
