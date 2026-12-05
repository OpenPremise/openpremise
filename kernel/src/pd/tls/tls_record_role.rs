//! The maker of pd.tls_record_role: one fact for each distinct name of each record's user field, `index` its first
//! place, `role` the name as pd.tlsp_user_entry writes its `item`, `group` true where it stands bare with a leading
//! `+` at one place at least.

use super::{made, word, Doc};
use crate::json::Value;
use crate::trunk::step::{Handed, Returned};

/// The kind this maker makes.
const KIND: &str = "pd.tls_record_role";

/// Its operands, in the kind's declared order.
const OPERANDS: [&str; 4] = ["record", "index", "role", "group"];

pub fn make(given: &Handed) -> Returned {
    let p = super::start(given, KIND, &OPERANDS)?;
    let d = Doc::read(p)?;
    let mut out = Vec::new();
    for r in &d.records {
        for u in &r.names {
            out.push(made(KIND, vec![word(&r.id), Value::Int(u.index.to_string()), word(&u.item), Value::Bool(u.group)]));
        }
    }
    Ok(out)
}
