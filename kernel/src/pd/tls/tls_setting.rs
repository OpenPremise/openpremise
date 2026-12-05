//! The maker of pd.tls_setting: one fact for each row of the snapshot's `pg_settings` of one of the five TLS names,
//! `row` its place in the list (0 first), `source` in four classes, `sourcefile` the base name of its file in four.

use super::{made, word, Doc};
use crate::json::Value;
use crate::trunk::step::{Handed, Returned};

/// The kind this maker makes.
const KIND: &str = "pd.tls_setting";

/// Its operands, in the kind's declared order.
const OPERANDS: [&str; 4] = ["row", "name", "source", "sourcefile"];

pub fn make(given: &Handed) -> Returned {
    let p = super::start(given, KIND, &OPERANDS)?;
    let d = Doc::read(p)?;
    Ok(d.rows
        .iter()
        .map(|r| made(KIND, vec![Value::Int(r.row.to_string()), word(r.name), word(r.source), word(r.sourcefile)]))
        .collect())
}
