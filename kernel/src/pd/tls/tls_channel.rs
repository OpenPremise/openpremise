//! The maker of pd.tls_channel: one fact for each declared client channel that is an object whose `name` is a text
//! within the kind's id length and no other channel's, each carrying the channel list's word and the CA bindings'.
//! A declaration that is not one JSON object with no key twice is the plain stop (mod.rs, `Doc::read`).

use super::{made, opt, word, Doc};
use crate::trunk::step::{Handed, Returned};

/// The kind this maker makes.
const KIND: &str = "pd.tls_channel";

/// Its operands, in the kind's declared order.
const OPERANDS: [&str; 7] =
    ["channel", "sslmode", "root", "gssencmode", "gss_available", "channels_declared", "bindings_declared"];

pub fn make(given: &Handed) -> Returned {
    let p = super::start(given, KIND, &OPERANDS)?;
    let d = Doc::read(p)?;
    let decl = &d.decl;
    Ok(d.channels
        .iter()
        .map(|c| {
            made(
                KIND,
                vec![
                    word(&c.name),
                    word(c.sslmode),
                    opt(c.root),
                    word(c.gssencmode),
                    word(c.gss_available),
                    word(d.chan_word),
                    word(decl.bind_word),
                ],
            )
        })
        .collect())
}
