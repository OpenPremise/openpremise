//! The maker of pd.tls_ca_binding: one fact for each entry of the declaration's CA bindings where their word is
//! `declared`, `index` its place (0 first); none otherwise.

use super::{made, word, Doc};
use crate::json::Value;
use crate::trunk::step::{Handed, Returned};

/// The kind this maker makes.
const KIND: &str = "pd.tls_ca_binding";

/// Its operands, in the kind's declared order.
const OPERANDS: [&str; 4] = ["index", "channel", "ca", "server"];

pub fn make(given: &Handed) -> Returned {
    let p = super::start(given, KIND, &OPERANDS)?;
    let d = Doc::read(p)?;
    let decl = &d.decl;
    Ok(decl
        .binds
        .iter()
        .enumerate()
        .map(|(i, (c, a, s))| made(KIND, vec![Value::Int(i.to_string()), word(c), word(a), word(s)]))
        .collect())
}
