//! The maker of pd.tls_hba_record: one fact for each record of the access file read (mod.rs, `records`), local ones
//! included; `method` one of six words or `other`, `clientcert` the record's option in five.

use super::{made, word, Doc};
use crate::trunk::step::{Handed, Returned};

/// The kind this maker makes.
const KIND: &str = "pd.tls_hba_record";

/// Its operands, in the kind's declared order.
const OPERANDS: [&str; 4] = ["record", "type", "method", "clientcert"];

/// The methods this kind names.
const METHODS: [&str; 6] = ["scram-sha-256", "md5", "password", "trust", "cert", "reject"];

pub fn make(given: &Handed) -> Returned {
    let p = super::start(given, KIND, &OPERANDS)?;
    let d = Doc::read(p)?;
    Ok(d.records
        .iter()
        .map(|r| {
            let m = METHODS.iter().find(|w| **w == r.method).copied().unwrap_or("other");
            made(KIND, vec![word(&r.id), word(&r.kind), word(m), word(r.clientcert)])
        })
        .collect())
}
