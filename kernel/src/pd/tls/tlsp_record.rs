//! The maker of pd.tlsp_record: one fact for each record of the access file read, `thing` its id as
//! pd.tls_hba_record's `record`, `method` one of thirteen words or `other`.

use super::{made, word, Doc};
use crate::trunk::step::{Handed, Returned};

/// The kind this maker makes.
const KIND: &str = "pd.tlsp_record";

/// Its operands, in the kind's declared order.
const OPERANDS: [&str; 3] = ["thing", "item", "method"];

/// The methods this kind names.
const METHODS: [&str; 13] =
    ["scram-sha-256", "md5", "password", "trust", "cert", "reject", "oauth", "ldap", "radius", "pam", "gss", "sspi", "ident"];

pub fn make(given: &Handed) -> Returned {
    let p = super::start(given, KIND, &OPERANDS)?;
    let d = Doc::read(p)?;
    Ok(d.records
        .iter()
        .map(|r| {
            let m = METHODS.iter().find(|w| **w == r.method).copied().unwrap_or("other");
            made(KIND, vec![word(&r.id), word("self"), word(m)])
        })
        .collect())
}
