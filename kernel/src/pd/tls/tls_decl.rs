//! The maker of pd.tls_decl: one fact a document where the declaration is read (one JSON object with no key twice),
//! the plain stop where it is not (mod.rs, `Doc::read`). `major` the major in force where it is an integer (mod.rs,
//! `Decl`), else null; `major_form` its state; `floor`, `key_mode` and `key_owner` the declaration's own keys (`unset` where absent
//! or null); the three declared lists' words, each written once for its list (mod.rs, `Doc::read`).

use super::{made, word, Doc};
use crate::json::Value;
use crate::trunk::step::{Handed, Returned};

/// The kind this maker makes.
const KIND: &str = "pd.tls_decl";

/// Its operands, in the kind's declared order.
const OPERANDS: [&str; 9] =
    ["section", "major", "floor", "key_mode", "key_owner", "channels_declared", "sens_declared", "cert_declared", "major_form"];

pub fn make(given: &Handed) -> Returned {
    let p = super::start(given, KIND, &OPERANDS)?;
    let doc = Doc::read(p)?;
    let d = &doc.decl;
    let [floor, key_mode, key_owner] = super::decl_three(d);
    let major = d.major.clone().map_or(Value::Null, Value::Int);
    Ok(vec![made(
        KIND,
        vec![
            word("declaration"),
            major,
            floor,
            key_mode,
            key_owner,
            word(doc.chan_word),
            word(d.sens_word),
            word(d.cert_word),
            word(d.major_form),
        ],
    )])
}
