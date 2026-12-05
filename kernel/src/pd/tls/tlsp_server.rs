//! The maker of pd.tlsp_server: one fact a document, `cert_file` and `key_file` the class of the ssl_cert_file and
//! ssl_key_file settings' text as pd.tls_server's `ca_file` is of ssl_ca_file; null where the settings are not read
//! whole.

use super::{made, word, Doc};
use crate::trunk::step::{Handed, Returned};

/// The kind this maker makes.
const KIND: &str = "pd.tlsp_server";

/// Its operands, in the kind's declared order.
const OPERANDS: [&str; 4] = ["thing", "item", "cert_file", "key_file"];

pub fn make(given: &Handed) -> Returned {
    let p = super::start(given, KIND, &OPERANDS)?;
    let d = Doc::read(p)?;
    Ok(vec![made(
        KIND,
        vec![word("server"), word("self"), super::file_class(&d, "ssl_cert_file"), super::file_class(&d, "ssl_key_file")],
    )])
}
