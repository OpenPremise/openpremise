//! The maker of pd.tlsp_user_entry: one fact for each distinct name of each record's user field, `item` the name as
//! the grammar reads it (mod.rs, `records`), `quoted` true where it stands quoted at one place at least, `plain` the
//! plain-name test of the item, `len` its length in code points.

use super::{made, word, Doc};
use crate::json::Value;
use crate::trunk::step::{Handed, Returned};

/// The kind this maker makes.
const KIND: &str = "pd.tlsp_user_entry";

/// Its operands, in the kind's declared order.
const OPERANDS: [&str; 5] = ["thing", "item", "quoted", "plain", "len"];

pub fn make(given: &Handed) -> Returned {
    let p = super::start(given, KIND, &OPERANDS)?;
    let d = Doc::read(p)?;
    let mut out = Vec::new();
    for r in &d.records {
        for u in &r.names {
            out.push(made(
                KIND,
                vec![
                    word(&r.id),
                    word(&u.item),
                    Value::Bool(u.quoted),
                    Value::Bool(super::plain_name(&u.item)),
                    Value::Int(u.item.chars().count().to_string()),
                ],
            ));
        }
    }
    Ok(out)
}
