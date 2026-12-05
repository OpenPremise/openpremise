//! The maker of pd.tls_server: one fact a document. `settings_read` the settings files' word (`not_handed` where
//! neither is handed, `unread` where one is not or either is not read whole); `ssl`, `ca_file`, `min_protocol` and the
//! three words in effect null at either word that is not `complete`; `records_read` the access file's word.

use super::{made, opt, word, Doc};
use crate::json::Value;
use crate::trunk::step::{Handed, Returned};

/// The kind this maker makes.
const KIND: &str = "pd.tls_server";

/// Its operands, in the kind's declared order.
const OPERANDS: [&str; 9] =
    ["section", "ssl", "ca_file", "min_protocol", "settings_read", "records_read", "ssl_in_effect", "ca_in_effect", "minp_in_effect"];

pub fn make(given: &Handed) -> Returned {
    let p = super::start(given, KIND, &OPERANDS)?;
    let d = Doc::read(p)?;
    let whole = d.whole();
    let ssl = if whole { word(super::bool_word(d.value("ssl"))) } else { Value::Null };
    let min = if whole { word(super::protocol_word(d.value("ssl_min_protocol_version"))) } else { Value::Null };
    Ok(vec![made(
        KIND,
        vec![
            word("server"),
            ssl,
            super::file_class(&d, "ssl_ca_file"),
            min,
            word(d.settings_read),
            word(d.records_read),
            opt(d.ssl_in_effect),
            opt(d.ca_in_effect),
            opt(d.minp_in_effect),
        ],
    )])
}
