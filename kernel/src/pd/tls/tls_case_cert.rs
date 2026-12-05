//! The maker of pd.tls_case_cert: one fact for each record of the access file read and each role of the customer's
//! certificate role list where the list's word is `declared`, each carrying the access file's word and the settings
//! files'. None where the list's word is another; the plain stop where the declaration is not one JSON object with
//! no key twice (mod.rs, `Doc::read`).

use super::{made, word, Doc};
use crate::trunk::step::{Handed, Returned};

/// The kind this maker makes.
const KIND: &str = "pd.tls_case_cert";

/// Its operands, in the kind's declared order.
const OPERANDS: [&str; 4] = ["record", "role", "records_read", "settings_read"];

pub fn make(given: &Handed) -> Returned {
    let p = super::start(given, KIND, &OPERANDS)?;
    let d = Doc::read(p)?;
    let names = &d.decl.cert;
    let mut out = Vec::new();
    for r in &d.records {
        for n in names {
            out.push(made(KIND, vec![word(&r.id), word(n), word(d.records_read), word(d.settings_read)]));
        }
    }
    Ok(out)
}
